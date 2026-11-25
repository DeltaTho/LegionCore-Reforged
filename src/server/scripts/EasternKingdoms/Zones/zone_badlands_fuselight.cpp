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

// Badlands: Fuselight-by-the-Sea (the goblin breadcrumb, Fuselight's quests and its gyrocopters).
//
// Research: internal notes A-fuselight-mop-scope-fuselight-breadcrumb.md (event briefs E1, E2) and plan.md
// section A. The behaviour is MoP's (MoP 5.4.8 f2343406 / 8f2cf894 the turret, 104353d0 / 0a9582a1 / 3a63d8ea the rocket),
// translated to Legion's vehicle, summon and spell code. What is sourced and what is ours is said at each script.

#include "ScriptMgr.h"
#include "ScriptedCreature.h"
#include "CombatAI.h"
#include "DB2Stores.h"
#include "MiscPackets.h"
#include "MotionMaster.h"
#include "ObjectAccessor.h"
#include "Player.h"
#include "SpellScript.h"
#include "TemporarySummon.h"
#include "Vehicle.h"
#include "WorldSession.h"
#include "zone_hillsbrad_scene.h"
#include <algorithm>
#include <mutex>
#include <set>
#include <unordered_set>
#include <vector>

// ---------------------------------------------------------------------------------------------------------------------------
// Troggish Troubles 27789: the Blam Turrets
// ---------------------------------------------------------------------------------------------------------------------------

enum TroggishTroubles
{
    NPC_STONEVAULT_RUFFIAN          = 46711,
    NPC_STONEVAULT_GOON             = 46712,
    NPC_TROGG_WAVE_1_CREDIT         = 46737,   // 46738 / 46739 / 46740 for waves 2-4 (objectives 267221-267224)

    SPELL_SUMMON_RUFFIAN            = 87029,   // Troggish Troubles: Summon Ruffian (Random): DEST_CASTER_RANDOM, SummonProperties 2912
    SPELL_SUMMON_GOON               = 87031,   // Troggish Troubles: Summon Goon (Random)

    EVENT_TURRET_WAVE_START         = 1,
    EVENT_TURRET_BURST              = 2,
    EVENT_TURRET_WAVE_END           = 3,
};

namespace
{
    struct TroggWave
    {
        uint8 Bursts;
        uint32 BurstInterval;   // ms, the first burst at the wave's start
        uint8 Ruffians;         // per burst
        uint8 Goons;            // per burst
        uint32 Length;          // ms from the wave's start to its end (credit, leftovers vanish)
    };

    // Sourced bounds (MoP dossier fuselight, Second pass 1.1 / 1.2): four waves, each bigger, about two minutes in all, the
    // fourth shorter than one 30 s Power Burst cooldown, leftovers vanish when a wave ends. The counts and timings are ours
    // (MoP's table, user-tested there); wave 4's bursts come every 5 s so its last burst is not removed a second after it spawns.
    TroggWave const TroggWaves[4] =
    {
        { 3, 8000, 1, 1, 30000 },   //  6 troggs
        { 3, 8000, 2, 1, 30000 },   //  9
        { 4, 8000, 2, 1, 32000 },   // 12
        { 4, 5000, 3, 2, 25000 },   // 20
    };

    uint32 const TurretFirstWaveDelay = 5000;   // as the old SmartAI's first burst (MoP)
    uint32 const TurretWaveGap        = 5000;   // ours: a breath between waves
}

/*######
## 46707 - Blam Turret (vehicle 1214, one seat 8832: CAN_CONTROL | CAN_ENTER_OR_EXIT; boarded by Legion's spellclick 87027)
##
## What the player sees (sourced: quest text, wiki and Wowhead comments of 27789; MoP dossier fuselight 27789 and Second pass 1):
## he right-clicks a free turret and mans it, turns it with the mouse (the turret is rooted; he is its mover), button 1 shoots
## ahead (87030 Shoot, a 50-degree cone), button 2 is the electrical overload (87034 Power Burst, 30 s); troggs come from all
## sides in four waves, each bigger than the last; when a wave ends its leftovers vanish and the wave is credited; after the
## fourth he is put off the turret. If the troggs destroy the turret he is put down and tries again on another one.
## Ours (as MoP): the wave table; an interrupted run (rider leaves, logs out, dies, turret destroyed) removes this turret's own
## troggs at once and starts again at wave 1 on the next boarding (earned objectives stay); the turret stays where it is when
## the rider leaves, repaired and clickable, so he can retry at once. Only this turret's troggs are removed (tracked by GUID),
## so a neighbour's fight is never touched. No bot guard: Legion has no playerbots (MoP row 72 not ported).
##
## Legion's code paths (each read in this tree):
## - The vehicle bar is Player::VehicleSpellInitialize from creature_template.spell1..8 (m_templateSpells), not from
##   creature_template_spell (which lists 87030 / 87034 for 46707 already): 2026_11_30_04 sets spell1 / spell2.
## - Unit::SetCharmedBy gives the turret the rider's faction; RemoveCharmedBy stops its combat, gives its faction back and calls
##   OnCharmed(false); Vehicle::RemovePassenger puts UNIT_NPC_FLAG_SPELLCLICK back when the seat frees.
## - VehicleAI::OnCharmed would dismiss the turret (hide and despawn after 5 s) if it had vehicle conditions (it has none): this
##   AI replaces it so a turret is never lost to a dismissal.
## - The trogg summons are wild TempSummons whose summoner is the turret: TempSummon::InitSummon calls JustSummoned here after
##   the summon is in the map. SummonProperties 2912's flag 0x1 ("attack the summoner") has no handler in Legion and 46711 /
##   46712 have no AI rows, so each summon is sent at the turret here; their faction 59 stays theirs (TempSummon::InitStats
##   copies the owner's faction only for triggers) and is hostile to the rider's faction the turret carries.
######*/
struct npc_badlands_blam_turret : public VehicleAI
{
    explicit npc_badlands_blam_turret(Creature* creature) : VehicleAI(creature) { }

    void PassengerBoarded(Unit* who, int8 /*seatId*/, bool apply) override
    {
        if (!who)
            return;

        if (apply)
        {
            Player* player = who->ToPlayer();
            if (!player)
                return;

            Stop();
            _riderGUID = player->GetGUID();
            me->SetControlled(true, UNIT_STATE_ROOT);
            _events.ScheduleEvent(EVENT_TURRET_WAVE_START, TurretFirstWaveDelay);
            return;
        }

        if (who->GetGUID() == _riderGUID)
        {
            Stop();
            me->SetControlled(false, UNIT_STATE_ROOT);
        }
    }

    void JustSummoned(Creature* summon) override
    {
        if (summon->GetEntry() != NPC_STONEVAULT_RUFFIAN && summon->GetEntry() != NPC_STONEVAULT_GOON)
            return;

        _troggs.push_back(summon->GetGUID());
        if (summon->IsAIEnabled && GetRider())
            summon->AI()->AttackStart(me);
    }

    void JustDied(Unit* /*killer*/) override
    {
        Stop();
    }

    // Replaces VehicleAI's dismissal (above). RemoveCharmedBy has already stopped the turret's combat and given its faction back.
    void OnCharmed(bool apply) override
    {
        if (apply || !me->IsAlive())
            return;

        me->SetFullHealth();
        me->SetFlag(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_SPELLCLICK);
    }

    void UpdateAI(uint32 diff) override
    {
        VehicleAI::UpdateAI(diff);

        _events.Update(diff);
        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_TURRET_WAVE_START:
                    if (!GetRider())
                    {
                        Stop();
                        return;
                    }
                    _burst = 0;
                    Burst();
                    _events.ScheduleEvent(EVENT_TURRET_WAVE_END, TroggWaves[_wave].Length);
                    break;
                case EVENT_TURRET_BURST:
                    Burst();
                    break;
                case EVENT_TURRET_WAVE_END:
                {
                    Player* rider = GetRider();
                    DespawnTroggs();
                    if (!rider)
                    {
                        Stop();
                        return;
                    }

                    // Personal, as retail's KC spells 87073-87076 on the passenger; a rider without the quest gets nothing
                    rider->KilledMonsterCredit(NPC_TROGG_WAVE_1_CREDIT + _wave);
                    if (++_wave < 4)
                    {
                        _events.ScheduleEvent(EVENT_TURRET_WAVE_START, TurretWaveGap);
                        break;
                    }

                    // Put off the gun after the fourth wave: PassengerBoarded(false) stops the run and unroots
                    TC_LOG_DEBUG("scripts", "npc_badlands_blam_turret: %s survived the four waves", rider->GetName());
                    rider->ExitVehicle();
                    return;
                }
                default:
                    break;
            }
        }
    }

private:
    Player* GetRider() const
    {
        if (_riderGUID.IsEmpty())
            return nullptr;

        Player* player = ObjectAccessor::GetPlayer(*me, _riderGUID);
        if (player && player->GetVehicleBase() == me)
            return player;
        return nullptr;
    }

    void DespawnTroggs()
    {
        for (ObjectGuid const& guid : _troggs)
            if (Creature* trogg = ObjectAccessor::GetCreature(*me, guid))
                trogg->DespawnOrUnsummon();
        _troggs.clear();
    }

    void Stop()
    {
        _events.Reset();
        DespawnTroggs();
        _riderGUID.Clear();
        _wave = 0;
        _burst = 0;
    }

    void Burst()
    {
        TroggWave const& wave = TroggWaves[_wave];
        for (uint8 i = 0; i < wave.Ruffians; ++i)
            me->CastSpell(me, SPELL_SUMMON_RUFFIAN, true);
        for (uint8 i = 0; i < wave.Goons; ++i)
            me->CastSpell(me, SPELL_SUMMON_GOON, true);

        if (++_burst < wave.Bursts)
            _events.ScheduleEvent(EVENT_TURRET_BURST, wave.BurstInterval);
    }

    EventMap _events;
    ObjectGuid _riderGUID;
    GuidVector _troggs;
    uint8 _wave = 0;
    uint8 _burst = 0;
};

// ---------------------------------------------------------------------------------------------------------------------------
// Fuselight, Ho! 27762: The Uncrashable, the rocket ride from Light's Hope Chapel to Fuselight-by-the-Sea
// ---------------------------------------------------------------------------------------------------------------------------

enum Uncrashable
{
    QUEST_FUSELIGHT_HO              = 27762,

    NPC_UNCRASHABLE_ROCKET          = 48766,   // the flying rocket (VehicleId 1364: seat 9198 pilot, 9199 passenger)
    NPC_GOBBY_NOZZLEROCKET          = 48837,   // the pilot, seat 0
    NPC_EDDIE_FLOFIZZLE             = 46650,   // ender of 27762, beside the landing spot (Legion spawn 122984)

    SPELL_ROCKET_RIDE_PROMPT        = 142902,  // spellclick of 48708: SHOW_CONFIRMATION_PROMPT aura, 87956 as a temporary spell
    SPELL_ROCKET_RIDE_TO_BADLANDS   = 87956,   // SUMMON 48766, SummonProperties 161; its summon is replaced by StartRocketRide
    SPELL_ROCKET_TRAIL              = 96840,   // Rocket Trail (cosmetic, ours as on MoP)

    SUMMON_PROPERTIES_ROCKET        = 161,     // Control 4 = vehicle: Map::SummonCreature makes the rocket the rider's Minion
    ROCKET_SUMMON_DURATION          = 900000,  // ms (87956's summon on MoP); the ride takes about 314 s

    SEAT_ROCKET_PILOT               = 0,       // 9198: CAN_ENTER_OR_EXIT
    SEAT_ROCKET_PASSENGER           = 1,       // 9199: no CAN_ENTER_OR_EXIT, no control, no cast: one way

    EVENT_ROCKET_NO_RIDER           = 1,
    EVENT_ROCKET_TAKE_OFF           = 2,
    EVENT_ROCKET_CHECK              = 3,
    EVENT_ROCKET_NEXT_LEG           = 4,
    EVENT_ROCKET_TIMEOUT            = 5,
    EVENT_ROCKET_LANDED             = 6,

    POINT_ROCKET_LEG                = 1,
};

namespace
{
    // The flight: MoP's route (104353d0 `waypoints` 48766, all of it ours: no TDB or sniff has a path, a vehicle or a script for
    // 48766). 69 points, legs up to 263 yd, 75+ yd above the terrain and clear of the models along the way (checked on MoP against
    // the 5.4.8 maps, whose terrain along the route is the Cataclysm one, as in 7.3.5), south over the Hinterlands, the Arathi
    // Highlands, the Wetlands (not the Twilight Highlands), Loch Modan and the gorge into the Badlands. Rate = the speed of the leg
    // that ends at the point, as a multiple of 7 yd/s, MoP's RateFor precomputed: x2.0 for the lift, x4.17 until the first zone
    // border ("about 417 %", Wowhead 27762 2025 [+1] measured), x5.55 after it, x7.0 for two legs after each border and on the
    // Badlands descents ("peaks of ~700 %"), x2.5 for the touch-down. About 12 000 yd in 314 s.
    struct RocketRoutePoint
    {
        float X, Y, Z;
        float Rate;
    };

    RocketRoutePoint const RocketRoute[] =
    {
        {   2274.50f,  -5262.50f,  130.00f, 2.00f },   //  1 lift-off above the gate
        {   2240.00f,  -5225.00f,  159.58f, 2.00f },   //  2 Eastern Plaguelands, 85 yd above ground
        {   2150.00f,  -5150.00f,  179.63f, 4.17f },   //  3 Eastern Plaguelands, 109 yd above ground
        {   1985.71f,  -5071.43f,  243.37f, 4.17f },   //  4 Eastern Plaguelands, 157 yd above ground
        {   1821.43f,  -4992.86f,  307.11f, 4.17f },   //  5 Eastern Plaguelands, 216 yd above ground
        {   1657.14f,  -4914.29f,  370.84f, 4.17f },   //  6 Eastern Plaguelands, 283 yd above ground
        {   1492.86f,  -4835.71f,  434.58f, 4.17f },   //  7 Eastern Plaguelands, 258 yd above ground
        {   1328.57f,  -4757.14f,  435.01f, 4.17f },   //  8 Eastern Plaguelands, 104 yd above ground
        {   1164.29f,  -4678.57f,  427.01f, 7.00f },   //  9 The Hinterlands, 119 yd above ground
        {   1000.00f,  -4600.00f,  418.47f, 7.00f },   // 10 The Hinterlands, 155 yd above ground
        {    833.33f,  -4500.00f,  414.00f, 5.55f },   // 11 The Hinterlands, 96 yd above ground
        {    666.67f,  -4400.00f,  406.40f, 5.55f },   // 12 The Hinterlands, 127 yd above ground
        {    500.00f,  -4300.00f,  393.13f, 5.55f },   // 13 The Hinterlands, 228 yd above ground
        {    333.33f,  -4200.00f,  246.61f, 5.55f },   // 14 The Hinterlands, 127 yd above ground
        {    166.67f,  -4100.00f,  247.48f, 5.55f },   // 15 The Hinterlands, 125 yd above ground
        {      0.00f,  -4000.00f,  315.51f, 5.55f },   // 16 The Hinterlands, 185 yd above ground
        {   -133.33f,  -3875.00f,  379.48f, 5.55f },   // 17 The Hinterlands, 154 yd above ground
        {   -266.67f,  -3750.00f,  443.45f, 5.55f },   // 18 The Hinterlands, 188 yd above ground
        {   -400.00f,  -3625.00f,  471.06f, 5.55f },   // 19 The Hinterlands, 132 yd above ground
        {   -533.33f,  -3500.00f,  471.06f, 5.55f },   // 20 The Hinterlands, 119 yd above ground
        {   -666.67f,  -3375.00f,  448.25f, 7.00f },   // 21 Arathi Highlands, 193 yd above ground
        {   -800.00f,  -3250.00f,  359.59f, 7.00f },   // 22 Arathi Highlands, 278 yd above ground
        {   -960.00f,  -3160.00f,  170.61f, 5.55f },   // 23 Arathi Highlands, 122 yd above ground
        {  -1120.00f,  -3070.00f,  129.90f, 5.55f },   // 24 Arathi Highlands, 88 yd above ground
        {  -1280.00f,  -2980.00f,  123.17f, 5.55f },   // 25 Arathi Highlands, 88 yd above ground
        {  -1440.00f,  -2890.00f,  120.64f, 5.55f },   // 26 Arathi Highlands, 86 yd above ground
        {  -1600.00f,  -2800.00f,  126.12f, 5.55f },   // 27 Arathi Highlands, 87 yd above ground
        {  -1750.00f,  -2740.00f,  151.21f, 5.55f },   // 28 Arathi Highlands, 103 yd above ground
        {  -1900.00f,  -2680.00f,  171.65f, 5.55f },   // 29 Arathi Highlands, 113 yd above ground
        {  -2050.00f,  -2620.00f,  185.27f, 5.55f },   // 30 Arathi Highlands, 107 yd above ground
        {  -2200.00f,  -2560.00f,  212.90f, 5.55f },   // 31 Arathi Highlands, 165 yd above ground
        {  -2350.00f,  -2500.00f,  241.13f, 5.55f },   // 32 Arathi Highlands, 241 yd above ground
        {  -2520.00f,  -2520.00f,  301.04f, 7.00f },   // 33 Wetlands, 194 yd above ground
        {  -2690.00f,  -2540.00f,  301.04f, 7.00f },   // 34 Wetlands, 133 yd above ground
        {  -2860.00f,  -2560.00f,  297.54f, 5.55f },   // 35 Wetlands, 247 yd above ground
        {  -3030.00f,  -2580.00f,  128.93f, 5.55f },   // 36 Wetlands, 122 yd above ground
        {  -3200.00f,  -2600.00f,   98.93f, 5.55f },   // 37 Wetlands, 92 yd above ground
        {  -3400.00f,  -2600.00f,  164.10f, 5.55f },   // 38 Wetlands, 148 yd above ground
        {  -3600.00f,  -2600.00f,  219.63f, 5.55f },   // 39 Wetlands, 150 yd above ground
        {  -3800.00f,  -2600.00f,  266.99f, 5.55f },   // 40 Wetlands, 146 yd above ground
        {  -4000.00f,  -2600.00f,  336.99f, 5.55f },   // 41 Wetlands, 274 yd above ground
        {  -4160.00f,  -2640.00f,  394.71f, 5.55f },   // 42 Wetlands, 349 yd above ground
        {  -4320.00f,  -2680.00f,  452.44f, 5.55f },   // 43 Wetlands, 362 yd above ground
        {  -4480.00f,  -2720.00f,  510.16f, 5.55f },   // 44 Wetlands, 238 yd above ground
        {  -4640.00f,  -2760.00f,  510.16f, 7.00f },   // 45 Loch Modan, 154 yd above ground
        {  -4800.00f,  -2800.00f,  481.37f, 7.00f },   // 46 Loch Modan, 158 yd above ground
        {  -4925.00f,  -2925.00f,  469.88f, 5.55f },   // 47 Loch Modan, 99 yd above ground
        {  -5050.00f,  -3050.00f,  469.35f, 5.55f },   // 48 Loch Modan, 144 yd above ground
        {  -5175.00f,  -3175.00f,  402.34f, 5.55f },   // 49 Loch Modan, 114 yd above ground
        {  -5300.00f,  -3300.00f,  368.50f, 5.55f },   // 50 Loch Modan, 100 yd above ground
        {  -5475.00f,  -3287.50f,  392.92f, 5.55f },   // 51 Loch Modan, 106 yd above ground
        {  -5650.00f,  -3275.00f,  411.06f, 5.55f },   // 52 Loch Modan, 112 yd above ground
        {  -5825.00f,  -3262.50f,  411.47f, 5.55f },   // 53 Loch Modan, 101 yd above ground
        {  -6000.00f,  -3250.00f,  426.28f, 7.00f },   // 54 Badlands, 109 yd above ground
        {  -6133.33f,  -3333.33f,  422.73f, 7.00f },   // 55 Badlands, 168 yd above ground
        {  -6266.67f,  -3416.67f,  477.77f, 5.55f },   // 56 Badlands, 239 yd above ground
        {  -6400.00f,  -3500.00f,  477.78f, 5.55f },   // 57 Badlands, 76 yd above ground
        {  -6406.67f,  -3650.00f,  477.78f, 5.55f },   // 58 Badlands, 236 yd above ground
        {  -6413.33f,  -3800.00f,  458.16f, 7.00f },   // 59 Badlands, 166 yd above ground
        {  -6420.00f,  -3950.00f,  478.08f, 5.55f },   // 60 Badlands, 198 yd above ground
        {  -6400.00f,  -4125.00f,  464.19f, 7.00f },   // 61 Badlands, 204 yd above ground
        {  -6380.00f,  -4300.00f,  444.65f, 7.00f },   // 62 Badlands, 111 yd above ground
        {  -6390.00f,  -4470.00f,  400.00f, 7.00f },   // 63 Badlands, 220 yd above ground
        {  -6400.00f,  -4620.00f,  250.00f, 5.55f },   // 64 Badlands, 219 yd above ground
        {  -6420.00f,  -4760.00f,  140.00f, 5.55f },   // 65 Badlands, 140 yd above ground
        {  -6500.00f,  -4850.00f,   80.00f, 5.55f },   // 66 Badlands, 80 yd above ground
        {  -6580.00f,  -4850.00f,   45.00f, 5.55f },   // 67 Badlands, 45 yd above ground
        {  -6630.00f,  -4805.00f,   18.00f, 2.50f },   // 68 Badlands, 18 yd above ground
        {  -6648.40f,  -4745.00f,    8.57f, 2.50f },   // 69 landing by Eddie Flofizzle
    };

    size_t const RocketRouteSize = sizeof(RocketRoute) / sizeof(RocketRoute[0]);

    // The launch spot 4.4 yd from The Uncrashable (Legion spawn 339562, at the sniffed spot), open sky above (the west gate's walls
    // rise to z 104 north of it on the 5.4.8 maps); the landing spot 3.5 yd from Eddie Flofizzle (Legion spawn 122984, at the
    // sniffed spot) on open ground by the dock, the route's last point at ground level
    Position const RocketLaunchPos      = { 2274.50f, -5262.50f, 81.55f, 2.40f };
    Position const RocketLandingPos     = { -6648.40f, -4745.00f, 8.10f, 2.00f };

    float const RocketLaunchRange       = 30.0f;    // the click is at The Uncrashable: farther away the ride is refused

    // Logout set-downs (player_badlands_uncrashable): written on the rider's map thread, read on the world thread
    std::mutex RocketSetDownLock;
    std::unordered_set<ObjectGuid> RocketSetDowns;

    float DistToRocketSegment(Position const& p, Position const& a, Position const& b)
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

    // Within this distance (3D) of the flight path, launch spot to landing spot
    bool IsNearRocketPath(Position const& pos, float range)
    {
        Position prev = RocketLaunchPos;
        for (RocketRoutePoint const& point : RocketRoute)
        {
            Position const next(point.X, point.Y, point.Z);
            if (DistToRocketSegment(pos, prev, next) <= range)
                return true;
            prev = next;
        }
        return false;
    }

    bool HoldsFuselightHo(Player const* player)
    {
        QuestStatus const status = player->GetQuestStatus(QUEST_FUSELIGHT_HO);
        return status == QUEST_STATUS_INCOMPLETE || status == QUEST_STATUS_COMPLETE;
    }

    // A saved position in the rocket's air (player_badlands_uncrashable's crash fallback, with its ground test): see the class
    // comment
    bool IsInRocketAir(Player const* player)
    {
        if (player->HasAuraType(SPELL_AURA_MOUNTED) || player->HasAuraType(SPELL_AURA_FLY)
            || player->HasAuraType(SPELL_AURA_MOD_INCREASE_MOUNTED_FLIGHT_SPEED))
            return false;

        // MoP's extra filter: only a holder of Fuselight, Ho! can have been a passenger (the route's last legs pass 18-45 yd above
        // the sea by the dock, where swimmers are)
        if (!HoldsFuselightHo(player))
            return false;

        Position const pos = player->GetPosition();
        // Cheap box first: the route lies inside x -6650 .. 2275, y -5265 .. -2500
        if (pos.GetPositionX() < -6690.0f || pos.GetPositionX() > 2315.0f || pos.GetPositionY() < -5305.0f || pos.GetPositionY() > -2460.0f)
            return false;
        if (pos.GetExactDist(&RocketLaunchPos) < 45.0f)
            return false;
        return IsNearRocketPath(pos, 40.0f);
    }

    // A rider who left the rocket early is set down only while he is still where the rocket took him: on map 0, not being
    // teleported (a GM teleport or an accepted summon exits the vehicle first) and within 60 yd of the flight path (MoP's rule)
    bool ShouldSetDownAtFuselight(Player* player)
    {
        return player->IsInWorld() && player->IsAlive() && player->GetMapId() == 0 && !player->IsBeingTeleported()
            && !player->GetSession()->PlayerLogout() && IsNearRocketPath(player->GetPosition(), 60.0f);
    }

    // Puts a player who is no longer on the rocket but still in the air down at the landing spot: gravity held while the exit
    // spline plays, the teleport 300 ms later, gravity given back twice (the Hillsbrad camera helpers: a teleport in the tick of
    // the exit leaves the client stuck). The ride is one way, so the set-down is where it would have ended.
    void SetDownAtFuselight(Player* player)
    {
        HoldInAir(player);
        player->AddDelayedEvent(300, [player]() -> void
        {
            if (!player->IsInWorld() || player->GetVehicle())
                return;

            player->RemoveAurasDueToSpell(VEHICLE_SPELL_PARACHUTE);
            if (ShouldSetDownAtFuselight(player))
            {
                player->SetFallInformation(0, RocketLandingPos.GetPositionZ());
                player->NearTeleportTo(RocketLandingPos);
            }
            ScheduleGravityRestore(player);
        });
    }

    // The client's own red error line, in the client's language (SMSG_DISPLAY_GAME_ERROR)
    void SendRocketRefusal(Player* player, UIErrors error)
    {
        WorldPackets::Misc::DisplayGameError display;
        display.Error = error;
        player->SendDirectMessage(display.Write());
    }

    // Summons the rocket for this player at the launch spot and seats him behind Gobby. Refused without Fuselight, Ho! in the log
    // (the click's own condition; the temporary spell of a declined prompt could otherwise be cast later) or while dead; refused
    // and told (the client's localized error line) farther than 30 yd from The Uncrashable or off map 0 (ERR_OUT_OF_RANGE), in
    // combat (ERR_NOT_IN_COMBAT), on a taxi or already on a vehicle (ERR_CANT_DO_THAT_RIGHT_NOW). The player goes into seat 1
    // first, then Gobby into seat 0 (MoP 3a63d8ea: Legion's Aura::CanStackWith for two ride auras on one vehicle also asks for a
    // free usable seat, and seat 1 is not usable, so a pilot seated first lost his seat to the player). Seating is asynchronous
    // in Legion (VehicleJoinEvent on the next update): the rocket's AI waits for PassengerBoarded and gives up after 2 s.
    void StartRocketRide(Player* player)
    {
        if (!player || !player->IsInWorld() || !player->IsAlive() || !HoldsFuselightHo(player))
            return;

        if (player->GetMapId() != 0 || player->GetExactDist(&RocketLaunchPos) > RocketLaunchRange)
        {
            SendRocketRefusal(player, UIErrors::ERR_OUT_OF_RANGE);
            return;
        }
        if (player->isInCombat())
        {
            SendRocketRefusal(player, UIErrors::ERR_NOT_IN_COMBAT);
            return;
        }
        if (player->GetVehicle() || player->isInFlight())
        {
            SendRocketRefusal(player, UIErrors::ERR_CANT_DO_THAT_RIGHT_NOW);
            return;
        }

        SummonPropertiesEntry const* properties = sSummonPropertiesStore.LookupEntry(SUMMON_PROPERTIES_ROCKET);
        TempSummon* rocket = player->GetMap()->SummonCreature(NPC_UNCRASHABLE_ROCKET, RocketLaunchPos, properties, ROCKET_SUMMON_DURATION, player);
        if (!rocket || !rocket->GetVehicleKit())
        {
            TC_LOG_ERROR("scripts", "zone_badlands_fuselight: could not summon The Uncrashable for %s", player->GetName());
            if (rocket)
                rocket->DespawnOrUnsummon();
            SendRocketRefusal(player, UIErrors::ERR_CANT_DO_THAT_RIGHT_NOW);
            return;
        }

        // The ride is cast triggered (Spell::CheckCast refuses an untriggered ride while mounted): off the mount and out of a
        // form first, as the Bogpaddle Bullet does; VehicleJoinEvent puts the pet away until he gets off
        player->RemoveAurasByType(SPELL_AURA_MOUNTED);
        player->RemoveAurasByType(SPELL_AURA_MOD_SHAPESHIFT);
        player->CastCustomSpell(VEHICLE_SPELL_RIDE_HARDCODED, SPELLVALUE_BASE_POINT0, SEAT_ROCKET_PASSENGER + 1, rocket, true);

        // Gobby: summoned by the rocket and marked as its accessory (as Vehicle::InstallAccessory does), so he goes when he
        // leaves it; seated by the ride spell directly (no spellclick row: 2026_11_30_05 removes UWOW's pair)
        if (TempSummon* pilot = rocket->GetMap()->SummonCreature(NPC_GOBBY_NOZZLEROCKET, *rocket, nullptr, 0, rocket))
        {
            pilot->SetTempSummonType(TEMPSUMMON_MANUAL_DESPAWN);
            pilot->AddUnitTypeMask(UNIT_MASK_ACCESSORY);
            pilot->SetReactState(REACT_PASSIVE);
            pilot->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NON_ATTACKABLE | UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC | UNIT_FLAG_NOT_SELECTABLE);
            // Map::SummonCreature copied the rocket's phase ids (= the rider's, e.g. a paladin's class-hall phase at Light's Hope).
            // The pilot is not owned by a player, so creature phasing rules apply to him: once the rider leaves zone 139 and loses
            // that phase id, the pilot would vanish for him. Without phase ids he counts as unphased and is seen by every player
            // sharing a mask bit; he keeps the rocket's mask (the rider's, always with 0x1).
            pilot->SetPhaseId(std::set<uint32>(), true);
            pilot->SetPhasesInheritedFromPlayer(false);
            pilot->UpdateObjectVisibility();
            pilot->CastCustomSpell(VEHICLE_SPELL_RIDE_HARDCODED, SPELLVALUE_BASE_POINT0, SEAT_ROCKET_PILOT + 1, rocket, true);
        }
        else
            TC_LOG_ERROR("scripts", "zone_badlands_fuselight: could not summon Gobby Nozzlerocket for The Uncrashable of %s", player->GetName());
    }
}

// 87956 - Rocket Ride to Badlands
// The player clicks The Uncrashable 48708 at Light's Hope with Fuselight, Ho! in his log (npc_spellclick_spells 142902 and its
// conditions, 2026_11_30_05); 142902's SHOW_CONFIRMATION_PROMPT aura makes 87956 a temporary spell
// (AuraEffect::HandleShowConfirmationPrompt -> Player::AddTemporarySpell) and the client asks him to confirm; on yes the client
// casts 87956 (castable while mounted, SpellMisc Attributes 0x01000000). Its default summon would board the caster on "any free
// seat", and the rocket's only free usable seat is the pilot's: the summon is replaced by StartRocketRide. The prompt aura goes
// once he is on his way (one tick later, not inside his own cast), taking the temporary spell with it.
// Unknown for playing (U-1): that the 7.3.5 client shows 142902's prompt and casts 87956, also after a decline and a second
// click. Fallback: spellclick (48708, 87956) with the two condition rows re-keyed to 87956 (MoP's way); this script handles
// 87956 either way.
class spell_badlands_rocket_ride_to_badlands : public SpellScript
{
    PrepareSpellScript(spell_badlands_rocket_ride_to_badlands);

    void HandleSummon(SpellEffIndex effIndex)
    {
        PreventHitDefaultEffect(effIndex);

        Player* player = GetCaster() ? GetCaster()->ToPlayer() : nullptr;
        if (!player)
            return;

        player->AddDelayedEvent(1, [player]() -> void
        {
            if (player->IsInWorld())
                player->RemoveAurasDueToSpell(SPELL_ROCKET_RIDE_PROMPT);
        });

        StartRocketRide(player);
    }

    void Register() override
    {
        OnEffectHit += SpellEffectFn(spell_badlands_rocket_ride_to_badlands::HandleSummon, EFFECT_0, SPELL_EFFECT_SUMMON);
    }
};

// 142902 - Rocket Ride to Badlands (the spellclick of The Uncrashable 48708: the prompt aura, infinite duration)
// A player who answers "no" keeps the aura and the temporary 87956; the next click would only refresh that aura, and the client
// may raise the prompt only when the aura is newly applied. So before each click's cast any 142902 already on him goes (taking
// the temporary spell with it) and the cast applies it anew. Ours.
class spell_badlands_rocket_ride_prompt : public SpellScript
{
    PrepareSpellScript(spell_badlands_rocket_ride_prompt);

    void HandleBeforeCast()
    {
        if (Unit* caster = GetCaster())
            caster->RemoveAurasDueToSpell(SPELL_ROCKET_RIDE_PROMPT);
    }

    void Register() override
    {
        BeforeCast += SpellCastFn(spell_badlands_rocket_ride_prompt::HandleBeforeCast);
    }
};

/*######
## 48766 - The Uncrashable (the flying rocket, summoned by StartRocketRide)
##
## What the player sees (sourced: Wowhead comments of 27762, 48708, 48766, 48837 and the wiki; MoP dossier fuselight F-27762-1
## and Second pass 2): a rocket appears beside The Uncrashable with Gobby Nozzlerocket at the controls and him behind; he cannot
## get off; after 2 s it lifts over the walls of Light's Hope and flies south for about five minutes, speeding up in bursts
## between zones, and sets him down by Eddie Flofizzle at Fuselight-by-the-Sea, facing him. Nobody can shoot it down (unit flags
## 770, 2026_11_30_05; set again here). Nothing credits: 27762 is complete on accept and handed in at Eddie. Abandoning the quest
## on the way changes nothing. One way.
## Ours: the route and speeds, the landing and the turn to Eddie, the trail, the early ends (a rider who leaves the rocket in the
## air for any reason but logout is set down at the landing spot; one who logs out in flight logs in there:
## player_badlands_uncrashable).
##
## Legion's code paths (each read in this tree; the same as the landed Bogpaddle Bullet, zone_burning_steppes_vigil.cpp):
## - Map::SummonCreature with SummonProperties 161 (Control 4, vehicle) makes a Minion owned by the player; it takes his phase
##   mask and phase ids and his faction (TempSummon::InitStats, vehicle with an owner).
## - Unit::_ExitVehicle despawns a minion vehicle 200 ms after its owner gets off, whatever the reason, and asks this AI's
##   CalcExitVehiclePos for the exit spot; an accessory passenger is unsummoned 2 s after it leaves.
## - Seat 9199 has no CAN_ENTER_OR_EXIT (7.3.5 VehicleSeat): the rider cannot leave by himself; nothing is on an action bar.
## - Creature::UpdateMovementFlags turns gravity back on for a creature without a Flight row: 48766 gets one
##   (creature_template_movement, 2026_11_30_05) and KeepAloft.
## - Flying uncompressed splines (MoveSmoothFlyPath) are not packed as offsets, so a long leg is drawn where it is; one spline per
##   run of points with the same rate, the speed set before each (MOVE_FLIGHT); legs up to 263 yd.
## - CreatureAI has no Unsummoned hook: the 900 s running out uninstalls the vehicle, which takes the rider off (PassengerBoarded
##   false), and that path sets him down.
######*/
struct npc_badlands_uncrashable_rocket : public VehicleAI
{
    explicit npc_badlands_uncrashable_rocket(Creature* creature) : VehicleAI(creature) { }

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
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NON_ATTACKABLE | UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);
        KeepAloft(me);
        me->setActive(true);   // 12 000 yd across many grids: keep them loaded around the rocket

        _events.ScheduleEvent(EVENT_ROCKET_NO_RIDER, 2000);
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
                // On his way: the prompt aura (and its temporary 87956) goes, should the delayed removal of the cast have missed it
                rider->RemoveAurasDueToSpell(SPELL_ROCKET_RIDE_PROMPT);
                _events.CancelEvent(EVENT_ROCKET_NO_RIDER);
                _events.ScheduleEvent(EVENT_ROCKET_TAKE_OFF, 2000);
                _events.ScheduleEvent(EVENT_ROCKET_CHECK, 1000);
            }
            return;
        }

        // Off the rocket. Unit::_ExitVehicle does not reset the fall information: start it at the ground he is put on
        rider->SetFallInformation(0, _arrived ? RocketLandingPos.GetPositionZ() : rider->GetPositionZ());
        rider->RemoveAurasDueToSpell(VEHICLE_SPELL_PARACHUTE);

        // End is taking him off (landing, timeout): nothing more to do
        if (_done)
            return;

        // Left early (the summon ran out, a teleport, logout, death): End sets him down unless he is logging out
        End(true);
    }

    // Unit::_ExitVehicle asks here for every exit: at the landing the rider steps off by the dock facing Eddie; in the air he
    // stays where the rocket is and SetDownAtFuselight takes him down
    void CalcExitVehiclePos(Position& pos) override
    {
        if (!_arrived)
            return;

        pos.Relocate(RocketLandingPos);
        if (Creature* eddie = me->FindNearestCreature(NPC_EDDIE_FLOFIZZLE, 15.0f, true))
            pos.SetOrientation(pos.GetAngle(eddie));
    }

    // The rider never charms it (seat 9199 has no control), but CreatureAI's would swap this AI out
    void OnCharmed(bool /*apply*/) override { }

    void JustDied(Unit* /*killer*/) override
    {
        End();
    }

    void MovementInform(uint32 type, uint32 id) override
    {
        if (type != EFFECT_MOTION_TYPE || id != POINT_ROCKET_LEG || _done)
            return;

        // Not inside MovementInform (the motion master is finalizing the spline): the next leg runs from UpdateAI
        _events.ScheduleEvent(EVENT_ROCKET_NEXT_LEG, 1);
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
                case EVENT_ROCKET_NO_RIDER:
                    TC_LOG_ERROR("scripts", "npc_badlands_uncrashable_rocket: the rider %s did not board; the rocket goes", _playerGUID.ToString().c_str());
                    if (Player* player = GetRider())
                        if (player->IsInWorld())
                            SendRocketRefusal(player, UIErrors::ERR_CANT_DO_THAT_RIGHT_NOW);
                    End();
                    return;
                case EVENT_ROCKET_TAKE_OFF:
                    TakeOff();
                    break;
                case EVENT_ROCKET_NEXT_LEG:
                    NextLeg();
                    break;
                case EVENT_ROCKET_CHECK:
                {
                    Player* player = GetRider();
                    if (!player || !player->IsInWorld() || !player->IsAlive() || player->GetVehicleBase() != me)
                    {
                        End();
                        return;
                    }
                    _events.ScheduleEvent(EVENT_ROCKET_CHECK, 1000);
                    break;
                }
                case EVENT_ROCKET_TIMEOUT:
                    TC_LOG_ERROR("scripts", "npc_badlands_uncrashable_rocket: the ride of %s did not reach Fuselight in time", _playerGUID.ToString().c_str());
                    End();
                    return;
                case EVENT_ROCKET_LANDED:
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
    // Fuselight, as if the one-way ride had happened), until the landing (player_badlands_uncrashable)
    bool IsCarryingInTheAir() const { return _boarded && !_arrived && !_done; }

private:
    Player* GetRider() const
    {
        return ObjectAccessor::GetPlayer(*me, _playerGUID);
    }

    void TakeOff()
    {
        DoCast(me, SPELL_ROCKET_TRAIL, true);

        // Failsafe: should a leg never report its end, the ride ends 30 s after it should have arrived
        float seconds = 0.0f;
        Position prev = me->GetPosition();
        for (RocketRoutePoint const& point : RocketRoute)
        {
            Position const next(point.X, point.Y, point.Z);
            seconds += prev.GetExactDist(&next) / (point.Rate * 7.0f);
            prev = next;
        }
        _events.ScheduleEvent(EVENT_ROCKET_TIMEOUT, uint32(seconds * IN_MILLISECONDS) + 30 * IN_MILLISECONDS);

        _next = 0;
        NextLeg();
    }

    // One spline per run of route points with the same rate (the spline's first point is the rocket's own position)
    void NextLeg()
    {
        if (_next >= RocketRouteSize)
        {
            Land();
            return;
        }

        float const rate = RocketRoute[_next].Rate;
        std::vector<G3D::Vector3> path;
        path.emplace_back(me->GetPositionX(), me->GetPositionY(), me->GetPositionZ());
        while (_next < RocketRouteSize && RocketRoute[_next].Rate == rate)
        {
            path.emplace_back(RocketRoute[_next].X, RocketRoute[_next].Y, RocketRoute[_next].Z);
            ++_next;
        }

        KeepAloft(me);
        me->SetSpeed(MOVE_FLIGHT, rate);
        me->SetSpeed(MOVE_RUN, rate);
        me->GetMotionMaster()->Clear();
        me->GetMotionMaster()->MoveSmoothFlyPath(POINT_ROCKET_LEG, path.data(), path.size());
    }

    // Landed: turn to Eddie Flofizzle (the passenger turns with the rocket), the rider steps off 1.5 s later
    void Land()
    {
        _arrived = true;
        me->StopMoving();
        if (Creature* eddie = me->FindNearestCreature(NPC_EDDIE_FLOFIZZLE, 15.0f, true))
            me->SetFacingTo(me->GetAngle(eddie));
        _events.ScheduleEvent(EVENT_ROCKET_LANDED, 1500);
    }

    // Every end: the rider off (landed: onto the ground by the dock; early: set down at the landing spot unless he is logging
    // out), the pilot and the rocket gone. Taking the rider off calls PassengerBoarded(false), which comes back with riderLeaving.
    void End(bool riderLeaving = false)
    {
        if (_done)
            return;

        _done = true;
        _events.Reset();

        if (Player* player = GetRider())
        {
            bool const riding = player->GetVehicleBase() == me;
            if (!_arrived && (riding || riderLeaving) && ShouldSetDownAtFuselight(player))
            {
                TC_LOG_DEBUG("scripts", "npc_badlands_uncrashable_rocket: the ride of %s ended early at %.1f %.1f %.1f, setting down at Fuselight",
                    player->GetName(), player->GetPositionX(), player->GetPositionY(), player->GetPositionZ());
                SetDownAtFuselight(player);
            }

            if (!riderLeaving && riding)
                player->ExitVehicle();
        }

        if (Vehicle* kit = me->GetVehicleKit())
            if (Unit* pilot = kit->GetPassenger(SEAT_ROCKET_PILOT))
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
// the same with a route test): he logs in at the landing spot by Eddie, as if the ride had ended there. Decided at logout on the
// map thread, where the vehicle is known; applied with Relocate in OnLoadFromDB, before the client is told where he is (world
// thread: only the player and this set are touched).
// A ride cut by a server shutdown or crash leaves no record: as MoP's fallback, a player who is not recorded is set down at the
// landing spot too when he logs in where only the rocket could have left him: IsInRocketAir (map 0, no mount, flight or
// mounted-flight aura, Fuselight, Ho! in the log, within 40 yd of the route, more than 45 yd from the launch spot) AND more than
// 15 yd above the ground or water under him (vmaps counted, so a roof or a bridge is ground; no ground within the height search
// counts as high). The last legs pass 18-45 yd above the sea by the dock (MoP review W2): the 15 yd rule and the quest filter keep
// swimmers there out. Threads: CMSG_PLAYER_LOGIN is PROCESS_THREADUNSAFE, so OnLogin runs on the world thread while the player's
// map may already be updating him: OnLogin only queues the check on the player (Unit::AddDelayedEvent, whose queue is locked for
// adds from other threads); Player::Update runs it on the map thread, where the height query and the set-down are safe.
class player_badlands_uncrashable : public PlayerScript
{
public:
    player_badlands_uncrashable() : PlayerScript("player_badlands_uncrashable") { }

    void OnLogout(Player* player) override
    {
        Unit* base = player->GetVehicleBase();
        Creature* rocket = base ? base->ToCreature() : nullptr;
        if (!rocket || rocket->GetEntry() != NPC_UNCRASHABLE_ROCKET || !rocket->IsAIEnabled)
            return;

        npc_badlands_uncrashable_rocket const* ai = dynamic_cast<npc_badlands_uncrashable_rocket const*>(rocket->AI());
        if (!ai || !ai->IsCarryingInTheAir())
            return;

        TC_LOG_DEBUG("scripts", "player_badlands_uncrashable: %s logged out on The Uncrashable", player->GetName());

        std::lock_guard<std::mutex> guard(RocketSetDownLock);
        RocketSetDowns.insert(player->GetGUID());
    }

    void OnLoadFromDB(Player* player) override
    {
        bool recorded;
        {
            std::lock_guard<std::mutex> guard(RocketSetDownLock);
            recorded = RocketSetDowns.erase(player->GetGUID()) != 0;
        }

        if (!recorded || !player->IsAlive() || player->GetMapId() != 0)
            return;

        TC_LOG_DEBUG("scripts", "player_badlands_uncrashable: %s logged out on the rocket at %.1f %.1f %.1f, setting them down at Fuselight",
            player->GetName(), player->GetPositionX(), player->GetPositionY(), player->GetPositionZ());
        player->Relocate(RocketLandingPos.GetPositionX(), RocketLandingPos.GetPositionY(), RocketLandingPos.GetPositionZ(), RocketLandingPos.GetOrientation());
        player->SetFallInformation(0, RocketLandingPos.GetPositionZ());
        // LoadFromDB stored the recall position at the saved spot
        player->SaveRecallPosition();
    }

    // The crash fallback (no record), and the prompt aura's clean-up. World thread here: only queue the work onto the player's
    // map thread
    void OnLogin(Player* player) override
    {
        // 142902 never expires (DurationIndex 21) and is saved with the player: one who declined the prompt would carry it, and
        // its temporary 87956, through every logout, also after 27762 is done, and might be prompted again at login. It goes at
        // login, on any map (checked on the map thread); the next click on The Uncrashable puts it back.
        player->AddDelayedEvent(1, [player]() -> void
        {
            if (player->IsInWorld() && player->HasAura(SPELL_ROCKET_RIDE_PROMPT))
                player->RemoveAurasDueToSpell(SPELL_ROCKET_RIDE_PROMPT);
        });

        if (player->GetMapId() != 0)
            return;

        // The next Player::Update: before the client, still loading, can have moved or fallen
        player->AddDelayedEvent(1, [player]() -> void
        {
            // Map thread (Player::Update)
            if (!player->IsInWorld() || !player->IsAlive() || player->GetMapId() != 0 || player->GetVehicle() || player->isInFlight()
                || player->IsBeingTeleported() || !IsInRocketAir(player))
                return;

            float const below = player->GetMap()->GetWaterOrGroundLevel(player->GetPhases(), player->GetPositionX(), player->GetPositionY(),
                player->GetPositionZ());
            if (player->GetPositionZ() <= below + 15.0f)
                return;

            TC_LOG_DEBUG("scripts", "player_badlands_uncrashable: %s logged in on The Uncrashable's route at %.1f %.1f %.1f (ground %.1f), setting them down at Fuselight",
                player->GetName(), player->GetPositionX(), player->GetPositionY(), player->GetPositionZ(), below);
            HoldInAir(player);
            player->SetFallInformation(0, RocketLandingPos.GetPositionZ());
            player->NearTeleportTo(RocketLandingPos);
            ScheduleGravityRestore(player);
        });
    }
};

void AddSC_badlands_fuselight()
{
    RegisterCreatureAI(npc_badlands_blam_turret);
    RegisterSpellScript(spell_badlands_rocket_ride_prompt);
    RegisterSpellScript(spell_badlands_rocket_ride_to_badlands);
    RegisterCreatureAI(npc_badlands_uncrashable_rocket);
    new player_badlands_uncrashable();
}
