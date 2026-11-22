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

// Burning Steppes: Morgan's Vigil and Flame Crest (the radio quests, commander lines, the Bogpaddle Bullet).
//
// Research: internal notes D-morgan-s-vigil-and-flame-crest-quests-de.md (event briefs D-E1, D-E2) and
// plan.md section D. The behaviour is MoP's (MoP 5.4.8 32aa07cf radio spells, 9bc2b360 lines, db13de2a the rocket), translated
// to Legion's quest, AI and vehicle code. What is sourced and what is ours is said at each script.

#include "ScriptMgr.h"
#include "ScriptedCreature.h"
#include "CombatAI.h"
#include "DB2Stores.h"
#include "GossipDef.h"
#include "MiscPackets.h"
#include "MotionMaster.h"
#include "ObjectAccessor.h"
#include "Player.h"
#include "QuestData.h"
#include "TemporarySummon.h"
#include "Vehicle.h"
#include "WorldSession.h"
#include "zone_hillsbrad_scene.h"
#include <algorithm>
#include <mutex>
#include <unordered_set>
#include <vector>

// ---------------------------------------------------------------------------------------------------------------------------
// The radio quests: Placing the Pawns, Locked and Loaded, Abuse of Power
// ---------------------------------------------------------------------------------------------------------------------------

namespace
{
    // What the player sees (sourced: wiki start=Automatic on 28326 / 28449 / 28327 / 28453, PortraitGiver Troteman 33272 /
    // Eitrigg 36191 in the TDBs; Abuse of Power "radioed in" on accepting I Am the Law / the Lash, Wowhead 28440 2010-11-26
    // [+11]): once the last quest of a set is handed in, the next quest is put in his log by itself, wherever he is, without a
    // window or sound (Wowhead 28453 2011-05-26 [+1]: "accepted without text or sound ... good that you can see the questionmark
    // on the map"). Retail did this with server-side QUEST_START spells (89848, 90404, 90372, 90500)
    // that do not exist in the 7.3.5 data, and Legion has no server-side spell store: a PlayerScript does it.
    //
    // Ours: the one-second delay (RewardQuest and the accept handlers are still running when the hooks are called; the add
    // waits until they are done), and no retry at login: a player whose log was full at the hand-in, or who abandoned the quest, takes it from Colonel
    // Troteman / Eitrigg, who offer both camp radio quests (2026_11_27_38). Abuse of Power has its Chiselgrip starters.
    struct RadioLink
    {
        uint32 Trigger;
        uint32 Next;
    };

    // On the reward of any quest of a set; the next quest's prerequisites (2026_11_27_38) make it wait for the whole set
    RadioLink const RadioOnReward[] =
    {
        { 28314, 28326 }, { 28315, 28326 }, { 28316, 28326 },   // Blood Tour group (A) -> Placing the Pawns
        { 28446, 28449 }, { 28447, 28449 }, { 28448, 28449 },   // Blood Tour group (H) -> Placing the Pawns
        { 28317, 28327 }, { 28318, 28327 }, { 28319, 28327 },   // the deliveries (A) -> Locked and Loaded
        { 28450, 28453 }, { 28451, 28453 }, { 28452, 28453 },   // the deliveries (H) -> Locked and Loaded
    };

    // On accepting I Am the Law / I Am the Lash (Abuse of Power's own gate is scope C's: "in the log or done", 2026_11_27_29)
    RadioLink const RadioOnAccept[] =
    {
        { 28278, 28279 },   // I Am the Law and I Am the Lash (A) -> Abuse of Power
        { 28439, 28440 },   // I Am the Law and I Am the Lash (H) -> Abuse of Power
    };

    uint32 const RadioDelay = 1000;

    // The quest is added only if the player could take it from an NPC now (prerequisites, conditions, race, level) and has room
    // for it (CanAddQuest tells him when the log is full). Added silently, as retail (no quest window: SmartAI OFFER_QUEST
    // directAdd would open one for an AUTO_ACCEPT quest). Placing the Pawns and Locked and Loaded have no objectives, so
    // AddQuestAndCheckCompletion completes them at once; Abuse of Power has its kill objective and is handed in from the log.
    void TryRadioQuest(Player* player, uint32 questId)
    {
        if (!player->IsInWorld() || player->GetSession()->PlayerLogout())
            return;

        Quest const* quest = sQuestDataStore->GetQuestTemplate(questId);
        if (!quest || player->GetQuestStatus(questId) != QUEST_STATUS_NONE)
            return;

        if (!player->CanTakeQuest(quest, false) || !player->CanAddQuest(quest, true))
            return;

        player->AddQuestAndCheckCompletion(quest, nullptr);
    }

    // The event lives on the player (Unit::m_Functions): it dies with him at logout, so the captured pointer cannot dangle
    void ScheduleRadioQuest(Player* player, uint32 questId)
    {
        player->AddDelayedEvent(RadioDelay, [player, questId]() -> void
        {
            TryRadioQuest(player, questId);
        });
    }
}

// Legion's paths (each read in this tree):
// - OnQuestReward: Player::RewardQuest puts the quest in m_RewardedQuests, then SendQuestReward calls
//   ScriptMgr::OnPlayerQuestReward, for every hand-in (at an NPC, an object, or from the log).
// - OnQuestAccept(player, quest) runs at the end of Player::AddQuestAndCheckCompletion, but only when the accept has a giver:
//   at an NPC, an object, an item, the auto-accepted follow-up of HandleQuestGiverChooseReward, and a party-shared accept
//   (HandleQuestGiverAcceptQuest with the sharer as the giver). It is NOT called for a giver-less add (HandleQuestConfirmAccept
//   of a QUEST_FLAGS_PARTY_ACCEPT quest, SmartAI OFFER_QUEST directAdd, this script's own adds): I Am the Law / the Lash have
//   neither the flag nor such a starter (Flags 0x300008; starter General Thorg'izog 48133), so every way to take them is covered.
class player_bs_vigil_crest_radio : public PlayerScript
{
public:
    player_bs_vigil_crest_radio() : PlayerScript("player_bs_vigil_crest_radio") { }

    void OnQuestReward(Player* player, Quest const* quest) override
    {
        for (RadioLink const& link : RadioOnReward)
            if (link.Trigger == quest->GetQuestId())
                ScheduleRadioQuest(player, link.Next);
    }

    void OnQuestAccept(Player* player, Quest const* quest) override
    {
        for (RadioLink const& link : RadioOnAccept)
            if (link.Trigger == quest->GetQuestId())
                ScheduleRadioQuest(player, link.Next);
    }
};

// ---------------------------------------------------------------------------------------------------------------------------
// The Blackrock commanders: the delivery lines and Thorg'izog's aggro yell
// ---------------------------------------------------------------------------------------------------------------------------

enum BlackrockCommanders
{
    NPC_GENERAL_THORGIZOG           = 48316,

    TALK_COMMANDER_DELIVERY         = 0,    // 48316 BT 48784 (yell), 48314 BT 48785, 48312 BT 48786
    TALK_THORGIZOG_AGGRO            = 5,    // BT 50368 "Lok-Narash! To battle!"; not group 1 (AggressorAI's 1-in-4 combat group)
};

uint32 const DeliveryQuests[] = { 28317, 28318, 28319, 28450, 28451, 28452 };

// 48312 High Warlock Xi'lun, 48314 Dragon-Lord Neeralak, 48316 General Thorg'izog (the deliveries' enders, Glory Amidst Chaos'
// targets)
// What the player sees (sourced: the delivery lines on the wiki pages and BT 48784-48786; the yell, Wowhead 28321 2012-04-13):
// the commander he hands a delivery to speaks its line to him (Thorg'izog yells it); Thorg'izog yells "Lok-Narash! To battle!"
// whenever he is pulled. They fight as Legion's generic AI makes them (AggressorAI: their 7.x creature_template_spell lists,
// Demon Armor, the felhunter, the 1-in-4 combat text group 1, which they have none of): a script without that base, or SmartAI,
// would drop their abilities. Ours: the yell on every pull (MoP's SmartAI did the same; a named NPC's line).
// Walk: engage = the base's EnterCombat after the yell; evade, death, respawn = the base's (this AI keeps no state); the hand-in
// is CreatureAI::OnQuestReward, which Player::SendQuestReward calls on the giver's AI for every reward at a creature.
struct npc_bs_blackrock_commander : public AggressorAI
{
    explicit npc_bs_blackrock_commander(Creature* creature) : AggressorAI(creature) { }

    void EnterCombat(Unit* who) override
    {
        if (me->GetEntry() == NPC_GENERAL_THORGIZOG)
            Talk(TALK_THORGIZOG_AGGRO, who ? who->GetGUID() : ObjectGuid::Empty);

        AggressorAI::EnterCombat(who);
    }

    void OnQuestReward(Player* player, Quest const* quest) override
    {
        for (uint32 questId : DeliveryQuests)
            if (quest->GetQuestId() == questId)
            {
                Talk(TALK_COMMANDER_DELIVERY, player->GetGUID());
                return;
            }
    }
};

// ---------------------------------------------------------------------------------------------------------------------------
// The Bogpaddle Bullet: Sharon Boomgetter's rocket from the south-east corner of the Burning Steppes down to Bogpaddle
// (The Bogpaddle Bullet 28569 / 28570 send the player to her; anyone may ride)
// ---------------------------------------------------------------------------------------------------------------------------

enum BogpaddleBullet
{
    NPC_BOGPADDLE_BULLET            = 48324,   // the flying rocket (VehicleId 1364: seat 9198 pilot, 9199 passenger)
    NPC_HIGS_BLASTSCORCH            = 48990,   // the pilot (wiki), seat 0
    NPC_TRADE_BARON_SILVERSNAP      = 45786,   // ender of 28569 / 28570, beside the landing spot (Legion spawn 87813)

    MENU_SHARON_BOOMGETTER          = 12464,
    OPTION_SHARON_RIDE              = 0,       // "Alright!  Let's head down to the Swamp of Sorrows!" (BT 49049, both TDBs)

    SUMMON_PROPERTIES_BULLET        = 161,     // Control 4 = vehicle: Map::SummonCreature makes the rocket the rider's Minion
    BULLET_SUMMON_DURATION          = 600000,  // ms; the ride takes about 70 s

    SPELL_BULLET_ROCKET_TRAIL       = 96840,   // Rocket Trail (cosmetic, ours as on MoP)
    SPELL_BULLET_LOOP_SOUND         = 97203,   // Silver Bullet X-831 Rocket Loop Sound

    SEAT_BULLET_PILOT               = 0,       // 9198: CAN_ENTER_OR_EXIT, passenger not selectable
    SEAT_BULLET_PASSENGER           = 1,       // 9199 (0x585C800B): no CAN_ENTER_OR_EXIT, no control, no cast: one way

    EVENT_BULLET_NO_RIDER           = 1,
    EVENT_BULLET_TAKE_OFF           = 2,
    EVENT_BULLET_CHECK              = 3,
    EVENT_BULLET_NEXT_LEG           = 4,
    EVENT_BULLET_TIMEOUT            = 5,
    EVENT_BULLET_LANDED             = 6,

    POINT_BULLET_LEG                = 1,
};

namespace
{
    // The flight: MoP's route (zone_swamp_of_sorrows_bullet.cpp, db13de2a; all of it ours, no source gives a route, duration or
    // landing). Every point on or east of the ridge crest east of the Redridge valleys, at least 100 yd from the Redridge spawns,
    // 75+ yd above the terrain on the cruise legs, down over the sea off the Shalewind headland and Misty Reed Strand, landing
    // 3.5 yd from Trade Baron Silversnap. Checked on MoP against the 5.4.8 maps; the terrain there is the Cataclysm one, as in
    // 7.3.5. Rate = the speed of the leg that ends at the point, as a multiple of 7 yd/s: about 2240 yd in 67 s.
    struct BulletRoutePoint
    {
        float X, Y, Z;
        float Rate;
    };

    BulletRoutePoint const BulletRoute[] =
    {
        { -8223.00f, -2935.00f, 215.00f, 2.00f },   //  1 straight up from the launch spot
        { -8255.00f, -2970.00f, 300.00f, 3.00f },   //  2 climbing out of Sharon's corner
        { -8320.00f, -3040.00f, 401.00f, 5.55f },   //  3 over the Terror Wing Path
        { -8420.00f, -3150.00f, 402.50f, 5.55f },   //  4 the border peaks
        { -8560.00f, -3290.00f, 402.50f, 5.55f },   //  5 last of the Burning Steppes
        { -8700.00f, -3420.00f, 395.00f, 5.55f },   //  6 Redridge Mountains, the eastern ridge
        { -8775.00f, -3490.00f, 388.00f, 5.55f },   //  7
        { -8850.00f, -3560.00f, 385.00f, 5.55f },   //  8
        { -8925.00f, -3630.00f, 378.00f, 5.55f },   //  9 east of the crest
        { -9000.00f, -3700.00f, 372.00f, 5.55f },   // 10
        { -9130.00f, -3810.00f, 372.00f, 5.55f },   // 11 east flank, above the coast
        { -9250.00f, -3930.00f, 301.50f, 5.55f },   // 12 the shore
        { -9340.00f, -3995.00f, 240.00f, 5.00f },   // 13 over the sea, round the Shalewind headland
        { -9450.00f, -3970.00f, 180.00f, 5.00f },   // 14 The Forbidding Sea
        { -9550.00f, -3928.00f, 120.00f, 5.00f },   // 15 Misty Reed Strand
        { -9640.00f, -3907.00f,  75.00f, 5.00f },   // 16 Misty Reed Strand
        { -9700.00f, -3905.00f,  48.00f, 5.00f },   // 17 the north edge of Bogpaddle
        { -9750.00f, -3905.00f,  38.00f, 2.50f },   // 18 over the street, 9 yd above the nearest roof
        { -9783.74f, -3912.94f,  22.15f, 2.50f },   // 19 = BulletLandingPos
    };

    size_t const BulletRouteSize = sizeof(BulletRoute) / sizeof(BulletRoute[0]);

    // The launch spot 3.7 yd from Sharon (Legion 95711) and the parked rocket (95712), both at MoP's sniffed spots; the landing
    // spot 3.5 yd in front of Silversnap (Legion 87813, at the sniffed spot), facing him
    Position const BulletLaunchPos      = { -8223.00f, -2935.00f, 152.40f, 3.97f };
    Position const BulletLandingPos     = { -9783.74f, -3912.94f, 22.15f, 4.43f };

    // Logout set-downs (player_bs_bogpaddle_bullet): written on the rider's map thread, read on the world thread
    std::mutex BulletSetDownLock;
    std::unordered_set<ObjectGuid> BulletSetDowns;

    float DistToBulletSegment(Position const& p, Position const& a, Position const& b)
    {
        float const dx = b.GetPositionX() - a.GetPositionX(), dy = b.GetPositionY() - a.GetPositionY(), dz = b.GetPositionZ() - a.GetPositionZ();
        float const len2 = dx * dx + dy * dy + dz * dz;
        float t = 0.0f;
        if (len2 > 0.0f)
            t = std::max(0.0f, std::min(1.0f, ((p.GetPositionX() - a.GetPositionX()) * dx + (p.GetPositionY() - a.GetPositionY()) * dy
                + (p.GetPositionZ() - a.GetPositionZ()) * dz) / len2));
        Position const q(a.GetPositionX() + dx * t, a.GetPositionY() + dy * t, a.GetPositionZ() + dz * t);
        return p.GetExactDist(&q);
    }

    // Within this distance (3D) of the flight path, launch spot to landing spot (defined below)
    bool IsNearBulletPath(Position const& pos, float range);

    // A saved position near the rocket's air (player_bs_bogpaddle_bullet's crash fallback, with its ground test): see the class
    // comment
    bool IsInBulletAir(Player const* player)
    {
        if (player->HasAuraType(SPELL_AURA_MOUNTED) || player->HasAuraType(SPELL_AURA_FLY)
            || player->HasAuraType(SPELL_AURA_MOD_INCREASE_MOUNTED_FLIGHT_SPEED))
            return false;

        Position const pos = player->GetPosition();
        // Cheap box first: the route lies inside x -9790 .. -8215, y -4000 .. -2930
        if (pos.GetPositionX() < -9830.0f || pos.GetPositionX() > -8175.0f || pos.GetPositionY() < -4040.0f || pos.GetPositionY() > -2890.0f)
            return false;
        if (pos.GetExactDist(&BulletLaunchPos) < 45.0f)
            return false;
        if (pos.GetPositionX() < -9600.0f && pos.GetPositionZ() < 35.0f)
            return false;
        return IsNearBulletPath(pos, 40.0f);
    }

    // Within this distance (3D) of the flight path, launch spot to landing spot
    bool IsNearBulletPath(Position const& pos, float range)
    {
        Position prev = BulletLaunchPos;
        for (BulletRoutePoint const& point : BulletRoute)
        {
            Position const next(point.X, point.Y, point.Z);
            if (DistToBulletSegment(pos, prev, next) <= range)
                return true;
            prev = next;
        }
        return false;
    }

    // A rider who left the rocket early is set down only while he is still where the rocket took him: on map 0, not being
    // teleported (a GM teleport or an accepted summon exits the vehicle first) and within 60 yd of the flight path (MoP's rule)
    bool ShouldSetDownAtBogpaddle(Player* player)
    {
        return player->IsInWorld() && player->IsAlive() && player->GetMapId() == 0 && !player->IsBeingTeleported()
            && !player->GetSession()->PlayerLogout() && IsNearBulletPath(player->GetPosition(), 60.0f);
    }

    // Puts a player who is no longer on the rocket but still in the air down at the landing spot: gravity held while the exit
    // spline plays, the teleport 300 ms later, gravity given back twice (the Hillsbrad camera helpers: a teleport in the tick of
    // the exit leaves the client stuck). The ride is one way, so the set-down is where it would have ended.
    void SetDownAtBogpaddle(Player* player)
    {
        HoldInAir(player);
        player->AddDelayedEvent(300, [player]() -> void
        {
            if (!player->IsInWorld() || player->GetVehicle())
                return;

            player->RemoveAurasDueToSpell(VEHICLE_SPELL_PARACHUTE);
            if (ShouldSetDownAtBogpaddle(player))
            {
                player->SetFallInformation(0, BulletLandingPos.GetPositionZ());
                player->NearTeleportTo(BulletLandingPos);
            }
            ScheduleGravityRestore(player);
        });
    }

    // The client's own red error line, in the client's language (SMSG_DISPLAY_GAME_ERROR)
    void SendBulletRefusal(Player* player, UIErrors error)
    {
        WorldPackets::Misc::DisplayGameError display;
        display.Error = error;
        player->SendDirectMessage(display.Write());
    }

    // Summons the rocket for this player at the launch spot and seats him behind the pilot. Refused while dead; refused and told
    // (the client's localized error line) in combat (ERR_NOT_IN_COMBAT "You can't do that while in combat"), on a taxi or already
    // on a vehicle (ERR_CANT_DO_THAT_RIGHT_NOW "You can't do that right now"). The player goes into seat 1 first, then the pilot into seat 0 (MoP's Badlands
    // lesson; Legion's Aura::CanStackWith for two ride auras on one vehicle also asks for a free usable seat, and seat 1 is not
    // usable). Seating is asynchronous in Legion (VehicleJoinEvent on the next update): the rocket's AI waits for
    // PassengerBoarded and gives up after 2 s.
    void StartBulletRide(Player* player)
    {
        if (!player || !player->IsInWorld() || !player->IsAlive() || player->GetMapId() != 0)
            return;

        if (player->isInCombat())
        {
            SendBulletRefusal(player, UIErrors::ERR_NOT_IN_COMBAT);
            return;
        }
        if (player->GetVehicle() || player->isInFlight())
        {
            SendBulletRefusal(player, UIErrors::ERR_CANT_DO_THAT_RIGHT_NOW);
            return;
        }

        Position pos = player->GetPosition();
        if (player->GetExactDist(&BulletLaunchPos) < 30.0f)
            pos = BulletLaunchPos;

        SummonPropertiesEntry const* properties = sSummonPropertiesStore.LookupEntry(SUMMON_PROPERTIES_BULLET);
        TempSummon* rocket = player->GetMap()->SummonCreature(NPC_BOGPADDLE_BULLET, pos, properties, BULLET_SUMMON_DURATION, player);
        if (!rocket || !rocket->GetVehicleKit())
        {
            TC_LOG_ERROR("scripts", "zone_burning_steppes_vigil: could not summon the Bogpaddle Bullet for %s", player->GetName());
            if (rocket)
                rocket->DespawnOrUnsummon();
            SendBulletRefusal(player, UIErrors::ERR_CANT_DO_THAT_RIGHT_NOW);
            return;
        }

        // The ride is cast triggered (Spell::CheckCast refuses an untriggered ride while mounted): off the mount and out of a
        // form first, as the Searing Gorge machine does; VehicleJoinEvent puts the pet away until he gets off
        player->RemoveAurasByType(SPELL_AURA_MOUNTED);
        player->RemoveAurasByType(SPELL_AURA_MOD_SHAPESHIFT);
        player->CastCustomSpell(VEHICLE_SPELL_RIDE_HARDCODED, SPELLVALUE_BASE_POINT0, SEAT_BULLET_PASSENGER + 1, rocket, true);

        // The pilot: summoned by the rocket and marked as its accessory (as Vehicle::InstallAccessory does), so he goes when he
        // leaves it; seated by the ride spell directly (no spellclick row, whose user_type would ask about his faction)
        if (TempSummon* pilot = rocket->GetMap()->SummonCreature(NPC_HIGS_BLASTSCORCH, *rocket, nullptr, 0, rocket))
        {
            pilot->SetTempSummonType(TEMPSUMMON_MANUAL_DESPAWN);
            pilot->AddUnitTypeMask(UNIT_MASK_ACCESSORY);
            pilot->SetReactState(REACT_PASSIVE);
            // Map::SummonCreature copied the rocket's phase ids (= the rider's, e.g. 1001 from Legion's 46/2 for Done Nothing Wrong
            // holders). The pilot is not owned by a player, so creature phasing rules apply to him: once the rider leaves zone 46 and
            // loses 1001, the pilot would vanish for him. Without phase ids he counts as unphased (WorldObject::InSamePhaseId) and is
            // seen by every player sharing a mask bit; he keeps the rocket's mask (the rider's, always with 0x1).
            pilot->SetPhaseId(std::set<uint32>(), true);
            pilot->SetPhasesInheritedFromPlayer(false);
            pilot->UpdateObjectVisibility();
            pilot->CastCustomSpell(VEHICLE_SPELL_RIDE_HARDCODED, SPELLVALUE_BASE_POINT0, SEAT_BULLET_PILOT + 1, rocket, true);
        }
        else
            TC_LOG_ERROR("scripts", "zone_burning_steppes_vigil: could not summon Higs Blastscorch for the Bogpaddle Bullet of %s", player->GetName());
    }
}

// 48948 - Sharon Boomgetter (Burning Steppes, the south-east corner; menu 12464)
// What the player sees (sourced: npc_text 17532 "Need a ride, sugar? Hop on. We're headed down to Bogpaddle, and it's a one way
// trip."; option BT 49049 in both TDBs; the quest texts of 28569 / 28570 "Speak with Sharon Boomgetter ... to ride the Bogpaddle
// Bullet"): he picks "Alright! Let's head down to the Swamp of Sorrows!", the menu closes and he is seated on a rocket behind a
// goblin pilot. No quest gate (no condition in either TDB). Legion calls the AI's sGossipSelect before it checks the menu: the
// option is checked against the menu the player really has open.
struct npc_bs_sharon_boomgetter : public ScriptedAI
{
    explicit npc_bs_sharon_boomgetter(Creature* creature) : ScriptedAI(creature) { }

    void sGossipSelect(Player* player, uint32 menuId, uint32 gossipListId) override
    {
        if (menuId != MENU_SHARON_BOOMGETTER || gossipListId != OPTION_SHARON_RIDE)
            return;

        GossipMenu const& menu = player->PlayerTalkClass->GetGossipMenu();
        if (menu.GetMenuId() != MENU_SHARON_BOOMGETTER || !menu.GetItem(OPTION_SHARON_RIDE))
            return;

        player->PlayerTalkClass->SendCloseGossip();
        StartBulletRide(player);
    }
};

/*######
## 48324 The Bogpaddle Bullet (the flying rocket, summoned by StartBulletRide)
##
## What the player sees (sourced: Wowhead screenshots of 48324 / 28569: a blue-suited goblin pilot in front, the player behind;
## Sharon's "one way trip"; the pilot's name from the wiki): the rocket appears beside the one parked at Sharon's rig with him
## behind the pilot; he cannot get off; after 2 s it lifts off, flies over the mountains east of Redridge and out over the sea, and
## sets him down in Bogpaddle in front of Trade Baron Silversnap. Nothing credits: 28569 / 28570 are complete on accept.
## Ours: the route and speeds, the landing and the turn to Silversnap, the trail and sound auras, the early ends (a rider who
## leaves the rocket in the air for any reason but logout is set down at the landing spot; one who logs out in flight logs in
## there: player_bs_bogpaddle_bullet).
##
## Legion's code paths (each read in this tree):
## - Map::SummonCreature with SummonProperties 161 (Control 4, vehicle) makes a Minion owned by the player; it takes his phase
##   mask and phase ids (Map.cpp ~4310), so everyone who sees him sees it and the pilot.
## - Unit::_ExitVehicle despawns a minion vehicle 200 ms after its owner gets off, whatever the reason, and asks this AI's
##   CalcExitVehiclePos for the exit spot; an accessory passenger is unsummoned 2 s after it leaves.
## - Seat 9199 has no CAN_ENTER_OR_EXIT (7.3.5 VehicleSeat): the rider cannot leave by himself; nothing is on an action bar.
## - Creature::UpdateMovementFlags turns gravity back on for a creature without a Flight row: 48324 gets one
##   (creature_template_movement) and KeepAloft.
## - Flying uncompressed splines (MoveSmoothFlyPath) are not packed as offsets, so a long leg is drawn where it is; one spline per
##   run of points with the same rate, the speed set before each (MOVE_FLIGHT).
## - CreatureAI has no Unsummoned hook: the 600 s running out uninstalls the vehicle, which takes the rider off (PassengerBoarded
##   false), and that path sets him down.
######*/
struct npc_bs_bogpaddle_bullet : public VehicleAI
{
    explicit npc_bs_bogpaddle_bullet(Creature* creature) : VehicleAI(creature) { }

    void IsSummonedBy(Unit* summoner) override
    {
        Player* player = summoner ? summoner->ToPlayer() : nullptr;
        if (!player)
        {
            me->DespawnOrUnsummon();
            return;
        }

        _playerGUID = player->GetGUID();
        me->SetReactState(REACT_PASSIVE);
        KeepAloft(me);
        me->setActive(true);   // 2 000 yd across several grids: keep them loaded around the rocket

        _events.ScheduleEvent(EVENT_BULLET_NO_RIDER, 2000);
    }

    void PassengerBoarded(Unit* passenger, int8 /*seatId*/, bool apply) override
    {
        if (!passenger || passenger->GetGUID() != _playerGUID)
            return;

        Player* rider = passenger->ToPlayer();
        if (!rider)
            return;

        if (apply)
        {
            if (!_boarded && !_done)
            {
                _boarded = true;
                _events.CancelEvent(EVENT_BULLET_NO_RIDER);
                _events.ScheduleEvent(EVENT_BULLET_TAKE_OFF, 2000);
                _events.ScheduleEvent(EVENT_BULLET_CHECK, 1000);
            }
            return;
        }

        // Off the rocket. Unit::_ExitVehicle does not reset the fall information: start it at the ground he is put on
        rider->SetFallInformation(0, _arrived ? BulletLandingPos.GetPositionZ() : rider->GetPositionZ());
        rider->RemoveAurasDueToSpell(VEHICLE_SPELL_PARACHUTE);

        // End is taking him off (landing, timeout): nothing more to do
        if (_done)
            return;

        // Left early (the summon ran out, a teleport, logout, death): End sets him down unless he is logging out
        End(true);
    }

    // Unit::_ExitVehicle asks here for every exit: at the landing the rider steps off onto the street facing Silversnap; in the
    // air he stays where the rocket is and SetDownAtBogpaddle takes him down
    void CalcExitVehiclePos(Position& pos) override
    {
        if (!_arrived)
            return;

        pos.Relocate(BulletLandingPos);
        if (Creature* silversnap = me->FindNearestCreature(NPC_TRADE_BARON_SILVERSNAP, 15.0f))
            pos.SetOrientation(pos.GetAngle(silversnap));
    }

    // The rider never charms it (seat 9199 has no control), but CreatureAI's would swap this AI out
    void OnCharmed(bool /*apply*/) override { }

    void JustDied(Unit* /*killer*/) override
    {
        End();
    }

    void MovementInform(uint32 type, uint32 id) override
    {
        if (type != EFFECT_MOTION_TYPE || id != POINT_BULLET_LEG || _done)
            return;

        // Not inside MovementInform (the motion master is finalizing the spline): the next leg runs from UpdateAI
        _events.ScheduleEvent(EVENT_BULLET_NEXT_LEG, 1);
    }

    void AttackStart(Unit* /*who*/) override { }
    void MoveInLineOfSight(Unit* /*who*/) override { }
    void EnterEvadeMode() override { }

    void UpdateAI(uint32 diff) override
    {
        VehicleAI::UpdateAI(diff);

        if (_done)
            return;

        _events.Update(diff);
        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_BULLET_NO_RIDER:
                    TC_LOG_ERROR("scripts", "npc_bs_bogpaddle_bullet: the rider %s did not board; the rocket goes", _playerGUID.ToString().c_str());
                    if (Player* player = GetRider())
                        if (player->IsInWorld())
                            SendBulletRefusal(player, UIErrors::ERR_CANT_DO_THAT_RIGHT_NOW);
                    End();
                    return;
                case EVENT_BULLET_TAKE_OFF:
                    TakeOff();
                    break;
                case EVENT_BULLET_NEXT_LEG:
                    NextLeg();
                    break;
                case EVENT_BULLET_CHECK:
                {
                    Player* player = GetRider();
                    if (!player || !player->IsInWorld() || !player->IsAlive() || player->GetVehicleBase() != me)
                    {
                        End();
                        return;
                    }
                    _events.ScheduleEvent(EVENT_BULLET_CHECK, 1000);
                    break;
                }
                case EVENT_BULLET_TIMEOUT:
                    TC_LOG_ERROR("scripts", "npc_bs_bogpaddle_bullet: the ride of %s did not reach Bogpaddle in time", _playerGUID.ToString().c_str());
                    End();
                    return;
                case EVENT_BULLET_LANDED:
                    End();
                    return;
                default:
                    break;
            }

            if (_done)
                return;
        }
    }

    // A rider on the rocket before the landing: from boarding, including the 2 s on the pad (a logout there also logs in at
    // Bogpaddle, as if the one-way ride had happened), until the landing (player_bs_bogpaddle_bullet)
    bool IsCarryingInTheAir() const { return _boarded && !_arrived && !_done; }

private:
    Player* GetRider() const
    {
        return ObjectAccessor::GetPlayer(*me, _playerGUID);
    }

    void TakeOff()
    {
        DoCast(me, SPELL_BULLET_ROCKET_TRAIL, true);
        DoCast(me, SPELL_BULLET_LOOP_SOUND, true);

        // Failsafe: should a leg never report its end, the ride ends 30 s after it should have arrived
        float seconds = 0.0f;
        Position prev = me->GetPosition();
        for (BulletRoutePoint const& point : BulletRoute)
        {
            Position const next(point.X, point.Y, point.Z);
            seconds += prev.GetExactDist(&next) / (point.Rate * 7.0f);
            prev = next;
        }
        _events.ScheduleEvent(EVENT_BULLET_TIMEOUT, uint32(seconds * IN_MILLISECONDS) + 30 * IN_MILLISECONDS);

        _next = 0;
        NextLeg();
    }

    // One spline per run of route points with the same rate (the spline's first point is the rocket's own position)
    void NextLeg()
    {
        if (_next >= BulletRouteSize)
        {
            Land();
            return;
        }

        float const rate = BulletRoute[_next].Rate;
        std::vector<G3D::Vector3> path;
        path.emplace_back(me->GetPositionX(), me->GetPositionY(), me->GetPositionZ());
        while (_next < BulletRouteSize && BulletRoute[_next].Rate == rate)
        {
            path.emplace_back(BulletRoute[_next].X, BulletRoute[_next].Y, BulletRoute[_next].Z);
            ++_next;
        }

        KeepAloft(me);
        me->SetSpeed(MOVE_FLIGHT, rate);
        me->SetSpeed(MOVE_RUN, rate);
        me->GetMotionMaster()->Clear();
        me->GetMotionMaster()->MoveSmoothFlyPath(POINT_BULLET_LEG, path.data(), path.size());
    }

    // Landed: turn to Trade Baron Silversnap (the passenger turns with the rocket), the rider steps off 1.5 s later
    void Land()
    {
        _arrived = true;
        me->StopMoving();
        if (Creature* silversnap = me->FindNearestCreature(NPC_TRADE_BARON_SILVERSNAP, 15.0f))
            me->SetFacingTo(me->GetAngle(silversnap));
        _events.ScheduleEvent(EVENT_BULLET_LANDED, 1500);
    }

    // Every end: the rider off (landed: onto the street; early: set down at the landing spot unless he is logging out), the pilot
    // and the rocket gone. Taking the rider off calls PassengerBoarded(false), which comes back with riderLeaving.
    void End(bool riderLeaving = false)
    {
        if (_done)
            return;

        _done = true;
        _events.Reset();

        if (Player* player = GetRider())
        {
            bool const riding = player->GetVehicleBase() == me;
            if (!_arrived && (riding || riderLeaving) && ShouldSetDownAtBogpaddle(player))
            {
                TC_LOG_DEBUG("scripts", "npc_bs_bogpaddle_bullet: the ride of %s ended early at %.1f %.1f %.1f, setting down at Bogpaddle",
                    player->GetName(), player->GetPositionX(), player->GetPositionY(), player->GetPositionZ());
                SetDownAtBogpaddle(player);
            }

            if (!riderLeaving && riding)
                player->ExitVehicle();
        }

        if (Vehicle* kit = me->GetVehicleKit())
            if (Unit* pilot = kit->GetPassenger(SEAT_BULLET_PILOT))
                if (pilot->isSummon())
                    pilot->ToTempSummon()->UnSummon();

        me->DespawnOrUnsummon(500);
    }

    EventMap _events;
    ObjectGuid _playerGUID;
    size_t _next = 0;
    bool _boarded = false;
    bool _arrived = false;
    bool _done = false;
};

// A rider who logs out on the rocket is saved where it was, high in the air (WorldSession::LogoutPlayer saves him before
// PlayerScript::OnLogout and before he is taken off the vehicle), and would fall to his death at the next login. Ours (MoP did
// the same with a route test): he logs in at the landing spot in Bogpaddle, as if the ride had ended there. Decided at logout on
// the map thread, where the vehicle is known; applied with Relocate in OnLoadFromDB, before the client is told where he is
// (world thread: only the player and this set are touched).
// A ride cut by a server shutdown or crash leaves no record: as MoP's fallback (D-E2), a player who is not recorded is set down
// at the landing spot too when he logs in where only the rocket could have left him: IsInBulletAir (map 0, no mount, flight or
// mounted-flight aura, within 40 yd of the route, more than 45 yd from the launch spot, above z 35 in Bogpaddle) AND more than
// 15 yd above the ground or water under him (vmaps counted, so a roof, a bridge or the hillside by Sharon's rig is ground; no
// ground within the height search counts as high). Threads: OnLogin is called from HandlePlayerLoginOpcode
// (CharacterHandler.cpp:1128), and CMSG_PLAYER_LOGIN is PROCESS_THREADUNSAFE (Opcodes.cpp:698), so it runs on the world thread
// (World::UpdateSessions) while the player's map may already be updating him. OnLogin therefore only queues the check on the
// player (Unit::AddDelayedEvent -> FunctionProcessor::AddFunction, whose queue is locked for adds from other threads,
// FunctionProcessor.cpp:64-68); Map::Update -> Player::Update (Map.cpp:1140, Player.cpp:1462) -> Unit::Update -> m_Functions.Update
// (Unit.cpp:448) runs it on the map thread, where the height query (Map::GetWaterOrGroundLevel, which may create the grid's
// terrain data) and the set-down are safe. He is held in the air and moved (the Hillsbrad set-down: gravity off, NearTeleportTo,
// gravity back twice), with his fall restarted at the landing spot.
class player_bs_bogpaddle_bullet : public PlayerScript
{
public:
    player_bs_bogpaddle_bullet() : PlayerScript("player_bs_bogpaddle_bullet") { }

    void OnLogout(Player* player) override
    {
        Unit* base = player->GetVehicleBase();
        Creature* rocket = base ? base->ToCreature() : nullptr;
        if (!rocket || rocket->GetEntry() != NPC_BOGPADDLE_BULLET || !rocket->IsAIEnabled)
            return;

        npc_bs_bogpaddle_bullet const* ai = dynamic_cast<npc_bs_bogpaddle_bullet const*>(rocket->AI());
        if (!ai || !ai->IsCarryingInTheAir())
            return;

        TC_LOG_DEBUG("scripts", "player_bs_bogpaddle_bullet: %s logged out on the Bogpaddle Bullet", player->GetName());

        std::lock_guard<std::mutex> guard(BulletSetDownLock);
        BulletSetDowns.insert(player->GetGUID());
    }

    void OnLoadFromDB(Player* player) override
    {
        bool recorded;
        {
            std::lock_guard<std::mutex> guard(BulletSetDownLock);
            recorded = BulletSetDowns.erase(player->GetGUID()) != 0;
        }

        if (!player->IsAlive() || player->GetMapId() != 0)
            return;

        if (!recorded)
            return;

        TC_LOG_DEBUG("scripts", "player_bs_bogpaddle_bullet: %s logged out on the rocket at %.1f %.1f %.1f, setting them down in Bogpaddle",
            player->GetName(), player->GetPositionX(), player->GetPositionY(), player->GetPositionZ());
        player->Relocate(BulletLandingPos.GetPositionX(), BulletLandingPos.GetPositionY(), BulletLandingPos.GetPositionZ(), BulletLandingPos.GetOrientation());
        player->SetFallInformation(0, BulletLandingPos.GetPositionZ());
        // LoadFromDB stored the recall position at the saved spot
        player->SaveRecallPosition();
    }

    // The crash fallback (no record). World thread here: only queue the check onto the player's map thread
    void OnLogin(Player* player) override
    {
        if (player->GetMapId() != 0)
            return;

        // The next Player::Update: before the client, still loading, can have moved or fallen
        player->AddDelayedEvent(1, [player]() -> void
        {
            // Map thread (Player::Update)
            if (!player->IsInWorld() || !player->IsAlive() || player->GetMapId() != 0 || player->GetVehicle() || player->isInFlight()
                || player->IsBeingTeleported() || !IsInBulletAir(player))
                return;

            float const below = player->GetMap()->GetWaterOrGroundLevel(player->GetPhases(), player->GetPositionX(), player->GetPositionY(),
                player->GetPositionZ());
            if (player->GetPositionZ() <= below + 15.0f)
                return;

            TC_LOG_DEBUG("scripts", "player_bs_bogpaddle_bullet: %s logged in on the Bogpaddle Bullet's route at %.1f %.1f %.1f (ground %.1f), setting them down in Bogpaddle",
                player->GetName(), player->GetPositionX(), player->GetPositionY(), player->GetPositionZ(), below);
            HoldInAir(player);
            player->SetFallInformation(0, BulletLandingPos.GetPositionZ());
            player->NearTeleportTo(BulletLandingPos);
            ScheduleGravityRestore(player);
        });
    }
};

void AddSC_burning_steppes_vigil()
{
    new player_bs_vigil_crest_radio();
    RegisterCreatureAI(npc_bs_blackrock_commander);
    RegisterCreatureAI(npc_bs_sharon_boomgetter);
    RegisterCreatureAI(npc_bs_bogpaddle_bullet);
    new player_bs_bogpaddle_bullet();
}
