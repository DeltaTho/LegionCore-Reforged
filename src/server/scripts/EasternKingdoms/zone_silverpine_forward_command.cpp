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

// Silverpine Forest: Forsaken Forward Command (Ruins of Gilneas), The Great Escape and Rise, Godfrey.

#include "ScriptMgr.h"
#include "ScriptedCreature.h"
#include "SpellScript.h"
#include "SpellAuraEffects.h"
#include "Vehicle.h"
#include "Player.h"
#include "TemporarySummon.h"
#include "CreatureTextMgr.h"
#include "DB2Stores.h"

// A personal summon of the player (or an actor of the player's scene) of an entry, alive and in reach. Lookups from the
// player's side find only the player's own: group members can see each other's actors standing on the same spots. (Grid
// searchers ignore phase ids, and summons made without SummonProperties are not in the summoner's summon list.)
static Creature* FindPersonalSummonOf(Player* player, uint32 entry, float range)
{
    std::list<Creature*> creatures;
    player->GetCreatureListWithEntryInGrid(creatures, entry, range);
    for (Creature* creature : creatures)
        if (creature->IsAlive() && creature->isSummon() && creature->ToTempSummon()->GetSummonerGUID() == player->GetGUID())
            return creature;
    return nullptr;
}

// A flying vehicle that crosses from one zone into the other keeps the phase ids its summoner had at the summoning; the
// player loses those of the zone left behind and would no longer see the val'kyr carrying them. Without phase ids every
// player sees it (the phase masks of both zones include 0x1).
static void ClearSummonPhaseIds(Creature* creature)
{
    creature->SetPhaseId(std::set<uint32>(), true);
}

/*######
## What Tomorrow Brings (27401)
######*/

enum WhatTomorrowBrings
{
    QUEST_WHAT_TOMORROW_BRINGS                  = 27401,

    NPC_GILNEAS_CAMERA_TARGET                   = 45430,

    EVENT_CAMERA_WAIT_FOR_RIDER                 = 1,
    EVENT_CAMERA_PAN                            = 2,
    EVENT_CAMERA_CREDIT                         = 3,
    EVENT_CAMERA_RETURN                         = 4,

    POINT_CAMERA_HARBOR                         = 1
};

// Nothing was sniffed (ours, as MoP 986_49). The camera rises from the 7th Legion Telescope and glides out over the harbour,
// where the 7th Legion lands under High Commander Halford Wyrmbane, to stop short of the camera target (45430, above it).
G3D::Vector3 const GilneasCameraPath[] =
{
    { -1440.0f, 1745.0f, 60.0f },
    { -1380.0f, 1830.0f, 75.0f },
    { -1310.0f, 1920.0f, 85.0f },
    { -1260.0f, 1985.0f, 85.0f }
};

Position const GilneasCameraTargetPos = { -1200.5f, 2063.86f, 82.5887f };

float const GilneasCameraSpeedRate = 1.2f;

// 45427 - Gilneas Camera 01
// Summoned on the player by the 7th Legion Telescope (Summon Gilneas Camera 84936 -> 84882, a vehicle summon) with the player in
// its seat. It takes the player's view out over the harbour, holds it there and brings the player back to the telescope. The
// telescope's own SmartGameObjectAI row (Legion's) already credits the quest on use; the credit here only covers a player who
// still needs it.
struct npc_silverpine_gilneas_camera : public VehicleAI
{
    npc_silverpine_gilneas_camera(Creature* creature) : VehicleAI(creature), _boardTries(0), _started(false), _done(false) { }

    void IsSummonedBy(Unit* summoner) override
    {
        if (Player* player = summoner->ToPlayer())
            _playerGUID = player->GetGUID();

        _home = me->GetPosition();
        me->SetReactState(REACT_PASSIVE);
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC | UNIT_FLAG_NOT_SELECTABLE);
        me->SetCanFly(true);
        me->SetDisableGravity(true);

        _events.ScheduleEvent(EVENT_CAMERA_WAIT_FOR_RIDER, 500);
    }

    void PassengerBoarded(Unit* passenger, int8 /*seatId*/, bool apply) override
    {
        if (apply || passenger->GetGUID() != _playerGUID)
            return;

        // The player left early: back to the telescope
        if (!_done)
            Return();
    }

    void MovementInform(uint32 type, uint32 pointId) override
    {
        if (type == EFFECT_MOTION_TYPE && pointId == POINT_CAMERA_HARBOR && !_done)
        {
            me->SetFacingTo(me->GetAngle(GilneasCameraTargetPos.GetPositionX(), GilneasCameraTargetPos.GetPositionY()));
            _events.ScheduleEvent(EVENT_CAMERA_CREDIT, 6000);
        }
    }

    void UpdateAI(uint32 diff) override
    {
        VehicleAI::UpdateAI(diff);

        if (_done)
            return;

        Player* player = ObjectAccessor::GetPlayer(*me, _playerGUID);
        if (!player || !player->IsInWorld())
        {
            _done = true;
            me->DespawnOrUnsummon();
            return;
        }

        if (_started && player->GetVehicleBase() != me)
        {
            Return();
            return;
        }

        _events.Update(diff);

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_CAMERA_WAIT_FOR_RIDER:
                    if (player->GetVehicleBase() == me)
                    {
                        _started = true;
                        _events.ScheduleEvent(EVENT_CAMERA_PAN, 1000);
                    }
                    else if (++_boardTries < 10)
                        _events.ScheduleEvent(EVENT_CAMERA_WAIT_FOR_RIDER, 500);
                    else
                    {
                        _done = true;
                        me->DespawnOrUnsummon();
                        return;
                    }
                    break;
                case EVENT_CAMERA_PAN:
                {
                    std::vector<G3D::Vector3> path;
                    path.push_back(G3D::Vector3(me->GetPositionX(), me->GetPositionY(), me->GetPositionZ()));
                    for (G3D::Vector3 const& node : GilneasCameraPath)
                        path.push_back(node);

                    me->SetSpeed(MOVE_RUN, GilneasCameraSpeedRate);
                    me->SetSpeed(MOVE_FLIGHT, GilneasCameraSpeedRate);
                    me->GetMotionMaster()->Clear();
                    me->GetMotionMaster()->MoveSmoothFlyPath(POINT_CAMERA_HARBOR, path.data(), path.size());
                    break;
                }
                case EVENT_CAMERA_CREDIT:
                    if (player->GetQuestStatus(QUEST_WHAT_TOMORROW_BRINGS) == QUEST_STATUS_INCOMPLETE)
                        player->KilledMonsterCredit(NPC_GILNEAS_CAMERA_TARGET);
                    _events.ScheduleEvent(EVENT_CAMERA_RETURN, 2000);
                    break;
                case EVENT_CAMERA_RETURN:
                    Return();
                    return;
                default:
                    break;
            }
        }
    }

private:
    // Sets the player down at the telescope again, wherever the camera is. The teleport waits until getting off is over: run
    // at once it would come before the exit's jump, which would then carry the player back out over the harbour.
    void Return()
    {
        _events.Reset();
        _done = true;

        if (Player* player = ObjectAccessor::GetPlayer(*me, _playerGUID))
        {
            if (player->GetVehicleBase() == me)
                player->ExitVehicle();

            Position home = _home;
            player->AddDelayedEvent(300, [player, home]() -> void
            {
                if (player->IsInWorld() && !player->GetVehicle() && player->GetExactDist(&home) > 5.0f)
                    player->NearTeleportTo(home.GetPositionX(), home.GetPositionY(), home.GetPositionZ(), player->GetOrientation());
            });
        }

        me->DespawnOrUnsummon(500);
    }

    EventMap _events;
    ObjectGuid _playerGUID;
    Position _home;
    uint32 _boardTries;
    bool _started;
    bool _done;
};

/*######
## To Forsaken Forward Command (27290)
######*/

enum ToForwardCommand
{
    NPC_ARTHURA_FORWARD_COMMAND                 = 45318,

    EVENT_FORWARD_COMMAND_WAIT_FOR_RIDER        = 1,
    EVENT_FORWARD_COMMAND_TAKE_OFF              = 2,
    EVENT_FORWARD_COMMAND_LAND                  = 3,
    EVENT_FORWARD_COMMAND_SET_DOWN              = 4,
    EVENT_FORWARD_COMMAND_LEAVE                 = 5,

    POINT_FORWARD_COMMAND_FLIGHT                = 1,
    POINT_FORWARD_COMMAND_LANDING               = 2
};

// 84695 - Flight of the Val'kyr (To Forsaken Forward Command)
// One Arthura per player
class spell_silverpine_flight_of_the_valkyr_forward_command : public SpellScript
{
    PrepareSpellScript(spell_silverpine_flight_of_the_valkyr_forward_command);

    SpellCastResult CheckCast()
    {
        if (Player* player = GetCaster()->ToPlayer())
            if (FindPersonalSummonOf(player, NPC_ARTHURA_FORWARD_COMMAND, 200.0f))
                return SPELL_FAILED_DONT_REPORT;
        return SPELL_CAST_OK;
    }

    void Register() override
    {
        OnCheckCast += SpellCheckCastFn(spell_silverpine_flight_of_the_valkyr_forward_command::CheckCast);
    }
};

// Nothing was sniffed (ours, as MoP 986_43). From the Sepulcher the val'kyr climbs over the hills west of it, crosses the
// Battlefront and the Greymane Wall above its towers (172 yards, from the vmaps) and sets the player down beside Deathstalker
// Commander Belmont at Forsaken Forward Command. Every node clears the terrain and the models under it by 20 yards or more.
G3D::Vector3 const ForwardCommandFlightPath[] =
{
    {  470.0f, 1575.0f, 205.0f },
    {  380.0f, 1580.0f, 215.0f },
    {  250.0f, 1586.0f, 215.0f },
    {  120.0f, 1591.0f, 230.0f },
    {    0.0f, 1595.0f, 240.0f },
    { -150.0f, 1605.0f, 205.0f },
    { -350.0f, 1610.0f, 150.0f },
    { -600.0f, 1616.0f, 170.0f },
    { -700.0f, 1620.0f, 195.0f },
    { -820.0f, 1624.0f, 195.0f },
    { -880.0f, 1626.0f, 120.0f }
};

Position const ForwardCommandLandingPos = { -922.0f, 1630.0f, 68.5f };

float const ForwardCommandFlightSpeedRate = 2.5f;

// 45318 - Arthura
// Summoned by Flight of the Val'kyr with the player on her (its ride aura, 84691, also gives the Gilneas Act I phase 274). She
// flies the player to Forsaken Forward Command, sets them down and leaves; the quest ends at Belmont there.
struct npc_silverpine_arthura_forward_command : public VehicleAI
{
    npc_silverpine_arthura_forward_command(Creature* creature) : VehicleAI(creature), _boardTries(0), _started(false), _arrived(false) { }

    void IsSummonedBy(Unit* summoner) override
    {
        if (Player* player = summoner->ToPlayer())
            _playerGUID = player->GetGUID();

        ClearSummonPhaseIds(me);
        me->SetReactState(REACT_PASSIVE);
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);
        me->SetCanFly(true);
        me->SetDisableGravity(true);

        _events.ScheduleEvent(EVENT_FORWARD_COMMAND_WAIT_FOR_RIDER, 1000);
    }

    void PassengerBoarded(Unit* passenger, int8 /*seatId*/, bool apply) override
    {
        if (apply || passenger->GetGUID() != _playerGUID)
            return;

        // The player is off: the val'kyr leaves
        if (!_arrived)
            Leave();
    }

    void MovementInform(uint32 type, uint32 pointId) override
    {
        if (type != EFFECT_MOTION_TYPE || _arrived)
            return;

        if (pointId == POINT_FORWARD_COMMAND_FLIGHT)
            _events.ScheduleEvent(EVENT_FORWARD_COMMAND_LAND, 100);
        else if (pointId == POINT_FORWARD_COMMAND_LANDING)
            _events.ScheduleEvent(EVENT_FORWARD_COMMAND_SET_DOWN, 500);
    }

    void UpdateAI(uint32 diff) override
    {
        VehicleAI::UpdateAI(diff);

        if (_arrived && _events.Empty())
            return;

        Player* player = ObjectAccessor::GetPlayer(*me, _playerGUID);
        if (!player || !player->IsInWorld() || (_started && !_arrived && player->GetVehicleBase() != me))
        {
            Leave();
            return;
        }

        _events.Update(diff);

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_FORWARD_COMMAND_WAIT_FOR_RIDER:
                    if (player->GetVehicleBase() == me)
                    {
                        _started = true;
                        _events.ScheduleEvent(EVENT_FORWARD_COMMAND_TAKE_OFF, 1500);
                    }
                    else if (++_boardTries < 10)
                        _events.ScheduleEvent(EVENT_FORWARD_COMMAND_WAIT_FOR_RIDER, 500);
                    else
                    {
                        Leave();
                        return;
                    }
                    break;
                case EVENT_FORWARD_COMMAND_TAKE_OFF:
                    TakeOff();
                    break;
                case EVENT_FORWARD_COMMAND_LAND:
                {
                    Position landing = ForwardCommandLandingPos;
                    float ground = me->GetMap()->GetHeight(landing.GetPositionX(), landing.GetPositionY(), landing.GetPositionZ() + 10.0f);
                    if (ground > INVALID_HEIGHT)
                        landing.m_positionZ = ground;
                    me->GetMotionMaster()->MoveLand(POINT_FORWARD_COMMAND_LANDING, landing);
                    break;
                }
                case EVENT_FORWARD_COMMAND_SET_DOWN:
                    // Getting off despawns the val'kyr (a vehicle minion leaves with its owner, Unit::_ExitVehicle)
                    _arrived = true;
                    if (player->GetVehicleBase() == me)
                        player->ExitVehicle();
                    _events.ScheduleEvent(EVENT_FORWARD_COMMAND_LEAVE, 2000);
                    break;
                case EVENT_FORWARD_COMMAND_LEAVE:
                    Leave();
                    return;
                default:
                    break;
            }
        }
    }

private:
    void TakeOff()
    {
        std::vector<G3D::Vector3> path;
        path.push_back(G3D::Vector3(me->GetPositionX(), me->GetPositionY(), me->GetPositionZ()));
        path.push_back(G3D::Vector3(me->GetPositionX(), me->GetPositionY(), me->GetPositionZ() + 20.0f));
        for (G3D::Vector3 const& node : ForwardCommandFlightPath)
            path.push_back(node);

        me->SetSpeed(MOVE_RUN, ForwardCommandFlightSpeedRate);
        me->SetSpeed(MOVE_FLIGHT, ForwardCommandFlightSpeedRate);
        me->GetMotionMaster()->Clear();
        me->GetMotionMaster()->MoveSmoothFlyPath(POINT_FORWARD_COMMAND_FLIGHT, path.data(), path.size());
    }

    // A player still on board is set down first
    void Leave()
    {
        _events.Reset();
        _started = false;
        _arrived = true;

        if (Player* player = ObjectAccessor::GetPlayer(*me, _playerGUID))
            if (player->GetVehicleBase() == me)
                player->ExitVehicle();

        me->DespawnOrUnsummon(500);
    }

    EventMap _events;
    ObjectGuid _playerGUID;
    uint32 _boardTries;
    bool _started;
    bool _arrived;
};

void AddSC_silverpine_forward_command()
{
    RegisterCreatureAI(npc_silverpine_gilneas_camera);
    RegisterSpellScript(spell_silverpine_flight_of_the_valkyr_forward_command);
    RegisterCreatureAI(npc_silverpine_arthura_forward_command);
}
