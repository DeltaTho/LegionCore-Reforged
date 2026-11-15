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

// Hillsbrad Foothills: the Alterac uplands scenes (Matters of Loyalty, March of the Stormpike, Stormpike Apocalypse).
//
// Each is a scene on the shared camera of zone_hillsbrad_scene.h: accepting the quest seats the player in a camera vehicle that
// tours the place while personal actors play the story, then the scene's Cancel Cinematic sets the player down in front of the
// giver with the quest complete. Sourced (5.4.8 data = 7.3.5 DB2): the summon and end spells, the actors, the vehicles' seats
// and their CameraModes, every line (broadcast texts), the order of the scenes (warcraft.wiki.gg, Wowhead comments on 28600 and
// 28616). Ours (as on MoP, where the user played every scene): the camera vehicles 1343, 1368 and 1379 (no source gives the
// cameras one), every path, timing and actor spot, and the end spots.

#include "ScriptMgr.h"
#include "ScriptedCreature.h"
#include "Player.h"
#include "Vehicle.h"
#include "TemporarySummon.h"
#include "ObjectAccessor.h"
#include "SpellScript.h"
#include "zone_hillsbrad_scene.h"

/*######
## Matters of Loyalty (28600)
######*/

enum MattersOfLoyalty
{
    QUEST_MATTERS_OF_LOYALTY                    = 28600,

    NPC_AID_OF_THE_FROSTWOLF_CAMERA             = 48986,
    NPC_DREKTHAR                                = 48969,
    NPC_DREKTHARS_WHEELCHAIR                    = 48971,
    NPC_CAPTAIN_GALVANGAR                       = 48980,
    NPC_DREKTHARS_WHEELCHAIR_WHEEL              = 48970,

    SPELL_SUMMON_AID_OF_THE_FROSTWOLF_CAMERA    = 91356,
    SPELL_CANCEL_CINEMATIC_MATTERS_OF_LOYALTY   = 91358,
    SPELL_MIRROR_IMAGE_AURA                     = 90746,

    // Drek'Thar: the twelve lines of the scene, in order
    TALK_DREKTHAR_FIRST                         = 0,
    TALK_DREKTHAR_LAST                          = 11,

    POINT_FROSTWOLF_VANTAGE                     = 1,
    POINT_GALVANGAR_OUT_OF_THE_TUNNEL           = 2,

    EVENT_FROSTWOLF_ACTORS_BOARD                = EVENT_SCENE_FIRST,
    EVENT_FROSTWOLF_GALVANGAR_WALK,
    EVENT_FROSTWOLF_TALK,
    EVENT_FROSTWOLF_GALVANGAR_TURN_BACK,
    EVENT_FROSTWOLF_END
};

// The entrance to Alterac Valley next to Voggah (the Pvp_Alterac_Ent01 doorway), where Galvangar comes out, and where he stops
Position const GalvangarTunnelPos   = { 405.0f, -1004.0f, 111.6f, float(M_PI) };
Position const GalvangarStopPos     = { 388.5f, -1004.0f, 110.2f, 0.0f };
Position const FrostwolfVantagePos  = { 378.0f,  -989.0f, 117.0f, 0.0f };

// Pauses after each of Drek'Thar's lines (ours)
uint32 const DrekTharLineDelays[TALK_DREKTHAR_LAST + 1] =
{
    4000, 3000, 7000, 4000, 8000, 5000, 7000, 5000, 4000, 7000, 8000, 3000
};

// 13817 - Voggah Deathgrip
// Accepting Matters of Loyalty starts the scene (Summon Aid of the Frostwolf Camera, cast on the player); talking to him with the
// quest still open and no camera plays it again. His AI stays Legion's (SmartAI, without the row that completed the quest on accept).
class npc_hillsbrad_voggah_deathgrip : public CreatureScript
{
public:
    npc_hillsbrad_voggah_deathgrip() : CreatureScript("npc_hillsbrad_voggah_deathgrip") { }

    bool OnQuestAccept(Player* player, Creature* /*creature*/, Quest const* quest) override
    {
        if (quest->GetQuestId() == QUEST_MATTERS_OF_LOYALTY)
            StartScene(player, QUEST_MATTERS_OF_LOYALTY, NPC_AID_OF_THE_FROSTWOLF_CAMERA, SPELL_SUMMON_AID_OF_THE_FROSTWOLF_CAMERA);
        return false;
    }

    bool OnGossipHello(Player* player, Creature* /*creature*/) override
    {
        return ReplayScene(player, QUEST_MATTERS_OF_LOYALTY, NPC_AID_OF_THE_FROSTWOLF_CAMERA, SPELL_SUMMON_AID_OF_THE_FROSTWOLF_CAMERA);
    }
};

// 48986 - Aid of the Frostwolf Camera
// Summoned on the player with phase 357 (Aid of the Frostwolf Camera); the same spell leaves a Cloned Image of the player in
// front of Voggah. Summon Drek'thar/Crew, done directly: Captain Galvangar pushes Drek'Thar in his wheelchair out of the
// Alterac Valley tunnel (Galvangar carries the wheelchair, which carries Drek'Thar: vehicles 1367 and 1363), Drek'Thar refuses
// the Forsaken their aid, and Cancel Cinematic puts the player back in front of Voggah and completes the quest. The wheelchair
// is a plain chair model (WORGEN_CHAIR_01); its two other seats, 0.55 yd to each side, carry Drek'thar's Wheelchair Wheels,
// turned a quarter outwards by npc_hillsbrad_drekthar_wheelchair.
struct npc_hillsbrad_aid_of_the_frostwolf_camera : public npc_hillsbrad_scene_camera
{
    npc_hillsbrad_aid_of_the_frostwolf_camera(Creature* creature) : npc_hillsbrad_scene_camera(creature, QUEST_MATTERS_OF_LOYALTY,
        SPELL_CANCEL_CINEMATIC_MATTERS_OF_LOYALTY, 1.0f), _line(0)
    {
        _liftHeight = 3.0f;
    }

    void Start(Player* /*player*/) override
    {
        if (Creature* galvangar = SummonActor(NPC_CAPTAIN_GALVANGAR, GalvangarTunnelPos))
            _galvangarGUID = galvangar->GetGUID();
        if (Creature* wheelchair = SummonActor(NPC_DREKTHARS_WHEELCHAIR, GalvangarTunnelPos))
            _wheelchairGUID = wheelchair->GetGUID();
        if (Creature* drekthar = SummonActor(NPC_DREKTHAR, GalvangarTunnelPos))
            _drektharGUID = drekthar->GetGUID();
        for (ObjectGuid& wheelGUID : _wheelGUIDs)
            if (Creature* wheel = SummonActor(NPC_DREKTHARS_WHEELCHAIR_WHEEL, GalvangarTunnelPos))
                wheelGUID = wheel->GetGUID();

        FlyPath(POINT_FROSTWOLF_VANTAGE, { FrostwolfVantagePos });
        _events.ScheduleEvent(EVENT_FROSTWOLF_ACTORS_BOARD, 500ms);
    }

    void SceneEvent(uint32 eventId, Player* player) override
    {
        Creature* galvangar = GetActor(_galvangarGUID);
        Creature* drekthar = GetActor(_drektharGUID);
        if (!galvangar || !drekthar)
        {
            TC_LOG_ERROR("scripts", "npc_hillsbrad_aid_of_the_frostwolf_camera: an actor of Matters of Loyalty is missing for %s, ending the scene",
                player->GetName());
            Finish();
            return;
        }

        switch (eventId)
        {
            case EVENT_FROSTWOLF_ACTORS_BOARD:
                // Each boarding is a VehicleJoinEvent on the passenger's next update (Vehicle::AddPassenger); they settle within 2 s
                if (Creature* wheelchair = GetActor(_wheelchairGUID))
                {
                    wheelchair->EnterVehicle(galvangar, 0);
                    drekthar->EnterVehicle(wheelchair, 0);
                    for (uint8 i = 0; i < 2; ++i)
                        if (Creature* wheel = GetActor(_wheelGUIDs[i]))
                            wheel->EnterVehicle(wheelchair, i + 1);
                }
                _events.ScheduleEvent(EVENT_FROSTWOLF_GALVANGAR_WALK, 2s);
                break;
            case EVENT_FROSTWOLF_GALVANGAR_WALK:
                galvangar->SetWalk(true);
                galvangar->GetMotionMaster()->MovePoint(POINT_GALVANGAR_OUT_OF_THE_TUNNEL, GalvangarStopPos);
                // About the walk out of the tunnel (16 yd)
                _events.ScheduleEvent(EVENT_FROSTWOLF_TALK, 7s);
                break;
            case EVENT_FROSTWOLF_TALK:
                if (_line == 0)
                    galvangar->SetFacingToObject(player);
                SceneTalk(drekthar, TALK_DREKTHAR_FIRST + _line);
                if (_line < TALK_DREKTHAR_LAST)
                    _events.ScheduleEvent(EVENT_FROSTWOLF_TALK, Milliseconds(DrekTharLineDelays[_line]));
                else
                    _events.ScheduleEvent(EVENT_FROSTWOLF_GALVANGAR_TURN_BACK, Milliseconds(DrekTharLineDelays[_line]));
                ++_line;
                break;
            case EVENT_FROSTWOLF_GALVANGAR_TURN_BACK:
                galvangar->GetMotionMaster()->MovePoint(0, GalvangarTunnelPos);
                _events.ScheduleEvent(EVENT_FROSTWOLF_END, 4s);
                break;
            case EVENT_FROSTWOLF_END:
                Finish();
                break;
            default:
                break;
        }
    }

    void Arrived(uint32 pointId, Player* /*player*/) override
    {
        if (pointId == POINT_FROSTWOLF_VANTAGE)
            FaceTo(GalvangarStopPos.GetPositionX() + 4.0f, GalvangarStopPos.GetPositionY());
    }

private:
    ObjectGuid _galvangarGUID;
    ObjectGuid _wheelchairGUID;
    ObjectGuid _drektharGUID;
    ObjectGuid _wheelGUIDs[2];
    uint8 _line;
};

// 48971 - Drek'thar's Wheelchair, an actor of Matters of Loyalty
// Its wheel seats 1 and 2 (VehicleSeat 9200/9226, 7.3.5 DB2) pitch the passenger 90 degrees, which stands Drek'thar's Wheelchair
// Wheel up facing the way the chair faces. The client turns a seated passenger by its own transport-relative facing after the
// seat's pitch, so a quarter turn to the outside lays each wheel along the chair's side (MoP's values, the user's tested look).
// Legion sends that facing through the vehicle AI hook (Vehicle.cpp, VehicleJoinEvent::Execute); every other vehicle boards facing 0.
struct npc_hillsbrad_drekthar_wheelchair : public npc_hillsbrad_scene_actor
{
    explicit npc_hillsbrad_drekthar_wheelchair(Creature* creature) : npc_hillsbrad_scene_actor(creature) { }

    void GetPassengerEnterPosition(Unit* /*passenger*/, int8 seatId, Position& pos) override
    {
        if (seatId == 1)
            pos.SetOrientation(float(M_PI) / 2.0f);
        else if (seatId == 2)
            pos.SetOrientation(float(M_PI) * 1.5f);
    }
};

// 48700 - Cloned Image
// Summon Cloned Image (90717, triggered by Summon Aid of the Frostwolf Camera) stands in for the hidden player in front of Voggah.
// Mirror Image Aura makes it look like the player; it goes when the player leaves the camera.
struct npc_hillsbrad_cloned_image : public ScriptedAI
{
    explicit npc_hillsbrad_cloned_image(Creature* creature) : ScriptedAI(creature), _checkTimer(5000) { }

    void IsSummonedBy(Unit* summoner) override
    {
        Player* player = summoner->ToPlayer();
        if (!player)
            return;

        _playerGUID = player->GetGUID();
        me->SetReactState(REACT_PASSIVE);
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC | UNIT_FLAG_NOT_SELECTABLE);
        // Mirror Image Aura, put on directly (its target is a nearby-entry search): the player is its caster, so it clones the player
        player->AddAura(SPELL_MIRROR_IMAGE_AURA, me);
        me->SetFacingTo(me->GetAngle(GalvangarStopPos.GetPositionX(), GalvangarStopPos.GetPositionY()));
    }

    void AttackStart(Unit* /*who*/) override { }
    void MoveInLineOfSight(Unit* /*who*/) override { }
    void EnterEvadeMode() override { }

    void UpdateAI(uint32 diff) override
    {
        if (_checkTimer > diff)
        {
            _checkTimer -= diff;
            return;
        }
        _checkTimer = 1000;

        Player* player = ObjectAccessor::GetPlayer(*me, _playerGUID);
        if (!player || !player->GetVehicle())
            me->DespawnOrUnsummon();
    }

private:
    ObjectGuid _playerGUID;
    uint32 _checkTimer;
};

/*######
## High Warlord Cromush: March of the Stormpike (28506), Stormpike Apocalypse (28616)
######*/

enum StormpikeScenes
{
    QUEST_MARCH_OF_THE_STORMPIKE                = 28506,
    QUEST_STORMPIKE_APOCALYPSE                  = 28616,

    NPC_HIGH_WARLORD_CROMUSH                    = 48545,
    NPC_TARREN_MILL_CAMERA                      = 48696,
    NPC_STORMPIKE_APOCALYPSE_CAMERA             = 49152,
    NPC_GOBLIN_POCKET_NUKE_GAVINS_NAZE          = 49153,
    NPC_GOBLIN_POCKET_NUKE_THE_HEADLAND         = 49168,
    NPC_GOBLIN_POCKET_NUKE_CORRAHNS_DAGGER      = 49169,
    NPC_GOBLIN_POCKET_NUKE_SOFERAS_NAZE         = 49171,
    NPC_MAGRUDER                                = 49165,
    NPC_LIEUTENANT_JAN_LAGRAVE                  = 49166,

    SPELL_SUMMON_TARREN_MILL_CAMERA             = 90713,
    SPELL_CANCEL_CINEMATIC_MARCH                = 90711,
    SPELL_SUMMON_STORMPIKE_APOCALYPSE           = 91608,
    SPELL_CANCEL_CINEMATIC_APOCALYPSE           = 91607,
    SPELL_GLOBAL_THERMONUCLEAR_WAR              = 91617,

    // Cromush's groups 20-26 are the Southshore section's (Heroes of the Horde!)
    TALK_CROMUSH_HILLSBRAD_IS_OURS              = 10,

    TALK_LAGRAVE_DEFUSE                         = 0,
    TALK_MAGRUDER_WHAT_IS_THIS                  = 0,
    TALK_MAGRUDER_WIRES                         = 1,
    TALK_MAGRUDER_RUN                           = 2,

    // Tarren Mill Camera: the narration, in order
    TALK_MARCH_FIRST                            = 0,

    POINT_MARCH_SOFERAS_NAZE                    = 1,
    POINT_MARCH_CORRAHNS_DAGGER                 = 2,
    POINT_MARCH_THE_HEADLAND                    = 3,
    POINT_MARCH_GAVINS_NAZE                     = 4,
    POINT_MARCH_GRASP                           = 5,

    // Seats of Vehicle 1343 (Tarren Mill Camera); the first, Sofera's Naze, is where the ride aura puts the rider
    SEAT_MARCH_CORRAHNS_DAGGER                  = 1,
    SEAT_MARCH_THE_HEADLAND                     = 2,
    SEAT_MARCH_GAVINS_NAZE                      = 3,

    // Seats of Vehicle 1379 (Stormpike Apocalypse Camera); the first, Gavin's Naze, is where the ride aura puts the rider
    SEAT_APOCALYPSE_THE_HEADLAND                = 1,
    SEAT_APOCALYPSE_CORRAHNS_DAGGER             = 2,
    SEAT_APOCALYPSE_SOFERAS_NAZE                = 3,

    POINT_APOCALYPSE_GAVINS_NAZE                = 1,
    POINT_APOCALYPSE_THE_HEADLAND               = 2,
    POINT_APOCALYPSE_CORRAHNS_DAGGER            = 3,
    POINT_APOCALYPSE_SOFERAS_NAZE               = 4,

    EVENT_MARCH_SECOND_LINE                     = EVENT_SCENE_FIRST,
    EVENT_MARCH_FLY_ON,
    EVENT_MARCH_END,

    EVENT_APOCALYPSE_FLY                        = EVENT_SCENE_FIRST,
    EVENT_APOCALYPSE_LAGRAVE_DEFUSE,
    EVENT_APOCALYPSE_MAGRUDER_WHAT_IS_THIS,
    EVENT_APOCALYPSE_MAGRUDER_WIRES,
    EVENT_APOCALYPSE_MAGRUDER_RUN,
    EVENT_APOCALYPSE_GAVINS_NAZE_BLOWS,
    EVENT_APOCALYPSE_NEXT_NUKE_BLOWS,
    EVENT_APOCALYPSE_TO_THE_HEADLAND,
    EVENT_APOCALYPSE_TO_CORRAHNS_DAGGER,
    EVENT_APOCALYPSE_TO_SOFERAS_NAZE,
    EVENT_APOCALYPSE_END
};

// How far the pocket-nukes are seen from (ours, MoP's 400 yd). MoP added it when its last stop was 105 yd from the nuke, past the
// continents' visibility range (90 yd); the stops are now 25-62 yd from their nukes, so it is insurance: the nukes show while the
// camera approaches, and a blast is not lost if a stop ends up farther away
float const PocketNukeVisibilityDistance = 400.0f;

// 48545 - High Warlord Cromush
// Accepting March of the Stormpike or Stormpike Apocalypse starts its scene (Summon Tarren Mill Camera, Summon Stormpike
// Apocalypse, cast on the player); talking to him with the quest still open and no camera plays it again. His AI stays Legion's
// (SmartAI, without the row that completed the quest on accept).
class npc_hillsbrad_high_warlord_cromush : public CreatureScript
{
public:
    npc_hillsbrad_high_warlord_cromush() : CreatureScript("npc_hillsbrad_high_warlord_cromush") { }

    bool OnQuestAccept(Player* player, Creature* /*creature*/, Quest const* quest) override
    {
        if (quest->GetQuestId() == QUEST_MARCH_OF_THE_STORMPIKE)
            StartScene(player, QUEST_MARCH_OF_THE_STORMPIKE, NPC_TARREN_MILL_CAMERA, SPELL_SUMMON_TARREN_MILL_CAMERA);
        else if (quest->GetQuestId() == QUEST_STORMPIKE_APOCALYPSE)
            StartScene(player, QUEST_STORMPIKE_APOCALYPSE, NPC_STORMPIKE_APOCALYPSE_CAMERA, SPELL_SUMMON_STORMPIKE_APOCALYPSE);
        return false;
    }

    bool OnGossipHello(Player* player, Creature* /*creature*/) override
    {
        return ReplayScene(player, QUEST_MARCH_OF_THE_STORMPIKE, NPC_TARREN_MILL_CAMERA, SPELL_SUMMON_TARREN_MILL_CAMERA)
            || ReplayScene(player, QUEST_STORMPIKE_APOCALYPSE, NPC_STORMPIKE_APOCALYPSE_CAMERA, SPELL_SUMMON_STORMPIKE_APOCALYPSE);
    }
};

// 48696 - Tarren Mill Camera
// Summoned on the player with phase 355 (Tarren Mill Camera). It flies from Tarren Mill over the four fingers of Hillsbrad in
// the order of the narration, stopping at each while the two lines on it show, rises over Gavin's Naze for the last line, and
// Cancel Cinematic puts the player back in front of Cromush and completes the quest. The path is ours: each leg is one curve
// (FlyCurve), 17 yd or more above the ground and the buildings once the camera is off the first rise (checked on MoP against the
// extracted maps and vmaps of the same terrain). Where the camera looks is not the vehicle's facing: Vehicle 1343 has four seats,
// one per finger, and each seat's CameraMode ("March of the Stormpike 01-04") holds the view on a fixed point in the world, at
// its finger. The rider changes seat as each leg starts (asynchronous in Legion: ChangeRiderSeat bridges the gap).
struct npc_hillsbrad_tarren_mill_camera : public npc_hillsbrad_scene_camera
{
    npc_hillsbrad_tarren_mill_camera(Creature* creature) : npc_hillsbrad_scene_camera(creature, QUEST_MARCH_OF_THE_STORMPIKE,
        SPELL_CANCEL_CINEMATIC_MARCH, 3.5f), _line(TALK_MARCH_FIRST), _stop(0)
    {
        _liftHeight = 7.0f;
    }

    void Start(Player* player) override
    {
        FlyOn(player);
    }

    void SceneEvent(uint32 eventId, Player* player) override
    {
        switch (eventId)
        {
            case EVENT_MARCH_SECOND_LINE:
                SceneTalk(me, _line++);
                _events.ScheduleEvent(EVENT_MARCH_FLY_ON, 5s);
                break;
            case EVENT_MARCH_FLY_ON:
                FlyOn(player);
                break;
            case EVENT_MARCH_END:
                Finish();
                break;
            default:
                break;
        }
    }

    void Arrived(uint32 pointId, Player* /*player*/) override
    {
        switch (pointId)
        {
            case POINT_MARCH_SOFERAS_NAZE:
            case POINT_MARCH_CORRAHNS_DAGGER:
            case POINT_MARCH_THE_HEADLAND:
            case POINT_MARCH_GAVINS_NAZE:
                break;
            case POINT_MARCH_GRASP:
                // "Together the fingers represent the grasp of Stormpike closing upon us."
                SceneTalk(me, _line++);
                _events.ScheduleEvent(EVENT_MARCH_END, 6s);
                return;
            default:
                return;
        }

        // The finger's name, then what the Stormpike do there
        SceneTalk(me, _line++);
        _events.ScheduleEvent(EVENT_MARCH_SECOND_LINE, 5s);
    }

private:
    void FlyOn(Player* player)
    {
        switch (++_stop)
        {
            case POINT_MARCH_SOFERAS_NAZE:
                FlyCurve(POINT_MARCH_SOFERAS_NAZE, { { -5.0f, -895.0f, 95.0f }, { 100.0f, -860.0f, 160.0f }, { 175.0f, -865.0f, 185.0f } }, 6.0f);
                break;
            case POINT_MARCH_CORRAHNS_DAGGER:
                ChangeRiderSeat(player, SEAT_MARCH_CORRAHNS_DAGGER);
                FlyCurve(POINT_MARCH_CORRAHNS_DAGGER, { { 60.0f, -720.0f, 200.0f }, { -5.0f, -570.0f, 178.0f } }, 6.0f);
                break;
            case POINT_MARCH_THE_HEADLAND:
                ChangeRiderSeat(player, SEAT_MARCH_THE_HEADLAND);
                FlyCurve(POINT_MARCH_THE_HEADLAND, { { -40.0f, -470.0f, 205.0f }, { -60.0f, -370.0f, 195.0f }, { -100.0f, -300.0f, 180.0f } }, 6.0f);
                break;
            case POINT_MARCH_GAVINS_NAZE:
                ChangeRiderSeat(player, SEAT_MARCH_GAVINS_NAZE);
                FlyCurve(POINT_MARCH_GAVINS_NAZE, { { -70.0f, -215.0f, 195.0f }, { -58.0f, -135.0f, 172.0f } }, 6.0f);
                break;
            case POINT_MARCH_GRASP:
                // Stays in Gavin's Naze's seat: backs off and rises, still looking at the finger
                FlyCurve(POINT_MARCH_GRASP, { { -45.0f, -235.0f, 230.0f } }, 6.0f);
                break;
            default:
                Finish();
                break;
        }
    }

    uint8 _line;
    uint8 _stop;
};

// Where the player set the pocket-nukes in Breaking the Hand: the four credit bunnies (and Four Fingers Spell Focus objects)
Position const SoferasNazeNukePos       = { 235.465f, -850.531f, 146.945f, 0.0f };
Position const CorrahnsDaggerNukePos    = { -26.2726f, -550.632f, 151.308f, 0.0f };
Position const TheHeadlandNukePos       = { -104.951f, -287.163f, 143.865f, 0.0f };
Position const GavinsNazeNukePos        = { -104.993f, -69.8663f, 147.112f, 0.0f };

// Cromush's yell once the player is back in Tarren Mill and in front of him (RunReturnHook waits for the teleport), as on MoP and
// the wiki. He is a world NPC: a plain yell would reach every player around, so it is sent to the returning player alone
// (TalkToPlayer of a yell row). Not for a player who abandoned the quest during the scene (the hook runs anyway).
static void CromushHillsbradIsOurs(Player* player)
{
    if (player->GetQuestStatus(QUEST_STORMPIKE_APOCALYPSE) != QUEST_STATUS_COMPLETE)
        return;

    if (Creature* cromush = player->FindNearestCreature(NPC_HIGH_WARLORD_CROMUSH, 30.0f))
        TalkToPlayer(cromush, TALK_CROMUSH_HILLSBRAD_IS_OURS, player);
}

// 49152 - Stormpike Apocalypse Camera
// Summoned on the player with phase 364 (Stormpike Apocalypse Camera). The actors are those of the 5.4.8 summon spells, done
// directly: Magruder (Summon Magruder) and Lieutenant Jan Lagrave (Summon Pixin) at the pocket-nuke on Gavin's Naze (Summon
// Goblin Pocket Nuke), and one pocket-nuke on each of the other fingers. The camera flies to Gavin's Naze, where Lagrave asks
// Magruder to defuse the nuke and Magruder runs; the nuke goes off (Global Thermonuclear War), and the camera pulls back over
// the Headland, Corrahn's Dagger and Sofera's Naze, stopping at each to watch its nuke go off. Cancel Cinematic puts the player back
// in front of Cromush and completes the quest, and Cromush tells the player "LOK'TAR! HILLSBRAD IS OURS!". The path is ours: each
// leg is one curve (FlyCurve), 19 yd or more above the ground once off the first rise, arriving at most 73 yd from the nuke
// (checked on MoP against the extracted maps and vmaps). Where the camera looks is not the vehicle's facing: Vehicle 1379 has four
// seats, one per finger, and each seat's CameraMode ("Stormpike Apocalypse Camera 01-04") holds the view on a fixed point within a
// few yards of that finger's nuke. The rider changes seat as each leg starts.
struct npc_hillsbrad_stormpike_apocalypse_camera : public npc_hillsbrad_scene_camera
{
    npc_hillsbrad_stormpike_apocalypse_camera(Creature* creature) : npc_hillsbrad_scene_camera(creature, QUEST_STORMPIKE_APOCALYPSE,
        SPELL_CANCEL_CINEMATIC_APOCALYPSE, 5.0f)
    {
        _liftHeight = 7.0f;
        _returnHook = &CromushHillsbradIsOurs;
    }

    void Start(Player* /*player*/) override
    {
        _nukeGUIDs[0] = SummonNuke(NPC_GOBLIN_POCKET_NUKE_GAVINS_NAZE, GavinsNazeNukePos);
        _nukeGUIDs[1] = SummonNuke(NPC_GOBLIN_POCKET_NUKE_THE_HEADLAND, TheHeadlandNukePos);
        _nukeGUIDs[2] = SummonNuke(NPC_GOBLIN_POCKET_NUKE_CORRAHNS_DAGGER, CorrahnsDaggerNukePos);
        _nukeGUIDs[3] = SummonNuke(NPC_GOBLIN_POCKET_NUKE_SOFERAS_NAZE, SoferasNazeNukePos);

        // Bent over the nuke, on the platform where it stands (ours)
        if (Creature* magruder = SummonActor(NPC_MAGRUDER, { -102.0f, -72.5f, 147.0f, 0.0f }))
        {
            magruder->SetFacingTo(magruder->GetAngle(&GavinsNazeNukePos));
            _magruderGUID = magruder->GetGUID();
        }
        if (Creature* lagrave = SummonActor(NPC_LIEUTENANT_JAN_LAGRAVE, { -107.5f, -72.5f, 147.0f, 0.0f }))
        {
            lagrave->SetFacingTo(lagrave->GetAngle(&GavinsNazeNukePos));
            _lagraveGUID = lagrave->GetGUID();
        }

        _events.ScheduleEvent(EVENT_APOCALYPSE_FLY, 1s);
    }

    void SceneEvent(uint32 eventId, Player* player) override
    {
        Creature* magruder = GetActor(_magruderGUID);
        Creature* lagrave = GetActor(_lagraveGUID);

        switch (eventId)
        {
            case EVENT_APOCALYPSE_FLY:
                FlyCurve(POINT_APOCALYPSE_GAVINS_NAZE,
                {
                    { -5.0f, -890.0f, 100.0f },
                    { -60.0f, -600.0f, 200.0f },
                    { -100.0f, -330.0f, 195.0f },
                    { -95.0f, -140.0f, 175.0f },
                    { -93.0f, -92.0f, 158.0f }
                }, 6.0f);
                break;
            case EVENT_APOCALYPSE_LAGRAVE_DEFUSE:
                if (lagrave)
                    SceneTalk(lagrave, TALK_LAGRAVE_DEFUSE);
                _events.ScheduleEvent(EVENT_APOCALYPSE_MAGRUDER_WHAT_IS_THIS, 4s);
                break;
            case EVENT_APOCALYPSE_MAGRUDER_WHAT_IS_THIS:
                if (magruder)
                    SceneTalk(magruder, TALK_MAGRUDER_WHAT_IS_THIS);
                _events.ScheduleEvent(EVENT_APOCALYPSE_MAGRUDER_WIRES, 4s);
                break;
            case EVENT_APOCALYPSE_MAGRUDER_WIRES:
                if (magruder)
                    SceneTalk(magruder, TALK_MAGRUDER_WIRES);
                _events.ScheduleEvent(EVENT_APOCALYPSE_MAGRUDER_RUN, 6s);
                break;
            case EVENT_APOCALYPSE_MAGRUDER_RUN:
                if (magruder)
                {
                    SceneTalk(magruder, TALK_MAGRUDER_RUN);
                    magruder->SetWalk(false);
                    magruder->GetMotionMaster()->MovePoint(0, -95.0f, -45.0f, 142.0f);
                }
                if (lagrave)
                {
                    lagrave->SetWalk(false);
                    lagrave->GetMotionMaster()->MovePoint(0, -110.0f, -45.0f, 145.0f);
                }
                _events.ScheduleEvent(EVENT_APOCALYPSE_GAVINS_NAZE_BLOWS, 2s);
                break;
            case EVENT_APOCALYPSE_GAVINS_NAZE_BLOWS:
                Detonate(0);
                _events.ScheduleEvent(EVENT_APOCALYPSE_TO_THE_HEADLAND, 3s);
                break;
            case EVENT_APOCALYPSE_NEXT_NUKE_BLOWS:
                // Arrived a moment ago, looking at it: it goes off, and the camera stays to watch
                Detonate(_nextNuke);
                if (_nextNuke == 1)
                    _events.ScheduleEvent(EVENT_APOCALYPSE_TO_CORRAHNS_DAGGER, 2500ms);
                else if (_nextNuke == 2)
                    _events.ScheduleEvent(EVENT_APOCALYPSE_TO_SOFERAS_NAZE, 2500ms);
                else
                    _events.ScheduleEvent(EVENT_APOCALYPSE_END, 5s);
                break;
            case EVENT_APOCALYPSE_TO_THE_HEADLAND:
                ChangeRiderSeat(player, SEAT_APOCALYPSE_THE_HEADLAND);
                FlyCurve(POINT_APOCALYPSE_THE_HEADLAND, { { -65.0f, -100.0f, 175.0f }, { -62.0f, -170.0f, 205.0f }, { -78.0f, -190.0f, 205.0f }, { -92.0f, -235.0f, 190.0f } }, 6.0f);
                break;
            case EVENT_APOCALYPSE_TO_CORRAHNS_DAGGER:
                ChangeRiderSeat(player, SEAT_APOCALYPSE_CORRAHNS_DAGGER);
                FlyCurve(POINT_APOCALYPSE_CORRAHNS_DAGGER, { { -100.0f, -300.0f, 205.0f }, { -70.0f, -400.0f, 215.0f }, { -50.0f, -440.0f, 205.0f }, { -38.0f, -490.0f, 190.0f } }, 6.0f);
                break;
            case EVENT_APOCALYPSE_TO_SOFERAS_NAZE:
                ChangeRiderSeat(player, SEAT_APOCALYPSE_SOFERAS_NAZE);
                FlyCurve(POINT_APOCALYPSE_SOFERAS_NAZE, { { -5.0f, -560.0f, 215.0f }, { 50.0f, -680.0f, 235.0f }, { 95.0f, -800.0f, 235.0f }, { 125.0f, -880.0f, 205.0f }, { 175.0f, -865.0f, 185.0f } }, 6.0f);
                break;
            case EVENT_APOCALYPSE_END:
                Finish();
                break;
            default:
                break;
        }
    }

    void Arrived(uint32 pointId, Player* /*player*/) override
    {
        switch (pointId)
        {
            case POINT_APOCALYPSE_GAVINS_NAZE:
                FaceTo(GavinsNazeNukePos.GetPositionX(), GavinsNazeNukePos.GetPositionY());
                _events.ScheduleEvent(EVENT_APOCALYPSE_LAGRAVE_DEFUSE, 1s);
                break;
            case POINT_APOCALYPSE_THE_HEADLAND:
                FaceTo(TheHeadlandNukePos.GetPositionX(), TheHeadlandNukePos.GetPositionY());
                _nextNuke = 1;
                _events.ScheduleEvent(EVENT_APOCALYPSE_NEXT_NUKE_BLOWS, 1500ms);
                break;
            case POINT_APOCALYPSE_CORRAHNS_DAGGER:
                FaceTo(CorrahnsDaggerNukePos.GetPositionX(), CorrahnsDaggerNukePos.GetPositionY());
                _nextNuke = 2;
                _events.ScheduleEvent(EVENT_APOCALYPSE_NEXT_NUKE_BLOWS, 1500ms);
                break;
            case POINT_APOCALYPSE_SOFERAS_NAZE:
                FaceTo(SoferasNazeNukePos.GetPositionX(), SoferasNazeNukePos.GetPositionY());
                _nextNuke = 3;
                _events.ScheduleEvent(EVENT_APOCALYPSE_NEXT_NUKE_BLOWS, 1500ms);
                break;
            default:
                break;
        }
    }

private:
    // A nuke seen from far away: Legion reads the override in WorldObject::GetSightRange (the player's check) and sends the nuke's
    // spell to viewers past the visited grid (SendMessageBeyondGrid); the nuke's own visibility update reaches that far only for an
    // active object (WorldObject::GetVisibilityRange), as creature_template.VisibilityDistance does it (Creature.cpp)
    ObjectGuid SummonNuke(uint32 entry, Position const& pos)
    {
        Creature* nuke = SummonActor(entry, pos);
        if (!nuke)
            return ObjectGuid::Empty;

        nuke->SetVisibilityDistanceOverride(PocketNukeVisibilityDistance);
        nuke->setActive(true);
        return nuke->GetGUID();
    }

    // Global Thermonuclear War: its conditions keep it on the nukes and the two engineers
    void Detonate(uint8 index)
    {
        if (Creature* nuke = GetActor(_nukeGUIDs[index]))
            nuke->CastSpell(nuke, SPELL_GLOBAL_THERMONUCLEAR_WAR, true);
    }

    ObjectGuid _nukeGUIDs[4];
    uint8 _nextNuke = 0;
    ObjectGuid _magruderGUID;
    ObjectGuid _lagraveGUID;
};

// 91617 - Global Thermonuclear War
// An area spell of 15000 damage and a knockback over 99 yd that ignores line of sight. Its conditions keep it on the scene's nukes
// and engineers, but every player's scene has its own personal ones on the same spots, and Legion's area target check returns the
// condition result without asking whether the target belongs to the caster's viewer (WorldObjectSpellTargetCheck, Spell.cpp
// ~10764): a second player's Stormpike Apocalypse within the same minute would have its nukes and engineers blown up by the
// first player's blasts. A blast hits only the actors of its own camera (summoned by the same camera as the nuke). Ours, as
// MoP's target check skipped other players' private actors.
class spell_hillsbrad_global_thermonuclear_war : public SpellScript
{
    PrepareSpellScript(spell_hillsbrad_global_thermonuclear_war);

    void FilterTargets(std::list<WorldObject*>& targets)
    {
        TempSummon const* nuke = GetCaster() ? GetCaster()->ToTempSummon() : nullptr;
        ObjectGuid const camera = nuke ? nuke->GetSummonerGUID() : ObjectGuid::Empty;
        targets.remove_if([camera](WorldObject* target)
        {
            Creature const* creature = target->ToCreature();
            TempSummon const* actor = creature ? creature->ToTempSummon() : nullptr;
            return camera.IsEmpty() || !actor || actor->GetSummonerGUID() != camera;
        });
    }

    void Register() override
    {
        OnObjectAreaTargetSelect += SpellObjectAreaTargetSelectFn(spell_hillsbrad_global_thermonuclear_war::FilterTargets, EFFECT_0, TARGET_UNIT_SRC_AREA_ENTRY);
        OnObjectAreaTargetSelect += SpellObjectAreaTargetSelectFn(spell_hillsbrad_global_thermonuclear_war::FilterTargets, EFFECT_1, TARGET_UNIT_SRC_AREA_ENTRY);
    }
};

void AddSC_hillsbrad_stormpike()
{
    new npc_hillsbrad_voggah_deathgrip();
    RegisterCreatureAI(npc_hillsbrad_aid_of_the_frostwolf_camera);
    RegisterCreatureAI(npc_hillsbrad_drekthar_wheelchair);
    RegisterCreatureAI(npc_hillsbrad_cloned_image);
    new npc_hillsbrad_high_warlord_cromush();
    RegisterCreatureAI(npc_hillsbrad_tarren_mill_camera);
    RegisterCreatureAI(npc_hillsbrad_stormpike_apocalypse_camera);
    RegisterSpellScript(spell_hillsbrad_global_thermonuclear_war);
}
