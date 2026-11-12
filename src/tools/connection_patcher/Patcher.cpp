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
 * asize_t with this program.  If not, see <http://www.gnu.org/licenses/>.
 */

#include "Patcher.hpp"

#include "SHA256.h"
#include "Util.h"

#include <algorithm>
#include <regex>
#include <stdexcept>

namespace Connection_Patcher
{
    namespace
    {
        // Format placeholders in order: printf style (%s, %d, %05d) and ${name}.
        std::vector<std::string> Placeholders(std::vector<unsigned char> const& bytes)
        {
            static std::regex const token(R"(%[-+ #0-9.]*[a-zA-Z]|\$\{[A-Za-z_]+\})");
            std::string const text(bytes.begin(), std::find(bytes.begin(), bytes.end(), 0x00));

            std::vector<std::string> found;
            for (std::sregex_iterator it(text.begin(), text.end(), token), end; it != end; ++it)
                found.push_back(it->str());
            return found;
        }

        std::vector<std::size_t> FindAll(std::vector<unsigned char> const& binary, std::vector<unsigned char> const& pattern, bool wholeString)
        {
            std::vector<std::size_t> offsets;
            auto it = binary.begin();
            while (true)
            {
                it = std::search(it, binary.end(), pattern.begin(), pattern.end());
                if (it == binary.end())
                    break;

                std::size_t const offset = std::size_t(it - binary.begin());
                if (!wholeString || offset == 0 || binary[offset - 1] == 0x00)
                    offsets.push_back(offset);
                ++it;
            }
            return offsets;
        }
    }

    Patcher::Patcher(boost::filesystem::path file)
        : filePath(file)
    {
        ReadFile();
        if (binary.size() < 0x40)
            throw std::runtime_error(filePath.string() + " is too small to be a client binary");
        binaryType = Helper::GetBinaryType(binary);
    }

    void Patcher::ReadFile()
    {
        std::ifstream ifs(filePath.string(), std::ifstream::binary);
        if (!ifs)
            throw std::runtime_error("could not open " + filePath.string());

        ifs.seekg(0, std::ios_base::end);
        std::streamoff const size = ifs.tellg();
        ifs.seekg(0, std::ios_base::beg);

        binary.resize(std::size_t(size));
        if (!ifs.read(reinterpret_cast<char*>(binary.data()), size))
            throw std::runtime_error("could not read " + filePath.string());
    }

    std::string Patcher::GetSha256() const
    {
        SHA256Hash hash;
        hash.UpdateData(binary.data(), binary.size());
        hash.Finalize();

        std::string hex = ByteArrayToHexStr(hash.GetDigest(), hash.GetLength());
        std::transform(hex.begin(), hex.end(), hex.begin(), [](char c) { return char(std::tolower(static_cast<unsigned char>(c))); });
        return hex;
    }

    std::vector<PatchResult> Patcher::Plan(std::vector<PatchSpec> const& table) const
    {
        std::vector<PatchResult> plan;
        plan.reserve(table.size());

        for (PatchSpec const& spec : table)
        {
            PatchResult result;
            result.Spec = &spec;

            if (spec.Pattern.empty())
                result.Errors.push_back("pattern is empty");

            if (spec.Kind == PatchKind::String)
            {
                result.WriteLength = spec.Pattern.size();

                bool const patternIsTerminated = !spec.Pattern.empty() && spec.Pattern.back() == 0x00;

                if (spec.Replacement.size() > spec.Pattern.size())
                    result.Errors.push_back("replacement (" + std::to_string(spec.Replacement.size()) + " bytes) is longer than the pattern (" + std::to_string(spec.Pattern.size()) + " bytes)");
                else if (spec.Replacement.size() < spec.Pattern.size() && !patternIsTerminated)
                    result.Errors.push_back("replacement is shorter than a pattern that edits part of a string; it must be the same length");

                if (std::find(spec.Replacement.begin(), spec.Replacement.end(), 0x00) != spec.Replacement.end())
                    result.Errors.push_back("replacement contains a NUL byte; padding is added automatically");

                if (Placeholders(spec.Pattern) != Placeholders(spec.Replacement))
                    result.Errors.push_back("replacement does not keep the pattern's placeholders in order");
            }
            else
            {
                result.WriteLength = spec.Replacement.size();
                if (spec.Replacement.empty())
                    result.Errors.push_back("byte patch has an empty replacement");
            }

            if (!spec.Pattern.empty())
            {
                result.Offsets = FindAll(binary, spec.Pattern, spec.Kind == PatchKind::String && spec.WholeString);

                if (result.Offsets.size() != spec.ExpectedMatches)
                    result.Errors.push_back("expected " + std::to_string(spec.ExpectedMatches) + " match(es), found " + std::to_string(result.Offsets.size()));

                for (std::size_t const offset : result.Offsets)
                    if (offset + result.WriteLength > binary.size())
                        result.Errors.push_back("write at offset " + std::to_string(offset) + " runs past the end of the file");
            }

            plan.push_back(std::move(result));
        }

        // No two patches may write to the same bytes.
        struct Range { std::size_t Begin, End; PatchResult* Owner; };
        std::vector<Range> ranges;
        for (PatchResult& result : plan)
            for (std::size_t const offset : result.Offsets)
                ranges.push_back({ offset, offset + result.WriteLength, &result });

        std::sort(ranges.begin(), ranges.end(), [](Range const& a, Range const& b) { return a.Begin < b.Begin; });
        for (std::size_t i = 1; i < ranges.size(); ++i)
        {
            if (ranges[i].Begin < ranges[i - 1].End)
            {
                ranges[i].Owner->Errors.push_back("overlaps \"" + ranges[i - 1].Owner->Spec->Name + "\"");
                ranges[i - 1].Owner->Errors.push_back("overlaps \"" + ranges[i].Owner->Spec->Name + "\"");
            }
        }

        return plan;
    }

    void Patcher::Apply(std::vector<PatchResult> const& plan)
    {
        for (PatchResult const& result : plan)
            if (!result.Errors.empty())
                throw std::logic_error("refusing to apply a patch plan with errors (\"" + result.Spec->Name + "\")");

        for (PatchResult const& result : plan)
        {
            PatchSpec const& spec = *result.Spec;
            for (std::size_t const offset : result.Offsets)
            {
                std::fill_n(binary.begin() + offset, result.WriteLength, 0x00);
                std::copy(spec.Replacement.begin(), spec.Replacement.end(), binary.begin() + offset);
            }
        }
    }

    void Patcher::Finish(boost::filesystem::path const& out) const
    {
        namespace fs = boost::filesystem;

        if (fs::exists(out) && fs::equivalent(out, filePath))
            throw std::runtime_error("refusing to overwrite the input file " + filePath.string());

        fs::path const temp = out.string() + ".tmp";
        {
            std::ofstream ofs(temp.string(), std::ofstream::binary | std::ofstream::trunc);
            if (!ofs)
                throw std::runtime_error("could not open " + temp.string());

            ofs.write(reinterpret_cast<char const*>(binary.data()), std::streamsize(binary.size()));
            if (!ofs)
                throw std::runtime_error("could not write " + temp.string());
        }

        if (fs::exists(out))
            fs::remove(out);
        fs::rename(temp, out);
    }
}
