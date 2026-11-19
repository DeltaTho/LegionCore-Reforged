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

// Eastern Plaguelands: Light's Hope Chapel (the Trial of the Crypt's reputation).

#include "ScriptMgr.h"
#include "SpellScript.h"
#include "Player.h"
#include "ReputationMgr.h"
#include "QuestData.h"
#include "DB2Stores.h"
#include "ObjectMgr.h"
#include "World.h"
#include "Formulas.h"

enum TrialOfTheCryptReputation
{
    QUEST_TRIAL_OF_THE_CRYPT    = 27464,
    FACTION_ARGENT_DAWN_REP     = 529,
    STANDING_REVERED            = 21000     // Revered 0/21000
};

// 81778 - Trial of the Crypt: Set Argent Dawn Faction To Min Revered (RewardSpell of 27464; a dummy on the player, cast at the
// turn-in by Player::RewardQuest). Lifts the Argent Dawn standing to Revered 0/21000 and never lowers it. The difference is
// added as a quest reputation gain, so reputation-gain auras raise it, as the comments show (22880, 24960 with bonuses). The gain
// is the one Player::CalculateReputationGain gives a quest reward (that member is private): low-level quest rate, the
// MOD_REPUTATION_GAIN auras for all factions / this faction / quests, then the faction's quest rate.
class spell_epl_trial_of_the_crypt_reputation : public SpellScript
{
    PrepareSpellScript(spell_epl_trial_of_the_crypt_reputation);

    static int32 QuestReputationGain(Player* player, Quest const* quest, int32 rep)
    {
        float percent = 100.0f;

        float rate = sWorld->getRate(RATE_REPUTATION_LOWLEVEL_QUEST);
        if (rate != 1.0f && uint32(player->GetQuestLevel(quest)) < Trinity::XP::GetGrayLevel(player->getLevel()))
            percent *= rate;

        float repMod = 0.0f;
        repMod += player->GetTotalAuraModifierByMiscValues(SPELL_AURA_MOD_REPUTATION_GAIN, 0, 0);
        repMod += player->GetTotalAuraModifierByMiscValues(SPELL_AURA_MOD_REPUTATION_GAIN, FACTION_ARGENT_DAWN_REP, 0);
        if (quest)
        {
            if (quest->IsWorld())
                repMod += player->GetTotalAuraModifierByMiscValues(SPELL_AURA_MOD_REPUTATION_GAIN, FACTION_ARGENT_DAWN_REP, 1);
            repMod += player->GetTotalAuraModifierByMiscValues(SPELL_AURA_MOD_REPUTATION_GAIN, FACTION_ARGENT_DAWN_REP, 3);
        }
        percent += repMod;

        if (RepRewardRate const* repData = sObjectMgr->GetRepRewardRate(FACTION_ARGENT_DAWN_REP))
            percent *= repData->quest_rate;

        if (percent <= 0.0f)
            return 0;

        return int32(rep * percent / 100);
    }

    void HandleDummy(SpellEffIndex /*effIndex*/)
    {
        Player* player = GetHitUnit() ? GetHitUnit()->ToPlayer() : nullptr;
        FactionEntry const* argentDawn = sFactionStore.LookupEntry(FACTION_ARGENT_DAWN_REP);
        if (!player || !argentDawn)
            return;

        int32 standing = player->GetReputationMgr().GetReputation(argentDawn);
        if (standing >= STANDING_REVERED)
            return;

        Quest const* trial = sQuestDataStore->GetQuestTemplate(QUEST_TRIAL_OF_THE_CRYPT);
        int32 gain = QuestReputationGain(player, trial, STANDING_REVERED - standing);
        if (gain > 0)
            player->GetReputationMgr().ModifyReputation(argentDawn, gain);
    }

    void Register() override
    {
        OnEffectHitTarget += SpellEffectFn(spell_epl_trial_of_the_crypt_reputation::HandleDummy, EFFECT_0, SPELL_EFFECT_DUMMY);
    }
};

void AddSC_eastern_plaguelands_chapel()
{
    RegisterSpellScript(spell_epl_trial_of_the_crypt_reputation);
}
