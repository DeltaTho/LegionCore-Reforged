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
SDComment: Quest support: 26050, 26628
SDCategory: Arathi Highlands
EndScriptData */

/* ContentData
npc_professor_phizzlethorpe
npc_shakes_obreen
npc_daggerspine_marauder
go_faldir_cove_cannon
EndContentData */

#include "ScriptMgr.h"
#include "ScriptedCreature.h"
#include "ScriptedEscortAI.h"
#include "Player.h"
#include "Group.h"
#include "ObjectAccessor.h"
#include "GameObject.h"
#include "GameObjectAI.h"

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

            // fail only a quest still in progress (Player::FailQuest also checks this since the Hinterlands port)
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

/*######
## Death From Below (26628)
##
## Accepting the quest starts the naga attack on Faldir's Cove: Shakes O'Breen yells, three waves of 4, 3 and 2 Daggerspine
## Marauders run from the hill to him, he says "If we can just hold them now...", and the deck cannon kills the marauders in
## its impact zone on their way; the quest is complete once they are all gone.
## Sourced: waves, positions, delays and lines are action list 261000 of both TDBs (TDB 4.4.2, 12.1.0; AzerothCore keys it to the
## old quest 667); Cannon Ball 4170 (7.3.5 DB2: instant kill, 20 yd around a database position) is cast at the cannon's use and
## limited to the marauders in both TDBs, its position is AzerothCore's; the fail on Shakes' death and the marauders' attack on
## Shakes within 30 yd are the TDBs'. The Wowhead comments of 2010-2014 describe the same play (waves from the hill, the cannon
## with the gear cursor on the deck, a radius-based fail, Shakes back in about 15 s).
## Ours (as MoP 8aea0831): the player casts Cannon Ball, not the object (Legion's GameObject::CastSpell without an owner casts
## from a faction 14 trigger, which can't target faction 74); the end waits for the last marauder after the sourced credit time,
## at most 30 s more; failing a player who dies, goes beyond the sourced credit range of 100 yd or changes map;
## stopping when nobody is left; Shakes' 5 s corpse delay (with spawntimesecs 10, back in the sourced ~15 s).
######*/

enum DeathFromBelow
{
    QUEST_DEATH_FROM_BELOW      = 26628,

    NPC_DAGGERSPINE_MARAUDER    = 2775,

    SPELL_CANNON_BALL           = 4170,

    SAY_SHAKES_INCOMING         = 0,
    SAY_SHAKES_HOLD             = 1,
    SAY_MARAUDER_APPROACH       = 0,

    EVENT_DFB_INCOMING          = 1,
    EVENT_DFB_WAVE_1            = 2,
    EVENT_DFB_WAVE_2            = 3,
    EVENT_DFB_HOLD              = 4,
    EVENT_DFB_WAVE_3            = 5,
    EVENT_DFB_FINISH            = 6,
    EVENT_DFB_CHECK_PLAYERS     = 7,

    MARAUDER_DESPAWN_TIME       = 60000,    // TEMPSUMMON_TIMED_OR_DEAD_DESPAWN, as the TDBs
    CANNON_COOLDOWN             = 3000,     // the cannon's autoClose: GameObject::Use keeps it in use as long
    MARAUDER_CHECK_SHAKES       = 3000,
    DFB_MAX_FINISH_WAITS        = 30,       // seconds after the sourced credit time
    SHAKES_CORPSE_DELAY         = 5         // seconds; + spawntimesecs 10 = back 15 s after his death (sourced: 8-16 s)
};

float const DFB_RANGE = 100.0f;             // the range of the sourced quest credit
float const MARAUDER_ATTACK_SHAKES_RANGE = 30.0f;

Position const MarauderSpawns[4] =
{
    { -2158.64f, -1967.59f, 15.3479f, 5.52555f },
    { -2161.89f, -1968.63f, 15.6413f, 5.46271f },
    { -2158.25f, -1965.68f, 15.0634f, 5.60016f },
    { -2158.36f, -1971.42f, 15.5962f, 4.96721f }
};

Position const MarauderTarget = { -2086.07f, -2028.86f, 3.22088f, 2.67035f };

// The quest giver flag comes back by itself at a respawn (Creature::setDeathState JUST_RESPAWNED sets the template's npcflag),
// and JustDied has stopped the event by then. Reset also runs at an evade: the event goes on through it.
struct npc_shakes_obreen : public ScriptedAI
{
    // Legion adds the corpse delay (Corpse.Decay.NORMAL, 60 s) to the respawn time (Creature::setDeathState JUST_DIED)
    npc_shakes_obreen(Creature* creature) : ScriptedAI(creature), _running(false), _finishWaits(0)
    {
        me->SetCorpseDelay(SHAKES_CORPSE_DELAY);
    }

    void Reset() override
    {
        me->SetCorpseDelay(SHAKES_CORPSE_DELAY);
    }

    void sQuestAccept(Player* player, Quest const* quest) override
    {
        if (quest->GetQuestId() != QUEST_DEATH_FROM_BELOW)
            return;

        _players.insert(player->GetGUID());

        if (_running)
            return;

        _running = true;
        _finishWaits = 0;
        me->RemoveFlag(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_QUESTGIVER);

        _events.Reset();
        _events.ScheduleEvent(EVENT_DFB_INCOMING, 1000);
        _events.ScheduleEvent(EVENT_DFB_WAVE_1, 10000);
        _events.ScheduleEvent(EVENT_DFB_WAVE_2, 30000);
        _events.ScheduleEvent(EVENT_DFB_HOLD, 33000);
        _events.ScheduleEvent(EVENT_DFB_WAVE_3, 48000);
        _events.ScheduleEvent(EVENT_DFB_FINISH, 78000);
        _events.ScheduleEvent(EVENT_DFB_CHECK_PLAYERS, 1000);
    }

    void JustSummoned(Creature* summon) override
    {
        _marauders.push_back(summon->GetGUID());
    }

    void JustDied(Unit* /*killer*/) override
    {
        if (!_running)
            return;

        for (ObjectGuid const& guid : _players)
            FailTracked(guid);

        std::list<Player*> nearby;
        me->GetPlayerListInGrid(nearby, DFB_RANGE);
        for (Player* player : nearby)
            FailIfOnQuest(player);

        StopEvent();
    }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_DFB_INCOMING:
                    Talk(SAY_SHAKES_INCOMING);
                    break;
                case EVENT_DFB_WAVE_1:
                    SummonWave(4);
                    break;
                case EVENT_DFB_WAVE_2:
                    SummonWave(3);
                    break;
                case EVENT_DFB_HOLD:
                    Talk(SAY_SHAKES_HOLD);
                    break;
                case EVENT_DFB_WAVE_3:
                    SummonWave(2);
                    break;
                case EVENT_DFB_FINISH:
                    // A marauder's 60 second timer only runs out of combat, so the wait has its own limit
                    if (AnyMarauderAlive() && _finishWaits < DFB_MAX_FINISH_WAITS)
                    {
                        ++_finishWaits;
                        _events.ScheduleEvent(EVENT_DFB_FINISH, 1000);
                    }
                    else
                        FinishEvent();
                    break;
                case EVENT_DFB_CHECK_PLAYERS:
                    if (CheckPlayers())
                        _events.ScheduleEvent(EVENT_DFB_CHECK_PLAYERS, 1000);
                    break;
                default:
                    break;
            }
        }

        if (!UpdateVictim())
            return;

        DoMeleeAttackIfReady();
    }

private:
    // fail only a quest still in progress (Player::FailQuest also checks this since the Hinterlands port)
    static void FailIfOnQuest(Player* player)
    {
        if (player->GetQuestStatus(QUEST_DEATH_FROM_BELOW) == QUEST_STATUS_INCOMPLETE)
            player->FailQuest(QUEST_DEATH_FROM_BELOW);
    }

    void SummonWave(uint8 count)
    {
        for (uint8 i = 0; i < count; ++i)
            me->SummonCreature(NPC_DAGGERSPINE_MARAUDER, MarauderSpawns[i], TEMPSUMMON_TIMED_OR_DEAD_DESPAWN, MARAUDER_DESPAWN_TIME);
    }

    bool AnyMarauderAlive() const
    {
        for (ObjectGuid const& guid : _marauders)
            if (Creature* marauder = ObjectAccessor::GetCreature(*me, guid))
                if (marauder->IsAlive())
                    return true;

        return false;
    }

    // A tracked player on another map belongs to another thread: failed there by PostToPlayer, which does nothing for one who
    // logged out (his quest stays open, to abandon and retake)
    void FailTracked(ObjectGuid const& guid)
    {
        if (Player* player = ObjectAccessor::GetPlayer(*me, guid))
            FailIfOnQuest(player);
        else
            ObjectAccessor::PostToPlayer(guid, [](Player* player) { FailIfOnQuest(player); });
    }

    // Abandoned and logged out players just drop out; those who died, left the 100 yd or changed map fail. Returns false once the event has stopped for
    // lack of players. A group member who took the quest through the party prompt reaches no accept hook here (the quest giver
    // of a shared accept is the sharer): anyone in range with the quest joins this way.
    bool CheckPlayers()
    {
        std::list<Player*> nearby;
        me->GetPlayerListInGrid(nearby, DFB_RANGE);
        for (Player* player : nearby)
            if (player->GetQuestStatus(QUEST_DEATH_FROM_BELOW) == QUEST_STATUS_INCOMPLETE)
                _players.insert(player->GetGUID());

        for (GuidSet::iterator itr = _players.begin(); itr != _players.end();)
        {
            Player* player = ObjectAccessor::GetPlayer(*me, *itr);
            if (!player)
            {
                FailTracked(*itr);
                itr = _players.erase(itr);
                continue;
            }

            if (player->GetQuestStatus(QUEST_DEATH_FROM_BELOW) != QUEST_STATUS_INCOMPLETE)
            {
                itr = _players.erase(itr);
                continue;
            }

            if (!player->IsAlive() || !me->IsWithinDistInMap(player, DFB_RANGE))
            {
                player->FailQuest(QUEST_DEATH_FROM_BELOW);
                itr = _players.erase(itr);
                continue;
            }

            ++itr;
        }

        if (!_players.empty())
            return true;

        StopEvent();
        return false;
    }

    // As the sourced credit: everyone alive in range with the quest. AreaExploredOrEventHappens completes it (since 6a69e1b6).
    void FinishEvent()
    {
        std::list<Player*> nearby;
        me->GetPlayerListInGrid(nearby, DFB_RANGE);
        for (Player* player : nearby)
            if (player->IsAlive() && player->GetQuestStatus(QUEST_DEATH_FROM_BELOW) == QUEST_STATUS_INCOMPLETE)
                player->AreaExploredOrEventHappens(QUEST_DEATH_FROM_BELOW);

        StopEvent();
    }

    void StopEvent()
    {
        _events.Reset();
        _running = false;
        _players.clear();

        for (ObjectGuid const& guid : _marauders)
            if (Creature* marauder = ObjectAccessor::GetCreature(*me, guid))
                marauder->DespawnOrUnsummon();
        _marauders.clear();

        if (me->IsAlive())
            me->SetFlag(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_QUESTGIVER);
    }

    EventMap _events;
    GuidSet _players;
    GuidVector _marauders;
    bool _running;
    uint8 _finishWaits;
};

struct npc_daggerspine_marauder : public ScriptedAI
{
    npc_daggerspine_marauder(Creature* creature) : ScriptedAI(creature), _checkTimer(MARAUDER_CHECK_SHAKES) { }

    void IsSummonedBy(Unit* summoner) override
    {
        _shakes = summoner->GetGUID();

        if (roll_chance_i(30))
            Talk(SAY_MARAUDER_APPROACH);

        // A creature won't fight beyond the threat radius of its home, and Shakes is farther than that from the hill. An evade
        // also leads back to him.
        me->SetHomePosition(MarauderTarget);
        me->SetWalk(false);
        me->GetMotionMaster()->MovePoint(0, MarauderTarget);
    }

    // Players as any aggressive mob; of the NPCs only Shakes, below
    void MoveInLineOfSight(Unit* who) override
    {
        if (who->IsControlledByPlayer())
            ScriptedAI::MoveInLineOfSight(who);
    }

    void UpdateAI(uint32 diff) override
    {
        if (UpdateVictim())
        {
            DoMeleeAttackIfReady();
            return;
        }

        if (_checkTimer > diff)
        {
            _checkTimer -= diff;
            return;
        }

        _checkTimer = MARAUDER_CHECK_SHAKES;

        if (me->IsInEvadeMode())
            return;

        if (Creature* shakes = ObjectAccessor::GetCreature(*me, _shakes))
            if (shakes->IsAlive() && me->IsWithinDistInMap(shakes, MARAUDER_ATTACK_SHAKES_RANGE))
                AttackStart(shakes);
    }

private:
    ObjectGuid _shakes;
    uint32 _checkTimer;
};

// The sparkle and the click need the quest in the log: flag 4 (INTERACT_COND) and Data1 of the template
struct go_faldir_cove_cannon : public GameObjectAI
{
    go_faldir_cove_cannon(GameObject* gameObject) : GameObjectAI(gameObject), _cooldown(0) { }

    // GameObject::Use calls this before its own in-use check; returning false lets the goober go on (quest check, in-use flag
    // for the autoClose time). The goober path sends the spawn's animprogress (255) as the custom animation, not the template's
    // customAnim, so the animation is sent here
    bool GossipUse(Player* player) override
    {
        if (_cooldown || player->GetQuestStatus(QUEST_DEATH_FROM_BELOW) != QUEST_STATUS_INCOMPLETE)
            return false;

        _cooldown = CANNON_COOLDOWN;
        go->SendCustomAnim(go->GetGOInfo()->goober.customAnim);
        player->CastSpell(player, SPELL_CANNON_BALL, true);
        return false;
    }

    void UpdateAI(uint32 diff) override
    {
        _cooldown = _cooldown > diff ? _cooldown - diff : 0;
    }

private:
    uint32 _cooldown;
};

void AddSC_arathi_highlands()
{
    new npc_professor_phizzlethorpe();
    RegisterCreatureAI(npc_shakes_obreen);
    RegisterCreatureAI(npc_daggerspine_marauder);
    RegisterGameObjectAI(go_faldir_cove_cannon);
}
