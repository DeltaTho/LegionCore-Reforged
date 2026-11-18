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
SDName: Arathi Highlands
SD%Complete: 100
SDComment: Quest support: 26050
SDCategory: Arathi Highlands
EndScriptData */

/* ContentData
npc_professor_phizzlethorpe
EndContentData */

#include "ScriptMgr.h"
#include "ScriptedCreature.h"
#include "ScriptedEscortAI.h"
#include "Player.h"
#include "Group.h"
#include "ObjectAccessor.h"

/*######
## npc_professor_phizzlethorpe (Goggle Boggle 26050)
##
## The player escorts the Professor to the rune stone cave and back; the quest stays open until he hands the goggles to
## Doctor Draxlegauge (the quest flag waits for the event, quest_template_addon). Sourced: his path, lines and the two
## Vengeful Surges are UWOW's script and script_waypoint, the same as the TDBs' and MoP's.
## Ours (as MoP 9e8332d1): the escort fails, for the starter, the group and anyone holding the quest nearby, when no one of
## them is within 50 yd (out of combat) or when he dies, and he despawns to come back at his spot; he fights back and walks
## on even while the starter is away.
######*/

enum ProfessorPhizzlethorpe
{
    SAY_PROGRESS_1      = 0,
    SAY_PROGRESS_2      = 1,
    SAY_PROGRESS_3      = 2,
    EMOTE_PROGRESS_4    = 3,
    SAY_AGGRO           = 4,
    SAY_PROGRESS_5      = 5,
    SAY_PROGRESS_6      = 6,
    SAY_PROGRESS_7      = 7,
    EMOTE_PROGRESS_8    = 8,
    SAY_PROGRESS_9      = 9,

    EVENT_SAY_3         = 1,
    EVENT_SAY_6         = 2,
    EVENT_SAY_8         = 3,

    QUEST_GOGGLE_BOGGLE     = 26050,
    MOB_VENGEFUL_SURGE      = 2776,

    FACTION_ESCORTEE        = 42,
    ESCORT_CHECK_INTERVAL   = 1000
};

class npc_professor_phizzlethorpe : public CreatureScript
{
    public:

        npc_professor_phizzlethorpe()
            : CreatureScript("npc_professor_phizzlethorpe")
        {
        }

        struct npc_professor_phizzlethorpeAI : public npc_escortAI
        {
            npc_professor_phizzlethorpeAI(Creature* creature) : npc_escortAI(creature), _playerCheckTimer(ESCORT_CHECK_INTERVAL)
            {
                // The base would despawn him without failing anyone: UpdateAI does the check here
                SetDespawnAtFar(false);
            }

            // Runs at a respawn (npc_escortAI::JustRespawned) and at an evade outside an escort, not at an evade during one:
            // the escort's pending lines survive a fight with the Surges
            void Reset() override
            {
                _events.Reset();
                DespawnSurges();
            }

            void WaypointReached(uint32 waypointId) override
            {
                Player* player = GetPlayerForEscort();
                if (!player)
                    return;

                switch (waypointId)
                {
                    case 6:
                        Talk(SAY_PROGRESS_2, player->GetGUID());
                        _events.RescheduleEvent(EVENT_SAY_3, 3000);
                        break;
                    case 8:
                        Talk(EMOTE_PROGRESS_4);
                        me->SummonCreature(MOB_VENGEFUL_SURGE, -2065.505f, -2136.88f, 22.20362f, 1.0f, TEMPSUMMON_CORPSE_DESPAWN, 0);
                        me->SummonCreature(MOB_VENGEFUL_SURGE, -2059.249f, -2134.88f, 21.51582f, 1.0f, TEMPSUMMON_CORPSE_DESPAWN, 0);
                        break;
                    case 11:
                        Talk(SAY_PROGRESS_5, player->GetGUID());
                        _events.RescheduleEvent(EVENT_SAY_6, 11000);
                        break;
                    case 17:
                        Talk(SAY_PROGRESS_7, player->GetGUID());
                        _events.RescheduleEvent(EVENT_SAY_8, 6000);
                        break;
                }
            }

            void JustSummoned(Creature* summoned) override
            {
                _surges.push_back(summoned->GetGUID());
                summoned->AI()->AttackStart(me);
            }

            void EnterCombat(Unit* /*who*/) override
            {
                Talk(SAY_AGGRO);
            }

            // npc_escortAI::JustDied fails the starter or his whole group (other maps too), but only while the starter is on
            // this map: a starter who logged out leaves his group and the players nearby with an open quest
            void JustDied(Unit* killer) override
            {
                bool const escorting = HasEscortState(STATE_ESCORT_ESCORTING);
                bool const starterHere = GetPlayerForEscort() != nullptr;

                npc_escortAI::JustDied(killer);

                if (escorting)
                {
                    if (!starterHere)
                        FailEscorters();
                    FailNearbyHolders();
                }

                _events.Reset();
                DespawnSurges();
            }

            void UpdateAI(uint32 diff) override
            {
                if (HasEscortState(STATE_ESCORT_ESCORTING) && !HasEscortState(STATE_ESCORT_RETURNING) && !me->getVictim())
                {
                    if (_playerCheckTimer <= diff)
                    {
                        _playerCheckTimer = ESCORT_CHECK_INTERVAL;

                        if (Player* player = GetPlayerForEscort())
                            RememberEscorters(player);

                        if (!IsEscortPlayerOrGroupNear())
                        {
                            FailEscorters();
                            FailNearbyHolders();
                            _events.Reset();
                            DespawnSurges();
                            me->DespawnOrUnsummon();
                            return;
                        }
                    }
                    else
                        _playerCheckTimer -= diff;
                }

                // The lines and the credit wait for the starter; the escort itself (walking, fighting) runs without him
                if (HasEscortState(STATE_ESCORT_ESCORTING))
                {
                    if (Player* player = GetPlayerForEscort())
                    {
                        _events.Update(diff);

                        while (uint32 eventId = _events.ExecuteEvent())
                        {
                            switch (eventId)
                            {
                                case EVENT_SAY_3:
                                    Talk(SAY_PROGRESS_3, player->GetGUID());
                                    break;
                                case EVENT_SAY_6:
                                    Talk(SAY_PROGRESS_6, player->GetGUID());
                                    SetRun();
                                    break;
                                case EVENT_SAY_8:
                                    Talk(EMOTE_PROGRESS_8);
                                    Talk(SAY_PROGRESS_9, player->GetGUID());
                                    player->GroupEventHappens(QUEST_GOGGLE_BOGGLE, me);
                                    break;
                            }
                        }
                    }
                }

                npc_escortAI::UpdateAI(diff);
            }

            bool StartEscort(Player* player, Quest const* quest)
            {
                if (HasEscortState(STATE_ESCORT_ESCORTING))
                    return false;

                Start(false, false, player->GetGUID(), quest);
                if (!HasEscortState(STATE_ESCORT_ESCORTING))
                    return false;

                RememberEscorters(player);
                _playerCheckTimer = ESCORT_CHECK_INTERVAL;
                _events.Reset();
                return true;
            }

        private:
            // The starter and his group, kept while he is online so they can still be failed after he logged out
            void RememberEscorters(Player* player)
            {
                _escorters.clear();
                _escorters.push_back(player->GetGUID());

                if (Group* group = player->GetGroup())
                    for (Group::MemberSlot const& slot : group->GetMemberSlots())
                        if (slot.Guid != player->GetGUID())
                            _escorters.push_back(slot.Guid);
            }

            // As npc_escortAI::IsPlayerOrGroupInRange, which is private
            bool IsEscortPlayerOrGroupNear()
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

            // Members on other maps belong to other threads (as the base JustDied). A player offline can't be failed: his
            // quest stays open, to abandon and take again once the Professor is back.
            void FailEscorters()
            {
                for (ObjectGuid const& guid : _escorters)
                {
                    if (Player* member = ObjectAccessor::GetPlayer(*me, guid))
                        FailIfOnQuest(member);
                    else
                        ObjectAccessor::PostToPlayer(guid, [](Player* member) { FailIfOnQuest(member); });
                }
            }

            void FailNearbyHolders()
            {
                std::list<Player*> nearby;
                me->GetPlayerListInGrid(nearby, GetMaxPlayerDistance());
                for (Player* player : nearby)
                    FailIfOnQuest(player);
            }

            // FailQuest doesn't check the quest is in the log
            static void FailIfOnQuest(Player* player)
            {
                if (player->GetQuestStatus(QUEST_GOGGLE_BOGGLE) == QUEST_STATUS_INCOMPLETE)
                    player->FailQuest(QUEST_GOGGLE_BOGGLE);
            }

            // The Surges (TEMPSUMMON_CORPSE_DESPAWN) would stay at the cave once he is gone, two more with every escort. A
            // finished escort leaves those still alive until his respawn's Reset.
            void DespawnSurges()
            {
                for (ObjectGuid const& guid : _surges)
                    if (Creature* surge = ObjectAccessor::GetCreature(*me, guid))
                        if (surge->IsAlive())
                            surge->DespawnOrUnsummon();
                _surges.clear();
            }

            EventMap _events;
            GuidVector _escorters;
            GuidVector _surges;
            uint32 _playerCheckTimer;
        };

        CreatureAI* GetAI(Creature* creature) const override
        {
            return new npc_professor_phizzlethorpeAI(creature);
        }

        bool OnQuestAccept(Player* player, Creature* creature, Quest const* quest) override
        {
            if (quest->GetQuestId() == QUEST_GOGGLE_BOGGLE)
            {
                npc_professor_phizzlethorpeAI* escortAI = CAST_AI(npc_professor_phizzlethorpeAI, creature->AI());
                if (!escortAI)
                    return true;

                // npc_escortAI::Start refuses in combat or while escorting: the quest would wait for an escort that never comes
                if (!escortAI->StartEscort(player, quest))
                {
                    if (player->GetQuestStatus(QUEST_GOGGLE_BOGGLE) == QUEST_STATUS_INCOMPLETE)
                        player->FailQuest(QUEST_GOGGLE_BOGGLE);
                    return true;
                }

                creature->AI()->Talk(SAY_PROGRESS_1, player->GetGUID());
                creature->setFaction(FACTION_ESCORTEE);
            }
            return true;
        }
};

void AddSC_arathi_highlands()
{
    new npc_professor_phizzlethorpe();
}
