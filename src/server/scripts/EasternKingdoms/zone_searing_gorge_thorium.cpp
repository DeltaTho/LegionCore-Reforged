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

// Searing Gorge: Thorium Point and the Iron Summit (the Furnace Flasks).

#include "ScriptMgr.h"
#include "SpellScript.h"
#include "Creature.h"
#include "Log.h"

/*######
## Heat That Just Don't Quit (27981)
######*/

enum FurnaceFlask
{
    SPELL_FILL_FURNACE_FLASK                    = 88418,    // Furnace Flasks 62826 on use: eff0 DUMMY on the target, eff1 CREATE_ITEM 62827
    SPELL_SHRINK                                = 42824     // "Result: Shrink": MOD_SCALE -25 %, no duration (7.3.5 as 5.4.8)
};

// 88418 - Fill Furnace Flask. Which targets are valid is the spell's conditions' (a living Blazing, Inferno or Magma Elemental or
// Rasha'krak; anything else: "Invalid target"). This script adds what the players saw: the sampled elemental shrinks ("It will shrink
// down to fun-size", wiki; Wowhead 2012-08-19 "if you see the mobs shrink"). The shrink is only the look of a sampled elemental: it
// never refuses another fill, so one living elemental gives as many flasks as the player wants. That is ours (MoP 92361ae1, the
// user's less-grindy rule): the sources have many flasks from one elemental after it resets (2012-09-02 [+22]; 2011-03-20 "spam
// the bottle on him 10 times" on Rasha'krak) and a shrunken one refused (2010-12-04 reply). The shrink spell is ours too: nothing on
// disk names retail's.
// The player adds the shrink (42824 targets its caster, so it is added, not cast). Legion's evade removes every aura but vehicle
// control (CreatureAI::_EnterEvadeMode, SmartAI and the generic AI alike), so the elemental is full size again after a reset; death
// and despawn end it too. An elemental already shrunk is not shrunk again.
class spell_searing_gorge_fill_furnace_flask : public SpellScript
{
    PrepareSpellScript(spell_searing_gorge_fill_furnace_flask);

    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_SHRINK });
    }

    void HandleShrink(SpellEffIndex /*effIndex*/)
    {
        Unit* caster = GetCaster();
        Creature* elemental = GetHitCreature();
        if (!caster || !elemental || !elemental->IsAlive())
            return;

        if (!elemental->HasAura(SPELL_SHRINK))
            caster->AddAura(SPELL_SHRINK, elemental);

        TC_LOG_DEBUG("scripts", "Searing Gorge: %s filled a Furnace Flask from %s (entry %u)",
            caster->GetName(), elemental->GetName(), elemental->GetEntry());
    }

    void Register() override
    {
        OnEffectHitTarget += SpellEffectFn(spell_searing_gorge_fill_furnace_flask::HandleShrink, EFFECT_0, SPELL_EFFECT_DUMMY);
    }
};

void AddSC_searing_gorge_thorium()
{
    RegisterSpellScript(spell_searing_gorge_fill_furnace_flask);
}
