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

/* Durotar: Riding On wolf ride, Northwatch Lug caravans, The Wolf fable, Message for Garrosh raptor ride
 *
 * Breaking the Chain (25167)      the Northwatch Lugs carry their supply crates in from the shore
 * The Wolf and The Kodo (25205)   Shin Stonepillar's fable, lived through as The Wolf
 *
 * Riding On (25171) and Message for Garrosh (25267) are rides in data only (SmartAI and spells); the rest of Durotar's scripts
 * are in zone_durotar.cpp and zone_durotar_events.cpp.
 */

#include "ScriptMgr.h"
#include "ScriptedCreature.h"
#include "SpellScript.h"
#include "Player.h"
#include "Map.h"
#include "MotionMaster.h"
#include "TemporarySummon.h"
#include "Vehicle.h"
#include "CombatAI.h"
#include "ScriptedGossip.h"
#include "SpellAuras.h"
#include "SpellAuraEffects.h"
#include "WorldSession.h"
#include "../../EasternKingdoms/Zones/zone_hillsbrad_scene.h"   // TalkToPlayer: a line to one player only (Legion's creature_text has no personal range)
#include <algorithm>
#include <cmath>
#include <iterator>
#include <vector>

namespace
{

/* Breaking the Chain (25167): npc_northwatch_caravan_spawner, npc_northwatch_caravan
 *
 * Sourced: Wowhead 25167 2010-11-23 [+3] "Northwatch Lug's will spawn carrying a crate", 2010-12-12 [+4] "they spawn from two
 * places ... go for the crates first (if you're ranged)"; warcraft.wiki.gg Notes "the Northwatch Lugs spawn at regular intervals. If
 * left unmolested, they will form a chain of mobs between the spawn point and the encampments in Northwatch Foothold ... coming three
 * to a crate"; 2012-08-31 [+1] on 39245 (attacked lugs chase, then stay where they stopped). The data (7.3.5 DB2, unchanged from
 * 5.4.8): 73691 / 73736 / 73737 Summon Northwatch Caravan A / B / C (39244 / 39318 / 39319, SummonProperties 64 = wild); the
 * caravans are invisible walkers (VehicleId 680 / 684 / 685): seats 7603 7604 7607 (A), 7615 (B), 7617 7621 (C) carry the lugs and
 * 7605 / 7616 / 7619 sit 0.47 higher: the crate on top. Both TDBs (and Legion before this port) spawn the lugs and crates as static
 * groups (1, 2 or 3 lugs under a crate) along the way: snapshots of the caravans of all three kinds; the routes follow MoP's 17
 * sniffed caravan paths: B from the northern spawner east and then west to the camp of the Valley of Trials plan, A and C from the
 * two southern spawners up the ridge to the camp of the Orgrimmar plan.
 *
 * Ours (as MoP 5077c048): the timings (a caravan every 14-18 s from each spawner, at most 11 alive each, routes filled at once when
 * the first player comes within 300 yd, nothing new after 60 s without one), the few route points between the sniffed pieces, what
 * happens when a caravan is attacked (it stops, the lugs set the crate down and fight; what is left is cleared once nothing of it
 * is in combat for 30 s, or 90 s while the crate is still alive), the lugs' places when they put the crate down, and despawning at
 * the camp. Not built: the old beta note (2010-10-31) and 2012-03-16 [+1] that a crate falling off its seat crushes its carriers.
 *
 * Legion (checked in its code):
 * - The lugs and the crate are the caravans' vehicle_template_accessory rows (minion 0, summon type 1 = timed out of combat or
 *   dead, 600 s: SQL 2026_12_03_17). Vehicle::InstallAccessory seats them through HandleSpellClick (no RecAura on these vehicles);
 *   SpellClickInfo::IsFitToRequirements lets any creature clicker through, and VehicleJoinEvent::Execute replaces the row's
 *   offsets (transport.Pos) with the seat's attachment, so the row offsets (x10 of the attachment) are never used.
 * - A minion accessory would be unsummoned as soon as it leaves its seat (Unit::_ExitVehicle, UNIT_MASK_ACCESSORY), and only
 *   minions are re-installed on an evade: minion 0 keeps the lugs alive off the caravan and nothing re-boards.
 * - The exit spot: Legion asks the vehicle's AI CalcExitVehiclePos(pos) without the seat, from inside ExitVehicle (the aura removal
 *   runs _ExitVehicle at once), so the caravan sets the spot for the passenger it is letting out just before.
 */
enum BreakingTheChain
{
    NPC_NORTHWATCH_CARAVAN_A            = 39244,
    NPC_NORTHWATCH_CARAVAN_B            = 39318,
    NPC_NORTHWATCH_CARAVAN_C            = 39319,

    DATA_CARAVAN_NEXT_POINT             = 1,
    POINT_CARAVAN_ROUTE                 = 1,        // + route index

    CARAVAN_MAX_SEATS                   = 4,
    CARAVAN_MAX_ALIVE_PER_SPAWNER       = 11,       // ~160 s on the way / ~16 s apart, so the cap only bites when caravans are held up
    CARAVAN_INTERVAL_MIN_MS             = 14 * IN_MILLISECONDS,
    CARAVAN_INTERVAL_MAX_MS             = 18 * IN_MILLISECONDS,
    CARAVAN_SPAWNER_CHECK_MS            = 5 * IN_MILLISECONDS,
    CARAVAN_SPAWNER_IDLE_MS             = 60 * IN_MILLISECONDS,
    CARAVAN_CHECK_MS                    = 250,
    CARAVAN_COLLECT_MS                  = 3 * IN_MILLISECONDS,
    CARAVAN_CLEAR_AFTER_FIGHT_MS        = 30 * IN_MILLISECONDS,     // nothing of it in combat for this long
    CARAVAN_CLEAR_CRATE_LEFT_MS         = 90 * IN_MILLISECONDS,     // the same while the crate is still alive (time to destroy it)
    CARAVAN_CLEAR_LAST_RESORT_MS        = 540 * IN_MILLISECONDS,    // a crate left in combat (NullCreatureAI never evades)
    CARAVAN_WALK_LIMIT_MS               = 600 * IN_MILLISECONDS     // a caravan that never arrives (stuck) is cleared with its load
};

float const CaravanPlayerRange = 300.0f;            // most of the routes (Sen'jin's hub is ~314 yd away and does not wake them)

struct CaravanSeat
{
    int8 SeatId;
    bool IsCrate;
    float Forward, Left;                            // where a lug puts the crate down and stands, from the caravan's centre
};

struct CaravanRoute
{
    uint32 Entry;
    Position Spawner;                               // the Northwatch Caravan Spawner A (39255) this caravan starts from
    Position const* Points;
    size_t Count;
    float SeedSpacing;                              // yd between caravans when a route is filled at once (interval x walk speed)
    CaravanSeat Seats[CARAVAN_MAX_SEATS];
    size_t SeatCount;
};

// A: three lugs and the crate, from the southern spawner to the Orgrimmar plan's camp (398 yd, walk 2.5 yd/s: ~160 s)
Position const CaravanRouteA[] =
{
    { -1061.00f, -4733.00f, 16.50f },   // MoP caravan 252830's sniffed path
    { -1030.65f, -4724.10f, 14.68f },   // TDB group 309485 (2x 39249, 39245, crate)
    { -1021.23f, -4720.60f, 15.19f },   // TDB group 308283 (the same)
    { -1012.67f, -4712.58f, 16.48f },   // 252818 (A)
    { -1006.66f, -4705.92f, 17.64f },
    { -1001.35f, -4698.66f, 19.58f },
    { -995.45f, -4690.59f, 22.50f },
    { -992.30f, -4686.31f, 24.09f },
    { -984.22f, -4679.60f, 26.42f },    // 252814 (C)
    { -982.75f, -4671.74f, 27.65f },
    { -980.36f, -4658.97f, 28.98f },
    { -977.29f, -4642.40f, 29.73f },
    { -978.90f, -4625.00f, 25.46f },    // ours, between two sniffed pieces
    { -980.37f, -4609.93f, 25.59f },    // 252768 (C)
    { -983.36f, -4584.47f, 26.80f },
    { -985.51f, -4566.62f, 25.70f },
    { -996.05f, -4562.85f, 25.94f },    // 252758 (A)
    { -999.38f, -4529.25f, 25.86f },
    { -1009.25f, -4516.66f, 25.44f },   // 252772 / 252791 (A)
    { -1020.68f, -4502.05f, 25.75f },
    { -1019.30f, -4463.00f, 31.35f },   // ours, over the rise
    { -1016.21f, -4423.52f, 26.16f },   // 252743 (A)
    { -1001.40f, -4419.92f, 27.49f },
    { -993.23f, -4419.83f, 29.26f },    // the end of 252743's path, beside the camp
};

// C: two lugs and the crate, from the middle spawner, joining A's way (398 yd, ~160 s)
Position const CaravanRouteC[] =
{
    { -1045.07f, -4722.71f, 16.17f },   // 252826 (C)
    { -1022.15f, -4713.33f, 16.47f },   // TDB group 309473 (2x 39245, crate)
    { -1012.67f, -4712.58f, 16.48f },
    { -1006.66f, -4705.92f, 17.64f },
    { -1001.35f, -4698.66f, 19.58f },
    { -995.45f, -4690.59f, 22.50f },
    { -992.30f, -4686.31f, 24.09f },
    { -984.22f, -4679.60f, 26.42f },
    { -982.75f, -4671.74f, 27.65f },
    { -980.36f, -4658.97f, 28.98f },
    { -977.29f, -4642.40f, 29.73f },
    { -978.90f, -4625.00f, 25.46f },
    { -980.37f, -4609.93f, 25.59f },
    { -983.36f, -4584.47f, 26.80f },
    { -985.51f, -4566.62f, 25.70f },
    { -987.17f, -4536.44f, 25.80f },    // 252754 (C)
    { -1009.25f, -4516.66f, 25.44f },
    { -1020.68f, -4502.05f, 25.75f },
    { -1019.30f, -4463.00f, 31.35f },
    { -1016.21f, -4423.52f, 26.16f },
    { -1001.40f, -4419.92f, 27.49f },
    { -993.23f, -4419.83f, 29.26f },
};

// B: one lug and the crate, from the northern spawner to the Valley of Trials plan's camp (221 yd, walk 1.5 yd/s: ~150 s)
Position const CaravanRouteB[] =
{
    { -1066.67f, -4696.88f, 17.08f },   // 252777 (B)
    { -1060.42f, -4700.00f, 17.49f },
    { -1040.85f, -4700.11f, 17.34f },   // 252823 (B)
    { -1028.92f, -4698.90f, 20.14f },   // 252764 (B)
    { -1017.01f, -4697.66f, 21.59f },
    { -1002.84f, -4684.58f, 25.06f },   // 252809 (B)
    { -997.43f, -4677.05f, 26.82f },
    { -991.83f, -4668.00f, 28.13f },
    { -984.47f, -4652.23f, 30.38f },    // TDB group 308279 (39249, crate)
    { -979.50f, -4637.50f, 25.59f },    // ours, down the slope
    { -993.19f, -4615.53f, 25.73f },    // 252748 (B)
    { -1010.92f, -4603.45f, 25.73f },
    { -1034.08f, -4598.88f, 25.63f },   // 252796 (B)
    { -1057.25f, -4598.04f, 25.82f },   // the end of 252796's path, beside the camp
};

// The spawners are Legion's 80438 (A), 80435 (B) and 80436 (C), at MoP's and both TDBs' spots
CaravanRoute const CaravanRoutes[] =
{
    { NPC_NORTHWATCH_CARAVAN_A, { -1066.41f, -4733.66f, 16.58f, 0.02f }, CaravanRouteA, std::size(CaravanRouteA), 40.0f,
        { { 0, false, 0.0f, 1.8f }, { 1, false, -1.2f, -1.0f }, { 2, true, 0.0f, 0.0f }, { 3, false, 1.1f, -1.0f } }, 4 },
    { NPC_NORTHWATCH_CARAVAN_B, { -1070.25f, -4698.30f, 16.81f, 6.11f }, CaravanRouteB, std::size(CaravanRouteB), 24.0f,
        { { 0, false, -1.5f, 0.0f }, { 1, true, 0.0f, 0.0f } }, 2 },   // both seats are at 0/0: the lug steps back from the crate (ours)
    { NPC_NORTHWATCH_CARAVAN_C, { -1069.62f, -4716.30f, 16.66f, 0.73f }, CaravanRouteC, std::size(CaravanRouteC), 40.0f,
        { { 0, false, 0.0f, 1.8f }, { 1, false, 0.0f, -1.8f }, { 2, true, 0.0f, 0.0f } }, 3 },
};

CaravanRoute const* GetCaravanRouteByEntry(uint32 entry)
{
    for (CaravanRoute const& route : CaravanRoutes)
        if (route.Entry == entry)
            return &route;
    return nullptr;
}

// 39244 / 39318 / 39319 - Northwatch Caravan A / B / C: an invisible walker carrying its lugs and crate (vehicle_template_accessory,
// seated by the core when the caravan appears) along its route. A caravan is attacked when any of its lugs or its crate is in combat,
// hurt, dead or off its seat (checked every 250 ms; a lug also pulls a player who comes into its aggro range on the way): it stops,
// the crate is set down on the ground (where it can be destroyed) and the lugs get off and fight the attacker. The caravan never
// walks on empty and nothing re-boards; it clears what is left once nothing of it has been in combat for 30 s (90 s while the crate
// is alive), never in the middle of a fight, and at the end of its route it despawns with its load. The lugs and the crate have
// their own 10 min out-of-combat limit. The caravan has no core timer (a manual-despawn summon): it always ends in Finish, which takes
// whatever of its load is alive with it, in or out of combat (a core timer could unsummon it before its clear-up and leave a crate
// in combat for good: review walk W1). Walking, it is cleared after 10 min. Active, so it walks on where no player is near.
struct npc_northwatch_caravan : public ScriptedAI
{
    enum class CaravanState { Starting, Walking, Stopped, Done };

    explicit npc_northwatch_caravan(Creature* creature) : ScriptedAI(creature), _route(GetCaravanRouteByEntry(creature->GetEntry())) { }

    void InitializeAI() override
    {
        ScriptedAI::InitializeAI();
        me->SetReactState(REACT_PASSIVE);
    }

    void IsSummonedBy(Unit* /*summoner*/) override
    {
        me->setActive(true);
    }

    void SetData(uint32 type, uint32 value) override
    {
        if (type == DATA_CARAVAN_NEXT_POINT && _state == CaravanState::Starting)
            _nextPoint = value;
    }

    void AttackStart(Unit* /*who*/) override { }
    void MoveInLineOfSight(Unit* /*who*/) override { }
    void EnterEvadeMode() override { }      // never walk "home" to the spawner (and no Vehicle::Reset(true))

    // The spot Stop chose for the passenger it is letting out; any other exit keeps the core's (the caravan's centre)
    void CalcExitVehiclePos(Position& pos) override
    {
        if (_hasExitPos)
            pos.Relocate(_exitPos);
    }

    void MovementInform(uint32 type, uint32 pointId) override
    {
        if (type != POINT_MOTION_TYPE || _state != CaravanState::Walking || !_route || pointId != POINT_CARAVAN_ROUTE + _nextPoint)
            return;

        ++_nextPoint;
        if (_nextPoint < _route->Count)
            MoveToNextPoint();
        else
            _arrived = true;                    // despawned from UpdateAI, not from inside the movement generator
    }

    void UpdateAI(uint32 diff) override
    {
        if (_state == CaravanState::Done)
            return;

        if (!_route)
        {
            _state = CaravanState::Done;
            me->DespawnOrUnsummon();
            return;
        }

        if (_state == CaravanState::Starting)
        {
            _state = CaravanState::Walking;
            me->SetWalk(true);
            if (_nextPoint >= _route->Count)
                _arrived = true;
            else
                MoveToNextPoint();
        }

        if (_checkTimer > diff)
        {
            _checkTimer -= diff;
            return;
        }
        uint32 const elapsed = CARAVAN_CHECK_MS - _checkTimer + diff;
        _checkTimer = CARAVAN_CHECK_MS;

        if (_state == CaravanState::Walking)
        {
            _walkingMs += elapsed;
            if (_walkingMs >= CARAVAN_WALK_LIMIT_MS)
            {
                Finish();
                return;
            }

            if (_collectMs < CARAVAN_COLLECT_MS)
            {
                _collectMs += elapsed;
                CollectLoad();
                if (_collectMs >= CARAVAN_COLLECT_MS && !HasAnyLoad())
                {
                    TC_LOG_ERROR("scripts", "npc_northwatch_caravan: caravan %u (entry %u) got no lugs or crate from vehicle_template_accessory; "
                        "despawned", me->GetGUIDLow(), me->GetEntry());
                    Finish();
                    return;
                }
            }

            if (_arrived)
            {
                Finish();
                return;
            }

            Unit* attacker = nullptr;
            if (IsAttacked(attacker))
                Stop(attacker);
            return;
        }

        // Stopped: clear up once the fight is over
        _stoppedMs += elapsed;
        bool anyAlive = false;
        bool anyInCombat = false;
        bool crateAlive = false;
        for (size_t i = 0; i < _route->SeatCount; ++i)
        {
            Creature* member = _load[i].IsEmpty() ? nullptr : ObjectAccessor::GetCreature(*me, _load[i]);
            if (!member || !member->IsAlive())
                continue;
            anyAlive = true;
            if (_route->Seats[i].IsCrate)
                crateAlive = true;
            if (member->isInCombat())
                anyInCombat = true;
        }

        if (anyInCombat)
            _quietMs = 0;
        else
            _quietMs += elapsed;

        // Never in the middle of a fight; an untouched crate is left long enough to be destroyed. The last resort is for a crate
        // that stays in combat with a player who walked off (NullCreatureAI never evades).
        uint32 const quietNeeded = crateAlive ? CARAVAN_CLEAR_CRATE_LEFT_MS : CARAVAN_CLEAR_AFTER_FIGHT_MS;
        if (!anyAlive || _quietMs >= quietNeeded || _stoppedMs >= CARAVAN_CLEAR_LAST_RESORT_MS)
            Finish();
    }

private:
    void MoveToNextPoint()
    {
        Position const& point = _route->Points[_nextPoint];
        me->GetMotionMaster()->MovePoint(POINT_CARAVAN_ROUTE + _nextPoint, point.GetPositionX(), point.GetPositionY(), point.GetPositionZ());
    }

    // The core seats the accessories when the caravan is set up (Vehicle::Reset from Creature::AIM_Initialize); the join events run
    // on the following updates: remember who sits where
    void CollectLoad()
    {
        Vehicle* kit = me->GetVehicleKit();
        if (!kit)
            return;

        for (size_t i = 0; i < _route->SeatCount; ++i)
            if (_load[i].IsEmpty())
                if (Unit* passenger = kit->GetPassenger(_route->Seats[i].SeatId))
                    _load[i] = passenger->GetGUID();
    }

    bool HasAnyLoad() const
    {
        for (size_t i = 0; i < _route->SeatCount; ++i)
            if (!_load[i].IsEmpty())
                return true;
        return false;
    }

    bool IsAttacked(Unit*& attacker)
    {
        bool attacked = false;
        for (size_t i = 0; i < _route->SeatCount; ++i)
        {
            if (_load[i].IsEmpty())
                continue;

            Creature* member = ObjectAccessor::GetCreature(*me, _load[i]);
            if (!member || !member->IsAlive() || member->GetVehicleBase() != me || member->isInCombat()
                || member->GetHealth() < member->GetMaxHealth())
                attacked = true;

            if (!attacker && member)
                attacker = FindAttacker(member);
        }
        return attacked;
    }

    // Legion has no combat manager: the victim, else anyone attacking it or on its threat list, else who tapped it (kept on a corpse)
    static Unit* FindAttacker(Creature* member)
    {
        if (member->IsAlive())
        {
            if (Unit* victim = member->getVictim())
                return victim;
            for (Unit* unit : *member->getAttackers())
                if (unit)
                    return unit;
            for (HostileReference* ref : member->getThreatManager().getThreatList())
                if (Unit* target = ref->getTarget())
                    return target;
        }
        return member->GetLootRecipient();
    }

    // Where a lug (or the crate) stands when it gets off: its place around the crate, not the caravan's centre
    Position GetSeatExitPos(CaravanSeat const& seat) const
    {
        float const o = me->GetOrientation();
        float const x = me->GetPositionX() + seat.Forward * std::cos(o) - seat.Left * std::sin(o);
        float const y = me->GetPositionY() + seat.Forward * std::sin(o) + seat.Left * std::cos(o);
        float z = me->GetPositionZ();
        me->UpdateAllowedPositionZ(x, y, z);
        return Position(x, y, z, o);
    }

    void Stop(Unit* attacker)
    {
        _state = CaravanState::Stopped;
        me->GetMotionMaster()->Clear();
        me->GetMotionMaster()->MoveIdle();
        me->StopMoving();

        Vehicle* kit = me->GetVehicleKit();
        for (size_t i = 0; i < _route->SeatCount; ++i)
        {
            Creature* member = _load[i].IsEmpty() ? nullptr : ObjectAccessor::GetCreature(*me, _load[i]);
            if (!member || !member->IsAlive() || !kit || member->GetVehicle() != kit)
                continue;

            // Unit::ExitVehicle removes the ride aura, whose handler runs _ExitVehicle at once: CalcExitVehiclePos reads the spot
            _exitPos = GetSeatExitPos(_route->Seats[i]);
            _hasExitPos = true;
            member->ExitVehicle();
            _hasExitPos = false;

            if (_route->Seats[i].IsCrate)
                continue;

            // An evading lug walks back to where it put the crate down, not to the spawner it was summoned at
            member->SetHomePosition(_exitPos);
            if (!member->isInCombat() && attacker && attacker->IsInWorld() && attacker->IsAlive() && member->IsAIEnabled
                && member->IsValidAttackTarget(attacker))
                member->AI()->AttackStart(attacker);
        }

        // Nothing should ride an emptied caravan (it is unselectable; Vehicle::RemovePassenger gives it the spellclick flag back)
        me->RemoveFlag(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_SPELLCLICK);
    }

    // Despawn whatever of the load is alive (corpses decay by their own summon type), then the caravan
    void Finish()
    {
        _state = CaravanState::Done;
        for (ObjectGuid const& guid : _load)
            if (Creature* member = guid.IsEmpty() ? nullptr : ObjectAccessor::GetCreature(*me, guid))
                if (member->IsAlive())
                    member->DespawnOrUnsummon();
        me->DespawnOrUnsummon();
    }

    CaravanRoute const* _route;
    CaravanState _state = CaravanState::Starting;
    size_t _nextPoint = 0;
    bool _arrived = false;
    uint32 _checkTimer = CARAVAN_CHECK_MS;
    uint32 _collectMs = 0;
    uint32 _stoppedMs = 0;
    uint32 _quietMs = 0;
    uint32 _walkingMs = 0;
    ObjectGuid _load[CARAVAN_MAX_SEATS];
    Position _exitPos;
    bool _hasExitPos = false;
};

// 39255 - Northwatch Caravan Spawner A (three spawns on the shore: Legion's 80435, 80436, 80438 at MoP's and both TDBs' spots): each
// sends out its own caravan kind (B at the northern one, C in the middle, A at the southern one). While a player is within 300 yd it
// sends one every 14-18 s, at most 11 alive; when it wakes with none out it fills its route at once, spaced as if it had been
// running, so a player arriving finds the chain. Active, because the route's far end is beyond the range at which the map updates
// it for a player there. Legion has no JustAppeared: the spawner finds its route on its first update (its home is set by then).
struct npc_northwatch_caravan_spawner : public ScriptedAI
{
    explicit npc_northwatch_caravan_spawner(Creature* creature) : ScriptedAI(creature) { }

    void InitializeAI() override
    {
        ScriptedAI::InitializeAI();
        me->SetReactState(REACT_PASSIVE);
    }

    void AttackStart(Unit* /*who*/) override { }
    void MoveInLineOfSight(Unit* /*who*/) override { }
    void EnterEvadeMode() override { }

    void UpdateAI(uint32 diff) override
    {
        if (!_routeChecked)
        {
            _routeChecked = true;
            for (CaravanRoute const& route : CaravanRoutes)
                if (me->GetHomePosition().GetExactDist2d(route.Spawner) < 5.0f)
                    _route = &route;

            if (!_route)
            {
                TC_LOG_ERROR("scripts", "npc_northwatch_caravan_spawner: spawner " UI64FMTD " at (%.1f, %.1f) is not one of the three Breaking the Chain spawners",
                    me->GetDBTableGUIDLow(), me->GetHomePosition().GetPositionX(), me->GetHomePosition().GetPositionY());
                return;
            }

            me->setActive(true);
            _spawnTimer = urand(CARAVAN_INTERVAL_MIN_MS, CARAVAN_INTERVAL_MAX_MS);
        }

        if (!_route)
            return;

        if (_checkTimer <= diff)
        {
            _checkTimer = CARAVAN_SPAWNER_CHECK_MS;
            PruneCaravans();

            if (IsPlayerNear())
            {
                _idleMs = 0;
                if (!_awake)
                {
                    _awake = true;
                    if (_caravans.empty())
                        FillRoute();
                    _spawnTimer = urand(CARAVAN_INTERVAL_MIN_MS, CARAVAN_INTERVAL_MAX_MS);
                }
            }
            else if (_awake)
            {
                _idleMs += CARAVAN_SPAWNER_CHECK_MS;
                if (_idleMs >= CARAVAN_SPAWNER_IDLE_MS)
                    _awake = false;             // what is out walks on to the camp and despawns there
            }
        }
        else
            _checkTimer -= diff;

        if (!_awake)
            return;

        if (_spawnTimer > diff)
        {
            _spawnTimer -= diff;
            return;
        }

        _spawnTimer = urand(CARAVAN_INTERVAL_MIN_MS, CARAVAN_INTERVAL_MAX_MS);
        PruneCaravans();
        if (_caravans.size() < CARAVAN_MAX_ALIVE_PER_SPAWNER)
            SendCaravan(me->GetHomePosition(), 0);
    }

private:
    bool IsPlayerNear() const
    {
        Map::PlayerList const& players = me->GetMap()->GetPlayers();
        for (Map::PlayerList::const_iterator itr = players.begin(); itr != players.end(); ++itr)
            if (Player* player = itr->getSource())
                if (player->IsInWorld() && player->GetDistance2d(me) < CaravanPlayerRange)
                    return true;
        return false;
    }

    void PruneCaravans()
    {
        _caravans.erase(std::remove_if(_caravans.begin(), _caravans.end(), [this](ObjectGuid const& guid)
        {
            Creature* caravan = ObjectAccessor::GetCreature(*me, guid);
            return !caravan || !caravan->IsInWorld();
        }), _caravans.end());
    }

    void SendCaravan(Position const& pos, size_t nextPoint)
    {
        if (TempSummon* caravan = me->SummonCreature(_route->Entry, pos, TEMPSUMMON_MANUAL_DESPAWN, 0))
        {
            if (caravan->IsAIEnabled)
                caravan->AI()->SetData(DATA_CARAVAN_NEXT_POINT, uint32(nextPoint));
            _caravans.push_back(caravan->GetGUID());
        }
    }

    // Caravans along the route every SeedSpacing yd, each walking on from the route point it stands at
    void FillRoute()
    {
        float walked = 0.0f;
        float nextAt = _route->SeedSpacing;
        Position prev = me->GetHomePosition();
        for (size_t i = 0; i + 1 < _route->Count && _caravans.size() + 1 < CARAVAN_MAX_ALIVE_PER_SPAWNER; ++i)
        {
            Position const& point = _route->Points[i];
            walked += prev.GetExactDist2d(point);
            prev = point;
            if (walked < nextAt)
                continue;

            nextAt = walked + _route->SeedSpacing;
            Position const& next = _route->Points[i + 1];
            Position pos(point.GetPositionX(), point.GetPositionY(), point.GetPositionZ(), point.GetAngle(&next));
            SendCaravan(pos, i + 1);
        }
    }

    CaravanRoute const* _route = nullptr;
    std::vector<ObjectGuid> _caravans;
    bool _routeChecked = false;
    bool _awake = false;
    uint32 _idleMs = 0;
    uint32 _checkTimer = 0;
    uint32 _spawnTimer = 0;
};

/* The Wolf and The Kodo (25205): npc_durotar_shin_stonepillar, npc_durotar_the_wolf, npc_durotar_the_kodo
 *
 * Sourced (Wowhead comments 2010-12-06 [+22], 2011-03-24 [+6], 2011-03-26 [+9], 2012-08-28 [+7]; warcraft.wiki.gg Notes and the
 * hotfix of 2010-11-24; 7.3.5 DB2 and broadcast texts, unchanged from 5.4.8): with the quest taken the player asks Shin "Can you
 * tell me your fable, Shin?" and becomes The Wolf (73840 Summon The Wolf: vehicle 39364, Legion's vehicle 227 seat 2227 = control,
 * hidden passenger, Leave button; Hunting 73841 and Dash 73851 on the bar). The player carries the invisibility aura 73919 and the
 * Hunting buff 73841, and sees the six otherwise invisible kodos 39365 (73919: invisibility and detection type 7, 100). "One day,
 * The Wolf was very hungry, so he ran east..." (39438); every Dash tells one more line of the story (39444-39451, in any order); at
 * a pair of battling kodos the rest is told by itself: "He happened upon a pair of battling kodos..." (39439), the weaker kodo drops
 * (73868 Rumbling Hooves, a feign death), "When the weaker Kodo died, The Wolf approached and tried to eat it." (39440), and once
 * the wolf walks up to the dead kodo the other stuns it (73866 The Kodo - Stun Wolf) and kills it: "The remaining Kodo, angry at The
 * Wolf's impetuousness, swiftly killed The Wolf before he had a chance to eat." (39441). The player is back at Shin with the quest
 * done. The lines are boss emotes (wiki) shown to the player alone (TalkToPlayer).
 *
 * Ours (as MoP 69e41c9e): the distances (a free pair is found within 12 yd of its midpoint; the dead kodo is approached within
 * 5 yd), the timings (5 s of fighting, 2 s before the dead kodo can be approached, the wolf lies dying 2 s, the kodo stands up 10 s
 * after the wolf is gone), the fight as attack emotes, the wolf's death shown as a stunned wolf lying down, and the locking: a pair
 * serves one wolf at a time, so three players can be told the fable at once; a fourth finds no free pair until one is released.
 * Kept from Legion (UWOW's SmartAI version): the third pair's spot (146730816/146730818), the return spot by Shin
 * (1289.54, -4337.85, 34.032, its teleport row), vehicle 227 and the bar.
 *
 * Invisibility: in Legion, as on MoP, an invisible unit sees only units that detect its invisibility type
 * (WorldObject::CanDetectInvisibilityOf), so 73919's invisibility would blind the rider to everything but the kodos and other wolves.
 * On players its invisibility effect is replaced by the server-side hiding a GM has (as spell_hillsbrad_scene_camera_ride); its
 * detection stays. The wolf carries 73919 whole, so bystanders see neither the rider nor his wolf.
 *
 * Legion differences (checked in its code):
 * - No Unsummoned hook in Legion's CreatureAI: the fable ends from PassengerBoarded(apply false) (called from inside
 *   Vehicle::RemovePassenger while the rider still has the vehicle, so End must not call ExitVehicle then), from the wolf's 250 ms
 *   check, and, for a wolf that vanished before its rider was seated, from Shin's watchdog on the player (below).
 * - Auras are saved at logout (Aura::CanBeSaved has no "map-change interrupt + infinite" rule and 73919/73841 are no vehicle
 *   auras): every login takes 73919 and 73841 off in OnLoadFromDB, before the player enters his map (only he is touched there).
 * - Legion's server reopens Shin's dialogue after the accept (QuestHandler, LAUNCH_GOSSIP_ACCEPT): nothing to add.
 * - The wolf keeps its AI while the player steers it: VehicleAI::OnCharmed does not hand the creature to PossessedAI (only
 *   CreatureAI::OnCharmed sets NeedChangeAI).
 *
 * Every way out ends it once: the story's end credits and sets the player down at Shin; the Leave button, the player's death, a
 * hearth or teleport, a logout, abandoning the quest, leaving Durotar (73919/73841 AreaGroup 2561 = zone 14) or the wolf being
 * removed by anything else end it without credit where the player is (the quest stays open: talk to Shin again). The kodos are
 * freed and stand up again on their own once the wolf that held them is gone.
 */

enum WolfAndKodo
{
    QUEST_THE_WOLF_AND_THE_KODO         = 25205,

    NPC_THE_WOLF                        = 39364,
    NPC_THE_KODO                        = 39365,

    MENU_SHIN_FABLE                     = 11209,
    OPTION_SHIN_FABLE                   = 0,

    SPELL_SUMMON_THE_WOLF               = 73840,
    SPELL_HUNTING                       = 73841,
    SPELL_KODO_STUN_WOLF                = 73866,
    SPELL_RUMBLING_HOOVES               = 73868,
    SPELL_WOLF_AND_KODOS_INVISIBILITY   = 73919,

    // creature_text of The Wolf 39364, all boss emotes sent to the rider alone
    TALK_WOLF_OPENING                   = 0,    // 39438
    TALK_WOLF_DASH_FIRST                = 1,    // 39444 .. 39451 (groups 1-8)
    TALK_WOLF_DASH_COUNT                = 8,
    TALK_WOLF_PAIR_FOUND                = 9,    // 39439
    TALK_WOLF_WEAKER_DIES               = 10,   // 39440
    TALK_WOLF_KILLED                    = 11,   // 39441
    TALK_WOLF_PAIR_BUSY                 = 12,   // ours: another wolf holds the pair

    ACTION_WOLF_DASH_LINE               = 1,
    ACTION_KODO_RELEASE                 = 2,
    DATA_KODO_LOCK                      = 1,
    DATA_KODO_PARTNER                   = 2,

    EVENT_WOLF_WAIT_FOR_RIDER           = 1,
    EVENT_WOLF_CHECK                    = 2,
    EVENT_WOLF_KODO_FALLS               = 3,
    EVENT_WOLF_MAY_APPROACH             = 4,
    EVENT_WOLF_DIES                     = 5,
    EVENT_WOLF_RETURN                   = 6,

    EVENT_KODO_FIGHT                    = 1,
    EVENT_KODO_CHECK_LOCK               = 2,
    EVENT_KODO_STAND_UP                 = 3
};

// Ours (see above)
float const WolfPairFoundRange          = 12.0f;
float const WolfKodoPartnerMaxDist      = 10.0f;
float const WolfLeavePairRange          = 40.0f;
float const WolfApproachDeadKodoRange   = 5.0f;
uint32 const WolfPairHoldMs             = 60 * IN_MILLISECONDS;    // a pair held this long without the story's end is freed
uint32 const WolfPairRetakeMs           = 60 * IN_MILLISECONDS;    // ... and that wolf cannot take it again for this long
uint32 const WolfPairBusyLineMs         = 20 * IN_MILLISECONDS;
uint32 const FableWatchdogGraceMs       = 6 * IN_MILLISECONDS;     // Summon The Wolf to the first check of the player's watchdog
uint32 const FableWatchdogOffWolfChecks = 5;                       // 1 s checks off a wolf before the hiding is taken off
// Legion's return spot (UWOW's teleport row 39365 id 8), in front of Shin's hut door
Position const ShinReturnPos            = { 1289.54f, -4337.85f, 34.032f, 3.752f };
// The three pairs' midpoints (the six kodos 39365, idle): A and B as MoP's spawns, C Legion's sniffed pair
Position const KodoPairMidpoints[3]     = { { 1227.44f, -4735.37f, 16.95f }, { 1275.43f, -4825.40f, 17.65f }, { 1340.16f, -4785.90f, 23.98f } };

void RemoveFableAuras(Player* player)
{
    player->RemoveAurasDueToSpell(SPELL_WOLF_AND_KODOS_INVISIBILITY);
    player->RemoveAurasDueToSpell(SPELL_HUNTING);
}

bool IsOnTheWolf(Player* player)
{
    Unit* base = player->GetVehicleBase();
    return base && base->GetEntry() == NPC_THE_WOLF;
}

// Removes the hiding once the player stands at Shin's: a near teleport only takes effect when the client answers it (and inside
// the player's own update it is only queued), so the auras wait for it, 3 s at most
void RemoveFableAurasAtShin(Player* player, uint32 tries)
{
    player->AddDelayedEvent(200, [player, tries]()
    {
        if (!player->IsInWorld())
            return;
        if (tries > 1 && (player->IsBeingTeleported() || player->GetExactDist2d(ShinReturnPos.GetPositionX(), ShinReturnPos.GetPositionY()) > 10.0f))
        {
            RemoveFableAurasAtShin(player, tries - 1);
            return;
        }
        RemoveFableAuras(player);
    });
}

// Shin's watchdog on the player (Legion has no Unsummoned hook): while the player carries the fable's hiding, once a second, and
// after FableWatchdogOffWolfChecks seconds in a row off a wolf of The Wolf the hiding is taken off. Covers a wolf that vanished
// before or without its rider's exit reaching its AI. A wolf's own end takes the auras off sooner; the credited end sets the player
// down at Shin within ~3.5 s, well inside the five checks. Dies with the player (logout).
void WatchFableAuras(Player* player, uint32 offWolfChecks, uint32 delayMs)
{
    player->AddDelayedEvent(delayMs, [player, offWolfChecks]()
    {
        if (!player->IsInWorld() || !player->HasAura(SPELL_WOLF_AND_KODOS_INVISIBILITY))
            return;

        uint32 checks = IsOnTheWolf(player) ? 0 : offWolfChecks + 1;
        if (checks >= FableWatchdogOffWolfChecks)
        {
            TC_LOG_DEBUG("scripts", "The Wolf and The Kodo: %s carried the fable's hiding off a wolf for %u s; taken off", player->GetName(), checks);
            RemoveFableAuras(player);
            return;
        }
        WatchFableAuras(player, checks, IN_MILLISECONDS);
    });
}

// 39365 - The Kodo (six static spawns in three facing pairs east of Jaggedswine Farm; nobody off the quest sees them: template aura
// 73919). Never fights. Locked to one wolf at a time (DATA_KODO_LOCK); while locked and both standing the pair butts heads (attack
// emotes, ours); the weaker one is felled by its partner's Rumbling Hooves (cast by the wolf's script). Once the wolf that locked it
// is gone the kodo waits 10 s, stands up again and is free (ours).
struct npc_durotar_the_kodo : public ScriptedAI
{
    explicit npc_durotar_the_kodo(Creature* creature) : ScriptedAI(creature) { }

    void Reset() override
    {
        me->SetReactState(REACT_PASSIVE);
        _events.Reset();
        _events.ScheduleEvent(EVENT_KODO_CHECK_LOCK, 1 * IN_MILLISECONDS);
    }

    void AttackStart(Unit* /*who*/) override { }
    void MoveInLineOfSight(Unit* /*who*/) override { }
    void EnterEvadeMode() override { }

    void SetGUID(ObjectGuid const& guid, int32 id) override
    {
        if (id == DATA_KODO_LOCK)
        {
            _lockGUID = guid;
            _standUpPending = false;
            _events.CancelEvent(EVENT_KODO_STAND_UP);
            if (!guid.IsEmpty())
                _events.RescheduleEvent(EVENT_KODO_FIGHT, 500);
        }
        else if (id == DATA_KODO_PARTNER)
        {
            _partnerGUID = guid;
            if (Creature* partner = ObjectAccessor::GetCreature(*me, guid))
                me->SetFacingToObject(partner);
        }
    }

    ObjectGuid GetGUID(int32 id) override
    {
        return id == DATA_KODO_LOCK ? _lockGUID : ObjectGuid::Empty;
    }

    void DoAction(int32 const action) override
    {
        if (action == ACTION_KODO_RELEASE)
            Release();
    }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);
        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_KODO_FIGHT:
                {
                    if (_lockGUID.IsEmpty() || me->HasAura(SPELL_RUMBLING_HOOVES))
                        break;
                    Creature* partner = ObjectAccessor::GetCreature(*me, _partnerGUID);
                    if (!partner || partner->HasAura(SPELL_RUMBLING_HOOVES))
                        break;
                    me->SetFacingToObject(partner);
                    me->HandleEmoteCommand(EMOTE_ONESHOT_ATTACK1H);
                    _events.ScheduleEvent(EVENT_KODO_FIGHT, 1500);
                    break;
                }
                case EVENT_KODO_CHECK_LOCK:
                    // The wolf that holds the pair is gone (the fable ended or was left, its rider logged out...)
                    if (!_lockGUID.IsEmpty() && !ObjectAccessor::GetCreature(*me, _lockGUID) && !_standUpPending)
                    {
                        _standUpPending = true;
                        _events.ScheduleEvent(EVENT_KODO_STAND_UP, 10 * IN_MILLISECONDS);
                    }
                    _events.ScheduleEvent(EVENT_KODO_CHECK_LOCK, 1 * IN_MILLISECONDS);
                    break;
                case EVENT_KODO_STAND_UP:
                    _standUpPending = false;
                    if (!_lockGUID.IsEmpty() && !ObjectAccessor::GetCreature(*me, _lockGUID))
                        Release();
                    break;
                default:
                    break;
            }
        }
    }

private:
    void Release()
    {
        _lockGUID.Clear();
        _partnerGUID.Clear();
        _events.CancelEvent(EVENT_KODO_FIGHT);
        _events.CancelEvent(EVENT_KODO_STAND_UP);
        _standUpPending = false;
        me->RemoveAurasDueToSpell(SPELL_RUMBLING_HOOVES);
        me->SetFacingTo(me->GetHomePosition().GetOrientation());
    }

    EventMap _events;
    ObjectGuid _lockGUID;
    ObjectGuid _partnerGUID;
    bool _standUpPending = false;
};

ObjectGuid GetKodoLock(Creature* kodo)
{
    return kodo->IsAIEnabled ? kodo->AI()->GetGUID(DATA_KODO_LOCK) : ObjectGuid::Empty;
}

// 39364 - The Wolf (summoned on the player by Summon The Wolf, a vehicle the player steers from seat 0)
struct npc_durotar_the_wolf : public VehicleAI
{
    enum Stage
    {
        STAGE_RUNNING,      // looking for a pair
        STAGE_PAIR_FOUND,   // the kodos fight
        STAGE_KODO_DOWN,    // the weaker kodo lies dead
        STAGE_KILLED        // the other kodo killed the wolf: credited, on the way back to Shin
    };

    explicit npc_durotar_the_wolf(Creature* creature) : VehicleAI(creature) { }

    void IsSummonedBy(Unit* summoner) override
    {
        if (Player* player = summoner->ToPlayer())
            _playerGUID = player->GetGUID();

        me->SetReactState(REACT_PASSIVE);
        // Bystanders see no riderless wolf run about; riders (73919's detection) and the kodos see it
        me->AddAura(SPELL_WOLF_AND_KODOS_INVISIBILITY, me);
        _events.ScheduleEvent(EVENT_WOLF_WAIT_FOR_RIDER, 500);
    }

    void PassengerBoarded(Unit* passenger, int8 /*seatId*/, bool apply) override
    {
        if (_done || passenger->GetGUID() != _playerGUID)
            return;

        Player* player = passenger->ToPlayer();
        if (!player)
            return;

        if (apply)
        {
            if (_seated)
                return;

            _seated = true;
            // Normally already given at Shin's (npc_durotar_shin_stonepillar); again for a wolf boarded some other way
            if (!player->HasAura(SPELL_WOLF_AND_KODOS_INVISIBILITY))
                player->AddAura(SPELL_WOLF_AND_KODOS_INVISIBILITY, player);
            if (!player->HasAura(SPELL_HUNTING))
                player->AddAura(SPELL_HUNTING, player);
            TalkToPlayer(me, TALK_WOLF_OPENING, player);
            _events.ScheduleEvent(EVENT_WOLF_CHECK, 250);
            return;
        }

        // Out of the seat: Leave, death, hearth or teleport, logout, the wolf removed. Called from inside Vehicle::RemovePassenger,
        // where the player still has this vehicle: no ExitVehicle from here. A logging-out player is left alone (already saved;
        // the login takes the auras off)
        _riderLeft = true;
        End(player->GetSession()->PlayerLogout() ? nullptr : player);
    }

    void DoAction(int32 const action) override
    {
        if (action != ACTION_WOLF_DASH_LINE || _done || !_seated)
            return;

        Player* player = ObjectAccessor::GetPlayer(*me, _playerGUID);
        if (!player)
            return;

        std::vector<uint8> unused;
        for (uint8 i = 0; i < TALK_WOLF_DASH_COUNT; ++i)
            if (!(_usedDashLines & (1 << i)))
                unused.push_back(i);
        if (unused.empty())
            return;

        uint8 line = Trinity::Containers::SelectRandomContainerElement(unused);
        _usedDashLines |= 1 << line;
        TalkToPlayer(me, TALK_WOLF_DASH_FIRST + line, player);
    }

    void UpdateAI(uint32 diff) override
    {
        VehicleAI::UpdateAI(diff);

        if (_done)
            return;

        Player* player = ObjectAccessor::GetPlayer(*me, _playerGUID);
        if (!player || !player->IsInWorld())
        {
            End(nullptr);
            return;
        }

        _events.Update(diff);
        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_WOLF_WAIT_FOR_RIDER:
                    // Never seated (the ride failed): nothing to tell, the player may ask Shin again
                    if (!_seated && ++_boardTries >= 10)
                    {
                        TC_LOG_DEBUG("scripts", "npc_durotar_the_wolf: %s was never seated in The Wolf, ending the fable", player->GetName());
                        End(player);
                        return;
                    }
                    if (!_seated)
                        _events.ScheduleEvent(EVENT_WOLF_WAIT_FOR_RIDER, 500);
                    break;
                case EVENT_WOLF_CHECK:
                    if (!Check(player))
                        return;
                    _events.ScheduleEvent(EVENT_WOLF_CHECK, 250);
                    break;
                case EVENT_WOLF_KODO_FALLS:
                    if (_stage == STAGE_PAIR_FOUND)
                    {
                        Creature* victor = ObjectAccessor::GetCreature(*me, _victorGUID);
                        Creature* weaker = ObjectAccessor::GetCreature(*me, _weakerGUID);
                        if (victor && weaker)
                        {
                            victor->HandleEmoteCommand(EMOTE_ONESHOT_ATTACK1H);
                            victor->AddAura(SPELL_RUMBLING_HOOVES, weaker);
                            TalkToPlayer(me, TALK_WOLF_WEAKER_DIES, player);
                            _stage = STAGE_KODO_DOWN;
                            _mayApproach = false;
                            _events.ScheduleEvent(EVENT_WOLF_MAY_APPROACH, 2 * IN_MILLISECONDS);
                        }
                        else
                            ReleasePair();
                    }
                    break;
                case EVENT_WOLF_MAY_APPROACH:
                    _mayApproach = true;
                    break;
                case EVENT_WOLF_DIES:
                    // The wolf lies dying, then the player is back at Shin
                    me->SetStandState(UNIT_STAND_STATE_DEAD);
                    _events.ScheduleEvent(EVENT_WOLF_RETURN, 2 * IN_MILLISECONDS);
                    break;
                case EVENT_WOLF_RETURN:
                    End(player);
                    return;
                default:
                    break;
            }
        }
    }

private:
    // Every 250 ms while the player rides: the exits the hooks may not see, then the story's triggers. False once ended
    bool Check(Player* player)
    {
        if (_stage != STAGE_KILLED)
        {
            // Abandoned (or completed some other way); 73919 gone = left Durotar (AreaGroup); out of the seat without the hook
            if (player->GetQuestStatus(QUEST_THE_WOLF_AND_THE_KODO) != QUEST_STATUS_INCOMPLETE
                || !player->HasAura(SPELL_WOLF_AND_KODOS_INVISIBILITY) || player->GetVehicleBase() != me)
            {
                End(player);
                return false;
            }
        }

        switch (_stage)
        {
            case STAGE_RUNNING:
                FindPair(player);
                break;
            case STAGE_PAIR_FOUND:
            case STAGE_KODO_DOWN:
            {
                Creature* victor = ObjectAccessor::GetCreature(*me, _victorGUID);
                Creature* weaker = ObjectAccessor::GetCreature(*me, _weakerGUID);
                if (!victor || !weaker)
                {
                    ReleasePair();
                    break;
                }

                // Ran off: the pair is freed (the fallen kodo stands up) and the story goes on at the next pair reached
                float midX = (victor->GetPositionX() + weaker->GetPositionX()) / 2.0f;
                float midY = (victor->GetPositionY() + weaker->GetPositionY()) / 2.0f;
                if (me->GetExactDist2d(midX, midY) > WolfLeavePairRange)
                {
                    ReleasePair();
                    break;
                }

                // Held too long (the rider idles by the pair): freed for other storytellers, and not retaken by this wolf for a while
                if (getMSTimeDiff(_pairSince, getMSTime()) > WolfPairHoldMs)
                {
                    _retakeBlockedGUID = victor->GetGUID();
                    _retakeBlockedSince = getMSTime();
                    ReleasePair();
                    break;
                }

                if (_stage == STAGE_KODO_DOWN && _mayApproach && me->GetExactDist2d(weaker->GetPositionX(), weaker->GetPositionY()) <= WolfApproachDeadKodoRange)
                {
                    // Credited here: the story is told (getting out from now on still ends at Shin)
                    _stage = STAGE_KILLED;
                    _credited = true;
                    player->KilledMonsterCredit(NPC_THE_KODO);
                    victor->SetFacingToObject(me);
                    victor->HandleEmoteCommand(EMOTE_ONESHOT_ATTACK1H);
                    victor->AddAura(SPELL_KODO_STUN_WOLF, me);
                    // Held until the player is set down (the stun aura lasts 1 s)
                    me->SetControlled(true, UNIT_STATE_STUNNED);
                    TalkToPlayer(me, TALK_WOLF_KILLED, player);
                    _events.ScheduleEvent(EVENT_WOLF_DIES, 1 * IN_MILLISECONDS);
                }
                break;
            }
            default:
                break;
        }
        return true;
    }

    void FindPair(Player* player)
    {
        std::list<Creature*> kodos;
        me->GetCreatureListWithEntryInGrid(kodos, NPC_THE_KODO, 30.0f);

        if (!_retakeBlockedGUID.IsEmpty() && getMSTimeDiff(_retakeBlockedSince, getMSTime()) > WolfPairRetakeMs)
            _retakeBlockedGUID.Clear();

        for (Creature* first : kodos)
        {
            if (!first->IsAlive())
                continue;

            // At a pair another wolf holds: say so, now and then (ours). A pair this wolf gave up a minute ago is skipped silently
            if (!GetKodoLock(first).IsEmpty() || first->GetGUID() == _retakeBlockedGUID)
            {
                if (!GetKodoLock(first).IsEmpty() && me->GetExactDist2d(first->GetPositionX(), first->GetPositionY()) <= WolfPairFoundRange
                    && getMSTimeDiff(_busyLineSince, getMSTime()) > WolfPairBusyLineMs)
                {
                    _busyLineSince = getMSTime();
                    TalkToPlayer(me, TALK_WOLF_PAIR_BUSY, player);
                }
                continue;
            }

            Creature* second = nullptr;
            float best = WolfKodoPartnerMaxDist;
            for (Creature* other : kodos)
            {
                if (other == first || !other->IsAlive())
                    continue;
                float dist = first->GetExactDist2d(other->GetPositionX(), other->GetPositionY());
                if (dist < best)
                {
                    best = dist;
                    second = other;
                }
            }

            if (!second || !GetKodoLock(second).IsEmpty() || second->GetGUID() == _retakeBlockedGUID)
                continue;

            float midX = (first->GetPositionX() + second->GetPositionX()) / 2.0f;
            float midY = (first->GetPositionY() + second->GetPositionY()) / 2.0f;
            if (me->GetExactDist2d(midX, midY) > WolfPairFoundRange)
                continue;

            // The weaker kodo is the one nearer the wolf (ours): it falls on the wolf's side, the victor stands beyond it
            Creature* weaker = me->GetExactDist2d(first->GetPositionX(), first->GetPositionY()) <= me->GetExactDist2d(second->GetPositionX(), second->GetPositionY()) ? first : second;
            Creature* victor = weaker == first ? second : first;
            _weakerGUID = weaker->GetGUID();
            _victorGUID = victor->GetGUID();

            for (Creature* kodo : { weaker, victor })
            {
                if (!kodo->IsAIEnabled)
                    continue;
                kodo->AI()->SetGUID(kodo == weaker ? victor->GetGUID() : weaker->GetGUID(), DATA_KODO_PARTNER);
                kodo->AI()->SetGUID(me->GetGUID(), DATA_KODO_LOCK);
            }

            _stage = STAGE_PAIR_FOUND;
            _pairSince = getMSTime();
            TalkToPlayer(me, TALK_WOLF_PAIR_FOUND, player);
            _events.ScheduleEvent(EVENT_WOLF_KODO_FALLS, 5 * IN_MILLISECONDS);
            return;
        }
    }

    void ReleasePair()
    {
        for (ObjectGuid const& guid : { _weakerGUID, _victorGUID })
            if (Creature* kodo = ObjectAccessor::GetCreature(*me, guid))
                if (kodo->IsAIEnabled && GetKodoLock(kodo) == me->GetGUID())
                    kodo->AI()->DoAction(ACTION_KODO_RELEASE);

        _weakerGUID.Clear();
        _victorGUID.Clear();
        _events.CancelEvent(EVENT_WOLF_KODO_FALLS);
        _events.CancelEvent(EVENT_WOLF_MAY_APPROACH);
        if (_stage != STAGE_KILLED)
            _stage = STAGE_RUNNING;
    }

    // Ends the fable once, whichever way. Credited (the story was told): the player is let out and, a moment later (a teleport in
    // the tick of the exit leaves the client's view behind), set down in front of Shin; the auras go once he is there, so nobody
    // at the kodos sees the player appear. Not credited: the auras go now and the player stays where he is. The pair stays locked
    // after a credited end (the victor over the fallen kodo) and frees itself 10 s after the wolf is gone; otherwise it is freed now
    void End(Player* player)
    {
        if (_done)
            return;

        _done = true;
        _events.Reset();

        if (!_credited)
            ReleasePair();

        if (player)
        {
            bool const seated = !_riderLeft && player->GetVehicleBase() == me;
            if (_credited)
            {
                if (seated)
                    player->ExitVehicle();

                player->AddDelayedEvent(400, [player]()
                {
                    if (!player->IsInWorld())
                        return;
                    if (!player->GetVehicle() && !player->IsBeingTeleported() && player->GetMapId() == 1 && player->IsAlive())
                        player->NearTeleportTo(ShinReturnPos.GetPositionX(), ShinReturnPos.GetPositionY(), ShinReturnPos.GetPositionZ(), ShinReturnPos.GetOrientation());
                    RemoveFableAurasAtShin(player, 15);
                });
            }
            else
            {
                RemoveFableAuras(player);
                if (seated)
                    player->ExitVehicle();
            }
        }

        me->DespawnOrUnsummon(500);
    }

    EventMap _events;
    ObjectGuid _playerGUID;
    ObjectGuid _weakerGUID;
    ObjectGuid _victorGUID;
    Stage _stage = STAGE_RUNNING;
    uint8 _usedDashLines = 0;
    uint32 _boardTries = 0;
    uint32 _pairSince = 0;
    uint32 _busyLineSince = 0;
    uint32 _retakeBlockedSince = 0;
    ObjectGuid _retakeBlockedGUID;
    bool _seated = false;
    bool _riderLeft = false;
    bool _mayApproach = false;
    bool _credited = false;
    bool _done = false;
};

// 39380 - Shin Stonepillar (inside Gor's hut at the Dranosh'ar Blockade; Legion has three spawns of him, all running this)
// "Can you tell me your fable, Shin?" (menu 11209 option 0, shown only with the quest in progress: condition 15/11209/0) starts the
// fable: the player gets the invisibility aura and Hunting, then Summon The Wolf seats him in his wolf. If no wolf came, the auras
// are taken off and the quest is completed at once, so that the chain can never stop here (ours, as the Hillsbrad scenes).
// sGossipSelect runs before Legion checks the option against the menu (NPCHandler): the script checks the menu it sent.
struct npc_durotar_shin_stonepillar : public ScriptedAI
{
    explicit npc_durotar_shin_stonepillar(Creature* creature) : ScriptedAI(creature) { }

    static bool HasOwnWolf(Player* player)
    {
        std::list<Creature*> wolves;
        player->GetCreatureListWithEntryInGrid(wolves, NPC_THE_WOLF, 200.0f);
        for (Creature* wolf : wolves)
            if (wolf->IsAlive() && wolf->IsInWorld() && wolf->isSummon() && wolf->ToTempSummon()->GetSummonerGUID() == player->GetGUID())
                return true;
        return false;
    }

    void sGossipSelect(Player* player, uint32 menuId, uint32 gossipListId) override
    {
        if (menuId != MENU_SHIN_FABLE || gossipListId != OPTION_SHIN_FABLE)
            return;

        GossipMenu const& menu = player->PlayerTalkClass->GetGossipMenu();
        if (menu.GetMenuId() != menuId || !menu.GetItem(gossipListId))
            return;

        player->PlayerTalkClass->SendCloseGossip();

        if (player->GetQuestStatus(QUEST_THE_WOLF_AND_THE_KODO) != QUEST_STATUS_INCOMPLETE || player->GetVehicle())
            return;

        // A wolf of his is still about (the fable just ended or is ending): no second one
        if (HasOwnWolf(player))
            return;

        // The detection first, so the wolf (invisible to others) is in sight the moment it appears
        player->AddAura(SPELL_WOLF_AND_KODOS_INVISIBILITY, player);
        player->AddAura(SPELL_HUNTING, player);
        player->CastSpell(player, SPELL_SUMMON_THE_WOLF, true);

        // Seated (the join event runs on the player's next update) or on the way: the wolf tells the rest, and Shin's watchdog takes
        // the hiding off if the player is left without a wolf
        if (IsOnTheWolf(player) || HasOwnWolf(player))
        {
            WatchFableAuras(player, 0, FableWatchdogGraceMs);
            return;
        }

        TC_LOG_ERROR("scripts", "npc_durotar_shin_stonepillar: Summon The Wolf brought no wolf for %s; completing The Wolf and The Kodo without the fable",
            player->GetName());
        RemoveFableAuras(player);
        player->KilledMonsterCredit(NPC_THE_KODO);
    }
};

// Every login: 73919 and 73841 come back from the database (Legion saves them) and are taken off in OnLoadFromDB, right after
// Player::LoadFromDB and before AddPlayerToMap and LoginVerifyWorld (CharacterHandler.cpp): world thread, but the player is in no
// map yet, so nothing else touches him; only the player is touched (as the Badlands and Watershed telescope set-downs). A player
// who logged out in the 3 s between the credit and the return (the wolf lying dying) was saved at the kodos: with the quest complete
// and within 10 yd of a pair's midpoint (the kodos are invisible to everyone else, so nobody else stops there), he is put in front of
// Shin with Relocate before the client is told where he is, as the story's end would have (ours)
class player_durotar_wolf_and_kodo_login : public PlayerScript
{
public:
    player_durotar_wolf_and_kodo_login() : PlayerScript("player_durotar_wolf_and_kodo_login") { }

    void OnLoadFromDB(Player* player) override
    {
        RemoveFableAuras(player);

        if (player->GetMapId() != 1 || !player->IsAlive() || player->GetQuestStatus(QUEST_THE_WOLF_AND_THE_KODO) != QUEST_STATUS_COMPLETE)
            return;

        bool atPair = false;
        for (Position const& mid : KodoPairMidpoints)
            if (player->GetExactDist2d(mid.GetPositionX(), mid.GetPositionY()) < 10.0f)
                atPair = true;
        if (!atPair)
            return;

        player->Relocate(ShinReturnPos.GetPositionX(), ShinReturnPos.GetPositionY(), ShinReturnPos.GetPositionZ(), ShinReturnPos.GetOrientation());
        player->SetFallInformation(0, ShinReturnPos.GetPositionZ());
        // LoadFromDB stored the recall position at the saved spot
        player->SaveRecallPosition();
    }
};

// 73919 - Durotar Quest Invis 1 - Wolf and Kodos
// On the kodos and the wolf the invisibility works as it is. On a player its invisibility effect is not applied (it would blind him
// to every unit without type-7 detection, see above); he is hidden the server-side way instead while the aura lasts, and its
// detection effect lets him see the kodos and the wolves
class spell_durotar_wolf_and_kodos_invisibility : public AuraScript
{
    PrepareAuraScript(spell_durotar_wolf_and_kodos_invisibility);

    void HandleApply(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        Player* player = GetTarget()->ToPlayer();
        if (!player)
            return;

        PreventDefaultAction();
        if (!player->IsVisible())
            return;

        _hidden = true;
        player->SetVisible(false);
    }

    void HandleRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        if (!GetTarget()->IsPlayer())
            return;

        PreventDefaultAction();
        if (!_hidden)
            return;

        _hidden = false;
        GetTarget()->SetVisible(true);
    }

    void Register() override
    {
        OnEffectApply += AuraEffectApplyFn(spell_durotar_wolf_and_kodos_invisibility::HandleApply, EFFECT_0, SPELL_AURA_MOD_INVISIBILITY, AURA_EFFECT_HANDLE_CHANGE_AMOUNT_SEND_FOR_CLIENT_MASK);
        OnEffectRemove += AuraEffectRemoveFn(spell_durotar_wolf_and_kodos_invisibility::HandleRemove, EFFECT_0, SPELL_AURA_MOD_INVISIBILITY, AURA_EFFECT_HANDLE_CHANGE_AMOUNT_SEND_FOR_CLIENT_MASK);
    }

    bool _hidden = false;
};

// 73851 - Dash (The Wolf's bar: +60 % speed for 5 s; effect 1, a script effect on the rider, tells the next line of the story)
// The line is told after the cast, not from effect 1: its target, the rider (TARGET_UNIT_PASSENGER_0), is hidden server-side
class spell_durotar_wolf_dash : public SpellScript
{
    PrepareSpellScript(spell_durotar_wolf_dash);

    void HandleAfterCast()
    {
        if (Creature* wolf = GetCaster()->ToCreature())
            if (wolf->GetEntry() == NPC_THE_WOLF && wolf->IsAIEnabled)
                wolf->AI()->DoAction(ACTION_WOLF_DASH_LINE);
    }

    void Register() override
    {
        AfterCast += SpellCastFn(spell_durotar_wolf_dash::HandleAfterCast);
    }
};

} // namespace

void AddSC_durotar_rides()
{
    RegisterCreatureAI(npc_northwatch_caravan_spawner);
    RegisterCreatureAI(npc_northwatch_caravan);
    RegisterCreatureAI(npc_durotar_shin_stonepillar);
    RegisterCreatureAI(npc_durotar_the_wolf);
    RegisterCreatureAI(npc_durotar_the_kodo);
    new player_durotar_wolf_and_kodo_login();
    RegisterAuraScript(spell_durotar_wolf_and_kodos_invisibility);
    RegisterSpellScript(spell_durotar_wolf_dash);
}
