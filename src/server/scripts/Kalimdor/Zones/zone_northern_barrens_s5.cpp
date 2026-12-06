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

/* Northern Barrens, caravans: Face Smash (96792) on the Head Caravan Kodo 34577 (13975) and the Master Caravan Kodo 52314 (29111);
   the lead caravan kodos 34430 (13949), 34577 (13975), 52209 (29109) and 52314 (29111) keep walking while their rider fights */

#include "ScriptMgr.h"
#include "SpellScript.h"
#include "SpellInfo.h"
#include "SpellMgr.h"
#include "Unit.h"
#include "Creature.h"
#include "Player.h"
#include "GridNotifiers.h"
#include "GridNotifiersImpl.h"
#include "CellImpl.h"
#include "SmartAI.h"
#include "Vehicle.h"
#include <list>

/*######
## npc_nb_caravan_kodo: the lead kodo of the four caravan rides (34430, 34577, 52209, 52314)
##
## What the player should see: the caravan keeps rolling while the raiders attack and while the player shoots back; the
## lead kodo neither halts nor turns back, so the pack kodo and the carts behind it stay in line. Sources: Rocco's 13975
## text ("Don't stop for nothing, <name>"), Wowhead 13975 ("caravan gets safely to Xroads").
## Ours: the mechanism. SmartAI holds the next waypoint while the creature is in combat (SmartAI::UpdatePath) and on the
## evade walks an escort back to where the fight began (ReturnToLastOOCPos). A kodo with a player aboard got into combat
## every time a raider struck it, and every time its rider attacked (Unit::SetInCombatState passes combat on to the
## player's charmed vehicle through m_Controlled). While a player rides, this AI drops the kodo's own combat state before
## the SmartAI update, takes no attack of its own and skips the evade; the smart_scripts rows of the entry keep running.
## The kodos already take no damage (SET_INVINCIBILITY_HP_LEVEL 100 %), so nothing is lost by ignoring the fight.
######*/

struct npc_nb_caravan_kodo : public SmartAI
{
    explicit npc_nb_caravan_kodo(Creature* creature) : SmartAI(creature) { }

    bool CarriesPlayer() const
    {
        if (Vehicle* kit = me->GetVehicleKit())
            for (auto const& seat : kit->Seats)
                if (seat.second.Passenger.Guid.IsPlayer())
                    return true;
        return false;
    }

    void LeaveCombat()
    {
        if (me->getVictim())
            me->AttackStop();
        if (me->isInCombat())
            me->ClearInCombat();
    }

    void UpdateAI(uint32 diff) override
    {
        if ((me->isInCombat() || me->getVictim()) && CarriesPlayer())
            LeaveCombat();
        SmartAI::UpdateAI(diff);
    }

    void AttackStart(Unit* who) override
    {
        if (CarriesPlayer())
            return;
        SmartAI::AttackStart(who);
    }

    void EnterEvadeMode() override
    {
        if (CarriesPlayer())
        {
            LeaveCombat();
            return;
        }
        SmartAI::EnterEvadeMode();
    }
};

/*######
## 96792 Face Smash: the kodo's second button on rides 2 and 4
##
## What the player should see: pressed next to a Burning Blade raider, the raider takes the blow and (it is 484 % of his
## health on 7.3.5) dies; one who survives it is knocked off his mount. With no raider in reach the button says "Out of range".
## Sources: 96792's tooltip ("Smash a nearby Burning Blade Raider in the face"), 96806 Hit Raider in the Face effect 1 in the
## 7.3.5 DB2 (SPELL_EFFECT_DAMAGE_FROM_MAX_HEALTH_PCT, 484), MoP 6cb90684 (damage first, then the knock-off).
## Ours: the 10 yd reach (as MoP), the raider entries per ride, the 8/5 knock-back.
##
## Mounted raiders only: 96806 hits TARGET_UNIT_PASSENGER_0 of the unit Face Smash picks, i.e. the rider sitting on a
## mount (retail's wolves were vehicles), so on retail a raider on foot, or one already knocked off, could not be smashed.
## Legion's raiders ride an aura mount (6654) or a template mount (52386: 17719), so the script asks for a mount display.
## A raider on foot (52338, or one knocked off) takes Shoot instead.
##
## The DB2 aims effect 0 at TARGET_UNIT_NEARBY_ENTRY with range 0 (Self Only), which Spell::SearchNearbyTarget can never
## satisfy (dist < 0); SpellMgr.cpp retargets effect 0 of this one spell to the caster (no change to other spells or to
## vehicles). The caster is the player: 96792 has SPELL_ATTR6_CAST_BY_CHARMER and the player charms the kodo from seat 0.
## 96806's own targets are vehicle passengers (96), and Legion's raiders ride an aura or template mount, not a vehicle, so
## the script deals 96806's damage itself instead of casting it.
######*/

enum NorthernBarrensFaceSmash
{
    SPELL_FACE_SMASH                = 96792,
    SPELL_HIT_RAIDER_IN_THE_FACE    = 96806,
    SPELL_RAIDER_HIDDEN             = 65050,   // the raiders' hiding aura until a caravan reveals them

    NPC_BURNING_BLADE_RAIDER        = 34594,   // ride 2 (13975), Brown Wolf 6654 aura mount
    NPC_BURNING_BLADE_ATTACKER      = 52338,   // ride 4 (29111)
    NPC_BURNING_BLADE_WOLF_RIDER    = 345940,  // ride 4 (29111), Legion's hidden wolf riders on route 52314, 6654 aura mount
    NPC_BURNING_BLADE_WINDRIDER     = 52386,   // ride 4 (29111), template mount
};

static float const FACE_SMASH_REACH = 10.0f;
static int32 const FACE_SMASH_DEFAULT_PCT = 484;

class spell_nb_face_smash : public SpellScript
{
    PrepareSpellScript(spell_nb_face_smash);

    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return sSpellMgr->GetSpellInfo(SPELL_HIT_RAIDER_IN_THE_FACE) != nullptr;
    }

    // The player who swings: the caster itself (CAST_BY_CHARMER), or the kodo's charmer if the cast came from the kodo
    Unit* Attacker() const
    {
        Unit* caster = GetCaster();
        if (!caster)
            return nullptr;
        if (caster->IsPlayer())
            return caster;
        if (Player* player = caster->GetCharmerOrOwnerPlayerOrPlayerItself())
            return player;
        return caster;
    }

    Creature* FindRaider() const
    {
        Unit* attacker = Attacker();
        if (!attacker)
            return nullptr;

        Creature* best = nullptr;
        float bestDist = FACE_SMASH_REACH + 1.0f;
        for (uint32 entry : { NPC_BURNING_BLADE_RAIDER, NPC_BURNING_BLADE_ATTACKER, NPC_BURNING_BLADE_WOLF_RIDER, NPC_BURNING_BLADE_WINDRIDER })
        {
            std::list<Creature*> candidates;
            attacker->GetCreatureListWithEntryInGrid(candidates, entry, FACE_SMASH_REACH);
            for (Creature* raider : candidates)
            {
                if (!raider->IsAlive() || raider->HasAura(SPELL_RAIDER_HIDDEN) || !attacker->IsValidAttackTarget(raider))
                    continue;
                if (!raider->GetMountID())   // only a raider still in the saddle (see the note above)
                    continue;
                float dist = attacker->GetDistance(raider);
                if (dist > FACE_SMASH_REACH || dist >= bestDist)
                    continue;
                best = raider;
                bestDist = dist;
            }
        }
        return best;
    }

    SpellCastResult CheckCast()
    {
        return FindRaider() ? SPELL_CAST_OK : SPELL_FAILED_OUT_OF_RANGE;
    }

    void HandleCast()
    {
        Unit* attacker = Attacker();
        Creature* raider = FindRaider();
        if (!attacker || !raider)
            return;

        SpellInfo const* hitInfo = sSpellMgr->GetSpellInfo(SPELL_HIT_RAIDER_IN_THE_FACE);
        if (!hitInfo)
            return;

        int32 pct = FACE_SMASH_DEFAULT_PCT;
        if (SpellEffectInfo const* effect = hitInfo->GetEffect(EFFECT_1))
            if (effect->Effect == SPELL_EFFECT_DAMAGE_FROM_MAX_HEALTH_PCT)
                pct = effect->CalcValue(attacker);

        // Damage first: a raider killed in the saddle leaves it through his death; dismounting first and then dying in the
        // same update is what left MoP's bodies in the saddle (6cb90684)
        SpellNonMeleeDamage hit(attacker, raider, hitInfo->Id, hitInfo->GetSpellXSpellVisualId(attacker, raider), hitInfo->GetSchoolMask());
        attacker->CalculateSpellDamageTaken(&hit, float(raider->CountPctFromMaxHealth(pct, attacker)), hitInfo, 1 << EFFECT_1);
        attacker->DealDamageMods(hit.target, hit.damage, &hit.absorb, hitInfo);
        attacker->SendSpellNonMeleeDamageLog(&hit);
        attacker->DealSpellDamage(&hit, false);

        if (raider->IsAlive())
        {
            raider->RemoveAurasByType(SPELL_AURA_MOUNTED);
            raider->Dismount();
            raider->KnockbackFrom(attacker->GetPositionX(), attacker->GetPositionY(), 8.0f, 5.0f);
        }
    }

    void Register() override
    {
        OnCheckCast += SpellCheckCastFn(spell_nb_face_smash::CheckCast);
        OnCast += SpellCastFn(spell_nb_face_smash::HandleCast);
    }
};

void AddSC_northern_barrens_s5()
{
    RegisterSpellScript(spell_nb_face_smash);
    RegisterCreatureAI(npc_nb_caravan_kodo);
}
