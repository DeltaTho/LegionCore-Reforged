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

// Arathi Highlands: the Myzrael chain (The Princess Unleashed 26912 / 26049).
//  - Prismatic Exile 2887: Myzrael's guardians fight whoever she fights, with their SmartAI spells.

#include "ScriptMgr.h"
#include "ScriptedCreature.h"
#include "SmartAI.h"

// 2887 - Prismatic Exile, summoned by Myzrael 2755 (Summon Prismatic Exile 10388 / Summon Prismatic Exiles 4937,
// SummonProperties 61: an ally guardian with her neutral faction).
// Without an AI of their own they ran AnyPetAI, which attacks the owner's target but casts nothing; under SmartAI they cast
// Fireball, Frost Nova and Lightning Shield (the entry's smart_scripts rows) but SmartAI never assists an owner, and a
// neutral guardian does not aggro by itself. This AI keeps the SmartAI rows running and, like AnyPetAI, turns on the unit
// Myzrael is fighting whenever it is not their own target: her victim, her pet attacker, never a bystander. When she leaves
// combat they lose their target and SmartAI's evade sends them back to follow her.
struct npc_arathi_prismatic_exile : public SmartAI
{
    explicit npc_arathi_prismatic_exile(Creature* creature) : SmartAI(creature) { }

    void UpdateAI(uint32 diff) override
    {
        if (me->IsAlive() && !me->HasReactState(REACT_PASSIVE))
            if (Unit* owner = me->GetAnyOwner())
                if (owner->IsAlive() && owner->isInCombat())
                    if (Unit* target = owner->getAttackerForHelper())
                        if (target != me->getVictim() && target->IsAlive() && me->IsValidAttackTarget(target))
                            AttackStart(target);

        SmartAI::UpdateAI(diff);
    }
};

void AddSC_arathi_highlands_myzrael()
{
    RegisterCreatureAI(npc_arathi_prismatic_exile);
}
