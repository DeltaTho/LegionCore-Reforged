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

// Silverpine Forest: the Sepulcher, the Decrepit Fields and the lake shore.

#include "ScriptMgr.h"
#include "ScriptedCreature.h"
#include "MoveSplineInit.h"
#include "WaypointManager.h"

enum NowhereToRun
{
    QUEST_NOWHERE_TO_RUN                        = 27195,

    NPC_VETERAN_FORSAKEN_TROOPER                = 45225,
    NPC_PACKLEADER_IVAR_BLOODFANG_MINE          = 45236,
    NPC_BOMB_MINE                               = 45237,

    SPELL_EXPLOSION_MINE                        = 84474,

    TALK_FORTESKI_START                         = 0,
    TALK_FORTESKI_ONWARD                        = 1,
    TALK_FORTESKI_WHATS_THIS                    = 2,
    TALK_FORTESKI_TRAP                          = 3,
    TALK_FORTESKI_RUN                           = 4,
    TALK_BLOODFANG_YOUR_DOOM                    = 0,

    EVENT_FORTESKI_CHECK_PLAYER                 = 1,
    EVENT_FORTESKI_ONWARD                       = 2,
    EVENT_FORTESKI_WHATS_THIS                   = 3,
    EVENT_FORTESKI_YOUR_DOOM                    = 4,
    EVENT_FORTESKI_TRAP                         = 5,
    EVENT_FORTESKI_RUN                          = 6,
    EVENT_FORTESKI_EXPLOSION                    = 7,
    EVENT_FORTESKI_DIE                          = 8,

    POINT_FORTESKI_MINE_END                     = 1
};

// In front of where Bloodfang appears (his sniffed spawn faces up the tunnel), facing him
Position const ForteskiMineEndPos   = { 409.39f, 1024.73f, 107.6f, 5.54f };
Position const BloodfangMinePos     = { 413.818f, 1020.68f, 107.745f, 2.4f };
Position const BombMinePos          = { 410.661f, 1011.75f, 107.928f, 0.0f };

float const ForteskiMaxPlayerDistance = 60.0f;

// 45228 - Master Forteski
// Nowhere to Run: leads his troopers into the Deep Elem Mine, where Packleader Ivar Bloodfang springs a trap; Forteski sends the
// player back to Sylvanas (the quest event) before the bomb goes off and kills him and his troopers, who return a little later.
// The quest has no objective of its own: SpecialFlags 2 keeps it open until GroupEventHappens here.
struct npc_silverpine_master_forteski : public ScriptedAI
{
    npc_silverpine_master_forteski(Creature* creature) : ScriptedAI(creature), _escorting(false), _creditGiven(false), _npcFlags(0) { }

    void Reset() override
    {
        if (_escorting)
            return;

        me->SetReactState(REACT_AGGRESSIVE);
    }

    void sQuestAccept(Player* player, Quest const* quest) override
    {
        if (quest->GetQuestId() == QUEST_NOWHERE_TO_RUN)
            StartEscort(player);
    }

    // An escort that was reset (the player died, left or abandoned the quest) starts again by talking to him
    void sGossipHello(Player* player) override
    {
        if (player->GetQuestStatus(QUEST_NOWHERE_TO_RUN) == QUEST_STATUS_INCOMPLETE)
            StartEscort(player);
    }

    void MovementInform(uint32 type, uint32 pointId) override
    {
        if (type == POINT_MOTION_TYPE && pointId == POINT_FORTESKI_MINE_END && _escorting)
            _events.ScheduleEvent(EVENT_FORTESKI_WHATS_THIS, 0);
    }

    void JustReachedHome() override
    {
        // Sent home by a fight on the way
        if (_escorting && !_creditGiven)
            ResetEscort();
    }

    void JustDied(Unit* /*killer*/) override
    {
        // Killed before the explosion: the troopers go home
        if (_escorting)
            ResetEscort();
    }

    void UpdateAI(uint32 diff) override
    {
        if (!_escorting)
        {
            if (!UpdateVictim())
                return;

            DoMeleeAttackIfReady();
            return;
        }

        _events.Update(diff);

        while (uint32 eventId = _events.ExecuteEvent())
        {
            Player* player = ObjectAccessor::GetPlayer(*me, _playerGUID);

            switch (eventId)
            {
                case EVENT_FORTESKI_CHECK_PLAYER:
                    if (!player || !player->IsInWorld() || !player->IsAlive() || !me->IsWithinDistInMap(player, ForteskiMaxPlayerDistance) ||
                        player->GetQuestStatus(QUEST_NOWHERE_TO_RUN) != QUEST_STATUS_INCOMPLETE)
                    {
                        ResetEscort();
                        return;
                    }
                    _events.ScheduleEvent(EVENT_FORTESKI_CHECK_PLAYER, 1000);
                    break;
                case EVENT_FORTESKI_ONWARD:
                {
                    Talk(TALK_FORTESKI_ONWARD);
                    me->SetWalk(false);
                    me->GetMotionMaster()->MovePoint(POINT_FORTESKI_MINE_END, ForteskiMineEndPos, true);

                    // The troopers follow in rows of three behind him
                    uint32 index = 0;
                    for (Creature* trooper : GetTroopers())
                    {
                        trooper->SetWalk(false);
                        trooper->GetMotionMaster()->Clear();
                        trooper->GetMotionMaster()->MoveFollow(me, 2.5f + float(index / 3) * 2.5f, float(M_PI) + (float(index % 3) - 1.0f) * 0.6f);
                        ++index;
                    }
                    break;
                }
                case EVENT_FORTESKI_WHATS_THIS:
                    me->SetFacingTo(ForteskiMineEndPos.GetOrientation());
                    Talk(TALK_FORTESKI_WHATS_THIS);
                    if (Creature* bloodfang = me->SummonCreature(NPC_PACKLEADER_IVAR_BLOODFANG_MINE, BloodfangMinePos, TEMPSUMMON_MANUAL_DESPAWN))
                    {
                        // The trap is sprung, not fought
                        bloodfang->SetReactState(REACT_PASSIVE);
                        bloodfang->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);
                        bloodfang->SetFacingToObject(me);
                        _bloodfangGUID = bloodfang->GetGUID();
                    }
                    _events.ScheduleEvent(EVENT_FORTESKI_YOUR_DOOM, 3000);
                    break;
                case EVENT_FORTESKI_YOUR_DOOM:
                    if (Creature* bloodfang = ObjectAccessor::GetCreature(*me, _bloodfangGUID))
                    {
                        me->SetFacingToObject(bloodfang);
                        if (bloodfang->AI())
                            bloodfang->AI()->Talk(TALK_BLOODFANG_YOUR_DOOM);
                        // Toss Bomb, done with its throw
                        bloodfang->HandleEmoteCommand(EMOTE_ONESHOT_ATTACK_THROWN);
                    }
                    if (Creature* bomb = me->SummonCreature(NPC_BOMB_MINE, BombMinePos, TEMPSUMMON_TIMED_DESPAWN, 20000))
                    {
                        bomb->SetReactState(REACT_PASSIVE);
                        bomb->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC | UNIT_FLAG_NOT_SELECTABLE);
                        _bombGUID = bomb->GetGUID();
                    }
                    _events.ScheduleEvent(EVENT_FORTESKI_TRAP, 2000);
                    break;
                case EVENT_FORTESKI_TRAP:
                    Talk(TALK_FORTESKI_TRAP);
                    _events.ScheduleEvent(EVENT_FORTESKI_RUN, 3000);
                    break;
                case EVENT_FORTESKI_RUN:
                    _creditGiven = true;
                    _events.CancelEvent(EVENT_FORTESKI_CHECK_PLAYER);
                    if (player)
                    {
                        Talk(TALK_FORTESKI_RUN, player->GetGUID());
                        player->GroupEventHappens(QUEST_NOWHERE_TO_RUN, me);
                    }
                    // Bloodfang slips away before the blast
                    if (Creature* bloodfang = ObjectAccessor::GetCreature(*me, _bloodfangGUID))
                        bloodfang->DespawnOrUnsummon(1500);
                    _events.ScheduleEvent(EVENT_FORTESKI_EXPLOSION, 4000);
                    break;
                case EVENT_FORTESKI_EXPLOSION:
                    if (Creature* bomb = ObjectAccessor::GetCreature(*me, _bombGUID))
                        bomb->CastSpell(bomb, SPELL_EXPLOSION_MINE, true);
                    // Once they have landed from the blast
                    _events.ScheduleEvent(EVENT_FORTESKI_DIE, 2500);
                    break;
                case EVENT_FORTESKI_DIE:
                {
                    // They come back shortly for the next player: 15 s corpse + 30 s respawn (MoP's values, unsourced)
                    Unit* killer = ObjectAccessor::GetCreature(*me, _bombGUID);
                    if (!killer)
                        killer = me;

                    for (Creature* trooper : GetTroopers())
                    {
                        trooper->SetReactState(REACT_AGGRESSIVE);
                        trooper->SetRespawnDelay(30);
                        trooper->SetCorpseDelay(15);
                        killer->Kill(trooper);
                    }
                    _trooperGUIDs.clear();

                    _escorting = false;
                    me->SetRespawnDelay(30);
                    me->SetCorpseDelay(15);
                    killer->Kill(me);
                    return;
                }
                default:
                    break;
            }
        }
    }

private:
    std::vector<Creature*> GetTroopers() const
    {
        std::vector<Creature*> troopers;
        for (ObjectGuid const& guid : _trooperGUIDs)
            if (Creature* trooper = ObjectAccessor::GetCreature(*me, guid))
                if (trooper->IsAlive())
                    troopers.push_back(trooper);
        return troopers;
    }

    void StartEscort(Player* player)
    {
        if (_escorting || me->isInCombat() || !me->IsAlive() || !player->IsAlive())
            return;

        _escorting = true;
        _creditGiven = false;
        _playerGUID = player->GetGUID();
        _events.Reset();

        // One escort at a time: nobody else can talk to him until it ends
        _npcFlags = me->GetUInt32Value(UNIT_FIELD_NPC_FLAGS);
        me->SetUInt32Value(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_NONE);
        me->SetReactState(REACT_PASSIVE);
        me->SetFacingToObject(player);
        Talk(TALK_FORTESKI_START, player->GetGUID());

        _trooperGUIDs.clear();
        std::list<Creature*> troopers;
        me->GetCreatureListWithEntryInGrid(troopers, NPC_VETERAN_FORSAKEN_TROOPER, 30.0f);
        for (Creature* trooper : troopers)
        {
            if (!trooper->IsAlive() || trooper->isInCombat())
                continue;

            trooper->SetReactState(REACT_PASSIVE);
            _trooperGUIDs.push_back(trooper->GetGUID());
        }

        _events.ScheduleEvent(EVENT_FORTESKI_CHECK_PLAYER, 1000);
        _events.ScheduleEvent(EVENT_FORTESKI_ONWARD, 4000);
    }

    // Everyone walks back without the explosion, and the quest can be started again by talking to him
    void ResetEscort()
    {
        _escorting = false;
        _events.Reset();
        DespawnTrap();

        for (Creature* trooper : GetTroopers())
        {
            trooper->SetReactState(REACT_AGGRESSIVE);
            trooper->GetMotionMaster()->Clear();
            trooper->GetMotionMaster()->MoveTargetedHome();
        }
        _trooperGUIDs.clear();

        if (me->IsAlive())
        {
            if (_npcFlags)
                me->SetUInt32Value(UNIT_FIELD_NPC_FLAGS, _npcFlags);
            me->GetMotionMaster()->Clear();
            me->GetMotionMaster()->MoveTargetedHome();
            Reset();
        }
    }

    void DespawnTrap()
    {
        if (Creature* bloodfang = ObjectAccessor::GetCreature(*me, _bloodfangGUID))
            bloodfang->DespawnOrUnsummon();
        if (Creature* bomb = ObjectAccessor::GetCreature(*me, _bombGUID))
            bomb->DespawnOrUnsummon();
        _bloodfangGUID.Clear();
        _bombGUID.Clear();
    }

    EventMap _events;
    ObjectGuid _playerGUID;
    ObjectGuid _bloodfangGUID;
    ObjectGuid _bombGUID;
    std::vector<ObjectGuid> _trooperGUIDs;
    bool _escorting;
    bool _creditGiven;
    uint32 _npcFlags;
};

enum WatersRunRed
{
    POINT_WORGEN_SHORE                          = 1,

    WORGEN_SWIMMER_CORPSE_DELAY                 = 5,    // seconds; + spawntimesecs 10 = back about 15 s after a kill or a landing (MoP's pace)
    WORGEN_SWIMMER_MAX_START_DELAY              = 8000  // ms; up to 8 swimmers share a start point and a path: a random wait spreads them out (ours)
};

// 45270 - Hillsbrad Worgen
// The Waters Run Red...: the worgen swim across Lordamere Lake towards the Horde Cannons. Each spawn with a waypoint_data path
// (creature_addon.path_id) swims it once in straight lines, without pathfinding (a path laid on the water's surface drops a
// swimmer under it), and disappears on reaching the shore to start again about 15 seconds later; a killed one is back as soon.
// Legion's SmartAI has no corpse-delay action and the default corpse decay (60 s) made every cycle over a minute long.
// After a fight it swims home to its start and sets off again. Each start (spawn, respawn, after a fight) waits a random 0-8 s,
// so the swimmers that share a sniffed path don't swim stacked in one model. A 45270 spawned without a path just fights.
struct npc_silverpine_hillsbrad_worgen_swimmer : public ScriptedAI
{
    npc_silverpine_hillsbrad_worgen_swimmer(Creature* creature) : ScriptedAI(creature), _swimming(false), _startDelay(urand(0, WORGEN_SWIMMER_MAX_START_DELAY))
    {
        me->SetCorpseDelay(WORGEN_SWIMMER_CORPSE_DELAY);
    }

    void Reset() override
    {
        _swimming = false;
        _startDelay = urand(0, WORGEN_SWIMMER_MAX_START_DELAY);
        me->SetCorpseDelay(WORGEN_SWIMMER_CORPSE_DELAY);
    }

    void EnterCombat(Unit* /*who*/) override
    {
        _swimming = false;
    }

    void MovementInform(uint32 type, uint32 pointId) override
    {
        if (type == POINT_MOTION_TYPE && pointId == POINT_WORGEN_SHORE && _swimming)
            me->DespawnOrUnsummon(1000);
    }

    void UpdateAI(uint32 diff) override
    {
        if (!UpdateVictim())
        {
            if (!_swimming && me->IsAlive() && me->GetMotionMaster()->GetCurrentMovementGeneratorType() == IDLE_MOTION_TYPE)
            {
                if (_startDelay > diff)
                    _startDelay -= diff;
                else
                    StartSwim();
            }
            return;
        }

        DoMeleeAttackIfReady();
    }

private:
    void StartSwim()
    {
        uint32 pathId = me->GetWaypointPath();
        if (!pathId)
            return;

        WaypointPath const* path = sWaypointMgr->GetPath(pathId);
        if (!path || path->empty())
            return;

        // The spline starts where the worgen is; repeated sniffed points would make a zero-length segment
        Movement::PointsArray points;
        points.push_back(G3D::Vector3(me->GetPositionX(), me->GetPositionY(), me->GetPositionZ()));
        for (WaypointData const& node : *path)
        {
            G3D::Vector3 point(node.x, node.y, node.z);
            if ((point - points.back()).length() >= 1.0f)
                points.push_back(point);
        }

        if (points.size() < 2)
            return;

        _swimming = true;
        Movement::MoveSplineInit init(*me);
        init.MovebyPath(points);
        init.SetWalk(false);
        me->GetMotionMaster()->LaunchMoveSpline(std::move(init), POINT_WORGEN_SHORE, MOTION_SLOT_ACTIVE, POINT_MOTION_TYPE);
    }

    bool _swimming;
    uint32 _startDelay;
};

void AddSC_silverpine_sepulcher()
{
    RegisterCreatureAI(npc_silverpine_master_forteski);
    RegisterCreatureAI(npc_silverpine_hillsbrad_worgen_swimmer);
}
