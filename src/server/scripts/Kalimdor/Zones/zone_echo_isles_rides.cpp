/*
 * Copyright (C) 2008-2012 TrinityCore <http://www.trinitycore.org/>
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

/* Echo Isles: Swiftclaw, Bloodtalon Thrasher ride, Zuni, trainer praise */

#include "ScriptMgr.h"
#include "ScriptedCreature.h"
#include "SpellScript.h"
#include "Player.h"
#include "QuestDef.h"
#include "CreatureTextMgr.h"

/*######
## Trainer praise: The Basics: Hitting Things and Proving Pit of the nine troll-area class sets
## When one of them becomes complete, its class trainer says to the player "Not bad, $n. Not bad." (The Basics, group 0, broadcast
## 37928) or "Well done, $n!" (Proving Pit, group 1, broadcast 37898).
## Sourced: TrinityCore master zone_durotar.cpp quest_the_basics_hitting_things / quest_proving_pit (on QUEST_STATUS_COMPLETE the
## quest's trainer within 50 yd talks to the player, a normal say); warcraft.wiki.gg The Basics: Hitting Things (hunter), Notes
## ("After destroying the tiki targets: Ortezza says: Not bad, <name>. Not bad."); the texts are both TDBs' creature_text.
## Legion has no QuestScript: Player::CompleteQuest calls PlayerScript::OnQuestComplete once, when the last objective is met (not at
## login, not at turn-in).
######*/

namespace EchoIslesTrainers
{
enum
{
    SAY_TRAINER_BASICS_COMPLETE     = 0,
    SAY_TRAINER_PROVING_PIT_DONE    = 1,
};

struct TrainerLine
{
    uint32 Quest;
    uint32 Trainer;
    uint8 Group;
};

TrainerLine const TrainerLines[] =
{
    { 24639, 38037, SAY_TRAINER_BASICS_COMPLETE },  // warrior - Nortet
    { 24751, 38246, SAY_TRAINER_BASICS_COMPLETE },  // mage - Soratha
    { 24759, 38242, SAY_TRAINER_BASICS_COMPLETE },  // shaman - Nekali
    { 24765, 38243, SAY_TRAINER_BASICS_COMPLETE },  // druid - Zen'tabra
    { 24771, 38244, SAY_TRAINER_BASICS_COMPLETE },  // rogue - Legati
    { 24777, 38247, SAY_TRAINER_BASICS_COMPLETE },  // hunter - Ortezza
    { 24783, 38245, SAY_TRAINER_BASICS_COMPLETE },  // priest - Tunari
    { 26273, 42618, SAY_TRAINER_BASICS_COMPLETE },  // warlock - Voldreka
    { 31158, 63310, SAY_TRAINER_BASICS_COMPLETE },  // monk - Zabrax
    { 24642, 38037, SAY_TRAINER_PROVING_PIT_DONE }, // warrior
    { 24754, 38246, SAY_TRAINER_PROVING_PIT_DONE }, // mage
    { 24762, 38242, SAY_TRAINER_PROVING_PIT_DONE }, // shaman
    { 24768, 38243, SAY_TRAINER_PROVING_PIT_DONE }, // druid
    { 24774, 38244, SAY_TRAINER_PROVING_PIT_DONE }, // rogue
    { 24780, 38247, SAY_TRAINER_PROVING_PIT_DONE }, // hunter
    { 24786, 38245, SAY_TRAINER_PROVING_PIT_DONE }, // priest
    { 26276, 42618, SAY_TRAINER_PROVING_PIT_DONE }, // warlock
    { 31161, 63310, SAY_TRAINER_PROVING_PIT_DONE }, // monk
};

float const TRAINER_SEARCH_RANGE = 50.0f;   // TrinityCore's
}

class player_echo_isles_trainer_praise : public PlayerScript
{
public:
    player_echo_isles_trainer_praise() : PlayerScript("player_echo_isles_trainer_praise") { }

    void OnQuestComplete(Player* player, Quest const* quest) override
    {
        using namespace EchoIslesTrainers;

        if (!player || !quest || !player->IsInWorld())
            return;

        for (TrainerLine const& line : TrainerLines)
        {
            if (line.Quest != quest->GetQuestId())
                continue;

            // A normal say with the player as $n, as TrinityCore's Talk(group, player)
            if (Creature* trainer = player->FindNearestCreature(line.Trainer, TRAINER_SEARCH_RANGE))
                sCreatureTextMgr->SendChat(trainer, line.Group, player->GetGUID());
            return;
        }
    }
};

void AddSC_echo_isles_rides()
{
    new player_echo_isles_trainer_praise();
}
