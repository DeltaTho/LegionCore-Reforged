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

// Western Plaguelands: shared valkyr code (see internal notes plan.md).
//
// The Enthralled Val'kyr of When Death is Not Enough (26937) and Combat Training (26938) on Felstone Field, the Forsaken Troopers
// she raises and mobilizes, and the bond aura that keeps her with the player. Written for Felstone (scope C); the second battle of
// Andorhal (scope B, Ace in the Hole 27089) extends the same code where the [B: ...] notes say. Ported from MoP 5.4.8
// zone_western_plaguelands.cpp (cebc46ef), with Legion's summon and AI rules.
//
// Interface (namespace WplValkyr):
//   IsQuestInLog(player, questId)          incomplete or complete
//   GetWantedValkyrEntry(player)           NPC_ENTHRALLED_VALKYR_PET during 26938 and Ace in the Hole 27089, NPC_ENTHRALLED_VALKYR_GUARDIAN
//                                          during 26937, else 0
//   IsInValkyrArea(player, entry)          where she is called: area group 2726 of 84016/84149 (Felstone 199, Charred Outpost 5392); for
//                                          27089 area group 2705 of 84198 (Andorhal 193)
//   FindValkyrOf(player, entry)            the player's living val'kyr of that entry (his minions), any distance on the map
//   DismissSurplusValkyrs(player, keep)    unsummons every val'kyr (both entries) of the player except `keep` (may be nullptr)
//   SummonValkyr(player, entry)            Map::SummonCreature with SummonProperties 3030 (guardian) / 3032 (pet, so the pet bar shows
//                                          Call to Arms from spell1), duration 0, spell id 0. Never cast 84016/84149 for her: a summon
//                                          created by a spell takes the spell's RequiredAreasID (TempSummon::InitStats) and is
//                                          unsummoned once she leaves area group 2726 (TempSummon::CheckLocation). Legion's summon
//                                          slots don't evict an older summon, and Unit::SetMinion doesn't make a second pet of the
//                                          same entry the pet: call it only when FindValkyrOf found none (bring a living one back with
//                                          NearTeleportTo, as the bond aura does).
//   SelectOwnerTarget(me, owner, range)    what a helper of `owner` should fight: his melee target, else one of his attackers, else
//                                          his selected unit while it is in combat; nullptr if none (also used by the minutemen)
//   spell_wpl_bond_of_the_valkyr           84204 aura (spell_area, zone 28): every 5 s calls her inside IsInValkyrArea, swaps her,
//                                          brings back one left behind, and dismisses her outside IsInValkyrArea (the aura stays)
//   npc_wpl_enthralled_valkyr              44491, 45080: passive, follows her master, never fights
//   spell_wpl_notify_valkyr                84145, 84195 (Andorhal): a dying body's cast on its killer; his val'kyr raises it (84143 ->
//                                          84187 kill credit 45089 / 84197 -> 84196 kill credit 45102 to her master) and a risen trooper
//                                          stands up where it fell
//   IsCallableTrooper(creature)            the entries Call to Arms may call: 45085 and the Andorhal risen troopers 45058-45061
//   spell_wpl_call_to_arms                 84155 (the pet's bar): a callable trooper hit joins the caster's master (SetGUID
//                                          DATA_TROOPER_MOBILIZE); any other creature is left alone
//   npc_wpl_forsaken_trooper               45085 (Felstone, Generic Quest Invisibility 4 82343 from its addon), 45048-45050 (risen on
//                                          Felstone: salute and walk off), 45058-45061 (risen in Andorhal: wait for the raiser's Call
//                                          to Arms, Ace in the Hole credit 45103, take the master's phases). Mobilized: its master
//                                          becomes its owner as the core reads it (SetCreatorGUID = UNIT_FIELD_CREATED_BY, which
//                                          GetOwnerGUID returns; SetOwnerGUID only writes the client field SUMMONED_BY), so its kills
//                                          and damage count for him and attackers see his PvP state; PvP-attackable, follows, fights
//                                          what its master fights, credit 45090; released when the
//                                          quest leaves his log, he dies or goes 80 yd away, or after 10 min (a static one respawns).
//                                          GetGUID(DATA_TROOPER_OWNER) returns its master.
//   RegisterWplValkyrScripts()             registers the five scripts above. Called ONCE, from AddSC_wpl_felstone_hearthglen; another
//                                          section file must not call it again (the script names would be registered twice).

#ifndef WPL_VALKYR_H
#define WPL_VALKYR_H

#include "ScriptMgr.h"
#include "ScriptedCreature.h"
#include "Player.h"
#include "SpellScript.h"
#include "SpellAuras.h"
#include "SpellAuraEffects.h"
#include "SpellMgr.h"
#include "SpellInfo.h"
#include "TemporarySummon.h"
#include "ObjectAccessor.h"
#include "DB2Stores.h"
#include "PetDefines.h"

namespace WplValkyr
{

enum Data
{
    QUEST_WHEN_DEATH_IS_NOT_ENOUGH              = 26937,
    QUEST_COMBAT_TRAINING_HORDE                 = 26938,

    NPC_ENTHRALLED_VALKYR_GUARDIAN              = 44491,
    NPC_ENTHRALLED_VALKYR_PET                   = 45080,
    NPC_FORSAKEN_TROOPER_FELSTONE               = 45085,
    NPC_FT_FELSTONE_01                          = 45048,
    NPC_FT_FELSTONE_02                          = 45049,
    NPC_FT_FELSTONE_03                          = 45050,
    NPC_FELSTONE_CHARM_CREDIT                   = 45090,

    // Ace in the Hole (scope B: the second battle of Andorhal)
    QUEST_ACE_IN_THE_HOLE                       = 27089,
    NPC_FT_ANDORHAL_01                          = 45058,
    NPC_FT_ANDORHAL_02                          = 45059,
    NPC_FT_ANDORHAL_03                          = 45060,
    NPC_FT_ANDORHAL_04                          = 45061,
    NPC_ANDORHAL_CHARM_CREDIT                   = 45103,

    SPELL_SUMMON_ENTHRALLED_VALKYR_GUARDIAN     = 84016,    // area group 2726: only its area is read here, never cast
    SPELL_SUMMON_ENTHRALLED_VALKYR_PET          = 84149,    // area group 2726: only its area is read here, never cast
    SPELL_SUMMON_ENTHRALLED_VALKYR_ANDORHAL     = 84198,    // area group 2705 (Andorhal 193): only its area is read here, never cast
    SPELL_RAISE_FORSAKEN_FELSTONE               = 84143,    // triggers 84187 Kill Credit 45089 on the caster's master
    SPELL_RAISE_FORSAKEN_ANDORHAL               = 84197,    // triggers 84196 Kill Credit 45102 on the caster's master
    SPELL_NOTIFY_VALKYR_ANDORHAL                = 84195,
    SPELL_GENERIC_QUEST_INVISIBILITY_4          = 82343,

    SUMMON_PROPERTIES_VALKYR_GUARDIAN           = 3030,     // 84016's: ally, guardian (flag 0x200), slot 6
    SUMMON_PROPERTIES_VALKYR_PET                = 3032,     // 84149's: pet category, slot 6

    DATA_TROOPER_RAISER                         = 1,
    DATA_TROOPER_MOBILIZE                       = 2,
    DATA_TROOPER_OWNER                          = 3,

    EVENT_TROOPER_STAND                         = 1,
    EVENT_TROOPER_SALUTE                        = 2,
    EVENT_TROOPER_LEAVE                         = 3,
    EVENT_TROOPER_CHECK_OWNER                   = 4,
    EVENT_TROOPER_DISMISS                       = 5,
    EVENT_TROOPER_EXPIRE                        = 6,

    EVENT_VALKYR_FOLLOW                         = 1
};

inline bool IsQuestInLog(Player* player, uint32 questId)
{
    QuestStatus status = player->GetQuestStatus(questId);
    return status == QUEST_STATUS_INCOMPLETE || status == QUEST_STATUS_COMPLETE;
}

inline uint32 GetWantedValkyrEntry(Player* player)
{
    // Ace in the Hole: the same pet, with Call to Arms on its bar ("use your Call to Arms ability", quest text)
    if (IsQuestInLog(player, QUEST_COMBAT_TRAINING_HORDE) || IsQuestInLog(player, QUEST_ACE_IN_THE_HOLE))
        return NPC_ENTHRALLED_VALKYR_PET;
    if (IsQuestInLog(player, QUEST_WHEN_DEATH_IS_NOT_ENOUGH))
        return NPC_ENTHRALLED_VALKYR_GUARDIAN;
    return 0;
}

// Whether the player stands where the spell may be cast (its SpellCastingRequirements area group, SpellInfo::CheckLocation)
inline bool IsInSpellArea(Player* player, uint32 spellId)
{
    SpellInfo const* spellInfo = sSpellMgr->GetSpellInfo(spellId);
    if (!spellInfo)
        return false;

    uint32 zone, area;
    player->GetZoneAndAreaId(zone, area);
    return spellInfo->CheckLocation(player->GetMapId(), zone, area, player) == SPELL_CAST_OK;
}

// Where the quest calls her: the area group of her 7.3.5 summon spells (84016 and 84149: 2726 = Felstone Field 199 and the Charred
// Outpost 5392). Bond of the Val'kyr covers the whole zone (spell_area 28), but she is with her master only inside this area: "when
// you go out of the designated questing area, the Val'kyr disappears" (Wowhead 26937, 2011); the bond calls her back on return.
inline bool IsInValkyrArea(Player* player, uint32 entry)
{
    if (entry == NPC_ENTHRALLED_VALKYR_GUARDIAN)
        return IsInSpellArea(player, SPELL_SUMMON_ENTHRALLED_VALKYR_GUARDIAN);

    // Ace in the Hole calls the pet in Andorhal: the area group of 84198, the 7.3.5 summon for this quest (2705 = Andorhal 193)
    return (IsQuestInLog(player, QUEST_COMBAT_TRAINING_HORDE) && IsInSpellArea(player, SPELL_SUMMON_ENTHRALLED_VALKYR_PET))
        || (IsQuestInLog(player, QUEST_ACE_IN_THE_HOLE) && IsInSpellArea(player, SPELL_SUMMON_ENTHRALLED_VALKYR_ANDORHAL));
}

inline bool IsLiveValkyr(Creature* valkyr)
{
    return valkyr && valkyr->IsInWorld() && valkyr->IsAlive() && !valkyr->IsDespawn();
}

inline Creature* FindValkyrOf(Player* player, uint32 entry)
{
    std::list<Creature*> valkyrs;
    player->GetAllMinionsByEntry(valkyrs, entry);
    for (Creature* valkyr : valkyrs)
        if (IsLiveValkyr(valkyr))
            return valkyr;
    return nullptr;
}

inline void DismissSurplusValkyrs(Player* player, Creature* keep)
{
    for (uint32 entry : { uint32(NPC_ENTHRALLED_VALKYR_GUARDIAN), uint32(NPC_ENTHRALLED_VALKYR_PET) })
    {
        std::list<Creature*> valkyrs;
        player->GetAllMinionsByEntry(valkyrs, entry);
        for (Creature* valkyr : valkyrs)
            if (valkyr != keep && !valkyr->IsDespawn())
                valkyr->DespawnOrUnsummon();
    }
}

inline TempSummon* SummonValkyr(Player* player, uint32 entry)
{
    SummonPropertiesEntry const* properties = sSummonPropertiesStore.LookupEntry(entry == NPC_ENTHRALLED_VALKYR_PET
        ? SUMMON_PROPERTIES_VALKYR_PET : SUMMON_PROPERTIES_VALKYR_GUARDIAN);
    if (!properties)
        return nullptr;

    Position pos = player->GetNearPosition(player->GetObjectSize(), float(M_PI));
    pos.SetOrientation(player->GetOrientation());
    return player->GetMap()->SummonCreature(entry, pos, properties, 0, player, ObjectGuid::Empty, 0);
}

inline Unit* SelectOwnerTarget(Creature* me, Unit* owner, float range = 50.0f)
{
    auto canFight = [me, range](Unit* target)
    {
        return target && target->IsAlive() && me->IsWithinDistInMap(target, range) && me->IsValidAttackTarget(target);
    };

    if (canFight(owner->getVictim()))
        return owner->getVictim();

    for (Unit* attacker : *owner->getAttackers())
        if (canFight(attacker))
            return attacker;

    if (Player* player = owner->ToPlayer())
    {
        Unit* selected = player->GetSelectedUnit();
        if (selected && selected->isInCombat() && canFight(selected))
            return selected;
    }

    return nullptr;
}

// 84204 - Bond of the Val'kyr
// Given by spell_area in Western Plaguelands while 26937 or 26938 is in the log. Every 5 s (ours, as on MoP): one val'kyr of the
// entry the quest wants, only while he is where the quest calls her (IsInValkyrArea); outside it she is dismissed and the aura
// stays; the other entry and any second copy go; one left far behind is brought back. After a login, a
// death or a teleport the next check calls her again.
class spell_wpl_bond_of_the_valkyr : public AuraScript
{
    PrepareAuraScript(spell_wpl_bond_of_the_valkyr);

    void CalcPeriodic(AuraEffect const* /*aurEff*/, bool& isPeriodic, int32& amplitude)
    {
        isPeriodic = true;
        amplitude = 5 * IN_MILLISECONDS;
    }

    void OnApply(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        // At login the aura can come back before the player is in the world: the first periodic tick calls her then
        if (Player* player = GetTarget()->ToPlayer())
            if (player->IsInWorld())
                Check(player, true);
    }

    void OnPeriodic(AuraEffect const* /*aurEff*/)
    {
        PreventDefaultAction();
        if (Player* player = GetTarget()->ToPlayer())
            if (player->IsInWorld())
                Check(player, false);
    }

    void OnRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        if (Player* player = GetTarget()->ToPlayer())
            DismissSurplusValkyrs(player, nullptr);
    }

public:
    // On apply the pet is called even if a hunter or warlock has his own pet out (Unit::SetMinion dismisses it); on the later checks
    // only while he has none, so the two are not swapped every few seconds.
    static void Check(Player* player, bool force)
    {
        if (!player->IsAlive() || player->isInFlight() || player->GetVehicle())
            return;

        uint32 wanted = GetWantedValkyrEntry(player);
        Creature* valkyr = wanted ? FindValkyrOf(player, wanted) : nullptr;
        DismissSurplusValkyrs(player, valkyr);
        if (!wanted)
            return;

        if (!IsInValkyrArea(player, wanted))
        {
            if (valkyr)
                valkyr->DespawnOrUnsummon();
            return;
        }

        if (valkyr && valkyr->IsWithinDistInMap(player, 60.0f))
            return;

        // One left far behind is brought to him rather than replaced: a second pet of the same entry would not become his pet
        if (valkyr)
        {
            Position pos = player->GetNearPosition(player->GetObjectSize(), float(M_PI));
            valkyr->NearTeleportTo(pos.GetPositionX(), pos.GetPositionY(), pos.GetPositionZ(), player->GetOrientation());
            return;
        }

        if (wanted == NPC_ENTHRALLED_VALKYR_PET && !force && player->GetPetGUID())
            return;

        SummonValkyr(player, wanted);
    }

    void Register() override
    {
        DoEffectCalcPeriodic += AuraEffectCalcPeriodicFn(spell_wpl_bond_of_the_valkyr::CalcPeriodic, EFFECT_0, SPELL_AURA_DUMMY);
        OnEffectPeriodic += AuraEffectPeriodicFn(spell_wpl_bond_of_the_valkyr::OnPeriodic, EFFECT_0, SPELL_AURA_DUMMY);
        OnEffectApply += AuraEffectApplyFn(spell_wpl_bond_of_the_valkyr::OnApply, EFFECT_0, SPELL_AURA_DUMMY, AURA_EFFECT_HANDLE_REAL);
        AfterEffectRemove += AuraEffectRemoveFn(spell_wpl_bond_of_the_valkyr::OnRemove, EFFECT_0, SPELL_AURA_DUMMY, AURA_EFFECT_HANDLE_REAL);
    }
};

// 44491, 45080 - Enthralled Val'kyr
// Follows her master and never fights; she only raises the dead (Notify Val'kyr) and, as the pet, casts Call to Arms from his bar.
// A Legion guardian gets no follow movement of its own until its first evade, so she is set to follow on summon and kept on it.
struct npc_wpl_enthralled_valkyr : public ScriptedAI
{
    npc_wpl_enthralled_valkyr(Creature* creature) : ScriptedAI(creature) { }

    void InitializeAI() override
    {
        ScriptedAI::InitializeAI();
        me->SetReactState(REACT_PASSIVE);
    }

    void IsSummonedBy(Unit* /*summoner*/) override
    {
        me->SetReactState(REACT_PASSIVE);
        Follow();
        _events.ScheduleEvent(EVENT_VALKYR_FOLLOW, 2000);
    }

    void AttackStart(Unit* /*who*/) override { }
    void MoveInLineOfSight(Unit* /*who*/) override { }

    void EnterEvadeMode() override
    {
        _EnterEvadeMode();
        Follow();
    }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);
        if (_events.ExecuteEvent() == EVENT_VALKYR_FOLLOW)
        {
            if (!me->HasUnitState(UNIT_STATE_CASTING) && me->GetMotionMaster()->GetCurrentMovementGeneratorType() != FOLLOW_MOTION_TYPE)
                Follow();
            _events.ScheduleEvent(EVENT_VALKYR_FOLLOW, 2000);
        }
    }

private:
    void Follow()
    {
        if (Unit* owner = me->GetCharmerOrOwner())
        {
            me->GetMotionMaster()->Clear(false);
            me->GetMotionMaster()->MoveFollow(owner, PET_FOLLOW_DIST + 1.0f, float(M_PI));
        }
    }

    EventMap _events;
};

// 84145 - Notify Val'kyr, 84195 - Notify Val'kyr (Andorhal)
// Cast by a plagued Alliance Laborer 45047 on its killer as it dies (SmartAI, triggered). If the killer (or the player whose pet or
// trooper it is, else the body's loot recipient) has When Death is Not Enough in progress and his val'kyr is within 60 yd, she
// raises the body (Raise Forsaken 84143, whose triggered Kill Credit 84187 goes to her master) and a Forsaken Trooper rises where
// it fell, in the trooper model that matches the body's (45048-45050 in the order of the laborer's three models).
// 84195 is the same for a Frightened Provincial Minuteman 45101 in Andorhal (scope B): Ace in the Hole in progress, his val'kyr pet,
// Raise Forsaken 84197 (Kill Credit 84196 -> 45102) and a risen trooper 45058-45061 that waits for its raiser's Call to Arms.
class spell_wpl_notify_valkyr : public SpellScript
{
    PrepareSpellScript(spell_wpl_notify_valkyr);

    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_RAISE_FORSAKEN_FELSTONE, SPELL_RAISE_FORSAKEN_ANDORHAL });
    }

    void HandleScript(SpellEffIndex /*effIndex*/)
    {
        Creature* body = GetCaster() ? GetCaster()->ToCreature() : nullptr;
        if (!body)
            return;

        Unit* killer = GetHitUnit();
        Player* player = killer ? killer->GetCharmerOrOwnerPlayerOrPlayerItself() : nullptr;
        if (!player && killer && killer->IsCreature() && killer->IsAIEnabled)
            player = ObjectAccessor::GetPlayer(*body, killer->GetAI()->GetGUID(DATA_TROOPER_OWNER));
        if (!player)
            player = body->GetLootRecipient();

        bool const andorhal = GetSpellInfo()->Id == SPELL_NOTIFY_VALKYR_ANDORHAL;
        uint32 const questId = andorhal ? QUEST_ACE_IN_THE_HOLE : QUEST_WHEN_DEATH_IS_NOT_ENOUGH;
        if (!player || player->GetQuestStatus(questId) != QUEST_STATUS_INCOMPLETE)
            return;

        Creature* valkyr = FindValkyrOf(player, andorhal ? NPC_ENTHRALLED_VALKYR_PET : NPC_ENTHRALLED_VALKYR_GUARDIAN);
        if (!valkyr || !valkyr->IsWithinDistInMap(body, 60.0f))
            return;

        valkyr->CastSpell(body, andorhal ? SPELL_RAISE_FORSAKEN_ANDORHAL : SPELL_RAISE_FORSAKEN_FELSTONE, true);

        static uint32 const FelstoneTroopers[3] = { NPC_FT_FELSTONE_01, NPC_FT_FELSTONE_02, NPC_FT_FELSTONE_03 };
        static uint32 const AndorhalTroopers[4] = { NPC_FT_ANDORHAL_01, NPC_FT_ANDORHAL_02, NPC_FT_ANDORHAL_03, NPC_FT_ANDORHAL_04 };
        uint8 const models = andorhal ? 4 : 3;
        uint32 const* troopers = andorhal ? AndorhalTroopers : FelstoneTroopers;
        uint32 trooperEntry = troopers[urand(0, models - 1)];
        if (CreatureTemplate const* bodyTemplate = body->GetCreatureTemplate())
            for (uint8 i = 0; i < models; ++i)
                if (bodyTemplate->Modelid[i] > 0 && uint32(bodyTemplate->Modelid[i]) == body->GetNativeDisplayId())
                    trooperEntry = troopers[i];

        // An Andorhal trooper waits up to 2 min for its raiser's Call to Arms and then serves up to 10 (npc_wpl_forsaken_trooper)
        uint32 const lifetime = andorhal ? 12 * MINUTE * IN_MILLISECONDS : 2 * MINUTE * IN_MILLISECONDS;
        if (TempSummon* trooper = body->SummonCreature(trooperEntry, body->GetPosition(), TEMPSUMMON_TIMED_DESPAWN, lifetime))
            if (trooper->IsAIEnabled)
                trooper->AI()->SetGUID(player->GetGUID(), DATA_TROOPER_RAISER);

        // Long enough to loot; the trooper has risen beside it
        body->DespawnOrUnsummon(60 * IN_MILLISECONDS);
    }

    void Register() override
    {
        OnEffectHitTarget += SpellEffectFn(spell_wpl_notify_valkyr::HandleScript, EFFECT_0, SPELL_EFFECT_SCRIPT_EFFECT);
    }
};

// The troopers Call to Arms may call: Felstone's 45085 and Andorhal's risen 45058-45061 (each trooper decides whether it answers)
inline bool IsCallableTrooper(Creature const* creature)
{
    switch (creature->GetEntry())
    {
        case NPC_FORSAKEN_TROOPER_FELSTONE:
        case NPC_FT_ANDORHAL_01:
        case NPC_FT_ANDORHAL_02:
        case NPC_FT_ANDORHAL_03:
        case NPC_FT_ANDORHAL_04:
            return true;
        default:
            return false;
    }
}

// 84155 - Call to Arms
// The val'kyr pet's only ability: the Forsaken Trooper the player targets joins him (npc_wpl_forsaken_trooper decides whether it may).
// The spell targets any unit (TARGET_UNIT_TARGET_ANY, no condition), so only the trooper entries get the signal.
class spell_wpl_call_to_arms : public SpellScript
{
    PrepareSpellScript(spell_wpl_call_to_arms);

    void HandleDummy(SpellEffIndex /*effIndex*/)
    {
        Creature* trooper = GetHitCreature();
        Player* player = GetCaster() ? GetCaster()->GetCharmerOrOwnerPlayerOrPlayerItself() : nullptr;
        if (trooper && player && IsCallableTrooper(trooper) && trooper->IsAlive() && trooper->IsAIEnabled)
            trooper->AI()->SetGUID(player->GetGUID(), DATA_TROOPER_MOBILIZE);
    }

    void Register() override
    {
        OnEffectHitTarget += SpellEffectFn(spell_wpl_call_to_arms::HandleDummy, EFFECT_0, SPELL_EFFECT_DUMMY);
    }
};

// 45085 - Forsaken Trooper (Felstone Field, phase 263, Generic Quest Invisibility 4 82343 from its creature_template_addon: seen and
// called only by a player with See Quest Invis 4 84190, from When Death is Not Enough rewarded until Combat Training is)
// 45048-45050 - Forsaken Trooper (risen on Felstone Field by the val'kyr)
// 45058-45061 - Forsaken Trooper (risen in Andorhal by the val'kyr pet, Ace in the Hole: scope B)
// A risen trooper gets up, salutes the player whose val'kyr raised it and walks off. A Felstone trooper mobilized by Call to Arms gives
// the Combat Training credit, follows its master and fights what he fights until the quest leaves his log, he dies, goes 80 yd away
// or ten minutes pass; then it goes and comes back unclaimed at its spawn after its respawn time.
// An Andorhal trooper stays after its salute and waits for its raiser's Call to Arms (2 min, then it goes): mobilized, it gives the Ace
// in the Hole credit (45103) and serves like a Felstone one, in its master's phases (it rose with the body's: the val'kyr layer 268
// only, and would never see the battle's Defenders in 261).
struct npc_wpl_forsaken_trooper : public ScriptedAI
{
    npc_wpl_forsaken_trooper(Creature* creature) : ScriptedAI(creature) { }

    void Reset() override
    {
        if (!_ownerGUID)
            _events.Reset();
    }

    void IsSummonedBy(Unit* /*summoner*/) override
    {
        if (!IsFelstoneRisen() && !IsAndorhalRisen())
            return;

        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);
        me->SetReactState(REACT_PASSIVE);
        me->SetStandState(UNIT_STAND_STATE_DEAD);
        _events.ScheduleEvent(EVENT_TROOPER_STAND, 2000);
        if (IsAndorhalRisen())
            _events.ScheduleEvent(EVENT_TROOPER_EXPIRE, 2 * MINUTE * IN_MILLISECONDS);
    }

    void SetGUID(ObjectGuid const& guid, int32 id) override
    {
        if (id == DATA_TROOPER_RAISER)
            _raiserGUID = guid;
        else if (id == DATA_TROOPER_MOBILIZE)
            if (Player* player = ObjectAccessor::GetPlayer(*me, guid))
                Mobilize(player);
    }

    ObjectGuid GetGUID(int32 id) override
    {
        return id == DATA_TROOPER_OWNER ? _ownerGUID : ObjectGuid::Empty;
    }

    void JustDied(Unit* /*killer*/) override
    {
        DropOwner();
        _raiserGUID.Clear();
        _events.Reset();
    }

    void EnterEvadeMode() override
    {
        Player* owner = GetOwner();
        if (!owner)
        {
            ScriptedAI::EnterEvadeMode();
            return;
        }

        // _EnterEvadeMode reloads the creature addon, which puts 82343 back on a Felstone trooper
        _EnterEvadeMode();
        KeepVisible();
        FollowOwner(owner);
    }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_TROOPER_STAND:
                    me->SetStandState(UNIT_STAND_STATE_STAND);
                    if (Player* raiser = ObjectAccessor::GetPlayer(*me, _raiserGUID))
                        me->SetFacingToObject(raiser);
                    _events.ScheduleEvent(EVENT_TROOPER_SALUTE, 1500);
                    break;
                case EVENT_TROOPER_SALUTE:
                    me->HandleEmoteCommand(EMOTE_ONESHOT_SALUTE);
                    // An Andorhal trooper waits for Call to Arms
                    if (IsFelstoneRisen())
                        _events.ScheduleEvent(EVENT_TROOPER_LEAVE, 3000);
                    break;
                case EVENT_TROOPER_EXPIRE:
                    if (!_ownerGUID)
                        me->DespawnOrUnsummon();
                    break;
                case EVENT_TROOPER_LEAVE:
                {
                    Position pos = me->GetPosition();
                    me->MovePosition(pos, 15.0f, frand(0.0f, 2.0f * float(M_PI)));
                    me->GetMotionMaster()->MovePoint(0, pos);
                    me->DespawnOrUnsummon(8 * IN_MILLISECONDS);
                    break;
                }
                case EVENT_TROOPER_DISMISS:
                    Release();
                    return;
                case EVENT_TROOPER_CHECK_OWNER:
                {
                    Player* owner = GetOwner();
                    if (!owner || !owner->IsAlive() || !owner->IsWithinDistInMap(me, 80.0f) || !IsQuestInLog(owner, GetQuestId()))
                    {
                        Release();
                        return;
                    }

                    // The leash is measured from home (Creature::canCreatureAttack): keep it at the master
                    me->SetHomePosition(owner->GetPosition());
                    KeepVisible();
                    CopyOwnerPvPFlags(owner);
                    CopyOwnerPhases(owner);

                    if (!me->getVictim() && owner->isInCombat())
                        if (Unit* victim = SelectOwnerTarget(me, owner))
                            AttackStart(victim);

                    _events.ScheduleEvent(EVENT_TROOPER_CHECK_OWNER, 2000);
                    break;
                }
                default:
                    break;
            }
        }

        if (!UpdateVictim())
            return;

        DoMeleeAttackIfReady();
    }

private:
    bool IsFelstoneRisen() const
    {
        return me->GetEntry() == NPC_FT_FELSTONE_01 || me->GetEntry() == NPC_FT_FELSTONE_02 || me->GetEntry() == NPC_FT_FELSTONE_03;
    }

    bool IsFelstone() const { return me->GetEntry() == NPC_FORSAKEN_TROOPER_FELSTONE; }

    bool IsAndorhalRisen() const
    {
        return me->GetEntry() == NPC_FT_ANDORHAL_01 || me->GetEntry() == NPC_FT_ANDORHAL_02 || me->GetEntry() == NPC_FT_ANDORHAL_03
            || me->GetEntry() == NPC_FT_ANDORHAL_04;
    }

    uint32 GetQuestId() const { return IsAndorhalRisen() ? uint32(QUEST_ACE_IN_THE_HOLE) : uint32(QUEST_COMBAT_TRAINING_HORDE); }

    // A risen Andorhal trooper has the body's phases only (WorldObject::SummonCreature copies the summoner's): the val'kyr layer 268,
    // where its raiser sees it but no Defender of the battle (261) stands. Mobilized, it takes its master's, so it sees and fights
    // what he sees, and everyone who sees what it fights sees it. A Felstone trooper keeps its spawn's.
    void CopyOwnerPhases(Player* owner)
    {
        if (IsAndorhalRisen())
            me->SetPhaseId(owner->GetPhases(), true);
    }

    Player* GetOwner() const { return _ownerGUID ? ObjectAccessor::GetPlayer(*me, _ownerGUID) : nullptr; }

    void FollowOwner(Player* owner)
    {
        me->GetMotionMaster()->Clear(false);
        me->GetMotionMaster()->MoveFollow(owner, 2.0f + frand(0.0f, 2.0f), frand(float(M_PI) * 0.5f, float(M_PI) * 1.5f));
    }

    // An invisible unit sees and attacks only units that detect its invisibility (WorldObject::CanDetectInvisibilityOf checks both
    // ways), and nothing on the farm detects 82343 but the questing player: a Felstone trooper keeping it could neither attack nor be
    // attacked. Mobilize takes it off; every evade puts it back (CreatureAI::_EnterEvadeMode -> LoadCreaturesAddon).
    void KeepVisible()
    {
        if (IsFelstone() && me->HasAura(SPELL_GENERIC_QUEST_INVISIBILITY_4))
            me->RemoveAurasDueToSpell(SPELL_GENERIC_QUEST_INVISIBILITY_4);
    }

    void Mobilize(Player* player)
    {
        if (_ownerGUID || me->isInCombat() || (!IsFelstone() && !IsAndorhalRisen()))
            return;

        // A risen Andorhal trooper answers only the player whose val'kyr raised it, once it is on its feet
        if (IsAndorhalRisen() && (player->GetGUID() != _raiserGUID || me->getStandState() != UNIT_STAND_STATE_STAND))
            return;

        if (player->GetQuestStatus(GetQuestId()) != QUEST_STATUS_INCOMPLETE)
            return;

        _ownerGUID = player->GetGUID();
        // Owned by its master and player-controlled. The core's owner is UNIT_FIELD_CREATED_BY (Unit::GetOwnerGUID, as
        // Minion::InitStats sets it for guardians): with it GetCharmerOrOwnerPlayerOrPlayerItself / GetAffectingPlayer find him, so
        // its damage taps and its kills credit him (the Opengut Behemoth) and Unit::_IsValidAttackTarget reads his PvP state.
        // SetOwnerGUID writes only UNIT_FIELD_SUMMONED_BY (the client's owner field). It is not added to his controlled units (no
        // Minion), so nothing of the player's pet handling touches it.
        me->SetCreatorGUID(_ownerGUID);
        me->SetOwnerGUID(_ownerGUID);
        me->m_ControlledByPlayer = true;
        _unownedPvPFlags = me->GetByteValue(UNIT_FIELD_BYTES_2, UNIT_BYTES_2_OFFSET_PVP_FLAG);
        CopyOwnerPvPFlags(player);
        CopyOwnerPhases(player);
        player->KilledMonsterCredit(IsAndorhalRisen() ? NPC_ANDORHAL_CHARM_CREDIT : NPC_FELSTONE_CHARM_CREDIT);

        KeepVisible();
        me->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);
        // Two NPCs fight only when one is hostile to the other, and the Opengut Behemoth (45098, faction 974) is hostile only to
        // players: like the player's own units, a mobilized trooper is PvP-attackable, so it can fight what its master fights.
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_PVP_ATTACKABLE);
        me->SetReactState(REACT_DEFENSIVE);
        me->SetHomePosition(me->GetPosition());
        me->HandleEmoteCommand(EMOTE_ONESHOT_SALUTE);
        FollowOwner(player);

        _events.Reset();
        _events.ScheduleEvent(EVENT_TROOPER_CHECK_OWNER, 2000);
        _events.ScheduleEvent(EVENT_TROOPER_DISMISS, 10 * MINUTE * IN_MILLISECONDS);
    }

    // A static Felstone trooper goes and comes back at its spawn after its respawn time, as one that was never called (a risen
    // Andorhal trooper is a summon: it just goes)
    void Release()
    {
        DropOwner();
        _events.Reset();
        me->DespawnOrUnsummon();
    }

    void DropOwner()
    {
        if (_ownerGUID)
        {
            me->SetByteValue(UNIT_FIELD_BYTES_2, UNIT_BYTES_2_OFFSET_PVP_FLAG, _unownedPvPFlags);
            me->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_PVP_ATTACKABLE);
            me->SetCreatorGUID(ObjectGuid::Empty);
            me->SetOwnerGUID(ObjectGuid::Empty);
            me->m_ControlledByPlayer = false;
            me->SetReactState(REACT_AGGRESSIVE);
        }
        _ownerGUID.Clear();
    }

    // With its master as owner (creator GUID), Unit::_IsValidAttackTarget takes him as the trooper's affecting player and reads the PvP
    // flags from the trooper itself: they follow his, so it is attackable by Alliance players exactly when he is (a Minion gets this
    // in Unit::SetMinion; the trooper is none)
    void CopyOwnerPvPFlags(Player* owner)
    {
        uint8 flags = owner->GetByteValue(UNIT_FIELD_BYTES_2, UNIT_BYTES_2_OFFSET_PVP_FLAG);
        if (me->GetByteValue(UNIT_FIELD_BYTES_2, UNIT_BYTES_2_OFFSET_PVP_FLAG) != flags)
            me->SetByteValue(UNIT_FIELD_BYTES_2, UNIT_BYTES_2_OFFSET_PVP_FLAG, flags);
    }

    EventMap _events;
    ObjectGuid _raiserGUID;
    ObjectGuid _ownerGUID;
    uint8 _unownedPvPFlags = 0;
};

inline void RegisterWplValkyrScripts()
{
    RegisterAuraScript(spell_wpl_bond_of_the_valkyr);
    RegisterCreatureAI(npc_wpl_enthralled_valkyr);
    RegisterSpellScript(spell_wpl_notify_valkyr);
    RegisterSpellScript(spell_wpl_call_to_arms);
    RegisterCreatureAI(npc_wpl_forsaken_trooper);
}

} // namespace WplValkyr

#endif
