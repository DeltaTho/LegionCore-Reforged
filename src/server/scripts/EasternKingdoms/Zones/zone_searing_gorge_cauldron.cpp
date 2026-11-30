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

// Searing Gorge: the Cauldron and the Slag Pit (the Brotherhood Flying Machine, the pillow event).
//
// Research: internal notes C-cauldron.md (event briefs E1, E2). The behaviour is MoP's
// (MoP 5.4.8 zone_searing_gorge_cauldron.cpp), translated to Legion's vehicle, motion and gameobject code. What is sourced and
// what is ours is said at each script.

#include "ScriptMgr.h"
#include "ScriptedCreature.h"
#include "CombatAI.h"
#include "CreatureTextMgr.h"
#include "GameObject.h"
#include "GameObjectAI.h"
#include "MotionMaster.h"
#include "ObjectAccessor.h"
#include "Player.h"
#include "TemporarySummon.h"
#include "Vehicle.h"
#include "zone_hillsbrad_scene.h"   // HoldInAir / ScheduleGravityRestore: the rider kept in the air across a seat change
#include <algorithm>
#include <limits>
#include <mutex>
#include <type_traits>
#include <unordered_map>
#include <vector>

// ---------------------------------------------------------------------------------------------------------------------------
// Operation: Stir the Cauldron 28052
// ---------------------------------------------------------------------------------------------------------------------------

enum StirTheCauldron
{
    QUEST_OPERATION_STIR_THE_CAULDRON   = 28052,

    NPC_BROTHERHOOD_FLYING_MACHINE      = 47467,   // also the objective's credit entry ("Secure entrance into the Slag Pit")
    NPC_CAULDRON_DEFENDER               = 47470,

    TALK_MACHINE_CLEAR_THE_TERRACE      = 3,       // Legion's sniffed row: BroadcastText 47787, RAID_BOSS_WHISPER

    SEAT_PASSENGER                      = 0,       // VehicleSeat 8969: no control, no cast (the flight)
    SEAT_GUNNER                         = 1,       // VehicleSeat 8970: CAN_CONTROL + CAN_CAST (the action bar with 88496 Shoot)

    POINT_MACHINE_HOVER                 = 1,
    POINT_MACHINE_LANDING               = 2,

    EVENT_MACHINE_NO_RIDER              = 1,
    EVENT_MACHINE_TAKE_OFF              = 2,
    EVENT_MACHINE_CHECK                 = 3,
    EVENT_MACHINE_DEFENDER              = 4,
    EVENT_MACHINE_DEFENDERS_SHOOT       = 5,
    EVENT_MACHINE_GUN_TIMEOUT           = 6,
    EVENT_MACHINE_LAND                  = 7,
    EVENT_MACHINE_TERRACE_CLEAR         = 8,
    EVENT_MACHINE_HOVER                 = 9,
};

namespace
{
    // The flight: MoP's 33 `waypoints` rows of 47467, points 1-31 as they were. Point 32 (-6924.16,-1259.72,183.36) sat 4 yd above
    // the terrace floor; the hover point is raised to 195 (ours) so that the gun's 5 yd circle is aimed down at the terrace. The
    // landing is at the Slag Pit entrance, by the Slag Pit Rendan.
    G3D::Vector3 const MachineFlight[] =
    {
        { -6568.65f, -1164.91f, 315.744f }, { -6579.04f, -1163.29f, 315.494f }, { -6589.52f, -1172.35f, 313.889f },
        { -6599.08f, -1186.61f, 311.651f }, { -6610.93f, -1203.42f, 310.201f }, { -6617.02f, -1212.21f, 308.402f },
        { -6625.55f, -1224.29f, 305.097f }, { -6637.58f, -1241.95f, 302.045f }, { -6646.11f, -1254.19f, 302.561f },
        { -6655.05f, -1267.77f, 298.156f }, { -6663.65f, -1280.64f, 297.009f }, { -6673.08f, -1294.17f, 293.162f },
        { -6685.47f, -1310.63f, 289.104f }, { -6699.52f, -1325.65f, 285.111f }, { -6713.69f, -1337.52f, 282.325f },
        { -6730.53f, -1350.28f, 278.068f }, { -6746.39f, -1361.68f, 272.226f }, { -6762.47f, -1371.77f, 263.259f },
        { -6779.96f, -1378.52f, 250.393f }, { -6798.62f, -1384.74f, 236.811f }, { -6819.92f, -1391.83f, 222.098f },
        { -6840.49f, -1395.98f, 210.642f }, { -6857.32f, -1397.04f, 201.431f }, { -6875.67f, -1392.32f, 192.422f },
        { -6889.87f, -1380.98f, 188.206f }, { -6907.67f, -1367.36f, 184.374f }, { -6921.59f, -1351.01f, 182.994f },
        { -6929.33f, -1337.27f, 182.371f }, { -6936.93f, -1317.71f, 182.413f }, { -6943.07f, -1295.88f, 183.618f },
        { -6939.26f, -1272.98f, 185.507f },
    };

    G3D::Vector3 const MachineHoverPoint    = { -6924.16f, -1259.72f, 195.0f };
    Position const MachineLandingPoint      = { -6911.87f, -1247.96f, 180.131f, 0.77f };

    // Where the Cauldron Defenders appear: the 17 static 47470 spawns MoP had on the terrace (sniff copies of the 88502 summon;
    // Legion had 65 of them, removed by 2026_11_24_42), all on the terrace floor and within 35 yd of the hover point, as 88502's
    // random 35 yd destination
    Position const DefenderPoints[] =
    {
        { -6902.98f, -1232.79f, 178.506f, 3.14151f }, { -6900.95f, -1247.26f, 177.158f, 3.14159f }, { -6908.04f, -1265.40f, 178.445f, 3.14143f },
        { -6904.42f, -1228.39f, 178.381f, 3.14131f }, { -6903.48f, -1227.04f, 178.381f, 3.14159f }, { -6906.35f, -1247.64f, 177.990f, 3.14184f },
        { -6899.13f, -1233.24f, 179.033f, 3.14159f }, { -6906.52f, -1246.53f, 178.144f, 3.14184f }, { -6906.80f, -1258.89f, 178.320f, 3.14139f },
        { -6901.76f, -1249.18f, 177.427f, 3.14159f }, { -6909.06f, -1252.66f, 178.428f, 3.14159f }, { -6902.25f, -1232.58f, 178.589f, 3.14159f },
        { -6907.29f, -1255.06f, 178.404f, 3.14159f }, { -6902.62f, -1263.49f, 178.578f, 3.14159f }, { -6903.53f, -1243.35f, 178.000f, 3.14159f },
        { -6903.99f, -1267.82f, 178.471f, 3.14159f }, { -6907.20f, -1267.84f, 178.469f, 3.14159f },
    };

    // Ours (MoP user question 7: the sources give no count, no hover time and no control): three defenders on the terrace at a
    // time, the terrace is "clear" after ten of them are shot, or after 90 s so that a player who cannot aim still gets through
    uint8  const DefendersAtOnce        = 3;
    uint8  const DefenderKillsNeeded    = 10;
    uint8  const DefenderSummonCap      = 40;       // a hard cap on summons for one flight (timeouts are replaced too)
    uint32 const DefenderLifetime       = 60000;    // 88502's duration
    uint32 const GunPhaseTimeout        = 90000;
    uint32 const SeatChangeGrace        = 2000;     // Unit::ChangeSeat seats the rider again one update later (VehicleJoinEvent)
    float  const MachineFlightSpeed     = 3.0f;     // x 7 yd/s: the flight takes about half a minute (ours)

    // Logout set-downs (player_searing_gorge_cauldron_flight): written on the rider's map thread, read on the world thread
    std::mutex MachineSetDownLock;
    std::unordered_map<ObjectGuid, Position> MachineSetDowns;
}

/*######
## 47467 Brotherhood Flying Machine (VehicleId 1266; summoned by 88498, cast by the player through Lanie Reed 2941's / Grisha
## 3305's option 47631, 2026_11_24_42)
##
## What the player sees (sources: quest text, wiki notes, Wowhead 28052 comment 2011-12-11 [+1], DB2 88496 / 88502 / 88645,
## broadcast 47787, screenshot npc47467_202169: the player in the machine's cockpit seat): the machine appears beside him with
## him in its seat and flies down into the Cauldron towards the Slag Pit entrance. Over the landing terrace it stops and hovers;
## he gets the whisper "Clear the terrace for landing!  Shoot at Cauldron Defenders!" and an action bar with Shoot (88496: fire
## damage in a 5 yd circle he places on the ground); Cauldron Defenders appear on the terrace and die in one shot. Once the
## terrace is clear: credit ("Secure entrance into the Slag Pit"), the bar goes, the machine sets down at the entrance, he is
## put on the ground by the Slag Pit Rendan and the machine is gone.
## Ours: the hover height, the seat change for the gun (seat 1 is the one with CAN_CONTROL + CAN_CAST; both seats use the same
## attachment, so the view does not move), the counts and the 90 s rule, the take-off lift, the defenders standing passive and
## only playing a rifle animation at the machine, the logout set-down.
##
## Legion's code paths (each read in this tree):
## - Boarding: Spell::EffectSummonType, SUMMON_CATEGORY_VEHICLE, summons the machine with the player as summoner (TempSummon
##   ::InitSummon -> IsSummonedBy) and then has him cast the hardcoded ride 46598 on it, triggered; with no seat given
##   Vehicle::AddPassenger takes the first seat usable by override (8969, FlagsB 0x2000000) = seat 0, and VehicleJoinEvent
##   removes a mount. The machine takes the player's faction (the summon effect and TempSummon::InitStats for a vehicle), which
##   is hostile to the defenders' 54, so 88496 (TARGET_UNIT_DEST_AREA_ENEMY, cast by the machine) hits them.
## - The machine is the player's minion: Unit::_ExitVehicle despawns it 200 ms after he gets off, whatever the reason.
## - Neither seat has CAN_ENTER_OR_EXIT: the rider cannot leave by himself.
## - Unit::ChangeSeat is asynchronous: Vehicle::RemovePassenger calls PassengerBoarded(false) at once (ignored here while the
##   seat changes), the VehicleJoinEvent seats him again on the next update and calls PassengerBoarded(true); in between the
##   rider has no vehicle. Seat 1 charms the machine there (Unit::SetCharmedBy -> OnCharmed(true), and its action bar from
##   creature_template.spell1 88496); leaving it, Unit::RemoveCharmedBy resets the motion master and calls OnCharmed(false).
##   OnCharmed is overridden with an empty body: CreatureAI's would swap this AI out for the charm, VehicleAI's does nothing
##   without vehicle conditions.
## - Creature::UpdateMovementFlags turns gravity back on for a creature without a Flight movement row (47467 has none in
##   creature_template_movement): SetFlightMovement keeps it off in the air.
## - Unit::_ExitVehicle does not reset the rider's fall information (TrinityCore does): he boarded at z ~310 and gets off at
##   z ~180, so it is restarted at the ground he is put on, for every exit (as npc_sharpbeak).
## - CreatureAI has no Unsummoned hook: if the machine is removed with its rider (logout), the defenders time out by
##   themselves (60 s).
######*/

struct npc_searing_gorge_flying_machine : public VehicleAI
{
    npc_searing_gorge_flying_machine(Creature* creature) : VehicleAI(creature) { }

    void IsSummonedBy(Unit* summoner) override
    {
        Player* player = summoner ? summoner->ToPlayer() : nullptr;
        if (!player)
        {
            me->DespawnOrUnsummon();
            return;
        }

        _playerGUID = player->GetGUID();

        // The ride is cast triggered right after this (a mounted or shapeshifted player is not refused): get him off his mount
        // and out of a form first, as the Eastern Plaguelands caravan does
        player->RemoveAurasByType(SPELL_AURA_MOUNTED);
        player->RemoveAurasByType(SPELL_AURA_MOD_SHAPESHIFT);

        me->SetReactState(REACT_PASSIVE);
        me->SetFlightMovement(CreatureFlightMovementType::DisableGravity);
        me->SetCanFly(true);
        me->SetDisableGravity(true);
        me->SetSpeed(MOVE_FLIGHT, MachineFlightSpeed);
        me->SetSpeed(MOVE_RUN, MachineFlightSpeed);
        me->setActive(true);

        // 88498 seats the player right after the summon; should that not happen, the machine goes
        _events.ScheduleEvent(EVENT_MACHINE_NO_RIDER, 2000);
    }

    void PassengerBoarded(Unit* passenger, int8 seatId, bool apply) override
    {
        if (!passenger || passenger->GetGUID() != _playerGUID)
            return;

        if (apply)
        {
            if (!_started)
            {
                _started = true;
                _events.CancelEvent(EVENT_MACHINE_NO_RIDER);
                _events.ScheduleEvent(EVENT_MACHINE_TAKE_OFF, 2000);
                _events.ScheduleEvent(EVENT_MACHINE_CHECK, 1000);
            }

            // Seated again after a seat change
            if (seatId == _seatWanted)
                _seatGrace = 0;

            // In the gun seat he moves the machine himself (it is charmed now): hold it where it hovers
            if (seatId == SEAT_GUNNER && _gunPhase)
                me->SetControlled(true, UNIT_STATE_ROOT);
            return;
        }

        // Taken off by Unit::ChangeSeat: he is seated again on the next update
        if (_changingSeat)
            return;

        // Off the machine: put down at the landing, or out early (logout, death, a teleport). The fall starts at the ground the
        // exit puts him on (CalcExitVehiclePos)
        if (Player* rider = passenger->ToPlayer())
        {
            Position ground;
            CalcExitVehiclePos(ground);
            rider->SetFallInformation(0, ground.GetPositionZ());
            // Vehicle::RemovePassenger casts Parachute on a rider it thinks is flying; the exit spline puts him on the ground
            rider->RemoveAurasDueToSpell(VEHICLE_SPELL_PARACHUTE);

            // Held in the air since a seat change (ChangeRiderSeat): gravity back once the exit has put him on the ground
            if (_heldInAir)
                ScheduleGravityRestore(rider);
        }

        // He is already being taken off (Unit::_ExitVehicle is on the stack): End must not exit him again
        End(true);
    }

    // Unit::_ExitVehicle asks here for every exit: the rider is put on the ground under the machine (at the landing that is the
    // entrance floor; a rider who dies in the air comes down under it)
    void CalcExitVehiclePos(Position& pos) override
    {
        float x = me->GetPositionX();
        float y = me->GetPositionY();
        float z = me->GetPositionZ();
        me->UpdateGroundPositionZ(x, y, z);
        pos.Relocate(x, y, z, me->GetOrientation());
    }

    // CreatureAI::OnCharmed would hand the machine to a charm AI while the player sits in the gun seat; this script flies it
    void OnCharmed(bool /*apply*/) override { }

    void JustDied(Unit* /*killer*/) override
    {
        End();
    }

    void JustSummoned(Creature* summon) override
    {
        if (summon->GetEntry() != NPC_CAULDRON_DEFENDER)
            return;

        _defenders.push_back(summon->GetGUID());
        summon->SetReactState(REACT_PASSIVE);
        summon->SetFacingToObject(me);
    }

    void SummonedCreatureDies(Creature* summon, Unit* /*killer*/) override
    {
        if (summon->GetEntry() != NPC_CAULDRON_DEFENDER || _done || !_gunPhase)
            return;

        ++_defenderKills;
        if (_defenderKills >= DefenderKillsNeeded)
        {
            // Not from inside the gun's own hit: the seat change takes the charm off, and Unit::RemoveCharmedBy stops the
            // machine's current spell (88496, still executing)
            _events.CancelEvent(EVENT_MACHINE_DEFENDER);
            _events.ScheduleEvent(EVENT_MACHINE_TERRACE_CLEAR, 500);
            return;
        }

        _events.ScheduleEvent(EVENT_MACHINE_DEFENDER, 1500);
    }

    // A defender whose 60 s ran out is replaced
    void SummonedCreatureDespawn(Creature* summon) override
    {
        if (summon->GetEntry() != NPC_CAULDRON_DEFENDER || _done || !_gunPhase || !summon->IsAlive())
            return;

        _events.ScheduleEvent(EVENT_MACHINE_DEFENDER, 1500);
    }

    void MovementInform(uint32 type, uint32 id) override
    {
        if (type != EFFECT_MOTION_TYPE || _done)
            return;

        // Not inside MovementInform (the motion master is finalizing the path): the next step runs from UpdateAI
        if (id == POINT_MACHINE_HOVER)
            _events.ScheduleEvent(EVENT_MACHINE_HOVER, 100);
        else if (id == POINT_MACHINE_LANDING)
            _events.ScheduleEvent(EVENT_MACHINE_LAND, 500);
    }

    void AttackStart(Unit* /*who*/) override { }
    void MoveInLineOfSight(Unit* /*who*/) override { }
    void EnterEvadeMode() override { }

    void UpdateAI(uint32 diff) override
    {
        VehicleAI::UpdateAI(diff);

        if (_done)
            return;

        if (_seatGrace)
            _seatGrace = _seatGrace > diff ? _seatGrace - diff : 0;

        _events.Update(diff);
        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_MACHINE_NO_RIDER:
                    if (!_started)
                    {
                        TC_LOG_ERROR("scripts", "npc_searing_gorge_flying_machine: nobody boarded the machine (summoner %s); it goes",
                            _playerGUID.ToString().c_str());
                        End();
                        return;
                    }
                    break;
                case EVENT_MACHINE_TAKE_OFF:
                    TakeOff();
                    break;
                case EVENT_MACHINE_CHECK:
                    if (!HasRider())
                    {
                        End();
                        return;
                    }
                    _events.ScheduleEvent(EVENT_MACHINE_CHECK, 1000);
                    break;
                case EVENT_MACHINE_HOVER:
                    StartGunPhase();
                    break;
                case EVENT_MACHINE_DEFENDER:
                    FillTerrace();
                    break;
                case EVENT_MACHINE_DEFENDERS_SHOOT:
                    DefendersShoot();
                    _events.ScheduleEvent(EVENT_MACHINE_DEFENDERS_SHOOT, 2500);
                    break;
                case EVENT_MACHINE_GUN_TIMEOUT:
                case EVENT_MACHINE_TERRACE_CLEAR:
                    TerraceClear();
                    break;
                case EVENT_MACHINE_LAND:
                    Land();
                    return;
                default:
                    break;
            }

            if (_done)
                return;
        }
    }

    // A rider in the air: from boarding until the set-down at the entrance (player_searing_gorge_cauldron_flight)
    bool IsCarryingInTheAir() const { return _started && !_done; }

private:
    Player* GetRider() const
    {
        return ObjectAccessor::GetPlayer(*me, _playerGUID);
    }

    // The rider sits on the machine, or is between two seats of it (Unit::ChangeSeat: one update without a vehicle)
    bool HasRider() const
    {
        Player* player = GetRider();
        if (!player || !player->IsInWorld() || !player->IsAlive())
            return false;

        return player->GetVehicleBase() == me || _seatGrace > 0;
    }

    // Lifts straight up first (ours), so that the line to the first path point does not cut through Thorium Point's tents, then
    // flies the path to the hover point (MoveSmoothFlyPath: the spline's first point is replaced by the machine's own position)
    void TakeOff()
    {
        std::vector<G3D::Vector3> path;
        path.emplace_back(me->GetPositionX(), me->GetPositionY(), me->GetPositionZ());
        path.emplace_back(me->GetPositionX(), me->GetPositionY(), std::max(me->GetPositionZ() + 12.0f, MachineFlight[0].z));
        for (G3D::Vector3 const& point : MachineFlight)
            path.push_back(point);
        path.push_back(MachineHoverPoint);

        me->GetMotionMaster()->Clear();
        me->GetMotionMaster()->MoveSmoothFlyPath(POINT_MACHINE_HOVER, path.data(), path.size());
    }

    void StartGunPhase()
    {
        Player* player = GetRider();
        if (!player || player->GetVehicleBase() != me)
        {
            End();
            return;
        }

        _gunPhase = true;
        me->StopMoving();
        me->SetFacingTo(me->GetAngle(&MachineLandingPoint));

        // The whisper goes to the rider (the DB2's 88645 Plane Boss Whisper would aim at passenger 0)
        Talk(TALK_MACHINE_CLEAR_THE_TERRACE, player->GetGUID());

        // Seat 1 brings the action bar (Shoot); PassengerBoarded roots the machine once he is seated there
        ChangeRiderSeat(player, SEAT_GUNNER);

        for (uint8 i = 0; i < DefendersAtOnce; ++i)
            SummonDefender();

        _events.ScheduleEvent(EVENT_MACHINE_DEFENDERS_SHOOT, 2000);
        _events.ScheduleEvent(EVENT_MACHINE_GUN_TIMEOUT, GunPhaseTimeout);
    }

    void SummonDefender()
    {
        if (_defendersSummoned >= DefenderSummonCap)
            return;

        // A point no living defender stands on
        std::vector<Position const*> free;
        for (Position const& point : DefenderPoints)
        {
            bool taken = false;
            for (ObjectGuid const& guid : _defenders)
                if (Creature* defender = ObjectAccessor::GetCreature(*me, guid))
                    if (defender->IsAlive() && defender->GetExactDist2d(&point) < 2.0f)
                        taken = true;
            if (!taken)
                free.push_back(&point);
        }
        if (free.empty())
            return;

        Position const* point = free[urand(0, free.size() - 1)];
        if (me->SummonCreature(NPC_CAULDRON_DEFENDER, *point, TEMPSUMMON_TIMED_DESPAWN, DefenderLifetime))
            ++_defendersSummoned;
    }

    uint8 LivingDefenders() const
    {
        uint8 count = 0;
        for (ObjectGuid const& guid : _defenders)
            if (Creature* defender = ObjectAccessor::GetCreature(*me, guid))
                if (defender->IsAlive() && defender->IsInWorld())
                    ++count;
        return count;
    }

    void FillTerrace()
    {
        if (!_gunPhase)
            return;

        for (uint8 alive = LivingDefenders(); alive < DefendersAtOnce; ++alive)
            SummonDefender();
    }

    // The defenders aim their rifles at the machine (an animation only: they are passive and never put anyone in combat)
    void DefendersShoot()
    {
        for (ObjectGuid const& guid : _defenders)
            if (Creature* defender = ObjectAccessor::GetCreature(*me, guid))
                if (defender->IsAlive() && roll_chance_i(60))
                {
                    defender->SetFacingToObject(me);
                    defender->HandleEmoteCommand(EMOTE_ONESHOT_ATTACK_RIFLE);
                }
    }

    // Ten defenders shot, or 90 s: credit, the bar goes, the machine sets down at the entrance
    void TerraceClear()
    {
        if (!_gunPhase || _done)
            return;

        _gunPhase = false;
        _events.CancelEvent(EVENT_MACHINE_DEFENDER);
        _events.CancelEvent(EVENT_MACHINE_DEFENDERS_SHOOT);
        _events.CancelEvent(EVENT_MACHINE_GUN_TIMEOUT);
        _events.CancelEvent(EVENT_MACHINE_TERRACE_CLEAR);
        DespawnDefenders();

        Player* player = GetRider();
        if (!player || player->GetVehicleBase() != me)
        {
            End();
            return;
        }

        // Only while the quest is in progress (abandoned or done: the flight without credit)
        if (player->GetQuestStatus(QUEST_OPERATION_STIR_THE_CAULDRON) == QUEST_STATUS_INCOMPLETE)
            player->KilledMonsterCredit(NPC_BROTHERHOOD_FLYING_MACHINE);

        // Back to seat 0: Unit::RemoveCharmedBy (within the seat change) takes the bar away and resets the motion master
        ChangeRiderSeat(player, SEAT_PASSENGER);
        me->SetControlled(false, UNIT_STATE_ROOT);
        me->SetCanFly(true);
        me->SetDisableGravity(true);

        G3D::Vector3 const path[] =
        {
            { me->GetPositionX(), me->GetPositionY(), me->GetPositionZ() },
            { MachineLandingPoint.GetPositionX(), MachineLandingPoint.GetPositionY(), MachineLandingPoint.GetPositionZ() },
        };
        me->GetMotionMaster()->Clear();
        me->GetMotionMaster()->MoveSmoothFlyPath(POINT_MACHINE_LANDING, path, std::extent<decltype(path)>::value);
    }

    // At the entrance: the player gets off (End -> ExitVehicle; the machine, his minion, despawns)
    void Land()
    {
        End();
    }

    void ChangeRiderSeat(Player* player, int8 seatId)
    {
        if (player->GetVehicleBase() != me)
            return;

        _seatWanted = seatId;
        _seatGrace = SeatChangeGrace;

        // Both seats (8969 0x4010800b, 8970 0x6010880b) lack VEHICLE_SEAT_FLAG_DISABLE_GRAVITY, and Legion turns a rider's
        // gravity off only for such a seat (MoP's AddPassenger did it for every non-control seat): with gravity on, the new
        // seat's boarding spline (VehicleJoinEvent) is a ground spline, and the client puts the rider and his view down on the
        // terrace ~17 yd under the hovering machine (as the Hillsbrad scene cameras, 5a110821). Held in the air for the rest
        // of the flight; the exit gives the gravity back (PassengerBoarded, End)
        HoldInAir(player);
        _heldInAir = true;

        _changingSeat = true;
        player->ChangeSeat(seatId);
        _changingSeat = false;

        // Vehicle::RemovePassenger casts Parachute on a rider it thinks is flying; nobody got out
        player->RemoveAurasDueToSpell(VEHICLE_SPELL_PARACHUTE);
    }

    void DespawnDefenders()
    {
        for (ObjectGuid const& guid : _defenders)
            if (Creature* defender = ObjectAccessor::GetCreature(*me, guid))
                defender->DespawnOrUnsummon();
        _defenders.clear();
    }

    // Every end: the defenders go, the machine goes; no credit unless the terrace was cleared (TerraceClear). Taking the rider
    // off calls PassengerBoarded(false), which comes back here with riderLeaving (nothing more to do then)
    void End(bool riderLeaving = false)
    {
        if (_done)
            return;

        _done = true;
        _gunPhase = false;
        _events.Reset();
        DespawnDefenders();

        if (!riderLeaving)
            if (Player* player = GetRider())
            {
                if (player->GetVehicleBase() == me)
                    player->ExitVehicle();
                // Between the two halves of a seat change: no exit comes, so the gravity goes back here (RestoreGravity waits
                // while he is on a vehicle; should the pending join seat him again, the machine's despawn takes him off
                // through PassengerBoarded)
                else if (_heldInAir)
                    ScheduleGravityRestore(player);
            }

        me->DespawnOrUnsummon(500);
    }

    EventMap _events;
    ObjectGuid _playerGUID;
    std::vector<ObjectGuid> _defenders;
    uint32 _seatGrace = 0;
    int8 _seatWanted = SEAT_PASSENGER;
    uint8 _defenderKills = 0;
    uint8 _defendersSummoned = 0;
    bool _started = false;
    bool _gunPhase = false;
    bool _changingSeat = false;
    bool _heldInAir = false;    // gravity off since a seat change (ChangeRiderSeat), until he is taken off
    bool _done = false;
};

// A player who logs out on the machine is saved where it was, high over the Cauldron (WorldSession::LogoutPlayer saves him
// before PlayerScript::OnLogout and before he is taken off the vehicle), and would fall to his death at the next login. Ours
// (MoP did the same with a route test): such a rider logs in at the landing point by the Slag Pit entrance, as if the flight had
// ended there (with or without the credit, which only the cleared terrace gives). Decided at logout on the map thread, where the
// vehicle is known; applied with Relocate in OnLoadFromDB, before the client is told where he is (world thread: only the player
// and this list are touched). As player_hinterlands_sharpbeak_logout: a flight cut by a server shutdown or crash is not
// remembered.
class player_searing_gorge_cauldron_flight : public PlayerScript
{
public:
    player_searing_gorge_cauldron_flight() : PlayerScript("player_searing_gorge_cauldron_flight") { }

    // The player's map thread, after the save, still seated
    void OnLogout(Player* player) override
    {
        Unit* base = player->GetVehicleBase();
        Creature* machine = base ? base->ToCreature() : nullptr;
        if (!machine || machine->GetEntry() != NPC_BROTHERHOOD_FLYING_MACHINE || !machine->IsAIEnabled)
            return;

        npc_searing_gorge_flying_machine const* ai = dynamic_cast<npc_searing_gorge_flying_machine const*>(machine->AI());
        if (!ai || !ai->IsCarryingInTheAir())
            return;

        TC_LOG_DEBUG("scripts", "player_searing_gorge_cauldron_flight: %s logged out on the Brotherhood Flying Machine", player->GetName());

        std::lock_guard<std::mutex> guard(MachineSetDownLock);
        MachineSetDowns[player->GetGUID()] = MachineLandingPoint;
    }

    // The world thread, before the player is on any map: only the player and the list
    void OnLoadFromDB(Player* player) override
    {
        Position setDown;
        {
            std::lock_guard<std::mutex> guard(MachineSetDownLock);
            auto itr = MachineSetDowns.find(player->GetGUID());
            if (itr == MachineSetDowns.end())
                return;

            setDown = itr->second;
            MachineSetDowns.erase(itr);
        }

        if (!player->IsAlive() || player->GetMapId() != 0)
            return;

        TC_LOG_DEBUG("scripts", "player_searing_gorge_cauldron_flight: %s logged out on the machine at %.1f %.1f %.1f, setting them down",
            player->GetName(), player->GetPositionX(), player->GetPositionY(), player->GetPositionZ());
        player->Relocate(setDown.GetPositionX(), setDown.GetPositionY(), setDown.GetPositionZ(), setDown.GetOrientation());
        player->SetFallInformation(0, setDown.GetPositionZ());
        // LoadFromDB stored the recall position at the saved spot
        player->SaveRecallPosition();
    }
};

// ---------------------------------------------------------------------------------------------------------------------------
// The pillow event: Kill 'em With Sleep Deprivation 28057, Look at the Size of It! 28058
// ---------------------------------------------------------------------------------------------------------------------------

enum PillowEvent
{
    QUEST_LOOK_AT_THE_SIZE_OF_IT        = 28058,
    ITEM_PILLACLENCHERS_PILLOW          = 62933,   // starts 28058 (ItemSparse StartQuestID)

    GO_PILLOW_EVENT_GENERATOR           = 179829,  // "Dark Iron Pillow Event Generator", one spawn in the bunk hall (25945012)

    NPC_SLEEPY_DARK_IRON_WORKER         = 14635,
    NPC_CHAMBERMAID_PILLACLENCHER       = 14636,

    TALK_WORKER_NOT_UNPUNISHED          = 0,       // Legion's row: BroadcastText 9800 "We'll not let this act of madness go unpunished!"
    TALK_WORKER_OUR_PILLAS              = 1,       // BroadcastText 9799 "Our pillas! Someone has stolen our pillas!" (2026_11_24_45)
    TALK_CHAMBERMAID_THIEVES            = 0,       // Legion's row: BroadcastText 9810 "Thieves! Scallywags! Rapscallions! ..."

    ACTION_PILLOW_TAKEN                 = 1,

    EVENT_PILLOW_GANG_1                 = 1,
    EVENT_PILLOW_GANG_2                 = 2,
    EVENT_PILLOW_CHAMBERMAID            = 3,
    EVENT_PILLOW_END                    = 4,

    POINT_SLEEPY_PATROL                 = 1,
};

namespace
{
    // Sourced (Wowhead 28057 comments 2011-12-30 [+2] "every 5 minutes after you loot the first pillow" with the times 13:06 /
    // 13:11 / 13:16, 2010-12-27 [+62], 2009-12-24 [+14] "About 12 of these spawn and run as a group", 2011-03-18 [+15] "pace
    // back and forth through that hall" and never leave; 28058 2010-11-26 [+19] / 2013-09-21 [+1] the Chambermaid in the curved
    // hall): 5 min after the first pillow a gang and its yell, 5 min later a second gang and its yell, 5 min later the
    // Chambermaid and her yell. Ours: 10 workers per gang, the patrol line, the Chambermaid's 10 minutes out of combat, the end
    // of the cycle 25 min after the first pillow (the next pillow then starts a new cycle), the cap of 20 living workers, no
    // second Chambermaid while one lives.
    uint32 const PillowGangDelay        = 5 * MINUTE * IN_MILLISECONDS;
    uint32 const PillowChambermaidTime  = 10 * MINUTE * IN_MILLISECONDS;
    uint8  const PillowWorkerCap        = 20;

    // The gang appears where Legion's ten static Sleepy workers stood (178870-178879, removed by 2026_11_24_45)
    Position const SleepyGangPoints[] =
    {
        { -6533.57f, -1344.48f, 208.798f }, { -6540.60f, -1346.88f, 208.874f }, { -6543.31f, -1346.92f, 208.906f },
        { -6543.34f, -1345.34f, 208.890f }, { -6541.66f, -1344.94f, 208.878f }, { -6545.29f, -1346.00f, 208.906f },
        { -6540.70f, -1345.85f, 208.866f }, { -6544.54f, -1343.22f, 208.874f }, { -6542.71f, -1347.73f, 208.912f },
        { -6542.17f, -1343.94f, 208.870f },
    };

    // Legion's static Chambermaid's spot (179072, removed by 2026_11_24_45) = the Wowhead pin
    Position const ChambermaidPoint = { -6540.42f, -1348.01f, 208.904f, 2.5f };

    // The bunk hall's walkway, between the two curved rows of bunks (the pillow spots); floor z 208.8-209.0 (MoP's vmap check).
    // Ours.
    Position const SleepyPatrol[] =
    {
        { -6566.0f, -1318.0f, 208.8f }, { -6560.0f, -1332.0f, 208.8f }, { -6552.0f, -1341.0f, 209.0f },
        { -6541.0f, -1348.0f, 208.9f }, { -6528.0f, -1352.0f, 208.9f }, { -6514.0f, -1354.0f, 209.0f },
    };
}

/*######
## 179829 Dark Iron Pillow Event Generator (one spawn, displayId 0): the event's timeline. One cycle at a time; pillows taken
## while it runs change nothing. Everything it summons is public (the comments speak of other players' gangs and of a
## Chambermaid already waiting). GameObject::Update runs the AI only in loaded grids: with nobody in the Slag Pit the grid
## unloads, the summons with it, and the generator starts idle again.
######*/

struct go_searing_gorge_pillow_event_generator : public GameObjectAI
{
    go_searing_gorge_pillow_event_generator(GameObject* gameObject) : GameObjectAI(gameObject) { }

    void DoAction(int32 const action) override
    {
        if (action != ACTION_PILLOW_TAKEN || _running)
            return;

        _running = true;
        _events.Reset();
        _events.ScheduleEvent(EVENT_PILLOW_GANG_1, PillowGangDelay);
        _events.ScheduleEvent(EVENT_PILLOW_GANG_2, 2 * PillowGangDelay);
        _events.ScheduleEvent(EVENT_PILLOW_CHAMBERMAID, 3 * PillowGangDelay);
        _events.ScheduleEvent(EVENT_PILLOW_END, 3 * PillowGangDelay + PillowChambermaidTime);
    }

    void UpdateAI(uint32 diff) override
    {
        if (!_running)
            return;

        _events.Update(diff);
        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_PILLOW_GANG_1:
                    SummonGang(TALK_WORKER_OUR_PILLAS);
                    break;
                case EVENT_PILLOW_GANG_2:
                    SummonGang(TALK_WORKER_NOT_UNPUNISHED);
                    break;
                case EVENT_PILLOW_CHAMBERMAID:
                {
                    // She stays 10 min out of combat, then goes; on her death her SmartAI puts the Ornate Pillow at her body
                    // (2026_11_24_45)
                    Creature* old = _maidGUID.IsEmpty() ? nullptr : ObjectAccessor::GetCreature(*go, _maidGUID);
                    if (old && old->IsAlive())
                        break;
                    if (TempSummon* maid = go->SummonCreature(NPC_CHAMBERMAID_PILLACLENCHER, ChambermaidPoint,
                        TEMPSUMMON_TIMED_DESPAWN_OUT_OF_COMBAT, PillowChambermaidTime))
                    {
                        _maidGUID = maid->GetGUID();
                        sCreatureTextMgr->SendChat(maid, TALK_CHAMBERMAID_THIEVES);
                    }
                    break;
                }
                case EVENT_PILLOW_END:
                    _running = false;
                    break;
                default:
                    break;
            }
        }
    }

private:
    void SummonGang(uint8 talkGroup)
    {
        // Forget the dead and the gone; top the hall up to the cap
        uint8 living = 0;
        for (auto itr = _workers.begin(); itr != _workers.end();)
        {
            Creature* worker = ObjectAccessor::GetCreature(*go, *itr);
            if (worker && worker->IsAlive())
            {
                ++living;
                ++itr;
            }
            else
                itr = _workers.erase(itr);
        }

        bool yelled = false;
        for (Position const& point : SleepyGangPoints)
        {
            if (living >= PillowWorkerCap)
                break;

            TempSummon* worker = go->SummonCreature(NPC_SLEEPY_DARK_IRON_WORKER, point, TEMPSUMMON_CORPSE_TIMED_DESPAWN, 60000);
            if (!worker)
                continue;

            _workers.push_back(worker->GetGUID());
            ++living;
            if (!yelled)
            {
                yelled = true;
                sCreatureTextMgr->SendChat(worker, talkGroup);
            }
        }
    }

    EventMap _events;
    std::vector<ObjectGuid> _workers;
    ObjectGuid _maidGUID;
    bool _running = false;
};

/*######
## 179828 Dark Iron Pillow: opening one starts the generator's cycle. The pillow's lock (93) is opened by a spell, and
## Spell::SendLoot asks the object's AI (GossipHello with isUse) before it sends the loot; returning false lets the loot go on
## untouched. The chest's triggeredEvent 8540 has no event_scripts row in Legion or either TDB.
######*/

struct go_searing_gorge_dark_iron_pillow : public GameObjectAI
{
    go_searing_gorge_dark_iron_pillow(GameObject* gameObject) : GameObjectAI(gameObject) { }

    bool GossipHello(Player* /*player*/, bool /*isUse*/) override
    {
        if (GameObject* generator = go->FindNearestGameObject(GO_PILLOW_EVENT_GENERATOR, 100.0f))
            if (generator->AI())
                generator->AI()->DoAction(ACTION_PILLOW_TAKEN);
        return false;
    }
};

/*######
## 179832 Pillaclencher's Ornate Pillow: put at the Chambermaid's body for 5 minutes by her SmartAI (2026_11_24_45), clickable by
## everyone. Each player who has not taken Look at the Size of It! 28058 (rewarded counts as taken) and holds no Chambermaid
## Pillaclencher's Pillow 62933 (bank included) gets one; nobody gets a loot window, and the pillow stays for the next player.
## Sourced: the multi-click pillow at her body (Wowhead 28058 2011-02-27 [+4]), 62933 starting 28058 (7.3.5 DB2). In Legion a
## SmartGameObjectAI cannot stop the loot (its GossipHello always returns false), so this is a C++ AI returning true from
## GossipHello, which Spell::SendLoot asks before it sends the loot (lock 43 is opened by a spell).
######*/

struct go_searing_gorge_ornate_pillow : public GameObjectAI
{
    go_searing_gorge_ornate_pillow(GameObject* gameObject) : GameObjectAI(gameObject) { }

    bool GossipHello(Player* player, bool /*isUse*/) override
    {
        if (player->GetQuestStatus(QUEST_LOOK_AT_THE_SIZE_OF_IT) == QUEST_STATUS_NONE
            && !player->HasItemCount(ITEM_PILLACLENCHERS_PILLOW, 1, true))
            player->AddItem(ITEM_PILLACLENCHERS_PILLOW, 1);
        return true;
    }
};

/*######
## 14635 Sleepy Dark Iron Worker: summoned by the generator only. Paces the walkway of the bunk hall back and forth at a walk
## (ours) and fights whoever it meets (faction 54); after an evade it goes back to pacing from the nearest point.
######*/

struct npc_searing_gorge_sleepy_worker : public ScriptedAI
{
    npc_searing_gorge_sleepy_worker(Creature* creature) : ScriptedAI(creature)
    {
        // Each walks a little beside the line, so the gang does not move as one body
        _offsetX = frand(-2.0f, 2.0f);
        _offsetY = frand(-2.0f, 2.0f);
        _direction = urand(0, 1) ? 1 : -1;
    }

    void Reset() override
    {
        me->SetWalk(true);
        _index = NearestPatrolPoint();
        _moveTimer = urand(1000, 3000);
    }

    void MovementInform(uint32 type, uint32 id) override
    {
        if (type != POINT_MOTION_TYPE || id != POINT_SLEEPY_PATROL)
            return;

        int32 const last = int32(std::extent<decltype(SleepyPatrol)>::value) - 1;
        if (_index + _direction < 0 || _index + _direction > last)
            _direction = -_direction;
        _index += _direction;
        _moveTimer = urand(500, 2500);
    }

    void UpdateAI(uint32 diff) override
    {
        if (!UpdateVictim())
        {
            if (me->IsInEvadeMode() || me->GetMotionMaster()->GetCurrentMovementGeneratorType() != IDLE_MOTION_TYPE)
                return;

            if (_moveTimer <= diff)
            {
                _moveTimer = 5000;   // a point that cannot be reached is tried again
                Position const& point = SleepyPatrol[_index];
                me->GetMotionMaster()->MovePoint(POINT_SLEEPY_PATROL, point.GetPositionX() + _offsetX, point.GetPositionY() + _offsetY,
                    point.GetPositionZ());
            }
            else
                _moveTimer -= diff;
            return;
        }

        DoMeleeAttackIfReady();
    }

private:
    int32 NearestPatrolPoint() const
    {
        int32 best = 0;
        float bestDist = std::numeric_limits<float>::max();
        for (int32 i = 0; i < int32(std::extent<decltype(SleepyPatrol)>::value); ++i)
        {
            float const dist = me->GetExactDist2d(&SleepyPatrol[i]);
            if (dist < bestDist)
            {
                bestDist = dist;
                best = i;
            }
        }
        return best;
    }

    float _offsetX = 0.0f;
    float _offsetY = 0.0f;
    int32 _index = 0;
    int32 _direction = 1;
    uint32 _moveTimer = 0;
};

void AddSC_searing_gorge_cauldron()
{
    RegisterCreatureAI(npc_searing_gorge_flying_machine);
    new player_searing_gorge_cauldron_flight();
    RegisterGameObjectAI(go_searing_gorge_pillow_event_generator);
    RegisterGameObjectAI(go_searing_gorge_dark_iron_pillow);
    RegisterGameObjectAI(go_searing_gorge_ornate_pillow);
    RegisterCreatureAI(npc_searing_gorge_sleepy_worker);
}
