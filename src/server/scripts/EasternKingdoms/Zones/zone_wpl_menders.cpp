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

// Western Plaguelands: the Menders' Stead quests (Zen'Kiki).
//
// Zen'Kiki, the Druid 26953 and A Different Approach 26954 (Escorting Zen'Kiki 83456 -> Zen'Kiki 44269) and Zen'Kiki and the
// Cultists 26955 (Escorting Zen'Kiki 83819 -> Zen'Kiki 44904). Adrine Towhide's SmartAI casts the escort spell on accept and
// spell_area keeps it on the player in Western Plaguelands while the quest is in progress (2026_11_20_65): an aura of a spell with
// spell_area rows is never saved (Aura::CanBeSaved) and is cast again at login, after a resurrection (UpdateZone), on entering the
// zone and on each status change of the quest (SetQuestUpdate); it goes on completion, abandon or leaving the zone
// (SpellInfo::CheckLocation). The spell's effect 0 summons Zen'Kiki as the player's personal guardian (SummonProperties 2882).

#include "ScriptMgr.h"
#include "ScriptedCreature.h"
#include "SmartAI.h"
#include "Player.h"
#include "SpellScript.h"
#include "SpellAuraEffects.h"
#include "TemporarySummon.h"
#include "ObjectAccessor.h"
#include "Timer.h"
#include <map>

namespace WplMenders
{
    enum
    {
        NPC_ZENKIKI_DRUID                   = 44269,    // 26953, 26954 (Escorting Zen'Kiki 83456)
        NPC_ZENKIKI_CULTISTS                = 44904,    // 26955 (Escorting Zen'Kiki 83819)
        NPC_CAPTIVE_PLAGUEBEAR              = 44902,
        NPC_DISEASED_HAWK                   = 44481,

        SPELL_ESCORTING_ZENKIKI_DRUID       = 83456,
        SPELL_ESCORTING_ZENKIKI_CULTISTS    = 83819,
        SPELL_REJUVENATION                  = 12160,
        SPELL_DISEASED_SPIT                 = 81236,

        SAY_ZENKIKI_POKED                   = 13,       // creature_text 44269 group 13 (2026_11_20_67)

        AREA_MENDERS_STEAD                  = 5367,
        DATA_BEAR_HEALED                    = 1         // 44902's SmartAI: Zen'Kiki's heal landed (2026_11_20_68)
    };

    float const ZenKikiCatchUpDistance  = 60.0f;
    float const ZenKikiAssistDistance   = 50.0f;
    float const WrathPullRange          = 60.0f;        // 83541's range

    uint32 ZenKikiEntryForSpell(uint32 spellId)
    {
        return spellId == SPELL_ESCORTING_ZENKIKI_CULTISTS ? uint32(NPC_ZENKIKI_CULTISTS) : uint32(NPC_ZENKIKI_DRUID);
    }

    std::list<Creature*> GetZenKikis(Unit* owner, uint32 entry)
    {
        std::list<Creature*> zenkikis;
        if (owner->IsInWorld())
            owner->GetAllMinionsByEntry(zenkikis, entry);
        return zenkikis;
    }

    void DismissZenKikis(Unit* owner, uint32 entry)
    {
        for (Creature* zenkiki : GetZenKikis(owner, entry))
            if (TempSummon* summon = zenkiki->ToTempSummon())
                summon->UnSummon();
    }

    // What a companion fighting for his master should attack: the master's melee target, else his selected target when it is
    // fighting him (a caster's spells set no melee victim), else whatever attacks him
    Unit* SelectMasterTarget(Creature* me, Unit* owner)
    {
        auto canFight = [me](Unit* target)
        {
            return target && target->IsAlive() && me->IsWithinDistInMap(target, ZenKikiAssistDistance) && me->IsValidAttackTarget(target);
        };

        if (canFight(owner->getVictim()))
            return owner->getVictim();

        if (Player* player = owner->ToPlayer())
            if (Unit* selected = player->GetSelectedUnit())
                if (selected->isInCombat() && selected->getVictim() && selected->getVictim()->GetCharmerOrOwnerOrSelf() == owner && canFight(selected))
                    return selected;

        for (Unit* attacker : *owner->getAttackers())
            if (canFight(attacker))
                return attacker;

        return nullptr;
    }

    bool IsPullableHawk(Creature* hawk)
    {
        return hawk && hawk->GetEntry() == NPC_DISEASED_HAWK && hawk->IsAlive() && !hawk->isInCombat() && !hawk->IsInEvadeMode()
            && hawk->IsAIEnabled && hawk->HasFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC);
    }
}

using namespace WplMenders;

// 83456, 83819 - Escorting Zen'Kiki (the aura, effect 2: a dummy)
// Legion before: nothing tied Zen'Kiki to the aura; he followed the player after the quest was done or abandoned, and once lost
// (his death, a guardian left behind on a flight) nothing brought him back. Now (ours, as MoP e4646886 / 45227c46):
//  - the aura's removal dismisses the player's Zen'Kiki of the spell (not at the player's death: the guardian goes with it,
//    Unit::RemoveAllControlled; the aura is removed too, and comes back through spell_area at the resurrection's UpdateZone, or
//    earlier as a ghost at a graveyard of the zone, where the summon script makes no Zen'Kiki; the periodic below brings him once
//    the player is alive);
//  - every 5 s a living Zen'Kiki left more than 60 yd behind is brought to the player (a guardian keeps his master's speed only out
//    of combat, and stays in a fight his master rode away from);
//  - every 5 s, with no living Zen'Kiki, an out-of-combat player on the ground gets a new one (the spell is cast again; Legion's
//    refresh keeps the aura, Aura::ModStackAmount). The sourced way back, asking Adrine Towhide or the camp Zen'Kiki, is in
//    2026_11_20_66.
class spell_wpl_escorting_zenkiki : public AuraScript
{
    PrepareAuraScript(spell_wpl_escorting_zenkiki);

    void CalcPeriodic(AuraEffect const* /*aurEff*/, bool& isPeriodic, int32& amplitude)
    {
        isPeriodic = true;
        amplitude = 5 * IN_MILLISECONDS;
    }

    void OnPeriodic(AuraEffect const* /*aurEff*/)
    {
        PreventDefaultAction();

        Player* player = GetTarget()->ToPlayer();
        if (!player || !player->IsInWorld() || player->IsBeingTeleported() || !player->IsAlive() || player->isInFlight()
            || player->GetVehicle() || player->IsFlying())
            return;

        uint32 const spellId = GetId();
        Creature* zenkiki = nullptr;
        for (Creature* minion : GetZenKikis(player, ZenKikiEntryForSpell(spellId)))
            if (minion->IsAlive())
                zenkiki = minion;

        if (!zenkiki)
        {
            if (player->isInCombat())
                return;

            // Not from inside the aura's own tick: the cast refreshes this aura
            player->AddDelayedEvent(100, [player, spellId]()
            {
                if (!player->IsInWorld() || !player->IsAlive() || !player->HasAura(spellId) || player->isInFlight() || player->GetVehicle())
                    return;

                for (Creature* minion : GetZenKikis(player, ZenKikiEntryForSpell(spellId)))
                    if (minion->IsAlive())
                        return;

                player->CastSpell(player, spellId, true);
            });
            return;
        }

        if (zenkiki->GetVehicle() || zenkiki->IsWithinDistInMap(player, ZenKikiCatchUpDistance))
            return;

        // Whatever he was fighting is out of his master's reach by now: the evade ends the fight
        if ((zenkiki->isInCombat() || zenkiki->getVictim()) && zenkiki->IsAIEnabled)
            zenkiki->AI()->EnterEvadeMode();

        Position const pos = player->GetNearPosition(player->GetObjectSize(), 0.0f);
        zenkiki->NearTeleportTo(pos.GetPositionX(), pos.GetPositionY(), pos.GetPositionZ(), player->GetOrientation());
        zenkiki->GetMotionMaster()->Clear();
        zenkiki->GetMotionMaster()->MoveFollow(player, PET_FOLLOW_DIST, zenkiki->GetFollowAngle());
    }

    void AfterRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        if (GetTargetApplication()->GetRemoveMode() == AURA_REMOVE_BY_DEATH)
            return;

        DismissZenKikis(GetTarget(), ZenKikiEntryForSpell(GetId()));
    }

    void Register() override
    {
        DoEffectCalcPeriodic += AuraEffectCalcPeriodicFn(spell_wpl_escorting_zenkiki::CalcPeriodic, EFFECT_2, SPELL_AURA_DUMMY);
        OnEffectPeriodic += AuraEffectPeriodicFn(spell_wpl_escorting_zenkiki::OnPeriodic, EFFECT_2, SPELL_AURA_DUMMY);
        AfterEffectRemove += AuraEffectRemoveFn(spell_wpl_escorting_zenkiki::AfterRemove, EFFECT_2, SPELL_AURA_DUMMY, AURA_EFFECT_HANDLE_REAL);
    }
};

// 83456, 83819 - Escorting Zen'Kiki (the summon, effect 0)
// Legion's summon slot 6 never evicts the older summon (TempSummon::InitStats: only listed spells/properties do), and the spell is
// cast twice on accept (Adrine's SmartAI and spell_area) and again by every ask-back: each cast left one more Zen'Kiki following.
// The player's older Zen'Kiki of the spell is now dismissed before the core's summon runs (ours, MoP's one at a time). The zone's
// spell_area also casts the spell for a ghost reaching a graveyard of the zone and for a player flying into it on a taxi
// (UpdateZoneDependentAuras has no alive or taxi check, triggered casts skip the dead-caster check): the aura is kept, but no
// Zen'Kiki is summoned then; spell_wpl_escorting_zenkiki's periodic summons him once the player is alive and on the ground.
class spell_wpl_escorting_zenkiki_summon : public SpellScript
{
    PrepareSpellScript(spell_wpl_escorting_zenkiki_summon);

    void HandleSummon(SpellEffIndex effIndex)
    {
        Unit* caster = GetCaster();
        if (!caster)
            return;

        DismissZenKikis(caster, ZenKikiEntryForSpell(GetSpellInfo()->Id));

        if (!caster->IsAlive() || caster->isInFlight())
            PreventHitDefaultEffect(effIndex);
    }

    void Register() override
    {
        OnEffectHit += SpellEffectFn(spell_wpl_escorting_zenkiki_summon::HandleSummon, EFFECT_0, SPELL_EFFECT_SUMMON);
    }
};

// 44269, 44904 - Zen'Kiki (the player's companion in 26953-26955)
// Legion before: a plain SmartAI guardian, aggressive (Guardian::InitStats) and attacking every hostile in sight
// (SmartAI::MoveInLineOfSight), so he pulled every pack along the road and stayed in fights his master rode away from. Now (ours,
// as MoP 45227c46): defensive, he starts no fight, joins his master's (26953's wildlife kills need him near), defends himself, and
// while his master rides he follows and leaves a fight nobody is having with him. His SmartAI rows (follow, Wrath, the form antics,
// the 26954 click, the 26955 heal) keep running: every override calls the SmartAI base. Only his master's click counts, and not
// from the saddle (Wowhead, A Different Approach: "you must NOT be mounted").
struct npc_wpl_zenkiki_escort : public SmartAI
{
    explicit npc_wpl_zenkiki_escort(Creature* creature) : SmartAI(creature) { }

    void IsSummonedBy(Unit* summoner) override
    {
        me->SetReactState(REACT_DEFENSIVE);
        _assistTimer = 1 * IN_MILLISECONDS;

        // His greeting and Mark of the Wild (JUST_SUMMONED rows) only when he joins at the Menders' Stead (Adrine's accept, the
        // ask-backs, a login there), not on every login, zone entry or automatic re-summon in the field
        if (summoner->GetAreaId() == AREA_MENDERS_STEAD)
            SmartAI::IsSummonedBy(summoner);
    }

    void MoveInLineOfSight(Unit* /*who*/) override { }

    void AttackStart(Unit* who) override
    {
        if (!who)
            return;

        // Riding past: only what has turned on Zen'Kiki himself
        Unit* owner = me->GetCharmerOrOwner();
        if (owner && owner->IsMounted() && who->getVictim() != me)
            return;

        SmartAI::AttackStart(who);
    }

    void OnSpellClick(Unit* clicker) override
    {
        if (!clicker || clicker != me->GetCharmerOrOwner() || clicker->IsMounted())
            return;

        SmartAI::OnSpellClick(clicker);
    }

    // 44904 - Zen'Kiki and the Cultists 26955. A Cultist Cage opened sets data 0 = 1 on every 44904 within 10 yd (the cages'
    // SmartAI); his rows 1-2 (Legion's) then cast Rejuvenation 12160 on the Captive Plaguebear and credit his owner. Two faults
    // there: a door's state change reaches its SmartAI twice (GameObject::UseDoorOrButton), and a closed empty cage can be opened
    // again, so two openings of one cage finished the quest; and the heal never landed (a player's minion is PvP-attackable,
    // Unit::SetMinion, and may assist a creature only with the CAN_ASSIST type flags, Unit::_IsValidAssistTarget: 44902 has none),
    // so the bear never turned brown (2026_11_20_68). Now each living bear counts once per Zen'Kiki (no bear near: no credit),
    // Legion's rows still run for it, and the heal is applied by the bear on itself in Zen'Kiki's name (a self-cast passes the
    // assist check), which tells the bear's SmartAI to change its coat.
    void SetData(uint32 id, uint32 value) override
    {
        if (me->GetEntry() != NPC_ZENKIKI_CULTISTS || id != 0 || value != 1)
        {
            SmartAI::SetData(id, value);
            return;
        }

        Creature* bear = nullptr;
        std::list<Creature*> bears;
        me->GetCreatureListWithEntryInGrid(bears, NPC_CAPTIVE_PLAGUEBEAR, 10.0f);
        for (Creature* candidate : bears)
        {
            if (!candidate->IsAlive() || candidate->IsDespawn())
                continue;

            auto itr = _healedBears.find(candidate->GetGUID());
            if (itr != _healedBears.end() && GetMSTimeDiffToNow(itr->second) < BearCreditCooldown)
                continue;

            if (!bear || me->GetDistance(candidate) < me->GetDistance(bear))
                bear = candidate;
        }

        if (!bear)
            return;

        _healedBears[bear->GetGUID()] = getMSTime();
        SmartAI::SetData(id, value);

        bear->CastSpell(bear, SPELL_REJUVENATION, true, nullptr, nullptr, me->GetGUID());
        if (bear->IsAIEnabled)
            bear->AI()->SetData(DATA_BEAR_HEALED, 1);
    }

    void UpdateAI(uint32 diff) override
    {
        if (_assistTimer <= diff)
        {
            _assistTimer = 1 * IN_MILLISECONDS;
            UpdateAssist();
        }
        else
            _assistTimer -= diff;

        SmartAI::UpdateAI(diff);
    }

private:
    void UpdateAssist()
    {
        Unit* owner = me->GetCharmerOrOwner();
        if (!owner || !me->IsAlive() || me->GetVehicle() || me->IsInEvadeMode())
            return;

        if (owner->IsMounted())
        {
            // His master's fight put him in combat (minions follow their master into combat): nothing to do there now
            if (me->isInCombat() && me->getAttackers()->empty())
                EnterEvadeMode();
            return;
        }

        if (!me->getVictim() && owner->isInCombat())
            if (Unit* victim = SelectMasterTarget(me, owner))
                AttackStart(victim);
    }

    uint32 _assistTimer = 1 * IN_MILLISECONDS;
    std::map<ObjectGuid, uint32> _healedBears;              // 44904: bears already counted (a bear despawns 7 s after its cage opens)
    static uint32 const BearCreditCooldown = 60 * IN_MILLISECONDS;  // the bear respawns after 120 s and counts again
};

// 44481 - Diseased Hawk (A Different Approach 26954)
// The hawks circle the hill immune to players (both TDBs: unit_flags 0x100) until Zen'Kiki's Wrath pulls one down (Wowhead: "you
// can't tame or attack them unless he pulls them down"). Legion before: no AIName (AggressorAI from the AI selector, casting its
// creature_template_spell Diseased Spit), unit_flags 0: the hawks dived on everyone on the hilltop and could be fought and tamed
// without Zen'Kiki. In Legion IMMUNE_TO_PC stops players hitting the hawk but not the hawk attacking players (Creature::
// canStartAttack checks only IMMUNE_TO_NPC) and combat drops the flag (Unit::SetInCombatState). So while flagged the hawk ignores
// players and their companions by sight and by any other AttackStart; it is defensive (Creature::CanAssistTo needs aggressive)
// and calls no help. Reset() sets the flag again: it runs in every evade (CreatureAI::_EnterEvadeMode) and at respawn (respawn
// itself keeps runtime unit flags).
// Diseased Spit as in the TDB: 5-8 s into the fight, then every 12-15 s on its target.
struct npc_wpl_diseased_hawk : public ScriptedAI
{
    explicit npc_wpl_diseased_hawk(Creature* creature) : ScriptedAI(creature) { }

    void Reset() override
    {
        _spitTimer = 0;
        me->SetReactState(REACT_DEFENSIVE);
        if (!me->isInCombat())
            me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC);
    }

    bool IsImmuneToPlayers() const
    {
        return me->HasFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC);
    }

    void MoveInLineOfSight(Unit* who) override
    {
        if (IsImmuneToPlayers())
            return;

        ScriptedAI::MoveInLineOfSight(who);
    }

    void AttackStart(Unit* who) override
    {
        if (!who || (IsImmuneToPlayers() && who->GetCharmerOrOwnerPlayerOrPlayerItself()))
            return;

        ScriptedAI::AttackStart(who);
    }

    void EnterCombat(Unit* /*who*/) override
    {
        me->SetNoCallAssistance(true);
        _spitTimer = urand(5 * IN_MILLISECONDS, 8 * IN_MILLISECONDS);
    }

    void UpdateAI(uint32 diff) override
    {
        if (!UpdateVictim())
            return;

        // AttackStop clears it (Feign Death, Vanish), and the next Attack would call the other hawks
        me->SetNoCallAssistance(true);

        if (me->HasUnitState(UNIT_STATE_CASTING))
            return;

        if (_spitTimer <= diff)
        {
            DoCastVictim(SPELL_DISEASED_SPIT);
            _spitTimer = urand(12 * IN_MILLISECONDS, 15 * IN_MILLISECONDS);
        }
        else
            _spitTimer -= diff;

        DoMeleeAttackIfReady();
    }

private:
    uint32 _spitTimer = 0;
};

// 83541 - Wrath (Zen'Kiki 44269's spellclick row on A Different Approach 26954)
// A dummy aura on the nearest Diseased Hawk (TARGET_UNIT_NEARBY_ENTRY, 60 yd; the source-13 condition names the hawk). Checked in
// Legion's code (U2): with an implicit-target condition the nearby search keeps whatever passes the condition
// (WorldObjectSpellTargetCheck returns the condition result; CheckTarget's is unused) and AddUnitTarget skips the validity check;
// the spell is positive and IGNORE_HIT_RESULT, so it hits the hostile IMMUNE_TO_PC hawk without starting combat. Now: the nearest
// hawk still circling (not one already fighting) is pulled at the player who clicked and tapped by him (Wowhead: "Even if you are
// in Stealth, when Zen'Kiki casts Wrath on a bird, the bird will attack you"); Zen'Kiki answers each poke (BroadcastText
// 44952-44954).
class spell_wpl_zenkiki_wrath : public SpellScript
{
    PrepareSpellScript(spell_wpl_zenkiki_wrath);

    Player* GetClicker() const
    {
        Unit* caster = GetCaster();
        return caster ? caster->GetCharmerOrOwnerPlayerOrPlayerItself() : nullptr;
    }

    void HandleCast()
    {
        if (Creature* zenkiki = GetCaster()->ToCreature())
            if (zenkiki->IsAIEnabled)
                if (Player* player = GetClicker())
                    zenkiki->AI()->Talk(SAY_ZENKIKI_POKED, player->GetGUID());
    }

    void SelectHawk(WorldObject*& target)
    {
        Creature* chosen = target ? target->ToCreature() : nullptr;
        if (IsPullableHawk(chosen))
            return;

        Unit* caster = GetCaster();
        std::list<Creature*> hawks;
        caster->GetCreatureListWithEntryInGrid(hawks, NPC_DISEASED_HAWK, WrathPullRange);
        Creature* nearest = nullptr;
        for (Creature* hawk : hawks)
            if (IsPullableHawk(hawk) && (!nearest || caster->GetDistance(hawk) < caster->GetDistance(nearest)))
                nearest = hawk;

        if (nearest)
            target = nearest;
    }

    void HandleHit(SpellEffIndex /*effIndex*/)
    {
        Creature* hawk = GetHitCreature();
        Player* player = GetClicker();
        // An evading hawk is out of combat but refuses to attack: it would keep the flag off for good
        if (!IsPullableHawk(hawk) || !player || !player->IsAlive() || !player->IsInWorld())
            return;

        hawk->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC);
        hawk->SetNoCallAssistance(true);
        hawk->SetNoSearchAssistance(true);
        hawk->SetLootRecipient(player);
        hawk->AI()->AttackStart(player);

        if (!hawk->isInCombat())
            hawk->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC);
    }

    void Register() override
    {
        OnCast += SpellCastFn(spell_wpl_zenkiki_wrath::HandleCast);
        OnObjectTargetSelect += SpellObjectTargetSelectFn(spell_wpl_zenkiki_wrath::SelectHawk, EFFECT_0, TARGET_UNIT_NEARBY_ENTRY);
        OnEffectHitTarget += SpellEffectFn(spell_wpl_zenkiki_wrath::HandleHit, EFFECT_0, SPELL_EFFECT_APPLY_AURA);
    }
};

void AddSC_wpl_menders()
{
    RegisterAuraScript(spell_wpl_escorting_zenkiki);
    RegisterSpellScript(spell_wpl_escorting_zenkiki_summon);
    RegisterCreatureAI(npc_wpl_zenkiki_escort);
    RegisterCreatureAI(npc_wpl_diseased_hawk);
    RegisterSpellScript(spell_wpl_zenkiki_wrath);
}
