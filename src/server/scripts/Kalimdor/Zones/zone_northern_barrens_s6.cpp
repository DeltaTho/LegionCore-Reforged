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

/* Northern Barrens, Crossroads hunters and druids: Echeyakee's tame credit (881) */

#include "ScriptMgr.h"
#include "ScriptedCreature.h"
#include "SpellScript.h"
#include "Player.h"
#include "Pet.h"
#include "QuestDef.h"

/*######
## Echeyakee (881): a tamed Echeyakee counts as conquered
######*/

enum NorthernBarrensEcheyakee
{
    QUEST_ECHEYAKEE         = 881,
    NPC_ECHEYAKEE           = 3475,
};

// 13481 - Tame Beast (the effect spell 1515's periodic aura triggers when the tame channel completes; Spell::EffectTameCreature)
// What the player sees (sourced: the 881 log text "Slay or subdue him"; Wowhead 881 comments 2010-11-24 [+47], 2011-01-04,
// 2011-03-05, 2011-05-26, 2011-06-04 that taming him counted - some 2011 replies say it did not, the quest text decides): a
// hunter who tames Echeyakee with Echeyakee (881) in progress gets "Conquer Echeyakee" done, as a kill would, and keeps him as
// his pet; his group gets nothing for a tame. Only a tame that really made a pet counts: the hunter had no pet before the effect
// (EffectTameCreature returns at once with a pet out) and has a pet of entry 3475 after it. Every other tame is untouched.
// Ours: the hook point (a SpellScript rather than a core edit). Effects run in DoSpellHitOnUnit after BeforeHit, OnHit follows
// them in DoAllEffectOnTarget (Spell.cpp ~2893, ~3153).
class spell_northern_barrens_tame_echeyakee : public SpellScript
{
    PrepareSpellScript(spell_northern_barrens_tame_echeyakee);

    void RecordTarget()
    {
        _hadPet = !GetCaster()->GetPetGUID().IsEmpty();
        Creature* target = GetHitCreature();
        _isEcheyakee = target && target->GetEntry() == NPC_ECHEYAKEE;
    }

    void CreditTame()
    {
        if (_hadPet || !_isEcheyakee)
            return;

        Player* player = GetCaster()->ToPlayer();
        if (!player || player->GetQuestStatus(QUEST_ECHEYAKEE) != QUEST_STATUS_INCOMPLETE)
            return;

        Pet* pet = player->GetPet();
        if (!pet || pet->GetEntry() != NPC_ECHEYAKEE)
            return;

        player->KilledMonsterCredit(NPC_ECHEYAKEE);
    }

    void Register() override
    {
        BeforeHit += SpellHitFn(spell_northern_barrens_tame_echeyakee::RecordTarget);
        OnHit += SpellHitFn(spell_northern_barrens_tame_echeyakee::CreditTame);
    }

private:
    bool _hadPet = true;
    bool _isEcheyakee = false;
};

void AddSC_northern_barrens_s6()
{
    RegisterSpellScript(spell_northern_barrens_tame_echeyakee);
}
