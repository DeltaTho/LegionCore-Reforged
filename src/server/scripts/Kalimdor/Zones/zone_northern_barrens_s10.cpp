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

/* Northern Barrens, Ratchet: the river ride, the Blackpool and the mutiny (port section S10)
 *
 *   26769 Raging River Ride   npc_nb_riverboat: the stop of Legion's own riverboat ride (44055).
 *
 * Research: internal notes plan.md "S10", dossiers\D-F.md rows 26769 / 14063 / 24934 / 887 and F-5..F-7, the
 * coder report coders\S10-ratchet-river-ride-blackpool-mutiny-free.md. MoP's zone_ratchet.cpp (MoP 5.4.8 baea91a8) is
 * evidence of how the ride plays; Legion keeps its own vehicle, boarding and route.
 */

#include "ScriptMgr.h"
#include "ScriptedCreature.h"
#include "SmartAI.h"
#include "SmartScript.h"
#include "Player.h"
#include "MotionMaster.h"
#include "TemporarySummon.h"
#include "Vehicle.h"
#include <iterator>
#include <vector>

// ---------------------------------------------------------------------------------------------------------------------------
// 44055 Riverboat (Raging River Ride 26769; vehicle 1011: seat 0 8330 and seat 1 8331, both CAN_ENTER_OR_EXIT, neither controls)
//
// Legion's ride (kept): clicking the parked boat 44057 casts 82457 from the parked boat at the clicker (spellclick cast flags 2),
// which summons this boat at the parked boat's spot as the parked boat's minion (SummonProperties 161, Map::SummonCreature
// UNIT_MASK_MINION) and has the clicker cast the ride spell on it (Spell::EffectSummonType, SUMMON_CATEGORY_VEHICLE). Horton's
// copy 44058 is the boat's accessory in seat 1 (vehicle_template_accessory), the player takes seat 0. The boat's SmartAI starts
// smart waypoints 44055 (17 points, every leg over water) on spawn and has Horton speak at points 7, 9, 11, 14 and 16; 44057's
// SmartAI gives the board credit 44054 on the click.
//
// What the player sees at the stop (sourced: video DQKchWmk8v4, 5.4.8, "put off on a wooden pier on the west bank, the boat sails
// off"; Horton's last line BT 44390 "We're pulling up near your stop. Head due west along the road..."): at the last waypoint,
// which lies at the west bank's pier, he is set down on the pier's deck, and the boat sails off with Horton aboard and is gone.
// Ours: the spot on the deck (the pier's planks at 18.6, 3 yd from the last waypoint, read in the vmaps), the three sail-off legs
// (over water, from MoP's route), the 2 s before the boat leaves.
//
// Legion's code: the player is the boat's passenger, not its owner (the owner is the parked boat), so Unit::_ExitVehicle does
// not despawn the boat when he leaves; _ExitVehicle asks CalcExitVehiclePos for the spot, otherwise the boat's own position
// (at the water's surface, in the pier's planks). Before this script the boat's SmartAI made it invisible 3 s after arriving
// with the player still seated and dropped him there 5 s later (Legion's row 44055/1, replaced by this).
// An early exit (the seat's leave button, logout) keeps Legion's behaviour: the player is let off where the boat is, the
// credit stays, the boat sails on alone to the pier and off; the parked boat can be clicked again until the quest is handed in.
// ---------------------------------------------------------------------------------------------------------------------------
enum RiverboatData
{
    PATH_RIVERBOAT              = 44055,
    POINT_RIVERBOAT_LAST        = 17,
    POINT_RIVERBOAT_SAIL_OFF    = 101,      // 101..103, MovePoint ids past the smart path's
    EVENT_RIVERBOAT_SAIL_OFF    = 1,
    EVENT_RIVERBOAT_FAILSAFE    = 2,
};

static Position const RiverboatPierDrop = { 1006.0f, -3803.5f, 18.7f, 1.2f };   // the pier's deck; 1.2 faces Nozzlepot's
static float const RiverboatPierRange   = 25.0f;                                // an exit this near the pier lands on it
static Position const RiverboatSailOff[] =
{
    { 1040.0f, -3862.0f, 17.88f },
    { 1080.0f, -3884.0f, 17.88f },
    { 1120.0f, -3895.0f, 17.88f },
};

struct npc_nb_riverboat : public SmartAI
{
    explicit npc_nb_riverboat(Creature* creature) : SmartAI(creature) { }

    void MovementInform(uint32 type, uint32 id) override
    {
        // read before the base: the path id is cleared when the path ends (SmartAI::EndPath, on the next update)
        bool const arrived = type == POINT_MOTION_TYPE && id == POINT_RIVERBOAT_LAST && !_arrived
            && GetScript()->GetPathId() == PATH_RIVERBOAT;

        SmartAI::MovementInform(type, id);

        if (type != POINT_MOTION_TYPE)
            return;

        if (arrived)
        {
            _arrived = true;
            SetDownPlayers();
            _events.ScheduleEvent(EVENT_RIVERBOAT_SAIL_OFF, 2000);
            _events.ScheduleEvent(EVENT_RIVERBOAT_FAILSAFE, 30000);
            return;
        }

        if (id >= POINT_RIVERBOAT_SAIL_OFF && id < POINT_RIVERBOAT_SAIL_OFF + std::size(RiverboatSailOff))
        {
            uint32 const next = id - POINT_RIVERBOAT_SAIL_OFF + 1;
            if (next < std::size(RiverboatSailOff))
                me->GetMotionMaster()->MovePoint(POINT_RIVERBOAT_SAIL_OFF + next, RiverboatSailOff[next], false);
            else
                Leave();
        }
    }

    void CalcExitVehiclePos(Position& pos) override
    {
        if (me->GetExactDist2d(RiverboatPierDrop.GetPositionX(), RiverboatPierDrop.GetPositionY()) <= RiverboatPierRange)
            pos.Relocate(RiverboatPierDrop);
    }

    void UpdateAI(uint32 diff) override
    {
        SmartAI::UpdateAI(diff);

        if (!_arrived)
            return;

        _events.Update(diff);
        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_RIVERBOAT_SAIL_OFF:
                    SetDownPlayers();   // anyone who boarded the last 2 s (none can: the moving boat has no click)
                    me->GetMotionMaster()->MovePoint(POINT_RIVERBOAT_SAIL_OFF, RiverboatSailOff[0], false);
                    break;
                case EVENT_RIVERBOAT_FAILSAFE:  // the sail-off legs take ~20 s; never leave the boat on the river
                    Leave();
                    break;
                default:
                    break;
            }
        }
    }

private:
    std::vector<Unit*> Passengers() const
    {
        std::vector<Unit*> passengers;
        if (Vehicle* kit = me->GetVehicleKit())
            for (auto const& seat : kit->Seats)
                if (Unit* passenger = kit->GetPassenger(seat.first))
                    passengers.push_back(passenger);
        return passengers;
    }

    // every player aboard leaves his seat; CalcExitVehiclePos puts him on the pier
    void SetDownPlayers()
    {
        for (Unit* passenger : Passengers())
            if (passenger->IsPlayer())
                passenger->ExitVehicle();
    }

    // Horton's copy goes with the boat, at once (an accessory left by its vehicle would stand 2 s on the water)
    void Leave()
    {
        if (_left)
            return;
        _left = true;

        SetDownPlayers();
        for (Unit* passenger : Passengers())
            if (TempSummon* summon = passenger->ToTempSummon())
                summon->UnSummon();

        me->DespawnOrUnsummon(100);     // not from inside its own movement callback
    }

    EventMap _events;
    bool _arrived = false;
    bool _left = false;
};

void AddSC_northern_barrens_s10()
{
    RegisterCreatureAI(npc_nb_riverboat);
}
