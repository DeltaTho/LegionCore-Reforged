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
#include "ObjectAccessor.h"
#include "Player.h"
#include "TemporarySummon.h"
#include "Vehicle.h"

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

void AddSC_badlands_fuselight()
{
    RegisterCreatureAI(npc_badlands_blam_turret);
}
