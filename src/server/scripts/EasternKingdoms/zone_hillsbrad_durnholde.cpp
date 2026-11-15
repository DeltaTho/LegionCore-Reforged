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

namespace HillsbradDurnholde
{
enum Durnholde
{
    NPC_ZEPHYRUS        = 49263,

    SPELL_TORNADO_AURA  = 80065, // periodic trigger of 80064 (damage and knockback around the tornado) every 500 ms
};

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
}

void AddSC_hillsbrad_durnholde()
{
    using namespace HillsbradDurnholde;
    RegisterCreatureAI(npc_durnholde_tornado);
}
