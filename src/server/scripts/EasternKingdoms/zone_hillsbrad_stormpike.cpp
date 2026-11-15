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

void AddSC_hillsbrad_stormpike()
{
    new npc_hillsbrad_voggah_deathgrip();
    RegisterCreatureAI(npc_hillsbrad_aid_of_the_frostwolf_camera);
    RegisterCreatureAI(npc_hillsbrad_drekthar_wheelchair);
    RegisterCreatureAI(npc_hillsbrad_cloned_image);
}
