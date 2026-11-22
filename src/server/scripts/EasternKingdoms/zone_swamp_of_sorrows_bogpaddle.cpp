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

// Swamp of Sorrows: Bogpaddle (the Baron's Cannons, the Silversnap Swim Tonic, the Stray Land Mines).
//
// Research: internal notes A-bogpaddle-s1-goblin-hub-the-entry-cannon.md (event briefs E-1, E-2, E-3). The
// behaviour is MoP's (MoP 5.4.8 zone_swamp_of_sorrows_bogpaddle.cpp), translated to Legion's vehicle, motion, gameobject and
// gossip code. What is sourced and what is ours is said at each script.

#include "ScriptMgr.h"
#include "ScriptedCreature.h"
#include "GameObject.h"
#include "GameObjectAI.h"
#include "Map.h"
#include "Player.h"
#include "SpellScript.h"
#include "SpellAuraEffects.h"
#include "GossipDef.h"
#include "MotionMaster.h"
#include "MovementTypedefs.h"
#include "TemporarySummon.h"
#include "Vehicle.h"
#include "WorldSession.h"
#include <algorithm>
#include <cmath>
#include <mutex>
#include <unordered_map>

// ---------------------------------------------------------------------------------------------------------------------------
// The Baron's Cannons (In With a Bang 27600, Baba Bogbrew 27740, the frigate's Landward Cannon)
// What the player sees (sources: Wowhead 27600 comments 2010-11-24 [+88], 2010-11-26 [+58], 2010-11-29 [+5], 2011-01-03 [+2],
// 2011-01-10 [+4], 2011-08-08 [+9], 2011-11-21 [+7], 2014-02-16 [+2]; 27740 comments 2010-11-24 [+20], 2013-02-19 [+1]; the wiki
// notes of 27600 / 27740 and the Landward Cannon; menu 12292 and the options of 12099 / 12132 / 12292 in both TDBs; the spells 85565,
// 86685, 88633 (Summon Baron's Cannon Bunny), 86687 -> 86686 -> 85582 (the parachute "South To Baba's"), 88632 (Safe Fall)):
// Lil' Crazy Jerry, by the cannon north of Crazy Larry's camp: "Load me into that cannon, boy!" (while In With a Bang is in the
// log) - he is loaded into The Baron's Cannon (hidden in it) and a few seconds later blasted across the water onto the deck of
// the Fortune's Fist, next to its gilblins; he may take some damage on landing, and the landing gives "Going Down?" (964).
// Lil' Crazy Daisy, south side of the camp: "Your dad says to fire me across the bay." (while Baba Bogbrew is in the log) -
// shot across the zone to Baba Bogbrew; a parachute opens as he starts falling, no damage.
// The frigate's Landward Cannon: "I'll get in and fire it! What could go wrong?" (anyone) - back to shore by Jerry, Safe Fall.
//
// Ours, MoP's play-tested values (no source says how): the 2.6 s in the cannon; each flight is a server jump (a parabolic spline
// the client cannot steer) to a point above the landing spot, then a free fall onto it: 28 yd onto the deck, 25 yd under the
// parachute at Baba, 18 yd under Safe Fall by Jerry; the flight times (5 s, 9.6 s for Daisy matching the 10 s tick of her
// parachute's periodic aura, 5 s back) and arc heights; the landing spots (the open waist of the top deck 4 yd from the
// Landward Cannon, 7 yd from Jerry on open ground, 3.6 yd from Baba). "Going Down?" credited on landing alive on the deck with
// the arc's height (CreditGoingDown, MoP user ruling Q16; remove its call to drop it). Jerry's rider gets Safe Fall by the arc's
// height over the jump's end (88632 with a custom amount), so the deck landing is never worse than the 28 yd fall, whether the
// fall is counted from the jump's end or from the top of the arc. The pet is put away for the ride (the core
// does it on boarding) and comes back where he lands, or once he is alive again if he died. A rider who logs out in the air is
// put down on his landing spot at the next login (player_bogpaddle_cannon_flight). Also ours: menus 12099 (Jerry) and 12132
// (Daisy), inferred from their option texts (no TDB assigns them).
// Unverified (U-A3): Daisy's ride is one parabolic jump of about 680 yd; Legion's spline packing of so long a single-point jump
// is untested (MoP's core carried it in play tests). Watch the arc in the first test.
//
// Legion runtime: the summon spells' vehicle branch (Spell::EffectSummonType, SummonProperties 161 = Control 4) summons the
// cannon at spell_target_position and seats the caster; the cannon needs VehicleId 1151 (2026_11_29_02). The cannon is the
// player's Minion (Map::SummonCreature), so Unit::_ExitVehicle despawns it 200 ms after he leaves and re-summons his
// temporary pet at the exit: the shot puts the pet away again until he lands. Target 92 is TARGET_UNIT_SELECTED in Legion
// (not TrinityCore's summoner) and an aura from the cannon would lose its caster 200 ms later: the player casts the fall auras
// (86686, the parachute's periodic aura that 86687 force-casts, and 88632 Safe Fall) on himself. MotionMaster::MoveJump with
// the Position overload (a five-float call binds x to an implicit Position). _ExitVehicle does not reset fall information: it
// is set at the end of the jump, so the fall counts from there. A gameobject's gossip select reaches GameObjectAI::GossipSelect
// with the menu id and the option index (WorldSession::HandleGossipSelectOption). Gossip-select AI runs before any check that
// the option was shown: each option checks the player's open menu itself.
// ---------------------------------------------------------------------------------------------------------------------------

enum BogpaddleCannons
{
    MENU_LIL_CRAZY_JERRY                = 12099,
    MENU_LIL_CRAZY_DAISY                = 12132,
    MENU_LANDWARD_CANNON                = 12292,

    NPC_BARONS_CANNON_JERRY             = 45873,    // vehicle 1151 (seat 8638: hides the passenger, no control)
    NPC_BARONS_CANNON_DAISY             = 46504,
    NPC_BARONS_CANNON_SHIP              = 47538,

    SPELL_SUMMON_CANNON_JERRY           = 85565,    // summons 45873 at spell_target_position and seats the caster
    SPELL_SUMMON_CANNON_DAISY           = 86685,    // summons 46504
    SPELL_SUMMON_CANNON_SHIP            = 88633,    // summons 47538 at the Landward Cannon (spell_target_position)
    SPELL_PARACHUTE_PERIODIC_DAISY      = 86686,    // what 86687 force-casts: periodic 10 s -> 85582
    SPELL_STEAMWHEEDLE_BLAST_CHUTE      = 85582,    // the parachute: small knockback + feather fall, gone on landing
    SPELL_SAFE_FALL_SHIP                = 88632,    // Safe Fall 100, 10 s (Jerry's ride: cast with a smaller amount, see below)

    CANNON_LAUNCH_DELAY                 = 2600,     // in the cannon before the shot
    CANNON_JUMP_DELAY                   = 400,      // after the exit (and its exit spline), before the jump
};

enum BogpaddleCannonFlightId : uint8
{
    FLIGHT_JERRY_TO_DECK    = 0,
    FLIGHT_DAISY_TO_BABA    = 1,
    FLIGHT_SHIP_TO_SHORE    = 2,
    MAX_CANNON_FLIGHTS
};

struct BogpaddleCannonFlight
{
    uint32 CannonEntry;
    Position Launch;        // where the cannon stands (the summon spell's destination)
    Position Landing;       // the ground under the end of the flight
    float Drop;             // free fall from the end of the jump to the landing
    float Amplitude;        // height of the arc over the straight line from the launch to the end of the jump
    uint32 DurationMs;      // the jump
    bool GoingDown;         // credit "Going Down?" on landing alive
};

static BogpaddleCannonFlight const CannonFlights[MAX_CANNON_FLIGHTS] =
{
    { NPC_BARONS_CANNON_JERRY, { -10167.2f, -4182.98f, 22.7538f }, {  -9967.0f, -4543.0f, 11.80f }, 28.0f, 56.0f, 5000, true  },
    { NPC_BARONS_CANNON_DAISY, { -10226.8f, -4154.04f, 23.043f  }, { -10812.0f, -3815.0f, 21.89f }, 25.0f, 60.0f, 9600, false },
    { NPC_BARONS_CANNON_SHIP,  {  -9969.2f, -4539.75f, 11.6994f }, { -10176.0f, -4179.0f, 22.31f }, 18.0f, 50.0f, 5000, false },
};

static bool GetCannonFlightByEntry(uint32 entry, uint8* id)
{
    for (uint8 i = 0; i < MAX_CANNON_FLIGHTS; ++i)
    {
        if (CannonFlights[i].CannonEntry == entry)
        {
            *id = i;
            return true;
        }
    }
    return false;
}

static Position GetCannonJumpEnd(BogpaddleCannonFlight const& flight)
{
    return Position(flight.Landing.GetPositionX(), flight.Landing.GetPositionY(), flight.Landing.GetPositionZ() + flight.Drop);
}

// Players in a cannon flight: the flight and when it began. Map threads write and read it (the options, the shot, the landing,
// the logout); the world thread reads it at login (OnLoadFromDB), with the set-downs decided at logout.
static std::mutex CannonFlightsLock;
static std::unordered_map<ObjectGuid, std::pair<uint8, uint32>> CannonFlightsInProgress;
static std::unordered_map<ObjectGuid, Position> CannonSetDowns;

static void SetCannonFlight(Player* player, uint8 flightId)
{
    std::lock_guard<std::mutex> guard(CannonFlightsLock);
    CannonFlightsInProgress[player->GetGUID()] = { flightId, getMSTime() };
}

static void ClearCannonFlight(ObjectGuid const& guid)
{
    std::lock_guard<std::mutex> guard(CannonFlightsLock);
    CannonFlightsInProgress.erase(guid);
}

// The flight a player is in, if it began less than maxAgeMs ago, or MAX_CANNON_FLIGHTS
static uint8 GetCannonFlight(ObjectGuid const& guid, uint32 maxAgeMs)
{
    std::lock_guard<std::mutex> guard(CannonFlightsLock);
    auto itr = CannonFlightsInProgress.find(guid);
    if (itr == CannonFlightsInProgress.end() || getMSTimeDiff(itr->second.second, getMSTime()) > maxAgeMs)
        return MAX_CANNON_FLIGHTS;
    return itr->second.first;
}

static bool IsPlayerGone(Player* player)
{
    return !player->IsInWorld() || player->GetSession()->PlayerLogout();
}

// Called from a gossip option: the option must be on the menu the player has open (Legion answers a hidden option too)
static bool IsCannonOptionShown(Player* player, uint32 menuId, uint32 gossipListId)
{
    GossipMenu const& menu = player->PlayerTalkClass->GetGossipMenu();
    return menu.GetMenuId() == menuId && menu.GetItem(gossipListId);
}

static void BoardCannon(Player* player, uint32 summonSpellId)
{
    player->PlayerTalkClass->SendCloseGossip();

    if (!player->IsAlive() || player->GetVehicle() || player->isInFlight() || player->IsBeingTeleported()
        || GetCannonFlight(player->GetGUID(), 30 * IN_MILLISECONDS) != MAX_CANNON_FLIGHTS)
        return;

    // The ride spell refuses a mounted or shapeshifted player (Spell::CheckCast)
    if (player->IsMounted())
    {
        player->Dismount();
        player->RemoveAurasByType(SPELL_AURA_MOUNTED);
    }
    if (player->GetShapeshiftForm() != FORM_NONE)
        player->RemoveAurasByType(SPELL_AURA_MOD_SHAPESHIFT);

    player->CastSpell(player, summonSpellId, true);
}

// OURS, removable as one block: "Going Down?" (964, 65 yd) for landing alive on the deck, credited with the arc's height
// (75.5 yd over the deck). The fall itself is 28 yd (about a quarter of his health in Legion's Player::HandleFall).
static void CreditGoingDown(Player* player, BogpaddleCannonFlight const& flight)
{
    if (player->GetExactDist2d(flight.Landing.GetPositionX(), flight.Landing.GetPositionY()) > 12.0f
        || std::fabs(player->GetPositionZ() - flight.Landing.GetPositionZ()) > 3.0f)
        return;

    float const apex = (flight.Launch.GetPositionZ() + flight.Landing.GetPositionZ() + flight.Drop) * 0.5f + flight.Amplitude;
    player->UpdateAchievementCriteria(CRITERIA_TYPE_FALL_WITHOUT_DYING, uint32((apex - flight.Landing.GetPositionZ()) * 100.0f));
}

// Died on landing: the pet put away for the ride comes back once he is alive again (corpse or spirit healer; no hook tells a
// script of a resurrection, so this looks every 2 s, for up to 30 minutes). ResummonPetTemporaryUnSummonedIfAny does nothing if
// he already has a pet or none was put away.
static void ResummonPetWhenAlive(Player* player, uint32 tries)
{
    if (IsPlayerGone(player))
        return;

    if (!player->IsAlive() || player->IsBeingTeleported())
    {
        if (tries < 900)
            player->AddDelayedEvent(2000, [player, tries]() { ResummonPetWhenAlive(player, tries + 1); });
        return;
    }

    player->ResummonPetTemporaryUnSummonedIfAny();
}

// Landed (or not falling any more): the pet back, "Going Down?" for the deck, the flight closed. Polled while he still falls.
static void FinishCannonFlight(Player* player, uint8 flightId, uint32 tries)
{
    if (IsPlayerGone(player))
        return;

    if (player->IsFalling() && tries < 12)
    {
        player->AddDelayedEvent(500, [player, flightId, tries]() { FinishCannonFlight(player, flightId, tries + 1); });
        return;
    }

    ClearCannonFlight(player->GetGUID());

    if (!player->IsAlive())
    {
        ResummonPetWhenAlive(player, 0);
        return;
    }

    player->ResummonPetTemporaryUnSummonedIfAny();

    if (CannonFlights[flightId].GoingDown)
        CreditGoingDown(player, CannonFlights[flightId]);
}

// Daisy's parachute opens at the 10 s tick of 86686, as the jump ends; should the tick come late or the aura be gone, here
static void OpenCannonParachuteIfNeeded(Player* player)
{
    if (IsPlayerGone(player) || !player->IsAlive())
        return;

    if (player->IsFalling() && !player->HasAuraType(SPELL_AURA_FEATHER_FALL))
        player->CastSpell(player, SPELL_STEAMWHEEDLE_BLAST_CHUTE, true);
}

// The shot: out of the cannon (which goes with the exit), the pet kept away until he lands, then the jump
static void FireCannon(Player* player, uint8 flightId)
{
    SetCannonFlight(player, flightId);
    player->ExitVehicle();
    player->UnsummonPetTemporaryIfAny();

    player->AddDelayedEvent(CANNON_JUMP_DELAY, [player, flightId]()
    {
        if (IsPlayerGone(player))
            return;

        if (!player->IsAlive() || player->GetVehicle() || player->isInFlight() || player->IsBeingTeleported())
        {
            ClearCannonFlight(player->GetGUID());
            ResummonPetWhenAlive(player, 0);
            return;
        }

        BogpaddleCannonFlight const& flight = CannonFlights[flightId];
        Position const end = GetCannonJumpEnd(flight);
        float const speedXY = std::max(1.0f, player->GetExactDist(&end) * IN_MILLISECONDS / float(flight.DurationMs));
        float const speedZ = std::sqrt(2.0f * Movement::gravity * flight.Amplitude);
        // The fall counts from the end of the jump (_ExitVehicle leaves the fall information where it was)
        player->SetFallInformation(0, end.GetPositionZ());
        player->GetMotionMaster()->MoveJump(end, speedXY, speedZ);

        float const dropMs = std::sqrt(2.0f * flight.Drop / Movement::gravity) * IN_MILLISECONDS;
        if (flightId == FLIGHT_DAISY_TO_BABA)
            player->AddDelayedEvent(flight.DurationMs + 600, [player]() { OpenCannonParachuteIfNeeded(player); });

        player->AddDelayedEvent(flight.DurationMs + uint32(dropMs) + 1000, [player, flightId]() { FinishCannonFlight(player, flightId, 0); });
    });
}

// 45873, 46504, 47538 The Baron's Cannon: the vehicle summoned by the cannon options. Holds the player for 2.6 s, gives him the
// cannon's fall aura (Daisy's parachute, the Landward Cannon's Safe Fall; Jerry's none) and fires him.
struct npc_bogpaddle_barons_cannon : public ScriptedAI
{
    npc_bogpaddle_barons_cannon(Creature* creature) : ScriptedAI(creature) { }

    void InitializeAI() override
    {
        me->SetReactState(REACT_PASSIVE);
    }

    void AttackStart(Unit* /*who*/) override { }
    void MoveInLineOfSight(Unit* /*who*/) override { }

    void PassengerBoarded(Unit* passenger, int8 /*seatId*/, bool apply) override
    {
        if (!passenger->IsPlayer())
            return;

        if (apply)
        {
            // Nothing hits the cannon (and so throws out its rider) among the gilblins on the deck
            me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NON_ATTACKABLE | UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);
            _riderGUID = passenger->GetGUID();
            _launchTimer = CANNON_LAUNCH_DELAY;
        }
        else if (passenger->GetGUID() == _riderGUID)
        {
            // Left before the shot (logout, death, a leave-vehicle click): no flight; the cannon goes with him (Minion)
            _riderGUID.Clear();
            _launchTimer = 0;
        }
    }

    void UpdateAI(uint32 diff) override
    {
        if (!_launchTimer)
            return;

        if (_launchTimer > diff)
        {
            _launchTimer -= diff;
            return;
        }
        _launchTimer = 0;

        uint8 flightId = MAX_CANNON_FLIGHTS;
        Vehicle* kit = me->GetVehicleKit();
        Unit* passenger = kit ? kit->GetPassenger(0) : nullptr;
        Player* player = passenger ? passenger->ToPlayer() : nullptr;
        if (!player || player->GetGUID() != _riderGUID || !GetCannonFlightByEntry(me->GetEntry(), &flightId))
        {
            me->DespawnOrUnsummon();
            return;
        }

        if (flightId == FLIGHT_DAISY_TO_BABA)
            player->CastSpell(player, SPELL_PARACHUTE_PERIODIC_DAISY, true);
        else if (flightId == FLIGHT_SHIP_TO_SHORE)
            player->CastSpell(player, SPELL_SAFE_FALL_SHIP, true);
        else if (flightId == FLIGHT_JERRY_TO_DECK)
        {
            // OURS, the deck landing guard: the fall is meant to count from the end of the jump (28 yd, about a quarter of his
            // health), but if the client reports a position during the jump, Player::UpdateFallInformationIfNeed may move the
            // fall's start up to the top of the arc (75.5 yd over the deck, a lethal fall). Safe Fall by the arc's height over the
            // jump's end takes that part off: counted from the top he still falls an effective 28 yd; counted from the jump's
            // end he takes no damage (the sources only say he may take some).
            BogpaddleCannonFlight const& flight = CannonFlights[flightId];
            float const apex = (flight.Launch.GetPositionZ() + flight.Landing.GetPositionZ() + flight.Drop) * 0.5f + flight.Amplitude;
            float const guard = std::ceil(apex - (flight.Landing.GetPositionZ() + flight.Drop));
            player->CastCustomSpell(player, SPELL_SAFE_FALL_SHIP, &guard, nullptr, nullptr, true);
        }

        FireCannon(player, flightId);
        // The exit unsummons the cannon (his Minion); this only covers a cannon that would not be one
        me->DespawnOrUnsummon(1000);
    }

private:
    ObjectGuid _riderGUID;
    uint32 _launchTimer = 0;
};

// 46245 Lil' Crazy Jerry (menu 12099, while In With a Bang is in the log) and 46503 Lil' Crazy Daisy (menu 12132, while Baba
// Bogbrew is in the log or complete): the option summons the cannon, which seats the player
struct npc_bogpaddle_cannon_kid : public ScriptedAI
{
    npc_bogpaddle_cannon_kid(Creature* creature) : ScriptedAI(creature) { }

    void sGossipSelect(Player* player, uint32 menuId, uint32 gossipListId) override
    {
        uint32 spellId = 0;
        if (menuId == MENU_LIL_CRAZY_JERRY)
            spellId = SPELL_SUMMON_CANNON_JERRY;
        else if (menuId == MENU_LIL_CRAZY_DAISY)
            spellId = SPELL_SUMMON_CANNON_DAISY;

        if (!spellId || !IsCannonOptionShown(player, menuId, gossipListId))
            return;

        BoardCannon(player, spellId);
    }
};

// 206679 Landward Cannon (menu 12292, no quest gate: anyone on the frigate can leave)
struct go_bogpaddle_landward_cannon : public GameObjectAI
{
    go_bogpaddle_landward_cannon(GameObject* gameObject) : GameObjectAI(gameObject) { }

    bool GossipSelect(Player* player, uint32 menuId, uint32 gossipListId) override
    {
        if (menuId != MENU_LANDWARD_CANNON || !IsCannonOptionShown(player, menuId, gossipListId))
            return false;

        BoardCannon(player, SPELL_SUMMON_CANNON_SHIP);
        return true;
    }
};

// A rider who logs out in the air is saved where the jump had taken him, up to 75 yd over the water or the deck, and would fall
// from there at the next login. Decided at logout on the map thread (the flight is in the list, the map can be asked for the
// ground): a player in a flight that began within its own time plus 5 s, at least 12 yd over the ground or water below him, is
// put down on the flight's landing spot. Applied in OnLoadFromDB, before the client is told where he is (world thread: only the
// player and the lists are touched). As player_searing_gorge_cauldron_flight: a flight cut by a server shutdown or crash is not
// remembered. Logged out while still in the cannon he is saved on the ground by the cannon: nothing to do. Ours.
class player_bogpaddle_cannon_flight : public PlayerScript
{
public:
    player_bogpaddle_cannon_flight() : PlayerScript("player_bogpaddle_cannon_flight") { }

    // The player's map thread, after the save
    void OnLogout(Player* player) override
    {
        uint8 flightId = MAX_CANNON_FLIGHTS;
        {
            std::lock_guard<std::mutex> guard(CannonFlightsLock);
            auto itr = CannonFlightsInProgress.find(player->GetGUID());
            if (itr == CannonFlightsInProgress.end())
                return;

            uint8 const id = itr->second.first;
            uint32 const ageMs = getMSTimeDiff(itr->second.second, getMSTime());
            CannonFlightsInProgress.erase(itr);
            if (id >= MAX_CANNON_FLIGHTS || ageMs > CANNON_JUMP_DELAY + CannonFlights[id].DurationMs + 5 * IN_MILLISECONDS)
                return;
            flightId = id;
        }

        if (!player->IsInWorld() || player->GetMapId() != 0)
            return;

        float const below = player->GetWaterOrGroundLevel(player->GetPositionX(), player->GetPositionY(), player->GetPositionZ());
        if (player->GetPositionZ() < below + 12.0f)
            return;

        Position const& landing = CannonFlights[flightId].Landing;
        TC_LOG_DEBUG("scripts", "player_bogpaddle_cannon_flight: %s logged out on a cannon flight at %.1f %.1f %.1f (%.1f yd up), logs in at %.1f %.1f %.1f",
            player->GetName(), player->GetPositionX(), player->GetPositionY(), player->GetPositionZ(), player->GetPositionZ() - below,
            landing.GetPositionX(), landing.GetPositionY(), landing.GetPositionZ());

        std::lock_guard<std::mutex> guard(CannonFlightsLock);
        CannonSetDowns[player->GetGUID()] = Position(landing.GetPositionX(), landing.GetPositionY(), landing.GetPositionZ() + 0.5f, player->GetOrientation());
    }

    // The world thread, before the player is on any map: only the player and the lists
    void OnLoadFromDB(Player* player) override
    {
        Position setDown;
        {
            std::lock_guard<std::mutex> guard(CannonFlightsLock);
            CannonFlightsInProgress.erase(player->GetGUID());
            auto itr = CannonSetDowns.find(player->GetGUID());
            if (itr == CannonSetDowns.end())
                return;

            setDown = itr->second;
            CannonSetDowns.erase(itr);
        }

        if (!player->IsAlive() || player->GetMapId() != 0)
            return;

        player->Relocate(setDown.GetPositionX(), setDown.GetPositionY(), setDown.GetPositionZ(), setDown.GetOrientation());
        player->SetFallInformation(0, setDown.GetPositionZ());
        // LoadFromDB stored the recall position at the saved spot
        player->SaveRecallPosition();
    }
};

// ---------------------------------------------------------------------------------------------------------------------------
// Stray Land Mines (205545, Mostly Harmless 27536)
// What the player sees (sources: the wiki note of 27536 "Do not carelessly run over the landmines! They will explode. Carefully
// walk up to them and right-click as soon as the cog lights up."; Wowhead comments 2012-08-16 [+4], 2010-12-24 reply [+2],
// 2012-03-19 [+4], 2011-01-23 [+2], 2011-07-07 [+2], 2011-09-23 [+2]; the trap 205547 "Stray Land Mine (Armed)" -> 85452 Summon
// Explosion Bunny 45842 -> 85445 Detonation): a player who runs onto a mine sets it off - knockback and fire damage to him and the
// players beside him - and the mine is gone until it respawns. One who stops as the cursor turns into the cog and loots it from
// there is safe.
// No 205547 is spawned in Legion or either TDB, and the core fires an environmental trap only from a spawned one: one stands on
// each mine (2026_11_29_04). Legion's trap radius is Data2 * 2/3 = 3.33 yd, for players only (GameObject::Update,
// AnyPlayerInObjectRangeCheck), and the range check adds both objects' sizes: about 5.2 yd centre to centre. The mine is looted
// from about 8.9 yd (GameObject::GetInteractionDistance with its model box), so the band between them is safe all round and
// running over a mine is not. The trap is invisible because its display is 0 (Legion ignores the server-only Data8). The chest's linked trap (Data7) is cleared by the same file:
// GameObject::TriggeringLinkedGameObject would fire it at every opening, the careful looter too.
// Ours: the trap spawns, the one-shot trap, the scripts below: the explosion goes off only beside a mine that is there, takes the
// mine away for its respawn time, hits only the player who set it off and what he controls (the sources say it hits "you" and
// your pets), and uses no object (85445's ACTIVATE_OBJECT would
// "use" the mines and traps around it). A mine looted carefully takes its trap with it; both come back together (120 s).
// Legion runtime: the trap's cast comes from a world trigger with the triggering player as original caster
// (GameObject::CastSpell), so the bunny is that player's guardian (SummonProperties 61, Spell::SummonGuardian). Its blast is kept
// to its owner and his pets: a blast from his guardian on other players (another faction's too) could flag him for PvP.
// ---------------------------------------------------------------------------------------------------------------------------

enum BogpaddleLandMines
{
    GO_STRAY_LAND_MINE                  = 205545,
    GO_STRAY_LAND_MINE_ARMED            = 205547,   // the trap: 85452 summons 45842 at it
    SPELL_LAND_MINE_DETONATION          = 85445,    // knockback, fire damage, activate object; 7 yd
};

// 205545 Stray Land Mine: looted (or blown up), it takes its trap away for the same respawn time
struct go_bogpaddle_stray_land_mine : public GameObjectAI
{
    go_bogpaddle_stray_land_mine(GameObject* gameObject) : GameObjectAI(gameObject) { }

    void OnStateChanged(uint32 state, Unit* /*unit*/) override
    {
        if (state != GO_JUST_DEACTIVATED)
            return;

        std::list<GameObject*> traps;
        go->GetGameObjectListWithEntryInGrid(traps, GO_STRAY_LAND_MINE_ARMED, 1.5f);
        for (GameObject* trap : traps)
            if (trap->isSpawned() && trap->getLootState() != GO_JUST_DEACTIVATED)
                trap->SetLootState(GO_JUST_DEACTIVATED);
    }
};

// 45842 Stray Land Mine Explosion Bunny, summoned by the trap: at its first update (out of the trap's own update) it explodes
// beside a mine that is there and takes the mine away for its respawn time; with no mine it goes away silently
struct npc_bogpaddle_land_mine_explosion_bunny : public ScriptedAI
{
    npc_bogpaddle_land_mine_explosion_bunny(Creature* creature) : ScriptedAI(creature) { }

    void InitializeAI() override
    {
        me->SetReactState(REACT_PASSIVE);
    }

    void AttackStart(Unit* /*who*/) override { }
    void MoveInLineOfSight(Unit* /*who*/) override { }

    void UpdateAI(uint32 /*diff*/) override
    {
        if (_done || !me->isSummon())
            return;
        _done = true;

        GameObject* mine = nullptr;
        std::list<GameObject*> mines;
        me->GetGameObjectListWithEntryInGrid(mines, GO_STRAY_LAND_MINE, 3.0f);
        for (GameObject* go : mines)
            if (go->isSpawned() && go->getLootState() != GO_JUST_DEACTIVATED && (!mine || me->GetExactDist(go) < me->GetExactDist(mine)))
                mine = go;

        if (!mine)
        {
            me->DespawnOrUnsummon();
            return;
        }

        me->CastSpell(me, SPELL_LAND_MINE_DETONATION, true);
        mine->SetLootState(GO_JUST_DEACTIVATED);
        me->DespawnOrUnsummon(1000);
    }

private:
    bool _done = false;
};

// 85445 Detonation: only the bunny's owner (the player who set the mine off) and what he controls, not the bunny itself and no
// other player; no object is used
class spell_bogpaddle_land_mine_detonation : public SpellScript
{
    PrepareSpellScript(spell_bogpaddle_land_mine_detonation);

    void FilterUnits(std::list<WorldObject*>& targets)
    {
        Unit* caster = GetCaster();
        Player* owner = caster ? caster->GetCharmerOrOwnerPlayerOrPlayerItself() : nullptr;
        targets.remove_if([caster, owner](WorldObject* object)
        {
            Unit* unit = object->ToUnit();
            return !owner || !unit || unit == caster || unit->GetCharmerOrOwnerPlayerOrPlayerItself() != owner;
        });
    }

    void FilterObjects(std::list<WorldObject*>& targets)
    {
        targets.clear();
    }

    void PreventActivate(SpellEffIndex effIndex)
    {
        PreventHitDefaultEffect(effIndex);
    }

    void Register() override
    {
        OnObjectAreaTargetSelect += SpellObjectAreaTargetSelectFn(spell_bogpaddle_land_mine_detonation::FilterUnits, EFFECT_0, TARGET_UNIT_DEST_AREA_ENTRY);
        OnObjectAreaTargetSelect += SpellObjectAreaTargetSelectFn(spell_bogpaddle_land_mine_detonation::FilterUnits, EFFECT_1, TARGET_UNIT_DEST_AREA_ENTRY);
        OnObjectAreaTargetSelect += SpellObjectAreaTargetSelectFn(spell_bogpaddle_land_mine_detonation::FilterObjects, EFFECT_2, TARGET_GAMEOBJECT_DEST_AREA);
        OnEffectHitTarget += SpellEffectFn(spell_bogpaddle_land_mine_detonation::PreventActivate, EFFECT_2, SPELL_EFFECT_ACTIVATE_OBJECT);
    }
};

// ---------------------------------------------------------------------------------------------------------------------------
// Silversnap Swim Tonic (item 62795, Maliciously Delicious 27587)
// What the player sees (sources: Wowhead 27587 comments 2010-12-01 [+8], 2010-11-27 [+5], 2011-03-23 [+7], 2010-12-06 [+3],
// 2011-02-06 [+2]; the wiki note of 27600 "for an easier swim back"; spells 88026, 88416, 88008 in the 7.3.5 DB2): for 15
// minutes in the Swamp of Sorrows he breathes under water and walks on the sea floor 60 % faster; leaving the zone ends it (the
// spells' AreaGroup 2801 = zone 8).
// The item's spell 88026 is a bare marker aura; the effects are in 88416 (run speed +60 %, water breathing, linked 88008: swim
// speed, underwater walking 315, the walking animations), which nothing in Legion applies. Legion removes 88416 on every move
// out of the water (7.3.5 AuraInterruptFlags 0x100 NOT_UNDERWATER: Unit::ProcessTerrainStatusUpdate, Player::SetInWater) and
// nothing puts it back, so the marker checks every second and casts 88416 when his feet are more than 2 yd under the surface
// (LIQUID_MAP_UNDER_WATER). That is the core's own test: when the client stops swimming (it walks under 88008), the movement
// handler calls SetInWater(Map::IsUnderWater(feet)), true only below 2 yd. In shallower water that call removes 88416, so the
// script never casts it there: walking up the shelf he loses it once and it stays off (no on/off every second) until he is
// under 2 yd of water again; swimming at the surface keeps it (the client still swims, the core does not touch it). Out of the
// water the core takes it. 88416 has no end
// while its linked 88008 lasts 15 minutes: when 88008 is gone under a 88416 (an early second drink), both are cast again.
// Aura 315 has no server handler in Legion (HandleNULL): the client walks him on the bottom from the aura itself, as MoP relied
// on the 5.4.8 client [unverified on 7.3.5: watch it in the first test].
// Ours: the one-second check and its depth rule (2 yd, the core's; MoP used 0.6 of the player's height and a middle band that
// Legion's water handling does not keep); no speed on land or in shallows (MoP user question 14; the 7.3.5 data's own interrupt
// flag gives the same). Swimming at the surface over deep water without the aura, he gets it once he dives.
// ---------------------------------------------------------------------------------------------------------------------------

enum SilversnapSwimTonic
{
    SPELL_SILVERSNAP_SWIM_TONIC_MARKER  = 88026,    // the item's spell: dummy, 15 min, zone 8
    SPELL_SILVERSNAP_SWIM_TONIC         = 88416,    // speed, breathing, linked 88008; zone 8; NOT_UNDERWATER interrupt
    SPELL_SILVERSNAP_SWIM_TONIC_WALK    = 88008,    // swim speed, underwater walking 315, walking anims; 15 min
};

class spell_bogpaddle_silversnap_swim_tonic : public AuraScript
{
    PrepareAuraScript(spell_bogpaddle_silversnap_swim_tonic);

    void CalcPeriodic(AuraEffect const* /*aurEff*/, bool& isPeriodic, int32& amplitude)
    {
        isPeriodic = true;
        amplitude = 1 * IN_MILLISECONDS;
    }

    void OnPeriodic(AuraEffect const* /*aurEff*/)
    {
        PreventDefaultAction();

        Unit* target = GetTarget();
        if (!target->IsInWorld())
            return;

        bool hasTonic = target->HasAura(SPELL_SILVERSNAP_SWIM_TONIC);
        // 88008 (15 min) ran out under a 88416 that has no end: start both again
        if (hasTonic && !target->HasAura(SPELL_SILVERSNAP_SWIM_TONIC_WALK))
        {
            target->RemoveAurasDueToSpell(SPELL_SILVERSNAP_SWIM_TONIC);
            hasTonic = false;
        }

        // The same water test as Map::IsUnderWater (water and ocean, feet more than 2 yd under): where the core keeps 88416
        ZLiquidStatus const status = target->GetMap()->getLiquidStatus(target->GetPositionX(), target->GetPositionY(),
            target->GetPositionZ(), MAP_LIQUID_TYPE_WATER | MAP_LIQUID_TYPE_OCEAN);
        bool const underWater = (status & LIQUID_MAP_UNDER_WATER) != 0;

        if (!hasTonic && underWater && target->IsAlive() && !target->isInFlight())
            target->CastSpell(target, SPELL_SILVERSNAP_SWIM_TONIC, true);
    }

    void AfterRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        GetTarget()->RemoveAurasDueToSpell(SPELL_SILVERSNAP_SWIM_TONIC);
    }

    void Register() override
    {
        DoEffectCalcPeriodic += AuraEffectCalcPeriodicFn(spell_bogpaddle_silversnap_swim_tonic::CalcPeriodic, EFFECT_0, SPELL_AURA_DUMMY);
        OnEffectPeriodic += AuraEffectPeriodicFn(spell_bogpaddle_silversnap_swim_tonic::OnPeriodic, EFFECT_0, SPELL_AURA_DUMMY);
        AfterEffectRemove += AuraEffectRemoveFn(spell_bogpaddle_silversnap_swim_tonic::AfterRemove, EFFECT_0, SPELL_AURA_DUMMY, AURA_EFFECT_HANDLE_REAL);
    }
};

void AddSC_swamp_of_sorrows_bogpaddle()
{
    RegisterCreatureAI(npc_bogpaddle_barons_cannon);
    RegisterCreatureAI(npc_bogpaddle_cannon_kid);
    RegisterGameObjectAI(go_bogpaddle_landward_cannon);
    new player_bogpaddle_cannon_flight();
    RegisterGameObjectAI(go_bogpaddle_stray_land_mine);
    RegisterCreatureAI(npc_bogpaddle_land_mine_explosion_bunny);
    RegisterSpellScript(spell_bogpaddle_land_mine_detonation);
    RegisterAuraScript(spell_bogpaddle_silversnap_swim_tonic);
}
