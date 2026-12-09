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
SDName: Orgrimmar
SD%Complete: 0
SDComment: Quest support:
SDCategory: Orgrimmar
EndScriptData */

/* ContentData
EndContentData */

#include "ScriptMgr.h"
#include "ScriptedCreature.h"
#include "ScriptedGossip.h"

// --- 26294 Weapons of Mass Dysfunction (Azshara port, section S-Dc) ---

#include "CreatureTextMgr.h"
#include "GameTime.h"
#include "MotionMaster.h"
#include "MoveSpline.h"
#include "ObjectAccessor.h"
#include "Player.h"
#include "SpellInfo.h"
#include "TaskScheduler.h"
#include <algorithm>
#include <list>
#include <vector>

// Orgrimmar, west of the Valley of Strength: three Hellscream Demolishers, each with its Chief Engineer standing 5-7 yd
// away. The quest belongs to the Twilight Highlands mobilization (Azshara's port) and blocks that chain at step 2.
// One shared scene, personal credit (dossier D, event brief E-26294; MoP research D3 claims 1-13).
enum OrgrimmarWeaponsOfMassDysfunction
{
    QUEST_WEAPONS_OF_MASS_DYSFUNCTION   = 26294,

    NPC_HELLSCREAM_DEMOLISHER           = 42673,
    NPC_CHIEF_ENGINEER                  = 42671,
    NPC_GOBLIN_SIEGEWORKER              = 42650,
    NPC_CREDIT_FAULTY_DEMOLISHER        = 42674, // objective 267553 "Faulty Demolisher Discovered"
    NPC_CREDIT_ENGINEER_DISCIPLINED     = 42675, // objective 267554 "Chief Engineer Disciplined"

    SPELL_INSPECTION                    = 79545, // spellclick of 42673: 3 s cast, dummy on the nearest demolisher (conditions)
    SPELL_DISCIPLINE                    = 79568, // spellclick of 42671: knockback 25/25 on the nearest engineer (conditions)

    // creature_text 42671 (broadcast texts 42555-42568)
    TEXT_ENGINEER_FIRST_INSPECTION      = 0,
    TEXT_ENGINEER_SECOND_INSPECTION     = 2,  // each working pair says its group and the next one
    TEXT_ENGINEER_FAULTY_INSPECTION     = 4,
    TEXT_ENGINEER_PLEAD_FIRST           = 5,
    TEXT_ENGINEER_PLEAD_LAST            = 11,
    TEXT_ENGINEER_RUNS_OFF              = 12,
    // creature_text 42650 (broadcast texts 42587, 42589, 42590)
    TEXT_SIEGEWORKER_COUNT              = 3,

    GUID_INSPECTED_WORKING_FIRST        = 1,  // SetGUID ids: the inspecting player, sent by the demolisher
    GUID_INSPECTED_WORKING_SECOND       = 2,
    GUID_INSPECTED_FAULTY               = 3,

    POINT_ENGINEER_RUN_OFF              = 1,
    POINT_SIEGEWORKER_REPAIR            = 2,

    EMOTE_SIEGEWORKER_REPAIR            = EMOTE_STATE_USE_STANDING,
};

// The three demolishers' spawn spots (both TDBs and world_legion, guids 265046 / 265060 / 265054 today). A demolisher is
// told apart by its spawn spot, not its guid, so a guid renumbering keeps the scene; one standing elsewhere is logged.
// The faulty one stands nearest the city centre and farthest from Glibbs; the first working one beside Glibbs.
static Position const FAULTY_DEMOLISHER_SPOT        = { 2392.98f, -4796.82f, 126.877f };
static Position const FIRST_DEMOLISHER_SPOT         = { 2446.89f, -4832.60f, 131.604f };
static Position const SECOND_DEMOLISHER_SPOT        = { 2402.27f, -4807.13f, 127.067f };
static constexpr float DEMOLISHER_SPOT_TOLERANCE    = 5.0f;
static constexpr float ENGINEER_PAIR_RANGE          = 10.0f; // engineers stand 5.3-6.7 yd from their demolisher, 18+ from another
static constexpr float SIEGEWORKER_CALL_RANGE       = 30.0f;
static constexpr uint32 SIEGEWORKER_CALL_COUNT      = 3;
static constexpr float ENGINEER_RUN_OFF_DISTANCE    = 30.0f;
static constexpr uint32 FAULTY_RESPAWN_SECONDS      = 120;   // both TDBs; "wait a minute or two"
static constexpr uint32 FAULTY_CORPSE_MS            = 60000;
static constexpr uint32 ENGINEER_PUNTED_DESPAWN_MS  = 10000;
static constexpr uint32 ENGINEER_RUN_OFF_DESPAWN_MS = 5000;
static constexpr uint32 SIEGEWORKER_REPAIR_MS       = 8000;  // from the call: at the wreck, tinkering
static constexpr uint32 SIEGEWORKER_HOME_MS         = 30000; // from the call: back to their spots

enum OrgrimmarWeaponsOfMassDysfunctionGroups
{
    GROUP_ENGINEER_WORKING = 1,
};

// Hellscream Demolisher 42673. A player's Inspection (79545, cast through the spellclick) hits it. A working demolisher
// lets its engineer boast (6 s before the next inspection is heard); the faulty one has its engineer say his line, falls
// apart 2.5 s later (it dies: the wreck lies there for a minute) and credits every player whose inspection landed in
// those 2.5 s. It is back 120 s after the fall, whatever the spawn row says.
struct npc_orgrimmar_hellscream_demolisher : public ScriptedAI
{
    enum class Role { Unknown, Faulty, FirstWorking, SecondWorking };

    explicit npc_orgrimmar_hellscream_demolisher(Creature* creature) : ScriptedAI(creature) { }

    void Reset() override
    {
        if (_role == Role::Unknown)
        {
            float x, y, z;
            me->GetRespawnPosition(x, y, z);
            Position const spawn = { x, y, z };
            if (spawn.GetExactDist2d(&FAULTY_DEMOLISHER_SPOT) <= DEMOLISHER_SPOT_TOLERANCE)
                _role = Role::Faulty;
            else if (spawn.GetExactDist2d(&FIRST_DEMOLISHER_SPOT) <= DEMOLISHER_SPOT_TOLERANCE)
                _role = Role::FirstWorking;
            else
            {
                _role = Role::SecondWorking;
                if (spawn.GetExactDist2d(&SECOND_DEMOLISHER_SPOT) > DEMOLISHER_SPOT_TOLERANCE)
                    TC_LOG_ERROR("scripts", "npc_orgrimmar_hellscream_demolisher: spawn " UI64FMTD " stands at (%.2f, %.2f), at none of the three known spots: it plays a working demolisher; quest 26294 needs the faulty one at (%.2f, %.2f)",
                        me->GetDBTableGUIDLow(), x, y, FAULTY_DEMOLISHER_SPOT.GetPositionX(), FAULTY_DEMOLISHER_SPOT.GetPositionY());
            }
        }

        me->SetReactState(REACT_PASSIVE);
        _scheduler.CancelAll();
        _busy = false;
        _inspectors.clear();
    }

    void SpellHit(Unit* caster, SpellInfo const* spell) override
    {
        if (spell->Id != SPELL_INSPECTION || !me->IsAlive() || !caster)
            return;

        Player* player = caster->ToPlayer();
        if (!player)
            return;

        if (_busy)
        {
            // a second inspection while the faulty one is coming apart still discovers it
            if (!_inspectors.empty())
                _inspectors.insert(player->GetGUID());
            return;
        }

        _busy = true;
        Creature* engineer = GetEngineer();

        if (!IsFaulty())
        {
            if (engineer && engineer->IsAIEnabled)
                engineer->AI()->SetGUID(player->GetGUID(), _role == Role::FirstWorking ? GUID_INSPECTED_WORKING_FIRST : GUID_INSPECTED_WORKING_SECOND);
            _scheduler.Schedule(Seconds(6), [this](TaskContext /*context*/) { _busy = false; });
            return;
        }

        _inspectors.insert(player->GetGUID());
        if (engineer && engineer->IsAIEnabled)
            engineer->AI()->SetGUID(player->GetGUID(), GUID_INSPECTED_FAULTY);

        _scheduler.Schedule(Milliseconds(2500), [this](TaskContext /*context*/)
        {
            for (ObjectGuid const& guid : _inspectors)
                if (Player* inspector = ObjectAccessor::GetPlayer(*me, guid))
                    if (inspector->GetQuestStatus(QUEST_WEAPONS_OF_MASS_DYSFUNCTION) == QUEST_STATUS_INCOMPLETE)
                        inspector->KilledMonsterCredit(NPC_CREDIT_FAULTY_DEMOLISHER);
            _inspectors.clear();
            me->Kill(me);
        });
    }

    void JustDied(Unit* /*killer*/) override
    {
        if (IsFaulty())
            me->DespawnOrUnsummon(FAULTY_CORPSE_MS, Seconds(FAULTY_RESPAWN_SECONDS - FAULTY_CORPSE_MS / IN_MILLISECONDS));
    }

    void UpdateAI(uint32 diff) override
    {
        _scheduler.Update(diff);
    }

private:
    bool IsFaulty() const { return _role == Role::Faulty; }

    // The engineer of this pair: the one found nearest at the first inspection, wherever a punt has thrown him since.
    Creature* GetEngineer()
    {
        if (Creature* engineer = ObjectAccessor::GetCreature(*me, _engineer))
            if (engineer->IsAlive())
                return engineer;

        if (Creature* engineer = me->FindNearestCreature(NPC_CHIEF_ENGINEER, ENGINEER_PAIR_RANGE))
        {
            _engineer = engineer->GetGUID();
            return engineer;
        }
        return nullptr;
    }

    TaskScheduler _scheduler;
    Role _role = Role::Unknown;
    ObjectGuid _engineer;
    GuidSet _inspectors;
    bool _busy = false;
};

// Chief Engineer 42671. Not clickable at rest. A working pair's engineer says his two lines, 3 s apart, and can be
// punted (79568, no credit) for 30 s; after a punt he walks back. The faulty pair's engineer says "Ready for inspection!
// ...Be gentle.", and when his demolisher falls apart he cowers, becomes clickable and pleads, a line every 4 s. A punt
// in that window credits the punter, sends the nearest idle Goblin Siegeworkers to the wreck and ends the pleading; he
// stays clickable (anyone may punt him again, for credit) and is gone 10 s later. Unpunished, after his last line he takes
// off running and is gone. Either way he is back with his demolisher, 120 s after its fall.
struct npc_orgrimmar_chief_engineer : public ScriptedAI
{
    enum class Scene { Idle, Working, Pleading, Punted, RunningOff };

    explicit npc_orgrimmar_chief_engineer(Creature* creature) : ScriptedAI(creature) { }

    void Reset() override
    {
        me->SetReactState(REACT_PASSIVE);
        me->RemoveFlag(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_SPELLCLICK);
        me->SetUInt32Value(UNIT_FIELD_EMOTE_STATE, EMOTE_ONESHOT_NONE);
        _scheduler.CancelAll();
        _scene = Scene::Idle;
        _fallTime = 0;
        _pleadLine = TEXT_ENGINEER_PLEAD_FIRST;
        _siegeworkersCalled = false;
    }

    void SetGUID(ObjectGuid const& guid, int32 id) override
    {
        switch (id)
        {
            case GUID_INSPECTED_WORKING_FIRST:
            case GUID_INSPECTED_WORKING_SECOND:
            {
                if (_scene != Scene::Idle && _scene != Scene::Working)
                    return;

                uint8 const line = id == GUID_INSPECTED_WORKING_FIRST ? TEXT_ENGINEER_FIRST_INSPECTION : TEXT_ENGINEER_SECOND_INSPECTION;
                _scene = Scene::Working;
                _scheduler.CancelGroup(GROUP_ENGINEER_WORKING);
                Talk(line, guid);
                me->SetFlag(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_SPELLCLICK);
                _scheduler.Schedule(Seconds(3), GROUP_ENGINEER_WORKING, [this, line, guid](TaskContext /*context*/)
                {
                    Talk(line + 1, guid);
                });
                _scheduler.Schedule(Seconds(30), GROUP_ENGINEER_WORKING, [this](TaskContext /*context*/)
                {
                    me->RemoveFlag(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_SPELLCLICK);
                    _scene = Scene::Idle;
                    WalkHomeIfAway();
                });
                break;
            }
            case GUID_INSPECTED_FAULTY:
            {
                if (_scene == Scene::Pleading || _scene == Scene::Punted || _scene == Scene::RunningOff)
                    return;

                _scheduler.CancelAll();
                me->RemoveFlag(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_SPELLCLICK);
                _scene = Scene::Pleading;
                _talkTarget = guid;
                Talk(TEXT_ENGINEER_FAULTY_INSPECTION, guid);
                // the demolisher falls apart 2.5 s after the inspection (npc_orgrimmar_hellscream_demolisher)
                _scheduler.Schedule(Milliseconds(2500), [this](TaskContext context)
                {
                    if (!_fallTime)
                    {
                        _fallTime = GameTime::GetGameTime();
                        me->SetUInt32Value(UNIT_FIELD_EMOTE_STATE, EMOTE_STATE_COWER);
                        me->SetFlag(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_SPELLCLICK);
                    }

                    if (_pleadLine <= TEXT_ENGINEER_PLEAD_LAST)
                    {
                        Talk(_pleadLine++, _talkTarget);
                        context.Repeat(Seconds(4));
                        return;
                    }

                    RunOff();
                });
                break;
            }
            default:
                break;
        }
    }

    void SpellHit(Unit* caster, SpellInfo const* spell) override
    {
        if (spell->Id != SPELL_DISCIPLINE || !caster || !me->IsAlive())
            return;

        Player* player = caster->ToPlayer();
        if (!player)
            return;

        // the knockback itself is the spell's; only the faulty engineer's punt after the fall counts
        if (!_fallTime || (_scene != Scene::Pleading && _scene != Scene::Punted))
            return;

        if (player->GetQuestStatus(QUEST_WEAPONS_OF_MASS_DYSFUNCTION) == QUEST_STATUS_INCOMPLETE)
            player->KilledMonsterCredit(NPC_CREDIT_ENGINEER_DISCIPLINED);

        if (_scene == Scene::Punted)
            return;

        _scene = Scene::Punted;
        _scheduler.CancelAll();
        CallSiegeworkers(player);
        DespawnUntilDemolisherIsBack(ENGINEER_PUNTED_DESPAWN_MS);
    }

    void MovementInform(uint32 type, uint32 /*id*/) override
    {
        // landed after a punt: a working pair's engineer walks back to his demolisher
        if (type != EFFECT_MOTION_TYPE || (_scene != Scene::Idle && _scene != Scene::Working))
            return;

        _scheduler.Schedule(Seconds(2), [this](TaskContext /*context*/)
        {
            if (_scene == Scene::Idle || _scene == Scene::Working)
                WalkHomeIfAway();
        });
    }

    void UpdateAI(uint32 diff) override
    {
        _scheduler.Update(diff);
    }

private:
    void WalkHomeIfAway()
    {
        if (me->GetDistance(me->GetHomePosition()) > 1.0f && me->movespline->Finalized())
            me->GetMotionMaster()->MoveTargetedHome();
    }

    void RunOff()
    {
        _scene = Scene::RunningOff;
        me->RemoveFlag(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_SPELLCLICK);
        me->SetUInt32Value(UNIT_FIELD_EMOTE_STATE, EMOTE_ONESHOT_NONE);
        Talk(TEXT_ENGINEER_RUNS_OFF, _talkTarget);

        // away from the wreck (ours: the sources say only that he runs off and is gone)
        float angle = me->GetOrientation() + float(M_PI);
        if (Creature* wreck = me->FindNearestCreature(NPC_HELLSCREAM_DEMOLISHER, ENGINEER_PAIR_RANGE, false))
            angle = wreck->GetAngle(me);

        float x, y, z;
        me->GetNearPoint(me, x, y, z, 0.0f, ENGINEER_RUN_OFF_DISTANCE, angle);
        me->SetWalk(false);
        me->GetMotionMaster()->MovePoint(POINT_ENGINEER_RUN_OFF, x, y, z);
        DespawnUntilDemolisherIsBack(ENGINEER_RUN_OFF_DESPAWN_MS);
    }

    // gone after delayMs, back when the faulty demolisher is (FAULTY_RESPAWN_SECONDS after its fall)
    void DespawnUntilDemolisherIsBack(uint32 delayMs)
    {
        time_t const goneAt = GameTime::GetGameTime() + delayMs / IN_MILLISECONDS;
        time_t const backAt = _fallTime + FAULTY_RESPAWN_SECONDS;
        uint32 const respawn = backAt > goneAt + 5 ? uint32(backAt - goneAt) : 5;
        me->DespawnOrUnsummon(delayMs, Seconds(respawn));
    }

    // "We'll get right on this, sir!": the nearest Goblin Siegeworkers who stand idle run to the wreck, tinker at it and
    // go back to their spots. Path walkers keep their paths.
    void CallSiegeworkers(Player* player)
    {
        if (_siegeworkersCalled)
            return;
        _siegeworkersCalled = true;

        WorldObject* site = me->FindNearestCreature(NPC_HELLSCREAM_DEMOLISHER, ENGINEER_PAIR_RANGE * 2, false);
        if (!site)
            return;

        std::list<Creature*> found;
        site->GetCreatureListWithEntryInGrid(found, NPC_GOBLIN_SIEGEWORKER, SIEGEWORKER_CALL_RANGE);
        std::vector<Creature*> workers;
        for (Creature* worker : found)
            if (worker->IsAlive() && !worker->isInCombat() && worker->GetMotionMaster()->GetCurrentMovementGeneratorType() == IDLE_MOTION_TYPE)
                workers.push_back(worker);

        std::sort(workers.begin(), workers.end(), [site](Creature* a, Creature* b) { return site->GetExactDist2dSq(*a) < site->GetExactDist2dSq(*b); });
        if (workers.size() > SIEGEWORKER_CALL_COUNT)
            workers.resize(SIEGEWORKER_CALL_COUNT);

        std::vector<uint8> lines;
        for (uint8 i = 0; i < TEXT_SIEGEWORKER_COUNT; ++i)
            lines.push_back(i);
        Trinity::Containers::RandomShuffle(lines);

        for (size_t i = 0; i < workers.size(); ++i)
        {
            Creature* worker = workers[i];
            sCreatureTextMgr->SendChat(worker, lines[i % lines.size()], player->GetGUID());

            float x, y, z;
            site->GetNearPoint(worker, x, y, z, 0.0f, 5.0f, site->GetAngle(worker) + float(i) * 0.6f);
            worker->SetWalk(false);
            worker->GetMotionMaster()->MovePoint(POINT_SIEGEWORKER_REPAIR, x, y, z);

            // the events live in the worker's own list and die with it
            worker->AddDelayedEvent(SIEGEWORKER_REPAIR_MS, [worker]() -> void
            {
                if (worker->IsInWorld() && worker->IsAlive() && !worker->isInCombat() && worker->movespline->Finalized())
                    worker->SetUInt32Value(UNIT_FIELD_EMOTE_STATE, EMOTE_SIEGEWORKER_REPAIR);
            });
            worker->AddDelayedEvent(SIEGEWORKER_HOME_MS, [worker]() -> void
            {
                if (!worker->IsInWorld() || !worker->IsAlive() || worker->isInCombat())
                    return;
                worker->SetUInt32Value(UNIT_FIELD_EMOTE_STATE, EMOTE_ONESHOT_NONE);
                worker->GetMotionMaster()->MoveTargetedHome();
            });
        }
    }

    TaskScheduler _scheduler;
    Scene _scene = Scene::Idle;
    ObjectGuid _talkTarget;
    time_t _fallTime = 0;
    uint8 _pleadLine = TEXT_ENGINEER_PLEAD_FIRST;
    bool _siegeworkersCalled = false;
};

// --- end 26294 ---

void AddSC_orgrimmar()
{
    // --- 26294 Weapons of Mass Dysfunction ---
    RegisterCreatureAI(npc_orgrimmar_hellscream_demolisher);
    RegisterCreatureAI(npc_orgrimmar_chief_engineer);
}
