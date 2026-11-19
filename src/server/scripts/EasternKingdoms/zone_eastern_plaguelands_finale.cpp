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

// Eastern Plaguelands: the Plaguewood and the finale (Scourged Mass, The Corpsebeasts, Gidwin's Fate Revealed).

#include "ScriptMgr.h"
#include "ScriptedCreature.h"
#include "SpellScript.h"

/*######
## Scourged Mass (27528)
######*/

enum ScourgedMass
{
    NPC_OVERSTUFFED_GOLEM                       = 45851,
    SPELL_BURN_CORPSE                           = 85555
};

// Burn Corpse's reach (SpellRange 141: 7 yd)
float const BurnCorpseRange = 7.0f;
// The burnt corpse is gone this long after the fire (ours, as MoP)
uint32 const BurntCorpseDespawnMs = 5 * IN_MILLISECONDS;

// 85555 - Burn Corpse (Kevin Frost's Crusader's Torch 61369)
// "Kill Overstuffed Golems, then use the torch on their corpses." Effect 0 puts the fire on the nearest Overstuffed Golem within
// 7 yd that is dead and not burning yet (conditions 13/1/85555), effect 1 is the credit (KILL_CREDIT2 45911 on the caster, which
// Legion gives to the caster's group: Spell::EffectKillCredit -> RewardPlayerAndGroupAtEvent). Legion fails the whole cast when
// effect 0 finds no such corpse at the end of the cast (Spell::SelectImplicitNearbyTargets: BAD_IMPLICIT_TARGETS, finish), so the
// credit never comes without a corpse; the torch is refused beforehand with no corpse in reach, so the cast time is not spent for
// nothing. Once per corpse: a burning corpse is not a target (the burn aura is death-persistent), and it is gone 5 s later.
class spell_epl_burn_corpse : public SpellScript
{
    PrepareSpellScript(spell_epl_burn_corpse);

    SpellCastResult CheckCorpse()
    {
        Unit* caster = GetCaster();
        std::list<Creature*> golems;
        caster->GetCreatureListWithEntryInGrid(golems, NPC_OVERSTUFFED_GOLEM, BurnCorpseRange + 10.0f);
        for (Creature* golem : golems)
            if (!golem->IsAlive() && !golem->HasAura(SPELL_BURN_CORPSE) && caster->IsWithinDistInMap(golem, BurnCorpseRange))
                return SPELL_CAST_OK;
        return SPELL_FAILED_NO_VALID_TARGETS;
    }

    // MoP did this with a SmartAI row on the golem; Legion's golem keeps its generic AI (its Mighty Blow), which SmartAI would silence
    void DespawnBurntCorpse(SpellEffIndex /*effIndex*/)
    {
        if (Creature* golem = GetHitCreature())
            if (golem->GetEntry() == NPC_OVERSTUFFED_GOLEM && !golem->IsAlive())
                golem->DespawnOrUnsummon(BurntCorpseDespawnMs);
    }

    void Register() override
    {
        OnCheckCast += SpellCheckCastFn(spell_epl_burn_corpse::CheckCorpse);
        OnEffectHitTarget += SpellEffectFn(spell_epl_burn_corpse::DespawnBurntCorpse, EFFECT_0, SPELL_EFFECT_APPLY_AURA);
    }
};

void AddSC_eastern_plaguelands_finale()
{
    RegisterSpellScript(spell_epl_burn_corpse);
}
