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

// Burning Steppes: the quest companions (Keeshan's team, Ariok and the others).
//
// John J. Keeshan (Alliance) and Ariok (Horde) go with the player three times, each time as another entry summoned by a
// "Summon Personal Guardian" spell (7.3.5 DB2, unchanged from 5.4.8: effect 0 summons with SummonProperties 3007, a guardian
// (flag 0x200) at the player's level and with his faction; effect 1 is a dummy aura on the player; AreaGroup 2830 = zone 46):
// - 01 for Chiselgrip, the Heart of the Steppes 28184 / 28426 (89674 Keeshan 48246, 90481 Ariok 48562);
// - 02 with Colonel Troteman / Eitrigg for Morgan's Vigil 28310 / Flame Crest 28442 (89868 Keeshan 48345 + 89871 Troteman 48347,
//   90482 Ariok 48566 + 90485 Eitrigg 48570);
// - 03 for Blood Tour, Draconic Vanguard, A Deal With a Dragon 28314-28316 / 28446-28448 and Glory Amidst Chaos 28321 / 28455
//   (89869 Keeshan 48346, 90483 Ariok 48567); the 03 copies offer the other quests of the group and take Blood Tour and
//   Draconic Vanguard in the field (their only ender: the old static 03 copies at camp are gone).
// spell_area casts the spells (zone 46) while one of the quests is in the log, complete or not: on accept, at login, after
// resurrection, on entering the zone. Legion had no caster, script or lines for any of them.
//
// What the player sees (sources: warcraft.wiki.gg notes of 28184, 28426, 28310, 28442, 28314, 28446, 28321; Wowhead comments
// in the MoP evidence files; the quest texts, "Keeshan will be joining you on the road"; MoP's followers as the user tested them):
// - On accept he appears beside the player and goes with him across the steppes, on foot or mounted ("runs fast enough to keep
//   up with you while you ride": Legion's FollowMovementGenerator gives a guardian following its owner the owner's speed,
//   TargetedMovementGenerator.cpp GetVelocity, and walks only while the owner walks).
// - He attacks a mob once it hits the player, not when it only hits the player's pet; otherwise he shouts his lines while the
//   player fights and stands by. Lines: Keeshan broadcast 50371-50381 (UWOW's sniffed 48246 rows: group 4 in fights, group 1 on a
//   kill), Ariok 50383 and 50389-50397 (group 4). Said to his owner only (TalkToPlayer): Legion's creature_text has no personal
//   range, and a SAY reaches every player in phase.
// - He leaves when his quest leaves the log (hand-in, abandon) and when the player leaves the Burning Steppes. The 03 copy stays
//   while any of his four quests is held.
// Ours (MoP's; no source says): he defends himself; while the player rides he follows and fights only what turns on him; one left
// more than 100 yd behind is brought to the player; one that dies comes back 30 s later while the quest is held (a Glory comment
// says retail never brought him back, reported as a fault); he is not with the player on a flight path and is back within 5 s of
// landing (sourced for 28310: "Keeshan and Colonel will spawn when you land"); the template's health multiplier is applied (the
// guardian summon ignores it, Guardian::InitStatsForLevel).

#include "ScriptMgr.h"
#include "ScriptedCreature.h"
#include "ObjectAccessor.h"
#include "Player.h"
#include "SpellMgr.h"
#include "SpellScript.h"
#include "SpellAuras.h"
#include "SpellAuraEffects.h"
#include "TemporarySummon.h"
#include "MotionMaster.h"
#include "CreatureTextMgr.h"
#include "zone_hillsbrad_scene.h"   // TalkToPlayer: a line to one player only

namespace BurningSteppesFollowers
{
enum
{
    ZONE_BURNING_STEPPES                = 46,
    SUMMON_PROPERTIES_PERSONAL_GUARDIAN = 3007,     // the spells' effect 0 MiscValueB (fallback)

    QUEST_CHISELGRIP_A                  = 28184,    // Chiselgrip, the Heart of the Steppes
    QUEST_CHISELGRIP_H                  = 28426,
    QUEST_MORGANS_VIGIL                 = 28310,
    QUEST_FLAME_CREST                   = 28442,
    QUEST_BLOOD_TOUR_A                  = 28314,
    QUEST_DRACONIC_VANGUARD_A           = 28315,
    QUEST_DEAL_WITH_A_DRAGON_A          = 28316,
    QUEST_GLORY_AMIDST_CHAOS_A          = 28321,
    QUEST_BLOOD_TOUR_H                  = 28446,
    QUEST_DRACONIC_VANGUARD_H           = 28447,
    QUEST_DEAL_WITH_A_DRAGON_H          = 28448,
    QUEST_GLORY_AMIDST_CHAOS_H          = 28455,

    SAY_FOLLOWER_KILL                   = 1,        // Keeshan only (48246's sniffed layout)
    SAY_FOLLOWER_COMBAT                 = 4,

    EVENT_FOLLOWER_SETUP                = 1,
    EVENT_FOLLOWER_ASSIST,
    EVENT_FOLLOWER_CHECK,
};

struct FollowerInfo
{
    uint32 Entry;
    uint32 Spell;                   // its summon; effect 1 is the dummy aura on the player that stands for "he is with you"
    std::vector<uint32> Quests;     // he stays while one of them is in the log (incomplete or complete)
    bool Talks;                     // Keeshan and Ariok shout; Troteman and Eitrigg have no lines
    float FollowAngle;              // the 02 pair walk on both sides of the player
};

std::vector<FollowerInfo> const Followers =
{
    { 48246, 89674, { QUEST_CHISELGRIP_A }, true, float(M_PI / 2) },                // John J. Keeshan 01
    { 48562, 90481, { QUEST_CHISELGRIP_H }, true, float(M_PI / 2) },                // Ariok 01
    { 48345, 89868, { QUEST_MORGANS_VIGIL }, true, float(M_PI / 2) },               // John J. Keeshan 02
    { 48347, 89871, { QUEST_MORGANS_VIGIL }, false, float(3 * M_PI / 2) },          // Colonel Troteman
    { 48566, 90482, { QUEST_FLAME_CREST }, true, float(M_PI / 2) },                 // Ariok 02
    { 48570, 90485, { QUEST_FLAME_CREST }, false, float(3 * M_PI / 2) },            // Eitrigg
    { 48346, 89869, { QUEST_BLOOD_TOUR_A, QUEST_DRACONIC_VANGUARD_A, QUEST_DEAL_WITH_A_DRAGON_A, QUEST_GLORY_AMIDST_CHAOS_A }, true, float(M_PI / 2) },   // John J. Keeshan 03
    { 48567, 90483, { QUEST_BLOOD_TOUR_H, QUEST_DRACONIC_VANGUARD_H, QUEST_DEAL_WITH_A_DRAGON_H, QUEST_GLORY_AMIDST_CHAOS_H }, true, float(M_PI / 2) },   // Ariok 03
};

float const FOLLOWER_LEASH_DISTANCE     = 100.0f;
float const FOLLOWER_ASSIST_RANGE       = 50.0f;
uint32 const FOLLOWER_CORPSE_TIME       = 30 * IN_MILLISECONDS;
int32 const FOLLOWER_AURA_PERIOD        = 5 * IN_MILLISECONDS;

FollowerInfo const* GetInfoByEntry(uint32 entry)
{
    for (FollowerInfo const& info : Followers)
        if (info.Entry == entry)
            return &info;
    return nullptr;
}

FollowerInfo const* GetInfoBySpell(uint32 spell)
{
    for (FollowerInfo const& info : Followers)
        if (info.Spell == spell)
            return &info;
    return nullptr;
}

bool IsQuestHeld(Player* player, uint32 questId)
{
    QuestStatus status = player->GetQuestStatus(questId);
    return status == QUEST_STATUS_INCOMPLETE || status == QUEST_STATUS_COMPLETE;
}

// His reason to be there: the player alive in the Burning Steppes with one of his quests in the log
bool KeepsFollower(Player* player, FollowerInfo const* info)
{
    if (!player || !info || !player->IsInWorld() || !player->IsAlive() || player->GetCurrentZoneID() != ZONE_BURNING_STEPPES)
        return false;

    for (uint32 questId : info->Quests)
        if (IsQuestHeld(player, questId))
            return true;
    return false;
}

// His living copy among the player's minions; a corpse (dead, not yet gone) is reported through hasCorpse
Creature* FindFollower(Unit* owner, uint32 entry, bool* hasCorpse = nullptr)
{
    Creature* living = nullptr;
    std::list<Creature*> minions;
    owner->GetAllMinionsByEntry(minions, entry);
    for (Creature* minion : minions)
    {
        if (!minion->IsInWorld())
            continue;
        if (minion->IsAlive())
        {
            if (!living && !minion->IsDespawn())
                living = minion;
        }
        else if (hasCorpse)
            *hasCorpse = true;
    }
    return living;
}

// Never two: every copy of the entry but keep goes
void DismissFollowers(Unit* owner, uint32 entry, Creature* keep = nullptr)
{
    std::list<Creature*> minions;
    owner->GetAllMinionsByEntry(minions, entry);
    for (Creature* minion : minions)
        if (minion != keep && !minion->IsDespawn())
            minion->DespawnOrUnsummon();
}

// The summon as the spell's own effect would make it (a guardian of SummonProperties 3007 at the player's level and with his
// faction, owned by him: his kills credit the player, he goes with the player at logout), but made by the map: a summon created
// by a spell takes the spell's AreaGroup and is unsummoned outside it (TempSummon::InitStats / CheckLocation), and the periodic
// re-summon below must make the same summon as the cast.
Creature* SummonFollower(Player* player, FollowerInfo const& info)
{
    uint32 propertiesId = SUMMON_PROPERTIES_PERSONAL_GUARDIAN;
    if (SpellInfo const* spellInfo = sSpellMgr->GetSpellInfo(info.Spell))
        if (SpellEffectInfo const* effect = spellInfo->GetEffect(EFFECT_0))
            if (effect->Effect == SPELL_EFFECT_SUMMON && effect->MiscValueB)
                propertiesId = uint32(effect->MiscValueB);

    SummonPropertiesEntry const* properties = sSummonPropertiesStore.LookupEntry(propertiesId);
    if (!properties || !player->IsInWorld())
        return nullptr;

    Position pos = player->GetNearPosition(2.0f, info.FollowAngle);
    pos.SetOrientation(player->GetOrientation());
    TempSummon* summon = player->GetMap()->SummonCreature(info.Entry, pos, properties, 0, player, ObjectGuid::Empty, 0);
    if (!summon)
        TC_LOG_ERROR("scripts", "Burning Steppes follower: spell %u could not summon %u for player %u", info.Spell, info.Entry, player->GetGUIDLow());
    return summon;
}
} // namespace BurningSteppesFollowers

using namespace BurningSteppesFollowers;

// 89674, 90481, 89868, 89871, 90482, 90485, 89869, 90483 - Summon Personal Guardian (effect 0, the summon)
// A player who still has a living follower of that entry keeps him (Legion's summon slots never evict an older summon); none for
// a dead caster, a player on a flight path (the aura's periodic check brings him after landing) or one whose quest is gone.
class spell_burning_steppes_follower_summon : public SpellScript
{
    PrepareSpellScript(spell_burning_steppes_follower_summon);

    SpellCastResult CheckCast()
    {
        if (!GetCaster()->IsAlive())
            return SPELL_FAILED_CASTER_DEAD;
        return SPELL_CAST_OK;
    }

    void HandleSummon(SpellEffIndex effIndex)
    {
        PreventHitDefaultEffect(effIndex);

        Player* player = GetCaster() ? GetCaster()->ToPlayer() : nullptr;
        FollowerInfo const* info = GetInfoBySpell(GetSpellInfo()->Id);
        if (!player || !info)
            return;

        Creature* living = FindFollower(player, info->Entry);
        DismissFollowers(player, info->Entry, living);
        if (living || player->isInFlight() || !KeepsFollower(player, info))
            return;

        SummonFollower(player, *info);
    }

    void Register() override
    {
        OnCheckCast += SpellCheckCastFn(spell_burning_steppes_follower_summon::CheckCast);
        OnEffectHit += SpellEffectFn(spell_burning_steppes_follower_summon::HandleSummon, EFFECT_0, SPELL_EFFECT_SUMMON);
    }
};

// The same spells, effect 1 (the dummy aura on the player)
// - Every 5 s while the aura is up: a player alive, on the ground and in the steppes with his quest held and no follower (he died
//   and his corpse is gone, or the player has just landed from a flight) gets him again.
// - When the aura goes (spell_area: the last quest handed in or abandoned; the player left the zone) he goes with it. If one of
//   his quests is still held in the steppes (Player::SetQuestUpdate re-checks only the spell_area rows of the quest that changed;
//   the 03 rows are keyed on every pair of his quests so that it should not happen), he stays and the aura is put back.
// - Not at the player's death: his own check sends him, and resurrection re-casts the zone's spell_area auras (UpdateZone).
// Never saved: an aura of a spell with spell_area rows is not saved (Aura::CanBeSaved); login brings it back with him.
class spell_burning_steppes_follower_aura : public AuraScript
{
    PrepareAuraScript(spell_burning_steppes_follower_aura);

    void CalcPeriodic(AuraEffect const* /*aurEff*/, bool& isPeriodic, int32& amplitude)
    {
        isPeriodic = true;
        amplitude = FOLLOWER_AURA_PERIOD;
    }

    void HandlePeriodic(AuraEffect const* /*aurEff*/)
    {
        PreventDefaultAction();

        Player* player = GetTarget()->ToPlayer();
        FollowerInfo const* info = GetInfoBySpell(GetId());
        if (!player || !info || player->isInFlight() || !KeepsFollower(player, info))
            return;

        bool hasCorpse = false;
        if (FindFollower(player, info->Entry, &hasCorpse) || hasCorpse)
            return;

        SummonFollower(player, *info);
    }

    void AfterRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        if (GetTargetApplication()->GetRemoveMode() == AURA_REMOVE_BY_DEATH)
            return;

        Player* player = GetTarget()->ToPlayer();
        FollowerInfo const* info = GetInfoBySpell(GetId());
        if (!player || !info)
            return;

        if (KeepsFollower(player, info))
        {
            player->AddDelayedEvent(200, [player, info]() -> void
            {
                if (KeepsFollower(player, info) && !player->HasAura(info->Spell))
                    player->CastSpell(player, info->Spell, true);
            });
            return;
        }

        DismissFollowers(player, info->Entry);
    }

    void Register() override
    {
        DoEffectCalcPeriodic += AuraEffectCalcPeriodicFn(spell_burning_steppes_follower_aura::CalcPeriodic, EFFECT_1, SPELL_AURA_DUMMY);
        OnEffectPeriodic += AuraEffectPeriodicFn(spell_burning_steppes_follower_aura::HandlePeriodic, EFFECT_1, SPELL_AURA_DUMMY);
        AfterEffectRemove += AuraEffectRemoveFn(spell_burning_steppes_follower_aura::AfterRemove, EFFECT_1, SPELL_AURA_DUMMY, AURA_EFFECT_HANDLE_REAL);
    }
};

// 48246, 48562, 48345, 48347, 48566, 48570, 48346, 48567 - Keeshan / Ariok 01-03, Colonel Troteman, Eitrigg following the player
// - A Legion guardian starts aggressive (Guardian::InitStats) and pulls every pack he passes: he is defensive here and starts no
//   fight of his own (no line-of-sight aggro).
// - He attacks what attacks the player (the player's attackers: a mob that only hits the pet is not one of them), within 50 yd,
//   and what attacks him; once engaged he stays on his mob until it dies or he evades. Not UpdateVictim: a guardian's victim
//   fallback (Creature::SelectVictim) would send him on to the pet's mob after a kill. While the player rides he only answers
//   what has turned on him, and drops a fight he was only flagged into.
// - While the player fights something that is not hitting him, Keeshan / Ariok shout a line now and then and stand by; lines
//   share one 10-20 s cooldown (ours).
// - Gone when his owner is gone, dead, on a flight path, off the map, out of the steppes or without his quests; brought to the
//   player when more than 100 yd behind (not while the player flies or rides a vehicle: he follows on the ground meanwhile);
//   his home is kept at the player (Legion leashes from home, Creature::canCreatureAttack).
// - Healable: the templates carry no IMMUNE flags today; cleared anyway (IMMUNE_TO_PC would refuse the player's heals and, in
//   Legion, NPC attackers).
// - Dead: the corpse stays 30 s; the aura's periodic check brings a new one after it is gone.
struct npc_burning_steppes_follower : public ScriptedAI
{
    npc_burning_steppes_follower(Creature* creature) : ScriptedAI(creature) { }

    void IsSummonedBy(Unit* summoner) override
    {
        _info = GetInfoByEntry(me->GetEntry());
        if (!_info || !summoner || summoner->GetTypeId() != TYPEID_PLAYER)
        {
            _info = nullptr;
            return;
        }

        _ownerGUID = summoner->GetGUID();
        me->SetReactState(REACT_DEFENSIVE);
        // Left behind out of every player's sight his grid would stop updating and he would stand there for good
        me->setActive(true);

        _events.Reset();
        // After the summon's own InitStats (level, base health and faction of the owner)
        _events.ScheduleEvent(EVENT_FOLLOWER_SETUP, 500);
        _events.ScheduleEvent(EVENT_FOLLOWER_ASSIST, 1000);
        _events.ScheduleEvent(EVENT_FOLLOWER_CHECK, 1000);
    }

    Player* GetOwnerPlayer() const
    {
        return _ownerGUID ? ObjectAccessor::GetPlayer(*me, _ownerGUID) : nullptr;
    }

    void MoveInLineOfSight(Unit* /*who*/) override { }

    void AttackStart(Unit* who) override
    {
        if (!who || !_info)
            return;

        // Riding past: only what has turned on him
        if (Player* owner = GetOwnerPlayer())
            if (owner->IsMounted() && who->getVictim() != me)
                return;

        ScriptedAI::AttackStart(who);
    }

    void EnterCombat(Unit* /*who*/) override
    {
        TryTalk(SAY_FOLLOWER_COMBAT);
    }

    void KilledUnit(Unit* /*victim*/) override
    {
        // Keeshan's kill line (group 1) where he has one, else a fight line
        if (sCreatureTextMgr->FindTextGroup(me->GetEntry(), SAY_FOLLOWER_KILL))
            TryTalk(SAY_FOLLOWER_KILL);
        else
            TryTalk(SAY_FOLLOWER_COMBAT);
    }

    void EnterEvadeMode() override
    {
        ScriptedAI::EnterEvadeMode();
        if (!_info)
            return;
        me->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);
        Follow();
    }

    void JustDied(Unit* /*killer*/) override
    {
        _events.Reset();
        me->DespawnOrUnsummon(FOLLOWER_CORPSE_TIME);
    }

    void TryTalk(uint8 group)
    {
        if (!_info || !_info->Talks || _talkCooldown)
            return;

        Player* owner = GetOwnerPlayer();
        if (!owner)
            return;

        TalkToPlayer(me, group, owner);
        _talkCooldown = urand(10, 20) * IN_MILLISECONDS;
    }

    void Follow()
    {
        Player* owner = GetOwnerPlayer();
        if (!owner || !_info || me->isInCombat() || me->getVictim())
            return;

        me->GetMotionMaster()->Clear(false);
        // The angle is passed here: the minion setup overwrites the creature's own follow angle on every summon
        me->GetMotionMaster()->MoveFollow(owner, PET_FOLLOW_DIST, _info->FollowAngle);
    }

    // Once: the guardian summon took its base health from the player's level and left out the template's health multiplier
    // (Guardian::InitStatsForLevel; Guardian::UpdateMaxHealth without pet_stats sets max health = base health). Legion's
    // HpMulti (creature_template_wdb, 7.0.3 client cache): Keeshan and Ariok 1.5, Troteman 1.1, Eitrigg 20.
    void Setup()
    {
        me->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);

        if (CreatureTemplate const* cinfo = me->GetCreatureTemplate())
            if (cinfo->HpMulti > 0.0f && cinfo->HpMulti != 1.0f)
            {
                me->SetCreateHealth(uint32(me->GetCreateHealth() * cinfo->HpMulti));
                me->UpdateMaxHealth();
                me->SetFullHealth();
            }

        Follow();
    }

    bool Check()
    {
        Player* owner = GetOwnerPlayer();
        if (!owner || owner->GetMapId() != me->GetMapId() || owner->isInFlight() || !KeepsFollower(owner, _info))
        {
            me->DespawnOrUnsummon();
            return false;
        }

        if (!me->IsWithinDistInMap(owner, FOLLOWER_LEASH_DISTANCE) && !owner->IsFlying() && !owner->GetVehicle())
        {
            if (me->isInCombat() || me->getVictim())
                EnterEvadeMode();

            Position pos = owner->GetNearPosition(2.0f, _info->FollowAngle);
            me->NearTeleportTo(pos.GetPositionX(), pos.GetPositionY(), pos.GetPositionZ(), owner->GetOrientation());
            me->GetMotionMaster()->Clear(false);
            me->GetMotionMaster()->MoveFollow(owner, PET_FOLLOW_DIST, _info->FollowAngle);
        }
        else if (!me->isInCombat() && !me->getVictim() && me->GetMotionMaster()->GetCurrentMovementGeneratorType() != FOLLOW_MOTION_TYPE)
            Follow();

        // The leash is measured from home (Creature::canCreatureAttack): keep it at the master
        me->SetHomePosition(owner->GetPosition());
        return true;
    }

    bool CanFight(Unit* target) const
    {
        return target && target->IsAlive() && me->IsWithinDistInMap(target, FOLLOWER_ASSIST_RANGE) && me->IsValidAttackTarget(target);
    }

    void Assist()
    {
        Player* owner = GetOwnerPlayer();
        if (!owner || !owner->IsAlive())
            return;

        if (owner->IsMounted())
        {
            // A mounted player fights nothing; a follower in a fight he was only flagged into follows instead
            if (me->isInCombat() && me->getAttackers()->empty())
                EnterEvadeMode();
            return;
        }

        if (me->getVictim())
            return;

        // Only what hits the player: his attackers, not his pet's
        for (Unit* attacker : *owner->getAttackers())
            if (CanFight(attacker))
            {
                AttackStart(attacker);
                return;
            }

        // The player fights something that does not hit him (his pet holds it, or it has not reached him): lines, no help
        if (owner->isInCombat() && owner->getVictim())
            TryTalk(SAY_FOLLOWER_COMBAT);
    }

    // His victim until it dies or he evades; a new one only among the attackers of the player (not while he rides), else his own
    Unit* SelectAllowedVictim() const
    {
        Unit* victim = me->getVictim();
        if (CanFight(victim))
            return victim;

        Player* owner = GetOwnerPlayer();
        if (owner && !owner->IsMounted())
            for (Unit* attacker : *owner->getAttackers())
                if (CanFight(attacker))
                    return attacker;

        for (Unit* attacker : *me->getAttackers())
            if (CanFight(attacker))
                return attacker;

        return nullptr;
    }

    void UpdateAI(uint32 diff) override
    {
        if (!_info)
            return;

        if (_talkCooldown)
            _talkCooldown = _talkCooldown > diff ? _talkCooldown - diff : 0;

        _events.Update(diff);
        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_FOLLOWER_SETUP:
                    Setup();
                    break;
                case EVENT_FOLLOWER_ASSIST:
                    Assist();
                    _events.ScheduleEvent(EVENT_FOLLOWER_ASSIST, 1000);
                    break;
                case EVENT_FOLLOWER_CHECK:
                    if (!Check())
                        return;
                    _events.ScheduleEvent(EVENT_FOLLOWER_CHECK, 1000);
                    break;
                default:
                    break;
            }
        }

        if (!me->isInCombat() && !me->getVictim())
            return;

        Unit* target = SelectAllowedVictim();
        if (!target)
        {
            EnterEvadeMode();
            return;
        }

        if (target != me->getVictim())
            AttackStart(target);

        DoMeleeAttackIfReady();
    }

private:
    FollowerInfo const* _info = nullptr;
    ObjectGuid _ownerGUID;
    EventMap _events;
    uint32 _talkCooldown = 0;
};

void AddSC_burning_steppes_followers()
{
    RegisterSpellScript(spell_burning_steppes_follower_summon);
    RegisterAuraScript(spell_burning_steppes_follower_aura);
    RegisterCreatureAI(npc_burning_steppes_follower);
}
