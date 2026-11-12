/*
 * Copyright (C) 2008-2018 TrinityCore <https://www.trinitycore.org/>
 *
 * This program is free software; you can redistribute it and/or modify it
 * under the terms of the GNU General Public License as published by the
 * Free Software Foundation; either version 2 of the License, or (at your
 * option) any later version.
 *
 * This program is distributed in the hope that it will be useful, but WITHOUT
 * ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or
 * FITNESS FOR A PARTICULAR PURPOSE. See the GNU General Public License for
 * more details.
 *
 * You should have received a copy of the GNU General Public License along
 * with this program. If not, see <http://www.gnu.org/licenses/>.
 */

#include "CdnService.h"
#include "Config.h"
#include "Log.h"
#include <boost/algorithm/string/predicate.hpp>
#include <boost/beast/core.hpp>
#include <boost/beast/http.hpp>
#include <boost/filesystem.hpp>
#include <fstream>
#include <sstream>

namespace http = boost::beast::http;
namespace fs = boost::filesystem;
using boost::asio::ip::tcp;

namespace
{
    // Largest range or whole file served in one response; the client asks for 1 MiB windows.
    constexpr uint64 MaxResponseSize = 64 * 1024 * 1024;

    // Maps a request path to a file under the mirror root, or returns an empty path. Only tpr/... is served and
    // the result must stay inside the root, so "..", absolute paths and drive letters can't reach other files.
    fs::path ResolveMirrorFile(std::string const& dataDir, std::string target)
    {
        target = target.substr(0, target.find('?'));
        if (!boost::starts_with(target, "/tpr/") || target.find("..") != std::string::npos || target.find(':') != std::string::npos ||
            target.find('\\') != std::string::npos)
            return {};

        boost::system::error_code ec;
        fs::path const root = fs::canonical(dataDir, ec);
        if (ec)
            return {};

        fs::path const file = fs::canonical(root / target.substr(1), ec);
        if (ec || !fs::is_regular_file(file, ec))
            return {};

        std::string const rootStr = root.generic_string() + '/';
        if (!boost::starts_with(file.generic_string(), rootStr))
            return {};

        return file;
    }

    // Parses "bytes=a-b", "bytes=a-" or "bytes=-n" against the file size. Returns false for anything else.
    bool ParseRange(std::string const& header, uint64 fileSize, uint64& first, uint64& last)
    {
        if (!boost::starts_with(header, "bytes=") || header.find(',') != std::string::npos || fileSize == 0)
            return false;

        std::string const spec = header.substr(6);
        std::size_t const dash = spec.find('-');
        if (dash == std::string::npos)
            return false;

        try
        {
            std::string const a = spec.substr(0, dash), b = spec.substr(dash + 1);
            if (a.empty())
            {
                uint64 const suffix = std::stoull(b);
                first = suffix >= fileSize ? 0 : fileSize - suffix;
                last = fileSize - 1;
            }
            else
            {
                first = std::stoull(a);
                last = b.empty() ? fileSize - 1 : std::min<uint64>(std::stoull(b), fileSize - 1);
            }
        }
        catch (std::exception const&)
        {
            return false;
        }

        return first <= last && first < fileSize;
    }

    class CdnSession : public std::enable_shared_from_this<CdnSession>
    {
    public:
        CdnSession(tcp::socket&& socket, CdnService const& service) : _stream(std::move(socket)), _service(service) { }

        void Start() { Read(); }

    private:
        void Read()
        {
            _request = {};
            _stream.expires_after(std::chrono::seconds(30));
            http::async_read(_stream, _buffer, _request,
                [self = shared_from_this()](boost::beast::error_code ec, std::size_t) { self->OnRead(ec); });
        }

        void OnRead(boost::beast::error_code ec)
        {
            if (ec)
            {
                _stream.socket().shutdown(tcp::socket::shutdown_both, ec);
                return;
            }

            auto response = std::make_shared<http::response<http::string_body>>(Handle());
            response->keep_alive(_request.keep_alive());
            response->prepare_payload();

            http::async_write(_stream, *response,
                [self = shared_from_this(), response](boost::beast::error_code ec, std::size_t)
                {
                    if (ec || !response->keep_alive())
                    {
                        self->_stream.socket().shutdown(tcp::socket::shutdown_both, ec);
                        return;
                    }
                    self->Read();
                });
        }

        http::response<http::string_body> Reply(http::status status, std::string body = {})
        {
            http::response<http::string_body> response{ status, _request.version() };
            response.set(http::field::server, "TrinityCore CDN");
            response.set(http::field::content_type, "application/octet-stream");
            response.body() = std::move(body);
            return response;
        }

        http::response<http::string_body> Handle()
        {
            std::string const target(_request.target());
            std::string const path = target.substr(0, target.find('?'));

            if (_request.method() != http::verb::get && _request.method() != http::verb::head)
                return Reply(http::status::method_not_allowed);

            // /<region>/<product>/cdns: name this service as the only CDN
            if (boost::iends_with(path, "/cdns"))
            {
                TC_LOG_DEBUG("server.cdn", "GET %s -> cdns", target.c_str());
                auto response = Reply(http::status::ok, _request.method() == http::verb::head ? std::string() : _service.GetCdnsResponse());
                response.set(http::field::content_type, "text/plain");
                return response;
            }

            fs::path const file = ResolveMirrorFile(_service.GetDataDir(), target);
            if (file.empty())
            {
                TC_LOG_DEBUG("server.cdn", "GET %s -> 404", target.c_str());
                return Reply(http::status::not_found);
            }

            boost::system::error_code sizeEc;
            uint64 const fileSize = fs::file_size(file, sizeEc);
            if (sizeEc)
                return Reply(http::status::internal_server_error);

            uint64 first = 0, last = fileSize ? fileSize - 1 : 0;
            bool const ranged = _request.count(http::field::range) > 0;
            if (ranged && !ParseRange(std::string(_request[http::field::range]), fileSize, first, last))
            {
                auto response = Reply(http::status::range_not_satisfiable);
                response.set(http::field::content_range, "bytes */" + std::to_string(fileSize));
                return response;
            }

            uint64 const length = fileSize ? last - first + 1 : 0;
            if (length > MaxResponseSize)
            {
                TC_LOG_ERROR("server.cdn", "GET %s asks for %llu bytes, more than the %llu allowed", target.c_str(),
                    (unsigned long long)length, (unsigned long long)MaxResponseSize);
                return Reply(http::status::payload_too_large);
            }

            std::string body;
            if (_request.method() == http::verb::get && length)
            {
                std::ifstream in(file.string(), std::ios::binary);
                body.resize(std::size_t(length));
                in.seekg(std::streamoff(first));
                if (!in.read(&body[0], std::streamsize(length)))
                    return Reply(http::status::internal_server_error);
            }

            auto response = Reply(ranged ? http::status::partial_content : http::status::ok, std::move(body));
            if (ranged)
                response.set(http::field::content_range, "bytes " + std::to_string(first) + '-' + std::to_string(last) + '/' + std::to_string(fileSize));
            response.set(http::field::accept_ranges, "bytes");
            TC_LOG_DEBUG("server.cdn", "GET %s %s -> %llu bytes", target.c_str(), ranged ? std::string(_request[http::field::range]).c_str() : "",
                (unsigned long long)length);
            return response;
        }

        boost::beast::tcp_stream _stream;
        boost::beast::flat_buffer _buffer;
        http::request<http::empty_body> _request;
        CdnService const& _service;
    };
}

bool CdnService::Start(Trinity::Asio::IoContext* ioContext)
{
    std::string const bindIp = sConfigMgr->GetStringDefault("CdnService.BindIP", "127.0.0.1");
    int32 const port = sConfigMgr->GetIntDefault("CdnService.Port", 1120);
    _dataDir = sConfigMgr->GetStringDefault("CdnService.DataDir", "");

    if (port <= 0 || port > 0xFFFF)
    {
        TC_LOG_ERROR("server.cdn", "Specified CDN service port (%d) out of allowed range (1-65535)", port);
        return false;
    }

    if (_dataDir.empty() || !fs::is_directory(_dataDir))
        TC_LOG_WARN("server.cdn", "CdnService.DataDir \"%s\" is not a folder: only the CDN list is served, so a client "
            "missing patch indexes won't start", _dataDir.c_str());

    // The client reads the host and port from the Servers column; Hosts is kept the same for older parsers.
    std::string const host = bindIp + ':' + std::to_string(port);
    std::ostringstream cdns;
    cdns << "Name!STRING:0|Path!STRING:0|Hosts!STRING:0|Servers!STRING:0|ConfigPath!STRING:0\n## seqn = 1\n";
    for (char const* region : { "us", "eu", "kr", "tw", "cn" })
        cdns << region << "|tpr/wow|" << host << "|http://" << host << "/?maxhosts=4|tpr/configs/data\n";
    _cdnsResponse = cdns.str();

    boost::system::error_code ec;
    boost::asio::ip::address const address = boost::asio::ip::make_address(bindIp, ec);
    if (ec)
    {
        TC_LOG_ERROR("server.cdn", "CdnService.BindIP \"%s\" is not an IP address", bindIp.c_str());
        return false;
    }

    _acceptor = std::make_unique<tcp::acceptor>(*ioContext);
    tcp::endpoint const endpoint(address, uint16(port));
    _acceptor->open(endpoint.protocol(), ec);
    if (!ec)
        _acceptor->set_option(boost::asio::socket_base::reuse_address(false), ec);
    if (!ec)
        _acceptor->bind(endpoint, ec);
    if (!ec)
        _acceptor->listen(boost::asio::socket_base::max_listen_connections, ec);
    if (ec)
    {
        TC_LOG_ERROR("server.cdn", "Could not bind the CDN service to %s: %s", host.c_str(), ec.message().c_str());
        _acceptor.reset();
        return false;
    }

    AsyncAccept();
    TC_LOG_INFO("server.cdn", "CDN service bound to http://%s, serving %s", host.c_str(), _dataDir.empty() ? "only the CDN list" : _dataDir.c_str());
    return true;
}

void CdnService::Stop()
{
    if (_acceptor)
    {
        boost::system::error_code ec;
        _acceptor->close(ec);
        _acceptor.reset();
    }
}

void CdnService::AsyncAccept()
{
    _acceptor->async_accept([this](boost::system::error_code ec, tcp::socket socket)
    {
        if (ec == boost::asio::error::operation_aborted || !_acceptor)
            return;

        if (!ec)
            std::make_shared<CdnSession>(std::move(socket), *this)->Start();

        AsyncAccept();
    });
}
