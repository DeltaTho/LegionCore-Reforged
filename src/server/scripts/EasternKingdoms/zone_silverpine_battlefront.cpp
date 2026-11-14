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

// Silverpine Forest: Ambermill, the Battlefront, Pyrewood and Cities in Dust.

#include "ScriptMgr.h"
#include "ScriptedCreature.h"
#include "SpellScript.h"
#include "SpellAuraEffects.h"
#include "SpellMgr.h"
#include "Player.h"
#include "TemporarySummon.h"
#include "WorldSession.h"
#include "ObjectAccessor.h"

/*######
## The Battlefront: Godfrey, Walden and Ashbury go with the player (Taking the Battlefront to On Her Majesty's Secret Service)
######*/

enum BattlefrontCompanions
{
    NPC_GODFREY_BATTLEFRONT                     = 45878,
    NPC_WALDEN_BATTLEFRONT                      = 45879,
    NPC_ASHBURY_BATTLEFRONT                     = 45880,

    SPELL_BATTLEFRONT_SUMMON_MASTER_AURA        = 85516,
    SPELL_SUMMON_GODFREY_BATTLEFRONT            = 85517,
    SPELL_SUMMON_WALDEN_BATTLEFRONT             = 85518,
    SPELL_SUMMON_ASHBURY_BATTLEFRONT            = 85519,

    BATTLEFRONT_COMPANION_COUNT                 = 3
};

static uint32 const BattlefrontCompanionSummonSpells[BATTLEFRONT_COMPANION_COUNT] =
{
    SPELL_SUMMON_GODFREY_BATTLEFRONT, SPELL_SUMMON_WALDEN_BATTLEFRONT, SPELL_SUMMON_ASHBURY_BATTLEFRONT
};

static uint32 const BattlefrontCompanionEntries[BATTLEFRONT_COMPANION_COUNT] =
{
    NPC_GODFREY_BATTLEFRONT, NPC_WALDEN_BATTLEFRONT, NPC_ASHBURY_BATTLEFRONT
};

// The player's own summons of an entry (Unit::GetSummonList holds every TempSummon whose summoner is the unit), alive
static Creature* FindOwnSummon(Unit* owner, uint32 entry, float range)
{
    for (ObjectGuid const& guid : *owner->GetSummonList(entry))
        if (Creature* summon = ObjectAccessor::GetCreature(*owner, guid))
            if (summon->IsAlive() && summon->IsWithinDistInMap(owner, range))
                return summon;
    return nullptr;
}

// Whether one of Battlefront Summon Master Aura's spell_area rows still gives it to the player where they are
static bool IsBattlefrontAuraStillGiven(Player* player)
{
    uint32 zone = 0, area = 0;
    player->GetZoneAndAreaId(zone, area);

    SpellAreaMapBounds bounds = sSpellMgr->GetSpellAreaMapBounds(SPELL_BATTLEFRONT_SUMMON_MASTER_AURA);
    for (SpellAreaMap::const_iterator itr = bounds.first; itr != bounds.second; ++itr)
        if (itr->second.IsFitToRequirements(player, zone, area))
            return true;
    return false;
}

static void DismissBattlefrontCompanions(Unit* owner)
{
    // the summon spells also leave a hidden, permanent dummy aura on the player (effect 1): it goes with the companions
    for (uint32 spellId : BattlefrontCompanionSummonSpells)
        owner->RemoveAurasDueToSpell(spellId);

    for (uint32 entry : BattlefrontCompanionEntries)
    {
        std::list<Creature*> companions;
        for (ObjectGuid const& guid : *owner->GetSummonList(entry))
            if (Creature* companion = ObjectAccessor::GetCreature(*owner, guid))
                companions.push_back(companion);

        for (Creature* companion : companions)
            companion->DespawnOrUnsummon();
    }
}

// 85516 - Battlefront Summon Master Aura
// spell_area gives it in Silverpine Forest from Taking the Battlefront until On Her Majesty's Secret Service is turned in, and to
// characters who reached On Her Majesty's Secret Service under Legion's old chain while Of No Consequence, Lessons in Fear or
// 7th Legion Battle Plans is still in their log (only Ashbury and Walden end those).
// Godfrey, Walden and Ashbury (85517-85519, guardians of SummonProperties 3045) are summoned when the aura comes and whenever one
// of them is missing (after a login, a death, a flight or a teleport) or left far behind, and leave with it. Spell::SummonGuardian
// already makes a guardian follow its owner; the three come out on one spot, so each is put on its own follow spot at once
// (Unit::SetMinion spreads their follow angles, overwriting any angle a script sets). Battlefront Broadcast (85515, the
// periodic trigger) is not needed. Player::SetQuestUpdate applies and removes spell_area auras on every quest status change, so
// no periodic quest check is needed either.
class spell_silverpine_battlefront_summon_master_aura : public AuraScript
{
    PrepareAuraScript(spell_silverpine_battlefront_summon_master_aura);

    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_SUMMON_GODFREY_BATTLEFRONT, SPELL_SUMMON_WALDEN_BATTLEFRONT, SPELL_SUMMON_ASHBURY_BATTLEFRONT });
    }

    void OnApply(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        if (Player* player = GetTarget()->ToPlayer())
            if (player->IsInWorld())
                SummonMissingCompanions(player);
    }

    // SetQuestUpdate removes a spell_area aura when a row keyed on the changed quest stops fitting, without looking at the rows
    // keyed on other quests: handing in Of No Consequence with Lessons in Fear still open (old-chain characters) took the aura away
    // although another row still gives it. The companions then stay and the aura comes back.
    void AfterRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        Unit* target = GetTarget();
        Player* player = target->ToPlayer();
        if (player && player->IsInWorld() && player->IsAlive() && !player->GetSession()->PlayerLogout() && IsBattlefrontAuraStillGiven(player))
        {
            player->AddDelayedEvent(500, [player]() -> void
            {
                if (player->HasAura(SPELL_BATTLEFRONT_SUMMON_MASTER_AURA))
                    return;

                if (player->IsInWorld() && player->IsAlive() && IsBattlefrontAuraStillGiven(player))
                    player->CastSpell(player, SPELL_BATTLEFRONT_SUMMON_MASTER_AURA, true);

                if (!player->HasAura(SPELL_BATTLEFRONT_SUMMON_MASTER_AURA))
                    DismissBattlefrontCompanions(player);
            });
            return;
        }

        DismissBattlefrontCompanions(target);
    }

    void CalcPeriodic(AuraEffect const* /*aurEff*/, bool& isPeriodic, int32& amplitude)
    {
        isPeriodic = true;
        amplitude = 5 * IN_MILLISECONDS;
    }

    void OnPeriodic(AuraEffect const* /*aurEff*/)
    {
        PreventDefaultAction();

        if (Player* player = GetTarget()->ToPlayer())
            if (player->IsInWorld())
                SummonMissingCompanions(player);
    }

    void Register() override
    {
        OnEffectApply += AuraEffectApplyFn(spell_silverpine_battlefront_summon_master_aura::OnApply, EFFECT_0, SPELL_AURA_DUMMY, AURA_EFFECT_HANDLE_REAL);
        AfterEffectRemove += AuraEffectRemoveFn(spell_silverpine_battlefront_summon_master_aura::AfterRemove, EFFECT_0, SPELL_AURA_DUMMY, AURA_EFFECT_HANDLE_REAL);
        DoEffectCalcPeriodic += AuraEffectCalcPeriodicFn(spell_silverpine_battlefront_summon_master_aura::CalcPeriodic, EFFECT_1, SPELL_AURA_PERIODIC_TRIGGER_SPELL);
        OnEffectPeriodic += AuraEffectPeriodicFn(spell_silverpine_battlefront_summon_master_aura::OnPeriodic, EFFECT_1, SPELL_AURA_PERIODIC_TRIGGER_SPELL);
    }

private:
    // One of each, the player's own: a companion that is dead or left far behind is replaced
    static void SummonMissingCompanions(Player* player)
    {
        if (!player->IsAlive() || player->isInFlight() || player->GetVehicle())
            return;

        bool summoned[BATTLEFRONT_COMPANION_COUNT] = { };
        bool anySummoned = false;
        for (uint8 i = 0; i < BATTLEFRONT_COMPANION_COUNT; ++i)
        {
            bool found = false;
            std::list<Creature*> stale;
            for (ObjectGuid const& guid : *player->GetSummonList(BattlefrontCompanionEntries[i]))
            {
                if (Creature* companion = ObjectAccessor::GetCreature(*player, guid))
                {
                    if (!found && companion->IsAlive() && companion->IsWithinDistInMap(player, 100.0f))
                        found = true;
                    else
                        stale.push_back(companion);
                }
            }

            for (Creature* companion : stale)
                companion->DespawnOrUnsummon();

            if (found)
                continue;

            player->CastSpell(player, BattlefrontCompanionSummonSpells[i], true);
            summoned[i] = true;
            anySummoned = true;
        }

        if (!anySummoned)
            return;

        // The follow angles are final once all three are there: put each one summoned on its spot, and let every one out of combat
        // follow with its own angle
        for (uint8 i = 0; i < BATTLEFRONT_COMPANION_COUNT; ++i)
        {
            Creature* companion = FindOwnSummon(player, BattlefrontCompanionEntries[i], 100.0f);
            if (!companion)
                continue;

            // Guardian::InitStats makes them aggressive: they would charge every enemy across the Battlefront. They defend
            // themselves and the player instead (MoP: defensive on summon).
            if (summoned[i])
                companion->SetReactState(REACT_DEFENSIVE);

            if (companion->isInCombat())
                continue;

            if (summoned[i])
            {
                float x, y, z;
                player->GetClosePoint(x, y, z, companion->GetObjectSize(), companion->GetFollowDistance(), companion->GetFollowAngle());
                companion->NearTeleportTo(x, y, z, player->GetOrientation());
            }

            companion->GetMotionMaster()->Clear(false);
            companion->GetMotionMaster()->MoveFollow(player, companion->GetFollowDistance(), companion->GetFollowAngle());
        }
    }
};

void AddSC_silverpine_battlefront()
{
    RegisterAuraScript(spell_silverpine_battlefront_summon_master_aura);
}
