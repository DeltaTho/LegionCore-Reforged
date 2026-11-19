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

/*######
## The Corpsebeasts (27530)
######*/

enum TheCorpsebeasts
{
    NPC_ARGENT_LIGHTWELL                        = 45921,

    SPELL_LIGHT_BARRAGE                         = 85593,    // each lightwell's glow (85591) casts it every second on the hulks within 15 yd
    SPELL_HOLY_OVERLOAD                         = 85594,    // credits the players within 30 yd, ends the lightwells within 15 yd

    LIGHTWELLS_TO_OVERLOAD                      = 3
};

// A lightwell's barrage counts as long as its last hit is this recent: each lightwell hits once a second (85591's period), and the
// barrage's own aura lasts 1.5 s
uint32 const LightBarrageWindowMs = 1500;
// "Must be 10 yards apart" (the quest objectives)
float const LightwellSpacing = 10.0f;

// 45886 Giant, 45893 Dog, 45895 Blob - Into the Corpsebeast (the lifeless hulks, stunned and feigning death by their addon auras)
// "Place three or more Argent Lightwells around the corpsebeast ... to destroy it." A lightwell close enough sparks into the hulk
// (its Light Barrage); the hulk counts the distinct lightwells whose barrage hit it within the last 1.5 s, and at three it
// overloads (Holy Overload: the credit to the players near it and the end of the lightwells, by its conditions) and is gone 2 s
// later, to respawn as any spawn. One or two lightwells only spark. Reset (spawn, respawn) forgets the hits.
struct npc_epl_corpsebeast : public ScriptedAI
{
    explicit npc_epl_corpsebeast(Creature* creature) : ScriptedAI(creature) { }

    void Reset() override
    {
        _barrages.clear();
        _overloaded = false;
    }

    void AttackStart(Unit* /*who*/) override { }
    void MoveInLineOfSight(Unit* /*who*/) override { }
    void EnterEvadeMode() override { }
    void UpdateAI(uint32 /*diff*/) override { }

    void SpellHit(Unit* caster, SpellInfo const* spell) override
    {
        if (_overloaded || !caster || spell->Id != SPELL_LIGHT_BARRAGE)
            return;

        uint32 const now = getMSTime();
        _barrages[caster->GetGUID()] = now;
        for (auto itr = _barrages.begin(); itr != _barrages.end();)
        {
            if (getMSTimeDiff(itr->second, now) > LightBarrageWindowMs)
                itr = _barrages.erase(itr);
            else
                ++itr;
        }

        if (_barrages.size() < LIGHTWELLS_TO_OVERLOAD)
            return;

        _overloaded = true;
        _barrages.clear();
        me->CastSpell(me, SPELL_HOLY_OVERLOAD, true);
        me->DespawnOrUnsummon(2 * IN_MILLISECONDS);
    }

private:
    std::map<ObjectGuid, uint32> _barrages;
    bool _overloaded = false;
};

// 85590 - Summon Argent Lightwell (Argent Lightwell Charm 61375)
// "Must be 10 yards apart": refused within 10 yd of any living lightwell, anyone's, with the game's own message ("You are within
// 10 yards of another Argent Lightwell."). Measured flat from where the new lightwell will stand: the summon's
// TARGET_DEST_CASTER_FRONT has no radius, so Spell::SelectImplicitCasterDestTargets puts it the caster's object size in front of
// the caster (GetFirstCollisionPosition), the same point taken here. Not by a condition: CONDITION_NEAR_CREATURE measures with both
// combat reaches (the lightwell's 15 made Legion's 6 yd condition about 22 yd).
class spell_epl_summon_argent_lightwell : public SpellScript
{
    PrepareSpellScript(spell_epl_summon_argent_lightwell);

    SpellCastResult CheckSpacing()
    {
        Unit* caster = GetCaster();
        Position const spot = caster->GetFirstCollisionPosition(caster->GetObjectSize(), 0.0f);
        std::list<Creature*> lightwells;
        caster->GetCreatureListWithEntryInGrid(lightwells, NPC_ARGENT_LIGHTWELL, LightwellSpacing + 10.0f);
        for (Creature* lightwell : lightwells)
        {
            if (lightwell->IsAlive() && lightwell->GetExactDist2d(&spot) < LightwellSpacing)
            {
                SetCustomCastResultMessage(SPELL_CUSTOM_ERROR_TOO_CLOSE_ARGENT_LIGHTWELL);
                return SPELL_FAILED_CUSTOM_ERROR;
            }
        }
        return SPELL_CAST_OK;
    }

    void Register() override
    {
        OnCheckCast += SpellCheckCastFn(spell_epl_summon_argent_lightwell::CheckSpacing);
    }
};

void AddSC_eastern_plaguelands_finale()
{
    RegisterSpellScript(spell_epl_burn_corpse);
    RegisterCreatureAI(npc_epl_corpsebeast);
    RegisterSpellScript(spell_epl_summon_argent_lightwell);
}
