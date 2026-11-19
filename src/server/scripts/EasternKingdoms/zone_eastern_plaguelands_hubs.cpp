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

// Eastern Plaguelands: the west and east hubs (the Argent Parachutes' neighbours, the Scourge Siege Engineers).

#include "ScriptMgr.h"
#include "ScriptedCreature.h"
#include "Player.h"
#include "Group.h"
#include "QuestDef.h"

/*######
## Beat it Out of Them (27522): npc_scourge_siege_engineer (17878)
##
## What the player should see (sources: the quest's objectives "Discover Gidwin's location" / "Discover Gidwin's captor",
## comments 2010-12-03 and later, the wiki; the six lines are broadcast 45873-45879, both TDBs' creature_text 17878): every
## engineer says a line as it dies; the third one beaten tells where Gidwin is ("The Plaguewood is too big! ...") and gives
## "Discover Gidwin's location", the sixth names his captor ("... Baroness Anastari has hidden him well!") and gives
## "Discover Gidwin's captor"; the others die defiant. A pet's or guardian's kill counts for its owner, and every group
## member the kill credits gets his own Discover credit. The engineer throws dynamite (86088, which triggers its Burning
## Blaze 86087) at its victim, as both TDBs.
## Ours (MoP 9e448afb, user-tested there): ">=" counts instead of "==" (a player who had kills before still gets both
## credits), the group / pet rule, and which line is spoken when several players are credited at once.
######*/

enum ScourgeSiegeEngineer
{
    QUEST_BEAT_IT_OUT_OF_THEM          = 27522,
    // Player::GetQuestObjectiveData(questId, objectId) looks an objective up by its ObjectID (the creature entry), not by
    // its quest_objectives id: 17878 (objective 265859, 6 x), 45845 (265860), 45846 (265861)
    NPC_SCOURGE_SIEGE_ENGINEER         = 17878,
    ENGINEERS_FOR_LOCATION             = 3,
    ENGINEERS_FOR_CAPTOR               = 6,

    NPC_GIDWINS_LOCATION_CREDIT        = 45845,
    NPC_GIDWINS_CAPTOR_CREDIT          = 45846,

    SPELL_THROW_DYNAMITE               = 86088,
    EVENT_THROW_DYNAMITE               = 1,

    TALK_NOTHING_TOLD                  = 0,        // four defiant lines
    TALK_GIDWINS_LOCATION              = 1,
    TALK_GIDWINS_CAPTOR                = 2,
    TALK_NONE                          = 255,
};

struct npc_scourge_siege_engineer : public ScriptedAI
{
    npc_scourge_siege_engineer(Creature* creature) : ScriptedAI(creature) { }

    EventMap _events;

    void Reset() override
    {
        _events.Reset();
    }

    void EnterCombat(Unit* /*who*/) override
    {
        _events.ScheduleEvent(EVENT_THROW_DYNAMITE, 10000);
    }

    // What this death gives one player on Beat it Out of Them. Legion's kill credit for this engineer reaches the player
    // 50 ms after the death (KillRewarder::_RewardKillCredit, a delayed event on the player), so when JustDied runs his
    // engineer count does not hold this kill yet: withKill says whether to count it.
    static uint8 GetOutcome(Player* player, bool withKill)
    {
        if (player->GetQuestStatus(QUEST_BEAT_IT_OUT_OF_THEM) != QUEST_STATUS_INCOMPLETE)
            return TALK_NONE;

        int32 beaten = player->GetQuestObjectiveData(QUEST_BEAT_IT_OUT_OF_THEM, NPC_SCOURGE_SIEGE_ENGINEER);
        if (withKill && beaten < ENGINEERS_FOR_CAPTOR)
            ++beaten;

        if (beaten >= ENGINEERS_FOR_LOCATION && !player->GetQuestObjectiveData(QUEST_BEAT_IT_OUT_OF_THEM, NPC_GIDWINS_LOCATION_CREDIT))
            return TALK_GIDWINS_LOCATION;
        if (beaten >= ENGINEERS_FOR_CAPTOR && !player->GetQuestObjectiveData(QUEST_BEAT_IT_OUT_OF_THEM, NPC_GIDWINS_CAPTOR_CREDIT))
            return TALK_GIDWINS_CAPTOR;
        return TALK_NOTHING_TOLD;
    }

    // The players this kill credits, as Unit::Kill and KillRewarder choose them: the loot recipient, else the killer or the
    // owner of the killing pet or guardian; with a group, every member on this map within reward distance who is alive or
    // has not released.
    void JustDied(Unit* killer) override
    {
        if (!me->IsDamageEnoughForLootingAndReward())
            return;

        Player* tapper = killer ? killer->GetCharmerOrOwnerPlayerOrPlayerItself() : nullptr;
        if (Player* looter = me->GetLootRecipient())
            if (looter->IsInMap(me))
                tapper = looter;
        if (!tapper)
            return;

        std::vector<Player*> credited;
        if (Group* group = tapper->GetGroup())
        {
            for (GroupReference* ref = group->GetFirstMember(); ref != nullptr; ref = ref->next())
                if (Player* member = ref->getSource())
                    if (member->IsInMap(me) && member->IsAtGroupRewardDistance(me) && member->CanContact() && (member->IsAlive() || !member->GetCorpse()))
                        credited.push_back(member);
        }
        else
            credited.push_back(tapper);

        // One line per death: the tapper's credit line, else another member's credit line, else a defiant line.
        uint8 line = TALK_NONE;
        uint8 lineRank = 0;
        ObjectGuid lineTarget;
        for (Player* player : credited)
        {
            uint8 outcome = GetOutcome(player, true);
            if (outcome == TALK_NONE)
                continue;

            uint8 rank = outcome == TALK_NOTHING_TOLD ? 1 : (player == tapper ? 3 : 2);
            if (rank > lineRank)
            {
                line = outcome;
                lineRank = rank;
                lineTarget = player->GetGUID();
            }

            // The Discover credit is given once the engineer kill has been counted (after KillRewarder's 50 ms event on the
            // same player, which this player event follows), so it reads the real count.
            player->AddDelayedEvent(100, [player]() -> void
            {
                switch (GetOutcome(player, false))
                {
                    case TALK_GIDWINS_LOCATION:
                        player->KilledMonsterCredit(NPC_GIDWINS_LOCATION_CREDIT);
                        break;
                    case TALK_GIDWINS_CAPTOR:
                        player->KilledMonsterCredit(NPC_GIDWINS_CAPTOR_CREDIT);
                        break;
                    default:
                        break;
                }
            });
        }

        if (line != TALK_NONE)
            Talk(line, lineTarget);              // $r is the race of the player the line is about
    }

    void UpdateAI(uint32 diff) override
    {
        if (!UpdateVictim())
            return;

        _events.Update(diff);

        if (me->HasUnitState(UNIT_STATE_CASTING))
            return;

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_THROW_DYNAMITE:
                    DoCastVictim(SPELL_THROW_DYNAMITE);
                    _events.ScheduleEvent(EVENT_THROW_DYNAMITE, urand(5000, 7000));
                    break;
                default:
                    break;
            }
        }

        DoMeleeAttackIfReady();
    }
};

void AddSC_eastern_plaguelands_hubs()
{
    RegisterCreatureAI(npc_scourge_siege_engineer);
}
