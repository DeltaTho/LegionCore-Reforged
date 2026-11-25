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

// Western Plaguelands: shared sparring code (see internal notes plan.md).
//
// Andorhal's battles are perpetual: the Scourge and the Horde and Alliance soldiers swing at each other without end until a
// player joins in (Wowhead, The Battle for Andorhal 27159: "set not to deal damage to them beyond ~80% of their life ... in
// perpetual conflict until a player or abomination breaks this up"; the user confirmed MoP's version). Legion has no
// NPC-damage cap (no creature_sparring table, no static flag), so the cap is an AI damage hook: a creature never takes a blow
// from a creature nobody plays that would bring it below a share of its health (85 %, MoP's creature_sparring value for these
// entries). Damage from players, their pets, guardians, totems, vehicles and summons is never touched: a player's blows kill as
// usual and give the kill credit (Legion credits a kill with any player damage). Creatures don't regenerate in combat, so two
// sparring creatures stay at the floor and keep swinging (Legion drops a creature's combat only when it can't reach its target
// or the target leaves its leash from home; both stand at home here).
//
// How to use it (scope B's second battle, or any other fight):
//   - Data only: give the entry `AIName = 'SmartAI'` and `ScriptName = 'npc_wpl_andorhal_sparring'` (registered once, in
//     zone_wpl_andorhal_first.cpp; never register it again). Its smart_scripts rows keep running (the AI is a SmartAI); only
//     the cap is added.
//   - An AI of your own that also spars: derive from WplSparringAI (a SmartAI) and, if you override DamageTaken, call
//     WplSparringAI::DamageTaken from it; or call WplSparring::CapNpcDamage(me, attacker, damage) from any AI's DamageTaken.
//   - Another floor: WplSparringAI(creature, 60) or CapNpcDamage(me, attacker, damage, 60).
// The two sides must also be able to fight at all (Legion's CvC rule, Unit::_IsValidAttackTarget: one hostile to the other,
// e.g. FactionTemplate 1988 for the Scourge), and should share their phase id so they see nothing else (a creature with a phase
// id doesn't see unphased creatures, WorldObject::InSamePhaseId).

#ifndef WPL_SPARRING_H
#define WPL_SPARRING_H

#include "SmartAI.h"
#include "TemporarySummon.h"
#include "ObjectAccessor.h"

namespace WplSparring
{
    // MoP's creature_sparring value for Andorhal (the Wowhead comment says "~80%")
    uint8 const DefaultFloorPct = 85;

    // A unit nobody plays: neither it nor anything up its charmer / owner / summoner chain is a player or player-controlled (a
    // player's pet, guardian, totem, vehicle, charmed unit, summon, and whatever those summon in turn). Bounded walk: a broken
    // or circular chain counts as an NPC after a few links.
    inline bool IsNpc(Unit const* unit)
    {
        for (uint8 depth = 0; unit && depth < 8; ++depth)
        {
            if (unit->GetCharmerOrOwnerPlayerOrPlayerItself() || unit->IsControlledByPlayer())
                return false;

            Unit const* next = nullptr;
            if (ObjectGuid const guid = unit->GetCharmerOrOwnerGUID())
                next = ObjectAccessor::GetUnit(*unit, guid);
            if (!next)
                if (TempSummon const* summon = unit->ToTempSummon())
                {
                    if (summon->GetSummonerGUID().IsPlayer())
                        return false;
                    next = summon->GetSummoner();
                }
            if (next == unit)
                break;
            unit = next;
        }

        return true;
    }

    // Lowers `damage` from a creature nobody plays so that the victim keeps at least floorPct % of its health. The blow still
    // lands (a partial or 0 hit); once the victim is below the floor (a player hit it), every NPC blow does 0.
    inline void CapNpcDamage(Unit const* victim, Unit const* attacker, uint32& damage, uint8 floorPct = DefaultFloorPct)
    {
        if (!damage || !victim || !IsNpc(attacker))
            return;

        uint64 const floor = victim->CountPctFromMaxHealth(floorPct);
        uint64 const health = victim->GetHealth();
        if (health <= floor)
            damage = 0;
        else if (damage >= health || health - damage < floor)   // compared before subtracting: uint64 would wrap
            damage = uint32(health - floor);
    }
}

// A SmartAI with the cap: the entry's smart_scripts rows keep running.
struct WplSparringAI : public SmartAI
{
    explicit WplSparringAI(Creature* creature, uint8 floorPct = WplSparring::DefaultFloorPct) : SmartAI(creature), _floorPct(floorPct) { }

    void DamageTaken(Unit* attacker, uint32& damage, DamageEffectType dmgType) override
    {
        WplSparring::CapNpcDamage(me, attacker, damage, _floorPct);
        SmartAI::DamageTaken(attacker, damage, dmgType);
    }

private:
    uint8 _floorPct;
};

#endif
