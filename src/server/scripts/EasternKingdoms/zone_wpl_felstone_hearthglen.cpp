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

// Western Plaguelands: the Bulwark, Felstone Field, Northridge, Hearthglen and Chillwind quests.

#include "ScriptMgr.h"
#include "ScriptedCreature.h"
#include "ScriptedGossip.h"
#include "Player.h"
#include "SpellScript.h"
#include "SpellAuras.h"
#include "SpellAuraEffects.h"
#include "TemporarySummon.h"
#include "DB2Stores.h"
#include "wpl_valkyr.h"

/*######
## The Writhing Haunt: Combat Training (27174)
######*/

enum CombatTrainingAlliance
{
    QUEST_COMBAT_TRAINING_ALLIANCE              = 27174,

    NPC_GORY                                    = 45212,
    NPC_PROVINCIAL_MINUTEMAN_1                  = 45231,
    NPC_PROVINCIAL_MINUTEMAN_2                  = 45232,
    NPC_PROVINCIAL_MINUTEMAN_3                  = 45233,
    NPC_PROVINCIAL_MINUTEMAN_4                  = 45234,

    SUMMON_PROPERTIES_MINUTEMAN_PET             = 3039,     // 84452 Summon Provincial Minuteman 1 (Pet): pet category, no slot
    SUMMON_PROPERTIES_MINUTEMAN                 = 2341,     // 84456-84458: ally guardian (flag 0x200), no slot

    SPELL_GORY_CLEAVE                           = 40504,
    SPELL_GORY_SCOURGE_HOOK                     = 50335,

    GOSSIP_MENU_GORY                            = 11953,
    GOSSIP_OPTION_GORY_CHALLENGE                = 0,

    TALK_GORY_CHALLENGED                        = 1,    // Legion's group 1, BroadcastText 45366 "You want to fight?  Alright, Gory fight."
    TALK_GORY_GIVES_UP                          = 4,    // Legion's group 4, BroadcastText 45367 "Gory give up!  You farmers fight more good!"

    FACTION_GORY_FIGHTING                       = 974,  // his Legion template faction before (hostile, as the Opengut Behemoth's)

    EVENT_GORY_CLEAVE                           = 1,
    EVENT_GORY_SCOURGE_HOOK                     = 2,
    EVENT_MINUTEMAN_ASSIST                      = 1
};

static uint32 const ProvincialMinutemen[4] =
{
    NPC_PROVINCIAL_MINUTEMAN_1, NPC_PROVINCIAL_MINUTEMAN_2, NPC_PROVINCIAL_MINUTEMAN_3, NPC_PROVINCIAL_MINUTEMAN_4
};

static Creature* FindMinutemanOf(Player* player, uint32 entry)
{
    std::list<Creature*> minions;
    player->GetAllMinionsByEntry(minions, entry);
    for (Creature* minion : minions)
        if (minion->IsInWorld() && minion->IsAlive() && !minion->IsDespawn())
            return minion;
    return nullptr;
}

// 84460 - Combat Training
// Given by spell_area at the Writhing Haunt (area 202) while Combat Training is in the log: Thurman's four settlers stay with the
// player, the first as a pet with a pet bar ("Accepting the quest makes four Provincial Minutemen (farmers) appear. You control them
// with a basic pet interface", warcraft.wiki.gg), the others as guardians, as 84452 and 84456-84458 summon them (7.3.5 DB2). They are
// summoned directly with those SummonProperties and no spell (Legion: a spell-created summon would take the spell's area rules, and
// summon slots don't evict), every 5 s one missing or left behind (ours, as MoP): a living one is brought back, so a second pet of
// the same entry is never summoned (Unit::SetMinion would not make it the pet). Leaving the area or the quest sends them away.
class spell_wpl_combat_training_minutemen : public AuraScript
{
    PrepareAuraScript(spell_wpl_combat_training_minutemen);

    void CalcPeriodic(AuraEffect const* /*aurEff*/, bool& isPeriodic, int32& amplitude)
    {
        isPeriodic = true;
        amplitude = 5 * IN_MILLISECONDS;
    }

    void OnApply(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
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
        for (uint32 entry : ProvincialMinutemen)
            GetTarget()->RemoveAllMinionsByFilter(entry);
    }

    // As with the val'kyr, the pet minuteman is called on apply even if a hunter or warlock has his own pet out (Unit::SetMinion
    // dismisses it), and on the later checks only while he has none
    static void Check(Player* player, bool force)
    {
        if (!player->IsAlive() || player->isInFlight() || player->GetVehicle())
            return;

        for (uint32 entry : ProvincialMinutemen)
        {
            Creature* found = FindMinutemanOf(player, entry);
            if (found && found->IsWithinDistInMap(player, 60.0f))
                continue;

            float angle = float(M_PI) * (0.6f + 0.27f * float(entry - NPC_PROVINCIAL_MINUTEMAN_1));
            Position pos = player->GetNearPosition(2.0f, angle);
            if (found)
            {
                found->NearTeleportTo(pos.GetPositionX(), pos.GetPositionY(), pos.GetPositionZ(), player->GetOrientation());
                continue;
            }

            bool pet = entry == NPC_PROVINCIAL_MINUTEMAN_1;
            if (pet && !force && player->GetPetGUID())
                continue;

            SummonPropertiesEntry const* properties = sSummonPropertiesStore.LookupEntry(pet ? SUMMON_PROPERTIES_MINUTEMAN_PET
                : SUMMON_PROPERTIES_MINUTEMAN);
            if (!properties)
                continue;

            pos.SetOrientation(player->GetOrientation());
            player->GetMap()->SummonCreature(entry, pos, properties, 0, player, ObjectGuid::Empty, 0);
        }
    }

    void Register() override
    {
        DoEffectCalcPeriodic += AuraEffectCalcPeriodicFn(spell_wpl_combat_training_minutemen::CalcPeriodic, EFFECT_0, SPELL_AURA_DUMMY);
        OnEffectPeriodic += AuraEffectPeriodicFn(spell_wpl_combat_training_minutemen::OnPeriodic, EFFECT_0, SPELL_AURA_DUMMY);
        OnEffectApply += AuraEffectApplyFn(spell_wpl_combat_training_minutemen::OnApply, EFFECT_0, SPELL_AURA_DUMMY, AURA_EFFECT_HANDLE_REAL);
        AfterEffectRemove += AuraEffectRemoveFn(spell_wpl_combat_training_minutemen::OnRemove, EFFECT_0, SPELL_AURA_DUMMY, AURA_EFFECT_HANDLE_REAL);
    }
};

// 45231-45234 - Provincial Minuteman (Combat Training at the Writhing Haunt)
// Follows the player and joins whatever he fights ("Leave them on defensive and they'll attack whatever you attack", Wowhead). The
// guardians (2-4) would start aggressive (Guardian::InitStats) and pull every pack they walk past: kept defensive like the pet's
// bar default. A Legion guardian gets no follow movement of its own until its first evade, so each follows from its summon on.
struct npc_wpl_provincial_minuteman : public ScriptedAI
{
    npc_wpl_provincial_minuteman(Creature* creature) : ScriptedAI(creature) { }

    void IsSummonedBy(Unit* summoner) override
    {
        if (!me->HasUnitTypeMask(UNIT_MASK_CONTROLABLE_GUARDIAN))
            me->SetReactState(REACT_DEFENSIVE);
        float angle = float(M_PI) * (0.6f + 0.27f * float(me->GetEntry() - NPC_PROVINCIAL_MINUTEMAN_1));
        me->GetMotionMaster()->MoveFollow(summoner, PET_FOLLOW_DIST + 1.0f, angle);
        _events.ScheduleEvent(EVENT_MINUTEMAN_ASSIST, 1000);
    }

    void Reset() override
    {
        _events.Reset();
        _events.ScheduleEvent(EVENT_MINUTEMAN_ASSIST, 1000);
    }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);

        if (_events.ExecuteEvent() == EVENT_MINUTEMAN_ASSIST)
        {
            if (!me->getVictim() && !me->HasReactState(REACT_PASSIVE))
                if (Unit* owner = me->GetCharmerOrOwner())
                    if (owner->isInCombat())
                        if (Unit* victim = WplValkyr::SelectOwnerTarget(me, owner))
                            AttackStart(victim);
            _events.ScheduleEvent(EVENT_MINUTEMAN_ASSIST, 1000);
        }

        if (!UpdateVictim())
            return;

        DoMeleeAttackIfReady();
    }

private:
    EventMap _events;
};

// 45212 - Gory
// A friendly abomination who wants to be a farmer ("Gory always wanted to be a farmer."). A player with Combat Training in progress
// challenges him from his menu; he fights that player and the settlers, and near the end gives up instead of dying ("When defeated,
// he gives up and tells the farmers they fight well", warcraft.wiki.gg; Wowhead: "I got him on 1 health and he gave up"), which
// credits every player fighting him with the quest in progress. Then he "will turn friendly, say 'Gory give up! You farmers fight
// more good!', then run ... and then despawn" (Wowhead npc 45212, 2011): he runs off 15 yd and is gone after 5 s, back after his
// respawn time (the distance and the time are ours). A fight that ends otherwise leaves him friendly at once (Respawn keeps a faction
// set by a script, so Reset restores it).
struct npc_wpl_gory : public ScriptedAI
{
    npc_wpl_gory(Creature* creature) : ScriptedAI(creature) { }

    void Reset() override
    {
        _events.Reset();
        _fighting = false;
        _givingUp = false;
        me->RestoreFaction();
        me->SetReactState(REACT_AGGRESSIVE);
        me->SetFlag64(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_GOSSIP);
    }

    void sGossipSelect(Player* player, uint32 menuId, uint32 gossipListId) override
    {
        if (menuId != GOSSIP_MENU_GORY || gossipListId != GOSSIP_OPTION_GORY_CHALLENGE)
            return;

        player->PlayerTalkClass->SendCloseGossip();
        // sGossipSelect runs before the menu's conditions are checked: check the quest here too
        if (_fighting || me->isInCombat() || player->GetQuestStatus(QUEST_COMBAT_TRAINING_ALLIANCE) != QUEST_STATUS_INCOMPLETE)
            return;

        _fighting = true;
        _challengerGUID = player->GetGUID();
        Talk(TALK_GORY_CHALLENGED);
        me->RemoveFlag64(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_GOSSIP);
        me->setFaction(FACTION_GORY_FIGHTING);
        me->SetReactState(REACT_AGGRESSIVE);
        AttackStart(player);
    }

    void EnterCombat(Unit* /*who*/) override
    {
        _events.ScheduleEvent(EVENT_GORY_CLEAVE, urand(5000, 8000));
        _events.ScheduleEvent(EVENT_GORY_SCOURGE_HOOK, 3000);
    }

    void DamageTaken(Unit* /*attacker*/, uint32& damage, DamageEffectType /*dmgType*/) override
    {
        if (!_fighting || _givingUp)
        {
            damage = 0;
            return;
        }

        if (me->GetHealth() <= damage || (me->GetHealth() - damage) * 10 < me->GetMaxHealth())
        {
            if (me->GetHealth() <= damage)
                damage = uint32(me->GetHealth() - 1);
            _givingUp = true;
        }
    }

    void UpdateAI(uint32 diff) override
    {
        if (_givingUp && _fighting)
        {
            GiveUp();
            return;
        }

        if (!UpdateVictim())
            return;

        _events.Update(diff);

        if (me->HasUnitState(UNIT_STATE_CASTING))
            return;

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_GORY_CLEAVE:
                    DoCastVictim(SPELL_GORY_CLEAVE);
                    _events.ScheduleEvent(EVENT_GORY_CLEAVE, urand(12000, 15000));
                    break;
                case EVENT_GORY_SCOURGE_HOOK:
                    if (Unit* victim = me->getVictim())
                        if (me->GetDistance(victim) > 8.0f && me->GetDistance(victim) < 40.0f)
                        {
                            DoCast(victim, SPELL_GORY_SCOURGE_HOOK);
                            _events.ScheduleEvent(EVENT_GORY_SCOURGE_HOOK, urand(10000, 12000));
                            break;
                        }
                    _events.ScheduleEvent(EVENT_GORY_SCOURGE_HOOK, 1000);
                    break;
                default:
                    break;
            }
        }

        DoMeleeAttackIfReady();
    }

private:
    // The challenger and every player within 40 yd on his threat list (at any threat: a player whose minutemen do the fighting, or
    // who only heals them, sits there at 0) gets the credit if the quest is in progress
    void GiveUp()
    {
        _fighting = false;
        Talk(TALK_GORY_GIVES_UP);

        GuidSet credited;
        if (Player* challenger = ObjectAccessor::GetPlayer(*me, _challengerGUID))
            credited.insert(challenger->GetGUID());

        for (HostileReference* ref : me->getThreatManager().getThreatList())
            if (Unit* unit = ObjectAccessor::GetUnit(*me, ref->getUnitGuid()))
                if (Player* player = unit->GetCharmerOrOwnerPlayerOrPlayerItself())
                    credited.insert(player->GetGUID());

        for (ObjectGuid const& guid : credited)
            if (Player* player = ObjectAccessor::GetPlayer(*me, guid))
                if (player->IsWithinDistInMap(me, 40.0f) && player->GetQuestStatus(QUEST_COMBAT_TRAINING_ALLIANCE) == QUEST_STATUS_INCOMPLETE)
                    player->KilledMonsterCredit(NPC_GORY, me->GetGUID());
        _challengerGUID.Clear();

        me->RestoreFaction();
        me->CombatStop(true);
        me->DeleteThreatList();
        me->SetReactState(REACT_PASSIVE);
        me->RemoveFlag64(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_GOSSIP);

        Position pos = me->GetPosition();
        me->MovePosition(pos, 15.0f, frand(0.0f, 2.0f * float(M_PI)));
        me->SetWalk(false);
        me->GetMotionMaster()->Clear();
        me->GetMotionMaster()->MovePoint(0, pos);
        me->DespawnOrUnsummon(5 * IN_MILLISECONDS);
    }

    EventMap _events;
    bool _fighting = false;
    bool _givingUp = false;
    ObjectGuid _challengerGUID;
};

void AddSC_wpl_felstone_hearthglen()
{
    // Felstone Field: the val'kyr, her troopers and Call to Arms (shared with the second battle of Andorhal, see wpl_valkyr.h)
    WplValkyr::RegisterWplValkyrScripts();

    // The Writhing Haunt: Combat Training (27174)
    RegisterAuraScript(spell_wpl_combat_training_minutemen);
    RegisterCreatureAI(npc_wpl_provincial_minuteman);
    RegisterCreatureAI(npc_wpl_gory);
}
