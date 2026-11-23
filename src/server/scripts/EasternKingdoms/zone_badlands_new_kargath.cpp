/*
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

// Badlands: New Kargath and zone-wide (the ramp battle, rares, guards).

#include "ScriptMgr.h"
#include "wpl_sparring.h"

// The ramp below New Kargath: seven New Kargath Grunts 47073 fight the Darkflight Flameblades 46917 and Shadowspeakers 46918 that
// face them (Wowhead 27830 comment 2011-05-27 "the New Kargath grunts, they're fighting with the Darkflight on the ramp"; the wiki
// "New Kargath Grunts are fending off the dragonspawn"). The fight is endless until a player joins in: a creature nobody plays
// never brings one of these below 85 % health (wpl_sparring.h, the same cap as Andorhal's battles); players, their pets and
// summons (the Lost Vikings / Bad Dogs companions) deal full damage and kill as usual. The pairing and the partners' faction are
// guid smart_scripts (2026_11_30_83); this AI is a SmartAI, so those rows and the entries' ability rows keep running.
struct npc_badlands_kargath_sparring : public WplSparringAI
{
    explicit npc_badlands_kargath_sparring(Creature* creature) : WplSparringAI(creature) { }
};

void AddSC_badlands_new_kargath()
{
    RegisterCreatureAI(npc_badlands_kargath_sparring);
}
