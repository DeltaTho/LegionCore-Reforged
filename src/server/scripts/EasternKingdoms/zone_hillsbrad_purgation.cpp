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

// Hillsbrad Foothills: Ruins of Southshore and Purgation Isle.
//  - Studies in Lethality (28324): the Blight Slimes' anger meter.

#include "ScriptMgr.h"
#include "ScriptedCreature.h"
#include "ScriptedGossip.h"
#include "SmartAI.h"
#include "Player.h"
#include "SpellScript.h"
#include "SpellAuras.h"
#include "SpellAuraEffects.h"
#include "SpellMgr.h"
#include "Vehicle.h"
#include "CombatAI.h"
#include "TemporarySummon.h"
#include "ObjectAccessor.h"
#include "MoveSpline.h"
#include "CreatureTextMgr.h"
#include "QuestData.h"
#include "WorldSession.h"
#include "zone_hillsbrad_scene.h"

/*######
## Studies in Lethality (28324): the anger meter
######*/

// Sourced: the bar is Lethality Analyzer 88375 (aura 346, UnitPowerBar 24 "Blight Sample": 0 to 250, starts at 0, no regeneration or
// decay) and fills by one per sample through Specimen Collected 88769 (energize alternate power +1, kill credit 48290); the three
// anger auras Slime Anger 89783/89784/89785 (force reaction of faction 1179 "Slime", the Blight Slimes' faction (template 2357), to
// Unfriendly, Unfriendly and Hostile; 20 minutes each) and their three warnings (broadcast_text 48491-48493). warcraft.wiki.gg: the
// meter comes with the quest, the slimes start neutral, turn unfriendly with those warnings as the player samples them and hostile
// "near completion". The only source for hostile at half the meter is one Wowhead comment (quest 28324, 2010-12-04). Later Wowhead
// comments say a logout resets the meter to 0 while the samples still count: in Legion the bar comes from spell_area
// (2026_11_16_23), whose auras are never saved, so a relog gives a fresh bar, as those comments say, and calm slimes.
// Ours: no source applies these spells (no sniffed spell_area, SmartAI or script). The bar comes with the quest and goes at its
// completion or abandonment (spell_area); the anger level follows the meter (Level I from a fifth, Level II from two fifths, Level
// III from half), each sample refreshes it, and when a level runs out it falls to the one below; abandoning the quest calms the
// slimes at once. Sampling does not start combat (Collect Specimen and Depleted carry SPELL_ATTR1_NO_THREAT, Spell.cpp:3010), so a
// slime only fights the player once Level III makes it hostile: then the sampled slime attacks at once, the others on sight.
// Groupmates get 88769's kill credit but not its energize, so a groupmate's quest count runs ahead of their own meter and anger.
enum StudiesInLethality
{
    QUEST_STUDIES_IN_LETHALITY                  = 28324,
    ZONE_HILLSBRAD_FOOTHILLS                    = 267,

    SPELL_LETHALITY_ANALYZER                    = 88375,
    SPELL_SLIME_ANGER_LEVEL_1                   = 89783,
    SPELL_SLIME_ANGER_LEVEL_2                   = 89784,
    SPELL_SLIME_ANGER_LEVEL_3                   = 89785,

    // Blight Slime 48136: creature_text groups 0-2, boss whispers 48491 "The Blight Slimes are beginning to react negatively towards
    // your prodding.", 48492 "The Blight Slimes are getting ANGRY!", 48493 "The Blight Slimes want your blood!"
    TALK_SLIMES_REACT_NEGATIVELY                = 0,
};

static uint32 const SlimeAngerSpells[3] = { SPELL_SLIME_ANGER_LEVEL_1, SPELL_SLIME_ANGER_LEVEL_2, SPELL_SLIME_ANGER_LEVEL_3 };

// The player's anger level, 0 (none) to 3
static uint8 GetSlimeAngerLevel(Player* player)
{
    for (uint8 level = 3; level > 0; --level)
        if (player->HasAura(SlimeAngerSpells[level - 1]))
            return level;
    return 0;
}

static void SetSlimeAngerLevel(Player* player, uint8 level)
{
    for (uint8 i = 0; i < 3; ++i)
        if (i + 1 != level)
            player->RemoveAurasDueToSpell(SlimeAngerSpells[i]);

    if (level)
        player->CastSpell(player, SlimeAngerSpells[level - 1], true);
}

// 88769 - Specimen Collected (cast by the Blight Slime on the player for every Depleted it takes, SmartAI 48136 id 1)
class spell_hillsbrad_specimen_collected : public SpellScript
{
    PrepareSpellScript(spell_hillsbrad_specimen_collected);

    void UpdateAnger()
    {
        Player* player = GetHitPlayer();
        if (!player || !player->HasAura(SPELL_LETHALITY_ANALYZER))
            return;

        int32 maxPower = player->GetMaxPower(POWER_ALTERNATE);
        if (maxPower <= 0)
            return;

        int32 power = player->GetPower(POWER_ALTERNATE);
        uint8 level = 0;
        if (power * 2 >= maxPower)
            level = 3;
        else if (power * 5 >= maxPower * 2)
            level = 2;
        else if (power * 5 >= maxPower)
            level = 1;

        uint8 oldLevel = GetSlimeAngerLevel(player);
        if (level == oldLevel)
        {
            if (level)
                if (Aura* aura = player->GetAura(SlimeAngerSpells[level - 1]))
                    aura->RefreshDuration();
        }
        else
        {
            // Rising comes with its warning, to the sampler only; lower (a fresh meter after a relog) without one
            SetSlimeAngerLevel(player, level);
            if (level > oldLevel)
                if (Creature* slime = GetCaster() ? GetCaster()->ToCreature() : nullptr)
                    TalkToPlayer(slime, uint8(TALK_SLIMES_REACT_NEGATIVELY + level - 1), player);
        }

        // Sampling itself never starts combat, so a slime that the anger made hostile turns on the player who is sampling it
        // ("hostile to you and attack you on sight"), who may be standing still and so never come into its sight again
        if (Creature* slime = GetCaster() ? GetCaster()->ToCreature() : nullptr)
            if (slime->IsAlive() && slime->IsAIEnabled && !slime->isInCombat() && slime->IsHostileTo(player))
                slime->AI()->AttackStart(player);
    }

    void Register() override
    {
        AfterHit += SpellHitFn(spell_hillsbrad_specimen_collected::UpdateAnger);
    }
};

// 89784, 89785 - Slime Anger (Levels II and III): when one runs out, the slimes calm down by a level
class spell_hillsbrad_slime_anger : public AuraScript
{
    PrepareAuraScript(spell_hillsbrad_slime_anger);

    void CalmDown(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        if (GetTargetApplication()->GetRemoveMode() != AURA_REMOVE_BY_EXPIRE)
            return;

        if (Player* player = GetTarget()->ToPlayer())
            player->CastSpell(player, GetId() == SPELL_SLIME_ANGER_LEVEL_3 ? SPELL_SLIME_ANGER_LEVEL_2 : SPELL_SLIME_ANGER_LEVEL_1, true);
    }

    void Register() override
    {
        AfterEffectRemove += AuraEffectRemoveFn(spell_hillsbrad_slime_anger::CalmDown, EFFECT_0, SPELL_AURA_FORCE_REACTION, AURA_EFFECT_HANDLE_REAL);
    }
};

// The anger follows the meter, and goes with it: abandoning Studies in Lethality calms the slimes at once (MoP's QuestScript did it
// on the status NONE; the meter itself goes with spell_area when the quest leaves the log, RemoveActiveQuest -> SetQuestUpdate), and
// so do a login and leaving Hillsbrad, which give the player a fresh, empty meter (spell_area auras are never saved and are cast
// anew in the zone) while the Slime Anger auras are saved and kept: the slimes would stay hostile over an empty bar (ours).
class player_hillsbrad_studies_in_lethality : public PlayerScript
{
public:
    player_hillsbrad_studies_in_lethality() : PlayerScript("player_hillsbrad_studies_in_lethality") { }

    void OnQuestAbandon(Player* player, Quest const* quest) override
    {
        if (quest->GetQuestId() == QUEST_STUDIES_IN_LETHALITY)
            SetSlimeAngerLevel(player, 0);
    }

    void OnLogin(Player* player) override
    {
        if (GetSlimeAngerLevel(player))
            SetSlimeAngerLevel(player, 0);
    }

    void OnUpdateZone(Player* player, uint32 newZone, uint32 /*newArea*/) override
    {
        if (newZone != ZONE_HILLSBRAD_FOOTHILLS && GetSlimeAngerLevel(player))
            SetSlimeAngerLevel(player, 0);
    }
};

void AddSC_hillsbrad_purgation()
{
    RegisterSpellScript(spell_hillsbrad_specimen_collected);
    RegisterAuraScript(spell_hillsbrad_slime_anger);
    new player_hillsbrad_studies_in_lethality();
}
