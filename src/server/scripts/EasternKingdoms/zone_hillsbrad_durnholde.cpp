/*
 * Copyright (C) 2008-2012 TrinityCore <http://www.trinitycore.org/>
 * Copyright (C) 2006-2009 ScriptDev2 <https://scriptdev2.svn.sourceforge.net/>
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

// Hillsbrad Foothills: Durnholde Keep (the Durnholde Challenge bosses, quests 28643-28647).
// Ported from MoP 5.4.8's zone_hillsbrad_durnholde.cpp into Legion's API. The bosses' spells come from the DB2 and Wowhead; no
// TDB scripts them, so the state machines here are ours. Each script acts only for its Durnholde boss: the other users of the same
// creature or spells (Howling Riftdweller 39844 and 47777 summon the same tornado, other fire elementals cast Rush of Flame) keep
// their behaviour.

#include "ScriptMgr.h"
#include "ScriptedCreature.h"
#include "PassiveAI.h"
#include "SpellScript.h"

namespace HillsbradDurnholde
{
enum Durnholde
{
    NPC_ZEPHYRUS        = 49263,
    NPC_TERACULA        = 49265,

    SPELL_TORNADO_AURA  = 80065, // periodic trigger of 80064 (damage and knockback around the tornado) every 500 ms
    SPELL_RUPTURE_SPIKE = 89933, // trigger missile with a fixed 2 s delay (speed 2, SPELL_ATTR9_SPECIAL_DELAY_CALCULATION) of 89936
};

// Rupture Line spikes: 89936 hits enemies within 2 yd of its spot (radius index 7), and a player's 1.5 yd size adds to that.
float const RUPTURE_SPIKE_REACH   = 3.5f;
float const RUPTURE_SPIKE_SPACING = 2.0f * RUPTURE_SPIKE_REACH + 0.5f;

// Tornado 42895, summoned for 5 s at Zephyrus's target by Tornado 80066.
// Legion's template is a level 1 civilian with Tornado 80065 only in creature_template_spell, which the generic AI casts in
// combat; a civilian summon never enters combat, so the tornado did nothing. It takes Zephyrus's level against his victim (he
// scales 15-60 with the player, +2; the tornado has no scaling of its own): 80064 has SPELL_ATTR0_LEVEL_DAMAGE_CALCULATION, so
// its 38-44 base becomes about 30 a tick for a level 25 player and about 37 for a level 30 one (Wowhead 28643: "the damage is
// minimal", "constant knockback").
struct npc_durnholde_tornado : public NullCreatureAI
{
    explicit npc_durnholde_tornado(Creature* creature) : NullCreatureAI(creature) { }

    void IsSummonedBy(Unit* summoner) override
    {
        if (!summoner || summoner->GetEntry() != NPC_ZEPHYRUS)
            return;

        me->SetLevel(summoner->GetLevelForTarget(summoner->getVictim()));
        me->CastSpell(me, SPELL_TORNADO_AURA, true);
    }
};

// 89932 - Rupture Line: "Breaks up the ground in front of the caster, causing it to erupt in a spike of earth after 2 sec."
// The DB2 has two dummies only (unchanged in 7.3.5). As in boss_grilek (whose dummy value is his line's length), effect 0's value
// is the line's length, 15 yd, towards the target, cut short by walls; the 2 s of the tooltip and the comments is the missile's
// delay. Ours: a straight line of spikes 7.5 yd apart from 3.5 yd out, all landing on the same tick, so one spike at most can reach
// a player: the first covers 0-7 yd, the second 7.5-14.5 yd. 7.3.5 check: the spike's radius is the same as in 5.4.8, but 89936
// now deals 1388 base with SPELL_ATTR0_LEVEL_DAMAGE_CALCULATION, about 1000 to a level 25 player and 1250 to a level 30 one (half
// a player's health; MoP's spikes did about 360 at level 25): a second spike on the same player would kill, so the one-spike
// spacing is kept as it is and the damage is left to the DB2. The spikes are dodged by stepping out of the line.
class spell_durnholde_rupture_line : public SpellScript
{
    PrepareSpellScript(spell_durnholde_rupture_line);

    void HandleDummy(SpellEffIndex /*effIndex*/)
    {
        Unit* caster = GetCaster();
        Unit* target = GetHitUnit();
        if (!caster || !target || caster->GetEntry() != NPC_TERACULA)
            return;

        float const relativeAngle = caster->GetRelativeAngle(target);
        float const angle = caster->GetOrientation() + relativeAngle;
        Position const end = caster->GetFirstCollisionPosition(float(GetEffectValue()), relativeAngle);
        float const length = caster->GetExactDist2d(end.GetPositionX(), end.GetPositionY());

        for (float distance = std::min(RUPTURE_SPIKE_REACH, length); distance <= length; distance += RUPTURE_SPIKE_SPACING)
        {
            float const x = caster->GetPositionX() + distance * std::cos(angle);
            float const y = caster->GetPositionY() + distance * std::sin(angle);
            float z = caster->GetPositionZ();
            caster->UpdateGroundPositionZ(x, y, z);
            caster->CastSpell(x, y, z, SPELL_RUPTURE_SPIKE, true);
        }
    }

    void Register() override
    {
        OnEffectHitTarget += SpellEffectFn(spell_durnholde_rupture_line::HandleDummy, EFFECT_0, SPELL_EFFECT_DUMMY);
    }
};
}

void AddSC_hillsbrad_durnholde()
{
    using namespace HillsbradDurnholde;
    RegisterCreatureAI(npc_durnholde_tornado);
    RegisterSpellScript(spell_durnholde_rupture_line);
}
