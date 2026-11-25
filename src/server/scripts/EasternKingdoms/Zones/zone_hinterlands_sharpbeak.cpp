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

// The Hinterlands: Sharpbeak flies Alliance players between Doran Steelwing's camp and the top of Jintha'Alor.
//
// What the player sees: "I need to get to the top of Jintha'Alor. Time to ride Sharpbeak!" at Doran Steelwing 43157 (his SmartAI
// makes the player cast 80657, 2026_11_19_44) or a click on Sharpbeak 44776 at the summit (spellclick 94120) puts the player on a
// Sharpbeak of their own (43161 up, 51125 down), who takes off half a second later, flies the sniffed path at 22.6 yd/s (speed_fly
// 3.23333 x 7.0: MoveSplineInit uses the flight speed for a gravity-free creature) and sets the player on the ground at the end:
// on the summit terrace under the path's last point, which hangs about 10 yd over it, or at the camp. Sharpbeak then leaves.
//
// Sourced: the spells, Vehicle 1434 (one seat, no exit at will, no control), Doran's option and both entries' data (TDB 4.4.2 and
// 12.1, 7.3.5 DB2), the two paths (TCPP npc_sharpbeak, a 4.3.4 sniff, as MoP 39d4cbcc ported them; the spline replaces each path's
// first point with Sharpbeak's own position). Ours: the set-down on the ground (TCPP ejects with 50630; Legion lets the vehicle's AI
// choose the exit point, Unit::_ExitVehicle -> CalcExitVehiclePos), the despawns, and the logout set-down below.

#include "ScriptMgr.h"
#include "ScriptedCreature.h"
#include "MotionMaster.h"
#include "Player.h"
#include "Vehicle.h"
#include <mutex>
#include <type_traits>
#include <unordered_map>

enum Sharpbeak
{
    NPC_SHARPBEAK_CAMP          = 43161,    // 80657 Sharpbeak Taxi - Camp to Jintha'Alor
    NPC_SHARPBEAK_JINTHAALOR    = 51125,    // 94120 Sharpbeak Taxi - Jintha'Alor to Camp

    POINT_SHARPBEAK_END         = 1
};

namespace
{
    G3D::Vector3 const SharpbeakCampPath[] =
    {
        { -75.40077f, -4037.111f, 114.6418f },
        { -68.80193f, -4034.235f, 123.6844f },
        { -62.2031f,  -4031.36f,  132.727f  },
        { -48.5851f,  -4008.04f,  156.977f  },
        { -26.2691f,  -3987.88f,  176.755f  },
        { 11.5087f,   -3960.86f,  203.561f  },
        { 45.0087f,   -3922.58f,  236.672f  },
        { 75.4427f,   -3856.91f,  255.672f  },
        { 74.8351f,   -3768.84f,  279.839f  },
        { -53.0104f,  -3582.62f,  287.755f  },
        { -169.123f,  -3582.08f,  282.866f  },
        { -241.8403f, -3625.01f,  247.4203f }
    };

    G3D::Vector3 const SharpbeakJinthaalorPath[] =
    {
        { -249.4681f, -3632.487f, 232.6947f },
        { -241.606f,  -3627.713f, 236.6187f },
        { -235.6163f, -3624.076f, 239.6081f },
        { -226.8698f, -3623.929f, 244.8882f },
        { -193.6406f, -3618.776f, 244.8882f },
        { -149.7292f, -3613.349f, 244.8882f },
        { -103.8976f, -3623.828f, 238.0368f },
        { -41.33681f, -3710.568f, 232.4109f },
        { 6.201389f,  -3739.243f, 214.2869f },
        { 37.44097f,  -3773.431f, 189.4650f },
        { 44.21875f,  -3884.991f, 177.7446f },
        { 39.81424f,  -3934.679f, 168.1627f },
        { 32.17535f,  -3983.781f, 166.1228f },
        { 21.34896f,  -4005.293f, 162.9598f },
        { -5.734375f, -4028.695f, 149.0161f },
        { -23.23611f, -4040.689f, 140.1189f },
        { -35.45139f, -4047.543f, 133.2071f },
        { -59.21181f, -4051.257f, 128.0297f },
        { -76.90625f, -4040.207f, 126.0433f },
        { -77.51563f, -4022.026f, 123.2135f }
    };

    // Where a rider who logged out in the air is put at login (map 0): the flight's destination, on the ground. The summit spot is
    // Sharpbeak 44776's own spawn on the terrace (creature 103474); the camp spot is the camp path's last point, beside Doran.
    Position const SharpbeakSummitSetDown   = { -241.401f, -3625.30f, 236.800f, 4.38078f };
    Position const SharpbeakCampSetDown     = { -77.51563f, -4022.026f, 123.2135f, 1.5708f };

    uint32 const SharpbeakTakeOffDelay      = 500;
    uint32 const SharpbeakNoRiderDespawn    = 5 * IN_MILLISECONDS;
    uint32 const SharpbeakLeaveDelay        = 1 * IN_MILLISECONDS;

    // Logout set-downs (player_hinterlands_sharpbeak_logout): written on the rider's map thread, read on the world thread
    std::mutex SharpbeakSetDownLock;
    std::unordered_map<ObjectGuid, Position> SharpbeakSetDowns;
}

struct npc_sharpbeak : public ScriptedAI
{
    npc_sharpbeak(Creature* creature) : ScriptedAI(creature), _state(STATE_WAITING), _timer(SharpbeakNoRiderDespawn) { }

    void IsSummonedBy(Unit* /*summoner*/) override
    {
        me->SetReactState(REACT_PASSIVE);
        // The template's Flight row keeps him gravity-free too (Creature::UpdateMovementFlags); set here so that the first spline
        // already moves at the flight speed
        me->SetCanFly(true);
        me->SetDisableGravity(true);
        me->setActive(true);
    }

    void EnterEvadeMode() override { }
    void AttackStart(Unit* /*who*/) override { }
    void MoveInLineOfSight(Unit* /*who*/) override { }

    void PassengerBoarded(Unit* passenger, int8 /*seatId*/, bool apply) override
    {
        if (apply)
        {
            if (_state == STATE_WAITING)
            {
                _state = STATE_TAKE_OFF;
                _timer = SharpbeakTakeOffDelay;
            }
            return;
        }

        // Unit::_ExitVehicle leaves the player's fall information alone (TrinityCore resets it there): a seated rider sends no
        // movement, so the last fall height is still the boarding spot's, and landing at the camp ~110 yd below the summit would
        // count as a deadly fall. Restart it at the ground the exit puts them on (CalcExitVehiclePos), for every exit
        if (Player* rider = passenger ? passenger->ToPlayer() : nullptr)
        {
            Position ground;
            CalcExitVehiclePos(ground);
            rider->SetFallInformation(0, ground.GetPositionZ());
        }

        if (_state == STATE_DONE)
            return;

        // Set down at the end: Vehicle::RemovePassenger casts Parachute on a rider it thinks is flying, but the exit spline already
        // puts them on the ground
        if (_state == STATE_LANDED && passenger)
            passenger->RemoveAurasDueToSpell(VEHICLE_SPELL_PARACHUTE);

        // Set down, or the rider left early (logout, death, a teleport): Sharpbeak goes
        _state = STATE_DONE;
        me->DespawnOrUnsummon(SharpbeakLeaveDelay);
    }

    void MovementInform(uint32 type, uint32 id) override
    {
        if (type == EFFECT_MOTION_TYPE && id == POINT_SHARPBEAK_END && _state == STATE_FLYING)
            _state = STATE_ARRIVED;
    }

    // Unit::_ExitVehicle asks here for every exit: the rider lands on the ground under Sharpbeak (at the end the summit point hangs
    // ~10 yd over the terrace; a rider who dies in the air comes down under him)
    void CalcExitVehiclePos(Position& pos) override
    {
        float x = me->GetPositionX();
        float y = me->GetPositionY();
        float z = me->GetPositionZ();
        me->UpdateGroundPositionZ(x, y, z);
        pos.Relocate(x, y, z, me->GetOrientation());
    }

    void UpdateAI(uint32 diff) override
    {
        switch (_state)
        {
            case STATE_WAITING:
                // The ride spell never seated anyone
                if (_timer <= diff)
                {
                    _state = STATE_DONE;
                    me->DespawnOrUnsummon();
                }
                else
                    _timer -= diff;
                break;
            case STATE_TAKE_OFF:
                if (_timer > diff)
                {
                    _timer -= diff;
                    break;
                }
                _state = STATE_FLYING;
                if (me->GetEntry() == NPC_SHARPBEAK_CAMP)
                    me->GetMotionMaster()->MoveSmoothFlyPath(POINT_SHARPBEAK_END, SharpbeakCampPath, std::extent<decltype(SharpbeakCampPath)>::value);
                else
                    me->GetMotionMaster()->MoveSmoothFlyPath(POINT_SHARPBEAK_END, SharpbeakJinthaalorPath, std::extent<decltype(SharpbeakJinthaalorPath)>::value);
                break;
            case STATE_ARRIVED:
                // Not inside MovementInform (the motion master is finalizing the path): the rider gets off here, and PassengerBoarded
                // sends Sharpbeak away
                _state = STATE_LANDED;
                if (Vehicle* vehicle = me->GetVehicleKit())
                    vehicle->RemoveAllPassengers();
                if (_state != STATE_DONE)
                {
                    _state = STATE_DONE;
                    me->DespawnOrUnsummon(SharpbeakLeaveDelay);
                }
                break;
            default:
                break;
        }
    }

    // A rider in the air: flying, or arrived and not yet set down
    bool IsCarryingInTheAir() const { return _state == STATE_FLYING || _state == STATE_ARRIVED; }

    Position const& GetDestinationSetDown() const
    {
        return me->GetEntry() == NPC_SHARPBEAK_CAMP ? SharpbeakSummitSetDown : SharpbeakCampSetDown;
    }

private:
    enum SharpbeakState
    {
        STATE_WAITING,
        STATE_TAKE_OFF,
        STATE_FLYING,
        STATE_ARRIVED,
        STATE_LANDED,
        STATE_DONE
    };

    SharpbeakState _state;
    uint32 _timer;
};

// A player who logs out on Sharpbeak is saved in the air: WorldSession::LogoutPlayer saves the player (Player::SaveToDB writes the
// current position, the vehicle's) before PlayerScript::OnLogout and before CleanupsBeforeDelete takes them off the vehicle, so they
// would log in up to 150 yd above Jintha'Alor and fall to their death. Ours (retail behaviour unknown): such a rider logs in at the
// flight's destination, on the ground, as if the flight had finished. Decided at logout on the map thread, where the vehicle is known;
// applied with Relocate in OnLoadFromDB, before the client is told where the player is (world thread: only the player and this list
// are touched). The memory lives in the worldserver: a flight cut by a server shutdown or crash is not remembered, and that player
// logs in where the last save left them.
class player_hinterlands_sharpbeak_logout : public PlayerScript
{
public:
    player_hinterlands_sharpbeak_logout() : PlayerScript("player_hinterlands_sharpbeak_logout") { }

    // The player's map thread, after the save, still seated
    void OnLogout(Player* player) override
    {
        Unit* base = player->GetVehicleBase();
        Creature* sharpbeak = base ? base->ToCreature() : nullptr;
        if (!sharpbeak || !sharpbeak->IsAIEnabled)
            return;

        if (sharpbeak->GetEntry() != NPC_SHARPBEAK_CAMP && sharpbeak->GetEntry() != NPC_SHARPBEAK_JINTHAALOR)
            return;

        npc_sharpbeak const* ai = dynamic_cast<npc_sharpbeak const*>(sharpbeak->AI());
        if (!ai || !ai->IsCarryingInTheAir())
            return;

        TC_LOG_DEBUG("scripts", "player_hinterlands_sharpbeak_logout: %s logged out on Sharpbeak %u in the air", player->GetName(), sharpbeak->GetEntry());

        std::lock_guard<std::mutex> guard(SharpbeakSetDownLock);
        SharpbeakSetDowns[player->GetGUID()] = ai->GetDestinationSetDown();
    }

    // The world thread, before the player is on any map: only the player and the list
    void OnLoadFromDB(Player* player) override
    {
        Position setDown;
        {
            std::lock_guard<std::mutex> guard(SharpbeakSetDownLock);
            auto itr = SharpbeakSetDowns.find(player->GetGUID());
            if (itr == SharpbeakSetDowns.end())
                return;

            setDown = itr->second;
            SharpbeakSetDowns.erase(itr);
        }

        if (!player->IsAlive() || player->GetMapId() != 0)
            return;

        TC_LOG_DEBUG("scripts", "player_hinterlands_sharpbeak_logout: %s logged out on Sharpbeak at %.1f %.1f %.1f, setting them down",
            player->GetName(), player->GetPositionX(), player->GetPositionY(), player->GetPositionZ());
        player->Relocate(setDown.GetPositionX(), setDown.GetPositionY(), setDown.GetPositionZ(), setDown.GetOrientation());
        player->SetFallInformation(0, setDown.GetPositionZ());
        // LoadFromDB stored the recall position at the saved spot
        player->SaveRecallPosition();
    }
};

void AddSC_hinterlands_sharpbeak()
{
    RegisterCreatureAI(npc_sharpbeak);
    new player_hinterlands_sharpbeak_logout();
}
