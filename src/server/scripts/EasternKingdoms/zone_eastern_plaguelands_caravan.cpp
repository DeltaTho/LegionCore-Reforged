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

// Eastern Plaguelands: Fiona's Caravan: the rides, the followers, the caravan buffs, Beezil.
//
// Ported from MoP 5.4.8 zone_eastern_plaguelands_caravan.cpp (main, the state the user tested) with
// Legion's vehicle tree, summon and aura rules (internal notes A-caravan.md, events E-1 to E-5).
// Who stands where in which quest state is data (sql 2026_11_21_00, invisibility + spell_area); this file drives what moves.

#include "ScriptMgr.h"
#include "ScriptedCreature.h"
#include "ObjectAccessor.h"
#include "Player.h"
#include "Group.h"
#include "SpellScript.h"
#include "SpellAuras.h"
#include "SpellAuraEffects.h"
#include "SmartScriptMgr.h"
#include "TemporarySummon.h"
#include "Vehicle.h"
#include "MotionMaster.h"
#include "zone_hillsbrad_scene.h"   // TalkToPlayer: a line to one player only (Legion's creature_text has no personal range)
#include <iterator>

// ---------------------------------------------------------------------------------------------------------------------------
// The rides
// ---------------------------------------------------------------------------------------------------------------------------

enum CaravanRide
{
    NPC_CARAVAN_GOSSIP_WAGON        = 45400,   // the parked wagon at every stop; also the rides' kill credit

    NPC_RIDE_1_HARNESS              = 45436,   // Legion's sniffed tree: 45436 -> wagon 45437 -> 46173, 46178, 45941
    NPC_RIDE_1_WAGON                = 45437,
    NPC_RIDE_2_HARNESS              = 45542,   // 45542 -> wagon 45547 (Vehicle 491) -> 46192, 46194, 46193, 46191 on top
    NPC_RIDE_2_WAGON                = 45547,
    NPC_RIDE_3_HARNESS              = 45782,   // 45782 -> wagon 45783 -> 46201, 46200, 46199
    NPC_RIDE_3_WAGON                = 45783,

    NPC_RIDE_1_GIDWIN               = 46173,
    NPC_RIDE_1_TARENAR              = 46178,
    NPC_RIDE_1_FIONA                = 45941,
    NPC_RIDE_2_GIDWIN               = 46191,
    NPC_RIDE_2_FIONA                = 46192,
    NPC_RIDE_2_TARENAR              = 46193,
    NPC_RIDE_2_ARGUS                = 46194,
    NPC_RIDE_3_TARENAR              = 46199,
    NPC_RIDE_3_ARGUS                = 46200,
    NPC_RIDE_3_FIONA                = 46201,

    QUEST_ONWARD                    = 27373,
    QUEST_TREK_CONTINUES            = 27448,
    QUEST_NOBODY_TO_BLAME           = 27489,

    SPELL_SUMMON_CARAVAN_1          = 84897,   // DEST_DB (spell_target_position), SummonProperties 492: personal
    SPELL_SUMMON_CARAVAN_2          = 85066,
    SPELL_SUMMON_CARAVAN_3          = 85393,
    SPELL_FIONAS_LEFT_HAND_ROPE     = 85610,   // nearby entry: conditions name the horse
    SPELL_FIONAS_RIGHT_HAND_ROPE    = 85611,

    // The stops' detections (sql 2026_11_21_00): taken from the rider while he rides
    SPELL_DETECT_STOP               = 49416,   // every stop (type 7)
    SPELL_SEE_QUEST_INVIS_4         = 85311,   // Gidwin at the river camp (type 12)
    SPELL_SEE_QUEST_INVIS_5         = 85339,   // Tarenar at the river camp (type 13)
    SPELL_DETECT_TYPE_9             = 60922,   // Tarenar at Eastwall (type 9)

    MENU_CARAVAN_WAGON              = 12035,

    HARNESS_SEAT_WAGON              = 0,       // Legion's vehicle_template_accessory of 45436 (45542 / 45782 laid out as it)
    HARNESS_SEAT_RIGHT_HORSE        = 1,
    HARNESS_SEAT_LEFT_HORSE         = 2,

    POINT_RIDE_STEP                 = 1,

    EVENT_RIDE_BOARD                = 1,
    EVENT_RIDE_SEATED,
    EVENT_RIDE_START,
    EVENT_RIDE_LINE,
    EVENT_RIDE_LAUGH,
    EVENT_RIDE_FINISH,
    EVENT_RIDE_CHECK,
    EVENT_RIDE_TIMEOUT,
    EVENT_RIDE_PRIVATE,
};

struct CaravanRideLine
{
    uint32 Delay;       // ms after the previous line (the first: after the rider is seated)
    uint32 Speaker;     // entry of the wagon passenger
    uint8 Group;        // creature_text group
    bool FionaLaughs;   // Fiona laughs after this line (wiki, ride 1)
};

// Ride 1 and 2: the order and timing of MoP's former SmartAI lists 4543600 / 4554200 (checked against the wiki's lists of
// 27373 and 27448); ride 3: the wiki list of 27489 (broadcast_text 46296-46317), at the same 6 s. Ride 1 is spoken by
// Legion's sniffed passengers 46173 / 46178 / 45941 with MoP's 46191 / 46193 / 46192 groups.
CaravanRideLine const Ride1Lines[] =
{
    {  4000, NPC_RIDE_1_TARENAR, 0, false }, {  4000, NPC_RIDE_1_GIDWIN, 0, false },
    {  6000, NPC_RIDE_1_TARENAR, 1, false }, {  6000, NPC_RIDE_1_GIDWIN, 1, false },
    {  6000, NPC_RIDE_1_TARENAR, 2, false }, {  6000, NPC_RIDE_1_GIDWIN, 2, false },
    {  6000, NPC_RIDE_1_TARENAR, 3, false }, {  6000, NPC_RIDE_1_GIDWIN, 3, false },
    {  6000, NPC_RIDE_1_TARENAR, 4, true  },                                            // "You just told me!" - Fiona laughs
    {  6000, NPC_RIDE_1_TARENAR, 5, false }, {  6000, NPC_RIDE_1_TARENAR, 6, false },
    {  6000, NPC_RIDE_1_TARENAR, 7, false }, {  6000, NPC_RIDE_1_TARENAR, 8, false },
    {  6000, NPC_RIDE_1_GIDWIN, 4, false },  {  6000, NPC_RIDE_1_TARENAR, 9, false },
    {  6000, NPC_RIDE_1_GIDWIN, 5, false },  {  6000, NPC_RIDE_1_TARENAR, 10, false },
    {  6000, NPC_RIDE_1_GIDWIN, 6, true  },                                             // "The Paladin Pals" - Fiona laughs
    {  6000, NPC_RIDE_1_FIONA, 0, false },   {  6000, NPC_RIDE_1_GIDWIN, 7, false },
    {  6000, NPC_RIDE_1_FIONA, 1, false },   {  6000, NPC_RIDE_1_GIDWIN, 8, false },
    {  6000, NPC_RIDE_1_FIONA, 2, false },   {  6000, NPC_RIDE_1_GIDWIN, 9, false },
    {  6000, NPC_RIDE_1_TARENAR, 11, false }, {  6000, NPC_RIDE_1_TARENAR, 12, false },
    {  6000, NPC_RIDE_1_FIONA, 3, false },                                              // "Here we are!"
};

CaravanRideLine const Ride2Lines[] =
{
    {  6000, NPC_RIDE_2_GIDWIN, 10, false }, {  6000, NPC_RIDE_2_GIDWIN, 11, false },
    {  6000, NPC_RIDE_2_FIONA, 4, false },   {     0, NPC_RIDE_2_TARENAR, 13, false },
    {  6000, NPC_RIDE_2_GIDWIN, 12, false }, {  6000, NPC_RIDE_2_FIONA, 5, false },
    {  6000, NPC_RIDE_2_TARENAR, 14, false }, {  6000, NPC_RIDE_2_GIDWIN, 13, false },
    {  6000, NPC_RIDE_2_TARENAR, 15, false }, {  6000, NPC_RIDE_2_ARGUS, 0, false },
    {  6000, NPC_RIDE_2_FIONA, 6, false },   {  6000, NPC_RIDE_2_ARGUS, 1, false },
    {  6000, NPC_RIDE_2_GIDWIN, 14, false }, {  6000, NPC_RIDE_2_ARGUS, 2, false },
    {  6000, NPC_RIDE_2_ARGUS, 3, false },   {  6000, NPC_RIDE_2_TARENAR, 16, false },
    {  6000, NPC_RIDE_2_ARGUS, 4, false },   {  6000, NPC_RIDE_2_ARGUS, 5, false },
    {  6000, NPC_RIDE_2_GIDWIN, 15, false }, {  6000, NPC_RIDE_2_GIDWIN, 16, false },
    {  6000, NPC_RIDE_2_ARGUS, 6, false },   {  6000, NPC_RIDE_2_TARENAR, 17, false },
    {  6000, NPC_RIDE_2_ARGUS, 7, false },   {  6000, NPC_RIDE_2_FIONA, 7, false },
    {  6000, NPC_RIDE_2_GIDWIN, 17, false }, {  6000, NPC_RIDE_2_ARGUS, 8, false },
    {  6000, NPC_RIDE_2_GIDWIN, 18, false },                                            // "Walking, eh...?"
};

CaravanRideLine const Ride3Lines[] =
{
    {  4000, NPC_RIDE_3_TARENAR, 0, false }, {  6000, NPC_RIDE_3_FIONA, 0, false },
    {  6000, NPC_RIDE_3_ARGUS, 0, false },   {  6000, NPC_RIDE_3_TARENAR, 1, false },
    {  6000, NPC_RIDE_3_TARENAR, 2, false }, {  6000, NPC_RIDE_3_ARGUS, 1, false },
    {  6000, NPC_RIDE_3_ARGUS, 2, false },   {  6000, NPC_RIDE_3_ARGUS, 3, false },
    {  6000, NPC_RIDE_3_FIONA, 1, false },   {  6000, NPC_RIDE_3_FIONA, 2, false },
    {  6000, NPC_RIDE_3_ARGUS, 4, false },   {  6000, NPC_RIDE_3_ARGUS, 5, false },
    {  6000, NPC_RIDE_3_TARENAR, 3, false }, {  6000, NPC_RIDE_3_FIONA, 3, false },
    {  6000, NPC_RIDE_3_TARENAR, 4, false }, {  6000, NPC_RIDE_3_FIONA, 4, false },
    {  6000, NPC_RIDE_3_FIONA, 5, false },   {  6000, NPC_RIDE_3_ARGUS, 6, false },
    {  6000, NPC_RIDE_3_TARENAR, 5, false }, {  6000, NPC_RIDE_3_ARGUS, 7, false },
    {  6000, NPC_RIDE_3_TARENAR, 6, false }, {  6000, NPC_RIDE_3_ARGUS, 8, false },
};

struct CaravanRideInfo
{
    uint32 GossipOption;            // menu 12035
    uint32 Quest;
    uint32 SummonSpell;
    uint32 Harness;
    uint32 Wagon;
    uint32 Fiona;                   // the driver
    int8 RiderSeat;                 // the rider's seat on the wagon (any free one if he cannot have it)
    std::vector<uint32> Hide;       // detections taken from the rider while he rides
    CaravanRideLine const* Lines;
    size_t LineCount;
};

// The rider's seats (ours): ride 1's Vehicle 959 keeps seats 1-3 for Legion's sniffed passengers (Fiona 45941 on 3); the rider
// takes the bench seat 4 (seat 0 has no CAN_ENTER_OR_EXIT flag in 7.3.5: he could not jump off there); ride 2's Vehicle 491 has Fiona, Argus and Tarenar on seats 0-2 and Gidwin on the top seat 4; ride 3's
// Vehicle 959 has Fiona, Argus and Tarenar on seats 0-2 (MoP's rider seat 3).
CaravanRideInfo const CaravanRides[] =
{
    { 0, QUEST_ONWARD,          SPELL_SUMMON_CARAVAN_1, NPC_RIDE_1_HARNESS, NPC_RIDE_1_WAGON, NPC_RIDE_1_FIONA, 4,
        { SPELL_DETECT_STOP, SPELL_SEE_QUEST_INVIS_4, SPELL_SEE_QUEST_INVIS_5 }, Ride1Lines, std::size(Ride1Lines) },
    { 1, QUEST_TREK_CONTINUES,  SPELL_SUMMON_CARAVAN_2, NPC_RIDE_2_HARNESS, NPC_RIDE_2_WAGON, NPC_RIDE_2_FIONA, 3,
        { SPELL_DETECT_STOP }, Ride2Lines, std::size(Ride2Lines) },
    { 2, QUEST_NOBODY_TO_BLAME, SPELL_SUMMON_CARAVAN_3, NPC_RIDE_3_HARNESS, NPC_RIDE_3_WAGON, NPC_RIDE_3_FIONA, 3,
        { SPELL_DETECT_STOP, SPELL_DETECT_TYPE_9 }, Ride3Lines, std::size(Ride3Lines) },
};

static CaravanRideInfo const* GetCaravanRideByHarness(uint32 harness)
{
    for (CaravanRideInfo const& ride : CaravanRides)
        if (ride.Harness == harness)
            return &ride;
    return nullptr;
}

static CaravanRideInfo const* GetCaravanRideByOption(uint32 option)
{
    for (CaravanRideInfo const& ride : CaravanRides)
        if (ride.GossipOption == option)
            return &ride;
    return nullptr;
}

// Give back what spell_area grants the player where he stands: the stop he left (a ride given up) or the stop he reached
// (Player::UpdateZone's order: the area's rows, then the zone's).
static void RestoreCaravanSight(Player* player)
{
    if (!player || !player->IsInWorld())
        return;
    player->UpdateAreaDependentAuras(player->GetCurrentAreaID());
    player->UpdateZoneDependentAuras(player->GetCurrentZoneID());
}

// A ride of this player that is still under way (its harness is his personal summon, within sight of him)
static bool HasCaravanRide(Player* player)
{
    for (CaravanRideInfo const& ride : CaravanRides)
    {
        std::list<Creature*> harnesses;
        player->GetCreatureListWithEntryInGrid(harnesses, ride.Harness, 250.0f);
        for (Creature* harness : harnesses)
            if (harness->IsAlive() && !harness->IsDespawn() && harness->isSummon()
                && harness->ToTempSummon()->GetSummonerGUID() == player->GetGUID())
                return true;
    }
    return false;
}

// 45400 - Fiona's Caravan (the parked wagon at every stop)
// "Ride Fiona's Caravan to its next destination." (menu 12035, options 0-2 with 27373 / 27448 / 27489 in the log).
// Legion before: UWOW's SmartAI made the parked wagon, its horses and Fiona invisible to everyone (65050), revealed a second
// public wagon 45547 with the stop-1 boys, and drove everyone in reach to Crown Guard; rides 2 and 3 did not exist.
// Now the rider casts the ride's summon spell, and gets none while he is on a vehicle or has a ride of his own out (Wowhead
// 205520: "2 caravans on top of each other"). While he rides, the parked caravan and the party at the stop are hidden from him
// alone: the ride spells' third effect takes the stop's "See Quest Invis" from the caster on retail (84892 / 84909 / 85311),
// which here is the stop's 49416 (and at the river the camp pair's 85311 / 85339, at Eastwall Tarenar's 60922); spell_area
// gives them back when the ride arrives or is given up (RestoreCaravanSight). The core closes the menu afterwards (the
// option has no ActionMenuID: Player::OnGossipSelect).
struct npc_epl_caravan_wagon : public ScriptedAI
{
    npc_epl_caravan_wagon(Creature* creature) : ScriptedAI(creature) { }

    void sGossipSelect(Player* player, uint32 menuId, uint32 gossipListId) override
    {
        if (menuId != MENU_CARAVAN_WAGON)
            return;

        CaravanRideInfo const* ride = GetCaravanRideByOption(gossipListId);
        if (!ride)
            return;

        // The options are gated by conditions (source 15), but this hook runs before the core's menu check
        if (player->GetQuestStatus(ride->Quest) != QUEST_STATUS_INCOMPLETE || player->GetVehicle() || HasCaravanRide(player))
            return;

        for (uint32 spell : ride->Hide)
            player->RemoveAurasDueToSpell(spell);

        // Off the mount and out of a shapeshift: he sits on the wagon in his own shape (talking to Fiona does not dismount
        // in Legion: mount auras have no talk interrupt)
        player->RemoveAurasByType(SPELL_AURA_MOUNTED);
        player->RemoveAurasByType(SPELL_AURA_MOD_SHAPESHIFT);

        player->CastSpell(me, ride->SummonSpell, true);

        if (!HasCaravanRide(player))
        {
            TC_LOG_ERROR("scripts", "npc_epl_caravan_wagon: spell %u summoned no caravan for player %u", ride->SummonSpell, player->GetGUIDLow());
            RestoreCaravanSight(player);
        }
    }

    void MoveInLineOfSight(Unit* /*who*/) override { }
    void AttackStart(Unit* /*who*/) override { }
    void UpdateAI(uint32 /*diff*/) override { }
};

// 45436, 45542, 45782 - Fiona's Caravan Harness (the moving caravan of rides 1, 2 and 3; summoned personal to the rider by
// 84897 / 85066 / 85393 at their spell_target_position; the horses and the wagon with the party are its accessories)
// What the player sees (sourced: the wiki's notes of 27373, 27448, 27489 and Wowhead): he is seated on the wagon beside the
// party, the caravan drives the road to the next tower while the party talks (27 / 27 / 22 lines, 6 s apart; Fiona laughs
// twice on the first ride), and on arrival he is set down with the objective "Ride Fiona's Caravan" done (kill credit 45400)
// beside the caravan parked at that tower. The whole moving caravan is his alone: the harness is a personal summon, and the
// wagon, horses and passengers are made personal to him as they are seated (ours; MoP needed core 84609bcfb for that, here a
// bystander would otherwise see the wagon and the party drive off). The lines are said to him only (TalkToPlayer).
// The rider is checked every half second: a rider who leaves the wagon, dies or logs out ends the ride without credit (the
// caravan still stands at the start and the option is offered again), and the moving caravan is gone at the end of every
// ride. Nothing on the road picks a fight with him while he rides (the user's MoP report 4: he is flagged IMMUNE_TO_NPC,
// which Unit::_IsValidAttackTarget refuses to NPC attackers; given back at the end, and cleared at login by the core).
// The road is driven point by point with path finding (MoP's report 3: one spline over 1000 yd was drawn under the terrain).
// Ours: the half-second check, the 2 s pause before setting the player down, the waiting for the last line, the seats.
struct npc_epl_caravan_harness : public ScriptedAI
{
    npc_epl_caravan_harness(Creature* creature) : ScriptedAI(creature) { }

    void IsSummonedBy(Unit* summoner) override
    {
        _ride = GetCaravanRideByHarness(me->GetEntry());
        if (!_ride || !summoner || summoner->GetTypeId() != TYPEID_PLAYER)
        {
            me->DespawnOrUnsummon();
            return;
        }

        _playerGUID = summoner->GetGUID();
        me->SetReactState(REACT_PASSIVE);
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);

        _events.Reset();
        _events.ScheduleEvent(EVENT_RIDE_PRIVATE, 100);
        _events.ScheduleEvent(EVENT_RIDE_BOARD, 500);
        _events.ScheduleEvent(EVENT_RIDE_CHECK, 1000);
    }

    void MoveInLineOfSight(Unit* /*who*/) override { }
    void AttackStart(Unit* /*who*/) override { }
    void EnterEvadeMode() override { }

    Creature* GetWagon() const
    {
        if (Vehicle* kit = me->GetVehicleKit())
            if (Unit* wagon = kit->GetPassenger(HARNESS_SEAT_WAGON))
                if (wagon->GetEntry() == _ride->Wagon)
                    return wagon->ToCreature();
        return nullptr;
    }

    Creature* GetPassenger(uint32 entry) const
    {
        if (Creature* wagon = GetWagon())
            if (Vehicle* kit = wagon->GetVehicleKit())
                for (int8 seat = 0; seat < 8; ++seat)
                    if (Unit* passenger = kit->GetPassenger(seat))
                        if (passenger->GetEntry() == entry)
                            return passenger->ToCreature();
        return nullptr;
    }

    Player* GetRider() const
    {
        return ObjectAccessor::GetPlayer(*me, _playerGUID);
    }

    bool IsRiding(Player* player) const
    {
        Creature* wagon = GetWagon();
        return player && wagon && player->GetVehicleBase() == wagon;
    }

    // The accessories are summoned public by their vehicle (Vehicle::InstallAccessory): make each one personal to the rider
    void MakePrivate(Unit* unit)
    {
        if (!unit || unit->GetTypeId() != TYPEID_UNIT || unit->IsInPersonnalVisibilityList(_playerGUID))
            return;
        unit->AddPlayerInPersonnalVisibilityList(_playerGUID);
        unit->UpdateObjectVisibility();
    }

    void MakeCaravanPrivate()
    {
        if (Vehicle* kit = me->GetVehicleKit())
            for (int8 seat = 0; seat < 8; ++seat)
                MakePrivate(kit->GetPassenger(seat));
        if (Creature* wagon = GetWagon())
            if (Vehicle* kit = wagon->GetVehicleKit())
                for (int8 seat = 0; seat < 8; ++seat)
                    MakePrivate(kit->GetPassenger(seat));
    }

    // Boarding is asynchronous in Legion (the ride spell's aura seats the player through a VehicleJoinEvent): ask for the
    // ride's seat, then any free one, and look again a second later each time.
    void Board()
    {
        Player* player = GetRider();
        Creature* wagon = GetWagon();
        if (!player || !wagon)
        {
            if (++_boardTries < 4)
            {
                _events.ScheduleEvent(EVENT_RIDE_BOARD, 500);
                return;
            }
            TC_LOG_ERROR("scripts", "npc_epl_caravan_harness: ride %u has no wagon %u or no rider", me->GetEntry(), _ride->Wagon);
            End(false);
            return;
        }

        MakeCaravanPrivate();
        ++_boardTries;
        // An explicit seat: Vehicle::AddPassenger skips the seat's usability check only for one
        int8 seat = -1;
        if (Vehicle* kit = wagon->GetVehicleKit())
        {
            if (_boardTries < 3 && kit->HasEmptySeat(_ride->RiderSeat))
                seat = _ride->RiderSeat;
            else
                for (int8 free = 0; free < 8 && seat < 0; ++free)
                    if (kit->HasEmptySeat(free))
                        seat = free;
        }
        // Triggered, as MoP's tested ride: an untriggered Ride Vehicle Hardcoded is refused to a mounted or shapeshifted player
        // (Spell::CheckCast, SPELL_ATTR0_NOT_SHAPESHIFT on 46598)
        player->EnterVehicle(wagon, seat, true);
        _events.ScheduleEvent(EVENT_RIDE_SEATED, 1000);
    }

    void Seated()
    {
        Player* player = GetRider();
        if (!IsRiding(player))
        {
            if (_boardTries < 4)
            {
                _events.ScheduleEvent(EVENT_RIDE_BOARD, 100);
                return;
            }
            TC_LOG_ERROR("scripts", "npc_epl_caravan_harness: player %u could not board the wagon of ride %u", player ? player->GetGUIDLow() : 0, me->GetEntry());
            End(false);
            return;
        }
        _boarded = true;

        // The reins from Fiona to the two horses
        if (Creature* fiona = GetPassenger(_ride->Fiona))
            if (Vehicle* kit = me->GetVehicleKit())
            {
                if (Unit* horse = kit->GetPassenger(HARNESS_SEAT_LEFT_HORSE))
                    fiona->CastSpell(horse, SPELL_FIONAS_LEFT_HAND_ROPE, true);
                if (Unit* horse = kit->GetPassenger(HARNESS_SEAT_RIGHT_HORSE))
                    fiona->CastSpell(horse, SPELL_FIONAS_RIGHT_HAND_ROPE, true);
            }

        if (!player->HasFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_NPC))
        {
            player->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_NPC);
            _shielded = true;
        }
        player->CombatStop(true);

        _events.ScheduleEvent(EVENT_RIDE_START, 1500);
        _events.ScheduleEvent(EVENT_RIDE_LINE, _ride->Lines[0].Delay);
    }

    void Start()
    {
        WPPath* path = sSmartWaypointMgr->GetPath(me->GetEntry());
        if (!path || path->empty())
        {
            TC_LOG_ERROR("scripts", "npc_epl_caravan_harness: no `waypoints` path %u", me->GetEntry());
            End(false);
            return;
        }

        _road.clear();
        for (uint32 id = 1; id <= path->size(); ++id)
        {
            auto itr = path->find(id);
            if (itr == path->end())
                break;
            _road.emplace_back(itr->second->x, itr->second->y, itr->second->z);
        }
        _next = 0;
        MoveNext();

        // Failsafe: should a leg never report its end, the ride ends without credit 30 s after it should have arrived
        float length = 0.0f;
        Position last = me->GetPosition();
        for (Position const& point : _road)
        {
            length += last.GetExactDist(&point);
            last = point;
        }
        float speed = std::max(me->GetSpeed(MOVE_RUN), 1.0f);
        _events.ScheduleEvent(EVENT_RIDE_TIMEOUT, uint32(length / speed * IN_MILLISECONDS) + 30 * IN_MILLISECONDS);
    }

    void MoveNext()
    {
        if (_next >= _road.size())
        {
            _arrived = true;
            TryFinish();
            return;
        }
        me->GetMotionMaster()->MovePoint(POINT_RIDE_STEP, _road[_next], true);
    }

    void MovementInform(uint32 type, uint32 id) override
    {
        if (type == POINT_MOTION_TYPE && id == POINT_RIDE_STEP && !_ended && !_arrived)
        {
            ++_next;
            MoveNext();
        }
    }

    void SayLine()
    {
        CaravanRideLine const& line = _ride->Lines[_line];
        if (Creature* speaker = GetPassenger(line.Speaker))
            TalkToPlayer(speaker, line.Group, GetRider());
        if (line.FionaLaughs)
            _events.ScheduleEvent(EVENT_RIDE_LAUGH, 1500);

        if (++_line < _ride->LineCount)
            _events.ScheduleEvent(EVENT_RIDE_LINE, std::max<uint32>(_ride->Lines[_line].Delay, 1));
        else
        {
            _linesDone = true;
            TryFinish();
        }
    }

    void TryFinish()
    {
        if (_arrived && _linesDone && !_finishing)
        {
            _finishing = true;
            _events.ScheduleEvent(EVENT_RIDE_FINISH, 2000);
        }
    }

    // "If you're in a group with someone and you can keep up with the wagon you'll also get credit" (Wowhead, Gnomeypriest
    // [+9], 2012): on arrival the rider's group members who hold the ride's quest incomplete and stand within 50 yd of the
    // caravan's arrival are credited too. A member who stayed at the start gets nothing and rides himself.
    void CreditGroup(Player* rider, Position const& arrival)
    {
        Group* group = rider->GetGroup();
        if (!group)
            return;

        for (GroupReference* ref = group->GetFirstMember(); ref != nullptr; ref = ref->next())
        {
            Player* member = ref->getSource();
            if (!member || member == rider || !member->IsInMap(rider) || !member->IsAlive() || member->GetExactDist(&arrival) > 50.0f)
                continue;
            if (member->GetQuestStatus(_ride->Quest) == QUEST_STATUS_INCOMPLETE)
                member->KilledMonsterCredit(NPC_CARAVAN_GOSSIP_WAGON);
        }
    }

    // The rider left the wagon (npc_epl_caravan_ride_wagon): whatever took him off it (jumping off, a teleport to another map,
    // which goes through _ExitVehicle while he is still on this one), the IMMUNE_TO_NPC this ride gave him goes now. End()
    // reaches him only through a lookup on this map.
    void RiderLeft(Player* player)
    {
        if (!player || player->GetGUID() != _playerGUID || !_shielded)
            return;
        player->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_NPC);
        _shielded = false;
    }

    // Arrived (credit) or given up (none). The player is set down, the moving caravan goes at once (so the party is never seen
    // twice), the credit opens the next stop's window (SetQuestUpdate), and spell_area gives back the stop's detections.
    void End(bool arrived)
    {
        if (_ended)
            return;
        _ended = true;
        _events.Reset();

        Player* player = GetRider();
        if (player && _shielded)
            player->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_NPC);
        _shielded = false;
        bool credit = arrived && player && IsRiding(player);
        Position const arrival = me->GetPosition();
        if (player && IsRiding(player))
        {
            player->ExitVehicle();
            // Unit::_ExitVehicle keeps the fall information of the boarding (port-traps 5): the wagon stands on the ground
            player->SetFallInformation(0, player->GetPositionZ());
        }
        DespawnCaravan();

        if (player)
        {
            if (credit)
            {
                if (player->GetQuestStatus(_ride->Quest) == QUEST_STATUS_INCOMPLETE)
                    player->KilledMonsterCredit(NPC_CARAVAN_GOSSIP_WAGON);
                CreditGroup(player, arrival);
            }
            RestoreCaravanSight(player);
        }
    }

    void DespawnCaravan()
    {
        if (Creature* wagon = GetWagon())
        {
            if (Vehicle* kit = wagon->GetVehicleKit())
                for (int8 seat = 0; seat < 8; ++seat)
                    if (Unit* passenger = kit->GetPassenger(seat))
                        if (passenger->GetTypeId() == TYPEID_UNIT && passenger->isSummon())
                            passenger->ToTempSummon()->UnSummon();
            wagon->DespawnOrUnsummon();
        }
        if (Vehicle* kit = me->GetVehicleKit())
            for (int8 seat = 0; seat < 8; ++seat)
                if (Unit* passenger = kit->GetPassenger(seat))
                    if (passenger->GetTypeId() == TYPEID_UNIT && passenger->isSummon())
                        passenger->ToTempSummon()->UnSummon();
        me->DespawnOrUnsummon();
    }

    void UpdateAI(uint32 diff) override
    {
        if (!_ride || _ended)
            return;

        _events.Update(diff);
        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_RIDE_PRIVATE:
                    MakeCaravanPrivate();
                    break;
                case EVENT_RIDE_BOARD:
                    Board();
                    break;
                case EVENT_RIDE_SEATED:
                    Seated();
                    break;
                case EVENT_RIDE_START:
                    MakeCaravanPrivate();
                    Start();
                    break;
                case EVENT_RIDE_LINE:
                    SayLine();
                    break;
                case EVENT_RIDE_LAUGH:
                    if (Creature* fiona = GetPassenger(_ride->Fiona))
                        fiona->HandleEmoteCommand(EMOTE_ONESHOT_LAUGH);
                    break;
                case EVENT_RIDE_FINISH:
                    End(true);
                    return;
                case EVENT_RIDE_TIMEOUT:
                    TC_LOG_ERROR("scripts", "npc_epl_caravan_harness: ride %u did not reach its end in time", me->GetEntry());
                    End(false);
                    return;
                case EVENT_RIDE_CHECK:
                {
                    Player* player = GetRider();
                    if (!player || !player->IsInWorld() || !player->IsAlive() || (_boarded && !IsRiding(player)))
                    {
                        End(false);
                        return;
                    }
                    _events.ScheduleEvent(EVENT_RIDE_CHECK, 500);
                    break;
                }
                default:
                    break;
            }
            if (_ended)
                return;
        }
    }

private:
    CaravanRideInfo const* _ride = nullptr;
    ObjectGuid _playerGUID;
    EventMap _events;
    size_t _line = 0;
    std::vector<Position> _road;
    size_t _next = 0;
    uint32 _boardTries = 0;
    bool _boarded = false;
    bool _shielded = false;
    bool _arrived = false;
    bool _linesDone = false;
    bool _finishing = false;
    bool _ended = false;
};

// 45437, 45547, 45783 - Fiona's Caravan (the moving wagon of rides 1, 2 and 3, an accessory of the ride's harness)
// Tells the harness when its rider leaves: npc_epl_caravan_harness::RiderLeft gives back his IMMUNE_TO_NPC at once.
struct npc_epl_caravan_ride_wagon : public ScriptedAI
{
    npc_epl_caravan_ride_wagon(Creature* creature) : ScriptedAI(creature) { }

    void PassengerBoarded(Unit* passenger, int8 /*seatId*/, bool apply) override
    {
        if (apply || !passenger || passenger->GetTypeId() != TYPEID_PLAYER)
            return;
        if (Unit* base = me->GetVehicleBase())
            if (Creature* harness = base->ToCreature())
                if (harness->IsAIEnabled)
                    if (npc_epl_caravan_harness* ai = CAST_AI(npc_epl_caravan_harness, harness->AI()))
                        ai->RiderLeft(passenger->ToPlayer());
    }

    void MoveInLineOfSight(Unit* /*who*/) override { }
    void AttackStart(Unit* /*who*/) override { }
    void EnterEvadeMode() override { }
    void UpdateAI(uint32 /*diff*/) override { }
};

// ---------------------------------------------------------------------------------------------------------------------------
// The party between the rides
// ---------------------------------------------------------------------------------------------------------------------------

enum CaravanParty
{
    SAY_FIONA_BORROW_SUPPLIES       = 0,       // 46090, on accepting Onward

    // Achievement 5442 Full Caravan: Fiona's criterion is "be the target of" a serverside spell absent from the 7.3.5 data
    // (criteria 15624, type 28, asset 94998), so it is credited directly
    SPELL_FULL_CARAVAN_FIONA        = 94998,

    // The standing Gidwins who talk (sql 2026_11_21_00 guids)
    GUID_GIDWIN_CROWN_GUARD         = 146964031,   // 45431, pacing in front of Crown Guard Tower
    GUID_GIDWIN_STATUE              = 146964032,   // 45431, by the statue of Light's Hope
    GUID_GIDWIN_EASTWALL_TOWER      = 146964033,   // 45730, circling inside the Eastwall tower
};

// 45417 - Fiona (every stop of the caravan)
// On accepting Onward 27373 she says "By the way, you're welcome to borrow any supplies you find inside the caravan... as long
// as you bring them back when you're done!" (wiki 27373, broadcast 46090), to the player who took it (Legion's SmartAI said it
// to everyone in range, in English only: its row had no broadcast id). A member who gets the quest shared hears nothing (no
// creature hook runs for a shared accept).
struct npc_epl_fiona : public ScriptedAI
{
    npc_epl_fiona(Creature* creature) : ScriptedAI(creature) { }

    void sQuestAccept(Player* player, Quest const* quest) override
    {
        if (quest->GetQuestId() == QUEST_ONWARD)
            TalkToPlayer(me, SAY_FIONA_BORROW_SUPPLIES, player);
    }

    // Fiona's own Full Caravan criterion: when the first ride is handed in to her, the moment she has taken the player along
    // (ours: no source says when retail cast the serverside spell)
    void sQuestReward(Player* player, Quest const* quest, uint32 /*opt*/) override
    {
        if (quest->GetQuestId() == QUEST_ONWARD)
            player->UpdateAchievementCriteria(CRITERIA_TYPE_BE_SPELL_TARGET, SPELL_FULL_CARAVAN_FIONA);
    }

    void MoveInLineOfSight(Unit* /*who*/) override { }
    void AttackStart(Unit* /*who*/) override { }
    void UpdateAI(uint32 /*diff*/) override { }
};

// 45431 / 45730 - Gidwin Goldbraids, three of his standing copies
// Pacing in front of Crown Guard Tower after the first ride (wiki 27373: "Alright, Gidwin... deep breaths..." and three more,
// 46100-46104), by the statue of Light's Hope nagging Tarenar (wiki 27455, 45814-45816), circling inside the Eastwall tower
// (wiki 27466, 46108-46111). Each copy is quest-invisible to all but the players at that stage of the story, and creature
// text reaches every player in range whether he can see the speaker or not, so each line is said privately (TalkToPlayer) to
// each player within 25 yd who can see him; with nobody to hear he is silent. Every other copy of the two entries says
// nothing. Ours: one line every 40-60 s (the first 15-30 s after he is seen).
struct npc_epl_gidwin_idle : public ScriptedAI
{
    npc_epl_gidwin_idle(Creature* creature) : ScriptedAI(creature) { }

    int8 GetTextGroup() const
    {
        switch (me->GetDBTableGUIDLow())
        {
            case GUID_GIDWIN_CROWN_GUARD:    return 0;   // 45431 group 0
            case GUID_GIDWIN_STATUE:         return 1;   // 45431 group 1
            case GUID_GIDWIN_EASTWALL_TOWER: return 0;   // 45730 group 0
            default:                         return -1;
        }
    }

    void Reset() override
    {
        _timer = urand(15, 30) * IN_MILLISECONDS;
    }

    void MoveInLineOfSight(Unit* /*who*/) override { }
    void AttackStart(Unit* /*who*/) override { }

    void UpdateAI(uint32 diff) override
    {
        int8 group = GetTextGroup();
        if (group < 0)
            return;

        if (_timer > diff)
        {
            _timer -= diff;
            return;
        }
        _timer = urand(40, 60) * IN_MILLISECONDS;

        std::list<Player*> players;
        me->GetPlayerListInGrid(players, 25.0f);
        for (Player* player : players)
            if (player->IsInWorld() && player->canSeeOrDetect(me))
                TalkToPlayer(me, uint8(group), player);
    }

private:
    uint32 _timer = 0;
};

// ---------------------------------------------------------------------------------------------------------------------------
// The caravan's buffs
// ---------------------------------------------------------------------------------------------------------------------------

enum CaravanBuffs
{
    SPELL_FIONAS_LUCKY_CHARM        = 85612,   // 85612-85619: the eight buffs, quests 27555-27562 in the same order
    CARAVAN_BUFF_COUNT              = 8,
    QUEST_FIONAS_LUCKY_CHARM        = 27555,
    QUEST_ZONE_BUFF_FLAG_1          = 27552,   // [FLAG] EPL Zone Buff - Flag 1/2/3, 27552-27554 (tracking, Flags 0x400)
    ZONE_EASTERN_PLAGUELANDS        = 139,
};

// The chosen buff as the three flag quests' bits (0-7 = 85612-85619). A tracking quest is set the way the core's own
// QUEST_COMPLETE effect sets one (Player::SetRewardedQuest, saved with the character) and cleared with RemoveRewardedQuest.
// RemoveRewardedQuest deletes the row at once but leaves a pending save entry from an earlier SetRewardedQuest: a bit set and
// cleared again before the next save would come back at that save. It cannot happen here: every buff is a quest's RewardSpell,
// and Player::RewardQuest saves the quest statuses (_SaveQuestStatus) before it casts it, so each change is flushed first.
static void StoreCaravanBuff(Player* player, uint32 index)
{
    for (uint32 bit = 0; bit < 3; ++bit)
    {
        uint32 questId = QUEST_ZONE_BUFF_FLAG_1 + bit;
        bool want = (index & (1 << bit)) != 0;
        bool has = player->IsQuestRewarded(questId);
        if (want && !has)
            player->SetRewardedQuest(questId);
        else if (!want && has)
            player->RemoveRewardedQuest(questId);
    }
}

// 85612-85619 - Fiona's Lucky Charm, Gidwin's Weapon Oil, Tarenar's Talisman, Pamela's Doll, Vex'tul's Armbands, Argus'
// Journal, Rimblat's Stone, Beezil's Cog
// "The last buff you chose will be there when you enter the zone again" (Wowhead, newhon63 [+3]): each buff is limited to the
// zone (AreaGroup 25 in 7.3.5) and goes when the player leaves it (Player::UpdateAreaDependentAuras). The DBC's own means of
// remembering it are the hidden quests "[FLAG] EPL Zone Buff - Flag 1/2/3" (27552-27554): whichever buff the player gets, its
// number is kept in their three bits (ours, retail's use of them is not recorded), a moment later so that it never runs
// inside the buff quest's own reward. player_epl_caravan_buff puts it back on entering the zone.
class spell_epl_caravan_buff : public AuraScript
{
    PrepareAuraScript(spell_epl_caravan_buff);

    void AfterApply(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        Player* player = GetTarget()->ToPlayer();
        uint32 spellId = GetId();
        if (!player || spellId < SPELL_FIONAS_LUCKY_CHARM || spellId >= SPELL_FIONAS_LUCKY_CHARM + CARAVAN_BUFF_COUNT)
            return;

        uint32 index = spellId - SPELL_FIONAS_LUCKY_CHARM;
        player->AddDelayedEvent(1, [player, index]() -> void
        {
            if (player->IsInWorld())
                StoreCaravanBuff(player, index);
        });
    }

    void Register() override
    {
        AfterEffectApply += AuraEffectApplyFn(spell_epl_caravan_buff::AfterApply, EFFECT_0, SPELL_AURA_ANY, AURA_EFFECT_HANDLE_REAL);
    }
};

// Entering Eastern Plaguelands (also at login and after resurrection there: Player::UpdateZone runs the hook each time): the
// buff the player chose last comes back, unless one is already on. "Chose one" is a rewarded buff quest (they are repeatable
// and stay in the rewarded set); bits 000 count only if it was the charm. Cast a moment later, once the player is in the zone
// on the map (the hook runs inside UpdateZone, before the area's auras).
class player_epl_caravan_buff : public PlayerScript
{
public:
    player_epl_caravan_buff() : PlayerScript("player_epl_caravan_buff") { }

    static void Restore(Player* player)
    {
        if (!player->IsInWorld() || !player->IsAlive() || player->GetCurrentZoneID() != ZONE_EASTERN_PLAGUELANDS)
            return;

        bool chosen = false;
        for (uint32 i = 0; i < CARAVAN_BUFF_COUNT; ++i)
        {
            if (player->HasAura(SPELL_FIONAS_LUCKY_CHARM + i))
                return;
            if (player->IsQuestRewarded(QUEST_FIONAS_LUCKY_CHARM + i))
                chosen = true;
        }
        if (!chosen)
            return;

        uint32 index = 0;
        for (uint32 bit = 0; bit < 3; ++bit)
            if (player->IsQuestRewarded(QUEST_ZONE_BUFF_FLAG_1 + bit))
                index |= 1 << bit;

        if (!index && !player->IsQuestRewarded(QUEST_FIONAS_LUCKY_CHARM))
            return;

        player->CastSpell(player, SPELL_FIONAS_LUCKY_CHARM + index, true);
    }

    void OnUpdateZone(Player* player, uint32 newZone, uint32 /*newArea*/) override
    {
        if (newZone != ZONE_EASTERN_PLAGUELANDS)
            return;

        player->AddDelayedEvent(500, [player]() -> void
        {
            Restore(player);
        });
    }
};

// ---------------------------------------------------------------------------------------------------------------------------
// Beezil
// ---------------------------------------------------------------------------------------------------------------------------

enum CaravanBeezil
{
    QUEST_BEEZILS_FLAG              = 27563,   // [FLAG] Beezil's Flag (tracking, Flags 0x400)
    MENU_BEEZIL                     = 12081,
    GOSSIP_OPTION_BEEZIL_JOIN       = 0,       // "...you're free to join us in our caravan." -> menu 12082 "Sure, I'll join you"
    SPELL_FULL_CARAVAN_BEEZIL       = 85811,   // criteria 17428 (type 28): a serverside spell absent from 7.3.5
};

// 46022 - Beezil Linkspanner (Light's Hope)
// Asked to join (menu 12081 option 0, both TDBs) he answers "Sure, I'll join you" (menu 12082, npc_text 16957: the core shows
// it as the option's ActionMenuID after this hook) and is with the caravan from then on: his tracking quest 27563 is set
// (as the core's QUEST_COMPLETE effect sets a tracking quest), which switches his greeting to "Hey boss", hides the option and
// offers Beezil's Cog 27562 at the wagon (2026_11_21_01 / _02), and his Full Caravan criterion is credited. Sourced: the
// option, the reply, the flag quest, the criterion; ours: that choosing the option is what sets the flag.
struct npc_epl_beezil : public ScriptedAI
{
    npc_epl_beezil(Creature* creature) : ScriptedAI(creature) { }

    void sGossipSelect(Player* player, uint32 menuId, uint32 gossipListId) override
    {
        if (menuId != MENU_BEEZIL || gossipListId != GOSSIP_OPTION_BEEZIL_JOIN)
            return;

        if (!player->IsQuestRewarded(QUEST_BEEZILS_FLAG))
            player->SetRewardedQuest(QUEST_BEEZILS_FLAG);

        player->UpdateAchievementCriteria(CRITERIA_TYPE_BE_SPELL_TARGET, SPELL_FULL_CARAVAN_BEEZIL);
    }

    void MoveInLineOfSight(Unit* /*who*/) override { }
    void AttackStart(Unit* /*who*/) override { }
    void UpdateAI(uint32 /*diff*/) override { }
};

void AddSC_eastern_plaguelands_caravan()
{
    RegisterCreatureAI(npc_epl_caravan_wagon);
    RegisterCreatureAI(npc_epl_caravan_harness);
    RegisterCreatureAI(npc_epl_caravan_ride_wagon);
    RegisterCreatureAI(npc_epl_fiona);
    RegisterCreatureAI(npc_epl_gidwin_idle);
    RegisterAuraScript(spell_epl_caravan_buff);
    new player_epl_caravan_buff();
    RegisterCreatureAI(npc_epl_beezil);
}
