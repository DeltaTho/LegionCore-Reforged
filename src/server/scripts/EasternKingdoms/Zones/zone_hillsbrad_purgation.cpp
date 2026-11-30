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

// Hillsbrad Foothills: Ruins of Southshore and Purgation Isle (Studies in Lethality, Orkus and Kasha, Stormpike Rendezvous).
//  - Studies in Lethality (28324): the Blight Slimes' anger meter.
//  - *Gurgle* HELP! *Gurgle* (28345): Kingslayer Orkus drowning in the shallows, talked ashore; Kasha collapses on the beach.
//  - Stormpike Rendezvous (28348): the Orkus Camera scene, on the shared scene camera (zone_hillsbrad_scene.h).
//  - The Road to Purgation (28375): Kasha flies the player and Orkus to Purgation Isle.
//  - They Will Never Expect This... (28397): on the isle Orkus goes with the player as a guardian, fights beside them and chats.
//  - Heroes of the Horde! (28400): the event Orkus gives the quest, leads the player up the hill, kills the Stormpike Battle
//    Master and holds off Vanndar, Balinda and Ivar Bloodfang while the player takes the Alliance Battle Plans; Kasha carries
//    the player and the dying Orkus to Tarren Mill, where High Warlord Cromush receives them.
// Sourced: the spells, their summon properties and vehicle seats (7.3.5 DB2, the same as 5.4.8), every line (broadcast_text),
// the course of the events (warcraft.wiki.gg, Wowhead comments). Ours (as on MoP, where the user played them): the flight
// paths, heights, speeds, the actors' spots and every timing; nothing of it was sniffed.

#include "ScriptMgr.h"
#include "ScriptedCreature.h"
#include "ScriptedGossip.h"
#include "SmartAI.h"
#include "Player.h"
#include "SpellScript.h"
#include "SpellAuras.h"
#include "SpellAuraEffects.h"
#include "SpellMgr.h"
#include "TemporarySummon.h"
#include "Vehicle.h"
#include "CombatAI.h"
#include "TemporarySummon.h"
#include "ObjectAccessor.h"
#include "MoveSpline.h"
#include "CreatureTextMgr.h"
#include "QuestData.h"
#include "WorldSession.h"
#include "zone_hillsbrad_scene.h"

enum PurgationIsle
{
    QUEST_GURGLE_HELP                           = 28345,
    QUEST_STORMPIKE_RENDEZVOUS                  = 28348,
    QUEST_THE_ROAD_TO_PURGATION                 = 28375,
    QUEST_THEY_WILL_NEVER_EXPECT_THIS           = 28397,
    QUEST_HEROES_OF_THE_HORDE                   = 28400,

    NPC_KASHA_SOUTHSHORE                        = 48217,
    NPC_KASHA_ROAD_TO_PURGATION                 = 48467,
    NPC_ORKUS_PURGATION_ISLE                    = 48470,
    NPC_ORKUS_HEROES                            = 48503,
    NPC_KASHA_HEROES                            = 48504,
    NPC_PACKLEADER_IVAR_BLOODFANG               = 48485,
    NPC_CAPTAIN_BALINDA_STONEHEARTH             = 48507,
    NPC_VANNDAR_STORMPIKE                       = 48508,
    NPC_STORMPIKE_BATTLE_MASTER                 = 48515,
    NPC_HIGH_WARLORD_CROMUSH                    = 48545,

    ITEM_ALLIANCE_BATTLE_PLANS                  = 64307,

    SPELL_DROWNING                              = 89662,
    SPELL_DETECT_QUEST_INVIS_ZONE_4             = 90115,    // shows the landed Kasha on Purgation Isle (spell_area)
    SPELL_DETECT_QUEST_INVIS_ZONE_5             = 90116,    // shows the perched Kasha at Tarren Mill (spell_area)
    SPELL_RIDE_TO_PURGATION                     = 90122,
    SPELL_SUMMON_KASHA_ROAD_TO_PURGATION        = 90123,
    SPELL_SUMMON_KASHA_HEROES                   = 90278,
    SPELL_SUMMON_ORKUS_PURGATION_ISLE           = 90132,
    SPELL_COMMANDING_SHOUT                      = 82061,    // +2500 health to allies in 20 yards, 2 min

    // Kasha 48467 (Vehicle 1329) and 48504 (Vehicle 1332): seat 0 (9109 / 9114) can control the vehicle, seat 1 (9110 / 9115) is a
    // plain passenger seat the player can leave (CAN_ENTER_OR_EXIT). Orkus takes seat 0, the player seat 1.
    SEAT_ORKUS                                  = 0,
    SEAT_PLAYER                                 = 1,
    VEHICLE_CROMUSH_CARRIES_BODY                = 4557,     // Carry Oculeth (Set Vehicle Id 201195): seat 16231 holds a body in the arms

    GOSSIP_MENU_ORKUS_SOUTHSHORE                = 12430,
    GOSSIP_OPTION_ORKUS_SHALLOW_WATER           = 1,
    GOSSIP_MENU_ORKUS_HEROES                    = 12440,
    GOSSIP_OPTION_ORKUS_READY                   = 0,

    FACTION_ORGRIMMAR                           = 29,       // Orkus' faction at Southshore (48218), so the Stormpike fight him

    ACTION_ORKUS_CARRIED                        = 1,
    ACTION_HEROES_ABORT                         = 2,        // Orkus 48503 / Kasha 48504: end the player's event early
    ACTION_HEROES_DISMISS                       = 3,        // Orkus 48503: Controller II is gone (the player left the zone)
    ACTION_HEROES_DISCARD                       = 4,        // Orkus 48503: a stale second one of the player's, left behind
    ACTION_KASHA_STAND_DOWN                     = 5,        // Kasha 48467 / 48504: the player's watchdog sets the player down

    AREA_PURGATION_ISLE                         = 896,
};

enum PurgationTexts
{
    // Kingslayer Orkus 48218 (Ruins of Southshore)
    TALK_ORKUS_RESCUED                          = 0,        // 48601
    TALK_ORKUS_CALLS_KASHA                      = 1,        // 48602
    TALK_ORKUS_KASHA_NO                         = 2,        // 48603
    TALK_PLAYER_SHALLOW_WATER                   = 3,        // 48605, said by the player

    // Kingslayer Orkus 48470 (riding Kasha in The Road to Purgation)
    TALK_ORKUS_TO_PURGATION_ISLE                = 0,        // 48671
    TALK_ORKUS_FLEW_OFF                         = 1,        // 48675 (boss whisper)
    // Kingslayer Orkus 48470 (the player's companion on Purgation Isle)
    TALK_ORKUS_CHATTER                          = 2,        // 48698, 48702, 48705, 48706, 48708 .. 48719

    // Kingslayer Orkus 48503 (Heroes of the Horde!)
    TALK_ORKUS_GET_DOWN                         = 0,        // 48744
    TALK_ORKUS_MAP_TABLE                        = 1,        // 48747
    TALK_ORKUS_CAREFUL                          = 2,        // 48745
    TALK_ORKUS_PLAN_OF_MY_OWN                   = 3,        // 48752
    TALK_ORKUS_KILL_THE_GUARD                   = 4,        // 48753
    TALK_ORKUS_GET_THE_PLANS                    = 5,        // 48754
    TALK_ORKUS_DO_NOT_WORRY                     = 6,        // 48755
    TALK_ORKUS_LOKTAR                           = 7,        // 48764
    TALK_ORKUS_PLANS_AND_GO                     = 8,        // 48765
    TALK_ORKUS_KASHA_GET_OUT                    = 9,        // 48769
    TALK_ORKUS_FORGET_ABOUT_ME                  = 10,       // 48771
    TALK_ORKUS_CAME_BACK                        = 11,       // 48772
    TALK_ORKUS_ASK_OF_YOU                       = 12,       // 48773
    TALK_ORKUS_TAKE_CARE_OF_KASHA               = 13,       // 48779
    TALK_ORKUS_BEST_FRIEND                      = 14,       // 48778
    TALK_ORKUS_SOMEWHERE_SAFE                   = 15,       // 48774
    TALK_ORKUS_TELL_ME_WHEN_READY               = 16,       // 48757

    // Vanndar Stormpike 48508
    TALK_VANNDAR_LAST_LOKTAR                    = 0,        // 48788

    // High Warlord Cromush 48545 (groups from 20; 10 is his Stormpike Apocalypse yell)
    TALK_CROMUSH_WHAT_HAPPENED                  = 20,       // 48797 .. 48803
};

enum PurgationEvents
{
    // Kasha, The Road to Purgation
    EVENT_ROAD_WAIT_FOR_RIDER                   = 1,
    EVENT_ROAD_TAKE_OFF,
    EVENT_ROAD_LAND,
    EVENT_ROAD_ARRIVE,

    // Orkus, the player's companion on Purgation Isle
    EVENT_COMPANION_SHOUT                       = 5,

    // Kasha, The Road to Purgation: the flight did not end in time
    EVENT_ROAD_OVERDUE                          = 6,

    // Orkus, Heroes of the Horde!
    EVENT_HEROES_WALK                           = 10,
    EVENT_HEROES_WALK_TIMEOUT,
    EVENT_HEROES_WAIT_FOR_PLAYER,
    EVENT_HEROES_TALK,                          // .. EVENT_HEROES_TALK + 6
    EVENT_HEROES_CHARGE                         = 20,
    EVENT_HEROES_KILL_BATTLE_MASTER,
    EVENT_HEROES_CHECK_PLANS,
    EVENT_HEROES_CALL_KASHA,
    EVENT_HEROES_FOLLOW                         = 24,
    EVENT_HEROES_OFFER,
    EVENT_HEROES_SHOUT,

    // Kasha, Heroes of the Horde!
    EVENT_KASHA_APPROACH                        = 30,
    EVENT_KASHA_LAND_BY_PLAYER,
    EVENT_KASHA_PICK_UP_PLAYER,
    EVENT_KASHA_WAIT_FOR_RIDER,
    EVENT_KASHA_FETCH_ORKUS,
    EVENT_KASHA_GRAB_ORKUS,
    EVENT_KASHA_TAKE_OFF,
    EVENT_KASHA_LAND,
    EVENT_KASHA_ARRIVE,
    EVENT_KASHA_PERCH,
    EVENT_KASHA_PERCH_LAND,
    EVENT_KASHA_TAKE_BODY,                                  // 41: she takes Orkus' body from Cromush for the roof
    EVENT_KASHA_ORKUS_TALK                      = 42,       // .. + 4
    EVENT_KASHA_ORKUS_DIES                      = 48,
    EVENT_KASHA_CROMUSH_TALK                    = 50,       // .. + 6
    EVENT_KASHA_FINISH                          = 60,
    EVENT_KASHA_OVERDUE                         = 61,       // the flight to Tarren Mill did not end in time
    EVENT_KASHA_GOT_OFF                         = 62,       // the player got off on the way: set down, or gone elsewhere

    // Orkus 48218, the rescue at Southshore
    EVENT_RESCUE_RESCUED                        = 70,
    EVENT_RESCUE_RUN_ASHORE,
    EVENT_RESCUE_CALL_KASHA,
    EVENT_RESCUE_SUMMON_KASHA,
    EVENT_RESCUE_KASHA_LANDING,
    EVENT_RESCUE_CREDIT,
    EVENT_RESCUE_STAND_UP,
    EVENT_RESCUE_BACK_INTO_WATER,
    EVENT_RESCUE_WATCHDOG,
};

enum PurgationPoints
{
    POINT_ROAD_FLIGHT                           = 1,
    POINT_ROAD_LANDING,
    POINT_HEROES_HIDING,
    POINT_KASHA_ABOVE_PLAYER,
    POINT_KASHA_BY_PLAYER,
    POINT_KASHA_ABOVE_ORKUS,
    POINT_KASHA_FLIGHT,
    POINT_KASHA_TARREN_MILL,
    POINT_KASHA_PERCH_APPROACH,
    POINT_KASHA_PERCH,
    POINT_ROAD_RISE,
    POINT_RESCUE_ASHORE,
    POINT_RESCUE_WATER,
    POINT_RESCUE_KASHA_LANDING,
};

// A creature of the player's own event (summoned by the player: a personal summon, or the player's guardian), alive, not on
// its way out, and in reach. Lookups from the player's side find only the player's own: group members see each other's.
static Creature* FindPrivateCreatureOf(Player* player, uint32 entry, float range)
{
    std::list<Creature*> creatures;
    player->GetCreatureListWithEntryInGrid(creatures, entry, range);
    for (Creature* creature : creatures)
        if (creature->IsAlive() && !creature->IsDespawn() && creature->isSummon()
            && creature->ToTempSummon()->GetSummonerGUID() == player->GetGUID())
            return creature;
    return nullptr;
}

static float GroundZ(WorldObject* object, float x, float y, float z)
{
    float ground = object->GetMap()->GetHeight(object->GetPhases(), x, y, z + 10.0f);
    return ground > INVALID_HEIGHT ? ground : z;
}

static void FlySmooth(Creature* creature, uint32 pointId, std::vector<Position> const& points)
{
    std::vector<G3D::Vector3> path;
    path.reserve(points.size());
    for (Position const& point : points)
        path.emplace_back(point.GetPositionX(), point.GetPositionY(), point.GetPositionZ());

    creature->GetMotionMaster()->Clear();
    creature->GetMotionMaster()->MoveSmoothFlyPath(pointId, path.data(), path.size());
}

// What a Kasha whose flight did not end was doing: whether her AI still runs (Creature::Update runs it only when enabled and not
// evading), her motion and her spline
static void LogKashaOverdue(char const* script, Creature* kasha, Player* player)
{
    TC_LOG_ERROR("scripts", "%s: the flight of %s did not land, setting them down (motion %u, spline finalized %u, evading %u, AI enabled %u)",
        script, player->GetName(), uint32(kasha->GetMotionMaster()->GetCurrentMovementGeneratorType()),
        uint32(kasha->movespline->Finalized()), uint32(kasha->IsInEvadeMode()), uint32(kasha->IsAIEnabled));
}

/*######
## A player who logs out on Kasha in the air
######*/

// A player who logs out (or whose client crashes) while Kasha carries them is saved where she was (WorldSession::LogoutPlayer
// saves before the vehicle exit), up to 130 yd above the foothills, and would fall to their death on logging in. Ours (MoP's open
// lead): such a player is set down where the flight can be had again, the quest still open: The Road to Purgation in front of
// Orkus at Southshore (his option calls Kasha again), Heroes of the Horde! on the Purgation Isle beach (the event Orkus comes, and
// with the plans in the bags he calls Kasha at once). The scene base's set-down memory does it (RememberSetDown, applied at login
// by player_hillsbrad_scene_logout before the player is placed on the map): the player is remembered once seated on Kasha and
// while held in the air, and forgotten once set down, dead or gone elsewhere; a logout keeps the entry (the scripts leave a player
// who is logging out alone).
Position const RoadToPurgationRetryPos      = { -927.2f, -583.9f, 1.9f, 3.534f };      // in front of Orkus at Southshore (250828)
Position const HeroesRetryPos               = { -1231.5f, 420.5f, 3.3f, 1.73f };       // the Purgation Isle beach, by the landed Kasha

static void RememberKashaSetDown(Player* player, uint32 questId, Position const& retry)
{
    RememberSetDown(player, questId, WorldLocation(0, retry));
}

// Forgets a player who is still in the world and not logging out (a logging-out player keeps the entry for the login)
static void ForgetKashaSetDown(Player* player)
{
    if (player && player->IsInWorld() && !player->GetSession()->PlayerLogout())
        ForgetSetDown(player);
}

/*######
## Kasha's set-downs
######*/

// Gives a player held in the air at the end of a Kasha flight their gravity back (RestoreGravity: the enable is sent even when
// the server's flag is already gone, Unit.cpp:25090), and lifts the Road to Purgation rider's hiding if it is still on. Ride to
// Purgation 90122 hides its rider server-side (spell_hillsbrad_scene_camera_ride) until the aura goes, which getting off does; it
// is taken off here again, and a hiding left without it is lifted (not a GM's own invisibility). Called more than once; never
// for a player who has since boarded a vehicle, taken a flight path or flies (RestoreGravity checks that).
static void RestoreAfterKashaFlight(Player* player)
{
    if (!player->IsInWorld() || player->GetVehicle() || player->isInFlight())
        return;

    player->RemoveAurasDueToSpell(SPELL_RIDE_TO_PURGATION);
    player->RemoveAurasDueToSpell(VEHICLE_SPELL_PARACHUTE);
    if (!player->IsVisible() && player->isGMVisible())
        player->SetVisible(true);

    RestoreGravity(player);
}

// Sets a player down at the end of a Kasha flight, in the scene cameras' order (npc_hillsbrad_scene_camera::Finish). A player
// still seated gets off (at `dest` when Kasha has landed there) and is then held in the air (HoldInAir; no root: a root, like a
// teleport in the same tick, stops the exit's spline and leaves the client in the seat's view). A player who already got off
// (from the vehicle's PassengerBoarded, which runs inside Vehicle::RemovePassenger, before _ExitVehicle sends the unroot and the
// exit) is held from their next update. 300 ms later the player is teleported to `dest` and credited, unless they died or were
// teleported away meanwhile (only the place they are in by then tells), and the area auras are checked again; gravity comes back
// 100 ms after that and once more 1.5 s later (RestoreAfterKashaFlight), on every path. Without `credit` the caller credits.
// `hideAfterCredit`: an aura the credit's spell_area brings that must wait for the caller's own end (the perched Kasha's detection
// while the flying Kasha still settles on her spot).
static void SetDownFromKasha(Player* player, Unit* kasha, Position const& dest, uint32 questId, Position const& retry, bool credit = true,
    uint32 hideAfterCredit = 0)
{
    if (kasha && player->GetVehicleBase() == kasha)
    {
        player->ExitVehicle();
        HoldInAir(player);
    }
    else
        player->AddDelayedEvent(1, [player]()
        {
            if (player->IsInWorld() && player->IsAlive() && !player->GetVehicle())
                HoldInAir(player);
        });

    // A logout during the hold leaves the player saved in the air: set down where the flight can be had again
    RememberKashaSetDown(player, questId, retry);

    uint32 const heldMapId = player->GetMapId();
    Position const heldAt = player->GetPosition();
    player->AddDelayedEvent(300, [player, heldMapId, heldAt, dest, questId, credit, hideAfterCredit]()
    {
        // Whatever comes of the set-down, the hold always ends
        player->AddDelayedEvent(100, [player]() { RestoreAfterKashaFlight(player); });
        player->AddDelayedEvent(1500, [player]() { RestoreAfterKashaFlight(player); });

        if (!player->IsInWorld())
            return;

        ForgetKashaSetDown(player);

        if (!player->GetVehicle() && !player->IsBeingTeleported() && player->IsAlive() && player->GetMapId() == heldMapId
            && player->GetExactDist(&heldAt) < 30.0f)
        {
            if (player->GetExactDist(&dest) > 2.0f)
                player->NearTeleportTo(dest.GetPositionX(), dest.GetPositionY(), dest.GetPositionZ(), dest.GetOrientation());

            if (credit)
                CreditSceneQuest(player, questId);
            player->UpdateAreaDependentAuras(player->GetAreaId());
            if (hideAfterCredit)
                player->RemoveAurasDueToSpell(hideAfterCredit);
        }
    });
}

// The player's own check that a Kasha flight ended, in case Kasha's AI no longer runs (then neither her landing nor her own
// overdue timer would): if the player still sits on that Kasha well after the flight's duration, Kasha is told to stand down
// (or sent away, without an AI) and the player is set down at `dest` and credited. `extraAura` is an aura of the flight to take
// off with it.
static void WatchKashaFlight(Player* player, Creature* kasha, uint32 afterMs, Position const& dest, uint32 questId, Position const& retry,
    uint32 extraAura, char const* script, int32 standDownAction)
{
    ObjectGuid const kashaGUID = kasha->GetGUID();
    player->AddDelayedEvent(afterMs, [player, kashaGUID, dest, questId, retry, extraAura, script, standDownAction]()
    {
        if (!player->IsInWorld())
            return;

        Unit* base = player->GetVehicleBase();
        if (!base || base->GetGUID() != kashaGUID || !base->ToCreature())
            return;

        Creature* kasha = base->ToCreature();
        LogKashaOverdue(script, kasha, player);
        if (kasha->IsAIEnabled)
            kasha->AI()->DoAction(standDownAction);
        else
        {
            // Without her AI nobody else sends away her other riders (Orkus, a manual-despawn summon in Heroes of the Horde!)
            if (Vehicle* vehicle = kasha->GetVehicleKit())
                for (auto const& seat : vehicle->Seats)
                    if (Creature* rider = ObjectAccessor::GetCreature(*kasha, seat.second.Passenger.Guid))
                        rider->DespawnOrUnsummon();
            kasha->DespawnOrUnsummon(500);
        }

        if (extraAura)
            player->RemoveAurasDueToSpell(extraAura);
        SetDownFromKasha(player, kasha, dest, questId, retry);
    });
}

/*######
## *Gurgle* HELP! *Gurgle* (28345), Stormpike Rendezvous (28348): Kingslayer Orkus at the Ruins of Southshore
######*/

// The drowning Orkus (a spawn of his own, phase 186 while 28345 is not done) and his spots. Sourced: Wowhead's pin of 48218 in the
// water, the drowning visual 89662, the lines 48601-48606 and their order (warcraft.wiki.gg: the player explains he stands in
// shallow water, he regains his senses, runs ashore, calls Kasha, she flies in and collapses as she lands). Ours: every timing,
// Kasha's flight, his walk back into the water a minute later for the next player.
uint64 const SPAWN_DROWNING_ORKUS               = 146950200;
Position const OrkusWaterPos                    = { -924.1f, -571.5f, -0.86f, 4.32813f };
Position const OrkusAshorePos                   = { -930.003f, -584.923f, 2.13062f, 3.534f };   // the spot of the Orkus ashore (250828)
Position const RescueKashaSkyPos                = { -945.0f, -545.0f, 20.0f, 5.03f };
Position const RescueKashaLandingPos            = { -935.08f, -587.023f, 1.92238f, 0.780843f }; // the collapsed Kasha (250829)

// Stormpike Rendezvous: the camera (Summon Orkus Camera 89971 -> ride 89970 -> Orkus Camera 48395) and its end (Cancel Cinematic
// 89987: the teleport back to Orkus and the quest credit).
enum StormpikeRendezvous
{
    NPC_ORKUS_CAMERA                            = 48395,
    NPC_RENDEZVOUS_KASHA                        = 48396,
    NPC_RENDEZVOUS_ORKUS                        = 48397,
    NPC_RENDEZVOUS_VANNDAR                      = 48403,
    NPC_RENDEZVOUS_BALINDA                      = 48407,

    SPELL_SUMMON_ORKUS_CAMERA                   = 89971,
    SPELL_CANCEL_CINEMATIC_RENDEZVOUS           = 89987,
    SPELL_TELEPORT_VISUAL_ONLY                  = 51347,

    // Orkus Camera (the narration)
    TALK_RENDEZVOUS_FACILITIES                  = 0,    // 48624
    TALK_RENDEZVOUS_OUTHOUSE                    = 1,    // 48626
    // Kingslayer Orkus 48397
    TALK_RENDEZVOUS_ORKUS_SMELL                 = 0,    // 48625
    TALK_RENDEZVOUS_ORKUS_HELLSCREAM            = 1,    // 48627
    TALK_RENDEZVOUS_ORKUS_YOU_FACE              = 2,    // 48643
    TALK_RENDEZVOUS_ORKUS_KASHA                 = 3,    // 48644
    // Vanndar Stormpike 48403
    TALK_RENDEZVOUS_VANNDAR_WHERE               = 0,    // 48635
    TALK_RENDEZVOUS_VANNDAR_LOOK                = 1,    // 48641
    TALK_RENDEZVOUS_VANNDAR_ENOUGH              = 2,    // 48645
    TALK_RENDEZVOUS_VANNDAR_LEAVE               = 3,    // 48646
    // Captain Balinda Stonehearth 48407
    TALK_RENDEZVOUS_BALINDA_PURGATION           = 0,    // 48639
    TALK_RENDEZVOUS_BALINDA_SMELL               = 1,    // 48640
    TALK_RENDEZVOUS_BALINDA_AYE                 = 2,    // 48647

    POINT_RENDEZVOUS_KASHA_LANDED               = 1,
    POINT_RENDEZVOUS_KASHA_SEA                  = 2,

    EVENT_RENDEZVOUS_ORKUS_SMELL                = EVENT_SCENE_FIRST,
    EVENT_RENDEZVOUS_OUTHOUSE,
    EVENT_RENDEZVOUS_ORKUS_HELLSCREAM,
    EVENT_RENDEZVOUS_VANNDAR_WHERE,
    EVENT_RENDEZVOUS_BALINDA_PURGATION,
    EVENT_RENDEZVOUS_BALINDA_SMELL,
    EVENT_RENDEZVOUS_VANNDAR_LOOK,
    EVENT_RENDEZVOUS_ORKUS_JUMP_UP,
    EVENT_RENDEZVOUS_ORKUS_YOU_FACE,
    EVENT_RENDEZVOUS_ORKUS_ATTACKS,
    EVENT_RENDEZVOUS_FIGHT,
    EVENT_RENDEZVOUS_ORKUS_KASHA,
    EVENT_RENDEZVOUS_KASHA_LANDING,
    EVENT_RENDEZVOUS_VANNDAR_ENOUGH,
    EVENT_RENDEZVOUS_VANNDAR_LEAVE,
    EVENT_RENDEZVOUS_BALINDA_AYE,
    EVENT_RENDEZVOUS_TELEPORT_OUT,
    EVENT_RENDEZVOUS_END
};

// 48218 - Kingslayer Orkus (Ruins of Southshore)
// Both of his spawns run this AI, derived from SmartAI so that his entry's SmartAI rows keep running (the Road to Purgation option
// and his lines at the Kasha Will Fly Again turn-in, 2026_11_16_25/28).
// - The Orkus ashore (Legion's 250828, phase 187): accepting Stormpike Rendezvous starts the scene (Summon Orkus Camera, cast on the
//   player); talking to him with the quest still open plays it again (the CreatureScript's gossip hello below).
// - The drowning Orkus (146950200, phase 186): the rescue. The player who picks "Explain to Orkus that he is standing in shallow
//   water." says the line, he regains his senses, runs ashore and calls Kasha, who flies in from the sea and collapses where the
//   collapsed Kasha (250829, phase 200) lies; the player is credited 12 s after the call, which swaps the phases: the kneeling Orkus
//   and the collapsed Kasha take over in the same spots. Other players nearby who still see the drowning Orkus watch the same (his
//   lines are his own, said to everyone around as any NPC's); the option only closes their gossip while he is on his way, and
//   credits them at once while he stands ashore. A minute after the call he walks back into the water for the next player.
struct npc_hillsbrad_kingslayer_orkus_southshoreAI : public SmartAI
{
    explicit npc_hillsbrad_kingslayer_orkus_southshoreAI(Creature* creature) : SmartAI(creature) { }

    enum RescueState
    {
        RESCUE_IN_WATER,
        RESCUE_BUSY,        // on his way ashore, or back into the water
        RESCUE_ASHORE,
    };

    bool IsDrowningOrkus() const { return me->GetDBTableGUIDLow() == SPAWN_DROWNING_ORKUS; }

    void Reset() override
    {
        SmartAI::Reset();
        if (IsDrowningOrkus() && _state != RESCUE_BUSY && _state != RESCUE_ASHORE)
            _state = RESCUE_IN_WATER;
    }

    void JustRespawned() override
    {
        SmartAI::JustRespawned();
        _state = RESCUE_IN_WATER;
        _rescueEvents.Reset();
        _rescuerGUID.Clear();
        _kashaGUID.Clear();
    }

    void sQuestAccept(Player* player, Quest const* quest) override
    {
        SmartAI::sQuestAccept(player, quest);

        if (quest->GetQuestId() == QUEST_STORMPIKE_RENDEZVOUS)
            StartScene(player, QUEST_STORMPIKE_RENDEZVOUS, NPC_ORKUS_CAMERA, SPELL_SUMMON_ORKUS_CAMERA);
    }

    void sGossipSelect(Player* player, uint32 menuId, uint32 gossipListId) override
    {
        SmartAI::sGossipSelect(player, menuId, gossipListId);

        if (!IsDrowningOrkus() || menuId != GOSSIP_MENU_ORKUS_SOUTHSHORE || gossipListId != GOSSIP_OPTION_ORKUS_SHALLOW_WATER)
            return;

        player->PlayerTalkClass->SendCloseGossip();

        if (player->GetQuestStatus(QUEST_GURGLE_HELP) != QUEST_STATUS_INCOMPLETE)
            return;

        switch (_state)
        {
            case RESCUE_IN_WATER:
                StartRescue(player);
                break;
            case RESCUE_ASHORE:
                // Already on the beach, after another player's rescue: nothing left to show
                CreditSceneQuest(player, QUEST_GURGLE_HELP);
                break;
            default:
                break;
        }
    }

    void MovementInform(uint32 type, uint32 pointId) override
    {
        SmartAI::MovementInform(type, pointId);

        if (type != POINT_MOTION_TYPE || !IsDrowningOrkus())
            return;

        if (pointId == POINT_RESCUE_ASHORE && _state == RESCUE_BUSY)
        {
            _state = RESCUE_ASHORE;
            me->SetWalk(true);
            me->SetFacingTo(OrkusAshorePos.GetOrientation());
            _rescueEvents.ScheduleEvent(EVENT_RESCUE_CALL_KASHA, 1s);
        }
        else if (pointId == POINT_RESCUE_WATER)
        {
            me->SetFacingTo(OrkusWaterPos.GetOrientation());
            me->AddAura(SPELL_DROWNING, me);
            _state = RESCUE_IN_WATER;
            _rescueEvents.Reset();
        }
    }

    void UpdateAI(uint32 diff) override
    {
        SmartAI::UpdateAI(diff);

        if (!IsDrowningOrkus())
            return;

        _rescueEvents.Update(diff);
        while (uint32 eventId = _rescueEvents.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_RESCUE_RESCUED:
                    if (Player* player = ObjectAccessor::GetPlayer(*me, _rescuerGUID))
                        Talk(TALK_ORKUS_RESCUED, player->GetGUID());
                    else
                        Talk(TALK_ORKUS_RESCUED);
                    _rescueEvents.ScheduleEvent(EVENT_RESCUE_RUN_ASHORE, 2s);
                    break;
                case EVENT_RESCUE_RUN_ASHORE:
                    me->SetWalk(false);
                    me->GetMotionMaster()->Clear();
                    me->GetMotionMaster()->MovePoint(POINT_RESCUE_ASHORE, OrkusAshorePos);
                    break;
                case EVENT_RESCUE_CALL_KASHA:
                    Talk(TALK_ORKUS_CALLS_KASHA);
                    _rescueEvents.ScheduleEvent(EVENT_RESCUE_SUMMON_KASHA, 1s);
                    break;
                case EVENT_RESCUE_SUMMON_KASHA:
                    // Kasha comes out of the sky over the water. She inherits his phase (186), so only those who see him see her; her
                    // template's movement row (Ground 1, Flight 1) keeps her aloft while in the air and gives her gravity on the beach.
                    if (TempSummon* kasha = me->SummonCreature(NPC_KASHA_SOUTHSHORE, RescueKashaSkyPos, TEMPSUMMON_TIMED_DESPAWN, 75000))
                    {
                        _kashaGUID = kasha->GetGUID();
                        kasha->SetReactState(REACT_PASSIVE);
                        kasha->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);
                        kasha->SetDisableGravity(true);
                        kasha->SetWalk(false);
                        kasha->GetMotionMaster()->MovePoint(POINT_RESCUE_KASHA_LANDING, RescueKashaLandingPos, false);
                        _rescueEvents.ScheduleEvent(EVENT_RESCUE_KASHA_LANDING, 500ms);
                    }
                    _rescueEvents.ScheduleEvent(EVENT_RESCUE_CREDIT, 12s);
                    _rescueEvents.ScheduleEvent(EVENT_RESCUE_STAND_UP, 60s);
                    break;
                case EVENT_RESCUE_KASHA_LANDING:
                    if (Creature* kasha = ObjectAccessor::GetCreature(*me, _kashaGUID))
                    {
                        if (kasha->GetExactDist(&RescueKashaLandingPos) > 1.5f && !kasha->movespline->Finalized())
                        {
                            _rescueEvents.ScheduleEvent(EVENT_RESCUE_KASHA_LANDING, 500ms);
                            break;
                        }

                        // She lands and collapses (as the collapsed Kasha 250829 lies); he cries out and kneels by her
                        kasha->SetDisableGravity(false);
                        kasha->SetFacingTo(RescueKashaLandingPos.GetOrientation());
                        kasha->SetStandState(UNIT_STAND_STATE_DEAD);
                        Talk(TALK_ORKUS_KASHA_NO);
                        me->SetStandState(UNIT_STAND_STATE_KNEEL);
                    }
                    break;
                case EVENT_RESCUE_CREDIT:
                    if (Player* player = ObjectAccessor::GetPlayer(*me, _rescuerGUID))
                        if (player->IsInWorld() && player->IsAlive())
                            CreditSceneQuest(player, QUEST_GURGLE_HELP);
                    _rescuerGUID.Clear();
                    break;
                case EVENT_RESCUE_STAND_UP:
                    if (Creature* kasha = ObjectAccessor::GetCreature(*me, _kashaGUID))
                        kasha->DespawnOrUnsummon();
                    _kashaGUID.Clear();
                    me->SetStandState(UNIT_STAND_STATE_STAND);
                    _rescueEvents.ScheduleEvent(EVENT_RESCUE_BACK_INTO_WATER, 2s);
                    break;
                case EVENT_RESCUE_BACK_INTO_WATER:
                    _state = RESCUE_BUSY;
                    me->SetWalk(true);
                    me->GetMotionMaster()->Clear();
                    me->GetMotionMaster()->MovePoint(POINT_RESCUE_WATER, OrkusWaterPos);
                    break;
                case EVENT_RESCUE_WATCHDOG:
                    // The walk back never ended (a fight on the beach, a path that failed): he is in the water again all the same
                    if (_state != RESCUE_IN_WATER)
                    {
                        TC_LOG_DEBUG("scripts", "npc_hillsbrad_kingslayer_orkus_southshore: the rescue did not end, back into the water");
                        me->SetStandState(UNIT_STAND_STATE_STAND);
                        me->NearTeleportTo(OrkusWaterPos.GetPositionX(), OrkusWaterPos.GetPositionY(), OrkusWaterPos.GetPositionZ(),
                            OrkusWaterPos.GetOrientation());
                        me->AddAura(SPELL_DROWNING, me);
                        _state = RESCUE_IN_WATER;
                        _rescueEvents.Reset();
                    }
                    break;
                default:
                    break;
            }
        }
    }

private:
    void StartRescue(Player* player)
    {
        _state = RESCUE_BUSY;
        _rescuerGUID = player->GetGUID();
        _rescueEvents.Reset();

        // "Your feet are touching the ground, Orkus..." said by the player (as SmartAI's SIMPLE_TALK on a player does)
        sCreatureTextMgr->SendChat(me, TALK_PLAYER_SHALLOW_WATER, player->GetGUID(), CHAT_MSG_ADDON, LANG_ADDON, TEXT_RANGE_NORMAL, 0,
            TEAM_OTHER, false, player);

        me->RemoveAurasDueToSpell(SPELL_DROWNING);
        me->SetFacingToObject(player);
        _rescueEvents.ScheduleEvent(EVENT_RESCUE_RESCUED, 3s);
        _rescueEvents.ScheduleEvent(EVENT_RESCUE_WATCHDOG, 150s);
    }

    EventMap _rescueEvents;
    ObjectGuid _rescuerGUID;
    ObjectGuid _kashaGUID;
    RescueState _state = RESCUE_IN_WATER;
};

class npc_hillsbrad_kingslayer_orkus_southshore : public CreatureScript
{
public:
    npc_hillsbrad_kingslayer_orkus_southshore() : CreatureScript("npc_hillsbrad_kingslayer_orkus_southshore") { }

    // Legion's AI gossip hello cannot stop the menu (void, and it fires on the quest-giver hello too): the replay is decided here
    bool OnGossipHello(Player* player, Creature* /*creature*/) override
    {
        return ReplayScene(player, QUEST_STORMPIKE_RENDEZVOUS, NPC_ORKUS_CAMERA, SPELL_SUMMON_ORKUS_CAMERA);
    }

    CreatureAI* GetAI(Creature* creature) const override
    {
        return new npc_hillsbrad_kingslayer_orkus_southshoreAI(creature);
    }
};

// Orkus tells how he ended up in the water: on the docks of the Ruins of Southshore he overheard Vanndar Stormpike and Captain
// Balinda Stonehearth, who meet Ivar Bloodfang at Purgation Isle, fought them, called Kasha, and was thrown into the sea.
// Sourced: the spells (89971 Summon Orkus Camera, whose effect value names the ride 89970 Orkus Camera with phase 343 "Stormpike
// Rendezvous" and quest invisibility 4; 89987 Cancel Cinematic, teleport + QUEST_COMPLETE 28348), the camera's vehicle (1325),
// every line (broadcast_text 48624-48647), the order of the scene (warcraft.wiki.gg; a Wowhead comment quoting the lines in
// order) and that it is a skippable camera scene in which Kasha lands and fights (Wowhead comments, 2010). Orkus', Vanndar's and
// Balinda's spots and Orkus' two jumps are those of LoA's old SmartAI for the scene (source unknown; they fit the docks).
// Ours: the camera's spot, every timing, Kasha's flight and landing spot, where Vanndar throws Orkus (into the shallows off the
// docks), the dwarves leaving by teleport (the wiki says they teleport out; Teleport Visual Only is ours), that the actors are
// the player's private summons summoned from here rather than by their spells, and that the fight is played with attack
// animations: the actors never enter combat. Retail's actors were real hostile mobs (a comment: skipping the scene left a
// hostile Balinda on the shore).
Position const RendezvousOuthousePos        = { -890.572f, -574.041f, 7.29059f, 2.36f };
Position const RendezvousOuthouseTopPos     = { -891.764f, -571.821f, 8.60625f, 0.0f };
Position const RendezvousVanndarPos         = { -904.302f, -560.513f, 6.87974f, 2.25001f };
Position const RendezvousBalindaPos         = { -901.909f, -557.962f, 6.87974f, 2.25001f };
// Ours, all on the dock's surface or in the shallows off it: Orkus lands in front of Vanndar; Kasha comes out of the sky inland,
// out of the camera's view, and lands on the dock 3 yd from Balinda; Vanndar throws Orkus into the shallows, and Kasha flies
// after him. The kneeling Orkus (250828) and the collapsed Kasha (250829) stay in sight in the scene (phases 187 and 200: the
// scene's phase 343 is added to the player's, it takes none away), so the camera stands with them at its back and the throw goes
// away from them.
Position const RendezvousOrkusFightPos      = { -902.0f, -562.6f, 6.88f, 0.0f };
Position const RendezvousKashaSkyPos        = { -880.0f, -605.0f, 35.0f, 0.0f };
Position const RendezvousKashaLandPos       = { -899.6f, -556.2f, 6.88f, 0.0f };
Position const RendezvousOrkusSeaPos        = { -924.5f, -557.0f, -1.4f, 0.0f };
Position const RendezvousKashaSeaPos        = { -927.0f, -560.0f, 4.0f, 0.0f };

// 48395 - Orkus Camera
// Summoned on the player by Summon Orkus Camera (spell_target_position: 10 yd above the shore between Orkus and the docks), looking
// at the docks with Orkus and Kasha at its back. Cancel Cinematic puts the player back in front of Orkus and completes the quest.
struct npc_hillsbrad_orkus_camera : public npc_hillsbrad_scene_camera
{
    explicit npc_hillsbrad_orkus_camera(Creature* creature) :
        npc_hillsbrad_scene_camera(creature, QUEST_STORMPIKE_RENDEZVOUS, SPELL_CANCEL_CINEMATIC_RENDEZVOUS, 1.0f) { }

    void Start(Player* /*player*/) override
    {
        FaceTo(-897.0f, -566.0f);

        if (Creature* orkus = SummonActor(NPC_RENDEZVOUS_ORKUS, RendezvousOuthousePos))
            _orkusGUID = orkus->GetGUID();
        if (Creature* vanndar = SummonActor(NPC_RENDEZVOUS_VANNDAR, RendezvousVanndarPos))
            _vanndarGUID = vanndar->GetGUID();
        if (Creature* balinda = SummonActor(NPC_RENDEZVOUS_BALINDA, RendezvousBalindaPos))
            _balindaGUID = balinda->GetGUID();

        // "I had just finished making use of the facilities on the docks when..."
        SceneTalk(me, TALK_RENDEZVOUS_FACILITIES);
        _events.ScheduleEvent(EVENT_RENDEZVOUS_ORKUS_SMELL, 6s);
    }

    void SceneEvent(uint32 eventId, Player* /*player*/) override
    {
        Creature* orkus = GetActor(_orkusGUID);
        Creature* vanndar = GetActor(_vanndarGUID);
        Creature* balinda = GetActor(_balindaGUID);
        if (!orkus || !vanndar || !balinda)
        {
            Finish();
            return;
        }

        switch (eventId)
        {
            case EVENT_RENDEZVOUS_ORKUS_SMELL:
                SceneTalk(orkus, TALK_RENDEZVOUS_ORKUS_SMELL);
                _events.ScheduleEvent(EVENT_RENDEZVOUS_OUTHOUSE, 6s);
                break;
            case EVENT_RENDEZVOUS_OUTHOUSE:
                // "As I emerged from the outhouse, I saw them!"
                SceneTalk(me, TALK_RENDEZVOUS_OUTHOUSE);
                orkus->SetFacingToObject(vanndar);
                _events.ScheduleEvent(EVENT_RENDEZVOUS_ORKUS_HELLSCREAM, 6s);
                break;
            case EVENT_RENDEZVOUS_ORKUS_HELLSCREAM:
                SceneTalk(orkus, TALK_RENDEZVOUS_ORKUS_HELLSCREAM);
                _events.ScheduleEvent(EVENT_RENDEZVOUS_VANNDAR_WHERE, 3s);
                break;
            case EVENT_RENDEZVOUS_VANNDAR_WHERE:
                vanndar->SetFacingToObject(balinda);
                SceneTalk(vanndar, TALK_RENDEZVOUS_VANNDAR_WHERE);
                _events.ScheduleEvent(EVENT_RENDEZVOUS_BALINDA_PURGATION, 7s);
                break;
            case EVENT_RENDEZVOUS_BALINDA_PURGATION:
                balinda->SetFacingToObject(vanndar);
                SceneTalk(balinda, TALK_RENDEZVOUS_BALINDA_PURGATION);
                _events.ScheduleEvent(EVENT_RENDEZVOUS_BALINDA_SMELL, 6s);
                break;
            case EVENT_RENDEZVOUS_BALINDA_SMELL:
                balinda->SetFacingToObject(orkus);
                SceneTalk(balinda, TALK_RENDEZVOUS_BALINDA_SMELL);
                _events.ScheduleEvent(EVENT_RENDEZVOUS_VANNDAR_LOOK, 6s);
                break;
            case EVENT_RENDEZVOUS_VANNDAR_LOOK:
                vanndar->SetFacingToObject(orkus);
                SceneTalk(vanndar, TALK_RENDEZVOUS_VANNDAR_LOOK);
                _events.ScheduleEvent(EVENT_RENDEZVOUS_ORKUS_JUMP_UP, 3s);
                break;
            case EVENT_RENDEZVOUS_ORKUS_JUMP_UP:
                orkus->GetMotionMaster()->MoveJump(RendezvousOuthouseTopPos, 10.0f, 10.0f);
                _events.ScheduleEvent(EVENT_RENDEZVOUS_ORKUS_YOU_FACE, 2s);
                break;
            case EVENT_RENDEZVOUS_ORKUS_YOU_FACE:
                orkus->SetFacingToObject(vanndar);
                SceneTalk(orkus, TALK_RENDEZVOUS_ORKUS_YOU_FACE);
                _events.ScheduleEvent(EVENT_RENDEZVOUS_ORKUS_ATTACKS, 3s);
                break;
            case EVENT_RENDEZVOUS_ORKUS_ATTACKS:
                orkus->GetMotionMaster()->MoveJump(RendezvousOrkusFightPos, 15.0f, 15.0f);
                _events.ScheduleEvent(EVENT_RENDEZVOUS_FIGHT, 1500ms);
                _events.ScheduleEvent(EVENT_RENDEZVOUS_ORKUS_KASHA, 6s);
                break;
            case EVENT_RENDEZVOUS_FIGHT:
            {
                // The fight, played with attack animations only (see above)
                orkus->SetFacingToObject(vanndar);
                vanndar->SetFacingToObject(orkus);
                orkus->HandleEmoteCommand(urand(0, 1) ? EMOTE_ONESHOT_ATTACK1H : EMOTE_ONESHOT_ATTACK2HTIGHT);
                vanndar->HandleEmoteCommand(EMOTE_ONESHOT_ATTACK1H);
                Creature* kasha = _kashaLanded ? GetActor(_kashaGUID) : nullptr;
                if (kasha)
                {
                    kasha->SetFacingToObject(balinda);
                    balinda->SetFacingToObject(kasha);
                    kasha->HandleEmoteCommand(EMOTE_ONESHOT_ATTACK1H);
                    balinda->HandleEmoteCommand(EMOTE_ONESHOT_SPELL_CAST_OMNI);
                }
                else
                {
                    balinda->SetFacingToObject(orkus);
                    balinda->HandleEmoteCommand(EMOTE_ONESHOT_SPELL_CAST_OMNI);
                }
                _events.ScheduleEvent(EVENT_RENDEZVOUS_FIGHT, Milliseconds(urand(1200, 1700)));
                break;
            }
            case EVENT_RENDEZVOUS_ORKUS_KASHA:
                SceneTalk(orkus, TALK_RENDEZVOUS_ORKUS_KASHA);
                // Summoned in mid-air, out of the camera's view; KeepAloft keeps her up between the splines (she has no movement
                // row: Creature::UpdateMovementFlags would drop her after each one)
                if (Creature* kasha = SummonActor(NPC_RENDEZVOUS_KASHA, RendezvousKashaSkyPos))
                {
                    _kashaGUID = kasha->GetGUID();
                    KeepAloft(kasha);
                    kasha->GetMotionMaster()->MovePoint(POINT_RENDEZVOUS_KASHA_LANDED, RendezvousKashaLandPos, false);
                    _events.ScheduleEvent(EVENT_RENDEZVOUS_KASHA_LANDING, 500ms);
                }
                _events.ScheduleEvent(EVENT_RENDEZVOUS_VANNDAR_ENOUGH, 16s);
                break;
            case EVENT_RENDEZVOUS_KASHA_LANDING:
                // Kasha lands on the dock and joins the fight: on the dock's surface KeepAloft's flight movement gives her gravity
                // back by itself (gravity off only while off the ground)
                if (Creature* kasha = GetActor(_kashaGUID))
                {
                    if (kasha->GetExactDist(&RendezvousKashaLandPos) > 1.0f)
                    {
                        _events.ScheduleEvent(EVENT_RENDEZVOUS_KASHA_LANDING, 500ms);
                        break;
                    }

                    kasha->SetDisableGravity(false);
                    _kashaLanded = true;
                }
                break;
            case EVENT_RENDEZVOUS_VANNDAR_ENOUGH:
                _events.CancelEvent(EVENT_RENDEZVOUS_FIGHT);
                _events.CancelEvent(EVENT_RENDEZVOUS_KASHA_LANDING);
                _kashaLanded = false;
                SceneTalk(vanndar, TALK_RENDEZVOUS_VANNDAR_ENOUGH);
                vanndar->HandleEmoteCommand(EMOTE_ONESHOT_ATTACK2HTIGHT);
                orkus->GetMotionMaster()->MoveJump(RendezvousOrkusSeaPos, 20.0f, 12.0f);
                if (Creature* kasha = GetActor(_kashaGUID))
                {
                    KeepAloft(kasha);
                    kasha->GetMotionMaster()->MovePoint(POINT_RENDEZVOUS_KASHA_SEA, RendezvousKashaSeaPos, false);
                }
                // Between the dock and the spot in the sea: both stay in view, the kneeling Orkus and the collapsed Kasha behind
                FaceTo(-913.25f, -559.8f);
                _events.ScheduleEvent(EVENT_RENDEZVOUS_VANNDAR_LEAVE, 5s);
                break;
            case EVENT_RENDEZVOUS_VANNDAR_LEAVE:
                FaceTo(-899.0f, -562.0f);
                vanndar->SetFacingToObject(balinda);
                SceneTalk(vanndar, TALK_RENDEZVOUS_VANNDAR_LEAVE);
                _events.ScheduleEvent(EVENT_RENDEZVOUS_BALINDA_AYE, 5s);
                break;
            case EVENT_RENDEZVOUS_BALINDA_AYE:
                balinda->SetFacingToObject(vanndar);
                SceneTalk(balinda, TALK_RENDEZVOUS_BALINDA_AYE);
                _events.ScheduleEvent(EVENT_RENDEZVOUS_TELEPORT_OUT, 2s);
                break;
            case EVENT_RENDEZVOUS_TELEPORT_OUT:
                vanndar->CastSpell(vanndar, SPELL_TELEPORT_VISUAL_ONLY, true);
                balinda->CastSpell(balinda, SPELL_TELEPORT_VISUAL_ONLY, true);
                vanndar->DespawnOrUnsummon(1000);
                balinda->DespawnOrUnsummon(1000);
                _events.ScheduleEvent(EVENT_RENDEZVOUS_END, 4s);
                break;
            case EVENT_RENDEZVOUS_END:
                Finish();
                break;
            default:
                break;
        }
    }

private:
    ObjectGuid _orkusGUID;
    ObjectGuid _vanndarGUID;
    ObjectGuid _balindaGUID;
    ObjectGuid _kashaGUID;
    bool _kashaLanded = false;
};

/*######
## The Road to Purgation (28375)
######*/

// From the Southshore beach the flight goes out over the lake, keeps west of the shore hills (45 yards over the water, 37 or more
// over anything under it) and comes down on the Purgation Isle beach where the landed Kasha (48471) stands.
Position const RoadToPurgationFlightPath[] =
{
    {  -980.0f, -520.0f, 45.0f, 0.0f },
    { -1100.0f, -420.0f, 45.0f, 0.0f },
    { -1190.0f, -250.0f, 45.0f, 0.0f },
    { -1215.0f,  -50.0f, 45.0f, 0.0f },
    { -1215.0f,  150.0f, 45.0f, 0.0f },
    { -1205.0f,  330.0f, 40.0f, 0.0f },
    { -1225.0f,  400.0f, 22.0f, 0.0f },
    { -1234.2f,  424.3f, 12.0f, 0.0f }
};

// The landed Kasha 48471 (146950202): the flight ends on her spot, and she takes over from the player's own Kasha when the player
// is credited (and the player's companion Orkus from the one who rode with them)
Position const RoadToPurgationLandingPos    = { -1234.18f, 424.32f, 2.93f, 1.73f };
Position const RoadToPurgationPlayerExitPos = { -1231.5f, 420.5f, 3.3f, 1.73f };

float const RoadToPurgationFlightSpeedRate = 2.5f;

// How long past the flight's own duration Kasha waits for her landing before she sets the player down anyway
uint32 const RoadToPurgationOverdueMs = 10000;

// 90123 - Summon Kasha
// One Kasha per player, and only for a player who can ride
class spell_hillsbrad_summon_kasha_road_to_purgation : public SpellScript
{
    PrepareSpellScript(spell_hillsbrad_summon_kasha_road_to_purgation);

    SpellCastResult CheckCast()
    {
        Player* player = GetCaster()->ToPlayer();
        if (!player)
            return SPELL_FAILED_DONT_REPORT;

        if (!player->IsAlive() || player->GetVehicle() || player->isInFlight()
            || FindPrivateCreatureOf(player, NPC_KASHA_ROAD_TO_PURGATION, 200.0f))
            return SPELL_FAILED_DONT_REPORT;

        return SPELL_CAST_OK;
    }

    void Register() override
    {
        OnCheckCast += SpellCheckCastFn(spell_hillsbrad_summon_kasha_road_to_purgation::CheckCast);
    }
};

// 90122 - Ride to Purgation
// The ride aura names no seat, so the player would take the first free one: seat 0, which controls Kasha (a player there would take
// her over: VehicleJoinEvent charms a vehicle whose control seat a player takes, Vehicle.cpp ~1118). The player rides behind Orkus
// in seat 1 (HandleAuraControlVehicle seats at amount - 1).
class spell_hillsbrad_ride_to_purgation : public AuraScript
{
    PrepareAuraScript(spell_hillsbrad_ride_to_purgation);

    void CalcSeat(AuraEffect const* /*aurEff*/, float& amount, bool& /*canBeRecalculated*/)
    {
        if (GetCaster() && GetCaster()->IsPlayer())
            amount = float(SEAT_PLAYER + 1);
    }

    void Register() override
    {
        DoEffectCalcAmount += AuraEffectCalcAmountFn(spell_hillsbrad_ride_to_purgation::CalcSeat, EFFECT_0, SPELL_AURA_CONTROL_VEHICLE);
    }
};

// 48467 - Kasha
// Summoned beside Orkus at Southshore by Summon Kasha (90123, from his gossip option), with the player on her through its ride
// aura (Ride to Purgation 90122, which also gives the Road to Purgation phase 348 and hides the rider). Orkus rides in front. She
// flies them to Purgation Isle and lands where the landed Kasha stands; there the player is credited and set down, and the player's
// own Orkus (Purgation Isle Summon Controller I) takes over from the one who rode with them.
// The credit is given directly: in 7.3.5 Kasha ends the ride with Cancel Cinematic (90128: a teleport to a DB spot, Despawn All
// Summons, QUEST_COMPLETE 28375), whose teleport has no spot here and which would not reach a player who is still her passenger.
// Once she has taken off, the ride ends the same way however it ends: on the landing, when the player gets off on the way (the
// seat lets them) and when the landing does not come (Finish, SetDownFromKasha). Crediting a player who got off on the way is ours,
// after Cancel Cinematic's QUEST_COMPLETE. The landing is watched twice: by her own overdue event, and by the player
// (WatchKashaFlight), since anything that stops her AI stops her events with it. She is an active object for the flight, so that
// she never reaches a grid that is not loaded.
struct npc_hillsbrad_kasha_road_to_purgation : public VehicleAI
{
    explicit npc_hillsbrad_kasha_road_to_purgation(Creature* creature) : VehicleAI(creature) { }

    void IsSummonedBy(Unit* summoner) override
    {
        if (Player* player = summoner->ToPlayer())
            _playerGUID = player->GetGUID();

        me->SetReactState(REACT_PASSIVE);
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);
        KeepAloft(me);
        me->setActive(true);

        // Orkus rides in front, in the seat that steers (a creature there does not charm her: VehicleJoinEvent charms only for a
        // player). He leaves with her; the timed despawn is for a Kasha left behind by her owner's logout.
        if (TempSummon* orkus = me->SummonCreature(NPC_ORKUS_PURGATION_ISLE, me->GetPosition(), TEMPSUMMON_TIMED_DESPAWN, 180000, 0, _playerGUID))
        {
            orkus->SetUInt32Value(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_NONE);
            orkus->SetReactState(REACT_PASSIVE);
            orkus->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);
            orkus->EnterVehicle(me, SEAT_ORKUS);
            _orkusGUID = orkus->GetGUID();
        }

        // Up and out over the water at once: she is summoned on the beach (Summon Kasha's spot), which rises behind her, and the
        // view behind her seat started below the ground. 8 yd towards the first point of the flight, over the shallows, and 10 up.
        float const angle = me->GetAngle(RoadToPurgationFlightPath[0].GetPositionX(), RoadToPurgationFlightPath[0].GetPositionY());
        me->SetSpeed(MOVE_RUN, 1.0f);
        me->SetSpeed(MOVE_FLIGHT, 1.0f);
        FlySmooth(me, POINT_ROAD_RISE, { me->GetPosition(),
            { me->GetPositionX() + 8.0f * std::cos(angle), me->GetPositionY() + 8.0f * std::sin(angle), me->GetPositionZ() + 10.0f, 0.0f } });

        _events.ScheduleEvent(EVENT_ROAD_WAIT_FOR_RIDER, 1s);
    }

    void PassengerBoarded(Unit* passenger, int8 /*seatId*/, bool apply) override
    {
        if (apply || passenger->GetGUID() != _playerGUID)
            return;

        // The player is off. Before the take-off nothing happened yet; after it the player got off on the way and is set down on
        // Purgation Isle. Called from Vehicle::RemovePassenger while the player's vehicle is still set: Finish must not exit them.
        _riderLeft = true;
        if (_flying)
            Finish();
        else
            Despawn();
    }

    // The player's watchdog takes over: she only goes
    void DoAction(int32 const action) override
    {
        if (action != ACTION_KASHA_STAND_DOWN || _done)
            return;

        _done = true;
        _events.Reset();
        if (Creature* orkus = ObjectAccessor::GetCreature(*me, _orkusGUID))
            orkus->DespawnOrUnsummon();
        me->DespawnOrUnsummon(500);
    }

    void MovementInform(uint32 type, uint32 pointId) override
    {
        if ((type != EFFECT_MOTION_TYPE && type != POINT_MOTION_TYPE) || _done)
            return;

        if (pointId == POINT_ROAD_FLIGHT)
            _events.ScheduleEvent(EVENT_ROAD_LAND, 100ms);
        else if (pointId == POINT_ROAD_LANDING)
            _events.ScheduleEvent(EVENT_ROAD_ARRIVE, 500ms);
    }

    void UpdateAI(uint32 diff) override
    {
        VehicleAI::UpdateAI(diff);

        if (_done)
            return;

        // Logged out: the ride aura is not saved, and the player asks Orkus at Southshore again (a Kasha summon outlives its
        // owner's logout in Legion: Unit::RemoveFromWorld unsummons only controlled units)
        Player* player = ObjectAccessor::GetPlayer(*me, _playerGUID);
        if (!player || !player->IsInWorld())
        {
            Despawn();
            return;
        }

        if (_started && player->GetVehicleBase() != me)
        {
            if (_flying)
                Finish();
            else
                Despawn();
            return;
        }

        _events.Update(diff);

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_ROAD_WAIT_FOR_RIDER:
                    if (player->GetVehicleBase() == me)
                    {
                        _started = true;
                        // A logout from here on is set down in front of Orkus at Southshore at the next login
                        RememberKashaSetDown(player, QUEST_THE_ROAD_TO_PURGATION, RoadToPurgationRetryPos);
                        if (Creature* orkus = ObjectAccessor::GetCreature(*me, _orkusGUID))
                        {
                            TalkToPlayer(orkus, TALK_ORKUS_TO_PURGATION_ISLE, player);
                            TalkToPlayer(orkus, TALK_ORKUS_FLEW_OFF, player);
                        }
                        _events.ScheduleEvent(EVENT_ROAD_TAKE_OFF, 2s);
                    }
                    else if (++_boardTries < 10)
                        _events.ScheduleEvent(EVENT_ROAD_WAIT_FOR_RIDER, 500ms);
                    else
                    {
                        // Never seated: the ride aura's hiding and phase may still be on the player
                        player->RemoveAurasDueToSpell(SPELL_RIDE_TO_PURGATION);
                        Despawn();
                        return;
                    }
                    break;
                case EVENT_ROAD_TAKE_OFF:
                {
                    TakeOff();
                    _flying = true;
                    uint32 const flight = uint32(std::max(0, me->movespline->Duration()));
                    _events.ScheduleEvent(EVENT_ROAD_OVERDUE, Milliseconds(flight + RoadToPurgationOverdueMs));
                    WatchKashaFlight(player, me, flight + RoadToPurgationOverdueMs + 5000, RoadToPurgationPlayerExitPos, QUEST_THE_ROAD_TO_PURGATION,
                        RoadToPurgationRetryPos, 0, "npc_hillsbrad_kasha_road_to_purgation (player watchdog)", ACTION_KASHA_STAND_DOWN);
                    break;
                }
                case EVENT_ROAD_LAND:
                {
                    Position landing = RoadToPurgationLandingPos;
                    landing.m_positionZ = GroundZ(me, landing.GetPositionX(), landing.GetPositionY(), landing.GetPositionZ());
                    me->GetMotionMaster()->MoveLand(POINT_ROAD_LANDING, landing);
                    break;
                }
                case EVENT_ROAD_ARRIVE:
                    _landed = true;
                    Finish();
                    return;
                case EVENT_ROAD_OVERDUE:
                    // The landing did not come (the end of the flight was lost): set the player down on the isle all the same
                    LogKashaOverdue("npc_hillsbrad_kasha_road_to_purgation", me, player);
                    Finish();
                    return;
                default:
                    break;
            }
        }
    }

private:
    void TakeOff()
    {
        std::vector<Position> path;
        path.push_back(me->GetPosition());
        path.push_back({ me->GetPositionX(), me->GetPositionY(), me->GetPositionZ() + 20.0f, 0.0f });
        for (Position const& node : RoadToPurgationFlightPath)
            path.push_back(node);

        me->SetSpeed(MOVE_RUN, RoadToPurgationFlightSpeedRate);
        me->SetSpeed(MOVE_FLIGHT, RoadToPurgationFlightSpeedRate);
        FlySmooth(me, POINT_ROAD_FLIGHT, path);
    }

    // The end of the ride (Cancel Cinematic): the player gets off, is credited and stands on the Purgation Isle beach
    // (SetDownFromKasha). On the landing the player gets off onto that spot and the credit and the area auras (the detection of the
    // landed Kasha and Purgation Isle Summon Controller I, whose Orkus comes as the player stands on the beach) come at once, so
    // that the landed Kasha shows as this one goes. On the way, or when the landing never came, the teleport is what brings the
    // player there, and the credit and the auras come with it. A player who logs out, dies or is teleported away is left alone.
    void Finish()
    {
        if (_done)
            return;

        _done = true;
        _events.Reset();

        if (Creature* orkus = ObjectAccessor::GetCreature(*me, _orkusGUID))
            orkus->DespawnOrUnsummon();

        Player* player = ObjectAccessor::GetPlayer(*me, _playerGUID);
        if (player && player->IsInWorld() && !player->GetSession()->PlayerLogout() && player->IsAlive())
        {
            if (_landed && !_riderLeft && player->GetVehicleBase() == me)
                player->ExitVehicle(&RoadToPurgationPlayerExitPos);

            SetDownFromKasha(player, _riderLeft ? nullptr : me, RoadToPurgationPlayerExitPos, QUEST_THE_ROAD_TO_PURGATION, RoadToPurgationRetryPos);
            if (_landed)
            {
                CreditSceneQuest(player, QUEST_THE_ROAD_TO_PURGATION);
                player->UpdateAreaDependentAuras(player->GetAreaId());
            }
        }
        else
            ForgetKashaSetDown(player);     // dead, or gone elsewhere (a logging-out player keeps the entry)

        me->DespawnOrUnsummon(500);
    }

    // Cut short before the take-off or by the player's logout: nothing to set down, the player asks Orkus again
    void Despawn()
    {
        if (_done)
            return;

        _done = true;
        _events.Reset();

        if (Player* player = ObjectAccessor::GetPlayer(*me, _playerGUID))
        {
            if (!_riderLeft && player->GetVehicleBase() == me)
                player->ExitVehicle();
            ForgetKashaSetDown(player);     // still on the beach (a logging-out player keeps the entry)
        }

        if (Creature* orkus = ObjectAccessor::GetCreature(*me, _orkusGUID))
            orkus->DespawnOrUnsummon();
        me->DespawnOrUnsummon();
    }

    EventMap _events;
    ObjectGuid _playerGUID;
    ObjectGuid _orkusGUID;
    uint32 _boardTries = 0;
    bool _started = false;                      // the player is seated
    bool _flying = false;                       // she has taken off
    bool _landed = false;
    bool _riderLeft = false;                    // the player got off (PassengerBoarded)
    bool _done = false;
};

/*######
## Heroes of the Horde! (28400)
######*/

// Orkus leads the player up the hill to the Stormpike camp and stops in the cover of the rock at its eastern edge
Position const HeroesHidingPos = { -1301.5f, 547.0f, 96.0f, 0.0f };

// The camp on the hilltop, around the bonfire. In 7.3.5 Summon Purgation Actors (90213) brings them with Summon Mountaineer 90258,
// Summon Bloodfang 90209, Summon Vanndar 90210 and Summon Balinda 90211, all at spell_target_position spots no sniff has; the
// spots are ours.
struct PurgationActorSpawn
{
    uint32 Entry;
    Position Pos;
};

PurgationActorSpawn const HeroesActorSpawns[] =
{
    { NPC_STORMPIKE_BATTLE_MASTER,      { -1319.33f, 528.26f, 99.42f, 0.30f } },
    { NPC_VANNDAR_STORMPIKE,            { -1340.0f,  523.0f,  97.0f,  0.20f } },
    { NPC_CAPTAIN_BALINDA_STONEHEARTH,  { -1338.0f,  515.0f,  96.5f,  0.50f } },
    { NPC_PACKLEADER_IVAR_BLOODFANG,    { -1343.0f,  530.0f,  97.5f,  6.00f } }
};

// Kingslayer Orkus 48470: the player's companion on Purgation Isle, from The Road to Purgation until They Will Never Expect This...
// is turned in (and, as a plain summon of Kasha's, the Orkus who rides her there). Purgation Isle Summon Controller I (90130)
// brings him with Summon Orkus (90132), which makes him the player's guardian (SummonProperties 3045: ally, without the personal
// flag, so other players see him too). He ends The Road to Purgation and starts and ends They Will Never Expect This...; at that
// turn-in the event Orkus 48503 takes his place where he stands (SummonHeroesOrkus; a Wowhead comment has him run off and a new
// one come, which looked like a stranger taking over). Wowhead comments: "he acts like a pet during this section", "Orkus
// gives you a buff of 2500 health" (Commanding Shout 82061; when he casts it is ours: whenever the player is without it).
// Legion has no OwnerAttackedBy: OwnerDamagedBy, and the owner's own target, start his fights.
struct npc_hillsbrad_orkus_purgation_isle : public ScriptedAI
{
    explicit npc_hillsbrad_orkus_purgation_isle(Creature* creature) : ScriptedAI(creature) { }

    void IsSummonedBy(Unit* summoner) override
    {
        // The Orkus who rides Kasha is summoned by her and does nothing of his own
        Player* player = summoner->ToPlayer();
        if (!player || !me->HasUnitTypeMask(UNIT_MASK_GUARDIAN))
            return;

        // The Kingslayer fights at level 80, as on Kasha's back and in Heroes of the Horde!: a guardian is built at its owner's
        // level (Guardian::InitStats), so rebuild him for 80 and drop the owner's effective level InitStatsForLevel copies
        if (Guardian* guardian = dynamic_cast<Guardian*>(me))
        {
            guardian->InitStatsForLevel(80);
            guardian->SetEffectiveLevel(0);
            guardian->SetFullHealth();
        }

        // Guardians start aggressive (TemporarySummon.cpp) and get no follow until their first evade: set both here
        _ownerGUID = player->GetGUID();
        me->SetReactState(REACT_DEFENSIVE);
        me->GetMotionMaster()->MoveFollow(player, PET_FOLLOW_DIST, me->GetFollowAngle());
        _events.ScheduleEvent(EVENT_COMPANION_SHOUT, 2s);
    }

    void Reset() override
    {
        if (_ownerGUID && me->GetUInt32Value(UNIT_FIELD_NPC_FLAGS))
            me->SetReactState(REACT_DEFENSIVE);
    }

    void OwnerDamagedBy(Unit* attacker) override
    {
        HelpOwner(attacker);
    }

    void UpdateAI(uint32 diff) override
    {
        // Not his owner's any more once he runs off (SendPurgationIsleOrkusAway clears his quest flags)
        if (!_ownerGUID || !me->GetUInt32Value(UNIT_FIELD_NPC_FLAGS))
            return;

        Player* owner = ObjectAccessor::GetPlayer(*me, _ownerGUID);
        if (!owner)
            return;

        _events.Update(diff);

        while (uint32 eventId = _events.ExecuteEvent())
        {
            if (eventId == EVENT_COMPANION_SHOUT)
            {
                if (owner->IsAlive() && !owner->HasAura(SPELL_COMMANDING_SHOUT) && me->IsWithinDist(owner, 20.0f))
                    DoCast(me, SPELL_COMMANDING_SHOUT, true);
                _events.ScheduleEvent(EVENT_COMPANION_SHOUT, 10s);
            }
        }

        // Join the player's own attacks and whatever attacks the player
        if (!me->getVictim())
        {
            if (Unit* target = owner->getVictim())
                HelpOwner(target);
            else if (!owner->getAttackers()->empty())
                HelpOwner(*owner->getAttackers()->begin());
        }

        if (!UpdateVictim())
            return;

        DoMeleeAttackIfReady();
    }

private:
    void HelpOwner(Unit* target)
    {
        if (target && me->GetUInt32Value(UNIT_FIELD_NPC_FLAGS) && !me->getVictim() && me->IsValidAttackTarget(target))
            AttackStart(target);
    }

    EventMap _events;
    ObjectGuid _ownerGUID;
};

// 48503 - Kingslayer Orkus
// The player's event Orkus (personal; Purgation Isle Summon Controller II): he runs to the player when They Will Never Expect
// This... is turned in, follows them through Hillsbrad and gives Heroes of the Horde! (retail TDB 1210 has him as its only starter).
// When the player is on the way up to the Stormpike camp with the quest, he leads them to the cover of the rock at its edge, stops
// them ("STOP! GET DOWN, $n!"), shows them the Battle Master and tells his plan, then waits for the player's word ("Tell me when
// you are ready and we will go!", 48757; gossip 12440 "I'm ready, Orkus. Let's do this!"). Wowhead comments on 28400: "When you
// reach the top of the Purgation Isle, it starts", "You have to talk to Orkus again to start the event". Where the walk starts is
// ours. The word is offered only then, once he is in position (the user's choice, 2026-11-29).
// Then he kills the Stormpike Battle Master and holds the trio while the player loots the Alliance Battle Plans from the body, and
// calls Kasha (Summon Kasha 90278, cast by the player), again every few seconds until she has the player. He watches for the plans
// (their item spell's event is empty). A player who already holds the plans when he comes (after an interrupted event) is picked
// up as soon as they are on Purgation Isle. If the Battle Master's body is gone before the player took the plans, or the player
// goes too far, the event ends and he goes with his actors; the controller then brings a new Orkus, so the event can always be
// started again. He cannot fall in the fight; Kasha takes him off the hill and he dies on the way to Tarren Mill.
// Until the walk up starts he goes on as the companion did: he joins the player's fights (ours: defensive, the player's target or
// attacker, never players) and keeps Commanding Shout on them, and goes back to his passive, immune event state after each fight.
// He comes in the companion's place at the turn-in of They Will Never Expect This... and offers Heroes of the Horde! at once.
// His lines go to his player only (TalkToPlayer): Legion's creature_text has no personal range.
struct npc_hillsbrad_orkus_heroes : public ScriptedAI
{
    explicit npc_hillsbrad_orkus_heroes(Creature* creature) : ScriptedAI(creature) { }

    void IsSummonedBy(Unit* summoner) override
    {
        if (summoner)
            _playerGUID = summoner->GetGUID();

        me->SetLevel(80);
        me->SetMaxHealth(600000);
        me->SetFullHealth();
        me->setFaction(FACTION_ORGRIMMAR);
        me->SetReactState(REACT_PASSIVE);
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);
        me->SetUInt32Value(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_GOSSIP | UNIT_NPC_FLAG_QUESTGIVER);

        if (Player* player = ObjectAccessor::GetPlayer(*me, _playerGUID))
        {
            me->SetWalk(false);
            me->GetMotionMaster()->MoveFollow(player, PET_FOLLOW_DIST, _followAngle);
        }
        _events.ScheduleEvent(EVENT_HEROES_FOLLOW, 1s);
        _events.ScheduleEvent(EVENT_HEROES_SHOUT, 2s);
    }

    // In the companion's place (SummonHeroesOrkus): he keeps the companion's spot beside the player, and his offer of Heroes of the
    // Horde! follows the turn-in once the client knows him (the companion's quest window closes with the reward)
    void TakeOver(Creature* companion)
    {
        _followAngle = companion->GetFollowAngle();
        if (Player* player = ObjectAccessor::GetPlayer(*me, _playerGUID))
            me->GetMotionMaster()->MoveFollow(player, PET_FOLLOW_DIST, _followAngle);
        _events.ScheduleEvent(EVENT_HEROES_OFFER, 1s);
    }

    void DoAction(int32 const action) override
    {
        // One left behind after a teleport while the player got a new one: he and his actors just go, without touching the
        // player's auras (the other Orkus' event may be running)
        if (action == ACTION_HEROES_DISCARD)
        {
            _events.Reset();
            _carried = true;
            DespawnActors(0);
            me->DespawnOrUnsummon();
            return;
        }

        if (action == ACTION_HEROES_ABORT || (action == ACTION_HEROES_DISMISS && !_carried))
        {
            Abort(ObjectAccessor::GetPlayer(*me, _playerGUID));
            return;
        }

        if (action != ACTION_ORKUS_CARRIED)
            return;

        // Kasha has him: the Stormpike are left behind
        _carried = true;
        _fighting = false;
        _guarding = false;
        _events.Reset();
        me->CombatStop(true);
        me->SetReactState(REACT_PASSIVE);
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);
        me->SetUInt32Value(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_NONE);
        DespawnActors(4000);
    }

    void sGossipSelect(Player* player, uint32 menuId, uint32 gossipListId) override
    {
        if (menuId != GOSSIP_MENU_ORKUS_HEROES || gossipListId != GOSSIP_OPTION_ORKUS_READY)
            return;

        player->PlayerTalkClass->SendCloseGossip();

        if (player->GetGUID() != _playerGUID || _carried || _fighting || _wordGiven
            || player->GetQuestStatus(QUEST_HEROES_OF_THE_HORDE) != QUEST_STATUS_INCOMPLETE || !player->IsAlive() || player->GetVehicle())
            return;

        // The word only once he is in position at the camp's edge and has told his plan ("Tell me when you are ready", 48757);
        // the option is not shown before that (sGossipHello), and a stale window from before is ignored here
        if (_waitingForWord)
        {
            _wordGiven = true;
            _waitingForWord = false;
            me->SetUInt32Value(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_NONE);
            _events.ScheduleEvent(EVENT_HEROES_TALK + 6, 1s);
        }
    }

    // Before he is in position the default menu (12440) would offer "I'm ready, Orkus. Let's do this!" to anyone with the quest on
    // Purgation Isle (its conditions): replace that window with the same text and no option
    void sGossipHello(Player* player) override
    {
        if (_waitingForWord)
            return;

        player->PlayerTalkClass->ClearMenus();
        player->PlayerTalkClass->SendGossipMenu(player->GetGossipTextId(me), me->GetGUID());
    }

    void DamageTaken(Unit* /*attacker*/, uint32& damage, DamageEffectType /*dmgType*/) override
    {
        if (damage >= me->GetHealth())
            damage = me->GetHealth() > 1 ? me->GetHealth() - 1 : 0;
    }

    void EnterEvadeMode() override { }

    void MovementInform(uint32 type, uint32 pointId) override
    {
        if (type == POINT_MOTION_TYPE && pointId == POINT_HEROES_HIDING)
            ReachHiding();
    }

    void UpdateAI(uint32 diff) override
    {
        if (_carried)
            return;

        // The player logged out or left the map: a personal summon outlives its owner in Legion (Unit::RemoveFromWorld unsummons
        // only controlled units), so he notices it himself
        Player* player = ObjectAccessor::GetPlayer(*me, _playerGUID);
        if (!player || !player->IsInWorld())
        {
            Abort(nullptr);
            return;
        }

        // The player died once the event had started: it ends (the actors go, Controller II brings a new Orkus once the player is
        // alive again; with the plans kept, he calls Kasha on the isle)
        QuestStatus status = player->GetQuestStatus(QUEST_HEROES_OF_THE_HORDE);
        if (status == QUEST_STATUS_COMPLETE || status == QUEST_STATUS_REWARDED || me->GetDistance(player) > (_started ? 250.0f : 100.0f)
            || (_started && status != QUEST_STATUS_INCOMPLETE) || (_started && !player->IsAlive()))
        {
            Abort(player);
            return;
        }

        _events.Update(diff);

        while (uint32 eventId = _events.ExecuteEvent())
        {
            uint32 nextMs = 0;

            switch (eventId)
            {
                case EVENT_HEROES_OFFER:
                    OfferHeroes(player);
                    break;
                case EVENT_HEROES_SHOUT:
                    // The companion's buff (Commanding Shout), until the walk up starts
                    if (_started)
                        break;
                    if (player->IsAlive() && !player->HasAura(SPELL_COMMANDING_SHOUT) && me->IsWithinDist(player, 20.0f))
                        DoCast(me, SPELL_COMMANDING_SHOUT, true);
                    _events.ScheduleEvent(EVENT_HEROES_SHOUT, 10s);
                    break;
                case EVENT_HEROES_FOLLOW:
                    if (_started)
                        break;
                    if (status == QUEST_STATUS_INCOMPLETE && !player->GetVehicle() && player->GetAreaId() == AREA_PURGATION_ISLE)
                    {
                        // Back with the plans after an interrupted event: Kasha comes for the player
                        if (player->HasItemCount(ITEM_ALLIANCE_BATTLE_PLANS))
                        {
                            StopGuarding(player, true);
                            _started = true;
                            me->SetUInt32Value(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_NONE);
                            _events.ScheduleEvent(EVENT_HEROES_CALL_KASHA, 1s);
                            break;
                        }
                        // On the way up to the camp (ours: within 40 yards of his cover, he no more than 60 behind)
                        if (player->GetExactDist2d(HeroesHidingPos.GetPositionX(), HeroesHidingPos.GetPositionY()) < 40.0f
                            && me->IsWithinDist(player, 60.0f))
                        {
                            StartWalk(player);
                            break;
                        }
                    }
                    _events.ScheduleEvent(EVENT_HEROES_FOLLOW, 1s);
                    break;
                case EVENT_HEROES_WALK_TIMEOUT:
                    // No way up was found in time: he is there all the same
                    if (!_atHiding)
                    {
                        me->NearTeleportTo(HeroesHidingPos.GetPositionX(), HeroesHidingPos.GetPositionY(), HeroesHidingPos.GetPositionZ(), me->GetOrientation());
                        ReachHiding();
                    }
                    break;
                case EVENT_HEROES_WAIT_FOR_PLAYER:
                    // He waits up to half a minute for the player to catch up
                    if (me->GetDistance(player) < 20.0f || ++_waitTries > 60)
                    {
                        if (Creature* master = GetActor(NPC_STORMPIKE_BATTLE_MASTER))
                            me->SetFacingToObject(master);
                        TalkToPlayer(me, TALK_ORKUS_GET_DOWN, player);
                        me->SetStandState(UNIT_STAND_STATE_KNEEL);
                        _events.ScheduleEvent(EVENT_HEROES_TALK, 4s);
                    }
                    else
                        _events.ScheduleEvent(EVENT_HEROES_WAIT_FOR_PLAYER, 500ms);
                    break;
                case EVENT_HEROES_TALK:
                    TalkToPlayer(me, TALK_ORKUS_MAP_TABLE, player);
                    nextMs = 6000;
                    break;
                case EVENT_HEROES_TALK + 1:
                    TalkToPlayer(me, TALK_ORKUS_CAREFUL, player);
                    nextMs = 6000;
                    break;
                case EVENT_HEROES_TALK + 2:
                    me->SetStandState(UNIT_STAND_STATE_STAND);
                    me->SetFacingToObject(player);
                    TalkToPlayer(me, TALK_ORKUS_PLAN_OF_MY_OWN, player);
                    nextMs = 4000;
                    break;
                case EVENT_HEROES_TALK + 3:
                    TalkToPlayer(me, TALK_ORKUS_KILL_THE_GUARD, player);
                    nextMs = 6000;
                    break;
                case EVENT_HEROES_TALK + 4:
                    TalkToPlayer(me, TALK_ORKUS_GET_THE_PLANS, player);
                    nextMs = 6000;
                    break;
                case EVENT_HEROES_TALK + 5:
                    // The player's word, unless it was given on the way up
                    if (_wordGiven)
                        nextMs = 2000;
                    else
                    {
                        TalkToPlayer(me, TALK_ORKUS_TELL_ME_WHEN_READY, player);
                        _waitingForWord = true;
                        me->SetUInt32Value(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_GOSSIP);
                    }
                    break;
                case EVENT_HEROES_TALK + 6:
                    TalkToPlayer(me, TALK_ORKUS_DO_NOT_WORRY, player);
                    _events.ScheduleEvent(EVENT_HEROES_CHARGE, 5s);
                    break;
                case EVENT_HEROES_CHARGE:
                {
                    TalkToPlayer(me, TALK_ORKUS_LOKTAR, player);
                    Creature* master = GetActor(NPC_STORMPIKE_BATTLE_MASTER);
                    if (!master)
                    {
                        // The Battle Master is gone (the actors are immune to players, so not by the player's hand): straight on to
                        // holding the trio
                        _events.ScheduleEvent(EVENT_HEROES_KILL_BATTLE_MASTER, 1s);
                        break;
                    }
                    me->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_NPC);
                    me->SetReactState(REACT_AGGRESSIVE);
                    _fighting = true;
                    // The plans are the player's loot (a quest drop of his, creature_loot_template 48515): the player taps him now, as
                    // before the killing blow below, so whatever kills him leaves the body lootable for the player (a kill by Orkus
                    // alone has no player loot recipient and no player damage, and Unit::Kill then gives no loot)
                    master->SetLootRecipient(player);
                    master->LowerPlayerDamageReq(uint32(master->GetMaxHealth()));
                    AttackStart(master);
                    master->SetReactState(REACT_AGGRESSIVE);
                    if (master->IsAIEnabled)
                        master->AI()->AttackStart(me);
                    _events.ScheduleEvent(EVENT_HEROES_KILL_BATTLE_MASTER, 6s);
                    break;
                }
                case EVENT_HEROES_KILL_BATTLE_MASTER:
                {
                    if (Creature* master = GetActor(NPC_STORMPIKE_BATTLE_MASTER))
                    {
                        // The player loots him: the plans are a quest drop of his (creature_loot_template 48515)
                        master->SetLootRecipient(player);
                        master->LowerPlayerDamageReq(uint32(master->GetMaxHealth()));
                        me->Kill(master);
                    }
                    TalkToPlayer(me, TALK_ORKUS_PLANS_AND_GO, player);

                    me->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_NPC);
                    me->SetReactState(REACT_AGGRESSIVE);
                    _fighting = true;
                    for (uint32 entry : { NPC_VANNDAR_STORMPIKE, NPC_CAPTAIN_BALINDA_STONEHEARTH, NPC_PACKLEADER_IVAR_BLOODFANG })
                    {
                        if (Creature* actor = GetActor(entry))
                        {
                            actor->SetReactState(REACT_AGGRESSIVE);
                            if (actor->IsAIEnabled)
                                actor->AI()->AttackStart(me);
                        }
                    }
                    if (Creature* vanndar = GetActor(NPC_VANNDAR_STORMPIKE))
                    {
                        TalkToPlayer(vanndar, TALK_VANNDAR_LAST_LOKTAR, player);
                        AttackStart(vanndar);
                    }
                    _events.ScheduleEvent(EVENT_HEROES_CHECK_PLANS, 1s);
                    break;
                }
                case EVENT_HEROES_CHECK_PLANS:
                    if (player->HasItemCount(ITEM_ALLIANCE_BATTLE_PLANS))
                        _events.ScheduleEvent(EVENT_HEROES_CALL_KASHA, 1s);
                    else if (!BattleMasterBodyLeft())
                    {
                        // The body decayed (or never came) before the player took the plans: nothing left to wait for
                        Abort(player);
                        return;
                    }
                    else
                        _events.ScheduleEvent(EVENT_HEROES_CHECK_PLANS, 1s);
                    break;
                case EVENT_HEROES_CALL_KASHA:
                    // The plans were lost again: back to waiting for them, or (with no Battle Master to loot) to the start
                    if (!player->HasItemCount(ITEM_ALLIANCE_BATTLE_PLANS))
                    {
                        if (!BattleMasterBodyLeft())
                        {
                            Abort(player);
                            return;
                        }
                        _events.ScheduleEvent(EVENT_HEROES_CHECK_PLANS, 1s);
                        break;
                    }
                    // Called again until a Kasha has the player: one that gave up on her pickup is replaced
                    if (player->IsAlive() && !player->GetVehicle() && !FindPrivateCreatureOf(player, NPC_KASHA_HEROES, 300.0f))
                    {
                        if (!_kashaCalled)
                            TalkToPlayer(me, TALK_ORKUS_KASHA_GET_OUT, player);
                        _kashaCalled = true;
                        player->RemoveAurasDueToSpell(SPELL_SUMMON_KASHA_HEROES);
                        player->CastSpell(player, SPELL_SUMMON_KASHA_HEROES, true);
                    }
                    _events.ScheduleEvent(EVENT_HEROES_CALL_KASHA, 5s);
                    break;
                default:
                    break;
            }

            if (nextMs)
                _events.ScheduleEvent(eventId + 1, Milliseconds(nextMs));
        }

        if (_fighting)
        {
            if (UpdateVictim())
                DoMeleeAttackIfReady();
        }
        else if (!_started)
            GuardPlayer(player);
    }

private:
    // The offer of Heroes of the Horde! right after the companion's turn-in, as a quest giver offers the next quest of a chain
    void OfferHeroes(Player* player)
    {
        Quest const* quest = sQuestDataStore->GetQuestTemplate(QUEST_HEROES_OF_THE_HORDE);
        if (!quest || _started || !player->IsAlive() || player->GetQuestStatus(QUEST_HEROES_OF_THE_HORDE) != QUEST_STATUS_NONE
            || !player->CanTakeQuest(quest, false) || !me->IsWithinDist(player, 30.0f))
            return;

        player->PlayerTalkClass->SendQuestGiverQuestDetails(quest, me->GetGUID(), true, false);
    }

    // A foe of the player's he may fight: an NPC near the player, no player and nothing of a player's (IMMUNE_TO_PC stays on)
    bool IsGuardTarget(Player* player, Unit* target) const
    {
        return target && target->IsAlive() && !target->GetCharmerOrOwnerPlayerOrPlayerItself()
            && target->IsWithinDistInMap(player, 40.0f) && me->IsValidAttackTarget(target);
    }

    // The companion's way, until the walk up starts: the player's target, or whatever attacks the player. He cannot fall
    // (DamageTaken), and after each fight he is back in his passive event state at the player's side.
    void GuardPlayer(Player* player)
    {
        if (_guarding)
        {
            if (player->IsAlive() && !player->GetVehicle() && UpdateVictim())
            {
                Unit* victim = me->getVictim();
                if (victim && victim->IsWithinDistInMap(player, 60.0f))
                {
                    DoMeleeAttackIfReady();
                    return;
                }
            }
            StopGuarding(player, true);
            return;
        }

        if (!player->isInCombat() || !player->IsAlive() || player->GetVehicle())
            return;

        // IMMUNE_TO_NPC off for the search: IsValidAttackTarget refuses NPCs to a unit immune to them
        me->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_NPC);
        Unit* target = player->getVictim();
        if (!IsGuardTarget(player, target))
        {
            target = nullptr;
            for (Unit* attacker : *player->getAttackers())
            {
                if (IsGuardTarget(player, attacker))
                {
                    target = attacker;
                    break;
                }
            }
        }

        if (!target)
        {
            me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_NPC);
            return;
        }

        _guarding = true;
        me->SetReactState(REACT_DEFENSIVE);
        AttackStart(target);
    }

    // Back to his event state (passive, immune to NPCs) and, unless the event moves him on, to the player's side
    void StopGuarding(Player* player, bool follow)
    {
        if (!_guarding)
            return;

        _guarding = false;
        me->CombatStop(true);
        me->SetReactState(REACT_PASSIVE);
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);
        if (follow && player)
        {
            me->GetMotionMaster()->Clear();
            me->GetMotionMaster()->MoveFollow(player, PET_FOLLOW_DIST, _followAngle);
        }
    }

    // Up to his cover with the actors in place; the landed Kasha flies off to wait for his call (the player loses her detection)
    void StartWalk(Player* player)
    {
        StopGuarding(player, false);
        _started = true;
        me->SetUInt32Value(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_NONE);
        player->RemoveAurasDueToSpell(SPELL_DETECT_QUEST_INVIS_ZONE_4);
        SummonActors();
        me->GetMotionMaster()->Clear();
        me->GetMotionMaster()->MovePoint(POINT_HEROES_HIDING, HeroesHidingPos);
        _events.CancelEvent(EVENT_HEROES_FOLLOW);
        _events.ScheduleEvent(EVENT_HEROES_WALK_TIMEOUT, 60s);
    }

    void ReachHiding()
    {
        if (_atHiding)
            return;

        _atHiding = true;
        _events.CancelEvent(EVENT_HEROES_WALK_TIMEOUT);
        _events.ScheduleEvent(EVENT_HEROES_WAIT_FOR_PLAYER, 500ms);
    }

    void SummonActors()
    {
        DespawnActors(0);
        for (PurgationActorSpawn const& spawn : HeroesActorSpawns)
        {
            Position pos = spawn.Pos;
            pos.m_positionZ = GroundZ(me, pos.GetPositionX(), pos.GetPositionY(), pos.GetPositionZ());
            if (TempSummon* actor = me->SummonCreature(spawn.Entry, pos, TEMPSUMMON_MANUAL_DESPAWN, 0, 0, _playerGUID))
            {
                _actorGUIDs.push_back(actor->GetGUID());
                if (spawn.Entry == NPC_STORMPIKE_BATTLE_MASTER)
                    _battleMasterGUID = actor->GetGUID();
            }
        }
    }

    // The Battle Master, alive or as a body that can still be looted (his corpse decays and is unsummoned after a while)
    bool BattleMasterBodyLeft() const
    {
        Creature* master = ObjectAccessor::GetCreature(*me, _battleMasterGUID);
        return master && master->IsInWorld() && !master->IsDespawn();
    }

    Creature* GetActor(uint32 entry)
    {
        for (ObjectGuid const& guid : _actorGUIDs)
            if (Creature* actor = ObjectAccessor::GetCreature(*me, guid))
                if (actor->GetEntry() == entry && actor->IsAlive())
                    return actor;
        return nullptr;
    }

    void DespawnActors(uint32 delay)
    {
        for (ObjectGuid const& guid : _actorGUIDs)
            if (Creature* actor = ObjectAccessor::GetCreature(*me, guid))
                actor->DespawnOrUnsummon(delay);
        _actorGUIDs.clear();
    }

    // The event ended early: the actors go and so does he; a player still here sees the landed Kasha again, and the controller
    // brings a new Orkus
    void Abort(Player* player)
    {
        _events.Reset();
        _carried = true;    // nothing more to do until he is gone
        DespawnActors(0);
        if (player && player->IsInWorld())
        {
            // Summon Kasha's hidden dummy aura (effect 1, no duration) would otherwise stay on the player
            player->RemoveAurasDueToSpell(SPELL_SUMMON_KASHA_HEROES);
            player->UpdateAreaDependentAuras(player->GetAreaId());
        }
        me->DespawnOrUnsummon();
    }

    EventMap _events;
    ObjectGuid _playerGUID;
    ObjectGuid _battleMasterGUID;
    GuidVector _actorGUIDs;
    uint32 _waitTries = 0;
    bool _started = false;
    bool _atHiding = false;
    bool _waitingForWord = false;
    bool _wordGiven = false;
    bool _fighting = false;
    bool _carried = false;
    bool _kashaCalled = false;
    bool _guarding = false;
    float _followAngle = float(M_PI / 2);
};

// 48515 - Stormpike Battle Master, 48508 - Vanndar Stormpike, 48507 - Captain Balinda Stonehearth, 48485 - Packleader Ivar
// Bloodfang: Orkus' event actors on the hilltop. They wait until Orkus strikes and fight only him (the player is sneaking past
// them). The Battle Master falls to Orkus; the trio cannot be killed, they are the reason Orkus does not come back. They never aggro
// by sight and attack only Orkus (CanAIAttack, which Creature::CanCreatureAttack asks, keeps the player and pets from becoming
// their victim), and they keep UNIT_FLAG_IMMUNE_TO_PC, re-set on every update in case combat took it off, so the player and pets
// cannot hit them (IMMUNE_TO_PC alone does not stop them attacking players: hence CanAIAttack and the passive state).
struct npc_hillsbrad_purgation_actor : public ScriptedAI
{
    explicit npc_hillsbrad_purgation_actor(Creature* creature) : ScriptedAI(creature) { }

    void MoveInLineOfSight(Unit* /*who*/) override { }

    bool CanAIAttack(Unit const* who) const override
    {
        return who->GetEntry() == NPC_ORKUS_HEROES;
    }

    void Reset() override
    {
        me->SetReactState(REACT_PASSIVE);
    }

    void IsSummonedBy(Unit* /*summoner*/) override
    {
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC);
        me->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_NPC);
    }

    void DamageTaken(Unit* /*attacker*/, uint32& damage, DamageEffectType /*dmgType*/) override
    {
        // The Battle Master too: he falls only to Orkus' scripted blow (EVENT_HEROES_KILL_BATTLE_MASTER: Unit::Kill, which asks no
        // DamageTaken, with the player as his loot recipient); the level-80 Orkus' melee killed him before it, with no loot for the
        // player
        if (damage >= me->GetHealth())
            damage = me->GetHealth() > 1 ? me->GetHealth() - 1 : 0;
    }

    void JustDied(Unit* /*killer*/) override
    {
        me->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC);
    }

    void UpdateAI(uint32 diff) override
    {
        // Their Orkus is gone without despawning them (whatever the way): they go too, so they never stand doubled
        if (_summonerCheckTimer <= diff)
        {
            _summonerCheckTimer = 2000;
            TempSummon* summon = me->ToTempSummon();
            Unit* orkus = summon ? summon->GetSummoner() : nullptr;
            if (!orkus || !orkus->IsInWorld() || (orkus->IsCreature() && orkus->ToCreature()->IsDespawn()))
            {
                me->DespawnOrUnsummon();
                return;
            }
        }
        else
            _summonerCheckTimer -= diff;

        if (me->IsAlive() && !me->HasFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC))
            me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC);

        if (!UpdateVictim())
            return;

        if (!CanAIAttack(me->getVictim()))
        {
            me->AttackStop();
            return;
        }

        DoMeleeAttackIfReady();
    }

private:
    uint32 _summonerCheckTimer = 2000;
};

/*######
## They Will Never Expect This... (28397) and Heroes of the Horde! (28400): Orkus goes with the player
######*/

// 7.3.5 has two controllers, one per Orkus. Purgation Isle Summon Controller I (90130) keeps the companion 48470 with the player on
// Purgation Isle until They Will Never Expect This... is turned in; then Purgation Isle Summon Controller II
// (90206) brings the event Orkus 48503 in the companion's place (or, later, running to the player), who gives Heroes of the Horde!
// and leads the event (Wowhead comments on
// 48470 and 28400; retail TDB 1210 has only 48503 as the starter of 28400). Neither controller has data in either TDB: the quest
// bounds are spell_area's (2026_11_16_28) and ours. spell_area follows every quest status change in Legion (Player::SetQuestUpdate),
// so the turn-in of 28397 swaps the controllers at once (MoP needed a QuestScript for it).

namespace
{

// A companion on his way out (TempSummon::UnSummon, also a delayed one) stays in the owner's list until the map removes it
bool IsLivePurgationIsleOrkus(Creature* orkus, Player* player)
{
    return orkus->IsInWorld() && !orkus->IsDespawn() && orkus->IsAlive() && orkus->IsInMap(player);
}

// The companion: from the end of the flight (The Road to Purgation complete) until They Will Never Expect This... is turned in.
// He ends the one and gives and ends the other.
bool WantsPurgationIsleOrkus(Player* player)
{
    QuestStatus road = player->GetQuestStatus(QUEST_THE_ROAD_TO_PURGATION);
    if (road != QUEST_STATUS_COMPLETE && road != QUEST_STATUS_REWARDED)
        return false;

    return player->GetQuestStatus(QUEST_THEY_WILL_NEVER_EXPECT_THIS) != QUEST_STATUS_REWARDED;
}

Creature* GetPurgationIsleOrkus(Player* player)
{
    std::list<Creature*> companions;
    player->GetAllMinionsByEntry(companions, NPC_ORKUS_PURGATION_ISLE);
    for (Creature* orkus : companions)
        if (IsLivePurgationIsleOrkus(orkus, player))
            return orkus;
    return nullptr;
}

// One companion while the player's quests call for him: one that is dead or was left far behind is replaced (after a login, a
// death or a teleport the player has none), one that is no longer called for leaves
void SummonPurgationIsleOrkus(Player* player)
{
    if (!player->IsInWorld() || !player->IsAlive() || player->isInFlight() || player->GetVehicle())
        return;

    bool const wanted = WantsPurgationIsleOrkus(player);

    std::list<Creature*> companions;
    player->GetAllMinionsByEntry(companions, NPC_ORKUS_PURGATION_ISLE);

    bool found = false;
    for (Creature* orkus : companions)
    {
        if (orkus->IsDespawn() || !orkus->isSummon())
            continue;
        if (wanted && !found && IsLivePurgationIsleOrkus(orkus, player) && orkus->IsWithinDist(player, 100.0f))
            found = true;
        else
            orkus->ToTempSummon()->UnSummon();
    }

    if (!wanted)
        player->RemoveAurasDueToSpell(SPELL_SUMMON_ORKUS_PURGATION_ISLE);

    if (found || !wanted)
        return;

    player->CastSpell(player, SPELL_SUMMON_ORKUS_PURGATION_ISLE, true);
}

void SummonHeroesOrkus(Player* player);
bool WantsHeroesOrkus(Player* player);

// The companion's leave when his controller goes. At the turn-in of They Will Never Expect This... the event Orkus takes his place
// (SummonHeroesOrkus: spell_area applies Controller II before it removes Controller I, Player::SetQuestUpdate, so this is only the
// fallback). Otherwise (the player leaves the isle, or the takeover could not be done) he turns away from the player and runs off
// (Wowhead comment on 48470: he "runs off and disappears when They Will Never Expect This... is turned in"; the distance and the
// time are ours).
void SendPurgationIsleOrkusAway(Unit* owner)
{
    if (Player* player = owner->ToPlayer())
        if (WantsHeroesOrkus(player))
            SummonHeroesOrkus(player);

    std::list<Creature*> companions;
    owner->GetAllMinionsByEntry(companions, NPC_ORKUS_PURGATION_ISLE);
    for (Creature* orkus : companions)
    {
        if (orkus->IsDespawn() || !orkus->isSummon())
            continue;

        if (!orkus->IsAlive() || !orkus->IsInWorld() || !owner->IsInWorld())
        {
            orkus->ToTempSummon()->UnSummon();
            continue;
        }

        orkus->SetUInt32Value(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_NONE);
        orkus->CombatStop(true);
        orkus->SetReactState(REACT_PASSIVE);
        float x, y, z;
        orkus->GetNearPoint(orkus, x, y, z, 0.0f, 25.0f, owner->GetAngle(orkus));
        orkus->GetMotionMaster()->Clear();
        orkus->GetMotionMaster()->MovePoint(0, x, y, z);
        orkus->ToTempSummon()->UnSummon(4 * IN_MILLISECONDS);
    }
}

// The event Orkus: from They Will Never Expect This... turned in until Heroes of the Horde! is done
bool WantsHeroesOrkus(Player* player)
{
    if (player->GetQuestStatus(QUEST_THEY_WILL_NEVER_EXPECT_THIS) != QUEST_STATUS_REWARDED)
        return false;

    QuestStatus heroes = player->GetQuestStatus(QUEST_HEROES_OF_THE_HORDE);
    return heroes == QUEST_STATUS_NONE || heroes == QUEST_STATUS_INCOMPLETE;
}

// The player's event Orkuses around the player (summoned by the player). Legion has no list of a unit's plain summons (MoP's
// GetSummons): a grid search over 300 yards, which covers his event range (250 yards); one left farther behind (after a teleport
// on the same map) unsummons himself once he is updated near the player again, or goes with his grid.
void GetHeroesOrkuses(Player* player, std::list<Creature*>& orkuses)
{
    std::list<Creature*> creatures;
    player->GetCreatureListWithEntryInGrid(creatures, NPC_ORKUS_HEROES, 300.0f);
    for (Creature* orkus : creatures)
    {
        if (!orkus->isSummon() || orkus->ToTempSummon()->GetSummonerGUID() != player->GetGUID())
            continue;
        if (!orkus->IsInWorld() || orkus->IsDespawn() || !orkus->IsAlive())
            continue;
        if (orkus->IsAIEnabled)
            orkuses.push_back(orkus);
        else
            orkus->DespawnOrUnsummon();
    }
}

// One event Orkus of the player's: he comes running from a little way off (ours). Only one within his event range is kept, and
// every other one of the player's goes with his actors.
void SummonHeroesOrkus(Player* player)
{
    if (!player->IsInWorld() || !player->IsAlive() || player->isInFlight() || player->GetVehicle() || !WantsHeroesOrkus(player))
        return;

    std::list<Creature*> orkuses;
    GetHeroesOrkuses(player, orkuses);

    bool found = false;
    for (Creature* orkus : orkuses)
    {
        if (!found && orkus->IsWithinDist(player, 250.0f))
            found = true;
        else
            orkus->AI()->DoAction(ACTION_HEROES_DISCARD);
    }

    if (found)
        return;

    // At the turn-in of They Will Never Expect This... the companion is still with the player: the event Orkus comes in his spot,
    // facing his way and on his side of the player, so the player sees one Orkus go on. The companion stays under him for a second
    // (a summon of a player's is sent as CREATE_OBJECT2, Object::BuildCreateUpdateBlockForPlayer, which the client fades in [inferred])
    // and then goes; he is passive and without quest flags meanwhile. A companion on his way out or far behind is not taken over.
    if (Creature* companion = GetPurgationIsleOrkus(player))
    {
        if (companion->IsWithinDist(player, 100.0f) && !companion->GetVehicle())
        {
            Position pos = companion->GetPosition();
            if (TempSummon* orkus = player->SummonCreature(NPC_ORKUS_HEROES, pos, TEMPSUMMON_MANUAL_DESPAWN, 0, 0, player->GetGUID()))
            {
                if (npc_hillsbrad_orkus_heroes* ai = dynamic_cast<npc_hillsbrad_orkus_heroes*>(orkus->AI()))
                    ai->TakeOver(companion);
                companion->SetUInt32Value(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_NONE);
                companion->CombatStop(true);
                companion->SetReactState(REACT_PASSIVE);
                companion->ToTempSummon()->UnSummon(1 * IN_MILLISECONDS);
                return;
            }
        }
    }

    float x, y, z;
    player->GetNearPoint(player, x, y, z, 0.0f, 15.0f, player->GetOrientation() + float(M_PI));
    player->SummonCreature(NPC_ORKUS_HEROES, { x, y, z, player->GetOrientation() }, TEMPSUMMON_MANUAL_DESPAWN, 0, 0, player->GetGUID());
}

} // namespace

// 90130 - Purgation Isle Summon Controller I
// The player's aura on Purgation Isle (spell_area, area 896; its casting requirement area group 2852 = area 896) while the
// companion Orkus goes with the player; on leaving the isle it goes and Orkus with it (Wowhead comment on 28397: "he evaporated
// about halfway to shore, and didn't show up again till I was back on the island"). Its effect 0 is a dummy: here it brings Orkus
// (Summon Orkus 90132). Its periodic trigger every 30 s, Orkus Broadcast (90129, a dummy), is his chatter: one of the sixteen lines
// Wowhead quotes for 48470 (broadcast texts 48698 .. 48719; "much more chatty than Dumass and Johnny Awesome"), out of combat (ours),
// to his owner only. The aura also checks every 5 s for a missing Orkus (ours) and says a line every sixth check.
class spell_hillsbrad_purgation_isle_summon_controller : public AuraScript
{
    PrepareAuraScript(spell_hillsbrad_purgation_isle_summon_controller);

    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_SUMMON_ORKUS_PURGATION_ISLE, SPELL_COMMANDING_SHOUT });
    }

    void OnApply(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        // At login the aura can come back before the player is in the world: the first periodic tick brings him then
        if (Player* player = GetTarget()->ToPlayer())
            SummonPurgationIsleOrkus(player);
    }

    void OnRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        SendPurgationIsleOrkusAway(GetTarget());
        GetTarget()->RemoveAurasDueToSpell(SPELL_SUMMON_ORKUS_PURGATION_ISLE);
    }

    void CalcPeriodic(AuraEffect const* /*aurEff*/, bool& isPeriodic, int32& amplitude)
    {
        isPeriodic = true;
        amplitude = 5 * IN_MILLISECONDS;
    }

    void OnPeriodic(AuraEffect const* aurEff)
    {
        PreventDefaultAction();

        Player* player = GetTarget()->ToPlayer();
        if (!player || !player->IsInWorld())
            return;

        if (!WantsPurgationIsleOrkus(player))
        {
            Remove();
            return;
        }

        SummonPurgationIsleOrkus(player);

        // Orkus Broadcast: every 30 s (the spell's period), a line for his owner
        if (aurEff->GetTickNumber() % 6 == 0)
            if (Creature* orkus = GetPurgationIsleOrkus(player))
                if (!orkus->isInCombat() && !player->isInCombat() && orkus->IsWithinDist(player, 30.0f))
                    TalkToPlayer(orkus, TALK_ORKUS_CHATTER, player);
    }

    void Register() override
    {
        OnEffectApply += AuraEffectApplyFn(spell_hillsbrad_purgation_isle_summon_controller::OnApply, EFFECT_0, SPELL_AURA_DUMMY, AURA_EFFECT_HANDLE_REAL);
        AfterEffectRemove += AuraEffectRemoveFn(spell_hillsbrad_purgation_isle_summon_controller::OnRemove, EFFECT_0, SPELL_AURA_DUMMY, AURA_EFFECT_HANDLE_REAL);
        DoEffectCalcPeriodic += AuraEffectCalcPeriodicFn(spell_hillsbrad_purgation_isle_summon_controller::CalcPeriodic, EFFECT_1, SPELL_AURA_PERIODIC_TRIGGER_SPELL);
        OnEffectPeriodic += AuraEffectPeriodicFn(spell_hillsbrad_purgation_isle_summon_controller::OnPeriodic, EFFECT_1, SPELL_AURA_PERIODIC_TRIGGER_SPELL);
    }
};

// 90206 - Purgation Isle Summon Controller II
// The player's aura in Hillsbrad Foothills (spell_area, zone 267; area group 2822 = zone 267, so the event Orkus also goes with Kasha
// to Tarren Mill) from They Will Never Expect This... turned in until Heroes of the Horde! is done. Its only effect is a dummy: here
// it brings the event Orkus 48503, summoned directly rather than by Summon Orkus 90205 (SummonProperties 3081: personal ally, no
// duration), and checks every 5 s that the player has one (ours). Leaving the zone sends him away, unless Kasha already carries him.
class spell_hillsbrad_purgation_isle_summon_controller_heroes : public AuraScript
{
    PrepareAuraScript(spell_hillsbrad_purgation_isle_summon_controller_heroes);

    void OnApply(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        if (Player* player = GetTarget()->ToPlayer())
            SummonHeroesOrkus(player);
    }

    void OnRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        Player* player = GetTarget()->ToPlayer();
        if (!player || !player->IsInWorld())
            return;

        std::list<Creature*> orkuses;
        GetHeroesOrkuses(player, orkuses);
        for (Creature* orkus : orkuses)
            orkus->AI()->DoAction(ACTION_HEROES_DISMISS);
    }

    void CalcPeriodic(AuraEffect const* /*aurEff*/, bool& isPeriodic, int32& amplitude)
    {
        isPeriodic = true;
        amplitude = 5 * IN_MILLISECONDS;
    }

    void OnPeriodic(AuraEffect const* /*aurEff*/)
    {
        Player* player = GetTarget()->ToPlayer();
        if (!player || !player->IsInWorld())
            return;

        QuestStatus heroes = player->GetQuestStatus(QUEST_HEROES_OF_THE_HORDE);
        if (heroes == QUEST_STATUS_COMPLETE || heroes == QUEST_STATUS_REWARDED)
        {
            Remove();
            return;
        }

        SummonHeroesOrkus(player);
    }

    void Register() override
    {
        OnEffectApply += AuraEffectApplyFn(spell_hillsbrad_purgation_isle_summon_controller_heroes::OnApply, EFFECT_0, SPELL_AURA_DUMMY, AURA_EFFECT_HANDLE_REAL);
        AfterEffectRemove += AuraEffectRemoveFn(spell_hillsbrad_purgation_isle_summon_controller_heroes::OnRemove, EFFECT_0, SPELL_AURA_DUMMY, AURA_EFFECT_HANDLE_REAL);
        DoEffectCalcPeriodic += AuraEffectCalcPeriodicFn(spell_hillsbrad_purgation_isle_summon_controller_heroes::CalcPeriodic, EFFECT_0, SPELL_AURA_DUMMY);
        OnEffectPeriodic += AuraEffectPeriodicFn(spell_hillsbrad_purgation_isle_summon_controller_heroes::OnPeriodic, EFFECT_0, SPELL_AURA_DUMMY);
    }
};

// From the hilltop Kasha climbs to 130 yards and crosses the foothills straight to Tarren Mill, 24 yards or more over the terrain
// and the trees, and comes down in front of High Warlord Cromush.
Position const HeroesFlightPath[] =
{
    { -1000.0f,  180.0f, 130.0f, 0.0f },
    {  -500.0f, -380.0f, 130.0f, 0.0f },
    {  -150.0f, -770.0f, 120.0f, 0.0f },
    {   -60.0f, -880.0f, 100.0f, 0.0f },
    {   -25.0f, -905.0f,  75.0f, 0.0f },
    {   -18.0f, -913.0f,  62.0f, 0.0f }
};

Position const HeroesTarrenMillLandingPos = { -18.0f, -913.0f, 54.5f, 4.71f };
Position const HeroesOrkusBodyPos = { -17.5f, -918.5f, 54.4f, 1.6f };
Position const HeroesPlayerExitPos = { -21.5f, -915.0f, 54.5f, 4.71f };
// Where the perched Kasha 48576 (146950203) sits on the roof above Cromush; she takes over there at the end
Position const HeroesKashaPerchPos = { -21.1076f, -933.026f, 71.5233f, 0.380397f };

float const HeroesFlightSpeedRate = 3.0f;

// How long past the flight's own duration Kasha waits for her landing at Tarren Mill before she sets the player down anyway
uint32 const HeroesFlightOverdueMs = 10000;

// 48504 - Kasha
// Called by Orkus once the player holds the plans (Summon Kasha 90278, personal, spell_target_position in the sky north-east of the
// camp). She comes down beside the player and takes them up (seat 1), circles once over the fight and swoops down to snatch Orkus
// out of it (seat 0), and flies to Tarren Mill while he dies; there she sets the player and his body down before Cromush, and the
// player is credited. During Cromush's lines he walks to the body and lifts it in his arms (a vehicle for the moment); she takes it
// from him and carries it up to the roof, where the perched Kasha holds it from then on (48576 with accessory 48575). The credit is given
// directly: Quest Complete 28400 (90379) is aimed at her master, which a summon with no owner does not have here. Cromush's lines
// follow (to the player only); she settles on the roof where the perched Kasha takes over when the player is given its detection
// in Finish (the credit's spell_area gives it at the landing already: it is taken off again until then, so that the two never
// stand on the roof together).
// As on the Road to Purgation, she is an active object, and once she has taken off the player always arrives at Tarren Mill: on her
// landing; when the player gets off on the way (seat 9115 has CAN_ENTER_OR_EXIT), which would otherwise drop them from up to 130
// yd; and when the landing does not come in time (SetDownAtTarrenMill), watched by her own overdue event and by the player. Before
// the take-off, getting off ends the event (the player keeps the plans and Kasha is called again on the isle), and so does a player
// who got off by being teleported elsewhere.
struct npc_hillsbrad_kasha_heroes : public VehicleAI
{
    explicit npc_hillsbrad_kasha_heroes(Creature* creature) : VehicleAI(creature) { }

    void IsSummonedBy(Unit* summoner) override
    {
        if (Player* player = summoner->ToPlayer())
            _playerGUID = player->GetGUID();

        me->SetReactState(REACT_PASSIVE);
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);
        KeepAloft(me);
        me->setActive(true);
        me->SetSpeed(MOVE_RUN, HeroesFlightSpeedRate);
        me->SetSpeed(MOVE_FLIGHT, HeroesFlightSpeedRate);

        _events.ScheduleEvent(EVENT_KASHA_APPROACH, 500ms);
    }

    void DoAction(int32 const action) override
    {
        if (action == ACTION_HEROES_ABORT)
            Leave();
        else if (action == ACTION_KASHA_STAND_DOWN && !_arrived)
        {
            // The player's watchdog sets the player down and credits them: she and the dying Orkus only go
            _arrived = true;
            _events.Reset();
            if (Creature* orkus = ObjectAccessor::GetCreature(*me, _orkusGUID))
                orkus->DespawnOrUnsummon();
            me->DespawnOrUnsummon(500);
        }
    }

    void PassengerBoarded(Unit* passenger, int8 /*seatId*/, bool apply) override
    {
        if (apply || passenger->GetGUID() != _playerGUID)
            return;

        // Called from Vehicle::RemovePassenger while the player's vehicle is still set (Unit::_ExitVehicle clears it after)
        _riderLeft = true;
        if (_started && !_arrived)
            GotOff(passenger->ToPlayer());
    }

    void MovementInform(uint32 type, uint32 pointId) override
    {
        if (type != POINT_MOTION_TYPE && type != EFFECT_MOTION_TYPE)
            return;

        switch (pointId)
        {
            case POINT_KASHA_ABOVE_PLAYER:
                _events.ScheduleEvent(EVENT_KASHA_LAND_BY_PLAYER, 100ms);
                break;
            case POINT_KASHA_BY_PLAYER:
                _events.ScheduleEvent(EVENT_KASHA_PICK_UP_PLAYER, 300ms);
                break;
            case POINT_KASHA_ABOVE_ORKUS:
                _events.ScheduleEvent(EVENT_KASHA_GRAB_ORKUS, 300ms);
                break;
            case POINT_KASHA_FLIGHT:
                _events.ScheduleEvent(EVENT_KASHA_LAND, 100ms);
                break;
            case POINT_KASHA_TARREN_MILL:
                _events.ScheduleEvent(EVENT_KASHA_ARRIVE, 500ms);
                break;
            case POINT_KASHA_PERCH_APPROACH:
                _events.ScheduleEvent(EVENT_KASHA_PERCH_LAND, 100ms);
                break;
            case POINT_KASHA_PERCH:
                me->SetFacingTo(HeroesKashaPerchPos.GetOrientation());
                break;
            default:
                break;
        }
    }

    void UpdateAI(uint32 diff) override
    {
        VehicleAI::UpdateAI(diff);

        Player* player = ObjectAccessor::GetPlayer(*me, _playerGUID);
        if (!player || !player->IsInWorld())
        {
            Leave();
            return;
        }

        // The player died before the landing (by now off her: Unit::setDeathState gets a dying passenger off): the event ends,
        // nobody is carried or teleported. Before the take-off too: she does not wait by the body.
        if (!_arrived && !player->IsAlive())
        {
            Leave();
            return;
        }

        // Once the player got off on the way, EVENT_KASHA_GOT_OFF decides: the events must go on running
        if (_started && !_arrived && !_gotOff && player->GetVehicleBase() != me)
        {
            GotOff(player);
            return;
        }

        // From the landing until Finish this Kasha settles on the perched Kasha's roof spot: the perched one's detection, which
        // the credit, a turn-in to Cromush during his lines (SetQuestUpdate) or an area change can give back, stays off until
        // Finish's area-aura check, so that the two never stand there together
        if (_hidePerch && player->HasAura(SPELL_DETECT_QUEST_INVIS_ZONE_5))
            player->RemoveAurasDueToSpell(SPELL_DETECT_QUEST_INVIS_ZONE_5);

        _events.Update(diff);

        while (uint32 eventId = _events.ExecuteEvent())
        {
            uint32 nextMs = 0;

            switch (eventId)
            {
                case EVENT_KASHA_APPROACH:
                    me->GetMotionMaster()->MovePoint(POINT_KASHA_ABOVE_PLAYER, player->GetPositionX(), player->GetPositionY(), player->GetPositionZ() + 12.0f, false);
                    break;
                case EVENT_KASHA_LAND_BY_PLAYER:
                {
                    Position landing;
                    player->GetNearPoint2D(landing.m_positionX, landing.m_positionY, 3.0f, player->GetOrientation() + float(M_PI) / 2.0f);
                    landing.m_positionZ = GroundZ(me, landing.GetPositionX(), landing.GetPositionY(), player->GetPositionZ());
                    landing.SetOrientation(player->GetOrientation());
                    me->GetMotionMaster()->MoveLand(POINT_KASHA_BY_PLAYER, landing);
                    break;
                }
                case EVENT_KASHA_PICK_UP_PLAYER:
                    if (player->IsAlive() && !player->GetVehicle())
                    {
                        _riderLeft = false;
                        player->EnterVehicle(me, SEAT_PLAYER);
                    }
                    _events.ScheduleEvent(EVENT_KASHA_WAIT_FOR_RIDER, 1s);
                    break;
                case EVENT_KASHA_WAIT_FOR_RIDER:
                    if (player->GetVehicleBase() == me)
                    {
                        // Seated: whatever still fights the player on the hilltop is left behind (ours). A logout from here on is
                        // set down on the Purgation Isle beach at the next login.
                        _started = true;
                        RememberKashaSetDown(player, QUEST_HEROES_OF_THE_HORDE, HeroesRetryPos);
                        player->CombatStop(true);
                        player->getHostileRefManager().deleteReferences();
                        _events.ScheduleEvent(EVENT_KASHA_FETCH_ORKUS, 1s);
                    }
                    else if (++_boardTries < 30)
                        _events.ScheduleEvent(EVENT_KASHA_PICK_UP_PLAYER, 1s);
                    else
                    {
                        Leave();
                        return;
                    }
                    break;
                case EVENT_KASHA_FETCH_ORKUS:
                    if (Creature* orkus = FindPrivateCreatureOf(player, NPC_ORKUS_HEROES, 150.0f))
                    {
                        // She circles once over the fight, "watching as Orkus' health drops, but flies around and picks him up
                        // before he dies" (warcraft.wiki.gg), then swoops down onto him (he cannot die before: DamageTaken)
                        _orkusGUID = orkus->GetGUID();
                        FlySmooth(me, POINT_KASHA_ABOVE_ORKUS, CircleOverOrkus(orkus));
                    }
                    else
                        _events.ScheduleEvent(EVENT_KASHA_TAKE_OFF, 1s);
                    break;
                case EVENT_KASHA_GRAB_ORKUS:
                    if (Creature* orkus = ObjectAccessor::GetCreature(*me, _orkusGUID))
                    {
                        TalkToPlayer(orkus, TALK_ORKUS_FORGET_ABOUT_ME, player);
                        if (orkus->IsAIEnabled)
                            orkus->AI()->DoAction(ACTION_ORKUS_CARRIED);
                        orkus->setActive(true);
                        orkus->EnterVehicle(me, SEAT_ORKUS);
                    }
                    _events.ScheduleEvent(EVENT_KASHA_TAKE_OFF, 3s);
                    break;
                case EVENT_KASHA_TAKE_OFF:
                {
                    TakeOff();
                    _flying = true;
                    uint32 const flight = uint32(std::max(0, me->movespline->Duration()));
                    _events.ScheduleEvent(EVENT_KASHA_OVERDUE, Milliseconds(flight + HeroesFlightOverdueMs));
                    WatchKashaFlight(player, me, flight + HeroesFlightOverdueMs + 5000, HeroesPlayerExitPos, QUEST_HEROES_OF_THE_HORDE,
                        HeroesRetryPos, SPELL_SUMMON_KASHA_HEROES, "npc_hillsbrad_kasha_heroes (player watchdog)", ACTION_KASHA_STAND_DOWN);
                    if (ObjectAccessor::GetCreature(*me, _orkusGUID))
                        _events.ScheduleEvent(EVENT_KASHA_ORKUS_TALK, 6s);
                    break;
                }
                case EVENT_KASHA_OVERDUE:
                    // The landing did not come (the end of the flight was lost): the player arrives at Tarren Mill all the same
                    LogKashaOverdue("npc_hillsbrad_kasha_heroes", me, player);
                    if (!player->IsAlive())
                    {
                        Leave();
                        return;
                    }
                    SetDownAtTarrenMill(player);
                    break;
                case EVENT_KASHA_GOT_OFF:
                    // Still where they got off: set down at Tarren Mill. Gone elsewhere (only where they are by now tells): the event
                    // ends early.
                    if (player->IsAlive() && !player->GetVehicle() && !player->IsBeingTeleported() && player->GetMapId() == _gotOffMapId
                        && player->GetExactDist(&_gotOffAt) < 30.0f)
                        SetDownAtTarrenMill(player);
                    else
                    {
                        RestoreAfterKashaFlight(player);
                        Leave();
                        return;
                    }
                    break;
                case EVENT_KASHA_ORKUS_TALK:
                    OrkusTalk(player, TALK_ORKUS_CAME_BACK);
                    nextMs = 8000;
                    break;
                case EVENT_KASHA_ORKUS_TALK + 1:
                    OrkusTalk(player, TALK_ORKUS_ASK_OF_YOU);
                    nextMs = 10000;
                    break;
                case EVENT_KASHA_ORKUS_TALK + 2:
                    OrkusTalk(player, TALK_ORKUS_TAKE_CARE_OF_KASHA);
                    nextMs = 9000;
                    break;
                case EVENT_KASHA_ORKUS_TALK + 3:
                    OrkusTalk(player, TALK_ORKUS_BEST_FRIEND);
                    nextMs = 8000;
                    break;
                case EVENT_KASHA_ORKUS_TALK + 4:
                    OrkusTalk(player, TALK_ORKUS_SOMEWHERE_SAFE);
                    _events.ScheduleEvent(EVENT_KASHA_ORKUS_DIES, 4s);
                    break;
                case EVENT_KASHA_ORKUS_DIES:
                    if (Creature* orkus = ObjectAccessor::GetCreature(*me, _orkusGUID))
                        SetLifeless(orkus);
                    break;
                case EVENT_KASHA_LAND:
                {
                    Position landing = HeroesTarrenMillLandingPos;
                    landing.m_positionZ = GroundZ(me, landing.GetPositionX(), landing.GetPositionY(), landing.GetPositionZ());
                    me->GetMotionMaster()->MoveLand(POINT_KASHA_TARREN_MILL, landing);
                    break;
                }
                case EVENT_KASHA_ARRIVE:
                    _arrived = true;
                    _landed = true;
                    _hidePerch = true;
                    _events.CancelEvent(EVENT_KASHA_ORKUS_DIES);
                    _events.CancelEvent(EVENT_KASHA_OVERDUE);
                    if (Creature* orkus = ObjectAccessor::GetCreature(*me, _orkusGUID))
                    {
                        if (orkus->GetVehicleBase() == me)
                            orkus->ExitVehicle(&HeroesOrkusBodyPos);
                        SetLifeless(orkus);
                    }
                    if (player->GetVehicleBase() == me)
                        player->ExitVehicle(&HeroesPlayerExitPos);
                    player->RemoveAurasDueToSpell(VEHICLE_SPELL_PARACHUTE);
                    ForgetKashaSetDown(player);
                    CreditSceneQuest(player, QUEST_HEROES_OF_THE_HORDE);
                    // The credit applies the perched Kasha's detection at once (spell_area 90116, area 272), while this Kasha
                    // still has to settle on that roof spot: she shows there only from Finish on, as on MoP
                    player->RemoveAurasDueToSpell(SPELL_DETECT_QUEST_INVIS_ZONE_5);
                    ScheduleGravityRestore(player);
                    // She waits by the body: Cromush lifts it during his lines, and she takes it from him for the roof
                    // (EVENT_KASHA_TAKE_BODY, then EVENT_KASHA_PERCH)
                    _events.ScheduleEvent(EVENT_KASHA_CROMUSH_TALK, 2s);
                    break;
                case EVENT_KASHA_PERCH:
                {
                    // Up over the eaves, then down onto the roof
                    me->SetSpeed(MOVE_RUN, 1.0f);
                    me->SetSpeed(MOVE_FLIGHT, 1.0f);
                    FlySmooth(me, POINT_KASHA_PERCH_APPROACH, { me->GetPosition(),
                        { me->GetPositionX(), me->GetPositionY(), HeroesKashaPerchPos.GetPositionZ() + 8.0f, 0.0f },
                        { HeroesKashaPerchPos.GetPositionX(), HeroesKashaPerchPos.GetPositionY(), HeroesKashaPerchPos.GetPositionZ() + 8.0f, 0.0f } });
                    break;
                }
                case EVENT_KASHA_PERCH_LAND:
                    me->GetMotionMaster()->MoveLand(POINT_KASHA_PERCH, HeroesKashaPerchPos);
                    break;
                case EVENT_KASHA_TAKE_BODY:
                    // From Cromush's arms (or from the ground, if he could not lift it) into her claws, and up onto the roof,
                    // where the perched Kasha 48576 holds it from Finish on (vehicle 1337, accessory 48575)
                    if (Creature* orkus = ObjectAccessor::GetCreature(*me, _orkusGUID))
                    {
                        if (orkus->GetVehicle())
                            orkus->ExitVehicle();
                        orkus->EnterVehicle(me, SEAT_ORKUS);
                        SetLifeless(orkus);
                    }
                    ReleaseCromush();
                    _events.ScheduleEvent(EVENT_KASHA_PERCH, 2s);
                    break;
                case EVENT_KASHA_CROMUSH_TALK:
                case EVENT_KASHA_CROMUSH_TALK + 1:
                case EVENT_KASHA_CROMUSH_TALK + 2:
                case EVENT_KASHA_CROMUSH_TALK + 3:
                case EVENT_KASHA_CROMUSH_TALK + 4:
                case EVENT_KASHA_CROMUSH_TALK + 5:
                case EVENT_KASHA_CROMUSH_TALK + 6:
                {
                    // To the player only: a line of a world NPC said normally would reach everyone at Tarren Mill
                    static uint32 const pausesMs[] = { 4000, 4000, 4000, 4000, 7000, 8000, 8000 };
                    uint32 line = eventId - EVENT_KASHA_CROMUSH_TALK;
                    Creature* cromush = me->FindNearestCreature(NPC_HIGH_WARLORD_CROMUSH, 40.0f);
                    // "He... He died to get this here?": he goes to the body; "%s lifts Orkus' lifeless body up.": he does
                    if (cromush && line == 2)
                        CromushToBody(cromush);
                    else if (cromush && line == 3)
                        CromushLiftsBody(cromush);
                    if (cromush)
                        TalkToPlayer(cromush, uint8(TALK_CROMUSH_WHAT_HAPPENED + line), player);
                    // After "Do not mourn Orkus...", Kasha takes the body from him
                    if (line == 4)
                        _events.ScheduleEvent(EVENT_KASHA_TAKE_BODY, 3s);
                    if (line == 6)
                        _events.ScheduleEvent(EVENT_KASHA_FINISH, Milliseconds(pausesMs[line]));
                    else
                        nextMs = pausesMs[line];
                    break;
                }
                case EVENT_KASHA_FINISH:
                    Finish(player);
                    return;
                default:
                    break;
            }

            if (nextMs)
                _events.ScheduleEvent(eventId + 1, Milliseconds(nextMs));
        }
    }

private:
    void TakeOff()
    {
        std::vector<Position> path;
        path.push_back(me->GetPosition());
        path.push_back({ me->GetPositionX(), me->GetPositionY(), std::max(me->GetPositionZ() + 10.0f, 135.0f), 0.0f });
        for (Position const& node : HeroesFlightPath)
            path.push_back(node);

        FlySmooth(me, POINT_KASHA_FLIGHT, path);
    }

    void OrkusTalk(Player* player, uint8 textId)
    {
        if (Creature* orkus = ObjectAccessor::GetCreature(*me, _orkusGUID))
            TalkToPlayer(orkus, textId, player);
    }

    // The player is off before the landing. On the hill, dead or logging out: the event ends early (Leave). In the air, the player
    // is held where they got off (from their next update: PassengerBoarded runs inside Vehicle::RemovePassenger, before the exit is
    // sent) and 300 ms later either set down at Tarren Mill or, if they were teleported away, the event ends.
    void GotOff(Player* player)
    {
        if (_gotOff)
            return;

        if (!_flying || !player || !player->IsInWorld() || player->GetSession()->PlayerLogout() || !player->IsAlive())
        {
            Leave();
            return;
        }

        _gotOff = true;
        _gotOffMapId = player->GetMapId();
        _gotOffAt = player->GetPosition();
        player->AddDelayedEvent(1, [player]()
        {
            if (player->IsInWorld() && player->IsAlive() && !player->GetVehicle())
                HoldInAir(player);
        });
        // A logout during the hold keeps the entry remembered at the boarding (set down on the isle, where the event can be had
        // again). A teleport to another map (a dungeon-finder pop, an accepted summon) also takes the player off here, before
        // Player::TeleportTo marks the teleport, and Kasha then no longer finds the player to forget it: the player's own delayed
        // event does, once the player is in the world on the other map (delayed events go with the player; a logout drops them).
        uint32 const gotOffMapId = _gotOffMapId;
        // Never left floating, whatever becomes of her
        player->AddDelayedEvent(3000, [player, gotOffMapId]()
        {
            RestoreAfterKashaFlight(player);
            if (player->IsInWorld() && player->GetMapId() != gotOffMapId)
                ForgetKashaSetDown(player);
        });
        _events.Reset();
        _events.ScheduleEvent(EVENT_KASHA_GOT_OFF, 300ms);
    }

    // The landing without the flight: Kasha goes to her spot in front of Cromush first (the grid there loaded for her and for Orkus,
    // who is made active too: a creature moved into an unloaded grid is removed), then Orkus' body, and the player is set down there
    // and credited (SetDownFromKasha: off where Kasha was, held, teleported 300 ms later). The scene goes on as after a landing.
    void SetDownAtTarrenMill(Player* player)
    {
        _arrived = true;
        _hidePerch = true;
        _events.Reset();

        Creature* orkus = ObjectAccessor::GetCreature(*me, _orkusGUID);
        if (orkus && orkus->GetVehicleBase() == me)
            orkus->ExitVehicle();

        SetDownFromKasha(player, _riderLeft ? nullptr : me, HeroesPlayerExitPos, QUEST_HEROES_OF_THE_HORDE, HeroesRetryPos, true,
            SPELL_DETECT_QUEST_INVIS_ZONE_5);

        me->GetMap()->LoadGrid(HeroesTarrenMillLandingPos.GetPositionX(), HeroesTarrenMillLandingPos.GetPositionY());
        Position landing = HeroesTarrenMillLandingPos;
        landing.m_positionZ = GroundZ(me, landing.GetPositionX(), landing.GetPositionY(), landing.GetPositionZ());
        me->GetMotionMaster()->Clear();
        me->NearTeleportTo(landing.GetPositionX(), landing.GetPositionY(), landing.GetPositionZ(), landing.GetOrientation());

        if (orkus)
        {
            orkus->setActive(true);
            orkus->NearTeleportTo(HeroesOrkusBodyPos.GetPositionX(), HeroesOrkusBodyPos.GetPositionY(), HeroesOrkusBodyPos.GetPositionZ(),
                HeroesOrkusBodyPos.GetOrientation());
            SetLifeless(orkus);
        }

        _events.ScheduleEvent(EVENT_KASHA_CROMUSH_TALK, 2s);
    }

    // Orkus is dead: lying still, as Cromush finds him
    static void SetLifeless(Creature* orkus)
    {
        orkus->SetFlag(UNIT_FIELD_FLAGS_2, UNIT_FLAG2_FEIGN_DEATH);
        orkus->SetFlag(OBJECT_FIELD_DYNAMIC_FLAGS, UNIT_DYNFLAG_DEAD);
        orkus->SetStandState(UNIT_STAND_STATE_DEAD);
    }

    // The scene is over: the perched Kasha takes over on the roof, and Orkus' body goes with Cromush's last words
    void Finish(Player* player)
    {
        _events.Reset();
        _hidePerch = false;
        if (!player)
            player = ObjectAccessor::GetPlayer(*me, _playerGUID);
        if (player && player->IsInWorld())
        {
            // Summon Kasha's hidden dummy aura (effect 1, no duration) would otherwise stay on the player
            player->RemoveAurasDueToSpell(SPELL_SUMMON_KASHA_HEROES);
            player->UpdateAreaDependentAuras(player->GetAreaId());
        }
        ReleaseCromush();
        if (Creature* orkus = ObjectAccessor::GetCreature(*me, _orkusGUID))
            orkus->DespawnOrUnsummon();
        me->DespawnOrUnsummon();
    }

    // One loop around Orkus at 16 yd, 14 yd over him (and 10 or more over the ground under each point), starting on her side of
    // him, and down to 5 yd over him for the grab
    std::vector<Position> CircleOverOrkus(Creature* orkus) const
    {
        float const radius = 16.0f;
        float const start = orkus->GetAngle(me);
        std::vector<Position> path;
        path.push_back(me->GetPosition());
        for (uint8 i = 0; i <= 8; ++i)
        {
            float const angle = Position::NormalizeOrientation(start + float(i) * float(M_PI) / 4.0f);
            float const x = orkus->GetPositionX() + radius * std::cos(angle);
            float const y = orkus->GetPositionY() + radius * std::sin(angle);
            float const z = std::max(orkus->GetPositionZ() + 14.0f, GroundZ(me, x, y, orkus->GetPositionZ()) + 10.0f);
            path.push_back({ x, y, z, 0.0f });
        }
        path.push_back({ orkus->GetPositionX(), orkus->GetPositionY(), orkus->GetPositionZ() + 5.0f, 0.0f });
        return path;
    }

    // High Warlord Cromush (a world NPC: only one player's scene at a time can borrow him) walks up to Orkus' body
    void CromushToBody(Creature* cromush)
    {
        Creature* orkus = ObjectAccessor::GetCreature(*me, _orkusGUID);
        if (!orkus || orkus->GetVehicle() || cromush->GetVehicleKit() || cromush->isInCombat())
            return;

        Position spot;
        orkus->GetNearPoint2D(spot.m_positionX, spot.m_positionY, 1.5f, orkus->GetAngle(cromush));
        spot.m_positionZ = GroundZ(cromush, spot.GetPositionX(), spot.GetPositionY(), orkus->GetPositionZ());
        _cromushGUID = cromush->GetGUID();
        cromush->SetWalk(true);
        cromush->GetMotionMaster()->MovePoint(0, spot);
    }

    // ... and lifts it up in his arms: for the moment he is a vehicle, Carry Oculeth's (4557, seat 16231: a body carried in the
    // arms, Legion's own carry pose, Set Vehicle Id 201195), which the clients around are told of (CreateVehicleKit)
    void CromushLiftsBody(Creature* cromush)
    {
        Creature* orkus = ObjectAccessor::GetCreature(*me, _orkusGUID);
        if (!orkus || orkus->GetVehicle() || cromush->GetGUID() != _cromushGUID || cromush->GetVehicleKit()
            || cromush->GetExactDist2d(orkus) > 4.0f)
            return;

        cromush->StopMoving();
        cromush->SetFacingToObject(orkus);
        if (!cromush->CreateVehicleKit(VEHICLE_CROMUSH_CARRIES_BODY, NPC_HIGH_WARLORD_CROMUSH))
            return;
        _cromushCarries = true;
        orkus->EnterVehicle(cromush, 0);
        SetLifeless(orkus);
    }

    // Cromush is himself again: no vehicle (the body is off him by now), back to his spot
    void ReleaseCromush()
    {
        if (_cromushGUID.IsEmpty())
            return;

        if (Creature* cromush = ObjectAccessor::GetCreature(*me, _cromushGUID))
        {
            if (_cromushCarries && cromush->GetVehicleKit())
                cromush->RemoveVehicleKit();
            if (cromush->IsAlive() && !cromush->isInCombat())
                cromush->GetMotionMaster()->MoveTargetedHome();
        }
        _cromushGUID.Clear();
        _cromushCarries = false;
    }

    // Cut short. Before the player was on board (she could not pick them up): only she goes, and Orkus calls another Kasha. Once
    // the player had been on board (they logged out or got off on the hill): the player's Orkus ends the event (his actors go, the
    // landed Kasha comes back and Controller II brings a new Orkus); the player keeps the plans, and that Orkus calls Kasha again as
    // soon as the player is back on Purgation Isle.
    void Leave()
    {
        if (_arrived)
        {
            Finish(nullptr);
            return;
        }

        bool wasStarted = _started;
        _events.Reset();
        _started = false;
        _arrived = true;

        Player* player = ObjectAccessor::GetPlayer(*me, _playerGUID);
        if (player && !_riderLeft && player->GetVehicleBase() == me)
            player->ExitVehicle();

        // A player who died before getting on: the whole event ends too (Orkus' actors go)
        if (wasStarted || (player && player->IsInWorld() && !player->IsAlive()))
        {
            Creature* orkus = ObjectAccessor::GetCreature(*me, _orkusGUID);
            if (!orkus && player && player->IsInWorld())
                orkus = FindPrivateCreatureOf(player, NPC_ORKUS_HEROES, 300.0f);
            if (orkus && orkus->IsAIEnabled)
                orkus->AI()->DoAction(ACTION_HEROES_ABORT);
            else if (orkus)
                orkus->DespawnOrUnsummon();
        }

        if (player && player->IsInWorld())
        {
            player->RemoveAurasDueToSpell(SPELL_SUMMON_KASHA_HEROES);
            if (wasStarted)
                player->UpdateAreaDependentAuras(player->GetAreaId());
        }
        // The event ends on the isle (got off on the hill, died, teleported away): no set-down at the next login; a logging-out
        // player keeps the entry
        ForgetKashaSetDown(player);

        me->DespawnOrUnsummon();
    }

    EventMap _events;
    ObjectGuid _playerGUID;
    ObjectGuid _orkusGUID;
    uint32 _boardTries = 0;
    bool _started = false;
    bool _arrived = false;
    bool _flying = false;                       // taken off for Tarren Mill
    bool _landed = false;                       // landed there
    bool _gotOff = false;                       // the player got off on the way (EVENT_KASHA_GOT_OFF decides)
    bool _riderLeft = false;                    // the player is off her (PassengerBoarded)
    bool _hidePerch = false;                    // landed at Tarren Mill, Finish not yet: the perched Kasha's detection stays off
    ObjectGuid _cromushGUID;                    // Cromush, while this scene has him at the body
    bool _cromushCarries = false;               // this scene made him a vehicle (CromushLiftsBody)
    uint32 _gotOffMapId = 0;
    Position _gotOffAt;
};

/*######
## Studies in Lethality (28324): the anger meter
######*/

// Sourced: the bar is Lethality Analyzer 88375 (aura 346, UnitPowerBar 24 "Blight Sample": 0 to 250, starts at 0, no regeneration or
// decay) and fills by one per sample through Specimen Collected 88769 (energize alternate power +1, kill credit 48290); the three
// anger auras Slime Anger 89783/89784/89785 (force reaction of faction 1179 "Slime", the Blight Slimes' faction (template 2357), to
// Unfriendly, Unfriendly and Hostile; 20 minutes each) and their three warnings (broadcast_text 48491-48493). warcraft.wiki.gg: the
// meter comes with the quest, the slimes start neutral, turn unfriendly with those warnings as the player samples them and hostile
// "near completion". The only source for hostile at half the meter is one Wowhead comment (quest 28324, 2010-12-04). Later Wowhead
// comments say a logout resets the meter to 0 while the samples still count: in Legion the bar comes from spell_area
// (2026_11_16_23), whose auras are never saved, so a relog gives a fresh bar, as those comments say, and calm slimes.
// Ours: no source applies these spells (no sniffed spell_area, SmartAI or script). The bar comes with the quest and goes at its
// completion or abandonment (spell_area); the anger level follows the meter (Level I from a fifth, Level II from two fifths, Level
// III from half), each sample refreshes it, and when a level runs out it falls to the one below; abandoning the quest calms the
// slimes at once. Sampling does not start combat (Collect Specimen and Depleted carry SPELL_ATTR1_NO_THREAT, Spell.cpp:3010), so a
// slime only fights the player once Level III makes it hostile: then the sampled slime attacks at once, the others on sight.
// Groupmates get 88769's kill credit but not its energize, so a groupmate's quest count runs ahead of their own meter and anger.
enum StudiesInLethality
{
    QUEST_STUDIES_IN_LETHALITY                  = 28324,
    ZONE_HILLSBRAD_FOOTHILLS                    = 267,

    SPELL_LETHALITY_ANALYZER                    = 88375,
    SPELL_SLIME_ANGER_LEVEL_1                   = 89783,
    SPELL_SLIME_ANGER_LEVEL_2                   = 89784,
    SPELL_SLIME_ANGER_LEVEL_3                   = 89785,

    // Blight Slime 48136: creature_text groups 0-2, boss whispers 48491 "The Blight Slimes are beginning to react negatively towards
    // your prodding.", 48492 "The Blight Slimes are getting ANGRY!", 48493 "The Blight Slimes want your blood!"
    TALK_SLIMES_REACT_NEGATIVELY                = 0,
};

static uint32 const SlimeAngerSpells[3] = { SPELL_SLIME_ANGER_LEVEL_1, SPELL_SLIME_ANGER_LEVEL_2, SPELL_SLIME_ANGER_LEVEL_3 };

// The player's anger level, 0 (none) to 3
static uint8 GetSlimeAngerLevel(Player* player)
{
    for (uint8 level = 3; level > 0; --level)
        if (player->HasAura(SlimeAngerSpells[level - 1]))
            return level;
    return 0;
}

static void SetSlimeAngerLevel(Player* player, uint8 level)
{
    for (uint8 i = 0; i < 3; ++i)
        if (i + 1 != level)
            player->RemoveAurasDueToSpell(SlimeAngerSpells[i]);

    if (level)
        player->CastSpell(player, SlimeAngerSpells[level - 1], true);
}

// 88769 - Specimen Collected (cast by the Blight Slime on the player for every Depleted it takes, SmartAI 48136 id 1)
class spell_hillsbrad_specimen_collected : public SpellScript
{
    PrepareSpellScript(spell_hillsbrad_specimen_collected);

    void UpdateAnger()
    {
        Player* player = GetHitPlayer();
        if (!player || !player->HasAura(SPELL_LETHALITY_ANALYZER))
            return;

        int32 maxPower = player->GetMaxPower(POWER_ALTERNATE);
        if (maxPower <= 0)
            return;

        int32 power = player->GetPower(POWER_ALTERNATE);
        uint8 level = 0;
        if (power * 2 >= maxPower)
            level = 3;
        else if (power * 5 >= maxPower * 2)
            level = 2;
        else if (power * 5 >= maxPower)
            level = 1;

        uint8 oldLevel = GetSlimeAngerLevel(player);
        if (level == oldLevel)
        {
            if (level)
                if (Aura* aura = player->GetAura(SlimeAngerSpells[level - 1]))
                    aura->RefreshDuration();
        }
        else
        {
            // Rising comes with its warning, to the sampler only; lower (a fresh meter after a relog) without one
            SetSlimeAngerLevel(player, level);
            if (level > oldLevel)
                if (Creature* slime = GetCaster() ? GetCaster()->ToCreature() : nullptr)
                    TalkToPlayer(slime, uint8(TALK_SLIMES_REACT_NEGATIVELY + level - 1), player);
        }

        // Sampling itself never starts combat, so a slime that the anger made hostile turns on the player who is sampling it
        // ("hostile to you and attack you on sight"), who may be standing still and so never come into its sight again
        if (Creature* slime = GetCaster() ? GetCaster()->ToCreature() : nullptr)
            if (slime->IsAlive() && slime->IsAIEnabled && !slime->isInCombat() && slime->IsHostileTo(player))
                slime->AI()->AttackStart(player);
    }

    void Register() override
    {
        AfterHit += SpellHitFn(spell_hillsbrad_specimen_collected::UpdateAnger);
    }
};

// 89784, 89785 - Slime Anger (Levels II and III): when one runs out, the slimes calm down by a level
class spell_hillsbrad_slime_anger : public AuraScript
{
    PrepareAuraScript(spell_hillsbrad_slime_anger);

    void CalmDown(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        if (GetTargetApplication()->GetRemoveMode() != AURA_REMOVE_BY_EXPIRE)
            return;

        if (Player* player = GetTarget()->ToPlayer())
            player->CastSpell(player, GetId() == SPELL_SLIME_ANGER_LEVEL_3 ? SPELL_SLIME_ANGER_LEVEL_2 : SPELL_SLIME_ANGER_LEVEL_1, true);
    }

    void Register() override
    {
        AfterEffectRemove += AuraEffectRemoveFn(spell_hillsbrad_slime_anger::CalmDown, EFFECT_0, SPELL_AURA_FORCE_REACTION, AURA_EFFECT_HANDLE_REAL);
    }
};

// The anger follows the meter, and goes with it: abandoning Studies in Lethality calms the slimes at once (MoP's QuestScript did it
// on the status NONE; the meter itself goes with spell_area when the quest leaves the log, RemoveActiveQuest -> SetQuestUpdate), and
// so do a login and leaving Hillsbrad, which give the player a fresh, empty meter (spell_area auras are never saved and are cast
// anew in the zone) while the Slime Anger auras are saved and kept: the slimes would stay hostile over an empty bar (ours).
class player_hillsbrad_studies_in_lethality : public PlayerScript
{
public:
    player_hillsbrad_studies_in_lethality() : PlayerScript("player_hillsbrad_studies_in_lethality") { }

    void OnQuestAbandon(Player* player, Quest const* quest) override
    {
        if (quest->GetQuestId() == QUEST_STUDIES_IN_LETHALITY)
            SetSlimeAngerLevel(player, 0);
    }

    void OnLogin(Player* player) override
    {
        if (GetSlimeAngerLevel(player))
            SetSlimeAngerLevel(player, 0);
    }

    void OnUpdateZone(Player* player, uint32 newZone, uint32 /*newArea*/) override
    {
        if (newZone != ZONE_HILLSBRAD_FOOTHILLS && GetSlimeAngerLevel(player))
            SetSlimeAngerLevel(player, 0);
    }
};

void AddSC_hillsbrad_purgation()
{
    new npc_hillsbrad_kingslayer_orkus_southshore();
    RegisterCreatureAI(npc_hillsbrad_orkus_camera);
    RegisterSpellScript(spell_hillsbrad_summon_kasha_road_to_purgation);
    RegisterAuraScript(spell_hillsbrad_ride_to_purgation);
    RegisterCreatureAI(npc_hillsbrad_kasha_road_to_purgation);
    RegisterCreatureAI(npc_hillsbrad_orkus_purgation_isle);
    RegisterAuraScript(spell_hillsbrad_purgation_isle_summon_controller);
    RegisterAuraScript(spell_hillsbrad_purgation_isle_summon_controller_heroes);
    RegisterCreatureAI(npc_hillsbrad_orkus_heroes);
    RegisterCreatureAI(npc_hillsbrad_purgation_actor);
    RegisterCreatureAI(npc_hillsbrad_kasha_heroes);
    RegisterSpellScript(spell_hillsbrad_specimen_collected);
    RegisterAuraScript(spell_hillsbrad_slime_anger);
    new player_hillsbrad_studies_in_lethality();
}
