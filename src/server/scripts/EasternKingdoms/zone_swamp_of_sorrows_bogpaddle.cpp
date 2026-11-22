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

// Swamp of Sorrows: Bogpaddle (the Baron's Cannons, the Silversnap Swim Tonic, the Stray Land Mines).
//
// Research: internal notes A-bogpaddle-s1-goblin-hub-the-entry-cannon.md (event briefs E-1, E-2, E-3). The
// behaviour is MoP's (MoP 5.4.8 zone_swamp_of_sorrows_bogpaddle.cpp), translated to Legion's vehicle, motion, gameobject and
// gossip code. What is sourced and what is ours is said at each script.

#include "ScriptMgr.h"
#include "ScriptedCreature.h"
#include "GameObject.h"
#include "GameObjectAI.h"
#include "Map.h"
#include "Player.h"
#include "SpellScript.h"
#include "SpellAuraEffects.h"

// ---------------------------------------------------------------------------------------------------------------------------
// Stray Land Mines (205545, Mostly Harmless 27536)
// What the player sees (sources: the wiki note of 27536 "Do not carelessly run over the landmines! They will explode. Carefully
// walk up to them and right-click as soon as the cog lights up."; Wowhead comments 2012-08-16 [+4], 2010-12-24 reply [+2],
// 2012-03-19 [+4], 2011-01-23 [+2], 2011-07-07 [+2], 2011-09-23 [+2]; the trap 205547 "Stray Land Mine (Armed)" -> 85452 Summon
// Explosion Bunny 45842 -> 85445 Detonation): a player who runs onto a mine sets it off - knockback and fire damage to him and the
// players beside him - and the mine is gone until it respawns. One who stops as the cursor turns into the cog and loots it from
// there is safe.
// No 205547 is spawned in Legion or either TDB, and the core fires an environmental trap only from a spawned one: one stands on
// each mine (2026_11_29_04). Legion's trap radius is Data2 * 2/3 = 3.33 yd, for players only (GameObject::Update,
// AnyPlayerInObjectRangeCheck), and the range check adds both objects' sizes: about 5.2 yd centre to centre. The mine is looted
// from about 8.9 yd (GameObject::GetInteractionDistance with its model box), so the band between them is safe all round and
// running over a mine is not. The trap is invisible because its display is 0 (Legion ignores the server-only Data8). The chest's linked trap (Data7) is cleared by the same file:
// GameObject::TriggeringLinkedGameObject would fire it at every opening, the careful looter too.
// Ours: the trap spawns, the one-shot trap, the scripts below: the explosion goes off only beside a mine that is there, takes the
// mine away for its respawn time, hits only the player who set it off and what he controls (the sources say it hits "you" and
// your pets), and uses no object (85445's ACTIVATE_OBJECT would
// "use" the mines and traps around it). A mine looted carefully takes its trap with it; both come back together (120 s).
// Legion runtime: the trap's cast comes from a world trigger with the triggering player as original caster
// (GameObject::CastSpell), so the bunny is that player's guardian (SummonProperties 61, Spell::SummonGuardian). Its blast is kept
// to its owner and his pets: a blast from his guardian on other players (another faction's too) could flag him for PvP.
// ---------------------------------------------------------------------------------------------------------------------------

enum BogpaddleLandMines
{
    GO_STRAY_LAND_MINE                  = 205545,
    GO_STRAY_LAND_MINE_ARMED            = 205547,   // the trap: 85452 summons 45842 at it
    SPELL_LAND_MINE_DETONATION          = 85445,    // knockback, fire damage, activate object; 7 yd
};

// 205545 Stray Land Mine: looted (or blown up), it takes its trap away for the same respawn time
struct go_bogpaddle_stray_land_mine : public GameObjectAI
{
    go_bogpaddle_stray_land_mine(GameObject* gameObject) : GameObjectAI(gameObject) { }

    void OnStateChanged(uint32 state, Unit* /*unit*/) override
    {
        if (state != GO_JUST_DEACTIVATED)
            return;

        std::list<GameObject*> traps;
        go->GetGameObjectListWithEntryInGrid(traps, GO_STRAY_LAND_MINE_ARMED, 1.5f);
        for (GameObject* trap : traps)
            if (trap->isSpawned() && trap->getLootState() != GO_JUST_DEACTIVATED)
                trap->SetLootState(GO_JUST_DEACTIVATED);
    }
};

// 45842 Stray Land Mine Explosion Bunny, summoned by the trap: at its first update (out of the trap's own update) it explodes
// beside a mine that is there and takes the mine away for its respawn time; with no mine it goes away silently
struct npc_bogpaddle_land_mine_explosion_bunny : public ScriptedAI
{
    npc_bogpaddle_land_mine_explosion_bunny(Creature* creature) : ScriptedAI(creature) { }

    void InitializeAI() override
    {
        me->SetReactState(REACT_PASSIVE);
    }

    void AttackStart(Unit* /*who*/) override { }
    void MoveInLineOfSight(Unit* /*who*/) override { }

    void UpdateAI(uint32 /*diff*/) override
    {
        if (_done || !me->isSummon())
            return;
        _done = true;

        GameObject* mine = nullptr;
        std::list<GameObject*> mines;
        me->GetGameObjectListWithEntryInGrid(mines, GO_STRAY_LAND_MINE, 3.0f);
        for (GameObject* go : mines)
            if (go->isSpawned() && go->getLootState() != GO_JUST_DEACTIVATED && (!mine || me->GetExactDist(go) < me->GetExactDist(mine)))
                mine = go;

        if (!mine)
        {
            me->DespawnOrUnsummon();
            return;
        }

        me->CastSpell(me, SPELL_LAND_MINE_DETONATION, true);
        mine->SetLootState(GO_JUST_DEACTIVATED);
        me->DespawnOrUnsummon(1000);
    }

private:
    bool _done = false;
};

// 85445 Detonation: only the bunny's owner (the player who set the mine off) and what he controls, not the bunny itself and no
// other player; no object is used
class spell_bogpaddle_land_mine_detonation : public SpellScript
{
    PrepareSpellScript(spell_bogpaddle_land_mine_detonation);

    void FilterUnits(std::list<WorldObject*>& targets)
    {
        Unit* caster = GetCaster();
        Player* owner = caster ? caster->GetCharmerOrOwnerPlayerOrPlayerItself() : nullptr;
        targets.remove_if([caster, owner](WorldObject* object)
        {
            Unit* unit = object->ToUnit();
            return !owner || !unit || unit == caster || unit->GetCharmerOrOwnerPlayerOrPlayerItself() != owner;
        });
    }

    void FilterObjects(std::list<WorldObject*>& targets)
    {
        targets.clear();
    }

    void PreventActivate(SpellEffIndex effIndex)
    {
        PreventHitDefaultEffect(effIndex);
    }

    void Register() override
    {
        OnObjectAreaTargetSelect += SpellObjectAreaTargetSelectFn(spell_bogpaddle_land_mine_detonation::FilterUnits, EFFECT_0, TARGET_UNIT_DEST_AREA_ENTRY);
        OnObjectAreaTargetSelect += SpellObjectAreaTargetSelectFn(spell_bogpaddle_land_mine_detonation::FilterUnits, EFFECT_1, TARGET_UNIT_DEST_AREA_ENTRY);
        OnObjectAreaTargetSelect += SpellObjectAreaTargetSelectFn(spell_bogpaddle_land_mine_detonation::FilterObjects, EFFECT_2, TARGET_GAMEOBJECT_DEST_AREA);
        OnEffectHitTarget += SpellEffectFn(spell_bogpaddle_land_mine_detonation::PreventActivate, EFFECT_2, SPELL_EFFECT_ACTIVATE_OBJECT);
    }
};

void AddSC_swamp_of_sorrows_bogpaddle()
{
    RegisterGameObjectAI(go_bogpaddle_stray_land_mine);
    RegisterCreatureAI(npc_bogpaddle_land_mine_explosion_bunny);
    RegisterSpellScript(spell_bogpaddle_land_mine_detonation);
}
