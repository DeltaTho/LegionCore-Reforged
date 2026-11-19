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

// Western Plaguelands: the second battle of Andorhal and The Reckoning (both factions).
// The val'kyr, her risen troopers and Call to Arms (Ace in the Hole) live in wpl_valkyr.h (scope C's base, registered by
// zone_wpl_felstone_hearthglen.cpp); the soldiers' 85 % sparring cap in wpl_sparring.h (scope A, registered by
// zone_wpl_andorhal_first.cpp).

#include "ScriptMgr.h"
#include "ScriptedCreature.h"
#include "Player.h"

/*######
## Ace in the Hole (27089)
######*/

enum AceInTheHole
{
    QUEST_ACE_IN_THE_HOLE_LURID                 = 27089,
    NPC_THASSARIAN_HUNT_CREDIT                  = 44453     // the objective "Hunt Thassarian" is a kill of Thassarian's entry
};

// 6235 - by Lurid's body, at the Alliance camp in western Andorhal (radius 25 around Lurid's corpse 45129, the quest's ender; its
// AreaTrigger DB2 row carries PhaseID 268, which the player has from Lindsay Ravensun, Revealed until Ace in the Hole is handed in).
// "Then take a group of them into Alliance-held western Andorhal and hunt down this death knight, Thassarian." The hunt ends at
// Lurid's body (Wowhead: "Once you get to the end you will see the mob on the ground dead", "Thassarian is gone"): stepping in gives
// the Hunt Thassarian credit. Legion's only way to it was Thassarian's gossip menu 11895, which has no option, on an Alliance NPC.
class at_wpl_lurids_body : public AreaTriggerScript
{
public:
    at_wpl_lurids_body() : AreaTriggerScript("at_wpl_lurids_body") { }

    bool OnTrigger(Player* player, AreaTriggerEntry const* /*trigger*/, bool enter) override
    {
        if (enter && player->IsAlive() && player->GetQuestStatus(QUEST_ACE_IN_THE_HOLE_LURID) == QUEST_STATUS_INCOMPLETE)
            player->KilledMonsterCredit(NPC_THASSARIAN_HUNT_CREDIT);
        return true;
    }
};

void AddSC_wpl_andorhal_second()
{
    new at_wpl_lurids_body();
}
