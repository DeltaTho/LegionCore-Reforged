/*
 * Copyright (C) 2008-2012 TrinityCore <http://www.trinitycore.org/>
 * Copyright (C) 2006-2009 ScriptDev2 <https://scriptdev2.svn.sourceforge.net/>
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

/* ScriptData
SDName: The_Barrens
SD%Complete: 90
SDComment: Quest support: 863
SDCategory: Barrens
EndScriptData */

/* ContentData
npc_wizzlecrank_shredder
EndContentData */

#include "ScriptMgr.h"
#include "ScriptedCreature.h"
#include "ScriptedGossip.h"
#include "ScriptedEscortAI.h"
#include "Group.h"
#include "Player.h"

/*#####
## npc_wizzlecrank_shredder
#####*/

enum Wizzlecrank
{
    SAY_START           = -1000298,
    SAY_STARTUP1        = -1000299,
    SAY_STARTUP2        = -1000300,
    SAY_MERCENARY       = -1000301,
    SAY_PROGRESS_1      = -1000302,
    SAY_PROGRESS_2      = -1000303,
    SAY_PROGRESS_3      = -1000304,
    SAY_END             = -1000305,

    QUEST_ESCAPE        = 863,
    FACTION_RATCHET     = 637,
    NPC_PILOT_WIZZ      = 3451,
    NPC_MERCENARY       = 3282,
};

class npc_wizzlecrank_shredder : public CreatureScript
{
public:
    npc_wizzlecrank_shredder() : CreatureScript("npc_wizzlecrank_shredder") { }

    struct npc_wizzlecrank_shredderAI : public npc_escortAI
    {
        npc_wizzlecrank_shredderAI(Creature* creature) : npc_escortAI(creature)
        {
            IsPostEvent = false;
            PostEventTimer = 1000;
            PostEventCount = 0;
            FarCheckTimer = 1000;
        }

        bool IsPostEvent;
        uint32 PostEventTimer;
        uint32 PostEventCount;
        uint32 FarCheckTimer;

        // The escort's own far check (npc_escortAI::UpdateAI, DespawnAtFar) despawns the shredder without failing 863, so a
        // player who ran off kept an open quest with nothing to escort. OnQuestAccept turns that check off and this one does
        // the same test (escorter or a group member on the map within GetMaxPlayerDistance, once a second, not in combat or
        // returning) and fails 863 for those who still have it incomplete before the same despawn, as JustDied does on death.
        bool IsEscorterInRange()
        {
            Player* player = GetPlayerForEscort();
            if (!player)
                return false;

            if (Group* group = player->GetGroup())
            {
                bool inRange = false;
                group->ForEachMemberInMap(me->GetMap(), [this, &inRange](Player* member)
                {
                    if (me->IsWithinDistInMap(member, GetMaxPlayerDistance()))
                        inRange = true;
                });
                return inRange;
            }

            return me->IsWithinDistInMap(player, GetMaxPlayerDistance());
        }

        void FailEscapeForEscorters()
        {
            Player* player = GetPlayerForEscort();    // logged out: his quest stays open (abandon), as before
            if (!player)
                return;

            auto failQuest = [](Player* member)
            {
                if (member->GetQuestStatus(QUEST_ESCAPE) == QUEST_STATUS_INCOMPLETE)
                    member->FailQuest(QUEST_ESCAPE);
            };

            if (Group* group = player->GetGroup())
            {
                // members on other maps belong to other threads
                for (Group::MemberSlot const& slot : group->GetMemberSlots())
                {
                    if (Player* member = ObjectAccessor::GetPlayer(*me, slot.Guid))
                        failQuest(member);
                    else
                        ObjectAccessor::PostToPlayer(slot.Guid, failQuest);
                }
            }
            else
                failQuest(player);
        }

        void Reset()
        {
            if (!HasEscortState(STATE_ESCORT_ESCORTING))
            {
                if (me->getStandState() == UNIT_STAND_STATE_DEAD)
                     me->SetStandState(UNIT_STAND_STATE_STAND);

                IsPostEvent = false;
                PostEventTimer = 1000;
                PostEventCount = 0;
            }
        }

        void WaypointReached(uint32 waypointId)
        {
            switch (waypointId)
            {
                case 0:
                    DoScriptText(SAY_STARTUP1, me);
                    break;
                case 9:
                    SetRun(false);
                    break;
                case 17:
                    if (Creature* temp = me->SummonCreature(NPC_MERCENARY, 1128.489f, -3037.611f, 92.701f, 1.472f, TEMPSUMMON_TIMED_DESPAWN_OUT_OF_COMBAT, 120000))
                    {
                        DoScriptText(SAY_MERCENARY, temp);
                        me->SummonCreature(NPC_MERCENARY, 1160.172f, -2980.168f, 97.313f, 3.690f, TEMPSUMMON_TIMED_DESPAWN_OUT_OF_COMBAT, 120000);
                    }
                    break;
                case 24:
                    IsPostEvent = true;
                    break;
            }
        }

        void WaypointStart(uint32 PointId)
        {
            Player* player = GetPlayerForEscort();

            if (!player)
                return;

            switch (PointId)
            {
                case 9:
                    DoScriptText(SAY_STARTUP2, me, player);
                    break;
                case 18:
                    DoScriptText(SAY_PROGRESS_1, me, player);
                    SetRun();
                    break;
            }
        }

        void JustSummoned(Creature* summoned)
        {
            if (summoned->GetEntry() == NPC_PILOT_WIZZ)
                me->SetStandState(UNIT_STAND_STATE_DEAD);

            if (summoned->GetEntry() == NPC_MERCENARY)
                summoned->AI()->AttackStart(me);
        }

        void UpdateEscortAI(const uint32 Diff)
        {
            if (HasEscortState(STATE_ESCORT_ESCORTING) && !HasEscortState(STATE_ESCORT_RETURNING) && !me->getVictim())
            {
                if (FarCheckTimer <= Diff)
                {
                    FarCheckTimer = 1000;
                    if (!IsEscorterInRange())
                    {
                        TC_LOG_DEBUG("scripts", "npc_wizzlecrank_shredder: escorter out of range, 863 failed, shredder despawned");
                        FailEscapeForEscorters();
                        me->DespawnOrUnsummon();
                        return;
                    }
                }
                else
                    FarCheckTimer -= Diff;
            }

            if (!UpdateVictim())
            {
                if (IsPostEvent)
                {
                    if (PostEventTimer <= Diff)
                    {
                        switch (PostEventCount)
                        {
                            case 0:
                                DoScriptText(SAY_PROGRESS_2, me);
                                break;
                            case 1:
                                DoScriptText(SAY_PROGRESS_3, me);
                                break;
                            case 2:
                                DoScriptText(SAY_END, me);
                                break;
                            case 3:
                                if (Player* player = GetPlayerForEscort())
                                {
                                    player->GroupEventHappens(QUEST_ESCAPE, me);
                                    me->SummonCreature(NPC_PILOT_WIZZ, 0.0f, 0.0f, 0.0f, 0.0f, TEMPSUMMON_TIMED_DESPAWN, 180000);
                                }
                                break;
                        }

                        ++PostEventCount;
                        PostEventTimer = 5000;
                    }
                    else
                        PostEventTimer -= Diff;
                }

                return;
            }

            DoMeleeAttackIfReady();
        }
    };

    bool OnQuestAccept(Player* player, Creature* creature, Quest const* quest)
    {
        if (quest->GetQuestId() == QUEST_ESCAPE)
        {
            npc_escortAI* pEscortAI = CAST_AI(npc_wizzlecrank_shredder::npc_wizzlecrank_shredderAI, creature->AI());
            if (!pEscortAI || pEscortAI->HasEscortState(STATE_ESCORT_ESCORTING))
                return true;

            // The quest goes with the escort, so npc_escortAI::JustDied fails 863 for the escorting player (and his group)
            // when the shredder is destroyed on the way; without it the quest stayed open with nothing left to escort.
            // Start refuses a creature in combat: then the shredder keeps its own faction and its quest flag (the player
            // abandons and takes 863 again) instead of standing as faction 637 with no escort.
            creature->setFaction(FACTION_RATCHET);
            pEscortAI->Start(true, false, player->GetGUID(), quest);
            if (!pEscortAI->HasEscortState(STATE_ESCORT_ESCORTING))
            {
                creature->RestoreFaction();
                return true;
            }
            pEscortAI->SetDespawnAtFar(false);    // the shredder's own far check fails 863 first (UpdateEscortAI)

            DoScriptText(SAY_START, creature, player);    // both TDBs (actionlist 343900): line 0 when 863 is accepted
        }
        return true;
    }

    CreatureAI* GetAI(Creature* creature) const
    {
        return new npc_wizzlecrank_shredderAI(creature);
    }

};

void AddSC_the_barrens()
{
    new npc_wizzlecrank_shredder();
}
