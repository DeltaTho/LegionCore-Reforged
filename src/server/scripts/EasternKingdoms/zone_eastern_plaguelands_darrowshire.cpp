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

// Eastern Plaguelands: Darrowshire (Pamela's Doll, the Battle of Darrowshire) and Omasum Blighthoof's Death Grip (Guardians of
// Stratholme, ported with the Darrowshire rows of the MoP pass).

#include "ScriptMgr.h"
#include "ScriptedCreature.h"
#include "SpellScript.h"
#include "Player.h"

/*######
## Pamela's Doll (27384): one Ghost of the Past per doll part
######*/

namespace EplDarrowshireDoll
{
    enum
    {
        NPC_GHOST_OF_THE_PAST   = 10940,
    };

    // A living ghost this close to the trap is the part's own (3D: two parts lie 4.9 yd apart on two floors of one house, 38211
    // upstairs and 38212 downstairs, and each keeps its own ghost)
    float const GhostCapRange   = 4.5f;
    // A living ghost already fighting the player the trap fired for may have followed him off the part
    float const GhostChaseRange = 40.0f;
    // 17132's range: the farthest a looter can stand from the trap the part's link fires
    float const GhostLooterRange = 5.0f;
}

// 17132 - Pamela's Doll Trap (SUMMON 10940, SummonProperties 64, at the caster, 5 min)
// Its caster is the 100 ms World Trigger GameObject::CastSpell puts on the trap 176117, with the player as target and original caster.
// The trap fires on approach (Data2 4: about 2.7 yd, then it despawns for its 300 s respawn) and through the doll part's linked trap
// on every opening of the part's loot window (GameObject::TriggeringLinkedGameObject applies neither the trap's cooldown nor its
// despawn), so a player who opens a part twice would get two ghosts. Sourced: one ghost per part (OLD comment 2004-12-20 reply [+41],
// OLD 2010-01-06). As MoP ed9afe25.
class spell_darrowshire_pamelas_doll_trap : public SpellScript
{
    PrepareSpellScript(spell_darrowshire_pamelas_doll_trap);

    void HandleSummon(SpellEffIndex effIndex)
    {
        using namespace EplDarrowshireDoll;

        Unit* caster = GetCaster();
        if (!caster)
            return;

        if (caster->FindNearestCreature(NPC_GHOST_OF_THE_PAST, GhostCapRange, true))
        {
            PreventHitDefaultEffect(effIndex);
            return;
        }

        // 17132 needs only a destination, so Legion drops the player from the spell's targets (GetExplTargetUnit is null); he is the
        // spell's original caster (GameObject::CastSpell passes the target's guid), else the nearest player within the link's 5 yd
        Unit* player = GetOriginalCaster();
        if (!player || !player->IsPlayer() || player == caster)
            player = caster->ToCreature() ? caster->ToCreature()->SelectNearestPlayer(GhostLooterRange) : nullptr;
        if (player)
        {
            std::list<Creature*> ghosts;
            caster->GetCreatureListWithEntryInGrid(ghosts, NPC_GHOST_OF_THE_PAST, GhostChaseRange);
            for (Creature* ghost : ghosts)
                if (ghost->IsAlive() && ghost->getVictim() == player)
                {
                    PreventHitDefaultEffect(effIndex);
                    return;
                }
        }
    }

    void Register() override
    {
        OnEffectHit += SpellEffectFn(spell_darrowshire_pamelas_doll_trap::HandleSummon, EFFECT_0, SPELL_EFFECT_SUMMON);
    }
};

/*######
## Guardians of Stratholme (27525): Omasum Blighthoof's Death Grip
######*/

namespace EplLieutenants
{
    enum
    {
        NPC_OMASUM_BLIGHTHOOF   = 45867,
        SPELL_DEATH_GRIP_JUMP   = 168563,   // JUMP_DEST to TARGET_DEST_DEST, speed 150 (Legion's Ashran death knights pull with it)
    };

    // A target this close is already at the caster's feet
    float const DeathGripMinDistance = 5.0f;
}

// 79894 - Death Grip (Omasum Blighthoof 45867, from his creature_template_spell list through the generic AI)
// Its only effect is a dummy on the target. As a player death knight's grip, the target is pulled to the caster: here it jumps to
// a spot 2 yd in front of Omasum. Only for Omasum: Legion's Ashran captains also cast 79894 and pull in their own AI
// (SpellHitTarget -> 168563), so their targets must not be pulled twice; any other caster keeps the plain dummy. Not for a target
// already in melee range, on a vehicle or a taxi, or deflecting all spells. As MoP fb7d32e6, with 7.3.5's 168563 (49575 targets
// a unit in 7.3.5: TARGET_DEST_TARGET_FRONT).
class spell_epl_lieutenant_death_grip : public SpellScript
{
    PrepareSpellScript(spell_epl_lieutenant_death_grip);

    void HandleDummy(SpellEffIndex /*effIndex*/)
    {
        using namespace EplLieutenants;

        Unit* caster = GetCaster();
        Unit* target = GetHitUnit();
        if (!caster || !target || caster->GetEntry() != NPC_OMASUM_BLIGHTHOOF || target == caster || target->GetVehicle()
            || target->isInFlight() || caster->IsWithinMeleeRange(target) || caster->GetExactDist2d(target) < DeathGripMinDistance
            || target->GetTotalAuraModifier(SPELL_AURA_DEFLECT_SPELLS) >= 100)
            return;

        Position const dest = caster->GetNearPosition(2.0f, 0.0f);
        target->CastSpell(dest, SPELL_DEATH_GRIP_JUMP, true);
    }

    void Register() override
    {
        OnEffectHitTarget += SpellEffectFn(spell_epl_lieutenant_death_grip::HandleDummy, EFFECT_0, SPELL_EFFECT_DUMMY);
    }
};

void AddSC_eastern_plaguelands_darrowshire()
{
    RegisterSpellScript(spell_darrowshire_pamelas_doll_trap);
    RegisterSpellScript(spell_epl_lieutenant_death_grip);
}
