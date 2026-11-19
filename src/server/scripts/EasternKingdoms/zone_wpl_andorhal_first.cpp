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

// Western Plaguelands: the first battle of Andorhal (both factions). Every creature here is in phase 259 (the first battle's
// stage, phase_definitions zone 28 entry 10); summons inherit it.

#include "ScriptMgr.h"
#include "ScriptedCreature.h"
#include "SpellScript.h"
#include "wpl_sparring.h"

/*######
## The fight in the streets: the Scourge and the soldiers spar until a player joins in; the Opengut Behemoths one-shot soldiers
######*/

// 44315 Desiccated Magus, 44316 Desiccated Spearman, 44326 Andorhal Deathguard, 44328 Andorhal Defender (and the second battle's
// soldiers if scope B gives them this ScriptName): their SmartAI with the 85 % cap of wpl_sparring.h.
struct npc_wpl_andorhal_sparring : public WplSparringAI
{
    explicit npc_wpl_andorhal_sparring(Creature* creature) : WplSparringAI(creature) { }
};

enum OpengutBehemoth
{
    SPELL_OPENGUT_CLEAVE            = 83136     // physical damage + knockback; no source casts it
};

uint32 const OpengutCleaveFirstMin  = 3000;     // "after a few seconds" on each new soldier
uint32 const OpengutCleaveFirstMax  = 5000;
uint32 const OpengutCleaveRepeatMin = 6000;
uint32 const OpengutCleaveRepeatMax = 9000;

// Only creatures nobody plays: soldiers, never players, their pets, guardians, totems or vehicles
static bool IsOpengutCleaveNpcTarget(Unit const* target)
{
    return target && target->IsCreature() && WplSparring::IsNpc(target);
}

// 44562 - Opengut Behemoth
// Retail (a video the user found; Wowhead, The Battle for Andorhal 27159: "the abominations will, after a few seconds, use a
// one-shot ability on horde/alliance NPCs - but never on players"; War Machines 26923: "throwing my deathguards around like
// ragdolls"): a Behemoth fighting a soldier one-shots it. The spell is MoP's inference: Opengut Cleave 83136 ("Inflicts physical
// damage, knocking the target back"), next to Summon Andorhal Deathguard/Defender 83121/83135 in the spell data. Cleave 40504,
// Scourge Hook 50335 and the attacks on the soldiers within 5 yd are its SmartAI rows; the 85 % cap is the sparring AI's.
// MoP's sight filter (fight on sight only what faction 974 hates) is not needed: in phase 259 it sees only the first battle.
struct npc_wpl_opengut_behemoth : public WplSparringAI
{
    explicit npc_wpl_opengut_behemoth(Creature* creature) : WplSparringAI(creature) { }

    void Reset() override
    {
        WplSparringAI::Reset();
        _cleaveVictim.Clear();
        _cleaveTimer = 0;
    }

    void UpdateAI(uint32 diff) override
    {
        WplSparringAI::UpdateAI(diff);

        if (!me->IsAlive() || !me->isInCombat())
            return;

        Unit* victim = me->getVictim();
        if (!IsOpengutCleaveNpcTarget(victim))
        {
            _cleaveVictim.Clear();
            return;
        }

        if (victim->GetGUID() != _cleaveVictim)
        {
            _cleaveVictim = victim->GetGUID();
            _cleaveTimer = urand(OpengutCleaveFirstMin, OpengutCleaveFirstMax);
            return;
        }

        if (_cleaveTimer > diff)
        {
            _cleaveTimer -= diff;
            return;
        }

        if (me->HasUnitState(UNIT_STATE_CASTING) || !me->IsWithinMeleeRange(victim))
            return;

        DoCastVictim(SPELL_OPENGUT_CLEAVE);
        _cleaveTimer = urand(OpengutCleaveRepeatMin, OpengutCleaveRepeatMax);
    }

private:
    ObjectGuid _cleaveVictim;
    uint32 _cleaveTimer = 0;
};

// 83136 - Opengut Cleave
// An NPC target dies on the hit whatever its health and its 85 % cap (Kill bypasses DamageTaken); any other target (none: the
// Behemoth casts it only on NPCs) takes the spell's normal damage and knockback.
class spell_wpl_opengut_cleave : public SpellScript
{
    PrepareSpellScript(spell_wpl_opengut_cleave);

    void HandleDamage(SpellEffIndex effIndex)
    {
        Unit* caster = GetCaster();
        Unit* target = GetHitUnit();
        if (!caster || !target || !target->IsAlive() || !IsOpengutCleaveNpcTarget(target))
            return;

        PreventHitDefaultEffect(effIndex);
        caster->Kill(target, false, GetSpellInfo());
    }

    // No knockback for a corpse
    void HandleKnockBack(SpellEffIndex effIndex)
    {
        if (Unit* target = GetHitUnit())
            if (!target->IsAlive())
                PreventHitDefaultEffect(effIndex);
    }

    void Register() override
    {
        OnEffectHitTarget += SpellEffectFn(spell_wpl_opengut_cleave::HandleDamage, EFFECT_0, SPELL_EFFECT_SCHOOL_DAMAGE);
        OnEffectHitTarget += SpellEffectFn(spell_wpl_opengut_cleave::HandleKnockBack, EFFECT_1, SPELL_EFFECT_KNOCK_BACK);
    }
};

void AddSC_wpl_andorhal_first()
{
    RegisterCreatureAI(npc_wpl_andorhal_sparring);
    RegisterCreatureAI(npc_wpl_opengut_behemoth);
    RegisterSpellScript(spell_wpl_opengut_cleave);
}
