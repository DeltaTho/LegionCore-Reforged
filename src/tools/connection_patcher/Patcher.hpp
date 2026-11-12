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

#ifndef CONNECTION_PATCHER_PATCHER_HPP
#define CONNECTION_PATCHER_PATCHER_HPP

#include "Helper.hpp"
#include "PatchTable.hpp"

#include <fstream>
#include <iostream>
#include <iterator>
#include <string>
#include <vector>

namespace Connection_Patcher
{
    struct PatchResult
    {
        PatchSpec const* Spec = nullptr;
        std::vector<std::size_t> Offsets; // matches found in the unpatched binary
        std::size_t WriteLength = 0;      // bytes written at each offset
        std::vector<std::string> Errors;  // empty means the patch can be applied
    };

    class Patcher
    {
    public:
        Patcher(boost::filesystem::path file);

        // Finds and validates every patch against the unpatched binary without changing it.
        // Checks match counts, lengths, placeholders, bounds and overlaps between patches.
        std::vector<PatchResult> Plan(std::vector<PatchSpec> const& table) const;

        // Applies a plan. Throws, changing nothing, if any entry has errors.
        void Apply(std::vector<PatchResult> const& plan);

        // Writes the binary to `out` via a temporary file. Refuses to overwrite the input.
        void Finish(boost::filesystem::path const& out) const;

        Constants::BinaryTypes GetType() const { return binaryType; }
        std::vector<unsigned char> const& GetBinary() const { return binary; }
        std::string GetSha256() const;

    private:
        void ReadFile();

        boost::filesystem::path filePath;
        std::vector<unsigned char> binary;
        Constants::BinaryTypes binaryType;
    };
}

#endif
