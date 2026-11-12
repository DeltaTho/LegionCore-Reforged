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

#ifndef CONNECTION_PATCHER_PATCHTABLE_HPP
#define CONNECTION_PATCHER_PATCHTABLE_HPP

#include <cstddef>
#include <cstdint>
#include <string>
#include <vector>

namespace Connection_Patcher
{
    // The only client this patch table was written and verified against.
    struct KnownClient
    {
        char const* Description;
        uint32_t Build;
        char const* Sha256; // lowercase hex
    };

    KnownClient const* FindKnownClient(std::string const& sha256);
    std::vector<KnownClient> const& GetKnownClients();

    enum class PatchKind
    {
        // A text string. The replacement may not be longer than the pattern and is
        // padded with NUL bytes. Format placeholders (%s, ${hash}) must be kept.
        String,
        // Raw bytes written starting at the match. The write may be longer than the
        // pattern (e.g. a 256-byte RSA modulus located by its first 8 bytes).
        Bytes
    };

    struct PatchSpec
    {
        std::string Group;
        std::string Name;
        PatchKind Kind = PatchKind::String;
        std::vector<unsigned char> Pattern;
        std::vector<unsigned char> Replacement;
        std::size_t ExpectedMatches = 1;
        // String only: a match counts only if the byte before it is NUL (or it is at
        // offset 0), so the pattern can't match the tail of a longer string.
        bool WholeString = true;
    };

    struct PatchOptions
    {
        bool PatchBgs = false;   // --patch-bgs
        bool PatchAgent = false; // --patch-agent
    };

    std::vector<PatchSpec> GetWin64PatchTable(uint32_t buildNumber, PatchOptions const& options);
}

#endif
