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
#include "GossipDef.h"
#include "QuestData.h"
#include "CombatAI.h"
#include "ObjectMgr.h"
#include "Packets/ChatPackets.h"
#include "Packets/SpellPackets.h"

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

// The val'kyr flights' set-down (To Forsaken Forward Command, The Great Escape). At the end the val'kyr hangs this far above the
// ground and does not touch down. The player hangs from her left elbow (7.3.5 VehicleSeat 8501 and 8562: her attachment 4, his
// attachment 12, pitched); her model is 4.4 yd tall (CreatureDisplayInfo 33997 scale 0.7, CreatureModelData 3533 bounds z -0.19
// to 6.25), so at 5 yd he hangs well clear of the ground.
float const ValkyrHoverClearance = 5.0f;
// The set-down teleport puts the player this far above the ground, so the client lands him with gravity instead of placing him
// exactly at the terrain height
float const ValkyrSetDownClearance = 0.5f;

// The val'kyr despawns 200 ms after the player gets off (Unit::_ExitVehicle), while the client still plays the seat's jump exit.
// A client that drops the player through the terrain anyway sends his fall, so the server sees him sink under the landing spot:
// he is put back on it. Run from the player, as she is gone by then; a player who walked off is left alone.
static void CheckValkyrSetDown(Player* player, uint32 delay, float x, float y, float groundZ)
{
    ObjectGuid const playerGuid = player->GetGUID();
    player->AddDelayedEvent(delay, [player, playerGuid, x, y, groundZ]() -> void
    {
        if (!player->IsInWorld() || player->GetGUID() != playerGuid || !player->IsAlive() || player->GetVehicle()
            || player->IsBeingTeleported() || player->isInFlight())
            return;

        if (player->GetExactDist2d(x, y) > 15.0f)
            return;

        // Compare with the ground under the player, not the landing spot's, so walking downhill near the spot is not mistaken
        // for falling through the floor
        float const localGround = player->GetMap()->GetHeight(player->GetPositionX(), player->GetPositionY(), groundZ + 5.0f);
        if (localGround <= INVALID_HEIGHT || player->GetPositionZ() >= localGround - 2.0f)
            return;

        player->SetFallInformation(0, groundZ);
        player->NearTeleportTo(x, y, groundZ + ValkyrSetDownClearance, player->GetOrientation());
    });
}

// 45318 - Arthura
// Summoned by Flight of the Val'kyr with the player on her (its ride aura, 84691, also gives the Gilneas Act I phase 274). She
// flies the player to Forsaken Forward Command, sets them down and leaves; the quest ends at Belmont there.
struct npc_silverpine_arthura_forward_command : public VehicleAI
{
    npc_silverpine_arthura_forward_command(Creature* creature) : VehicleAI(creature), _groundZ(ForwardCommandLandingPos.GetPositionZ()),
        _boardTries(0), _started(false), _arrived(false), _settingDown(false) { }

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
                    // She comes down to hover over the landing spot: a flying spline (no ground animation tier), and with her feet
                    // off the ground Creature::UpdateMovementFlags keeps her flying
                    float ground = me->GetMap()->GetHeight(ForwardCommandLandingPos.GetPositionX(), ForwardCommandLandingPos.GetPositionY(),
                        ForwardCommandLandingPos.GetPositionZ() + 10.0f);
                    if (ground > INVALID_HEIGHT)
                        _groundZ = ground;
                    Position hover = ForwardCommandLandingPos;
                    hover.m_positionZ = _groundZ + ValkyrHoverClearance;
                    me->GetMotionMaster()->MoveSmoothFlyPath(POINT_FORWARD_COMMAND_LANDING, hover);
                    break;
                }
                case EVENT_FORWARD_COMMAND_SET_DOWN:
                    // Getting off despawns the val'kyr (a vehicle minion leaves with its owner, Unit::_ExitVehicle); the exit spot
                    // comes from CalcExitVehiclePos
                    _arrived = true;
                    if (player->GetVehicleBase() == me)
                    {
                        // A seated rider sends no movement, so his last fall height is still the Sepulcher's (z 129), 60 yd up
                        player->SetFallInformation(0, _groundZ);
                        // Set down by a near teleport onto the landing spot: TeleportTo takes him off first (the exit spot,
                        // CalcExitVehiclePos, is the same spot) and stops the exit spline, and the client is placed where the
                        // teleport says. On the exit spline alone the client dropped him through the ground there.
                        _settingDown = true;
                        player->NearTeleportTo(Position(ForwardCommandLandingPos.GetPositionX(), ForwardCommandLandingPos.GetPositionY(),
                            _groundZ + ValkyrSetDownClearance, me->GetOrientation()));
                        _settingDown = false;
                        if (player->GetVehicleBase() == me)     // the teleport was refused: the plain exit
                        {
                            _settingDown = true;
                            player->ExitVehicle();
                            _settingDown = false;
                        }
                        // Vehicle::RemovePassenger casts Parachute on a rider it thinks is flying; he is set down on the ground
                        player->RemoveAurasDueToSpell(VEHICLE_SPELL_PARACHUTE);
                        for (uint32 delay : { 1500, 4000 })
                            CheckValkyrSetDown(player, delay, ForwardCommandLandingPos.GetPositionX(), ForwardCommandLandingPos.GetPositionY(), _groundZ);
                    }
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

    // Unit::_ExitVehicle asks here for every exit. At Forward Command the player steps off onto the landing spot, a little above
    // the ground (not at her feet's height); an exit on the way (logout, death, a teleport) is left as it was: at her position.
    void CalcExitVehiclePos(Position& pos) override
    {
        if (!_settingDown)
            return;

        pos.Relocate(ForwardCommandLandingPos.GetPositionX(), ForwardCommandLandingPos.GetPositionY(),
            _groundZ + ValkyrSetDownClearance, me->GetOrientation());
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
    float _groundZ;
    uint32 _boardTries;
    bool _started;
    bool _arrived;
    bool _settingDown;
};

/*######
## The Great Escape (27438)
######*/

enum TheGreatEscape
{
    QUEST_THE_GREAT_ESCAPE                      = 27438,

    NPC_ARTHURA_GREAT_ESCAPE                    = 45555,
    NPC_GODFREY_CORPSE_GREAT_ESCAPE             = 45556,
    NPC_BELMONT_GREAT_ESCAPE                    = 45557,
    NPC_BELMONT_ESCORT                          = 45474,
    NPC_ARTHURA_ESCORT                          = 45473,

    SPELL_SUMMON_BELMONT_ESCORT                 = 84944,
    SPELL_SUMMON_ARTHURA_ESCORT                 = 84941,
    SPELL_FLIGHT_OF_THE_VALKYR                  = 85073,
    SPELL_FLIGHT_OF_THE_VALKYR_RIDE             = 85074,

    SUMMON_PROPERTIES_FLIGHT_OF_THE_VALKYR      = 827,
    FLIGHT_OF_THE_VALKYR_DURATION               = 5 * MINUTE * IN_MILLISECONDS,

    EVENT_GREAT_ESCAPE_BOARD_CORPSE             = 1,
    EVENT_GREAT_ESCAPE_WAIT_FOR_RIDER           = 2,
    // The farewell steps follow each other from here up to EVENT_GREAT_ESCAPE_TAKE_OFF
    EVENT_GREAT_ESCAPE_TALK                     = 3,
    EVENT_GREAT_ESCAPE_TAKE_OFF                 = 8,
    EVENT_GREAT_ESCAPE_LAND                     = 9,
    EVENT_GREAT_ESCAPE_CREDIT                   = 10,
    EVENT_GREAT_ESCAPE_LEAVE                    = 11,
    EVENT_GREAT_ESCAPE_VOLLEY                   = 12,
    EVENT_GREAT_ESCAPE_HANG_ON                  = 13,

    NPC_WORGEN_BATTLEMAGE_GREAT_ESCAPE          = 45537,
    // Fireball (85083): Fire, 90 yd range, missile speed 24; in the DB2 among the spells of The Great Escape (85073-85091)
    SPELL_GREAT_ESCAPE_FIREBALL                 = 85083,
    SPELL_VISUAL_GREAT_ESCAPE_FIREBALL          = 67,       // SpellXSpellVisual of 85083
    GREAT_ESCAPE_VOLLEY_CASTERS                 = 3,

    TALK_ARTHURA_WHAT_ABOUT_YOU                 = 0,
    TALK_ARTHURA_FAREWELL                       = 1,
    TALK_ARTHURA_HANG_ON                        = 2,
    TALK_BELMONT_ILL_BE_FINE                    = 0,
    TALK_BELMONT_MAKE_IT_BACK                   = 1,
    TALK_BELMONT_MOVE_OUT                       = 2,

    POINT_GREAT_ESCAPE_FLIGHT                   = 1,
    POINT_GREAT_ESCAPE_LANDING                  = 2,

    SEAT_GREAT_ESCAPE_GODFREY                   = 1
};

// Where Flight of the Val'kyr and Summon Belmont put Arthura and Belmont (spell_target_position): Tempest's Reach, where Lord
// Godfrey's corpse lies
Position const GreatEscapeTempestsReachPos = { -2121.2f, 931.754f, 3.18012f };
float const GreatEscapeTempestsReachRange = 50.0f;

// Nothing was sniffed (ours, as MoP 986_51). The flight leaves Forsaken Forward Command eastwards over the Greymane Wall (its
// towers reach 172 yards, from the vmaps) and the Battlefront at a height that clears them, and lands at the Forsaken Front
// beside Sylvanas (wiki: "you pass the Forsaken Forward Command ... the 7th Legion marches on the road").
G3D::Vector3 const GreatEscapeFlightPath[] =
{
    {  -860.0f, 1600.0f, 195.0f },
    {  -760.0f, 1560.0f, 200.0f },
    {  -690.0f, 1530.0f, 170.0f },
    {  -560.0f, 1440.0f, 130.0f },
    {  -420.0f, 1360.0f, 105.0f },
    {  -300.0f, 1300.0f,  85.0f },
    {  -215.0f, 1268.0f,  62.0f }
};

// From Tempest's Reach the flight first climbs out of the bay over the cliffs behind it and crosses the Ruins of Gilneas to
// Forward Command, clearing the terrain by 20 yards or more
G3D::Vector3 const GreatEscapeTempestsReachPath[] =
{
    { -2112.0f,  940.0f, 110.0f },
    { -2000.0f, 1030.0f, 165.0f },
    { -1500.0f, 1300.0f, 175.0f },
    { -1000.0f, 1580.0f, 165.0f }
};

// z is only the fallback for a failed height lookup: the terrain there is 48.3 (ClientData maps; the navmesh has 49.2), the
// former 45.0 was under it
Position const GreatEscapeLandingPos = { -188.5f, 1263.0f, 48.3f };

float const GreatEscapeFlightSpeedRate = 2.5f;

// The Worgen Battlemages (45537) on the cliff above Tempest's Reach (388308-388310, -2070 963 69, facing the beach)
float const GreatEscapeVolleyRange = 120.0f;
float const GreatEscapeFireballSpeed = 24.0f;

// The player's escorts since A Man Named Godfrey: guardians that follow and fight beside the player
static void DismissGodfreyEscort(Player* player, uint32 entry, uint32 summonSpell)
{
    std::list<Creature*> escorts;
    player->GetCreatureListWithEntryInGrid(escorts, entry, 200.0f);
    for (Creature* escort : escorts)
        if (escort->isSummon() && escort->ToTempSummon()->GetSummonerGUID() == player->GetGUID())
            escort->DespawnOrUnsummon();
    player->RemoveAurasDueToSpell(summonSpell);
}

// The escort Belmont (45474, Summon Belmont 84944) stays behind
static void DismissBelmontEscort(Player* player)
{
    DismissGodfreyEscort(player, NPC_BELMONT_ESCORT, SPELL_SUMMON_BELMONT_ESCORT);
}

// The escort Arthura (45473, Summon Arthura 84941) gives way to the Arthura of the flight (45555), who carries the player
static void DismissArthuraEscort(Player* player)
{
    DismissGodfreyEscort(player, NPC_ARTHURA_ESCORT, SPELL_SUMMON_ARTHURA_ESCORT);
}

// 89225 - The Great Escape Initialize
// The quest's start spell (SourceSpellID; Belmont 45312's SmartAI casts it again for an escape that was cut short). At Tempest's
// Reach: Flight of the Val'kyr, which brings Arthura and the farewell Belmont 45557 to their spots there. Elsewhere (the escort
// can take the quest's hand-in anywhere) Arthura is summoned beside the player as Flight of the Val'kyr would, and the player
// boards her with its ride aura: Legion's SpellScript has no destination hook to move the spell's DB destination.
class spell_silverpine_the_great_escape_initialize : public SpellScript
{
    PrepareSpellScript(spell_silverpine_the_great_escape_initialize);

    void HandleScript(SpellEffIndex /*effIndex*/)
    {
        Player* player = GetCaster()->ToPlayer();
        if (!player || !player->IsAlive() || player->GetVehicle() || player->isInFlight())
            return;

        if (player->GetQuestStatus(QUEST_THE_GREAT_ESCAPE) != QUEST_STATUS_INCOMPLETE)
            return;

        if (FindPersonalSummonOf(player, NPC_ARTHURA_GREAT_ESCAPE, 200.0f))
            return;

        DismissArthuraEscort(player);

        if (player->GetExactDist2d(GreatEscapeTempestsReachPos.GetPositionX(), GreatEscapeTempestsReachPos.GetPositionY()) <= GreatEscapeTempestsReachRange)
        {
            // The farewell Belmont of Summon Belmont speaks; the escort would stand beside him
            DismissBelmontEscort(player);
            player->CastSpell(player, SPELL_FLIGHT_OF_THE_VALKYR, true);
            return;
        }

        SummonPropertiesEntry const* properties = sSummonPropertiesStore.LookupEntry(SUMMON_PROPERTIES_FLIGHT_OF_THE_VALKYR);
        TempSummon* arthura = player->GetMap()->SummonCreature(NPC_ARTHURA_GREAT_ESCAPE, player->GetPosition(), properties,
            FLIGHT_OF_THE_VALKYR_DURATION, player, ObjectGuid::Empty, SPELL_FLIGHT_OF_THE_VALKYR);
        if (!arthura)
            return;

        if (!arthura->IsVehicle())
        {
            TC_LOG_ERROR("scripts", "spell_silverpine_the_great_escape_initialize: creature %u has no vehicle kit (creature_template.VehicleId)", NPC_ARTHURA_GREAT_ESCAPE);
            arthura->DespawnOrUnsummon();
            return;
        }

        player->CastSpell(arthura, SPELL_FLIGHT_OF_THE_VALKYR_RIDE, true);
    }

    void Register() override
    {
        OnEffectHit += SpellEffectFn(spell_silverpine_the_great_escape_initialize::HandleScript, EFFECT_0, SPELL_EFFECT_SCRIPT_EFFECT);
    }
};

// 84944 - Summon Belmont, 84941 - Summon Arthura (A Man Named Godfrey)
// One escort of each per player: Belmont 45312's SmartAI casts both on accepting the quest and again when a player who lost
// them (relog, death) talks to him; Legion does not unsummon an earlier summon of the same slot (TempSummon::InitStats).
class spell_silverpine_summon_belmont_escort : public SpellScript
{
    PrepareSpellScript(spell_silverpine_summon_belmont_escort);

    SpellCastResult CheckCast()
    {
        uint32 entry = GetSpellInfo()->Id == SPELL_SUMMON_ARTHURA_ESCORT ? NPC_ARTHURA_ESCORT : NPC_BELMONT_ESCORT;
        if (Player* player = GetCaster()->ToPlayer())
            if (FindPersonalSummonOf(player, entry, 200.0f))
                return SPELL_FAILED_DONT_REPORT;
        return SPELL_CAST_OK;
    }

    void Register() override
    {
        OnCheckCast += SpellCheckCastFn(spell_silverpine_summon_belmont_escort::CheckCast);
    }
};

enum GodfreyEscortAbilities
{
    // Wowhead Cataclysm and MoP Classic, Abilities tabs (no sniffed spell1-8 or SmartAI in TDB 4.4.2 / 12.1.0)
    SPELL_ESCORT_FAN_OF_KNIVES                  = 79851,
    SPELL_ESCORT_BACKSTAB                       = 79862,
    SPELL_ESCORT_SHADOWSTEP                     = 79864,
    SPELL_ESCORT_DOOMHOWL                       = 84992,
    SPELL_ESCORT_UNHOLY_DARKNESS                = 84013,
    SPELL_ESCORT_UNHOLY_SMITE                   = 84014,

    EVENT_ESCORT_SHADOWSTEP                     = 1,
    EVENT_ESCORT_BACKSTAB,
    EVENT_ESCORT_FAN_OF_KNIVES,
    EVENT_ESCORT_DOOMHOWL,
    EVENT_ESCORT_UNHOLY_SMITE,
    EVENT_ESCORT_UNHOLY_DARKNESS
};

// 45474 - Deathstalker Commander Belmont, 45473 - Arthura (Summon Belmont 84944 / Summon Arthura 84941)
// The player's escorts in A Man Named Godfrey and Resistance is Futile: player guardians that follow and fight beside the player
// (AnyPetAI) against the elite worgen of the Ruins of Gilneas.
// - Stats: a guardian is set to its owner's level with 1x class health and a weapon of level x 0.75-1.25 (Guardian::
//   InitStatsForLevel ignores creature_template_wdb.HpMulti), so the val'kyr (HpMulti 30, TDB HealthModifier 30) and Belmont (15)
//   had the health of a normal mob and hit for a fraction of one. They get a creature's stats at their level instead, as
//   Creature::SelectLevel would give them: NpcTotalHp x HpMulti, NpcDamageByClass x 1-1.5 (DamageModifier 1, TDB).
// - Abilities: Belmont Shadowstep / Backstab / Fan of Knives, Arthura Doomhowl (12 yd stun that takes the enemies' threat) /
//   Unholy Smite / Unholy Darkness (heal on the player, herself or Belmont). AnyPetAI casts nothing for a melee guardian.
//   The spells' energy and mana costs are ignored: a guardian runs on mana from InitStatsForLevel.
struct npc_silverpine_godfrey_escort : public AnyPetAI
{
    explicit npc_silverpine_godfrey_escort(Creature* creature) : AnyPetAI(creature), _statsLevel(0), _engaged(false) { }

    void UpdateAI(uint32 diff) override
    {
        if (!me->IsAlive())
            return;

        // Guardian::InitStatsForLevel runs only on summoning: nothing re-levels a guardian when its owner dings, so it is run
        // again here, and the creature stats after it
        if (Unit* owner = me->GetOwner())
            if (owner->GetEffectiveLevel() && owner->GetEffectiveLevel() != me->getLevel() && me->isGuardian())
            {
                float healthPct = me->GetHealthPct();
                static_cast<Guardian*>(me)->InitStatsForLevel(owner->GetEffectiveLevel());
                ApplyCreatureStats(healthPct);
            }

        if (me->getLevel() != _statsLevel)
            ApplyCreatureStats(_statsLevel ? me->GetHealthPct() : 100.0f);

        // AnyPetAI interrupts every cast while its victim is crowd controlled; Unholy Darkness heals and is kept going
        if (!IsCastingHeal())
            AnyPetAI::UpdateAI(diff);

        if (!me->getVictim() || !me->isInCombat())
        {
            if (_engaged)
            {
                _events.Reset();
                _engaged = false;
            }
            return;
        }

        if (!_engaged)
        {
            _engaged = true;
            ScheduleAbilities();
        }

        _events.Update(diff);

        // Silence and pacify make the cast fail, and it is tried again
        if (me->HasUnitState(UNIT_STATE_CASTING | UNIT_STATE_CONTROLLED))
            return;

        uint32 eventId = _events.ExecuteEvent();
        if (!eventId)
            return;

        Unit* victim = me->getVictim();

        // No offensive cast on a target under crowd control (it would break it); the heal goes on
        if (eventId != EVENT_ESCORT_UNHOLY_DARKNESS && victim->HasCrowdControlAura(me))
        {
            _events.ScheduleEvent(eventId, 500);
            return;
        }

        // An ability waits for its cooldown only when the cast went off, and is tried again shortly otherwise
        uint32 cooldown = 0;
        switch (eventId)
        {
            case EVENT_ESCORT_SHADOWSTEP:
                if (me->GetDistance(victim) > 8.0f && me->IsWithinDistInMap(victim, 40.0f) && TryCast(victim, SPELL_ESCORT_SHADOWSTEP))
                {
                    cooldown = 30000;
                    _events.RescheduleEvent(EVENT_ESCORT_BACKSTAB, 500);
                }
                break;
            case EVENT_ESCORT_BACKSTAB:
                if (me->IsWithinMeleeRange(victim) && TryCast(victim, SPELL_ESCORT_BACKSTAB))
                    cooldown = urand(6000, 9000);
                break;
            case EVENT_ESCORT_FAN_OF_KNIVES:
                if (me->IsWithinDistInMap(victim, 8.0f) && TryCast(me, SPELL_ESCORT_FAN_OF_KNIVES))
                    cooldown = urand(10000, 14000);
                break;
            case EVENT_ESCORT_DOOMHOWL:
                if (me->IsWithinDistInMap(victim, 10.0f) && TryCast(me, SPELL_ESCORT_DOOMHOWL))
                    cooldown = urand(20000, 25000);
                break;
            case EVENT_ESCORT_UNHOLY_SMITE:
                if (me->IsWithinDistInMap(victim, 40.0f) && me->IsWithinLOSInMap(victim) && TryCast(victim, SPELL_ESCORT_UNHOLY_SMITE))
                    cooldown = urand(5000, 7000);
                break;
            case EVENT_ESCORT_UNHOLY_DARKNESS:
                if (Unit* target = SelectHealTarget())
                    if (TryCast(target, SPELL_ESCORT_UNHOLY_DARKNESS))
                        cooldown = urand(8000, 10000);
                break;
            default:
                return;
        }

        _events.ScheduleEvent(eventId, cooldown ? cooldown : 500);
    }

private:
    // A creature's health and weapon at the guardian's level (Creature::SelectLevel)
    void ApplyCreatureStats(float healthPct)
    {
        CreatureTemplate const* cinfo = me->GetCreatureTemplate();
        CreatureBaseStats const* stats = sObjectMgr->GetCreatureBaseStats(me->getLevel(), cinfo->unit_class);
        if (!stats)
            return;

        uint32 health = uint32(stats->GenerateHealth(cinfo));
        me->SetCreateHealth(health);
        me->SetMaxHealth(health);
        me->SetHealth(std::max<uint64>(1, uint64(health * healthPct / 100.0f)));

        float damage = stats->GenerateBaseDamage(cinfo);
        me->SetBaseWeaponDamage(BASE_ATTACK, MINDAMAGE, damage);
        me->SetBaseWeaponDamage(BASE_ATTACK, MAXDAMAGE, damage * 1.5f);
        me->UpdateDamagePhysical(BASE_ATTACK);

        _statsLevel = me->getLevel();
    }

    void ScheduleAbilities()
    {
        _events.Reset();
        if (me->GetEntry() == NPC_BELMONT_ESCORT)
        {
            _events.ScheduleEvent(EVENT_ESCORT_SHADOWSTEP, 500);
            _events.ScheduleEvent(EVENT_ESCORT_BACKSTAB, urand(3000, 5000));
            _events.ScheduleEvent(EVENT_ESCORT_FAN_OF_KNIVES, urand(6000, 8000));
        }
        else
        {
            _events.ScheduleEvent(EVENT_ESCORT_DOOMHOWL, urand(1500, 3000));
            _events.ScheduleEvent(EVENT_ESCORT_UNHOLY_SMITE, urand(2000, 4000));
            _events.ScheduleEvent(EVENT_ESCORT_UNHOLY_DARKNESS, 2000);

            // The player's Belmont, looked up once per fight for the heal
            _belmontGUID.Clear();
            if (Unit* owner = me->GetOwner())
                if (Player* player = owner->ToPlayer())
                    if (Creature* belmont = FindPersonalSummonOf(player, NPC_BELMONT_ESCORT, 60.0f))
                        _belmontGUID = belmont->GetGUID();
        }
    }

    // Costs ignored (a guardian has mana, Belmont's spells cost energy); Doomhowl, Unholy Darkness and Fan of Knives share a GCD
    bool TryCast(Unit* target, uint32 spellId)
    {
        return me->CastSpell(target, spellId, TriggerCastFlags(TRIGGERED_IGNORE_POWER_AND_REAGENT_COST | TRIGGERED_IGNORE_GCD)) == SPELL_CAST_OK;
    }

    bool IsCastingHeal() const
    {
        Spell* spell = me->GetCurrentSpell(CURRENT_GENERIC_SPELL);
        return spell && spell->GetSpellInfo()->Id == SPELL_ESCORT_UNHOLY_DARKNESS;
    }

    // The most wounded of the player, Arthura and the player's Belmont, under 60% health
    Unit* SelectHealTarget()
    {
        Unit* candidates[3] = { me, me->GetOwner(), nullptr };
        if (!_belmontGUID.IsEmpty())
            candidates[2] = ObjectAccessor::GetCreature(*me, _belmontGUID);

        Unit* target = nullptr;
        for (Unit* unit : candidates)
            if (unit && unit->IsAlive() && unit->GetHealthPct() < 60.0f && me->IsWithinDistInMap(unit, 40.0f) && me->IsWithinLOSInMap(unit)
                && (!target || unit->GetHealthPct() < target->GetHealthPct()))
                target = unit;
        return target;
    }

    uint8 _statsLevel;
    bool _engaged;
    ObjectGuid _belmontGUID;
    EventMap _events;
};

// 45557 - Deathstalker Commander Belmont (Summon Belmont 85079, the player's own)
// Stays behind at Tempest's Reach: he speaks his part of the farewell (Arthura's script makes him talk) and leaves after it
struct npc_silverpine_belmont_great_escape : public ScriptedAI
{
    npc_silverpine_belmont_great_escape(Creature* creature) : ScriptedAI(creature) { }

    void IsSummonedBy(Unit* /*summoner*/) override
    {
        me->SetReactState(REACT_PASSIVE);
        me->GetMotionMaster()->MoveIdle();
        me->DespawnOrUnsummon(40000);
    }

    void UpdateAI(uint32 /*diff*/) override { }
};

// 45555 - Arthura
// Summoned with the player on her (the ride aura, 85074, also gives the Gilneas Act II phase 275) and Lord Godfrey's corpse in her
// other hand. Belmont sees them off (broadcast_text 45701-45707) and stays behind on the shore; climbing out of the bay she is shot
// at by the Worgen Battlemages on the cliff ("Oh my... hang on tight!"; warcraft.wiki.gg: "As you fly up from the shore, a group of
// worgen cast Frostbolts on you!"), she flies them over the Greymane Wall to the Forsaken Front, where the player is credited and
// set down beside Sylvanas, and she leaves.
struct npc_silverpine_arthura_great_escape : public VehicleAI
{
    npc_silverpine_arthura_great_escape(Creature* creature) : VehicleAI(creature), _groundZ(GreatEscapeLandingPos.GetPositionZ()),
        _boardTries(0), _started(false), _arrived(false), _settingDown(false) { }

    void IsSummonedBy(Unit* summoner) override
    {
        if (Player* player = summoner->ToPlayer())
            _playerGUID = player->GetGUID();

        ClearSummonPhaseIds(me);
        me->SetReactState(REACT_PASSIVE);
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);
        me->SetCanFly(true);
        me->SetDisableGravity(true);

        // Lord Godfrey's corpse rides in the second seat (shown to the player only); the player gets the first one from the ride aura
        if (TempSummon* corpse = me->SummonCreature(NPC_GODFREY_CORPSE_GREAT_ESCAPE, me->GetPosition(), TEMPSUMMON_MANUAL_DESPAWN, 0, 0, _playerGUID))
            _corpseGUID = corpse->GetGUID();

        _events.ScheduleEvent(EVENT_GREAT_ESCAPE_BOARD_CORPSE, 500);
        _events.ScheduleEvent(EVENT_GREAT_ESCAPE_WAIT_FOR_RIDER, 1000);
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

        if (pointId == POINT_GREAT_ESCAPE_FLIGHT)
            _events.ScheduleEvent(EVENT_GREAT_ESCAPE_LAND, 100);
        else if (pointId == POINT_GREAT_ESCAPE_LANDING)
            _events.ScheduleEvent(EVENT_GREAT_ESCAPE_CREDIT, 500);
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
            uint32 next = 0;

            switch (eventId)
            {
                case EVENT_GREAT_ESCAPE_BOARD_CORPSE:
                    if (Creature* corpse = ObjectAccessor::GetCreature(*me, _corpseGUID))
                        corpse->EnterVehicle(me, SEAT_GREAT_ESCAPE_GODFREY);
                    break;
                case EVENT_GREAT_ESCAPE_WAIT_FOR_RIDER:
                    if (player->GetVehicleBase() == me)
                    {
                        _started = true;
                        // Without a Belmont of the player's there is nobody to say farewell to (an escape restarted at Emberstone)
                        if (FindBelmont(player))
                            _events.ScheduleEvent(EVENT_GREAT_ESCAPE_TALK, 1000);
                        else
                            _events.ScheduleEvent(EVENT_GREAT_ESCAPE_TAKE_OFF, 1500);
                    }
                    else if (++_boardTries < 10)
                        _events.ScheduleEvent(EVENT_GREAT_ESCAPE_WAIT_FOR_RIDER, 500);
                    else
                    {
                        Leave();
                        return;
                    }
                    break;
                case EVENT_GREAT_ESCAPE_TALK:
                    Talk(TALK_ARTHURA_WHAT_ABOUT_YOU, player->GetGUID());
                    next = 4000;
                    break;
                case EVENT_GREAT_ESCAPE_TALK + 1:
                    BelmontTalk(player, TALK_BELMONT_ILL_BE_FINE);
                    next = 6000;
                    break;
                case EVENT_GREAT_ESCAPE_TALK + 2:
                    BelmontTalk(player, TALK_BELMONT_MAKE_IT_BACK);
                    next = 5000;
                    break;
                case EVENT_GREAT_ESCAPE_TALK + 3:
                    BelmontTalk(player, TALK_BELMONT_MOVE_OUT);
                    next = 4000;
                    break;
                case EVENT_GREAT_ESCAPE_TALK + 4:
                    Talk(TALK_ARTHURA_FAREWELL, player->GetGUID());
                    next = 3000;
                    break;
                case EVENT_GREAT_ESCAPE_TAKE_OFF:
                    // The escort stays behind (Belmont: "I'll probably make it back to the Forsaken Front before you")
                    DismissBelmontEscort(player);
                    TakeOff();
                    // Climbing from the shore she is shot at by the worgen on the cliff, and "Oh my... hang on tight!" answers
                    // the first fireball; elsewhere there is nobody to shoot and she says it as she takes off
                    if (me->GetExactDist2d(GreatEscapeTempestsReachPos.GetPositionX(), GreatEscapeTempestsReachPos.GetPositionY()) < 100.0f
                        && !FindBattlemages().empty())
                    {
                        _events.ScheduleEvent(EVENT_GREAT_ESCAPE_VOLLEY, 1500);
                        _events.ScheduleEvent(EVENT_GREAT_ESCAPE_HANG_ON, 3500);
                        _events.ScheduleEvent(EVENT_GREAT_ESCAPE_VOLLEY, 4500);
                    }
                    else
                        Talk(TALK_ARTHURA_HANG_ON, player->GetGUID());
                    break;
                case EVENT_GREAT_ESCAPE_VOLLEY:
                    Volley(player);
                    break;
                case EVENT_GREAT_ESCAPE_HANG_ON:
                    Talk(TALK_ARTHURA_HANG_ON, player->GetGUID());
                    break;
                case EVENT_GREAT_ESCAPE_LAND:
                {
                    // She comes down to hover over the landing spot: a flying spline (no ground animation tier), and with her feet
                    // off the ground Creature::UpdateMovementFlags keeps her flying
                    float ground = me->GetMap()->GetHeight(GreatEscapeLandingPos.GetPositionX(), GreatEscapeLandingPos.GetPositionY(),
                        GreatEscapeLandingPos.GetPositionZ() + 10.0f);
                    if (ground > INVALID_HEIGHT)
                        _groundZ = ground;
                    Position hover = GreatEscapeLandingPos;
                    hover.m_positionZ = _groundZ + ValkyrHoverClearance;
                    me->GetMotionMaster()->MoveSmoothFlyPath(POINT_GREAT_ESCAPE_LANDING, hover);
                    break;
                }
                case EVENT_GREAT_ESCAPE_CREDIT:
                    // Quest Credit: The Great Escape (85091) targets the val'kyr's master; the credit is given directly so it does
                    // not depend on the spell reaching the player
                    _arrived = true;
                    if (player->GetQuestStatus(QUEST_THE_GREAT_ESCAPE) == QUEST_STATUS_INCOMPLETE)
                        player->AreaExploredOrEventHappens(QUEST_THE_GREAT_ESCAPE);
                    // Getting off despawns the val'kyr (a vehicle minion leaves with its owner), so the corpse she carries goes first
                    if (Creature* corpse = ObjectAccessor::GetCreature(*me, _corpseGUID))
                        corpse->DespawnOrUnsummon();
                    if (player->GetVehicleBase() == me)
                    {
                        // A seated rider sends no movement, so his last fall height is still where he boarded (Tempest's Reach or
                        // Forward Command); the exit spot comes from CalcExitVehiclePos
                        player->SetFallInformation(0, _groundZ);
                        // Set down by a near teleport onto the landing spot: TeleportTo takes him off first (the exit spot,
                        // CalcExitVehiclePos, is the same spot) and stops the exit spline, and the client is placed where the
                        // teleport says. On the exit spline alone the client dropped him through the ground there.
                        _settingDown = true;
                        player->NearTeleportTo(Position(GreatEscapeLandingPos.GetPositionX(), GreatEscapeLandingPos.GetPositionY(),
                            _groundZ + ValkyrSetDownClearance, me->GetOrientation()));
                        _settingDown = false;
                        if (player->GetVehicleBase() == me)     // the teleport was refused: the plain exit
                        {
                            _settingDown = true;
                            player->ExitVehicle();
                            _settingDown = false;
                        }
                        // Vehicle::RemovePassenger casts Parachute on a rider it thinks is flying; he is set down on the ground
                        player->RemoveAurasDueToSpell(VEHICLE_SPELL_PARACHUTE);
                        for (uint32 delay : { 1500, 4000 })
                            CheckValkyrSetDown(player, delay, GreatEscapeLandingPos.GetPositionX(), GreatEscapeLandingPos.GetPositionY(), _groundZ);
                    }
                    _events.ScheduleEvent(EVENT_GREAT_ESCAPE_LEAVE, 2000);
                    break;
                case EVENT_GREAT_ESCAPE_LEAVE:
                    Leave();
                    return;
                default:
                    break;
            }

            if (next)
                _events.ScheduleEvent(eventId + 1, next);
        }
    }

private:
    // Belmont stays behind: the player's farewell Belmont (Summon Belmont at Tempest's Reach), else the player's escort
    Creature* FindBelmont(Player* player)
    {
        if (Creature* belmont = FindPersonalSummonOf(player, NPC_BELMONT_GREAT_ESCAPE, 60.0f))
            return belmont;
        return FindPersonalSummonOf(player, NPC_BELMONT_ESCORT, 60.0f);
    }

    void BelmontTalk(Player* player, uint8 textId)
    {
        if (Creature* belmont = FindBelmont(player))
        {
            belmont->SetFacingToObject(me);
            sCreatureTextMgr->SendChat(belmont, textId, player->GetGUID());
        }
    }

    // The battlemages on the cliff that can shoot: alive and not fighting someone else
    std::vector<Creature*> FindBattlemages()
    {
        std::list<Creature*> found;
        me->GetCreatureListWithEntryInGrid(found, NPC_WORGEN_BATTLEMAGE_GREAT_ESCAPE, GreatEscapeVolleyRange);

        std::vector<Creature*> casters;
        for (Creature* mage : found)
            if (mage->IsAlive() && !mage->isInCombat() && !mage->IsInEvadeMode() && !mage->getVictim() && !mage->isSummon())
                casters.push_back(mage);

        std::sort(casters.begin(), casters.end(), [this](Creature* a, Creature* b) { return me->GetExactDist(a) < me->GetExactDist(b); });
        if (casters.size() > GREAT_ESCAPE_VOLLEY_CASTERS)
            casters.resize(GREAT_ESCAPE_VOLLEY_CASTERS);
        return casters;
    }

    // Ours: the shots are the fireball's visual, flown from the battlemage to Arthura and shown to her rider only. A real cast
    // would put the world spawns into combat with her (and need her immunity off), and its damage could take her down with the
    // player on board; the sources only say the worgen shoot and she flies on. The wiki's "Frostbolts" is deliberately not
    // followed: the 45537 are fire mages (Wowhead: Fireball, Molten Armor) and Fireball 85083 sits among the escape's DB2 spells
    // (85073-85091). The cast emote is also sent to the rider only, so nobody else sees the mages casting at nothing.
    void Volley(Player* player)
    {
        for (Creature* mage : FindBattlemages())
        {
            if (!mage->isMoving())
                mage->SetFacingToObject(me);
            WorldPackets::Chat::Emote emote;
            emote.Guid = mage->GetGUID();
            emote.EmoteID = EMOTE_ONESHOT_SPELL_CAST;
            player->SendDirectMessage(emote.Write());

            WorldPackets::Spells::PlaySpellVisual visual;
            visual.Source = mage->GetGUID();
            visual.Target = me->GetGUID();
            visual.SpellVisualID = SPELL_VISUAL_GREAT_ESCAPE_FIREBALL;
            visual.TravelSpeed = GreatEscapeFireballSpeed;
            player->SendDirectMessage(visual.Write());
        }
    }

    void TakeOff()
    {
        std::vector<G3D::Vector3> path;
        path.push_back(G3D::Vector3(me->GetPositionX(), me->GetPositionY(), me->GetPositionZ()));
        path.push_back(G3D::Vector3(me->GetPositionX(), me->GetPositionY(), me->GetPositionZ() + 20.0f));

        if (me->GetExactDist2d(GreatEscapeTempestsReachPos.GetPositionX(), GreatEscapeTempestsReachPos.GetPositionY()) < 100.0f)
            for (G3D::Vector3 const& node : GreatEscapeTempestsReachPath)
                path.push_back(node);

        for (G3D::Vector3 const& node : GreatEscapeFlightPath)
            path.push_back(node);

        me->SetSpeed(MOVE_RUN, GreatEscapeFlightSpeedRate);
        me->SetSpeed(MOVE_FLIGHT, GreatEscapeFlightSpeedRate);
        me->GetMotionMaster()->Clear();
        me->GetMotionMaster()->MoveSmoothFlyPath(POINT_GREAT_ESCAPE_FLIGHT, path.data(), path.size());
    }

    // Unit::_ExitVehicle asks here for every exit. At the Forsaken Front the player steps off onto the landing spot beside
    // Sylvanas, a little above the ground; an exit on the way (logout, death, a teleport) is left as it was: at her position.
    void CalcExitVehiclePos(Position& pos) override
    {
        if (!_settingDown)
            return;

        pos.Relocate(GreatEscapeLandingPos.GetPositionX(), GreatEscapeLandingPos.GetPositionY(), _groundZ + ValkyrSetDownClearance,
            me->GetOrientation());
    }

    // Godfrey's corpse leaves with her; a player still on board is set down first
    void Leave()
    {
        _events.Reset();
        _started = false;
        _arrived = true;

        if (Player* player = ObjectAccessor::GetPlayer(*me, _playerGUID))
            if (player->GetVehicleBase() == me)
                player->ExitVehicle();

        if (Creature* corpse = ObjectAccessor::GetCreature(*me, _corpseGUID))
            corpse->DespawnOrUnsummon();
        me->DespawnOrUnsummon(500);
    }

    EventMap _events;
    ObjectGuid _playerGUID;
    ObjectGuid _corpseGUID;
    float _groundZ;
    uint32 _boardTries;
    bool _started;
    bool _arrived;
    bool _settingDown;
};

/*######
## Rise, Godfrey (27472)
######*/

enum RiseGodfrey
{
    QUEST_RISE_GODFREY                          = 27472,

    NPC_SYLVANAS_RISE_GODFREY                   = 45605,
    NPC_GODFREY_RISE_GODFREY                    = 45606,
    NPC_ASHBURY_RISE_GODFREY                    = 45607,
    NPC_WALDEN_RISE_GODFREY                     = 45608,
    NPC_AGATHA_RISE_GODFREY                     = 45609,
    NPC_DASCHLA_RISE_GODFREY                    = 45610,
    NPC_ARTHURA_RISE_GODFREY                    = 45611,
    NPC_CROMUSH_RISE_GODFREY                    = 45612,
    NPC_LORD_GODFREY_REBORN                     = 45617,  // the quest's objective (Godfrey Kill Credit's misc value)

    SPELL_SUMMON_SYLVANAS_RISE_GODFREY          = 85150,
    SPELL_SUMMON_CROMUSH_RISE_GODFREY           = 85151,
    SPELL_SUMMON_AGATHA_RISE_GODFREY            = 85152,
    SPELL_SUMMON_DASCHLA_RISE_GODFREY           = 85153,
    SPELL_SUMMON_ARTHURA_RISE_GODFREY           = 85154,
    SPELL_SUMMON_WALDEN_RISE_GODFREY            = 85155,
    SPELL_SUMMON_GODFREY_RISE_GODFREY           = 85156,
    SPELL_SUMMON_ASHBURY_RISE_GODFREY           = 85157,
    SPELL_RAISE_FORSAKEN_RISE_GODFREY           = 85197,
    SPELL_GODFREY_TRANSFORM                     = 85198,
    SPELL_ASHBURY_TRANSFORM                     = 85200,
    SPELL_WALDEN_TRANSFORM                      = 85201,
    SPELL_PERMANENT_FEIGN_DEATH                 = 29266,

    // The scene steps follow each other from here up to EVENT_RISE_GODFREY_CREDIT
    EVENT_RISE_GODFREY_START                    = 1,
    EVENT_RISE_GODFREY_RAISE                    = 2,
    EVENT_RISE_GODFREY_TRANSFORM                = 3,
    EVENT_RISE_GODFREY_CREDIT                   = 15,
    EVENT_RISE_GODFREY_END                      = 16,

    TALK_SYLVANAS_RISE_GODFREY_0                = 0,
    TALK_SYLVANAS_RISE_GODFREY_1                = 1,
    TALK_SYLVANAS_RISE_GODFREY_2                = 2,
    TALK_SYLVANAS_RISE_GODFREY_3                = 3,
    TALK_SYLVANAS_RISE_GODFREY_4                = 4,
    TALK_SYLVANAS_RISE_GODFREY_5                = 5,
    TALK_GODFREY_RISE_GODFREY_0                 = 0,
    TALK_GODFREY_RISE_GODFREY_1                 = 1,
    TALK_GODFREY_RISE_GODFREY_2                 = 2,
    TALK_GODFREY_RISE_GODFREY_3                 = 3,
    TALK_GODFREY_RISE_GODFREY_4                 = 4,
    // Cromush's line is group 2 of 45612: groups 0/1 are Legion's lines of The Warchief Cometh (UWOW played that Cromush with 45612)
    TALK_CROMUSH_RISE_GODFREY                   = 2,

    RISE_GODFREY_ACTOR_COUNT                    = 8
};

// The eight spells of Summon Forsaken Front Actors and what they summon, on the spots of the camp around Godfrey's body
// (spell_target_position), facing as that camp does
uint32 const RiseGodfreyActorSummonSpells[RISE_GODFREY_ACTOR_COUNT] =
{
    SPELL_SUMMON_SYLVANAS_RISE_GODFREY, SPELL_SUMMON_CROMUSH_RISE_GODFREY, SPELL_SUMMON_AGATHA_RISE_GODFREY, SPELL_SUMMON_DASCHLA_RISE_GODFREY,
    SPELL_SUMMON_ARTHURA_RISE_GODFREY, SPELL_SUMMON_WALDEN_RISE_GODFREY, SPELL_SUMMON_GODFREY_RISE_GODFREY, SPELL_SUMMON_ASHBURY_RISE_GODFREY
};

uint32 const RiseGodfreyActorEntries[RISE_GODFREY_ACTOR_COUNT] =
{
    NPC_SYLVANAS_RISE_GODFREY, NPC_CROMUSH_RISE_GODFREY, NPC_AGATHA_RISE_GODFREY, NPC_DASCHLA_RISE_GODFREY,
    NPC_ARTHURA_RISE_GODFREY, NPC_WALDEN_RISE_GODFREY, NPC_GODFREY_RISE_GODFREY, NPC_ASHBURY_RISE_GODFREY
};

float const RiseGodfreyActorOrientations[RISE_GODFREY_ACTOR_COUNT] =
{
    3.12414f, 3.12414f, 3.83972f, 2.19912f, 6.19592f, 5.20108f, 0.0f, 0.820305f
};

enum RiseGodfreyActorIndex
{
    RISE_ACTOR_SYLVANAS                         = 0,
    RISE_ACTOR_CROMUSH                          = 1,
    RISE_ACTOR_ARTHURA                          = 4,
    RISE_ACTOR_WALDEN                           = 5,
    RISE_ACTOR_GODFREY                          = 6,
    RISE_ACTOR_ASHBURY                          = 7
};

// Godfrey's body at the Forsaken Front; the scene is played to a player this close to it
Position const RiseGodfreyBodyPos = { -198.587f, 1275.19f, 40.0797f };
float const RiseGodfreySceneRange = 60.0f;

// Takes a creature out of Permanent Feign Death (29266, the actors' template aura) so it can be seen getting up. In Legion the dead
// look comes from 29266's own AuraScript (spell_creature_permanent_feign_death: DYNFLAG_DEAD, FLAG2/FLAG3_FEIGN_DEATH, passive) and
// the stillness from its MOD_STUN effect: removing the aura undoes both (the script's remove handler clears the flags). The actor
// stays passive, kneels, and the caller stands it up a moment later (SetStandState(UNIT_STAND_STATE_STAND)), which the client
// shows as rising.
static void BeginRisingFromFeignDeath(Creature* creature)
{
    creature->RemoveAurasDueToSpell(SPELL_PERMANENT_FEIGN_DEATH);
    creature->SetReactState(REACT_PASSIVE);
    creature->SetStandState(UNIT_STAND_STATE_KNEEL);
}

static void DespawnForsakenFrontActors(Player* player)
{
    for (uint32 entry : RiseGodfreyActorEntries)
    {
        std::list<Creature*> actors;
        player->GetCreatureListWithEntryInGrid(actors, entry, 200.0f);
        for (Creature* actor : actors)
            if (actor->isSummon() && actor->ToTempSummon()->GetSummonerGUID() == player->GetGUID())
                actor->DespawnOrUnsummon();
    }
}

static bool CanSeeRiseGodfrey(Player* player)
{
    return player->IsInWorld() && player->IsAlive() && !player->GetVehicle() && !player->isInFlight()
        && player->GetQuestStatus(QUEST_RISE_GODFREY) == QUEST_STATUS_INCOMPLETE
        && player->GetExactDist2d(RiseGodfreyBodyPos.GetPositionX(), RiseGodfreyBodyPos.GetPositionY()) < RiseGodfreySceneRange;
}

// 45606 - Lord Godfrey, 45607 - Baron Ashbury, 45608 - Lord Walden, 45609 - Agatha, 45610 - Daschla, 45611 - Arthura,
// 45612 - High Warlord Cromush
// The other Forsaken Front actors, played by Sylvanas 45605; they leave with her
struct npc_silverpine_forsaken_front_actor : public ScriptedAI
{
    npc_silverpine_forsaken_front_actor(Creature* creature) : ScriptedAI(creature), _checkTimer(5000) { }

    void IsSummonedBy(Unit* summoner) override
    {
        Setup(summoner);
    }

    void Setup(Unit* summoner)
    {
        _summonerGUID = summoner->GetGUID();

        me->SetReactState(REACT_PASSIVE);
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);
        me->GetMotionMaster()->Clear();
        me->GetMotionMaster()->MoveIdle();

        for (uint8 i = 0; i < RISE_GODFREY_ACTOR_COUNT; ++i)
            if (RiseGodfreyActorEntries[i] == me->GetEntry())
                me->SetFacingTo(RiseGodfreyActorOrientations[i]);

        // The val'kyr hover over the dead
        if (me->GetEntry() == NPC_AGATHA_RISE_GODFREY || me->GetEntry() == NPC_DASCHLA_RISE_GODFREY || me->GetEntry() == NPC_ARTHURA_RISE_GODFREY)
        {
            me->SetCanFly(true);
            me->SetDisableGravity(true);
        }
    }

    void EnterEvadeMode() override { }

    void UpdateAI(uint32 diff) override
    {
        if (_checkTimer > diff)
        {
            _checkTimer -= diff;
            return;
        }
        _checkTimer = 1000;

        Player* player = ObjectAccessor::GetPlayer(*me, _summonerGUID);
        if (!player || !FindPersonalSummonOf(player, NPC_SYLVANAS_RISE_GODFREY, 200.0f))
            me->DespawnOrUnsummon();
    }

private:
    ObjectGuid _summonerGUID;
    uint32 _checkTimer;
};

// 45612 keeps AIName SmartAI from Legion's UWOW data, which played The Warchief Cometh's Cromush with it (JUST_SUMMONED: teleport
// visual and a waypoint path). The north section moves that scene to 44640 and deletes 45612's rows; the player's own Rise,
// Godfrey Cromush is given the actor AI all the same, so the scene does not depend on whether those rows exist (AIM_Initialize
// also resets the motion master). Run outside that creature's update (the player's spell or Sylvanas's update).
static void TakeOverCromushActor(Player* player)
{
    Creature* cromush = FindPersonalSummonOf(player, NPC_CROMUSH_RISE_GODFREY, 200.0f);
    if (!cromush || dynamic_cast<npc_silverpine_forsaken_front_actor*>(cromush->AI()))
        return;

    npc_silverpine_forsaken_front_actor* ai = new npc_silverpine_forsaken_front_actor(cromush);
    if (!cromush->AIM_Initialize(ai))
    {
        delete ai;
        return;
    }
    ai->Setup(player);
}

// Summon Forsaken Front Actors, done afresh: any actors of an earlier try leave first
static void SummonForsakenFrontActors(Player* player)
{
    DespawnForsakenFrontActors(player);
    for (uint32 spellId : RiseGodfreyActorSummonSpells)
        player->CastSpell(player, spellId, true);
    TakeOverCromushActor(player);
}

// 85149 - Summon Forsaken Front Actors
// The start spell of Rise, Godfrey (SourceSpellID, and spell_area on entering the Forsaken Front with the quest in progress):
// Sylvanas and the others around Godfrey's body, as the player's own actors (SummonProperties 3025, personal). Accepting the quest
// casts it twice (spell_area on the status change, then SourceSpellID): a scene already summoned is kept.
class spell_silverpine_summon_forsaken_front_actors : public SpellScript
{
    PrepareSpellScript(spell_silverpine_summon_forsaken_front_actors);

    void HandleScript(SpellEffIndex /*effIndex*/)
    {
        if (Player* player = GetCaster()->ToPlayer())
            if (CanSeeRiseGodfrey(player) && !FindPersonalSummonOf(player, NPC_SYLVANAS_RISE_GODFREY, 200.0f))
                SummonForsakenFrontActors(player);
    }

    void Register() override
    {
        OnEffectHit += SpellEffectFn(spell_silverpine_summon_forsaken_front_actors::HandleScript, EFFECT_0, SPELL_EFFECT_SCRIPT_EFFECT);
    }
};

// The aura stays while Rise, Godfrey is incomplete and brings the actors back for a scene that was cut short (the player died,
// walked off). Its spell_area row (quest_start_status incomplete) takes it away on any status change: at the credit (the actors
// leave and the camp after Rise, Godfrey, phases 278/191, takes their place) and on abandoning; the reward spell Cancel 85149
// (85206) finds nothing left. spell_area also keeps it from being saved and gives it again on login or on entering the Forsaken
// Front with the quest incomplete.
class spell_silverpine_summon_forsaken_front_actors_aura : public AuraScript
{
    PrepareAuraScript(spell_silverpine_summon_forsaken_front_actors_aura);

    void CalcPeriodic(AuraEffect const* /*aurEff*/, bool& isPeriodic, int32& amplitude)
    {
        isPeriodic = true;
        amplitude = 3 * IN_MILLISECONDS;
    }

    void OnPeriodic(AuraEffect const* /*aurEff*/)
    {
        Player* player = GetTarget()->ToPlayer();
        if (!player || !player->IsInWorld())
            return;

        switch (player->GetQuestStatus(QUEST_RISE_GODFREY))
        {
            case QUEST_STATUS_INCOMPLETE:
                break;
            case QUEST_STATUS_COMPLETE:
            case QUEST_STATUS_REWARDED:
                return;
            default:
                Remove();
                return;
        }

        // The aura lasts ten minutes; keep it while the quest is open
        if (GetDuration() >= 0 && GetDuration() < 60 * IN_MILLISECONDS)
            RefreshDuration();

        if (CanSeeRiseGodfrey(player) && !FindPersonalSummonOf(player, NPC_SYLVANAS_RISE_GODFREY, 200.0f))
            SummonForsakenFrontActors(player);
    }

    void OnRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        if (Player* player = GetTarget()->ToPlayer())
            if (player->IsInWorld())
                DespawnForsakenFrontActors(player);
    }

    void Register() override
    {
        DoEffectCalcPeriodic += AuraEffectCalcPeriodicFn(spell_silverpine_summon_forsaken_front_actors_aura::CalcPeriodic, EFFECT_1, SPELL_AURA_DUMMY);
        OnEffectPeriodic += AuraEffectPeriodicFn(spell_silverpine_summon_forsaken_front_actors_aura::OnPeriodic, EFFECT_1, SPELL_AURA_DUMMY);
        AfterEffectRemove += AuraEffectRemoveFn(spell_silverpine_summon_forsaken_front_actors_aura::OnRemove, EFFECT_1, SPELL_AURA_DUMMY, AURA_EFFECT_HANDLE_REAL);
    }
};

// 85197 - Raise Forsaken (Rise, Godfrey)
// Arthura raises the dead of her own scene: the actors summoned by the same player, as group members' scenes play on the same
// spots. (Scope E scripts 85950, Raise Forsaken of Cities in Dust, itself.)
class spell_silverpine_raise_forsaken_actors : public SpellScript
{
    PrepareSpellScript(spell_silverpine_raise_forsaken_actors);

    void SelectTargets(std::list<WorldObject*>& targets)
    {
        targets.clear();

        Unit* caster = GetCaster();
        if (!caster->isSummon())
            return;

        ObjectGuid summonerGUID = caster->ToTempSummon()->GetSummonerGUID();
        for (uint32 entry : { NPC_GODFREY_RISE_GODFREY, NPC_WALDEN_RISE_GODFREY, NPC_ASHBURY_RISE_GODFREY })
        {
            std::list<Creature*> creatures;
            caster->GetCreatureListWithEntryInGrid(creatures, entry, 30.0f);
            for (Creature* creature : creatures)
                if (creature->IsAlive() && creature->isSummon() && creature->ToTempSummon()->GetSummonerGUID() == summonerGUID)
                    targets.push_back(creature);
        }
    }

    void Register() override
    {
        OnObjectAreaTargetSelect += SpellObjectAreaTargetSelectFn(spell_silverpine_raise_forsaken_actors::SelectTargets, EFFECT_ALL, TARGET_UNIT_SRC_AREA_ENTRY);
    }
};

// 45605 - Lady Sylvanas Windrunner (Rise, Godfrey)
// The first of the Forsaken Front actors: plays the scene in the wiki's order of the broadcast texts 45740-45751. Arthura raises
// Godfrey, Walden and Ashbury, they take their undead forms and stand, and Sylvanas sends the player on. Godfrey Kill Credit
// (85177, misc 45617) has implicit target 92 in both builds; Legion resolves 92 as TARGET_UNIT_SELECTED (the explicit target),
// which would not be the player for a cast on herself, so the credit is given to the player directly.
struct npc_silverpine_sylvanas_rise_godfrey : public ScriptedAI
{
    npc_silverpine_sylvanas_rise_godfrey(Creature* creature) : ScriptedAI(creature), _startTries(0), _credited(false), _ended(false) { }

    void IsSummonedBy(Unit* summoner) override
    {
        if (Player* player = summoner->ToPlayer())
            _playerGUID = player->GetGUID();

        me->SetReactState(REACT_PASSIVE);
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);
        me->SetFacingTo(RiseGodfreyActorOrientations[RISE_ACTOR_SYLVANAS]);

        // The other actors are summoned right after her
        _events.ScheduleEvent(EVENT_RISE_GODFREY_START, 2000);
    }

    void EnterEvadeMode() override { }

    void UpdateAI(uint32 diff) override
    {
        if (_ended)
            return;

        Player* player = ObjectAccessor::GetPlayer(*me, _playerGUID);
        if (!player || !player->IsInWorld() || !player->IsAlive()
            || player->GetExactDist2d(RiseGodfreyBodyPos.GetPositionX(), RiseGodfreyBodyPos.GetPositionY()) > RiseGodfreySceneRange + 20.0f
            || (!_credited && player->GetQuestStatus(QUEST_RISE_GODFREY) != QUEST_STATUS_INCOMPLETE))
        {
            // The player left, died or abandoned the quest: the start spell's aura brings the scene back when they return
            EndScene();
            return;
        }

        _events.Update(diff);

        while (uint32 eventId = _events.ExecuteEvent())
        {
            if (eventId == EVENT_RISE_GODFREY_START)
            {
                TakeOverCromushActor(player);

                bool allThere = true;
                for (uint8 i = 0; i < RISE_GODFREY_ACTOR_COUNT; ++i)
                {
                    Creature* actor = i == RISE_ACTOR_SYLVANAS ? me : FindPersonalSummonOf(player, RiseGodfreyActorEntries[i], 200.0f);
                    _actorGUIDs[i] = actor ? actor->GetGUID() : ObjectGuid::Empty;
                    if (!actor)
                        allThere = false;
                }

                if (!allThere)
                {
                    if (++_startTries < 5)
                        _events.ScheduleEvent(EVENT_RISE_GODFREY_START, 1000);
                    else
                        EndScene();
                    return;
                }
            }
            else if (eventId == EVENT_RISE_GODFREY_END)
            {
                EndScene();
                return;
            }

            Creature* actors[RISE_GODFREY_ACTOR_COUNT];
            for (uint8 i = 0; i < RISE_GODFREY_ACTOR_COUNT; ++i)
            {
                actors[i] = ObjectAccessor::GetCreature(*me, _actorGUIDs[i]);
                if (!actors[i] || !actors[i]->IsAlive())
                {
                    // An actor is missing: the scene starts again with new ones
                    EndScene();
                    return;
                }
            }

            Creature* godfrey = actors[RISE_ACTOR_GODFREY];
            Creature* walden = actors[RISE_ACTOR_WALDEN];
            Creature* ashbury = actors[RISE_ACTOR_ASHBURY];
            ObjectGuid const playerGUID = player->GetGUID();

            uint32 next = 0;

            switch (eventId)
            {
                case EVENT_RISE_GODFREY_START:
                    Talk(TALK_SYLVANAS_RISE_GODFREY_0, playerGUID);
                    next = 5000;
                    break;
                case EVENT_RISE_GODFREY_RAISE:
                    actors[RISE_ACTOR_ARTHURA]->CastSpell(actors[RISE_ACTOR_ARTHURA], SPELL_RAISE_FORSAKEN_RISE_GODFREY, false);
                    next = 8000;
                    break;
                case EVENT_RISE_GODFREY_TRANSFORM:
                    godfrey->CastSpell(godfrey, SPELL_GODFREY_TRANSFORM, true);
                    walden->CastSpell(walden, SPELL_WALDEN_TRANSFORM, true);
                    ashbury->CastSpell(ashbury, SPELL_ASHBURY_TRANSFORM, true);
                    for (Creature* raised : { godfrey, walden, ashbury })
                        BeginRisingFromFeignDeath(raised);
                    next = 3000;
                    break;
                case 4:
                    for (Creature* raised : { godfrey, walden, ashbury })
                        raised->SetStandState(UNIT_STAND_STATE_STAND);
                    sCreatureTextMgr->SendChat(godfrey, TALK_GODFREY_RISE_GODFREY_0, playerGUID);
                    next = 4000;
                    break;
                case 5:
                    godfrey->SetFacingToObject(me);
                    Talk(TALK_SYLVANAS_RISE_GODFREY_1, playerGUID);
                    next = 8000;
                    break;
                case 6:
                    sCreatureTextMgr->SendChat(actors[RISE_ACTOR_CROMUSH], TALK_CROMUSH_RISE_GODFREY, playerGUID);
                    next = 3000;
                    break;
                case 7:
                    Talk(TALK_SYLVANAS_RISE_GODFREY_2, playerGUID);
                    next = 3000;
                    break;
                case 8:
                    sCreatureTextMgr->SendChat(godfrey, TALK_GODFREY_RISE_GODFREY_1, playerGUID);
                    next = 5000;
                    break;
                case 9:
                    sCreatureTextMgr->SendChat(godfrey, TALK_GODFREY_RISE_GODFREY_2, playerGUID);
                    next = 5000;
                    break;
                case 10:
                    sCreatureTextMgr->SendChat(godfrey, TALK_GODFREY_RISE_GODFREY_3, playerGUID);
                    next = 4000;
                    break;
                case 11:
                    Talk(TALK_SYLVANAS_RISE_GODFREY_3, playerGUID);
                    next = 9000;
                    break;
                case 12:
                    sCreatureTextMgr->SendChat(godfrey, TALK_GODFREY_RISE_GODFREY_4, playerGUID);
                    next = 3000;
                    break;
                case 13:
                    me->SetFacingToObject(player);
                    Talk(TALK_SYLVANAS_RISE_GODFREY_4, playerGUID);
                    next = 6000;
                    break;
                case 14:
                    Talk(TALK_SYLVANAS_RISE_GODFREY_5, playerGUID);
                    next = 4000;
                    break;
                case EVENT_RISE_GODFREY_CREDIT:
                    // The quest complete removes Summon Forsaken Front Actors (spell_area), whose aura sends every actor away,
                    // her included; the camp after Rise, Godfrey (phases 278/191) takes their place
                    _credited = true;
                    if (player->GetQuestStatus(QUEST_RISE_GODFREY) == QUEST_STATUS_INCOMPLETE)
                        player->KilledMonsterCredit(NPC_LORD_GODFREY_REBORN);
                    next = 2000;
                    break;
                default:
                    break;
            }

            if (next)
                _events.ScheduleEvent(eventId + 1, next);
        }
    }

private:
    void EndScene()
    {
        _ended = true;
        _events.Reset();
        for (ObjectGuid const& guid : _actorGUIDs)
            if (Creature* actor = ObjectAccessor::GetCreature(*me, guid))
                if (actor != me)
                    actor->DespawnOrUnsummon();
        me->DespawnOrUnsummon();
    }

    EventMap _events;
    ObjectGuid _playerGUID;
    ObjectGuid _actorGUIDs[RISE_GODFREY_ACTOR_COUNT];
    uint32 _startTries;
    bool _credited;
    bool _ended;
};
// 45525 - Lady Sylvanas Windrunner (the Forsaken Front, around Godfrey's body)
// Ends The Great Escape and gives Rise, Godfrey. A player who got here with the escape still open (the flight was cut short:
// relog, death, leaving the val'kyr) has made it all the same; the quest window is shown again with the escape complete.
struct npc_silverpine_sylvanas_forsaken_front : public ScriptedAI
{
    npc_silverpine_sylvanas_forsaken_front(Creature* creature) : ScriptedAI(creature) { }

    void sGossipHello(Player* player) override
    {
        if (player->GetQuestStatus(QUEST_THE_GREAT_ESCAPE) != QUEST_STATUS_INCOMPLETE || player->GetVehicle()
            || FindPersonalSummonOf(player, NPC_ARTHURA_GREAT_ESCAPE, 200.0f))
            return;

        player->AreaExploredOrEventHappens(QUEST_THE_GREAT_ESCAPE);
        player->PrepareGossipMenu(me, me->GetCreatureTemplate()->GossipMenuId, true);
        player->SendPreparedGossip(me);
    }
};

enum ResistanceIsFutile
{
    QUEST_RESISTANCE_IS_FUTILE                  = 27423,
};

// 6256 - Emberstone Village, around Deathstalker Commander Belmont (radius 30)
// Resistance is Futile comes over the F.C.D. "when walking a few steps outside the area where you accept A Man Named Godfrey"
// (warcraft.wiki.gg). Belmont stands inside this trigger, so a player who hands in Fall Back! and takes A Man Named Godfrey is
// already in it and never enters it: offer the quest on leaving it as well as on entering. Leaving is reported from wherever
// the player ended up (teleport, hearth), so it only counts a few steps outside the sphere. 6257-6259 further west keep their
// SmartAI offers. CanTakeQuest keeps the prerequisite (Fall Back! rewarded) and stops once the quest is taken or done.
class at_silverpine_emberstone_resistance_is_futile : public AreaTriggerScript
{
public:
    at_silverpine_emberstone_resistance_is_futile() : AreaTriggerScript("at_silverpine_emberstone_resistance_is_futile") { }

    bool OnTrigger(Player* player, AreaTriggerEntry const* trigger, bool enter) override
    {
        if (!player->IsAlive() || player->isInFlight() || player->GetVehicle())
            return true;

        if (!enter && (player->GetMapId() != trigger->ContinentID
            || player->GetExactDist(trigger->Pos.X, trigger->Pos.Y, trigger->Pos.Z) > trigger->Radius + 15.0f))
            return true;

        Quest const* quest = sQuestDataStore->GetQuestTemplate(QUEST_RESISTANCE_IS_FUTILE);
        if (!quest || !player->CanTakeQuest(quest, false))
            return true;

        // As SMART_ACTION_OFFER_QUEST does from an area trigger: the player is his own quest giver
        player->SetPopupQuestId(quest->GetQuestId());
        player->PlayerTalkClass->SendQuestGiverQuestDetails(quest, player->GetGUID(), true, false);
        return true;
    }
};

void AddSC_silverpine_forward_command()
{
    RegisterCreatureAI(npc_silverpine_gilneas_camera);
    RegisterSpellScript(spell_silverpine_flight_of_the_valkyr_forward_command);
    RegisterCreatureAI(npc_silverpine_arthura_forward_command);
    RegisterSpellScript(spell_silverpine_the_great_escape_initialize);
    RegisterSpellScript(spell_silverpine_summon_belmont_escort);
    RegisterCreatureAI(npc_silverpine_godfrey_escort);
    RegisterCreatureAI(npc_silverpine_belmont_great_escape);
    RegisterCreatureAI(npc_silverpine_arthura_great_escape);
    RegisterSpellAndAuraScriptPair(spell_silverpine_summon_forsaken_front_actors, spell_silverpine_summon_forsaken_front_actors_aura);
    RegisterSpellScript(spell_silverpine_raise_forsaken_actors);
    RegisterCreatureAI(npc_silverpine_sylvanas_rise_godfrey);
    RegisterCreatureAI(npc_silverpine_forsaken_front_actor);
    RegisterCreatureAI(npc_silverpine_sylvanas_forsaken_front);
    new at_silverpine_emberstone_resistance_is_futile();
}
