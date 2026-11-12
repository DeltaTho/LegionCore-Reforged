/*
 * Copyright (C) 2008-2018 TrinityCore <https://www.trinitycore.org/>
 *
 * This program is free software: you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation, either version 3 of the License, or
 * (at your option) any later version.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with this program.  If not, see <http://www.gnu.org/licenses/>.
 */

#include "PatchTable.hpp"
#include "Patches/Common.hpp"

#include "BigNumber.h"
#include "RSA.h"

#include <boost/algorithm/string/replace.hpp>
#include <memory>

namespace Connection_Patcher
{
    namespace
    {
        // Text followed by its terminating NUL, so the pattern matches the end of a string.
        std::vector<unsigned char> CStr(std::string const& text)
        {
            std::vector<unsigned char> bytes(text.begin(), text.end());
            bytes.push_back(0x00);
            return bytes;
        }

        // Text without a terminator, for patches that edit part of a string.
        std::vector<unsigned char> Raw(std::string const& text)
        {
            return std::vector<unsigned char>(text.begin(), text.end());
        }

        PatchSpec Text(std::string group, std::string name, std::string const& pattern, std::string const& replacement)
        {
            PatchSpec spec;
            spec.Group = std::move(group);
            spec.Name = std::move(name);
            spec.Kind = PatchKind::String;
            spec.Pattern = CStr(pattern);
            spec.Replacement = Raw(replacement);
            return spec;
        }

        // Every Blizzard URL is pointed here. Port 1 on loopback is refused immediately
        // and needs no DNS lookup.
        std::string const DeadHost = "http://127.0.0.1:1";

        // bnetserver's CDN service, at its default CdnService.BindIP and CdnService.Port
        std::string const CdnServiceHost = "http://127.0.0.1:1120";
    }

    std::vector<KnownClient> const& GetKnownClients()
    {
        static std::vector<KnownClient> const clients =
        {
            { "Wow-64.exe 7.3.5.26972 (Win64)", 26972, "6853f5ee922a3315552e15c7b46fc711927dc9f35513adc01be1aaf8c3588ad7" },
        };
        return clients;
    }

    KnownClient const* FindKnownClient(std::string const& sha256)
    {
        for (KnownClient const& client : GetKnownClients())
            if (sha256 == client.Sha256)
                return &client;
        return nullptr;
    }

    std::vector<PatchSpec> GetWin64PatchTable(uint32_t buildNumber, PatchOptions const& options)
    {
        std::vector<PatchSpec> table;

        // ---- Connection: what lets the client log in to our bnetserver -------------

        // '.actual.battle.net' -> '' so that `SET portal "<host>"` connects to <host>
        table.push_back(Text("Connection", "Portal suffix", ".actual.battle.net", ""));

        {
            // public component of the connection signing key, so the known key pair is used
            PatchSpec spec;
            spec.Group = "Connection";
            spec.Name = "Connection RSA modulus";
            spec.Kind = PatchKind::Bytes;
            spec.Pattern = { 0x91, 0xD5, 0x9B, 0xB7, 0xD4, 0xE1, 0x83, 0xA5 };
            spec.Replacement = Patches::Common::Modulus();
            table.push_back(std::move(spec));
        }

        table.push_back(Text("Connection", "Certificate fingerprint URL",
            "http://nydus-qa.web.blizzard.net/Bnet/zxx/client/bgs-key-fingerprint",
            "https://trinity6.github.io/Bnet/zxxxxxxxx/client/bgs-key-fingerprint"));

        {
            // public key that verifies the certificate bundle's signature
            Trinity::Crypto::RSA rsa;
            rsa.LoadFromString(Patches::Common::CertificatePrivateKey(), Trinity::Crypto::RSA::PrivateKey{});
            std::unique_ptr<uint8[]> modulus = rsa.GetModulus().AsByteArray(256);

            PatchSpec spec;
            spec.Group = "Connection";
            spec.Name = "Certificate bundle signature modulus";
            spec.Kind = PatchKind::Bytes;
            spec.Pattern = { 0x85, 0xF3, 0x7B, 0x14, 0x5A, 0x9C, 0x48, 0xF6 };
            spec.Replacement.assign(modulus.get(), modulus.get() + 256);
            table.push_back(std::move(spec));
        }

        // Keep the real Battle.net certificate bundle untouched: the patched client reads
        // and writes lgn_cert_bundle in the same folder instead of web_cert_bundle.
        table.push_back(Text("Connection", "Certificate bundle file name", "web_cert_bundle", "lgn_cert_bundle"));

        table.push_back(Text("Connection", "Launcher login parameters registry key",
            R"(Software\Blizzard Entertainment\Battle.net\Launch Options\)",
            R"(Software\TrinityCore Developers\Battle.net\Launch Options\)"));

        // ---- Update: stop the client from patching itself ---------------------------

        {
            // %s.patch.battle.net:1119/%s/versions -> trinity6.github.io/%s/%s/<build>/versi
            // A partial-string edit, so it must keep the exact length.
            std::string versions = Patches::Common::VersionsFile();
            boost::algorithm::replace_all(versions, "build", std::to_string(buildNumber));

            PatchSpec spec;
            spec.Group = "Update";
            spec.Name = "Versions file host";
            spec.Kind = PatchKind::String;
            spec.Pattern = Raw("%s.patch.battle.net:1119/%s/versions");
            spec.Replacement = Raw(versions);
            spec.WholeString = false;
            table.push_back(std::move(spec));
        }

        // The client won't start without a CDN list (and the patch-service files it then fetches), so this one
        // goes to bnetserver's CDN service (CdnService.* in bnetserver.conf), which only names itself as CDN.
        table.push_back(Text("Update", "CDN list", "http://%s.patch.battle.net:1119/%s/cdns", CdnServiceHost + "/%s/%s/cdns"));
        table.push_back(Text("Update", "Depot", "http://${region}.depot.battle.net:1119/${hash}.${usage}", DeadHost + "/${region}/${hash}.${usage}"));
        {
            // Starts on a 16-byte boundary right after a table of 0x0F bytes rather than
            // after a NUL, so the whole-string check can't apply. The full URL including
            // its terminator still has to match exactly once.
            PatchSpec spec = Text("Update", "TACT metadata", "http://tact-metadata.battle.net/bnet/metadata", DeadHost + "/bnet/metadata");
            spec.WholeString = false;
            table.push_back(std::move(spec));
        }

        // ---- Web, shop and Twitter -------------------------------------------------

        table.push_back(Text("Web", "Presale product requirements",
            "https://nydus.battle.net/WoW/%s/client/product-requirements-presale?targetRegion=%s", DeadHost + "/WoW/%s/?r=%s"));
        table.push_back(Text("Web", "Nydus base", "https://nydus.battle.net/WoW/", DeadHost + "/WoW/"));

        // Knowledge-base links. Not only opened when clicked: the client fetched the US one at startup (2026-11-12).
        table.push_back(Text("Web", "Support KB (US)", "http://support.worldofwarcraft.com/kb/", DeadHost + "/kb/"));
        table.push_back(Text("Web", "Support KB (KR)", "http://support.worldofwarcraft.co.kr/kb/", DeadHost + "/kb/"));
        table.push_back(Text("Web", "Support KB (EU)", "http://support.wow-europe.com/kb/", DeadHost + "/kb/"));
        table.push_back(Text("Web", "Support KB (CN)", "http://cn.kbase.blizzard.com/kb/wow/", DeadHost + "/kb/wow/"));
        table.push_back(Text("Web", "Support KB (TW)", "http://support.worldofwarcraft.co.kr/kbtw/", DeadHost + "/kbtw/"));

        // The login screen's server alert: the engine looks up the SERVER_ALERT_URL global string
        // (http://launcher.worldofwarcraft.com/alert in GlobalStrings.db2) and fetches it at startup, before cached
        // hotfixes apply, so the server-side hotfix alone can't stop it. A tag that doesn't exist leaves it no URL.
        table.push_back(Text("Web", "Server alert URL tag", "SERVER_ALERT_URL", "SERVER_ALERT_NUL"));

        table.push_back(Text("Shop", "Checkout loading", "https://www.battle.net/shop/simplecheckout/loading", DeadHost + "/shop/loading"));
        table.push_back(Text("Shop", "Checkout navbar", "https://www.battle.net/shop/simplecheckout/navbar", DeadHost + "/shop/navbar"));
        table.push_back(Text("Shop", "CN game time", "https://www.battlenet.com.cn/shop/zh/product/world-of-warcraft-game-time-cn", DeadHost + "/shop/cn"));

        table.push_back(Text("Twitter", "OAuth request token", "https://api.twitter.com/oauth/request_token", DeadHost + "/request_token"));
        table.push_back(Text("Twitter", "OAuth access token", "https://api.twitter.com/oauth/access_token", DeadHost + "/access_token"));
        table.push_back(Text("Twitter", "OAuth authorize", "https://api.twitter.com/oauth/authorize?force_login=true&oauth_token=", DeadHost + "/authorize?oauth_token="));
        table.push_back(Text("Twitter", "Status update", "https://api.twitter.com/1.1/statuses/update.json", DeadHost + "/update.json"));
        table.push_back(Text("Twitter", "Status update with media", "https://api.twitter.com/1.1/statuses/update_with_media.json", DeadHost + "/update_media.json"));
        table.push_back(Text("Twitter", "Configuration", "https://api.twitter.com/1.1/help/configuration.json", DeadHost + "/configuration.json"));
        table.push_back(Text("Twitter", "Callback", "https://twitter.social.wow.blizzard.net/callback", DeadHost + "/callback"));

        // ---- Interface file protection ---------------------------------------------

        table.push_back(Text("Interface", "GlueXML protection", R"(Interface\GlueXML)", R"(Xnterface\GlueXML)"));
        table.push_back(Text("Interface", "FrameXML protection", R"(Interface\FrameXML)", R"(Xnterface\FrameXML)"));
        table.push_back(Text("Interface", "SharedXML protection", R"(Interface\SharedXML)", R"(Xnterface\SharedXML)"));

        // ---- Opt-in: these could break login, so each is behind its own flag ---------

        if (options.PatchBgs)
            table.push_back(Text("Opt-in --patch-bgs", "BGS host suffix", ".bgs.battle.net", ""));

        if (options.PatchAgent)
        {
            // Same-length names that don't exist. "/Battle.net/Agent/" also appears inside
            // "Apps/Battle.net/Agent/"; whole-string matching keeps the two apart.
            table.push_back(Text("Opt-in --patch-agent", "Agent apps folder", "Apps/Battle.net/Agent/", "Apps/Battle.net/NoAgt/"));
            table.push_back(Text("Opt-in --patch-agent", "Agent folder", "/Battle.net/Agent/", "/Battle.net/NoAgt/"));
            table.push_back(Text("Opt-in --patch-agent", "Agent executable", "Agent.exe", "NoAgt.exe"));
        }

        return table;
    }
}
