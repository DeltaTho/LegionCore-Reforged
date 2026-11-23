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

// Badlands: the Lost Vikings and the Bad Dogs companions.
//
// The Lost Vikings (Eric "The Swift" 46855, Baelog 46856, Olaf 46857) for the Alliance and the Bad Dogs (Amakkar 47021, Jurrix
// Whitemane 47024, Gargal 47022) for the Horde join the player with the first of their three training quests (27828 / 27834 /
// 27835, 27891 / 27892 / 27893) and stay through The Wrath of a Dragonflight, Their Hunt Continues and The Sorrow and the Fury
// until The Hidden Clutch (27832 / 27897) is handed in. Legion had nothing that summoned them: no spell_area, quest spell,
// SmartAI or script used 87262 / 87589, so the training quests' objectives had no source and the whole arc was out of reach.
//
// What the player sees (sources: warcraft.wiki.gg notes of 27828-27835, 27891-27893, 27829, 27832; Wowhead comments in MoP's
// research badlands\evidence; MoP's companions as the user tested them):
// - Taking any one training quest brings all three at once (ours: MoP ruling R1; the wiki notes speak of the trio); a hunter's
//   or warlock's own pet is dismissed. Taken in combat, they come when the fight is over.
// - All three follow, fight what the player fights and whatever hostile comes within 40 yd of them (wiki 27829: "within 40 yards
//   of a hostile unit"; "they pull extra packs"), and obey Passive / Defensive (/petpassive, /petdefensive) and Follow / Attack
//   given to the leader (Eric / Amakkar, the player's pet).
// - A pet bar: Attack and Follow, and two buttons per training quest taken (all six once the three are taken), at buttons 3-4,
//   6-7 and 9-10 (annick 2011-02-28). Each button use ticks that ability's objective; the two aimed at the player's target
//   (Charge / Kidney Shot, Valhalla Shot / Fiery Blast) need a hostile target selected, and none works while the player is
//   mounted (720258 2010-12-08 [+6]; the refusal is ours). Eric / Amakkar charges and stuns or hands out potions; Baelog / Jurrix
//   shoots the player's target or speeds the three's attacks; Olaf / Gargal raises his shield or taunts the player's target onto
//   himself, or the enemies around him without one.
// - A viking helmet on the player while the dwarves are out (Viking Helmet 87391; the Horde twin Ex-KEF: Active Aura 87592),
//   without the spell data's -50 % kill experience, which no source mentions (MoP questions.md 1, kept).
// - The Bad Dogs ride Mechano-Hogs while the player is mounted and walk with him on foot; the dwarves walk.
// - They vanish in Dustbelch Grotto, the Scar of the Worldbreaker or anywhere outside the arc's seven areas and come back on
//   return; one that dies comes back at full health once the fight is over; after a relog, a death and resurrection or a Dismiss
//   they come back.
// How (ours where no source says): the summon aura 87262 / 87589 on the player stands for "the trio is with you": spell_area
// casts it in the arc's seven areas while a training quest is held or handed in, until The Hidden Clutch is rewarded; the static
// trio at Dragon's Mouth / in the New Kargath inn is shown exactly while the player does not hold it (2026_11_30_66). Its effect
// 0 brings all three, its aura brings back a missing or dead companion every 5 s while the player is alive and out of combat,
// its removal takes them away.
// Legion runtime: spell_area casts the aura at login from the world thread (CMSG_PLAYER_LOGIN is THREADUNSAFE): the summons are
// made in a delayed event on the player (map thread). Player::SetQuestUpdate re-checks only the rows keyed on the quest that
// changed, so abandoning one training quest while another is held removes the aura: its remove hook puts it back when a row
// still fits. A summon made by the spell would take its AreaGroup (TempSummon::InitStats); Map::SummonCreature is used, as for
// the Burning Steppes followers. Legion has no pet-command AI hook: the leader's Follow is read from his CharmInfo.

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
#include "CharmInfo.h"

namespace BadlandsCompanions
{
enum
{
    NPC_ERIC                        = 46855,
    NPC_BAELOG                      = 46856,
    NPC_OLAF                        = 46857,
    NPC_AMAKKAR                     = 47021,
    NPC_GARGAL                      = 47022,
    NPC_JURRIX                      = 47024,

    SPELL_SUMMON_ERIC               = 87262,   // effect 0 summons Eric (SummonProperties 3039: pet), effect 1 the dummy aura
    SPELL_SUMMON_AMAKKAR            = 87589,   // the same for Amakkar

    SPELL_VIKING_HELMET             = 87391,   // owner area aura of the leader: the helmet (effect 0), -50 % kill XP (effect 1)
    SPELL_EXKEF_ACTIVE_AURA         = 87592,

    SPELL_BAELOG_SHOOT              = 6660,    // the helpers' ranged attacks (Legion's sniffed creature_template_spell lists)
    SPELL_JURRIX_FIREBALL           = 34083,

    // The bar (cast by the leader)
    SPELL_ERIC_CHARGE               = 87278,
    SPELL_ERIC_POCKET_POTION        = 87279,
    SPELL_BAELOG_WARCRY             = 87280,
    SPELL_BAELOG_VALHALLA_SHOT      = 87281,
    SPELL_OLAF_SHIELD_WALL          = 87282,
    SPELL_OLAF_MIGHTY_SHOUT         = 87283,
    SPELL_AMAKKAR_KIDNEY_SHOT       = 87608,
    SPELL_AMAKKAR_POCKET_POTION     = 87609,
    SPELL_JURRIX_TIME_WARP          = 87611,
    SPELL_JURRIX_FIERY_BLAST        = 87612,
    SPELL_GARGAL_SHIELD_WALL        = 87613,
    SPELL_GARGAL_MIGHTY_SHOUT       = 87614,

    // What the bar's orders make the other two cast
    SPELL_OLAF_MIGHTY_SHOUT_TAUNT   = 87274,
    SPELL_OLAF_SHIELD_WALL_BUFF     = 87275,
    SPELL_VALHALLA_SHOT_HIT         = 87276,
    SPELL_WARCRY_BUFF               = 87277,
    SPELL_FIERY_BLAST_HIT           = 87593,
    SPELL_TIME_WARP_BUFF            = 87596,
    SPELL_GARGAL_MIGHTY_SHOUT_TAUNT = 87606,
    SPELL_GARGAL_SHIELD_WALL_BUFF   = 87607,

    SUMMON_PROPERTIES_LEADER        = 3039,    // Control 2 (pet): a controllable guardian with a CharmInfo, the pet bar
    SUMMON_PROPERTIES_HELPER        = 2341,    // Control 1 (ally), Title 2 (guardian): a plain guardian with the owner's faction

    DISPLAY_MECHANO_HOG             = 25871,   // Mechano-Hog 29929 (Legion's template addon mount of the Bad Dogs)

    EVENT_COMPANION_SETUP           = 1,
    EVENT_COMPANION_CHECK,

    ACTION_COMPANION_FOLLOW         = 1,
};

enum CompanionRole : uint8
{
    ROLE_LEADER = 0,    // Eric / Amakkar: the pet (bar, stance)
    ROLE_RANGED = 1,    // Baelog / Jurrix
    ROLE_TANK   = 2,    // Olaf / Gargal
    MAX_COMPANION_ROLES
};

float const COMPANION_ASSIST_RANGE      = 40.0f;   // wiki 27829 / 27894
float const COMPANION_CATCH_UP_RANGE    = 60.0f;   // ours (as the Eastern Plaguelands followers on MoP)
float const COMPANION_HELMET_RANGE      = 35.0f;   // inside the owner area aura's 40 yd
float const COMPANION_SHOT_RANGE        = 100.0f;  // 87276 / 87593
int32 const COMPANION_AURA_PERIOD       = 5 * IN_MILLISECONDS;
uint32 const COMPANION_CORPSE_TIME      = 5 * IN_MILLISECONDS;
uint32 const COMPANION_FOLLOW_LOCK      = 3 * IN_MILLISECONDS;
uint32 const COMPANION_RANGED_COOLDOWN  = 3500;    // ours
float const COMPANION_ORDER_RANGE       = 100.0f;  // an ordered target is kept up to the shot's reach (87276 / 87593), not 40 yd
uint8 const COMPANION_AURA_GRACE_CHECKS = 2;       // a companion leaves after 2 s without the aura (it is put back within 200 ms)

struct CompanionTrio
{
    uint32 SummonSpell;                         // the aura on the player and the leader's summon
    uint32 Entries[MAX_COMPANION_ROLES];
    uint32 Quests[MAX_COMPANION_ROLES];         // the training quest each one gives, whose pair of buttons he brings
    uint32 BarSpells[MAX_COMPANION_ROLES][2];
    uint32 Credits[MAX_COMPANION_ROLES][2];     // quest_objectives ObjectID of each button (Horde: Fiery Blast 46865, Time Warp 46864)
    uint32 ActiveAura;                          // the helmet
    uint32 RangedSpell;                         // the ranged helper's attack beyond melee range
    bool Hogs;                                  // ride Mechano-Hogs with a mounted player
};

CompanionTrio const CompanionTrios[2] =
{
    {
        SPELL_SUMMON_ERIC,
        { NPC_ERIC, NPC_BAELOG, NPC_OLAF },
        { 27828, 27834, 27835 },
        { { SPELL_ERIC_CHARGE, SPELL_ERIC_POCKET_POTION }, { SPELL_BAELOG_VALHALLA_SHOT, SPELL_BAELOG_WARCRY }, { SPELL_OLAF_SHIELD_WALL, SPELL_OLAF_MIGHTY_SHOUT } },
        { { 46862, 46863 }, { 46864, 46865 }, { 46866, 46867 } },
        SPELL_VIKING_HELMET,
        SPELL_BAELOG_SHOOT,
        false,
    },
    {
        SPELL_SUMMON_AMAKKAR,
        { NPC_AMAKKAR, NPC_JURRIX, NPC_GARGAL },
        { 27891, 27892, 27893 },
        { { SPELL_AMAKKAR_KIDNEY_SHOT, SPELL_AMAKKAR_POCKET_POTION }, { SPELL_JURRIX_FIERY_BLAST, SPELL_JURRIX_TIME_WARP }, { SPELL_GARGAL_SHIELD_WALL, SPELL_GARGAL_MIGHTY_SHOUT } },
        { { 46862, 46863 }, { 46865, 46864 }, { 46866, 46867 } },
        SPELL_EXKEF_ACTIVE_AURA,
        SPELL_JURRIX_FIREBALL,
        true,
    },
};

// Where each companion walks beside the player (ours): the leader left, the ranged one behind, the tank right. Passed to every
// MoveFollow: Unit::SetMinion re-spreads the follow angles of all controlled units on each summon and unsummon.
float const CompanionFollowAngles[MAX_COMPANION_ROLES] = { float(M_PI) / 2.0f, float(M_PI), float(M_PI) * 1.5f };

// Bar slots of each pair (annick 2011-02-28: buttons 3,4 - 6,7 - 9,10 of the ten). They replace Legion's 7.x default of Move To
// and the three stances (CharmInfo::InitPetActionBar): MoP's sourced 4.x layout, U-1 for the 7.3.5 client.
uint8 const CompanionBarSlots[MAX_COMPANION_ROLES][2] = { { 2, 3 }, { 5, 6 }, { 8, 9 } };

CompanionTrio const* GetTrioBySummonSpell(uint32 spellId)
{
    for (CompanionTrio const& trio : CompanionTrios)
        if (trio.SummonSpell == spellId)
            return &trio;
    return nullptr;
}

CompanionTrio const* GetTrioByEntry(uint32 entry, uint8& role)
{
    for (CompanionTrio const& trio : CompanionTrios)
        for (uint8 r = 0; r < MAX_COMPANION_ROLES; ++r)
            if (trio.Entries[r] == entry)
            {
                role = r;
                return &trio;
            }
    return nullptr;
}

CompanionTrio const* GetTrioByBarSpell(uint32 spellId, uint8& role, uint8& index)
{
    for (CompanionTrio const& trio : CompanionTrios)
        for (uint8 r = 0; r < MAX_COMPANION_ROLES; ++r)
            for (uint8 i = 0; i < 2; ++i)
                if (trio.BarSpells[r][i] == spellId)
                {
                    role = r;
                    index = i;
                    return &trio;
                }
    return nullptr;
}

// A pair of buttons shows while its training quest is taken, done or handed in (after the three hand-ins all six stay)
bool CompanionPairShown(Player* player, CompanionTrio const* trio, uint8 role)
{
    return player->GetQuestStatus(trio->Quests[role]) != QUEST_STATUS_NONE;
}

// His living copy among the owner's minions (alive, not on its way out); any other copy (a corpse, one being unsummoned) is
// reported through pending
Creature* FindCompanion(Unit* owner, uint32 entry, bool* pending = nullptr)
{
    Creature* living = nullptr;
    std::list<Creature*> minions;
    owner->GetAllMinionsByEntry(minions, entry);
    for (Creature* minion : minions)
    {
        if (!minion->IsInWorld())
            continue;
        if (!living && minion->IsAlive() && !minion->IsDespawn())
            living = minion;
        else if (pending)
            *pending = true;
    }
    return living;
}

// Never two of one: every copy of the entry but keep goes
void DismissCompanion(Unit* owner, uint32 entry, Creature* keep = nullptr)
{
    std::list<Creature*> minions;
    owner->GetAllMinionsByEntry(minions, entry);
    for (Creature* minion : minions)
        if (minion != keep && !minion->IsDespawn())
            minion->DespawnOrUnsummon();
}

void DismissCompanions(Unit* owner, CompanionTrio const* trio)
{
    for (uint8 role = 0; role < MAX_COMPANION_ROLES; ++role)
        DismissCompanion(owner, trio->Entries[role]);
}

// A spell_area row of the summon spell fits the player where he stands (the rows Player::SetQuestUpdate did not look at too)
bool CompanionAuraFits(Player* player, uint32 spellId)
{
    uint32 zone = 0, area = 0;
    player->GetZoneAndAreaId(zone, area);
    SpellAreaMapBounds bounds = sSpellMgr->GetSpellAreaMapBounds(spellId);
    for (SpellAreaMap::const_iterator itr = bounds.first; itr != bounds.second; ++itr)
        if (itr->second.IsFitToRequirements(player, zone, area))
            return true;
    return false;
}

// Summons whichever of the three is missing: never two of one, never for a dead player, one in combat, on a flight path or in a
// vehicle (the next check brings them once he is off), never while an old copy is still on its way out (the leader's pet slot
// would stay with the old one). The leader first: his pet category dismisses a hunter's or warlock's own pet (Unit::SetMinion),
// as the sources say. SummonProperties 3039 and 2341 have no slot: the three never evict each other.
void SummonMissingCompanions(Player* player, CompanionTrio const* trio)
{
    if (!player || !player->IsInWorld() || !player->IsAlive() || player->isInCombat() || player->isInFlight() || player->GetVehicle())
        return;
    if (!player->HasAura(trio->SummonSpell))
        return;

    for (uint8 role = 0; role < MAX_COMPANION_ROLES; ++role)
    {
        uint32 entry = trio->Entries[role];
        bool pending = false;
        Creature* living = FindCompanion(player, entry, &pending);
        if (living)
        {
            DismissCompanion(player, entry, living);
            continue;
        }
        if (pending)
            continue;

        SummonPropertiesEntry const* properties = sSummonPropertiesStore.LookupEntry(role == ROLE_LEADER ? SUMMON_PROPERTIES_LEADER : SUMMON_PROPERTIES_HELPER);
        if (!properties)
            continue;

        Position pos = player->GetNearPosition(2.5f, CompanionFollowAngles[role]);
        pos.SetOrientation(player->GetOrientation());
        if (!player->GetMap()->SummonCreature(entry, pos, properties, 0, player, ObjectGuid::Empty, 0))
            TC_LOG_ERROR("scripts", "Badlands companions: could not summon %u for player %u", entry, player->GetGUIDLow());
    }
}
} // namespace BadlandsCompanions

using namespace BadlandsCompanions;

// 87262 The Lost Vikings: Summon Eric, 87589 Ex-KEF: Summon Amakkar (effect 0, the leader's summon)
// Cast on the player by spell_area: on accept, on entering one of the arc's areas, at login, after resurrection, on any quest
// status change of the rows' quests. Effect 0 brings all three, from a delayed event on the player: the login cast comes from the
// world thread. Refused for a dead player (resurrection casts it again).
class spell_badlands_companion_summon : public SpellScript
{
    PrepareSpellScript(spell_badlands_companion_summon);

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
        CompanionTrio const* trio = GetTrioBySummonSpell(GetSpellInfo()->Id);
        if (!player || !trio)
            return;

        // The aura (effect 1) is applied after this effect: the delayed event finds it on
        player->AddDelayedEvent(100, [player, trio]() -> void
        {
            SummonMissingCompanions(player, trio);
        });
    }

    void Register() override
    {
        OnCheckCast += SpellCheckCastFn(spell_badlands_companion_summon::CheckCast);
        OnEffectHit += SpellEffectFn(spell_badlands_companion_summon::HandleSummon, EFFECT_0, SPELL_EFFECT_SUMMON);
    }
};

// The same spells, effect 1 (the dummy aura on the player: "the trio is with you")
// - Every 5 s: a missing or dead companion comes back while the player is alive and out of combat (after a fight, a death and
//   resurrection, a Dismiss, a class pet summoned in the leader's place). A relog needs nothing: the aura of a spell with
//   spell_area rows is never saved (Aura::CanBeSaved) and login casts it again.
// - Removed while a spell_area row still fits (Player::SetQuestUpdate looked only at the rows of the quest that changed, e.g. one
//   training quest abandoned while another is held): put back 200 ms later, the companions stay. Removed for good (an area
//   outside the set, every training quest abandoned before its hand-in, The Hidden Clutch rewarded): the three go.
// - Death persistent (SPELL_ATTR3_DEATH_PERSISTENT): at the player's death the core unsummons them (RemoveAllControlled) and the
//   aura stays; the check brings them back after resurrection.
class spell_badlands_companion_aura : public AuraScript
{
    PrepareAuraScript(spell_badlands_companion_aura);

    void CalcPeriodic(AuraEffect const* /*aurEff*/, bool& isPeriodic, int32& amplitude)
    {
        isPeriodic = true;
        amplitude = COMPANION_AURA_PERIOD;
    }

    void HandlePeriodic(AuraEffect const* /*aurEff*/)
    {
        PreventDefaultAction();

        if (Player* player = GetTarget()->ToPlayer())
            if (CompanionTrio const* trio = GetTrioBySummonSpell(GetId()))
                SummonMissingCompanions(player, trio);
    }

    void AfterRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        if (GetTargetApplication()->GetRemoveMode() == AURA_REMOVE_BY_DEATH)
            return;

        Player* player = GetTarget()->ToPlayer();
        CompanionTrio const* trio = GetTrioBySummonSpell(GetId());
        if (!player || !trio)
            return;

        if (player->IsInWorld() && CompanionAuraFits(player, trio->SummonSpell))
        {
            player->AddDelayedEvent(200, [player, trio]() -> void
            {
                if (player->HasAura(trio->SummonSpell))
                    return;
                if (CompanionAuraFits(player, trio->SummonSpell))
                    player->CastSpell(player, trio->SummonSpell, true);
                else
                    DismissCompanions(player, trio);
            });
            return;
        }

        DismissCompanions(player, trio);
    }

    void Register() override
    {
        DoEffectCalcPeriodic += AuraEffectCalcPeriodicFn(spell_badlands_companion_aura::CalcPeriodic, EFFECT_1, SPELL_AURA_DUMMY);
        OnEffectPeriodic += AuraEffectPeriodicFn(spell_badlands_companion_aura::HandlePeriodic, EFFECT_1, SPELL_AURA_DUMMY);
        AfterEffectRemove += AuraEffectRemoveFn(spell_badlands_companion_aura::AfterRemove, EFFECT_1, SPELL_AURA_DUMMY, AURA_EFFECT_HANDLE_REAL);
    }
};

// 46855 Eric "The Swift", 46856 Baelog, 46857 Olaf, 47021 Amakkar, 47024 Jurrix Whitemane, 47022 Gargal
// - The leader is the player's pet (a controllable guardian with a CharmInfo). He starts on Assist (REACT_HELPER; Legion's
//   guardians start aggressive, Guardian::InitStats); his stance (/petpassive, /petdefensive, /petassist) drives the other two
//   (ours). No line-of-sight aggro of their own: they pick targets in the 1 s check.
// - Targets, in order: what the player hits, the player's selected target when it fights him, the leader's target, what attacks
//   the player or the three, and (Assist / Aggressive) the nearest hostile creature within 40 yd that is not a guard, a civilian or
//   a creature of a player faction (never the other faction's town on their own; one that attacks is fought above). Riding past,
//   only what has turned on them (as the Burning Steppes followers).
// - Follow given to the leader brings all three back and keeps them out of fights for 3 s (ours).
// - Left more than 60 yd behind (the player rode on, a same-map teleport): brought to the player. Kept active (their grid would
//   stop updating out of every player's sight) and their home kept at the player (Legion leashes from home).
// - The ranged one (Baelog: Shoot 6660, Jurrix: Fireball 34083, Legion's sniffed creature_template_spell lists; MoP's companions
//   only fought in melee) shoots his target when it is out of melee reach.
// - The template's health multiplier is applied once (creature_template_wdb.HpMulti: Eric, Olaf, Amakkar, Gargal 1.5; Baelog and
//   Jurrix 0.6): the guardian summon leaves it out (Guardian::InitStatsForLevel).
// - A dead one is gone after 5 s; the aura's check brings him back after the fight. The leader keeps the helmet on the player
//   (put back after it fell off out of range); the Bad Dogs ride Mechano-Hogs while the player is mounted (Legion's template
//   addon mounts them: off at summon and after an evade while the player is on foot, and in a fight).
// - Gone when the player is gone, on another map, or without the aura for 2 s (the aura's remove hook puts it back within 200 ms
//   when it still belongs; the companions do not leave meanwhile).
struct npc_badlands_companion : public ScriptedAI
{
    npc_badlands_companion(Creature* creature) : ScriptedAI(creature) { }

    void IsSummonedBy(Unit* summoner) override
    {
        _trio = GetTrioByEntry(me->GetEntry(), _role);
        if (!_trio || !summoner || summoner->GetTypeId() != TYPEID_PLAYER)
        {
            _trio = nullptr;
            return;
        }

        _ownerGUID = summoner->GetGUID();
        me->setActive(true);
        me->SetReactState(_role == ROLE_LEADER ? REACT_HELPER : REACT_DEFENSIVE);

        if (_trio->Hogs && !summoner->IsMounted())
            me->Dismount();

        // Guardian::InitSummon sends the bar right after this hook (with the quests held now: also after a login or a re-summon)
        if (_role == ROLE_LEADER)
        {
            _barMask = 0xFF;
            BuildBar(summoner->ToPlayer(), false);
        }

        _events.Reset();
        // After the summon's own InitStats (level, base health and faction of the owner)
        _events.ScheduleEvent(EVENT_COMPANION_SETUP, 500);
        _events.ScheduleEvent(EVENT_COMPANION_CHECK, 1000);
    }

    Player* GetOwnerPlayer() const
    {
        return _ownerGUID ? ObjectAccessor::GetPlayer(*me, _ownerGUID) : nullptr;
    }

    Creature* GetLeader(Player* owner)
    {
        if (_role == ROLE_LEADER)
            return me;
        return FindCompanion(owner, _trio->Entries[ROLE_LEADER]);
    }

    ReactStates GetStance(Player* owner)
    {
        if (Creature* leader = GetLeader(owner))
            _stance = leader->GetReactState();
        return _stance;
    }

    // Attack, Follow and the pairs of the quests held; the rest empty. Rebuilt when a training quest is taken or abandoned, and
    // sent again then and after a vehicle or a charm (the client knows the pet's buttons only from this packet, and
    // Player::CharmSpellInitialize sends the first controlled unit's: the charm, else UNIT_FIELD_SUMMON)
    void BuildBar(Player* owner, bool send)
    {
        CharmInfo* charmInfo = me->GetCharmInfo();
        if (!charmInfo || !owner)
            return;

        uint8 mask = 0;
        for (uint8 role = 0; role < MAX_COMPANION_ROLES; ++role)
            if (CompanionPairShown(owner, _trio, role))
                mask |= 1 << role;

        bool changed = mask != _barMask;
        if (!changed && !send)
            return;
        _barMask = mask;

        charmInfo->SetActionBar(0, COMMAND_ATTACK, ACT_COMMAND);
        charmInfo->SetActionBar(1, COMMAND_FOLLOW, ACT_COMMAND);
        for (uint8 slot = 2; slot < MAX_UNIT_ACTION_BAR_INDEX; ++slot)
            charmInfo->SetActionBar(slot, 0, ACT_PASSIVE);
        for (uint8 role = 0; role < MAX_COMPANION_ROLES; ++role)
            if (mask & (1 << role))
                for (uint8 i = 0; i < 2; ++i)
                    charmInfo->SetActionBar(CompanionBarSlots[role][i], _trio->BarSpells[role][i], ACT_PASSIVE);

        // Not from IsSummonedBy (not in world yet): Guardian::InitSummon sends it right after
        if (me->IsInWorld() && owner->GetMinionGUID() == me->GetGUID() && !owner->GetCharmGUID())
            owner->CharmSpellInitialize();
    }

    void MoveInLineOfSight(Unit* /*who*/) override { }

    void AttackStart(Unit* who) override
    {
        if (!who || !_trio)
            return;

        // Riding past: only what has turned on them
        if (Player* owner = GetOwnerPlayer())
            if (owner->IsMounted() && who->getVictim() != me)
                return;

        // The pet bar's Attack (PetHandler sets "command attack" and calls AttackStart at once): an ordered target, kept beyond
        // the 40 yd assist range
        if (CharmInfo* charmInfo = me->GetCharmInfo())
            if (charmInfo->IsCommandAttack())
            {
                _orderedGUID = who->GetGUID();
                charmInfo->SetIsCommandAttack(false);
            }

        if (me->IsMounted())
            me->Dismount();

        ScriptedAI::AttackStart(who);
    }

    // An order of the bar carried out by a helper (the shot, the shout): its target is kept beyond 40 yd too
    void SetGUID(ObjectGuid const& guid, int32 /*id*/) override
    {
        _orderedGUID = guid;
    }

    void EnterEvadeMode() override
    {
        ScriptedAI::EnterEvadeMode();
        if (!_trio)
            return;

        // The evade reloads the template addon: the Bad Dogs' hog comes back
        if (_trio->Hogs && me->IsMounted())
            if (Player* owner = GetOwnerPlayer())
                if (!owner->IsMounted())
                    me->Dismount();
        Follow();
    }

    void JustDied(Unit* /*killer*/) override
    {
        _events.Reset();
        me->DespawnOrUnsummon(COMPANION_CORPSE_TIME);
    }

    void DoAction(int32 const action) override
    {
        if (action != ACTION_COMPANION_FOLLOW || !_trio)
            return;

        _followLock = COMPANION_FOLLOW_LOCK;
        if (me->isInCombat() || me->getVictim())
            EnterEvadeMode();
        else
            Follow();
    }

    void Follow()
    {
        Player* owner = GetOwnerPlayer();
        if (!owner || !_trio || me->getVictim())
            return;

        me->GetMotionMaster()->Clear(false);
        me->GetMotionMaster()->MoveFollow(owner, PET_FOLLOW_DIST, CompanionFollowAngles[_role]);
    }

    void Setup()
    {
        if (CreatureTemplate const* cinfo = me->GetCreatureTemplate())
            if (cinfo->HpMulti > 0.0f && cinfo->HpMulti != 1.0f)
            {
                me->SetCreateHealth(uint32(me->GetCreateHealth() * cinfo->HpMulti));
                me->UpdateMaxHealth();
                me->SetFullHealth();
            }

        Follow();
    }

    // The leader's Follow (and Passive, which brings the pet back too) arrives only in his CharmInfo (PetHandler sets "returning";
    // Legion has no pet-command AI hook): the three come back
    void CheckFollowOrder(Player* owner)
    {
        CharmInfo* charmInfo = me->GetCharmInfo();
        if (!charmInfo || !charmInfo->IsReturning())
            return;

        charmInfo->SetIsReturning(false);
        for (uint8 role = 0; role < MAX_COMPANION_ROLES; ++role)
            if (Creature* companion = FindCompanion(owner, _trio->Entries[role]))
                if (companion->IsAIEnabled)
                    companion->AI()->DoAction(ACTION_COMPANION_FOLLOW);
    }

    bool Check()
    {
        Player* owner = GetOwnerPlayer();
        if (!owner || !owner->IsInWorld() || owner->GetMapId() != me->GetMapId())
        {
            me->DespawnOrUnsummon();
            return false;
        }

        if (owner->HasAura(_trio->SummonSpell))
            _auraMissingChecks = 0;
        else if (++_auraMissingChecks >= COMPANION_AURA_GRACE_CHECKS)
        {
            me->DespawnOrUnsummon();
            return false;
        }

        if (!me->IsWithinDistInMap(owner, COMPANION_CATCH_UP_RANGE) && !owner->isInFlight() && !owner->GetVehicle())
        {
            if (me->isInCombat() || me->getVictim())
                EnterEvadeMode();

            Position pos = owner->GetNearPosition(2.5f, CompanionFollowAngles[_role]);
            me->NearTeleportTo(pos.GetPositionX(), pos.GetPositionY(), pos.GetPositionZ(), owner->GetOrientation());
            me->GetMotionMaster()->Clear(false);
            me->GetMotionMaster()->MoveFollow(owner, PET_FOLLOW_DIST, CompanionFollowAngles[_role]);
        }
        else if (!me->getVictim() && me->GetMotionMaster()->GetCurrentMovementGeneratorType() != FOLLOW_MOTION_TYPE)
            Follow();

        // The leash is measured from home (Creature::canCreatureAttack): keep it at the player
        me->SetHomePosition(owner->GetPosition());

        if (_role == ROLE_LEADER)
        {
            // Back from a vehicle or a charm: the client shows that bar and forgets ours
            bool charmed = !owner->GetCharmGUID().IsEmpty();
            BuildBar(owner, _ownerCharmed && !charmed);
            _ownerCharmed = charmed;
        }

        // The helmet: an owner area aura of 40 yd, cast only within its reach (else it would be cast every second for nothing)
        if (_role == ROLE_LEADER && !owner->HasAura(_trio->ActiveAura) && me->IsWithinDistInMap(owner, COMPANION_HELMET_RANGE))
            me->CastSpell(me, _trio->ActiveAura, true);

        if (_trio->Hogs)
        {
            if (owner->IsMounted() && !me->IsMounted() && !me->isInCombat())
                me->Mount(DISPLAY_MECHANO_HOG);
            else if (!owner->IsMounted() && me->IsMounted())
                me->Dismount();
        }
        return true;
    }

    bool CanFight(Unit* target, bool ordered = false) const
    {
        return target && target->IsAlive() && me->IsWithinDistInMap(target, ordered ? COMPANION_ORDER_RANGE : COMPANION_ASSIST_RANGE)
            && me->IsValidAttackTarget(target) && !target->HasUnitState(UNIT_STATE_EVADE);
    }

    // What the player or the three are fighting (the first four kinds of target above)
    Unit* SelectFightTarget(Player* owner)
    {
        if (CanFight(owner->getVictim()))
            return owner->getVictim();

        Unit* selected = owner->GetSelectedUnit();
        if (selected && selected->getVictim() == owner && CanFight(selected))
            return selected;

        if (Creature* leader = GetLeader(owner))
            if (leader != me && CanFight(leader->getVictim()))
                return leader->getVictim();

        for (Unit* attacker : *owner->getAttackers())
            if (CanFight(attacker))
                return attacker;

        for (uint8 role = 0; role < MAX_COMPANION_ROLES; ++role)
            if (Creature* companion = FindCompanion(owner, _trio->Entries[role]))
                for (Unit* attacker : *companion->getAttackers())
                    if (CanFight(attacker))
                        return attacker;

        return nullptr;
    }

    // Assist / Aggressive: the nearest hostile creature within 40 yd, not of a town
    Unit* SelectProximityTarget(Player* owner)
    {
        std::list<Creature*> creatures;
        me->GetCreatureListInGrid(creatures, COMPANION_ASSIST_RANGE);

        Unit* nearest = nullptr;
        for (Creature* creature : creatures)
        {
            if (creature->IsControlledByPlayer() || !creature->IsHostileTo(owner) || !CanFight(creature))
                continue;
            if (creature->isGuard() || creature->isCivilian())
                continue;
            if (FactionTemplateEntry const* faction = creature->getFactionTemplateEntry())
                if (faction->FactionGroup & (FACTION_MASK_ALLIANCE | FACTION_MASK_HORDE))
                    continue;
            if (!me->IsWithinLOSInMap(creature))
                continue;
            if (!nearest || me->GetExactDist(creature) < me->GetExactDist(nearest))
                nearest = creature;
        }
        return nearest;
    }

    void Assist()
    {
        Player* owner = GetOwnerPlayer();
        if (!owner || !owner->IsAlive())
            return;

        if (owner->IsMounted())
        {
            // A mounted player fights nothing; a companion only flagged into a fight follows instead
            if (me->isInCombat() && me->getAttackers()->empty())
                EnterEvadeMode();
            return;
        }

        ReactStates stance = GetStance(owner);
        if (stance == REACT_PASSIVE)
        {
            if (_role != ROLE_LEADER && me->getVictim())
                EnterEvadeMode();
            return;
        }

        if (_followLock || me->getVictim())
            return;

        Unit* target = SelectFightTarget(owner);
        if (!target && (stance == REACT_HELPER || stance == REACT_AGGRESSIVE))
            target = SelectProximityTarget(owner);
        if (target)
            AttackStart(target);
    }

    // His victim until it dies or he is called back; a new one among what the player or the three fight (not the proximity
    // search), and what attacks him. On Passive the helpers take none (Assist sends them back) and the leader keeps only the
    // victim he was ordered onto (COMMAND_ATTACK reaches AttackStart).
    Unit* SelectAllowedVictim(Player* owner, ReactStates stance)
    {
        bool passive = stance == REACT_PASSIVE;
        Unit* victim = me->getVictim();
        bool ordered = victim && !_orderedGUID.IsEmpty() && victim->GetGUID() == _orderedGUID;
        if (CanFight(victim, ordered) && (!passive || _role == ROLE_LEADER))
            return victim;
        if (passive)
            return nullptr;

        if (owner && !owner->IsMounted())
            if (Unit* target = SelectFightTarget(owner))
                return target;

        for (Unit* attacker : *me->getAttackers())
            if (CanFight(attacker))
                return attacker;

        return nullptr;
    }

    void UpdateAI(uint32 diff) override
    {
        if (!_trio)
            return;

        _followLock = _followLock > diff ? _followLock - diff : 0;
        _rangedCooldown = _rangedCooldown > diff ? _rangedCooldown - diff : 0;

        Player* owner = GetOwnerPlayer();
        if (owner && _role == ROLE_LEADER)
        {
            CheckFollowOrder(owner);

            // A bar spell sets "command attack" too (HandlePetActionHelper) without an AttackStart: not an order to keep
            if (CharmInfo* charmInfo = me->GetCharmInfo())
                if (charmInfo->IsCommandAttack())
                    charmInfo->SetIsCommandAttack(false);
        }

        _events.Update(diff);
        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_COMPANION_SETUP:
                    Setup();
                    break;
                case EVENT_COMPANION_CHECK:
                    if (!Check())
                        return;
                    Assist();
                    _events.ScheduleEvent(EVENT_COMPANION_CHECK, 1000);
                    break;
                default:
                    break;
            }
        }

        if (!me->isInCombat() && !me->getVictim())
            return;

        Unit* target = owner ? SelectAllowedVictim(owner, GetStance(owner)) : nullptr;
        if (!target)
        {
            // Nothing (left) to fight: back to the player. Not a full evade on every update: a guardian is flagged into each of
            // its owner's fights (combat is shared with controlled units), and an evade reloads the addon and drops the buffs.
            if (me->getVictim())
                me->AttackStop();
            if (me->GetMotionMaster()->GetCurrentMovementGeneratorType() != FOLLOW_MOTION_TYPE)
                Follow();
            return;
        }

        if (target != me->getVictim())
            AttackStart(target);

        if (me->HasUnitState(UNIT_STATE_CASTING) || !me->getVictim())
            return;

        if (_role == ROLE_RANGED && !_rangedCooldown && !me->IsWithinMeleeRange(me->getVictim()))
        {
            DoCast(me->getVictim(), _trio->RangedSpell);
            _rangedCooldown = COMPANION_RANGED_COOLDOWN;
        }

        DoMeleeAttackIfReady();
    }

private:
    CompanionTrio const* _trio = nullptr;
    uint8 _role = ROLE_LEADER;
    ObjectGuid _ownerGUID;
    ObjectGuid _orderedGUID;
    EventMap _events;
    uint32 _followLock = 0;
    uint32 _rangedCooldown = 0;
    uint8 _auraMissingChecks = 0;
    ReactStates _stance = REACT_HELPER;
    uint8 _barMask = 0xFF;
    bool _ownerCharmed = false;
};

// ---------------------------------------------------------------------------------------------------------------------------
// The bar's six abilities. The pet bar casts them as the leader (HandlePetActionHelper: only spells in creature_template
// spell1-8, Creature::HasSpell; none with an enemy-area TargetA), through Spell::preparePetCast -> CheckPetCast, where OnCheckCast
// runs.
// ---------------------------------------------------------------------------------------------------------------------------

// The player behind a companion's cast, and that cast's place in the trio
struct CompanionCastContext
{
    Player* Owner = nullptr;
    CompanionTrio const* Trio = nullptr;
    uint8 Role = 0;
    uint8 Index = 0;
};

static bool GetCompanionCastContext(Unit* caster, uint32 spellId, CompanionCastContext& ctx)
{
    if (!caster || caster->GetTypeId() != TYPEID_UNIT)
        return false;
    ctx.Trio = GetTrioByBarSpell(spellId, ctx.Role, ctx.Index);
    if (!ctx.Trio || caster->GetEntry() != ctx.Trio->Entries[ROLE_LEADER])
        return false;
    Unit* owner = caster->GetOwner();
    ctx.Owner = owner ? owner->ToPlayer() : nullptr;
    return ctx.Owner != nullptr;
}

// The two abilities aimed at the player's target: Charge / Kidney Shot (87278 / 87608, all effects TARGET_UNIT_TARGET_ENEMY) and
// Valhalla Shot / Fiery Blast (87281 / 87612, whose shot 87276 / 87593 is TARGET_UNIT_TARGET_ENEMY: "the enemy you have
// selected"). The other four act on the companions (Pocket Potion, Warcry / Time Warp: area entries around the caster; Shield
// Wall: the tank himself) or around the tank (Mighty Shout: TARGET_UNIT_SRC_AREA_ENEMY).
static bool CompanionAbilityNeedsTarget(uint32 spellId)
{
    switch (spellId)
    {
        case SPELL_ERIC_CHARGE:
        case SPELL_AMAKKAR_KIDNEY_SHOT:
        case SPELL_BAELOG_VALHALLA_SHOT:
        case SPELL_JURRIX_FIERY_BLAST:
            return true;
        default:
            return false;
    }
}

// Usable while the player holds the ability's quest (or has handed it in) and is not mounted (720258 2010-12-08 [+6]; the
// refusal is ours); the companion who carries it out must be there. Charge / Kidney Shot and Valhalla Shot / Fiery Blast need a
// hostile target selected (Adelorna 2010-12-01 [+30]: "you have to tag the mob ... before the abilities become active"), the
// shot within 100 yd of the shooter. Mighty Shout taunts a selected hostile target only within 40 yd of the tank (ours), else
// the enemies around him (the spell's own area).
static SpellCastResult CheckCompanionAbility(Unit* caster, uint32 spellId)
{
    CompanionCastContext ctx;
    if (!GetCompanionCastContext(caster, spellId, ctx))
        return SPELL_FAILED_DONT_REPORT;

    if (ctx.Owner->IsMounted())
        return SPELL_FAILED_NOT_MOUNTED;

    if (!CompanionPairShown(ctx.Owner, ctx.Trio, ctx.Role))
        return SPELL_FAILED_DONT_REPORT;

    Unit* target = ctx.Owner->GetSelectedUnit();
    if (target && (!target->IsAlive() || !ctx.Owner->IsValidAttackTarget(target)))
        target = nullptr;

    if (!target && CompanionAbilityNeedsTarget(spellId))
        return SPELL_FAILED_BAD_TARGETS;

    if (ctx.Role != ROLE_LEADER)
    {
        Creature* helper = FindCompanion(ctx.Owner, ctx.Trio->Entries[ctx.Role]);
        if (!helper)
            return SPELL_FAILED_NO_VALID_TARGETS;

        if (spellId == SPELL_BAELOG_VALHALLA_SHOT || spellId == SPELL_JURRIX_FIERY_BLAST)
        {
            if (!target || !helper->IsWithinDistInMap(target, COMPANION_SHOT_RANGE))
                return SPELL_FAILED_OUT_OF_RANGE;
        }
        else if (spellId == SPELL_OLAF_MIGHTY_SHOUT || spellId == SPELL_GARGAL_MIGHTY_SHOUT)
        {
            if (target && !helper->IsWithinDistInMap(target, COMPANION_ASSIST_RANGE))
                return SPELL_FAILED_OUT_OF_RANGE;
        }
    }
    return SPELL_CAST_OK;
}

// The ability credit, per use (KilledMonsterCredit counts only for a quest in the log that needs it). MoP's playerbot group
// credit is not ported (no bots in Legion): a second real player uses his own companions.
static void CreditCompanionCast(Unit* caster, uint32 spellId)
{
    CompanionCastContext ctx;
    if (GetCompanionCastContext(caster, spellId, ctx))
        ctx.Owner->KilledMonsterCredit(ctx.Trio->Credits[ctx.Role][ctx.Index]);
}

// 87278 Eric's Charge, 87608 Amakkar's Kidney Shot: the spell itself charges and stuns the explicit target; credit 46862
class spell_badlands_companion_charge : public SpellScript
{
    PrepareSpellScript(spell_badlands_companion_charge);

    SpellCastResult CheckCast()
    {
        return CheckCompanionAbility(GetCaster(), GetSpellInfo()->Id);
    }

    void HandleAfterCast()
    {
        CreditCompanionCast(GetCaster(), GetSpellInfo()->Id);
    }

    void Register() override
    {
        OnCheckCast += SpellCheckCastFn(spell_badlands_companion_charge::CheckCast);
        AfterCast += SpellCastFn(spell_badlands_companion_charge::HandleAfterCast);
    }
};

// 87279 Eric's Pocket Potion, 87609 Amakkar's Pocket Potion: heals the three over 10 s (effect 0, area entries: Legion has no
// source-13 conditions for it, and the hook still runs, Spell::SelectImplicitAreaTargets): this player's three, not another
// player's beside them (effect 1's trigger heals the player himself, as the spell data say); credit 46863
class spell_badlands_companion_potion : public SpellScript
{
    PrepareSpellScript(spell_badlands_companion_potion);

    SpellCastResult CheckCast()
    {
        return CheckCompanionAbility(GetCaster(), GetSpellInfo()->Id);
    }

    void FilterTargets(std::list<WorldObject*>& targets)
    {
        targets.clear();
        CompanionCastContext ctx;
        if (!GetCompanionCastContext(GetCaster(), GetSpellInfo()->Id, ctx))
            return;
        for (uint8 role = 0; role < MAX_COMPANION_ROLES; ++role)
            if (Creature* companion = FindCompanion(ctx.Owner, ctx.Trio->Entries[role]))
                targets.push_back(companion);
    }

    void HandleAfterCast()
    {
        CreditCompanionCast(GetCaster(), GetSpellInfo()->Id);
    }

    void Register() override
    {
        OnCheckCast += SpellCheckCastFn(spell_badlands_companion_potion::CheckCast);
        OnObjectAreaTargetSelect += SpellObjectAreaTargetSelectFn(spell_badlands_companion_potion::FilterTargets, EFFECT_0, TARGET_UNIT_DEST_AREA_ENTRY);
        AfterCast += SpellCastFn(spell_badlands_companion_potion::HandleAfterCast);
    }
};

// 87281 Baelog's Valhalla Shot / 87612 Jurrix's Fiery Blast (script effect), 87280 Baelog's Warcry / 87611 Jurrix's Time Warp,
// 87282 / 87613 Shield Wall, 87283 / 87614 Mighty Shout (dummies): the leader's order, carried out by the right companion of this
// player (the effect's area entry target, set here): the shot at the player's selected target (808808 "click on the flameblade,
// not the npc"), the attack speed buff on the three (87277 / 87596), the shield on himself (87275 / 87607), the taunt onto
// himself (87274 / 87606) of the player's target, or without one of the enemies within 15 yd of him. Credits 46864-46867.
class spell_badlands_companion_order : public SpellScript
{
    PrepareSpellScript(spell_badlands_companion_order);

    SpellCastResult CheckCast()
    {
        return CheckCompanionAbility(GetCaster(), GetSpellInfo()->Id);
    }

    void FilterTargets(std::list<WorldObject*>& targets)
    {
        targets.clear();
        CompanionCastContext ctx;
        if (!GetCompanionCastContext(GetCaster(), GetSpellInfo()->Id, ctx))
            return;
        if (Creature* helper = FindCompanion(ctx.Owner, ctx.Trio->Entries[ctx.Role]))
            targets.push_back(helper);
    }

    void HandleOrder(SpellEffIndex effIndex)
    {
        PreventHitDefaultEffect(effIndex);

        Unit* helper = GetHitUnit();
        CompanionCastContext ctx;
        if (!helper || !GetCompanionCastContext(GetCaster(), GetSpellInfo()->Id, ctx))
            return;
        _orderCarried = true;

        Unit* target = ctx.Owner->GetSelectedUnit();
        if (target && (!target->IsAlive() || !helper->IsValidAttackTarget(target)))
            target = nullptr;

        auto attack = [helper](Unit* victim)
        {
            if (victim && helper->IsAIEnabled && !helper->getVictim())
            {
                helper->ToCreature()->AI()->SetGUID(victim->GetGUID(), 0);
                helper->ToCreature()->AI()->AttackStart(victim);
            }
        };

        switch (GetSpellInfo()->Id)
        {
            case SPELL_BAELOG_VALHALLA_SHOT:
            case SPELL_JURRIX_FIERY_BLAST:
                if (target)
                {
                    helper->CastSpell(target, GetSpellInfo()->Id == SPELL_BAELOG_VALHALLA_SHOT ? SPELL_VALHALLA_SHOT_HIT : SPELL_FIERY_BLAST_HIT, true);
                    attack(target);
                }
                break;
            case SPELL_BAELOG_WARCRY:
                helper->CastSpell(helper, SPELL_WARCRY_BUFF, true);
                break;
            case SPELL_JURRIX_TIME_WARP:
                helper->CastSpell(helper, SPELL_TIME_WARP_BUFF, true);
                break;
            case SPELL_OLAF_SHIELD_WALL:
                helper->CastSpell(helper, SPELL_OLAF_SHIELD_WALL_BUFF, true);
                break;
            case SPELL_GARGAL_SHIELD_WALL:
                helper->CastSpell(helper, SPELL_GARGAL_SHIELD_WALL_BUFF, true);
                break;
            case SPELL_OLAF_MIGHTY_SHOUT:
            case SPELL_GARGAL_MIGHTY_SHOUT:
                helper->CastSpell(helper, GetSpellInfo()->Id == SPELL_OLAF_MIGHTY_SHOUT ? SPELL_OLAF_MIGHTY_SHOUT_TAUNT : SPELL_GARGAL_MIGHTY_SHOUT_TAUNT, true);
                attack(target);
                break;
            default:
                break;
        }
    }

    // Only an order that reached its companion counts (the target can be lost in Spell::AddUnitTarget, e.g. to line of sight)
    void HandleAfterCast()
    {
        if (_orderCarried)
            CreditCompanionCast(GetCaster(), GetSpellInfo()->Id);
    }

    bool _orderCarried = false;

    void Register() override
    {
        OnCheckCast += SpellCheckCastFn(spell_badlands_companion_order::CheckCast);
        OnObjectAreaTargetSelect += SpellObjectAreaTargetSelectFn(spell_badlands_companion_order::FilterTargets, EFFECT_0, TARGET_UNIT_DEST_AREA_ENTRY);
        // Script effect on the two shots, dummy on the other four
        OnEffectHitTarget += SpellEffectFn(spell_badlands_companion_order::HandleOrder, EFFECT_0, SPELL_EFFECT_ANY);
        AfterCast += SpellCastFn(spell_badlands_companion_order::HandleAfterCast);
    }
};

// 87277 Baelog's Warcry, 87596 Jurrix's Time Warp (effect 0, area entries; no source-13 conditions in Legion): the three of the
// caster's owner only (MoP relied on its conditions for the entries; here: the trio's entries, owned by the same player).
// Effect 1 triggers 87285 / 87598, the same haste aura on target 92: TARGET_UNIT_SELECTED in Legion (TC: the summoner), so it
// would land on the caster a second time and never on the player. Prevented: the three only (MoP ruling 13).
class spell_badlands_companion_buff : public SpellScript
{
    PrepareSpellScript(spell_badlands_companion_buff);

    void FilterTargets(std::list<WorldObject*>& targets)
    {
        Unit* caster = GetCaster();
        ObjectGuid ownerGUID = caster ? caster->GetOwnerGUID() : ObjectGuid::Empty;
        uint8 role = 0;
        CompanionTrio const* trio = caster ? GetTrioByEntry(caster->GetEntry(), role) : nullptr;
        targets.remove_if([ownerGUID, trio](WorldObject* object)
        {
            Unit* unit = object->ToUnit();
            if (!trio || ownerGUID.IsEmpty() || !unit || unit->GetOwnerGUID() != ownerGUID)
                return true;
            uint8 targetRole = 0;
            return GetTrioByEntry(unit->GetEntry(), targetRole) != trio;
        });
    }

    void Register() override
    {
        OnObjectAreaTargetSelect += SpellObjectAreaTargetSelectFn(spell_badlands_companion_buff::FilterTargets, EFFECT_0, TARGET_UNIT_DEST_AREA_ENTRY);
        // EffectTriggerSpell runs in both launch modes
        OnEffectLaunch += SpellEffectFn(spell_badlands_companion_buff::PreventTrigger, EFFECT_1, SPELL_EFFECT_TRIGGER_SPELL);
        OnEffectLaunchTarget += SpellEffectFn(spell_badlands_companion_buff::PreventTrigger, EFFECT_1, SPELL_EFFECT_TRIGGER_SPELL);
    }

    void PreventTrigger(SpellEffIndex effIndex)
    {
        PreventHitDefaultEffect(effIndex);
    }
};

// 87274 Olaf's Mighty Shout, 87606 Gargal's Mighty Shout (taunt, effects 0 and 1 on enemies around him): "Taunts the target to
// attack Olaf" (87283): the player's selected target when it is in reach (ours); without one the spell's own area
class spell_badlands_companion_shout : public SpellScript
{
    PrepareSpellScript(spell_badlands_companion_shout);

    void FilterTargets(std::list<WorldObject*>& targets)
    {
        Unit* caster = GetCaster();
        Unit* owner = caster ? caster->GetOwner() : nullptr;
        Player* player = owner ? owner->ToPlayer() : nullptr;
        if (!player)
            return;

        Unit* target = player->GetSelectedUnit();
        if (!target || !target->IsAlive() || !caster->IsValidAttackTarget(target) || !caster->IsWithinDistInMap(target, COMPANION_ASSIST_RANGE))
            return;

        targets.clear();
        targets.push_back(target);
    }

    void Register() override
    {
        OnObjectAreaTargetSelect += SpellObjectAreaTargetSelectFn(spell_badlands_companion_shout::FilterTargets, EFFECT_0, TARGET_UNIT_SRC_AREA_ENEMY);
        OnObjectAreaTargetSelect += SpellObjectAreaTargetSelectFn(spell_badlands_companion_shout::FilterTargets, EFFECT_1, TARGET_UNIT_SRC_AREA_ENEMY);
    }
};

// 87391 Viking Helmet, 87592 Ex-KEF: Active Aura (cast by the leader, owner area aura on the player): the helmet (wiki 27828 /
// 27834 / 27835 notes and screenshot; the Horde twin shows nothing described). The spell data also halve the player's kill XP
// (effect 1, MOD_XP_PCT -50), which no source mentions: kept at 0 (MoP questions.md 1, the default).
class spell_badlands_companion_active_aura : public AuraScript
{
    PrepareAuraScript(spell_badlands_companion_active_aura);

    void CalcXpAmount(AuraEffect const* /*aurEff*/, float& amount, bool& /*canBeRecalculated*/)
    {
        amount = 0;
    }

    void Register() override
    {
        DoEffectCalcAmount += AuraEffectCalcAmountFn(spell_badlands_companion_active_aura::CalcXpAmount, EFFECT_1, SPELL_AURA_MOD_XP_PCT);
    }
};

void AddSC_badlands_companions()
{
    RegisterSpellScript(spell_badlands_companion_summon);
    RegisterAuraScript(spell_badlands_companion_aura);
    RegisterCreatureAI(npc_badlands_companion);
    RegisterAuraScript(spell_badlands_companion_active_aura);
    RegisterSpellScript(spell_badlands_companion_charge);
    RegisterSpellScript(spell_badlands_companion_potion);
    RegisterSpellScript(spell_badlands_companion_order);
    RegisterSpellScript(spell_badlands_companion_buff);
    RegisterSpellScript(spell_badlands_companion_shout);
}
