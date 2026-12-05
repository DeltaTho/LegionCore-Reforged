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

/* Northern Barrens / Ashenvale border: the three Brutusk rides of the Mor'shan Rampart chain (port section S3)
 *
 *   13628 Got Wood?              the clicker's own Brutusk 33386 (Ride Brutusk 62885 on the parked 33374) carries him from
 *                                Mor'shan along Legion's native path 33386 to the Warsong Labor Camp.
 *   13653 Crisis at Splintertree Gorka (a private copy, 33507) rides Brutusk II 33509 back to Mor'shan with the player behind
 *                                her, through a road block, and dies there.
 *   13712 To the Rescue!         Kadrak (a private copy, 34006) rides Brutusk III 34007 with the player behind him through four
 *                                groups of elves to the battlefield before Splintertree Post's gate, where Brutusk falls.
 *
 * One mechanism for the three (npc_nb_brutusk_ride_base): the ride waits for its player on board, drives a route point by point
 * (each leg its own MovePoint with path finding, a JUMP point reached by a leap), checks every 500 ms that its player is still
 * on board, credits that player (13628: also his group nearby, by the sourced 62890), and ends exactly once on every path:
 * arrival, the player leaving the seat (the seat of 13653 / 13712 has a leave button), death, logout, a teleport, a timeout. An early end lets the player off where Brutusk is,
 * takes every rider and actor away and leaves the quest open: the giver starts a new ride at once.
 *
 * Research: internal notes plan.md "S3", dossiers\A-C.md rows 13628 / 13653 / 13712 and section 2 (A4 / A5);
 * MoP's npc_nb_brutusk_* (MoP 5.4.8 b95e8c3d, zone_northern_barrens_morshan.cpp) is the model: its lines, scene beats and
 * routes; its core work-arounds were each checked against Legion's code (coders\S3-mor-shan-rampart-scenes-and-brutusk-ride.md).
 * Sourced: every line (BroadcastText ids at the creature_text rows), the spells (7.3.5 DB2, unchanged from 5.4.8), 13628's route
 * (Legion's smart waypoints 33386, 15 points, and its credit at point 14). Ours (as MoP, no sniff or TDB scripts these rides):
 * the routes of 13653 / 13712, the actors' spots, counts and timings, the leap and ambush on 13628's path.
 *
 * Legion (checked in its code):
 * - Seats: Vehicle::AddPassenger with no seat (62885's ride aura 62896, amount 0) takes 33386's only seat 3406 although it is
 *   neither enterable nor usable by override, because Vehicle::CheckCustomCanEnter lists 33386 (MoP needed an AuraScript for it).
 *   Brutusk II / III get VehicleId 366 (the section's SQL): seat 0 = 3546 (the saddle, not enterable), seat 1 = 3549 (behind
 *   it, CAN_ENTER_OR_EXIT, a leave button). Each rider is seated by name (CONTROL_VEHICLE amount = seat + 1,
 *   AuraEffect::HandleAuraControlVehicle): the NPC first, then the player. Aura::CanStackWith lets two CONTROL_VEHICLE auras
 *   stand on one vehicle while an enterable or usable seat is free (Vehicle::GetAvailableSeatCount): seat 1 is free while the
 *   player's aura lands, so both stay.
 * - Boarding is asynchronous (VehicleJoinEvent on the passenger's next update): a rider is on board only once
 *   PassengerBoarded(apply) came; the ride checks for it 3 s after asking.
 * - 33386 is the clicker's minion (SummonProperties 1601 = SUMMON_CATEGORY_VEHICLE, Map::SummonCreature UNIT_MASK_MINION):
 *   Unit::_ExitVehicle despawns it 200 ms after its owner leaves the seat. Brutusk II / III are plain personal summons
 *   (WorldObject::SummonCreature with the player as viewer: only he and his group see them): the ride despawns them.
 * - Personal summons are seen by creatures: the live Ashenvale mobs beside the road could attack the riders. Brutusk, the NPC
 *   riders and the actors are passive and immune to players and creatures; the player is unselectable while seated (ours, as
 *   MoP), cleared whenever he leaves the seat.
 * - Every line goes to the player alone (TalkToPlayer, zone_hillsbrad_scene.h): a normal creature_text line of a personal
 *   actor would reach every player in range.
 * - CreatureAI has no Unsummoned hook here: actors also despawn once their ride is gone, and every actor has a hard life time.
 */

#include "ScriptMgr.h"
#include "ScriptedCreature.h"
#include "ScriptedGossip.h"
#include "SmartAI.h"
#include "SmartScriptMgr.h"
#include "Player.h"
#include "Map.h"
#include "MotionMaster.h"
#include "ObjectAccessor.h"
#include "TemporarySummon.h"
#include "Vehicle.h"
#include "WorldSession.h"
#include "../../EasternKingdoms/Zones/zone_hillsbrad_scene.h"   // TalkToPlayer: a line to one player only
#include <algorithm>
#include <cmath>
#include <iterator>
#include <type_traits>
#include <vector>

namespace NorthernBarrensMorshan
{
enum Misc
{
    // Quests
    QUEST_GOT_WOOD                  = 13628,
    QUEST_CRISIS_AT_SPLINTERTREE    = 13653,
    QUEST_TO_THE_RESCUE             = 13712,

    // Creatures
    NPC_KADRAK                      = 8582,    // Mor'shan: the reins (SmartAI), 13712's giver
    NPC_BRUTUSK_PARKED              = 33374,   // the parked kodo at Mor'shan (spellclick 62885), objective of 13628
    NPC_BRUTUSK_GOT_WOOD            = 33386,   // 62885's vehicle (VehicleId 360)
    NPC_GORKA                       = 33421,   // Warsong Labor Camp, 13653's giver
    NPC_GORKA_RIDER                 = 33507,   // objective of 13653
    NPC_BRUTUSK_CRISIS              = 33509,   // Brutusk II
    NPC_KADRAK_RIDER                = 34006,
    NPC_BRUTUSK_RESCUE              = 34007,   // Brutusk III, objective of 13712
    NPC_SCENE_BOWMAN                = 34012,   // scene entries (no spawns): private actors of the rides
    NPC_SCENE_ASSAILANT             = 34013,
    NPC_SCENE_SPLINTERTREE_GUARD    = 34052,
    NPC_SCENE_SKIRMISHER            = 34101,
    NPC_SCENE_SKIRMISHER_LEAPER     = 34117,
    NPC_SCENE_RAGING_ANCIENT        = 34124,   // "Raging Ancient [Phase 2 Kodo Ride Scenery]"
    NPC_SCENE_SKIRMISHER_GATE       = 34126,
    NPC_SCENE_SPLINTERTREE_GUARD_2  = 34136,

    // Items
    ITEM_KADRAKS_REINS              = 45051,

    // Spells
    SPELL_RIDE_BRUTUSK_SUMMON       = 62885,   // the click on 33374: summons 33386, the clicker casts 62896 on it
    SPELL_RIDE_BRUTUSK_KILL_CREDIT  = 62890,   // KILL_CREDIT2 33374 (Spell::EffectKillCredit: the target and his group nearby)
    SPELL_RIDE_BRUTUSK_II           = 63202,   // 13653: the player's ride aura
    SPELL_GORKA_RIDE_BRUTUSK        = 63209,   // 13653: Gorka's ride aura
    SPELL_GORKA_BOWSHOT             = 63262,
    SPELL_RIDE_BRUTUSK_III          = 64265,   // 13712: the player's ride aura
    SPELL_KADRAK_RIDE_BRUTUSK       = 64293,   // 13712: Kadrak's ride aura
    SPELL_BRUTUSK_CHAIN_LIGHTNING   = 64327,
    SPELL_KODO_STOMP                = 64400,

    // Gossip
    MENU_KADRAK                     = 10411,
    OPTION_KADRAK_REINS             = 0,       // BT 33514 (Legion's SmartAI adds the reins)
    OPTION_KADRAK_READY             = 1,       // BT 34040
    MENU_GORKA                      = 10342,
    OPTION_GORKA_READY              = 0,       // BT 33592

    // Texts (creature_text groups)
    SAY_KADRAK_REINS                = 0,       // 8582: 33515
    SAY_KADRAK_READY                = 1,       // 8582: 34047
    SAY_GORKA_FOLLOW                = 0,       // 33421: 33593
    EMOTE_BRUTUSK_LEAPS             = 0,       // 33386: 33537
    SAY_AMBUSHER_CAPTURE            = 0,       // 34101: 33521
    SAY_AMBUSHER_PASS               = 1,       // 34101: 33522
    EMOTE_GORKA_CALLS               = 0,       // 33507: 33596
    SAY_GORKA_TO_MORSHAN            = 1,       // 33619
    SAY_GORKA_OUT_OF_OUR_WAY        = 2,       // 33631
    SAY_GORKA_UNGHH                 = 3,       // 33644
    SAY_GORKA_WOUNDED               = 4,       // 33645
    SAY_GORKA_FINISHED              = 5,       // 33653
    SAY_GORKA_SERVED                = 6,       // 33654
    SAY_ASSAILANT_FAR_ENOUGH        = 0,       // 34013: 33630
    SAY_ASSAILANT_KILL_HER          = 1,       // 33640
    SAY_ASSAILANT_SHOOT             = 2,       // 33642
    SAY_ASSAILANT_FIRE              = 3,       // 33643
    SAY_ASSAILANT_AHHH              = 4,       // 33641
    SAY_KADRAK_RIDER_GO             = 0,       // 34006: 34049
    SAY_KADRAK_RIDER_MAKE_EM_PAY    = 1,       // 34160
    SAY_KADRAK_RIDER_BLOOD_THUNDER  = 2,       // 34087
    SAY_KADRAK_RIDER_LOKTAR         = 3,       // 34094
    SAY_KADRAK_RIDER_NOT_FAR        = 4,       // 34111
    SAY_KADRAK_RIDER_SPLINTERTREE   = 5,       // 34112
    SAY_KADRAK_RIDER_SIEGE          = 6,       // 34113
    SAY_KADRAK_RIDER_FOR_THE_HORDE  = 7,       // 34114
    SAY_KADRAK_RIDER_OPEN_GATES     = 8,       // 34117
    SAY_KADRAK_RIDER_DRIVE_BACK     = 9,       // 34165
    SAY_KADRAK_RIDER_NOOO           = 10,      // 34171
    SAY_KADRAK_RIDER_SIEGE_BROKEN   = 11,      // 34182
    SAY_GUARD_BLOOD_AND_THUNDER     = 0,       // 34052 / 34136: 34164
    SAY_GUARD_FOR_THE_HORDE         = 1,       // 34052 / 34136: 34114

    // Ride machinery
    SEAT_SADDLE                     = 0,
    SEAT_BEHIND                     = 1,

    POINT_RIDE_STEP                 = 1,
    POINT_RIDE_JUMP                 = 2,
    POINT_RIDE_TO_RIDER             = 3,
    POINT_ACTOR_MOVE                = 98,
    POINT_ACTOR_DESPAWN             = 99,      // an actor reaching this point despawns

    EVENT_RIDE_BOARD_CHECK          = 1,
    EVENT_RIDE_CHECK                = 2,
    EVENT_RIDE_TIMEOUT              = 3,
    EVENT_RIDE_START                = 4,
    EVENT_NB_SCENE_FIRST               = 100,     // derived rides number their scene events from here

    ACTION_ACTOR_FIGHT_EMOTES       = 1,
    DATA_RIDER_GUID                 = 1,       // SetGUID on a ride: its NPC rider
    DATA_RIDE_GUID                  = 2,       // SetGUID on an actor: the ride it belongs to
    DATA_FACE_GUID                  = 3,       // SetGUID on an actor: whom it fights (emotes)
};

float const BOARDING_RANGE  = 100.0f;   // ours: a player farther from Brutusk when the ride sets off is not taken along
float const WALK_SPEED      = 2.5f;
float const RUN_SPEED       = 7.0f;

enum RidePointFlags : uint8
{
    RIDE_POINT_NONE = 0,
    RIDE_POINT_JUMP = 1,
};

struct RidePoint
{
    float X, Y, Z;
    uint8 Flags;
};

struct ActorSpot
{
    uint32 Entry;
    float X, Y, Z;
};

// ---------------------------------------------------------------------------------------------------------------------------
// 13628: Legion's native path (smart waypoints 33386, 15 points, from the Mor'shan gate to the Warsong Labor Camp), read at the
// summon. The credit stays at point 14 as Legion's SmartAI had it; point 7 is reached by the ambush leap (ours, MoP's beat moved
// onto the native road: points 6-7 pass where MoP's ambush was).
// ---------------------------------------------------------------------------------------------------------------------------
uint32 const GotWoodPathId          = NPC_BRUTUSK_GOT_WOOD;
size_t const GotWoodAmbushIndex     = 5;     // point 6: the emote and the yells, then the leap to point 7
size_t const GotWoodLeapIndex       = 6;     // point 7
size_t const GotWoodCreditIndex     = 13;    // point 14
float const GotWoodRate             = 1.6f;  // MoP's speed (second-pass.md: ~45 s), ~460 yd

// ---------------------------------------------------------------------------------------------------------------------------
// 13653 (ours, MoP's route): from the call spot at the camp back to Mor'shan through the road block, stopping 12 yd from Kadrak.
// ~535 yd at 1.3 x 7 yd/s = ~59 s (second-pass.md).
// ---------------------------------------------------------------------------------------------------------------------------
RidePoint const CrisisRoute[] =
{
    { 1605.00f, -2512.00f, 98.40f, RIDE_POINT_NONE },   //  0 leaving the camp
    { 1578.00f, -2490.00f, 98.06f, RIDE_POINT_NONE },   //  1
    { 1565.00f, -2465.00f, 97.99f, RIDE_POINT_NONE },   //  2 (bowmen and a skirmisher appear in the woods)
    { 1540.00f, -2420.00f, 98.13f, RIDE_POINT_NONE },   //  3 the bowmen shoot, to no avail
    { 1510.00f, -2370.00f, 96.37f, RIDE_POINT_NONE },   //  4 the skirmisher leaps at Brutusk, Gorka shoots him
    { 1485.00f, -2345.00f, 91.55f, RIDE_POINT_NONE },   //  5 the road block: "That's far enough, orc!"
    { 1460.00f, -2322.00f, 90.32f, RIDE_POINT_NONE },   //  6 through the squad, the speaker knocked aside
    { 1430.00f, -2295.00f, 90.39f, RIDE_POINT_NONE },   //  7
    { 1390.00f, -2265.00f, 90.52f, RIDE_POINT_NONE },   //  8
    { 1340.00f, -2250.00f, 91.13f, RIDE_POINT_NONE },   //  9
    { 1290.00f, -2236.00f, 91.87f, RIDE_POINT_NONE },   // 10 through the Mor'shan gate
    { 1252.00f, -2238.00f, 92.21f, RIDE_POINT_NONE },   // 11
    { 1238.00f, -2242.00f, 91.80f, RIDE_POINT_NONE },   // 12 stop, 12 yd from Kadrak
};
float const CrisisRate = 1.3f;
Position const CrisisCallSpot      = { 1628.00f, -2530.00f, 96.54f, 0.0f };   // ours: Gorka runs here
Position const CrisisMountSpot     = { 1631.00f, -2527.00f, 95.90f, 0.0f };   // ours: Brutusk stops beside her
Position const CrisisBrutuskSpawn  = { 1642.46f, -2541.73f, 93.92f, 2.67f };  // 63162 Summon Brutusk II's spot (MoP's spell_target_position)
Position const CrisisBlockCenter   = { 1464.00f, -2322.00f, 90.50f, 0.0f };   // ours: the road block
Position const CrisisGateOut       = { 1290.00f, -2236.00f, 91.87f, 0.0f };   // Brutusk trots back out of the Mor'shan gate
size_t const CrisisWoodsSummonIndex = 2, CrisisBowmenIndex = 3, CrisisLeapIndex = 4, CrisisBlockIndex = 5, CrisisBreakIndex = 6;

ActorSpot const CrisisWoodsBowmen[] =
{
    { NPC_SCENE_BOWMAN, 1530.0f, -2440.0f, 106.0f }, { NPC_SCENE_BOWMAN, 1525.0f, -2425.0f, 103.0f },
};
ActorSpot const CrisisWoodsLeaper[] = { { NPC_SCENE_SKIRMISHER_LEAPER, 1505.0f, -2385.0f, 94.2f } };

// ---------------------------------------------------------------------------------------------------------------------------
// 13712 (ours, MoP's route): Mor'shan - Nightsong Woods - the Warsong Labor Camp road - Dor'Danil Barrow Den - Splintertree Post,
// stopping on the battlefield before the gate (wiki: "just in front of the closed gate to Splintertree"). ~1050 yd at
// 1.6 x 7 yd/s = ~95 s plus the leaps (second-pass.md: ~1:35-1:50).
// ---------------------------------------------------------------------------------------------------------------------------
RidePoint const RescueRoute[] =
{
    { 1250.00f, -2237.00f,  92.06f, RIDE_POINT_NONE },  //  0
    { 1290.00f, -2236.00f,  91.87f, RIDE_POINT_NONE },  //  1 the Mor'shan gate
    { 1340.00f, -2250.00f,  91.13f, RIDE_POINT_NONE },  //  2
    { 1390.00f, -2265.00f,  90.52f, RIDE_POINT_NONE },  //  3 (group 1 appears)
    { 1430.00f, -2295.00f,  90.39f, RIDE_POINT_NONE },  //  4
    { 1470.00f, -2330.00f,  90.89f, RIDE_POINT_NONE },  //  5 group 1: "Make 'em pay, Brutusk!", chain lightning
    { 1510.00f, -2370.00f,  96.37f, RIDE_POINT_NONE },  //  6
    { 1550.00f, -2410.00f,  98.11f, RIDE_POINT_NONE },  //  7
    { 1600.00f, -2440.00f, 102.05f, RIDE_POINT_NONE },  //  8
    { 1650.00f, -2455.00f, 104.40f, RIDE_POINT_NONE },  //  9 (group 2 appears)
    { 1678.00f, -2458.00f, 102.84f, RIDE_POINT_NONE },  // 10
    { 1700.00f, -2460.00f, 102.54f, RIDE_POINT_JUMP },  // 11 group 2: leap, Kodo Stomp, "Lok'tar Ogar!!"
    { 1750.00f, -2465.00f,  95.15f, RIDE_POINT_NONE },  // 12 the Dor'Danil Barrow Den
    { 1800.00f, -2470.00f,  85.88f, RIDE_POINT_NONE },  // 13 (group 3 appears)
    { 1828.00f, -2472.00f,  73.09f, RIDE_POINT_NONE },  // 14 "Not far now...."
    { 1850.00f, -2475.00f,  71.66f, RIDE_POINT_JUMP },  // 15 group 3: leap, Kodo Stomp
    { 1900.00f, -2480.00f,  73.43f, RIDE_POINT_NONE },  // 16
    { 1950.00f, -2490.00f,  81.61f, RIDE_POINT_NONE },  // 17
    { 2000.00f, -2495.00f,  92.87f, RIDE_POINT_NONE },  // 18
    { 2050.00f, -2500.00f,  93.91f, RIDE_POINT_NONE },  // 19 (group 4 appears)
    { 2100.00f, -2505.00f,  91.75f, RIDE_POINT_NONE },  // 20 "Splintertree..."
    { 2150.00f, -2515.00f,  81.93f, RIDE_POINT_NONE },  // 21 group 4: chain lightning, "We must break the siege!"; the gate scene appears
    { 2195.00f, -2530.00f,  82.44f, RIDE_POINT_NONE },  // 22 stop before the gate
};
float const RescueRate = 1.6f;
Position const RescueGatePos       = { 2232.80f, -2539.40f, 86.20f, 0.0f };   // Splintertree Gate 194648
Position const RescueBrutuskSpawn  = { 1193.58f, -2258.65f, 91.67f, 0.35f };  // 64239 Summon Brutusk III's spot (MoP's spell_target_position)
Position const RescueMountSpot     = { 1232.00f, -2236.00f, 91.78f, 0.0f };   // ours: beside Kadrak (1229.1, -2231.3)
Position const RescueKadrakHome    = { 2280.07f, -2565.88f, 103.28f, 0.0f };  // where Kadrak 33837 stands in Splintertree

ActorSpot const RescueGroup1[] = // bowmen on the slope east of the road, beside point 5
{
    { NPC_SCENE_BOWMAN, 1478.0f, -2345.0f, 91.5f }, { NPC_SCENE_BOWMAN, 1488.0f, -2340.0f, 92.0f }, { NPC_SCENE_BOWMAN, 1470.0f, -2350.0f, 91.5f },
};
ActorSpot const RescueGroup2[] = // assailants on the road at point 11
{
    { NPC_SCENE_ASSAILANT, 1705.0f, -2462.0f, 102.0f }, { NPC_SCENE_ASSAILANT, 1708.0f, -2468.0f, 101.0f }, { NPC_SCENE_ASSAILANT, 1712.0f, -2458.0f, 101.0f },
};
ActorSpot const RescueGroup3[] = // skirmishers on the road at point 15
{
    { NPC_SCENE_SKIRMISHER, 1855.0f, -2476.0f, 71.5f }, { NPC_SCENE_SKIRMISHER, 1858.0f, -2482.0f, 71.0f }, { NPC_SCENE_SKIRMISHER, 1860.0f, -2471.0f, 71.5f },
};
ActorSpot const RescueGroup4[] = // bowmen and an assailant east of the road at point 21
{
    { NPC_SCENE_BOWMAN, 2152.0f, -2530.0f, 84.0f }, { NPC_SCENE_BOWMAN, 2160.0f, -2528.0f, 83.0f }, { NPC_SCENE_ASSAILANT, 2145.0f, -2527.0f, 85.0f },
};
ActorSpot const RescueGateGuards[] = // they come out of the gate
{
    { NPC_SCENE_SPLINTERTREE_GUARD, 2226.0f, -2535.0f, 86.0f }, { NPC_SCENE_SPLINTERTREE_GUARD, 2226.0f, -2543.0f, 86.0f },
    { NPC_SCENE_SPLINTERTREE_GUARD_2, 2223.0f, -2531.0f, 86.0f }, { NPC_SCENE_SPLINTERTREE_GUARD_2, 2223.0f, -2547.0f, 86.0f },
};
ActorSpot const RescueGateSkirmishers[] = // on the battlefield south of the gate; the guards fight them
{
    { NPC_SCENE_SKIRMISHER_GATE, 2208.0f, -2552.0f, 86.0f }, { NPC_SCENE_SKIRMISHER_GATE, 2214.0f, -2558.0f, 88.0f }, { NPC_SCENE_SKIRMISHER_GATE, 2203.0f, -2547.0f, 85.0f },
};
ActorSpot const RescueGateAncient[] = { { NPC_SCENE_RAGING_ANCIENT, 2185.0f, -2565.0f, 85.0f } }; // in the trees south-west of the stop

// ---------------------------------------------------------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------------------------------------------------------

// Alive, in the world, not on a vehicle or a taxi (told)
bool CanStartRide(Player* player)
{
    if (!player || !player->IsInWorld() || !player->IsAlive() || !player->GetSession())
        return false;
    if (player->GetVehicle() || player->isInFlight())
    {
        player->GetSession()->SendNotification("You can't do that while riding.");
        return false;
    }
    return true;
}

// A mounted player is dismounted and a form that cannot ride is cancelled before he is seated (Spell::CheckCast refuses a
// mounted caster; ours, as MoP: nobody loses the ride to it). Stances, stealth and Shadowform stay.
void PrepareForRide(Player* player)
{
    if (player->IsMounted())
    {
        player->Dismount();
        player->RemoveAurasByType(SPELL_AURA_MOUNTED);
    }
    if (player->IsInDisallowedMountForm())
        player->RemoveAurasByType(SPELL_AURA_MOD_SHAPESHIFT);
}

// Credit to this player only, while the quest is in his log and incomplete. KilledMonsterCredit stops at the objective's count.
void GiveRideCredit(Player* player, uint32 questId, uint32 creditEntry)
{
    if (!player || !player->IsInWorld() || player->GetQuestStatus(questId) != QUEST_STATUS_INCOMPLETE)
        return;
    player->KilledMonsterCredit(creditEntry);
}

// The player's own summon of an entry, alive, anywhere on the map he can see (a second gossip choice while a ride is set up)
bool HasOwnSummon(Player* player, uint32 entry, float range)
{
    std::list<Creature*> list;
    player->GetCreatureListWithEntryInGrid(list, entry, range);
    for (Creature* creature : list)
        if (creature->IsAlive() && creature->isSummon() && creature->ToTempSummon()->GetSummonerGUID() == player->GetGUID())
            return true;
    return false;
}

float GroundZ(WorldObject const* ref, float x, float y, float z)
{
    float const ground = ref->GetHeight(x, y, z + 6.0f, true, 30.0f);
    return ground > INVALID_HEIGHT ? ground : z;
}

// A personal summon of the player: only he and his group see it (WorldObject::canSeeOrDetect, the personal visibility list)
Creature* SummonPrivate(Player* player, uint32 entry, Position const& pos)
{
    return player->SummonCreature(entry, pos, TEMPSUMMON_MANUAL_DESPAWN, 0, 0, player->GetGUID());
}

Creature* SummonPrivateActor(Player* player, uint32 entry, float x, float y, float z, float facing)
{
    return SummonPrivate(player, entry, Position(x, y, GroundZ(player, x, y, z), facing));
}

// Keeps a ride's creature out of every fight: passive, not attackable, immune to players and creatures, no npc flags
void MakeSceneCreature(Creature* creature)
{
    creature->SetReactState(REACT_PASSIVE);
    creature->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NON_ATTACKABLE | UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);
    creature->SetUInt32Value(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_NONE);
    creature->SetUInt32Value(UNIT_FIELD_NPC_FLAGS2, 0);
}
}

using namespace NorthernBarrensMorshan;

// ---------------------------------------------------------------------------------------------------------------------------
// npc_nb_morshan_actor: the NPC riders (33507 Gorka, 34006 Kadrak) and the scene actors (34012 34013 34052 34101 34117 34124
// 34126 34136), all personal summons of the ride's player. Never in a fight of their own: passive, immune, no melee, no evade;
// fights are emotes and the ride's scripted casts. They go when their player or their ride is gone, and after a hard cap.
// ---------------------------------------------------------------------------------------------------------------------------
struct npc_nb_morshan_actor : public ScriptedAI
{
    npc_nb_morshan_actor(Creature* creature) : ScriptedAI(creature) { }

    void IsSummonedBy(Unit* summoner) override
    {
        Player* player = summoner ? summoner->ToPlayer() : nullptr;
        if (!player)
        {
            me->DespawnOrUnsummon();
            return;
        }
        _playerGUID = player->GetGUID();
        MakeSceneCreature(me);
        _checkTimer = 2000;
        _lifeTimer = (me->GetEntry() == NPC_GORKA_RIDER || me->GetEntry() == NPC_KADRAK_RIDER) ? 300000 : 180000;
    }

    void MoveInLineOfSight(Unit* /*who*/) override { }
    void AttackStart(Unit* /*who*/) override { }
    void EnterEvadeMode() override { }

    void DoAction(int32 const action) override
    {
        if (action == ACTION_ACTOR_FIGHT_EMOTES)
            _fightEmotes = true;
    }

    void SetGUID(ObjectGuid const& guid, int32 id) override
    {
        if (id == DATA_RIDE_GUID)
            _rideGUID = guid;
        else if (id == DATA_FACE_GUID)
            _faceGUID = guid;
    }

    void MovementInform(uint32 type, uint32 id) override
    {
        if (type == POINT_MOTION_TYPE && id == POINT_ACTOR_DESPAWN)
            me->DespawnOrUnsummon(500);
    }

    void UpdateAI(uint32 diff) override
    {
        if (_lifeTimer <= diff)
        {
            me->DespawnOrUnsummon();
            return;
        }
        _lifeTimer -= diff;

        if (_checkTimer > diff)
        {
            _checkTimer -= diff;
            return;
        }
        _checkTimer = 2000;

        Player* player = ObjectAccessor::GetPlayer(*me, _playerGUID);
        if (!player || !player->IsInWorld() || player->GetMapId() != me->GetMapId())
        {
            me->DespawnOrUnsummon();
            return;
        }
        if (!_rideGUID.IsEmpty() && !ObjectAccessor::GetCreature(*me, _rideGUID))
        {
            me->DespawnOrUnsummon();
            return;
        }

        if (_fightEmotes && me->IsAlive() && !me->GetVehicle() && !me->isMoving())
        {
            if (Unit* target = ObjectAccessor::GetUnit(*me, _faceGUID))
                if (target->IsAlive())
                    me->SetFacingToObject(target);
            me->HandleEmoteCommand(me->GetEntry() == NPC_SCENE_BOWMAN ? EMOTE_ONESHOT_ATTACK_BOW : EMOTE_ONESHOT_ATTACK1H);
        }
    }

private:
    ObjectGuid _playerGUID;
    ObjectGuid _rideGUID;
    ObjectGuid _faceGUID;
    uint32 _checkTimer = 2000;
    uint32 _lifeTimer = 180000;
    bool _fightEmotes = false;
};

// ---------------------------------------------------------------------------------------------------------------------------
// The common Brutusk (see the file header). Derived rides set the route, seat their riders, play their scenes (events from
// EVENT_NB_SCENE_FIRST, ReachedPoint) and their end (Arrived).
// ---------------------------------------------------------------------------------------------------------------------------
struct npc_nb_brutusk_ride_base : public ScriptedAI
{
    npc_nb_brutusk_ride_base(Creature* creature, float rate) : ScriptedAI(creature), _rate(rate) { }

    void IsSummonedBy(Unit* summoner) override
    {
        Player* player = summoner ? summoner->ToPlayer() : nullptr;
        if (!player)
        {
            me->DespawnOrUnsummon();
            return;
        }
        _playerGUID = player->GetGUID();
        MakeSceneCreature(me);
        me->setActive(true);   // the rides cross several grids, up to 1 100 yd
        _events.Reset();
        OnSummoned(player);
    }

    void MoveInLineOfSight(Unit* /*who*/) override { }
    void AttackStart(Unit* /*who*/) override { }
    void EnterEvadeMode() override { }

    Player* GetRider() const { return _playerGUID.IsEmpty() ? nullptr : ObjectAccessor::GetPlayer(*me, _playerGUID); }
    bool IsRiding(Player* player) const { return player && player->GetVehicleBase() == me; }
    Creature* GetNpcRider() const { return _npcRiderGUID.IsEmpty() ? nullptr : ObjectAccessor::GetCreature(*me, _npcRiderGUID); }

    void TrackActor(Creature* actor)
    {
        if (!actor)
            return;
        _actors.push_back(actor->GetGUID());
        if (actor->IsAIEnabled)
            actor->AI()->SetGUID(me->GetGUID(), DATA_RIDE_GUID);
    }

    // The player is on board: off along the route, with the watch and a timeout (route length at the ride's speed + 60 s)
    void BeginRide()
    {
        if (_started || _ended)
            return;
        _started = true;
        _next = 0;
        me->SetWalk(false);
        me->SetSpeed(MOVE_RUN, _rate);
        _events.ScheduleEvent(EVENT_RIDE_CHECK, 500);

        float seconds = 0.0f;
        Position prev = me->GetPosition();
        for (RidePoint const& point : _route)
        {
            Position const next(point.X, point.Y, point.Z);
            seconds += prev.GetExactDist(&next) / (_rate * RUN_SPEED);
            prev = next;
        }
        _events.ScheduleEvent(EVENT_RIDE_TIMEOUT, uint32(seconds * IN_MILLISECONDS) + 60 * IN_MILLISECONDS);
        MoveNext();
    }

    void MoveNext()
    {
        if (_next >= _route.size())
        {
            _arrived = true;
            Arrived();
            return;
        }

        RidePoint const& point = _route[_next];
        if (point.Flags & RIDE_POINT_JUMP)
        {
            float const z = GroundZ(me, point.X, point.Y, point.Z);
            me->GetMotionMaster()->MoveJump(point.X, point.Y, z, me->GetOrientation(), 20.0f, 9.0f, POINT_RIDE_JUMP);
        }
        else
            me->GetMotionMaster()->MovePoint(POINT_RIDE_STEP, point.X, point.Y, point.Z, true);
    }

    void MovementInform(uint32 type, uint32 id) override
    {
        if (_ended)
            return;

        if (type == POINT_MOTION_TYPE && id == POINT_RIDE_TO_RIDER)
        {
            ReachedRider();
            return;
        }

        if (!_started || _arrived)
            return;

        if ((type == POINT_MOTION_TYPE && id == POINT_RIDE_STEP) || (type == EFFECT_MOTION_TYPE && id == POINT_RIDE_JUMP))
        {
            size_t const reached = _next++;
            ReachedPoint(reached);
            if (!_ended && !_arrived)
                MoveNext();
        }
    }

    // Seats the NPC rider in the saddle (seat 0) and the player behind (seat 1), each by name, both triggered. Boarding is
    // asynchronous: PassengerBoarded(apply) starts the ride; EVENT_RIDE_BOARD_CHECK ends it if the player was not seated.
    bool SeatRiders(Creature* npcRider, uint32 npcRideSpell, uint32 playerRideSpell)
    {
        Player* player = GetRider();
        if (!npcRider || !player || !player->IsInWorld())
            return false;
        if (!player->IsAlive() || player->GetVehicle() || player->isInFlight() || player->GetMapId() != me->GetMapId()
            || player->GetExactDist(me) > BOARDING_RANGE)
        {
            if (player->GetSession())
                player->GetSession()->SendNotification("Brutusk could not take you along. Speak with %s again.", npcRider->GetName());
            return false;
        }

        npcRider->CastCustomSpell(npcRideSpell, SPELLVALUE_BASE_POINT0, SEAT_SADDLE + 1, me, true);
        PrepareForRide(player);
        player->CastCustomSpell(playerRideSpell, SPELLVALUE_BASE_POINT0, SEAT_BEHIND + 1, me, true);
        _events.ScheduleEvent(EVENT_RIDE_BOARD_CHECK, 3000);
        return true;
    }

    void PassengerBoarded(Unit* passenger, int8 /*seatId*/, bool apply) override
    {
        Player* player = passenger ? passenger->ToPlayer() : nullptr;
        if (!player || player->GetGUID() != _playerGUID)
            return;

        if (apply)
        {
            if (_ended)
            {
                player->AddDelayedEvent(100, [player]() -> void { player->ExitVehicle(); });
                return;
            }
            // Ours (as MoP): the live mobs beside the road would pull him off; unselectable while seated
            if (!player->HasFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE))
            {
                player->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE);
                _setUnselectable = true;
            }
            PrepareForRide(player);   // a form that cannot ride, taken by the click as it was
            _boarded = true;
            OnPlayerBoarded(player);
            return;
        }

        ClearUnselectable(player);

        // Leaving the seat before the ride's own end (the leave button, death, logout, a teleport) ends it (ours: no trap if the
        // ride stalls; the giver starts a new one). Vehicle::RemovePassenger calls this hook before Unit::_ExitVehicle clears
        // the player's vehicle: End must not call ExitVehicle on him again from inside it.
        if (!_ended && !_releasing)
            End(true, true);
    }

    void ClearUnselectable(Player* player)
    {
        if (_setUnselectable && player)
        {
            player->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE);
            _setUnselectable = false;
        }
    }

    // Ends the ride once. abort: the player is let off where Brutusk is, the riders and actors go at once, the quest stays open.
    // playerLeaving: called from PassengerBoarded(false), the player is already on his way off the seat.
    void End(bool abort, bool playerLeaving = false)
    {
        if (_ended)
            return;
        _ended = true;

        if (!abort)
            return;

        _events.Reset();
        _keepUpdating = false;
        TC_LOG_DEBUG("scripts", "zone_northern_barrens_s3: the ride of %u ended early", me->GetEntry());
        _releasing = true;
        Player* player = GetRider();
        if (player)
        {
            if (!playerLeaving && IsRiding(player))
                player->ExitVehicle();
            ClearUnselectable(player);
        }
        if (Creature* rider = GetNpcRider())
            rider->DespawnOrUnsummon();
        DespawnActors(0);
        me->DespawnOrUnsummon(500);
    }

    // Lets the riders off at the end of a ride without it counting as an early end
    void ReleasePassengers()
    {
        _releasing = true;
        if (Player* player = GetRider())
        {
            if (IsRiding(player))
                player->ExitVehicle();
            ClearUnselectable(player);
        }
        if (Creature* rider = GetNpcRider())
            if (rider->GetVehicleBase() == me)
                rider->ExitVehicle();
        // Vehicle::RemovePassenger gives an enterable seat's vehicle the spellclick flag back: no mount cursor on the kodo now
        me->SetUInt32Value(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_NONE);
    }

    void DespawnActors(uint32 delay)
    {
        for (ObjectGuid const& guid : _actors)
            if (Creature* actor = ObjectAccessor::GetCreature(*me, guid))
                actor->DespawnOrUnsummon(delay);
        _actors.clear();
    }

    // Kills every listed actor by this vehicle (no player gets loot, XP or credit)
    void KillActors(std::vector<ObjectGuid>& group)
    {
        for (ObjectGuid const& guid : group)
            if (Creature* actor = ObjectAccessor::GetCreature(*me, guid))
                if (actor->IsAlive())
                    me->Kill(actor);
    }

    // Summons a group of actors private to the player, facing the road point they wait at
    void SummonGroup(ActorSpot const* spots, size_t count, Position const& face, std::vector<ObjectGuid>& out)
    {
        Player* player = GetRider();
        if (!player)
            return;
        for (size_t i = 0; i < count; ++i)
        {
            float const facing = std::atan2(face.GetPositionY() - spots[i].Y, face.GetPositionX() - spots[i].X);
            if (Creature* actor = SummonPrivateActor(player, spots[i].Entry, spots[i].X, spots[i].Y, spots[i].Z, facing))
            {
                out.push_back(actor->GetGUID());
                TrackActor(actor);
            }
        }
    }

    Creature* FirstAlive(std::vector<ObjectGuid> const& group) const
    {
        for (ObjectGuid const& guid : group)
            if (Creature* actor = ObjectAccessor::GetCreature(*me, guid))
                if (actor->IsAlive())
                    return actor;
        return nullptr;
    }

    void Say(Creature* speaker, uint8 group)
    {
        Player* player = GetRider();
        if (speaker && player && speaker->IsAlive())
            TalkToPlayer(speaker, group, player);
    }

    Position RoutePos(size_t index) const
    {
        RidePoint const& point = _route[std::min(index, _route.size() - 1)];
        return Position(point.X, point.Y, point.Z);
    }

    void UpdateAI(uint32 diff) override
    {
        if (_ended && !_keepUpdating)
            return;

        _events.Update(diff);
        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_RIDE_BOARD_CHECK:
                    if (!_boarded)
                    {
                        TC_LOG_ERROR("scripts", "zone_northern_barrens_s3: the player did not board %u", me->GetEntry());
                        if (Player* player = GetRider())
                            if (Creature* rider = GetNpcRider())
                                if (player->GetSession())
                                    player->GetSession()->SendNotification("Brutusk could not take you along. Speak with %s again.", rider->GetName());
                        End(true);
                        return;
                    }
                    break;
                case EVENT_RIDE_CHECK:
                {
                    Player* player = GetRider();
                    if (!player || !player->IsInWorld() || !player->IsAlive() || !IsRiding(player))
                    {
                        End(true);
                        return;
                    }
                    _events.ScheduleEvent(EVENT_RIDE_CHECK, 500);
                    break;
                }
                case EVENT_RIDE_TIMEOUT:
                    TC_LOG_ERROR("scripts", "zone_northern_barrens_s3: the ride of %u did not arrive in time", me->GetEntry());
                    End(true);
                    return;
                default:
                    SceneEvent(eventId);
                    break;
            }
            if (_ended && !_keepUpdating)
                return;
        }
    }

    virtual void OnSummoned(Player* /*player*/) { }
    virtual void OnPlayerBoarded(Player* /*player*/) { }
    virtual void ReachedRider() { }
    virtual void ReachedPoint(size_t /*index*/) { }
    virtual void Arrived() = 0;
    virtual void SceneEvent(uint32 /*eventId*/) { }

protected:
    std::vector<RidePoint> _route;
    float _rate;
    ObjectGuid _playerGUID;
    ObjectGuid _npcRiderGUID;
    EventMap _events;
    std::vector<ObjectGuid> _actors;
    size_t _next = 0;
    bool _boarded = false;
    bool _started = false;
    bool _arrived = false;
    bool _ended = false;
    bool _releasing = false;
    bool _keepUpdating = false;   // the scene goes on after the ride's end (13653's collapse, 13712's gate)
    bool _setUnselectable = false;
};

// ---------------------------------------------------------------------------------------------------------------------------
// 13628 Got Wood? - 33386 Brutusk (VehicleId 360), the clicker's minion
// What the player sees: with the quest and Kadrak's Reins (both conditions of the click) he clicks the parked Brutusk 33374, is
// seated on a Brutusk of his own and carried out of the Mor'shan gate along the road (Legion's native path); on the way "Brutusk
// roars as he leaps into the ambush!", two elves yell "Kill the Kodo and capture the rider!" / "Do not let it pass!" and Brutusk
// leaps past them (sourced lines BT 33537 33521 33522; comments 2010-07-09 / 2013-07-13); at point 14 he is credited
// ("Brutusk mounted"; 62890 credits his group members nearby too), at the camp he is let off and the kodo goes. Ours: the ambush beat on the native road (the two
// skirmishers are private copies; Legion has no static ambushers), the leap, the speed.
// ---------------------------------------------------------------------------------------------------------------------------
struct npc_nb_brutusk_got_wood : public npc_nb_brutusk_ride_base
{
    npc_nb_brutusk_got_wood(Creature* creature) : npc_nb_brutusk_ride_base(creature, GotWoodRate) { }

    void OnSummoned(Player* /*player*/) override
    {
        // The native route: smart waypoints 33386, points 1-15 in order
        if (WPPath* path = sSmartWaypointMgr->GetPath(GotWoodPathId))
        {
            for (uint32 id = 1; id <= path->size(); ++id)
            {
                auto itr = path->find(id);
                if (itr == path->end() || !itr->second)
                    break;
                _route.push_back({ itr->second->x, itr->second->y, itr->second->z, uint8(_route.size() == GotWoodLeapIndex ? RIDE_POINT_JUMP : RIDE_POINT_NONE) });
            }
        }
        if (_route.size() <= GotWoodCreditIndex)
        {
            TC_LOG_ERROR("scripts", "zone_northern_barrens_s3: smart waypoints %u have %u points, 13628's ride needs %u", GotWoodPathId,
                uint32(_route.size()), uint32(GotWoodCreditIndex + 1));
            End(true);
            return;
        }
        // 62885's SUMMON_CATEGORY_VEHICLE branch makes the clicker cast 62896 on me at once (Spell::EffectSummonType)
        _events.ScheduleEvent(EVENT_RIDE_BOARD_CHECK, 3000);
    }

    void OnPlayerBoarded(Player* /*player*/) override
    {
        if (!_started)
            _events.ScheduleEvent(EVENT_RIDE_START, 1000);
    }

    void ReachedPoint(size_t index) override
    {
        if (index == GotWoodAmbushIndex)
            Ambush();
        else if (index == GotWoodCreditIndex)
            CreditRider();
    }

    // The sourced credit: the rider casts 62890 Ride Brutusk Kill Credit on himself (7.3.5 effect 134 KILL_CREDIT2 33374,
    // target 25; Spell::EffectKillCredit -> RewardPlayerAndGroupAtEvent: he and his group members nearby). The direct credit
    // only fills in if the spell did not land (a no-op otherwise).
    void CreditRider()
    {
        Player* player = GetRider();
        if (!IsRiding(player) || player->GetQuestStatus(QUEST_GOT_WOOD) != QUEST_STATUS_INCOMPLETE)
            return;
        player->CastSpell(player, SPELL_RIDE_BRUTUSK_KILL_CREDIT, true);
        GiveRideCredit(player, QUEST_GOT_WOOD, NPC_BRUTUSK_PARKED);
    }

    // The emote and the yells before the leap: two private skirmishers beside the landing spot
    void Ambush()
    {
        Player* player = GetRider();
        if (!player)
            return;
        Say(me, EMOTE_BRUTUSK_LEAPS);

        Position const leapTo = RoutePos(GotWoodLeapIndex);
        std::vector<ObjectGuid> speakers;
        for (uint8 i = 0; i < 2; ++i)
        {
            float const x = leapTo.GetPositionX() + (i == 0 ? 6.0f : -4.0f);
            float const y = leapTo.GetPositionY() + (i == 0 ? -5.0f : 7.0f);
            Creature* copy = SummonPrivateActor(player, NPC_SCENE_SKIRMISHER, x, y, leapTo.GetPositionZ(), 0.0f);
            if (!copy)
                continue;
            copy->SetFacingToObject(me);
            copy->DespawnOrUnsummon(20000);
            TrackActor(copy);
            speakers.push_back(copy->GetGUID());
        }

        if (!speakers.empty())
            Say(ObjectAccessor::GetCreature(*me, speakers[0]), SAY_AMBUSHER_CAPTURE);
        if (speakers.size() > 1)
        {
            ObjectGuid const second = speakers[1];
            ObjectGuid const meGuid = me->GetGUID();
            player->AddDelayedEvent(1500, [player, second, meGuid]() -> void
            {
                Creature* speaker = ObjectAccessor::GetCreature(*player, second);
                if (speaker && speaker->IsAlive() && ObjectAccessor::GetCreature(*player, meGuid))
                    TalkToPlayer(speaker, SAY_AMBUSHER_PASS, player);
            });
        }
    }

    void Arrived() override
    {
        Player* player = GetRider();
        if (IsRiding(player))
            CreditRider();   // a ride that skipped point 14's inform (no-op otherwise)
        ReleasePassengers();
        End(false);
        DespawnActors(0);
        me->DespawnOrUnsummon(1500);
    }

    void SceneEvent(uint32 eventId) override
    {
        if (eventId == EVENT_RIDE_START)
            BeginRide();
    }
};

// 33374 - Brutusk, parked at Mor'shan (spellclick 62885 with conditions: 13628 in the log and the reins in the bags)
// Unit::HandleSpellClick casts 62885 untriggered and Spell::CheckCast refuses a mounted caster (no CASTABLE_WHILE_MOUNTED);
// the AI's OnSpellClick follows only when a click spell's conditions passed. A clicker who is still mounted then was refused:
// he is dismounted and the ride spell is cast again, triggered (ours, as MoP; the client shows the first refusal).
struct npc_nb_brutusk_parked : public ScriptedAI
{
    npc_nb_brutusk_parked(Creature* creature) : ScriptedAI(creature) { }

    void OnSpellClick(Unit* clicker) override
    {
        Player* player = clicker ? clicker->ToPlayer() : nullptr;
        if (!player || !player->IsMounted() || player->GetVehicle() || player->isInFlight())
            return;
        if (player->GetQuestStatus(QUEST_GOT_WOOD) != QUEST_STATUS_INCOMPLETE || !player->HasItemCount(ITEM_KADRAKS_REINS, 1))
            return;
        PrepareForRide(player);
        player->CastSpell(me, SPELL_RIDE_BRUTUSK_SUMMON, true);
    }

    void UpdateAI(uint32 /*diff*/) override { }
};

// ---------------------------------------------------------------------------------------------------------------------------
// 13653 Crisis at Splintertree - 33509 Brutusk II with a private Gorka 33507 in the saddle
// What the player sees (sourced lines BT 33593 33596 33619 33630 33631 33640-33645 33653 33654, the wiki's pre-8.3 paragraph;
// second-pass.md: a ~14 s walk across the camp, the kodo comes, a ~59 s ride, a body on the ground, turn-in at Kadrak): "Follow
// me, <name>! Hurry!" - Gorka runs across the camp, "Gorka calls for Brutusk!", the kodo comes, she takes the saddle and the
// player is seated behind her; "To Mor'shan!!"; bowmen shoot from the woods to no avail, a skirmisher leaps at Brutusk and
// Gorka shoots him down; a squad blocks the road: "That's far enough, orc! Dismount and submit or die!" / "Out of our way,
// fools!" / "Kill her!!" "Shoot!" "Fire!!" - Brutusk barrels through and knocks the speaker aside ("Ahhh!"), Gorka is hit
// ("Unghh!", "Hurry, Brutusk. I'm wounded!"); inside Mor'shan both get off, Gorka sinks down, "I am... finished...." (the credit,
// MoP's Q7 default: 63393 Gorka Kill Credit uses target 105, which no core here implements), "<name>... You have served the
// Horde well..." and lies dead. The credit comes only to the player who chose Gorka's option and rode (plan: from the gossip,
// not from standing near her). Ours: the call spot, the route and timings, the woods actors and road block (private copies),
// the knock-aside, Gorka's body lying 60 s, Brutusk trotting out of the gate.
// ---------------------------------------------------------------------------------------------------------------------------
enum CrisisScene
{
    EVENT_CRISIS_CALL        = EVENT_NB_SCENE_FIRST,
    EVENT_CRISIS_COME,
    EVENT_CRISIS_MOUNT_TIMEOUT,
    EVENT_CRISIS_GO,
    EVENT_CRISIS_OUT_OF_OUR_WAY,
    EVENT_CRISIS_KILL_HER,
    EVENT_CRISIS_SHOOT,
    EVENT_CRISIS_FIRE,
    EVENT_CRISIS_UNGHH,
    EVENT_CRISIS_WOUNDED,
    EVENT_CRISIS_LEAPER_DIES,
    EVENT_CRISIS_DISMOUNT_GORKA,
    EVENT_CRISIS_COLLAPSE,
    EVENT_CRISIS_SERVED,
    EVENT_CRISIS_DEAD,
    EVENT_CRISIS_LEAVE,
};

struct npc_nb_brutusk_crisis : public npc_nb_brutusk_ride_base
{
    npc_nb_brutusk_crisis(Creature* creature) : npc_nb_brutusk_ride_base(creature, CrisisRate)
    {
        _route.assign(std::begin(CrisisRoute), std::end(CrisisRoute));
    }

    void SetGUID(ObjectGuid const& guid, int32 id) override
    {
        if (id != DATA_RIDER_GUID || !_npcRiderGUID.IsEmpty())
            return;
        _npcRiderGUID = guid;
        if (Creature* gorka = GetNpcRider())
        {
            TrackActor(gorka);
            gorka->SetWalk(false);
            gorka->GetMotionMaster()->MovePoint(POINT_ACTOR_MOVE, CrisisCallSpot, true);
        }
        _events.ScheduleEvent(EVENT_CRISIS_CALL, 8000);
        _events.ScheduleEvent(EVENT_CRISIS_MOUNT_TIMEOUT, 25000);
    }

    void ReachedRider() override
    {
        if (!_boarded && !_seating)
            _events.ScheduleEvent(EVENT_CRISIS_GO, 1000);
    }

    void OnPlayerBoarded(Player* player) override
    {
        if (_started)
            return;
        _events.CancelEvent(EVENT_RIDE_BOARD_CHECK);
        _events.CancelEvent(EVENT_CRISIS_MOUNT_TIMEOUT);
        Say(GetNpcRider(), SAY_GORKA_TO_MORSHAN);
        (void)player;
        BeginRide();
    }

    void ReachedPoint(size_t index) override
    {
        Creature* gorka = GetNpcRider();
        if (index == CrisisWoodsSummonIndex)
        {
            SummonGroup(CrisisWoodsBowmen, std::extent<decltype(CrisisWoodsBowmen)>::value, RoutePos(CrisisBowmenIndex), _bowmen);
            SummonGroup(CrisisWoodsLeaper, std::extent<decltype(CrisisWoodsLeaper)>::value, RoutePos(CrisisLeapIndex), _leaper);
        }
        else if (index == CrisisBowmenIndex)
        {
            for (ObjectGuid const& guid : _bowmen)
                if (Creature* bowman = ObjectAccessor::GetCreature(*me, guid))
                    if (bowman->IsAIEnabled)
                    {
                        bowman->AI()->SetGUID(me->GetGUID(), DATA_FACE_GUID);
                        bowman->AI()->DoAction(ACTION_ACTOR_FIGHT_EMOTES);
                        bowman->DespawnOrUnsummon(15000);
                    }
        }
        else if (index == CrisisLeapIndex)
        {
            if (Creature* leaper = FirstAlive(_leaper))
            {
                Position const to(me->GetPositionX() + 3.0f, me->GetPositionY() + 3.0f, me->GetPositionZ());
                leaper->GetMotionMaster()->MoveJump(to, 18.0f, 8.0f, POINT_ACTOR_MOVE);
                if (gorka)
                    gorka->CastSpell(leaper, SPELL_GORKA_BOWSHOT, true);
                _events.ScheduleEvent(EVENT_CRISIS_LEAPER_DIES, 1200);
            }
            SummonBlock();
        }
        else if (index == CrisisBlockIndex)
        {
            Say(BlockSpeaker(0), SAY_ASSAILANT_FAR_ENOUGH);
            _events.ScheduleEvent(EVENT_CRISIS_OUT_OF_OUR_WAY, 1800);
        }
        else if (index == CrisisBreakIndex)
        {
            _events.ScheduleEvent(EVENT_CRISIS_KILL_HER, 100);
            _events.ScheduleEvent(EVENT_CRISIS_SHOOT, 900);
            _events.ScheduleEvent(EVENT_CRISIS_FIRE, 1700);
            _events.ScheduleEvent(EVENT_CRISIS_UNGHH, 2600);
            _events.ScheduleEvent(EVENT_CRISIS_WOUNDED, 4600);
            // Brutusk barrels through: the speaker (a private copy) is knocked aside
            if (Creature* speaker = BlockSpeaker(0))
            {
                Say(speaker, SAY_ASSAILANT_AHHH);
                speaker->GetMotionMaster()->MoveKnockbackFrom(me->GetPositionX(), me->GetPositionY(), 10.0f, 5.0f);
            }
        }
    }

    // The road block: three private assailants on the road (Legion has no static assailants there)
    void SummonBlock()
    {
        Player* player = GetRider();
        if (!player)
            return;
        for (uint8 i = 0; i < 3; ++i)
        {
            float const x = CrisisBlockCenter.GetPositionX() + 4.0f * i - 2.0f;
            float const y = CrisisBlockCenter.GetPositionY() - 5.0f + 4.0f * i;
            if (Creature* copy = SummonPrivateActor(player, NPC_SCENE_ASSAILANT, x, y, CrisisBlockCenter.GetPositionZ(), 0.6f))
            {
                copy->DespawnOrUnsummon(30000);
                TrackActor(copy);
                _blockSpeakers.push_back(copy->GetGUID());
            }
        }
    }

    Creature* BlockSpeaker(size_t index)
    {
        if (_blockSpeakers.empty())
            return nullptr;
        Creature* speaker = ObjectAccessor::GetCreature(*me, _blockSpeakers[std::min(index, _blockSpeakers.size() - 1)]);
        return speaker && speaker->IsAlive() ? speaker : nullptr;
    }

    void Arrived() override
    {
        _keepUpdating = true;
        _events.CancelEvent(EVENT_RIDE_TIMEOUT);
        _events.CancelEvent(EVENT_RIDE_CHECK);
        ReleasePassengers();
        End(false);
        _events.ScheduleEvent(EVENT_CRISIS_DISMOUNT_GORKA, 500);
    }

    void SceneEvent(uint32 eventId) override
    {
        Player* player = GetRider();
        Creature* gorka = GetNpcRider();
        switch (eventId)
        {
            case EVENT_CRISIS_CALL:
                Say(gorka, EMOTE_GORKA_CALLS);
                _events.ScheduleEvent(EVENT_CRISIS_COME, 1500);
                break;
            case EVENT_CRISIS_COME:
                me->SetWalk(false);
                me->GetMotionMaster()->MovePoint(POINT_RIDE_TO_RIDER, CrisisMountSpot, true);
                break;
            case EVENT_CRISIS_MOUNT_TIMEOUT:
                if (!_boarded)
                    End(true);
                break;
            case EVENT_CRISIS_GO:
                if (_seating || _boarded)
                    break;
                _seating = true;
                if (!SeatRiders(gorka, SPELL_GORKA_RIDE_BRUTUSK, SPELL_RIDE_BRUTUSK_II))
                    End(true);
                break;
            case EVENT_CRISIS_LEAPER_DIES:
                KillActors(_leaper);
                break;
            case EVENT_CRISIS_OUT_OF_OUR_WAY:
                Say(gorka, SAY_GORKA_OUT_OF_OUR_WAY);
                break;
            case EVENT_CRISIS_KILL_HER:
                Say(BlockSpeaker(1), SAY_ASSAILANT_KILL_HER);
                break;
            case EVENT_CRISIS_SHOOT:
                Say(BlockSpeaker(2), SAY_ASSAILANT_SHOOT);
                break;
            case EVENT_CRISIS_FIRE:
                Say(BlockSpeaker(1), SAY_ASSAILANT_FIRE);
                break;
            case EVENT_CRISIS_UNGHH:
                Say(gorka, SAY_GORKA_UNGHH);
                break;
            case EVENT_CRISIS_WOUNDED:
                Say(gorka, SAY_GORKA_WOUNDED);
                break;
            case EVENT_CRISIS_DISMOUNT_GORKA:
                if (gorka)
                {
                    gorka->SetWalk(true);
                    gorka->GetMotionMaster()->MovePoint(POINT_ACTOR_MOVE, me->GetPositionX() + 2.5f, me->GetPositionY() + 3.0f, me->GetPositionZ(), true);
                }
                _events.ScheduleEvent(EVENT_CRISIS_COLLAPSE, 1500);
                break;
            case EVENT_CRISIS_COLLAPSE:
                if (gorka)
                {
                    gorka->SetStandState(UNIT_STAND_STATE_KNEEL);
                    Say(gorka, SAY_GORKA_FINISHED);
                }
                GiveRideCredit(player, QUEST_CRISIS_AT_SPLINTERTREE, NPC_GORKA_RIDER);
                _events.ScheduleEvent(EVENT_CRISIS_SERVED, 3000);
                _events.ScheduleEvent(EVENT_CRISIS_LEAVE, 2000);
                break;
            case EVENT_CRISIS_SERVED:
                Say(gorka, SAY_GORKA_SERVED);
                _events.ScheduleEvent(EVENT_CRISIS_DEAD, 6000);
                break;
            case EVENT_CRISIS_DEAD:
                if (gorka)
                {
                    gorka->SetStandState(UNIT_STAND_STATE_DEAD);
                    gorka->DespawnOrUnsummon(60000);
                }
                // Gorka's body stays its 60 s on its own: off the actor list first, so it outlives the ride
                _actors.erase(std::remove(_actors.begin(), _actors.end(), _npcRiderGUID), _actors.end());
                if (gorka && gorka->IsAIEnabled)
                    gorka->AI()->SetGUID(ObjectGuid::Empty, DATA_RIDE_GUID);
                DespawnActors(0);
                _keepUpdating = false;
                me->DespawnOrUnsummon();
                break;
            case EVENT_CRISIS_LEAVE:
                // Brutusk trots back out of the gate (he goes with the scene's end)
                me->SetWalk(true);
                me->GetMotionMaster()->MovePoint(POINT_ACTOR_MOVE, CrisisGateOut, true);
                break;
            default:
                break;
        }
    }

    std::vector<ObjectGuid> _bowmen;
    std::vector<ObjectGuid> _leaper;
    std::vector<ObjectGuid> _blockSpeakers;
    bool _seating = false;
};

// ---------------------------------------------------------------------------------------------------------------------------
// 13712 To the Rescue! - 34007 Brutusk III with a private Kadrak 34006 in the saddle
// What the player sees (sourced lines BT 34047 34049 34160 34087 34094 34111-34114 34117 34164 34165 34171 34182; the wiki's
// "removed from game" section, comments 2011-09-17 / 2011-12-16: lightning at group 1, stomps on groups 2-3, lightning on group
// 4; second-pass.md: ~1:35-1:50 to the gate, a Raging Ancient there): "Now... witness the power of a war kodo in the hands of a
// master!" - Brutusk comes, Kadrak takes the saddle and the player sits behind him; "To Splintertree!"; group 1: "Make 'em pay,
// Brutusk!", chain lightning, Kadrak laughs, "Teach them the meaning of blood and thunder!"; groups 2 and 3: Brutusk leaps
// among them and stomps, "Lok'tar Ogar!!"; "Not far now...."; "Splintertree..."; group 4 lightning, "We must break the
// siege!", "For the Horde!!", "Open the gates brothers! Let us welcome our visitors in true Horde fashion!"; guards come out
// ("Blood and Thunder!", "For the Horde!!") and fight the skirmishers, "Drive them back! Back to Darnassus!", lightning on the
// skirmishers; a Raging Ancient throws a boulder at Brutusk, who falls; both riders are thrown off, "Brutusk... NOOOOOO!!";
// Kadrak throws his axe and the Ancient falls; "The siege is broken... for now. Follow me to Splintertree.", and Kadrak walks
// into Splintertree to where his Splintertree self stands, and goes. The credit ("Splintertree Post Siege Broken").
// Ours: the route, the actors' entries, counts and spots, every line's timing, the throw and the axe as emotes (64477 Throw
// Brutusk Boulder is a dummy whose nearby-entry search would run at its 50 000 yd range), the Ancient killed by script,
// Brutusk lying dead (a stand state: he keeps his AI so the scene can finish), the credit as Brutusk falls, while the player is
// still seated (walk W1: at "The siege is broken" it came 6.3 s after the set-down, and a hearth or logout there lost it).
// ---------------------------------------------------------------------------------------------------------------------------
enum RescueScene
{
    EVENT_RESCUE_MOUNT_TIMEOUT    = EVENT_NB_SCENE_FIRST,
    EVENT_RESCUE_GO,
    EVENT_RESCUE_G1_DIE,
    EVENT_RESCUE_G1_LAUGH,
    EVENT_RESCUE_G2_DIE,
    EVENT_RESCUE_G3_DIE,
    EVENT_RESCUE_G4_DIE,
    EVENT_RESCUE_OPEN_GATES,
    EVENT_RESCUE_GUARDS_YELL,
    EVENT_RESCUE_DRIVE_BACK,
    EVENT_RESCUE_GATE_LIGHTNING,
    EVENT_RESCUE_GATE_SKIRMISHERS_DIE,
    EVENT_RESCUE_BOULDER,
    EVENT_RESCUE_BRUTUSK_FALLS,
    EVENT_RESCUE_NOOO,
    EVENT_RESCUE_AXE,
    EVENT_RESCUE_ANCIENT_DIES,
    EVENT_RESCUE_SIEGE_BROKEN,
    EVENT_RESCUE_KADRAK_LEAVES,
    EVENT_RESCUE_CLEANUP,
};

struct npc_nb_brutusk_rescue : public npc_nb_brutusk_ride_base
{
    npc_nb_brutusk_rescue(Creature* creature) : npc_nb_brutusk_ride_base(creature, RescueRate)
    {
        _route.assign(std::begin(RescueRoute), std::end(RescueRoute));
    }

    void SetGUID(ObjectGuid const& guid, int32 id) override
    {
        if (id != DATA_RIDER_GUID || !_npcRiderGUID.IsEmpty())
            return;
        _npcRiderGUID = guid;
        TrackActor(GetNpcRider());
        me->SetWalk(false);
        me->GetMotionMaster()->MovePoint(POINT_RIDE_TO_RIDER, RescueMountSpot, true);
        _events.ScheduleEvent(EVENT_RESCUE_MOUNT_TIMEOUT, 20000);
    }

    void ReachedRider() override
    {
        if (!_boarded && !_seating)
            _events.ScheduleEvent(EVENT_RESCUE_GO, 500);
    }

    void OnPlayerBoarded(Player* /*player*/) override
    {
        if (_started)
            return;
        _events.CancelEvent(EVENT_RIDE_BOARD_CHECK);
        _events.CancelEvent(EVENT_RESCUE_MOUNT_TIMEOUT);
        Say(GetNpcRider(), SAY_KADRAK_RIDER_GO);
        BeginRide();
    }

    void ReachedPoint(size_t index) override
    {
        Creature* kadrak = GetNpcRider();
        switch (index)
        {
            case 3:
                SummonGroup(RescueGroup1, std::extent<decltype(RescueGroup1)>::value, RoutePos(5), _group1);
                break;
            case 5:
                Say(kadrak, SAY_KADRAK_RIDER_MAKE_EM_PAY);
                if (Creature* target = FirstAlive(_group1))
                    DoCast(target, SPELL_BRUTUSK_CHAIN_LIGHTNING, true);
                _events.ScheduleEvent(EVENT_RESCUE_G1_DIE, 1000);
                _events.ScheduleEvent(EVENT_RESCUE_G1_LAUGH, 2000);
                break;
            case 9:
                SummonGroup(RescueGroup2, std::extent<decltype(RescueGroup2)>::value, RoutePos(11), _group2);
                break;
            case 11:
                DoCast(me, SPELL_KODO_STOMP, true);
                Say(kadrak, SAY_KADRAK_RIDER_LOKTAR);
                _events.ScheduleEvent(EVENT_RESCUE_G2_DIE, 800);
                break;
            case 13:
                SummonGroup(RescueGroup3, std::extent<decltype(RescueGroup3)>::value, RoutePos(15), _group3);
                break;
            case 14:
                Say(kadrak, SAY_KADRAK_RIDER_NOT_FAR);
                break;
            case 15:
                DoCast(me, SPELL_KODO_STOMP, true);
                if (kadrak)
                    kadrak->HandleEmoteCommand(EMOTE_ONESHOT_LAUGH);
                _events.ScheduleEvent(EVENT_RESCUE_G3_DIE, 800);
                break;
            case 19:
                SummonGroup(RescueGroup4, std::extent<decltype(RescueGroup4)>::value, RoutePos(21), _group4);
                break;
            case 20:
                Say(kadrak, SAY_KADRAK_RIDER_SPLINTERTREE);
                break;
            case 21:
                if (Creature* target = FirstAlive(_group4))
                    DoCast(target, SPELL_BRUTUSK_CHAIN_LIGHTNING, true);
                _events.ScheduleEvent(EVENT_RESCUE_G4_DIE, 1000);
                SummonGroup(RescueGateSkirmishers, std::extent<decltype(RescueGateSkirmishers)>::value, RescueGatePos, _gateSkirmishers);
                SummonGroup(RescueGateGuards, std::extent<decltype(RescueGateGuards)>::value, RoutePos(_route.size() - 1), _gateGuards);
                SummonGroup(RescueGateAncient, std::extent<decltype(RescueGateAncient)>::value, RoutePos(_route.size() - 1), _ancient);
                break;
            default:
                break;
        }
    }

    // Stopped before the gate: the gate scene plays here and Brutusk stays until it ends
    void Arrived() override
    {
        _keepUpdating = true;
        _events.CancelEvent(EVENT_RIDE_TIMEOUT);
        me->SetFacingTo(me->GetAngle(&RescueGatePos));
        Say(GetNpcRider(), SAY_KADRAK_RIDER_FOR_THE_HORDE);
        _events.ScheduleEvent(EVENT_RESCUE_OPEN_GATES, 2500);
    }

    void SceneEvent(uint32 eventId) override
    {
        Player* player = GetRider();
        Creature* kadrak = GetNpcRider();
        switch (eventId)
        {
            case EVENT_RESCUE_MOUNT_TIMEOUT:
                if (!_boarded)
                    End(true);
                break;
            case EVENT_RESCUE_GO:
                if (_seating || _boarded)
                    break;
                _seating = true;
                if (!SeatRiders(kadrak, SPELL_KADRAK_RIDE_BRUTUSK, SPELL_RIDE_BRUTUSK_III))
                    End(true);
                break;
            case EVENT_RESCUE_G1_DIE:
                KillActors(_group1);
                break;
            case EVENT_RESCUE_G1_LAUGH:
                if (kadrak)
                    kadrak->HandleEmoteCommand(EMOTE_ONESHOT_LAUGH);
                Say(kadrak, SAY_KADRAK_RIDER_BLOOD_THUNDER);
                break;
            case EVENT_RESCUE_G2_DIE:
                KillActors(_group2);
                break;
            case EVENT_RESCUE_G3_DIE:
                KillActors(_group3);
                break;
            case EVENT_RESCUE_G4_DIE:
                KillActors(_group4);
                Say(kadrak, SAY_KADRAK_RIDER_SIEGE);
                break;
            case EVENT_RESCUE_OPEN_GATES:
            {
                Say(kadrak, SAY_KADRAK_RIDER_OPEN_GATES);
                // The guards run at the skirmishers and fight them (emotes)
                size_t i = 0;
                for (ObjectGuid const& guid : _gateGuards)
                {
                    Creature* guard = ObjectAccessor::GetCreature(*me, guid);
                    Creature* foe = _gateSkirmishers.empty() ? nullptr : ObjectAccessor::GetCreature(*me, _gateSkirmishers[i % _gateSkirmishers.size()]);
                    ++i;
                    if (!guard || !foe || !guard->IsAIEnabled || !foe->IsAIEnabled)
                        continue;
                    guard->SetWalk(false);
                    guard->GetMotionMaster()->MovePoint(POINT_ACTOR_MOVE, foe->GetPositionX() + 2.0f, foe->GetPositionY() + 1.5f, foe->GetPositionZ(), true);
                    guard->AI()->SetGUID(foe->GetGUID(), DATA_FACE_GUID);
                    guard->AI()->DoAction(ACTION_ACTOR_FIGHT_EMOTES);
                    foe->AI()->SetGUID(guard->GetGUID(), DATA_FACE_GUID);
                    foe->AI()->DoAction(ACTION_ACTOR_FIGHT_EMOTES);
                }
                _events.ScheduleEvent(EVENT_RESCUE_GUARDS_YELL, 1500);
                _events.ScheduleEvent(EVENT_RESCUE_DRIVE_BACK, 3000);
                break;
            }
            case EVENT_RESCUE_GUARDS_YELL:
                if (_gateGuards.size() > 0)
                    Say(ObjectAccessor::GetCreature(*me, _gateGuards[0]), SAY_GUARD_BLOOD_AND_THUNDER);
                if (_gateGuards.size() > 2)
                    Say(ObjectAccessor::GetCreature(*me, _gateGuards[2]), SAY_GUARD_FOR_THE_HORDE);
                break;
            case EVENT_RESCUE_DRIVE_BACK:
                Say(kadrak, SAY_KADRAK_RIDER_DRIVE_BACK);
                _events.ScheduleEvent(EVENT_RESCUE_GATE_LIGHTNING, 2000);
                _events.ScheduleEvent(EVENT_RESCUE_BOULDER, 4500);
                break;
            case EVENT_RESCUE_GATE_LIGHTNING:
                if (Creature* target = FirstAlive(_gateSkirmishers))
                {
                    me->SetFacingToObject(target);
                    DoCast(target, SPELL_BRUTUSK_CHAIN_LIGHTNING, true);
                }
                _events.ScheduleEvent(EVENT_RESCUE_GATE_SKIRMISHERS_DIE, 1000);
                break;
            case EVENT_RESCUE_GATE_SKIRMISHERS_DIE:
                KillActors(_gateSkirmishers);
                break;
            case EVENT_RESCUE_BOULDER:
                if (Creature* ancient = FirstAlive(_ancient))
                {
                    ancient->SetFacingToObject(me);
                    ancient->HandleEmoteCommand(EMOTE_ONESHOT_ATTACK_THROWN);
                }
                _events.ScheduleEvent(EVENT_RESCUE_BRUTUSK_FALLS, 1500);
                break;
            case EVENT_RESCUE_BRUTUSK_FALLS:
                _events.CancelEvent(EVENT_RIDE_CHECK);
                // The ride is done: credit while he is still on the seat, before the set-down (the scene below is only to watch)
                if (IsRiding(player))
                    GiveRideCredit(player, QUEST_TO_THE_RESCUE, NPC_BRUTUSK_RESCUE);
                ReleasePassengers();
                End(false);
                me->SetStandState(UNIT_STAND_STATE_DEAD);
                _events.ScheduleEvent(EVENT_RESCUE_NOOO, 1000);
                break;
            case EVENT_RESCUE_NOOO:
                Say(kadrak, SAY_KADRAK_RIDER_NOOO);
                _events.ScheduleEvent(EVENT_RESCUE_AXE, 2500);
                break;
            case EVENT_RESCUE_AXE:
                if (Creature* ancient = FirstAlive(_ancient))
                    if (kadrak)
                    {
                        kadrak->SetFacingToObject(ancient);
                        kadrak->HandleEmoteCommand(EMOTE_ONESHOT_ATTACK_THROWN);
                    }
                _events.ScheduleEvent(EVENT_RESCUE_ANCIENT_DIES, 800);
                break;
            case EVENT_RESCUE_ANCIENT_DIES:
                if (Creature* ancient = FirstAlive(_ancient))
                    (kadrak ? static_cast<Unit*>(kadrak) : static_cast<Unit*>(me))->Kill(ancient);
                _events.ScheduleEvent(EVENT_RESCUE_SIEGE_BROKEN, 2000);
                break;
            case EVENT_RESCUE_SIEGE_BROKEN:
                Say(kadrak, SAY_KADRAK_RIDER_SIEGE_BROKEN);
                _events.ScheduleEvent(EVENT_RESCUE_KADRAK_LEAVES, 3000);
                break;
            case EVENT_RESCUE_KADRAK_LEAVES:
                if (kadrak)
                {
                    // Off the actor list: he walks in on his own and goes at his Splintertree self's spot (~90 yd)
                    _actors.erase(std::remove(_actors.begin(), _actors.end(), _npcRiderGUID), _actors.end());
                    if (kadrak->IsAIEnabled)
                        kadrak->AI()->SetGUID(ObjectGuid::Empty, DATA_RIDE_GUID);
                    kadrak->SetWalk(true);
                    kadrak->GetMotionMaster()->MovePoint(POINT_ACTOR_DESPAWN, RescueKadrakHome, true);
                    kadrak->DespawnOrUnsummon(uint32(kadrak->GetExactDist(&RescueKadrakHome) / WALK_SPEED * IN_MILLISECONDS) + 10 * IN_MILLISECONDS);
                }
                _events.ScheduleEvent(EVENT_RESCUE_CLEANUP, 15000);
                break;
            case EVENT_RESCUE_CLEANUP:
                DespawnActors(0);
                _keepUpdating = false;
                me->DespawnOrUnsummon(30000);
                break;
            default:
                break;
        }
    }

    std::vector<ObjectGuid> _group1, _group2, _group3, _group4;
    std::vector<ObjectGuid> _gateGuards, _gateSkirmishers, _ancient;
    bool _seating = false;
};

// ---------------------------------------------------------------------------------------------------------------------------
// Starting the gossip rides. Both return whether the ride was set up, so the giver speaks only then (a second choice while one
// is being set up does nothing).
// ---------------------------------------------------------------------------------------------------------------------------
bool StartCrisisRide(Creature* gorka, Player* player)
{
    if (!CanStartRide(player) || HasOwnSummon(player, NPC_BRUTUSK_CRISIS, 250.0f))
        return false;

    Creature* rider = SummonPrivate(player, NPC_GORKA_RIDER, gorka->GetPosition());
    Creature* brutusk = SummonPrivate(player, NPC_BRUTUSK_CRISIS, CrisisBrutuskSpawn);
    if (!rider || !brutusk || !brutusk->GetVehicleKit() || !brutusk->IsAIEnabled)
    {
        TC_LOG_ERROR("scripts", "zone_northern_barrens_s3: could not set up Crisis at Splintertree for player %u", player->GetGUIDLow());
        if (rider)
            rider->DespawnOrUnsummon();
        if (brutusk)
            brutusk->DespawnOrUnsummon();
        return false;
    }
    brutusk->AI()->SetGUID(rider->GetGUID(), DATA_RIDER_GUID);
    return true;
}

bool StartRescueRide(Creature* kadrak, Player* player)
{
    if (!CanStartRide(player) || HasOwnSummon(player, NPC_BRUTUSK_RESCUE, 250.0f))
        return false;

    Position riderPos = kadrak->GetPosition();
    kadrak->MovePosition(riderPos, 2.0f, float(M_PI) / 2.0f);   // 64240 Summon Kadrak puts him beside Kadrak
    Creature* rider = SummonPrivate(player, NPC_KADRAK_RIDER, riderPos);
    Creature* brutusk = SummonPrivate(player, NPC_BRUTUSK_RESCUE, RescueBrutuskSpawn);
    if (!rider || !brutusk || !brutusk->GetVehicleKit() || !brutusk->IsAIEnabled)
    {
        TC_LOG_ERROR("scripts", "zone_northern_barrens_s3: could not set up To the Rescue! for player %u", player->GetGUIDLow());
        if (rider)
            rider->DespawnOrUnsummon();
        if (brutusk)
            brutusk->DespawnOrUnsummon();
        return false;
    }
    brutusk->AI()->SetGUID(rider->GetGUID(), DATA_RIDER_GUID);
    return true;
}

// 8582 - Kadrak (Mor'shan; menu 10411). Legion's SmartAI keeps the reins (option 0, rows 0-1; Kadrak's answer BT 33515 and
// the option's conditions re-checked here); this adds option 1, "I am ready to
// accompany you to Splintertree, Kadrak!" (BT 34040, conditions: 13712 in the log), which starts the ride after "Now...
// witness the power of a war kodo in the hands of a master!" (BT 34047). Kadrak himself never moves.
struct npc_nb_kadrak : public SmartAI
{
    npc_nb_kadrak(Creature* creature) : SmartAI(creature) { }

    void sGossipSelect(Player* player, uint32 menuId, uint32 gossipListId) override
    {
        if (menuId == MENU_KADRAK && gossipListId == OPTION_KADRAK_REINS && player)
        {
            // The option's own conditions again (sGossipSelect runs before the menu check): 13628 in the log, no reins yet.
            // Legion's SmartAI rows then add the reins and close; Kadrak answers BT 33515 to this player.
            if (player->GetQuestStatus(QUEST_GOT_WOOD) != QUEST_STATUS_INCOMPLETE || player->HasItemCount(ITEM_KADRAKS_REINS, 1))
            {
                player->PlayerTalkClass->SendCloseGossip();
                return;
            }
            SmartAI::sGossipSelect(player, menuId, gossipListId);
            if (player->HasItemCount(ITEM_KADRAKS_REINS, 1))
                TalkToPlayer(me, SAY_KADRAK_REINS, player);
            return;
        }

        if (menuId != MENU_KADRAK || gossipListId != OPTION_KADRAK_READY || !player)
        {
            SmartAI::sGossipSelect(player, menuId, gossipListId);
            return;
        }

        player->PlayerTalkClass->SendCloseGossip();
        // sGossipSelect runs before the menu check: the quest again
        if (player->GetQuestStatus(QUEST_TO_THE_RESCUE) != QUEST_STATUS_INCOMPLETE || !CanStartRide(player))
            return;
        if (StartRescueRide(me, player))
            TalkToPlayer(me, SAY_KADRAK_READY, player);
    }
};

// 33421 - Gorka (Warsong Labor Camp; menu 10342, option 0 "I am ready, Gorka. To Kadrak!", conditions: 13653 in the log)
// Replaces her SmartAI, which credited 13653 to every player within 10 yd of her on gossip hello.
struct npc_nb_gorka : public ScriptedAI
{
    npc_nb_gorka(Creature* creature) : ScriptedAI(creature) { }

    void sGossipSelect(Player* player, uint32 menuId, uint32 gossipListId) override
    {
        if (menuId != MENU_GORKA || gossipListId != OPTION_GORKA_READY || !player)
            return;

        player->PlayerTalkClass->SendCloseGossip();
        if (player->GetQuestStatus(QUEST_CRISIS_AT_SPLINTERTREE) != QUEST_STATUS_INCOMPLETE || !CanStartRide(player))
            return;
        if (StartCrisisRide(me, player))
            TalkToPlayer(me, SAY_GORKA_FOLLOW, player);
    }

    void UpdateAI(uint32 /*diff*/) override
    {
        if (!UpdateVictim())
            return;
        DoMeleeAttackIfReady();
    }
};

// ---------------------------------------------------------------------------------------------------------------------------
// 62772 Summon Gorat's Spirit (item 45023 Imbued Blood of Gorat, 13621 Gorat's Vengeance) - one spirit per player at a time.
// Replaces Legion's condition 17/0/62772 (no 33304 within 100 yd), which also saw the personal spirit of another player and so
// refused a second player's cast while someone else's event played (walk W1, Minor). The spirit is a personal summon
// (SummonProperties 719), so only its own summoner counts now.
// ---------------------------------------------------------------------------------------------------------------------------
enum GoratsSpirit
{
    NPC_SPIRIT_OF_GORAT             = 33304,
};

class spell_nb_summon_gorats_spirit : public SpellScript
{
    PrepareSpellScript(spell_nb_summon_gorats_spirit);

    SpellCastResult CheckOwnSpirit()
    {
        Player* player = GetCaster() ? GetCaster()->ToPlayer() : nullptr;
        if (player && HasOwnSummon(player, NPC_SPIRIT_OF_GORAT, 100.0f))
            return SPELL_FAILED_ALREADY_HAVE_SUMMON;
        return SPELL_CAST_OK;
    }

    void Register() override
    {
        OnCheckCast += SpellCheckCastFn(spell_nb_summon_gorats_spirit::CheckOwnSpirit);
    }
};

void AddSC_northern_barrens_s3()
{
    RegisterCreatureAI(npc_nb_morshan_actor);
    RegisterCreatureAI(npc_nb_brutusk_parked);
    RegisterCreatureAI(npc_nb_brutusk_got_wood);
    RegisterCreatureAI(npc_nb_brutusk_crisis);
    RegisterCreatureAI(npc_nb_brutusk_rescue);
    RegisterCreatureAI(npc_nb_kadrak);
    RegisterCreatureAI(npc_nb_gorka);
    RegisterSpellScript(spell_nb_summon_gorats_spirit);
}
