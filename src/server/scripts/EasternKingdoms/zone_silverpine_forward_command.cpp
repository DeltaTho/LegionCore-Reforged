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

    SPELL_SUMMON_BELMONT_ESCORT                 = 84944,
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

Position const GreatEscapeLandingPos = { -188.5f, 1263.0f, 45.0f };

float const GreatEscapeFlightSpeedRate = 2.5f;

// The escort Belmont (45474, Summon Belmont 84944, a guardian that follows the player since A Man Named Godfrey) stays behind
static void DismissBelmontEscort(Player* player)
{
    std::list<Creature*> escorts;
    player->GetCreatureListWithEntryInGrid(escorts, NPC_BELMONT_ESCORT, 200.0f);
    for (Creature* escort : escorts)
        if (escort->isSummon() && escort->ToTempSummon()->GetSummonerGUID() == player->GetGUID())
            escort->DespawnOrUnsummon();
    player->RemoveAurasDueToSpell(SPELL_SUMMON_BELMONT_ESCORT);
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

// 84944 - Summon Belmont (A Man Named Godfrey)
// One escort per player: Belmont 45312's SmartAI casts it on accepting the quest and again when a player who lost the escort
// (relog, death) talks to him; Legion does not unsummon an earlier summon of the same slot (TempSummon::InitStats).
class spell_silverpine_summon_belmont_escort : public SpellScript
{
    PrepareSpellScript(spell_silverpine_summon_belmont_escort);

    SpellCastResult CheckCast()
    {
        if (Player* player = GetCaster()->ToPlayer())
            if (FindPersonalSummonOf(player, NPC_BELMONT_ESCORT, 200.0f))
                return SPELL_FAILED_DONT_REPORT;
        return SPELL_CAST_OK;
    }

    void Register() override
    {
        OnCheckCast += SpellCheckCastFn(spell_silverpine_summon_belmont_escort::CheckCast);
    }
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
// other hand. Belmont sees them off (broadcast_text 45701-45707), she flies them over the Greymane Wall to the Forsaken Front,
// where the player is credited and set down beside Sylvanas, and she leaves.
struct npc_silverpine_arthura_great_escape : public VehicleAI
{
    npc_silverpine_arthura_great_escape(Creature* creature) : VehicleAI(creature), _boardTries(0), _started(false), _arrived(false) { }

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
                    Talk(TALK_ARTHURA_HANG_ON, player->GetGUID());
                    // The escort stays behind (Belmont: "I'll probably make it back to the Forsaken Front before you")
                    DismissBelmontEscort(player);
                    TakeOff();
                    break;
                case EVENT_GREAT_ESCAPE_LAND:
                {
                    Position landing = GreatEscapeLandingPos;
                    float ground = me->GetMap()->GetHeight(landing.GetPositionX(), landing.GetPositionY(), landing.GetPositionZ() + 10.0f);
                    if (ground > INVALID_HEIGHT)
                        landing.m_positionZ = ground;
                    me->GetMotionMaster()->MoveLand(POINT_GREAT_ESCAPE_LANDING, landing);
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
                        player->ExitVehicle();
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
    uint32 _boardTries;
    bool _started;
    bool _arrived;
};

void AddSC_silverpine_forward_command()
{
    RegisterCreatureAI(npc_silverpine_gilneas_camera);
    RegisterSpellScript(spell_silverpine_flight_of_the_valkyr_forward_command);
    RegisterCreatureAI(npc_silverpine_arthura_forward_command);
    RegisterSpellScript(spell_silverpine_the_great_escape_initialize);
    RegisterSpellScript(spell_silverpine_summon_belmont_escort);
    RegisterCreatureAI(npc_silverpine_belmont_great_escape);
    RegisterCreatureAI(npc_silverpine_arthura_great_escape);
}
