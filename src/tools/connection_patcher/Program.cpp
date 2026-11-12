/*
 * Copyright (C) 2012-2014 Arctium Emulation <http://arctium.org>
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

#include "Helper.hpp"
#include "PatchTable.hpp"
#include "Patcher.hpp"
#include "Patches/Common.hpp"

#include "Banner.h"
#include "RSA.h"
#include "SHA256.h"

#include <boost/algorithm/string/predicate.hpp>
#include <boost/program_options.hpp>
#include <array>
#include <iomanip>
#include <sstream>

#if TRINITY_PLATFORM == TRINITY_PLATFORM_WINDOWS
#include <Shlobj.h>
#endif

namespace po = boost::program_options;

namespace Connection_Patcher
{
    po::variables_map GetConsoleArguments(int argc, char** argv);

    namespace
    {
        // The client builds this path as %ALLUSERSPROFILE% + "/Blizzard Entertainment/Battle.net/Cache/"
        // + file name. The table renames web_cert_bundle (the real Battle.net bundle) to this.
        char const* const CertBundleFileName = "lgn_cert_bundle";
        char const* const RealCertBundleFileName = "web_cert_bundle";

        std::string Printable(std::vector<unsigned char> const& bytes, std::size_t maxLength = 60)
        {
            std::ostringstream out;
            bool text = !bytes.empty();
            for (std::size_t i = 0; i < bytes.size(); ++i)
                if ((bytes[i] < 0x20 || bytes[i] > 0x7E) && !(bytes[i] == 0x00 && i + 1 == bytes.size()))
                    text = false;

            if (!text)
            {
                out << bytes.size() << " bytes";
                return out.str();
            }

            std::string s(bytes.begin(), bytes.end());
            if (!s.empty() && s.back() == '\0')
                s.pop_back();
            if (s.size() > maxLength)
                s = s.substr(0, maxLength - 3) + "...";
            return "\"" + s + "\"";
        }

        // Prints every patch and returns the number with errors.
        std::size_t PrintReport(std::vector<PatchResult> const& plan)
        {
            std::size_t failures = 0;
            std::string group;

            for (PatchResult const& result : plan)
            {
                PatchSpec const& spec = *result.Spec;
                if (spec.Group != group)
                {
                    group = spec.Group;
                    std::cout << "\n[" << group << "]\n";
                }

                std::cout << (result.Errors.empty() ? "  OK    " : "  FAIL  ") << spec.Name;
                for (std::size_t const offset : result.Offsets)
                    std::cout << " @0x" << std::hex << offset << std::dec;
                std::cout << "\n";

                std::cout << "        " << Printable(spec.Pattern) << "\n"
                          << "     -> " << (spec.Kind == PatchKind::String && spec.Replacement.empty() ? std::string("(blank)") : Printable(spec.Replacement)) << "\n";

                for (std::string const& error : result.Errors)
                    std::cout << "        ERROR: " << error << "\n";

                if (!result.Errors.empty())
                    ++failures;
            }

            std::cout << "\n" << (plan.size() - failures) << " of " << plan.size() << " patches OK";
            if (failures)
                std::cout << ", " << failures << " FAILED";
            std::cout << "\n";
            return failures;
        }

        boost::filesystem::path GetCertBundlePath()
        {
#if TRINITY_PLATFORM == TRINITY_PLATFORM_WINDOWS
            wchar_t* programData(nullptr);
            if (FAILED(SHGetKnownFolderPath(FOLDERID_ProgramData, 0, NULL, &programData)))
                throw std::runtime_error("could not find the ProgramData folder");
            boost::filesystem::path path(programData);
            CoTaskMemFree(programData);
            return path / L"Blizzard Entertainment/Battle.net/Cache" / CertBundleFileName;
#else
            throw std::runtime_error("the certificate bundle location is only known for Windows");
#endif
        }

        void WriteCertificateBundle(boost::filesystem::path const& dest)
        {
            // Never replace the real Battle.net bundle, whatever the caller passes.
            if (boost::iequals(dest.filename().string(), RealCertBundleFileName))
                throw std::logic_error("refusing to write " + dest.string() + ": that is the real Battle.net certificate bundle");

            if (!boost::filesystem::exists(dest.parent_path()) &&
                !boost::filesystem::create_directories(dest.parent_path()))
                throw std::runtime_error("could not create " + dest.parent_path().string());

            std::ofstream ofs(dest.string(), std::ofstream::binary | std::ofstream::trunc);
            if (!ofs)
                throw std::runtime_error("could not open " + dest.string());

            ofs << std::noskipws << Patches::Common::CertificateBundle() << "NGIS";

            SHA256Hash signatureHash;
            signatureHash.UpdateData(Patches::Common::CertificateBundle());
            signatureHash.UpdateData("Blizzard Certificate Bundle");
            signatureHash.Finalize();
            std::array<uint8, 256> signature;

            Trinity::Crypto::RSA rsa;
            rsa.LoadFromString(Patches::Common::CertificatePrivateKey(), Trinity::Crypto::RSA::PrivateKey{});
            rsa.Sign(signatureHash.GetDigest(), signatureHash.GetLength(), signature.data(), Trinity::Crypto::RSA::SHA256{});

            ofs.write(reinterpret_cast<char const*>(signature.data()), signature.size());
            if (!ofs)
                throw std::runtime_error("could not write " + dest.string());
        }
    }

    po::variables_map GetConsoleArguments(int argc, char** argv)
    {
        po::options_description all("Allowed options");
        all.add_options()
            ("help,h", "print usage message")
            ("path", po::value<std::string>(), "Path to Wow-64.exe")
            ("dry-run", "find and check every patch, print the report, write nothing")
            ("patch-bgs", "also blank the '.bgs.battle.net' suffix (may break login)")
            ("patch-agent", "also rename the Battle.net Agent paths (may break login)")
            ;

        po::positional_options_description pos;
        pos.add("path", 1);

        po::variables_map vm;
        po::store(po::command_line_parser(argc, argv).options(all).positional(pos).run(), vm);
        po::notify(vm);

        if (vm.count("help"))
            std::cout << all << "\n";
        else if (!vm.count("path"))
            throw std::invalid_argument("Wrong number of arguments: Missing client file.");

        return vm;
    }
}

int main(int argc, char** argv)
{
    using namespace Connection_Patcher;

    try
    {
        Trinity::Banner::Show("connection_patcher", [](char const* text) { std::cout << text << std::endl; }, nullptr);

        auto vm = GetConsoleArguments(argc, argv);
        if (vm.count("help"))
            return 0;

        bool const dryRun = vm.count("dry-run") > 0;
        PatchOptions options;
        options.PatchBgs = vm.count("patch-bgs") > 0;
        options.PatchAgent = vm.count("patch-agent") > 0;

        boost::filesystem::path const inputPath(vm["path"].as<std::string>());
        Patcher patcher(inputPath);

        if (patcher.GetType() != Constants::BinaryTypes::Pe64)
            throw std::runtime_error("only the Win64 client is supported");

        // The patch table is specific to one build: refuse anything else.
        std::string const sha256 = patcher.GetSha256();
        KnownClient const* client = FindKnownClient(sha256);
        if (!client)
        {
            std::ostringstream known;
            for (KnownClient const& k : GetKnownClients())
                known << "\n  " << k.Sha256 << "  " << k.Description;
            throw std::runtime_error("unknown client (SHA-256 " + sha256 + "). This patcher only supports:" + known.str());
        }
        std::cout << "Client: " << client->Description << "\nSHA-256: " << sha256 << " (verified)\n";

        uint32_t const wowBuild = Helper::GetBuildNumber(patcher.GetBinary());
        if (wowBuild != client->Build)
            throw std::runtime_error("build number in the binary (" + std::to_string(wowBuild) + ") does not match " + std::to_string(client->Build));

        std::cout << "Opt-in patches: --patch-bgs " << (options.PatchBgs ? "ON" : "off")
                  << ", --patch-agent " << (options.PatchAgent ? "ON" : "off") << "\n";

        std::vector<PatchSpec> const table = GetWin64PatchTable(wowBuild, options);
        std::vector<PatchResult> const plan = patcher.Plan(table);

        if (PrintReport(plan) != 0)
            throw std::runtime_error("patching failed; nothing was written");

        boost::filesystem::path const outputPath = inputPath.parent_path() / (inputPath.stem().string() + "_Patched" + inputPath.extension().string());
        boost::filesystem::path const certPath = GetCertBundlePath();

        if (dryRun)
        {
            std::cout << "\nDry run: nothing written. A real run would write:\n  " << outputPath.string() << "\n  " << certPath.string() << "\n";
            return 0;
        }

        patcher.Apply(plan);
        patcher.Finish(outputPath);
        std::cout << "\nWrote " << outputPath.string() << "\n";

        WriteCertificateBundle(certPath);
        std::cout << "Wrote " << certPath.string() << "\n";

        std::cout << "Successfully created your patched binary.\n";
        return 0;
    }
    catch (std::exception const& ex)
    {
        std::cerr << "EX: " << ex.what() << std::endl;
        std::cerr << "An error occurred. Press ENTER to continue...";
        std::cin.get();
        return 1;
    }
}
