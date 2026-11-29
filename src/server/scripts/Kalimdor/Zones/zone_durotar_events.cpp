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

/* Durotar: Lazy Peons, Thonk's telescopes, Felblood demon form */

#include "ScriptMgr.h"
#include "ScriptedCreature.h"
#include "SpellScript.h"
#include "SpellAuras.h"
#include "SpellAuraEffects.h"

/*######
## The Burning Blade (25232): Felblood demon form
######*/

enum Felblood
{
    SPELL_FELBLOOD                  = 80174,
    SPELL_FEL_INFUSED               = 77647,
    FELBLOOD_STACKS_FOR_DEMON_FORM  = 5
};

// Five Felblood stacks (from any Burning Blade, whichever entry cast them, alive or dying; summed over casters:
// Unit::GetAuraCount) turn the target, player or pet, into a demon: the stacks go and Fel-Infused takes them (transform to
// 41787 Metamorphosis, 5 % health every 3 s, +25 % critical strike, 60 s: DB2). Run from the target's own delayed-event queue
// (Unit::Update), outside the aura code that added the stack.
static void CheckFelInfused(Unit* target)
{
    // Players and what they control (pets) only: the sources speak of the player and his pet
    if (target->GetTypeId() != TYPEID_PLAYER && !target->IsControlledByPlayer())
        return;

    if (!target->IsInWorld() || !target->IsAlive() || target->HasAura(SPELL_FEL_INFUSED))
        return;

    if (target->GetAuraCount(SPELL_FELBLOOD) < FELBLOOD_STACKS_FOR_DEMON_FORM)
        return;

    target->RemoveAurasDueToSpell(SPELL_FELBLOOD);
    target->CastSpell(target, SPELL_FEL_INFUSED, true);
}

// 80174 - Felblood
// Sourced: at five stacks you (and your pet) turn into a demon, gaining critical strike and health regeneration for "a minute"
// (Wowhead 25232 2010-11-24 [+15], 2010-11-25 [+6], 2011-07-10 [+5] and replies on pets; wiki The Burning Blade Notes); "you
// lost all stacks of Felblood" (2011-07-10). The spell is 77647 Fel-Infused, the only spell with that transform, heal and crit;
// no TDB row casts or links it. Ours (as MoP): the check runs whenever a stack is added (a new stack reaches the hook as
// REAPPLY: AuraEffect::ChangeAmount) and on Felblood's own 3 s periodic dummy (effect 2), summing the stacks of every caster.
class spell_durotar_felblood_aura : public AuraScript
{
    PrepareAuraScript(spell_durotar_felblood_aura);

    void ScheduleCheck()
    {
        // The lambda runs from the target's own Unit::Update, so the pointer is valid whenever it runs
        Unit* target = GetTarget();
        target->AddDelayedEvent(1, [target]() -> void { CheckFelInfused(target); });
    }

    void AfterApply(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        ScheduleCheck();
    }

    void HandlePeriodic(AuraEffect const* /*aurEff*/)
    {
        ScheduleCheck();
    }

    void Register() override
    {
        AfterEffectApply += AuraEffectApplyFn(spell_durotar_felblood_aura::AfterApply, EFFECT_2, SPELL_AURA_PERIODIC_DUMMY, AURA_EFFECT_HANDLE_REAL_OR_REAPPLY_MASK);
        OnEffectPeriodic += AuraEffectPeriodicFn(spell_durotar_felblood_aura::HandlePeriodic, EFFECT_2, SPELL_AURA_PERIODIC_DUMMY);
    }
};

// 80174 - Felblood: no Felblood while Fel-Infused ("along with immunity to Felblood", wiki Notes): neither the stack nor its
// fire damage reaches a demon-form target
class spell_durotar_felblood : public SpellScript
{
    PrepareSpellScript(spell_durotar_felblood);

    void FilterTargets(std::list<WorldObject*>& targets)
    {
        targets.remove_if([](WorldObject* target) -> bool
        {
            Unit* unit = target->ToUnit();
            return unit && unit->HasAura(SPELL_FEL_INFUSED);
        });
    }

    void Register() override
    {
        OnObjectAreaTargetSelect += SpellObjectAreaTargetSelectFn(spell_durotar_felblood::FilterTargets, EFFECT_ALL, TARGET_UNIT_SRC_AREA_ENEMY);
    }
};

void AddSC_durotar_events()
{
    RegisterAuraScript(spell_durotar_felblood_aura);
    RegisterSpellScript(spell_durotar_felblood);
}
