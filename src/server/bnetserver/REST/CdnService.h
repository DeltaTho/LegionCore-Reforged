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

#ifndef CdnService_h__
#define CdnService_h__

#include "Define.h"
#include "IoContext.h"
#include <boost/asio/ip/tcp.hpp>
#include <memory>
#include <string>

// Plain-HTTP stand-in for Blizzard's patch and CDN servers, so the 7.3.5 client starts without them.
// The connection patcher points the client's "cdns" URL here. The answer names this service as the only CDN,
// and the client then fetches what its local storage lacks (patch archive indexes, the patch manifest, the
// odd data file) from a local CDN-layout mirror (tpr/wow/config, data, patch).
class CdnService
{
public:
    bool Start(Trinity::Asio::IoContext* ioContext);
    void Stop();

    std::string const& GetCdnsResponse() const { return _cdnsResponse; }
    std::string const& GetDataDir() const { return _dataDir; }

private:
    void AsyncAccept();

    std::unique_ptr<boost::asio::ip::tcp::acceptor> _acceptor;
    std::string _cdnsResponse;
    std::string _dataDir;
};

#endif // CdnService_h__
