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

// Hillsbrad Foothills: Melisara's fingers of the Stormpike hand, Sofera's Naze and the Headland.
//  - Infiltration (28603) and Deception and Trickery (28604): Lilith goes with the player as a personal companion and disguises them as
//    an SI:7 Operative, and the Stormpike Guard takes them for one of its own.
// Sourced: the spells, their summon properties and area group (7.3.5 DB2 = 5.4.8); that she comes as 28603 is accepted, that the
// disguise holds through the zone and that its vendors, Rufus and Magnus can be talked to (Wowhead comments on 28603 and 28604).
// Ours: the state that keeps her after Infiltration, the leash and the timings; nothing was sniffed.
//  - Cry of the Banshee (28538): the Banshee called by the Banshee Mirror lifts the agent and flies off with it. See npc_hillsbrad_banshee.

#include "ScriptMgr.h"
#include "ScriptedCreature.h"
#include "CombatAI.h"
#include "Player.h"
#include "SpellScript.h"
#include "SpellAuraEffects.h"
#include "TemporarySummon.h"
#include "ObjectAccessor.h"
#include "ModelIgnoreFlags.h"
#include "Vehicle.h"
#include "zone_hillsbrad_scene.h"

/*######
## Infiltration (28603) and Deception and Trickery (28604): Lilith and the SI:7 disguise
######*/

enum HeadlandLilith
{
    QUEST_INFILTRATION                  = 28603,
    QUEST_DECEPTION_AND_TRICKERY        = 28604,
    QUEST_DOMINATION                    = 28605,

    NPC_LILITH                          = 49035,

    SPELL_LILITH_SUMMON_CONTROLLER      = 91391,    // on the player: the companion and the force reaction (Stormpike Guard 730 friendly)
    SPELL_SUMMON_LILITH                 = 91393,    // Summon Properties 3081: ally, personal, no duration; the player is her owner
    SPELL_SI7_DISGUISE_PERIODIC         = 91396,    // on Lilith: every 5 s casts 91395
    SPELL_SI7_DISGUISE                  = 91395,    // aimed at her master: the transform

    EVENT_FIRST_DISGUISE                = 1
};

namespace
{
    // She is left behind by a mount, a flight or a teleport on the same map; creatures only update near players, so this is the
    // player's check
    float const LilithLeash = 100.0f;

    // How long she stays, without her quests and her spell, once she is no longer wanted
    uint32 const LilithLeaveDelay = 2 * IN_MILLISECONDS;

    // How long she waits for the player to accept Domination from the window her reward of Deception and Trickery opened (ours)
    uint32 const LilithDominationDelay = 30 * IN_MILLISECONDS;

    bool IsQuestInLog(Player const* player, uint32 questId)
    {
        QuestStatus status = player->GetQuestStatus(questId);
        return status == QUEST_STATUS_INCOMPLETE || status == QUEST_STATUS_COMPLETE;
    }

    // The states of the controller's spell_area rows: either quest in the log, or Infiltration turned in with Deception and Trickery
    // never taken (she is its giver in the field; that row only keeps her, so a relog there leaves the quest to Melisara)
    bool WantsLilith(Player const* player)
    {
        return IsQuestInLog(player, QUEST_INFILTRATION) || IsQuestInLog(player, QUEST_DECEPTION_AND_TRICKERY)
            || (player->GetQuestStatus(QUEST_INFILTRATION) == QUEST_STATUS_REWARDED
                && player->GetQuestStatus(QUEST_DECEPTION_AND_TRICKERY) == QUEST_STATUS_NONE);
    }

    // Her periodic goes first: left running it would disguise the player again during the delay. She keeps only her quest-giver
    // flag when the player is to accept Domination from her (UnSummon marks her as leaving at once, Creature::IsDespawn)
    void SendLilithAway(TempSummon* lilith, uint32 delay, bool keepQuestGiver = false)
    {
        lilith->RemoveAurasDueToSpell(SPELL_SI7_DISGUISE_PERIODIC);
        lilith->SetUInt32Value(UNIT_FIELD_NPC_FLAGS, keepQuestGiver ? UNIT_NPC_FLAG_QUESTGIVER : UNIT_NPC_FLAG_NONE);
        lilith->UnSummon(delay);
    }

    // Deception and Trickery was just handed in to her as the last of the pair: RewardQuest marked it rewarded, then took the
    // controller off (RemoveActiveQuest -> SetQuestUpdate), and the reward handler offers her next quest, Domination, from her
    // (HandleQuestgiverChooseReward -> GetNextQuest on her guid). Its Accept is refused unless she still exists with her
    // quest-giver flag (HandleQuestGiverAcceptQuest -> CanInteractWithQuestGiver -> GetNPCIfCanInteractWith, Player.cpp:3254)
    bool IsOfferingDomination(Player const* player)
    {
        return player->GetQuestStatus(QUEST_INFILTRATION) == QUEST_STATUS_REWARDED
            && player->GetQuestStatus(QUEST_DECEPTION_AND_TRICKERY) == QUEST_STATUS_REWARDED
            && player->GetQuestStatus(QUEST_DOMINATION) == QUEST_STATUS_NONE;
    }

    // The player's own Liliths: the player's summon list by entry (TempSummon::InitStats), map-wide, because a teleport on the same
    // map leaves the old one where she was. Those already on their way out (UnSummon only queues the removal) are skipped.
    std::vector<TempSummon*> GetLiliths(Player* player)
    {
        std::vector<TempSummon*> liliths;
        GuidList const summons = *player->GetSummonList(NPC_LILITH);
        for (ObjectGuid const& guid : summons)
            if (Creature* creature = ObjectAccessor::GetCreature(*player, guid))
                if (TempSummon* lilith = creature->ToTempSummon())
                    if (!lilith->IsDespawn() && lilith->GetUInt32Value(UNIT_FIELD_NPC_FLAGS))
                        liliths.push_back(lilith);
        return liliths;
    }

    // One Lilith near the player
    void SummonLilith(Player* player)
    {
        if (!player->IsInWorld() || player->IsBeingTeleported())
            return;

        bool found = false;
        for (TempSummon* lilith : GetLiliths(player))
        {
            if (!found && lilith->IsInWorld() && lilith->IsAlive() && lilith->IsWithinDist(player, LilithLeash))
                found = true;
            else
                SendLilithAway(lilith, 0);
        }

        // Summon spells do nothing for a dead caster (and the player's death unsummons her: Unit::RemoveAllControlled, Summon
        // Properties flag 0x8): the next check brings her
        if (found || !player->IsAlive() || player->isInFlight() || player->GetVehicle())
            return;

        player->CastSpell(player, SPELL_SUMMON_LILITH, true);
    }
}

// 49035 - Lilith
// The player's own (Summon Lilith 91393), and the giver and ender of Deception and Trickery and a giver of Domination wherever she
// is: summons keep their template's npcflag and quest relations. She follows and never fights. The owner is set by the summon effect
// after IsSummonedBy (SpellEffects.cpp, SUMMON_CATEGORY_ALLY), so the disguise, which is aimed at her master, can only be cast later.
struct npc_hillsbrad_lilith : public ScriptedAI
{
    explicit npc_hillsbrad_lilith(Creature* creature) : ScriptedAI(creature) { }

    void IsSummonedBy(Unit* summoner) override
    {
        Player* player = summoner->ToPlayer();
        if (!player)
            return;

        me->SetReactState(REACT_PASSIVE);
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);
        me->GetMotionMaster()->MoveFollow(player, PET_FOLLOW_DIST, me->GetFollowAngle());
        DoCast(me, SPELL_SI7_DISGUISE_PERIODIC, true);
        _events.ScheduleEvent(EVENT_FIRST_DISGUISE, 1s);
    }

    void AttackStart(Unit* /*who*/) override { }
    void MoveInLineOfSight(Unit* /*who*/) override { }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);

        while (uint32 eventId = _events.ExecuteEvent())
        {
            // Not while leaving (SendLilithAway). Afterwards her periodic does it, also when the player comes back from the dead
            if (eventId == EVENT_FIRST_DISGUISE && !me->IsDespawn())
                DoCast(me, SPELL_SI7_DISGUISE, true);
        }

        // Waiting to give Domination: gone as soon as the player has it (from her or from Melisara)
        if (me->IsDespawn() && me->GetUInt32Value(UNIT_FIELD_NPC_FLAGS) && (_checkTimer += diff) >= 1000)
        {
            _checkTimer = 0;
            Player* player = ObjectAccessor::GetPlayer(*me, me->GetOwnerGUID());
            if (!player || player->GetQuestStatus(QUEST_DOMINATION) != QUEST_STATUS_NONE)
                if (TempSummon* summon = me->ToTempSummon())
                    summon->UnSummon();
        }
    }

private:
    EventMap _events;
    uint32 _checkTimer = 0;
};

// 91391 - Lilith Summon Controller
// spell_area gives it in Hillsbrad Foothills (also its casting requirement: area group 2822 = zone 267) and takes it away when the
// player leaves the zone or the quests no longer want it. Legion re-checks spell_area on a quest status change (Player::
// SetQuestUpdate, from AddQuest, SetQuestStatus and RemoveActiveQuest, which RewardQuest calls after the quest is marked
// rewarded), but only the rows keyed on the changed quest (its quest_start or quest_end): each in-the-log row therefore names the
// other quest as quest_end with every status allowed, so both quests' changes see all the rows (see the SQL); and on every area
// change (SpellInfo::CheckLocation). That replaces MoP's quest script (quest_hillsbrad_lilith_disguise). Its dummy brings
// Lilith here; it checks every 5 s that the quests still want her and that she is there (ours, as on MoP). Its force reaction needs
// no script. When it goes, for whatever reason, everything it brought goes with it. It is never saved (spell_area spells are not:
// Aura::CanBeSaved). The disguise is (see player_hillsbrad_lilith_disguise_login).
class spell_hillsbrad_lilith_summon_controller : public AuraScript
{
    PrepareAuraScript(spell_hillsbrad_lilith_summon_controller);

    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_SUMMON_LILITH, SPELL_SI7_DISGUISE_PERIODIC, SPELL_SI7_DISGUISE });
    }

    void OnApply(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        if (Player* player = GetTarget()->ToPlayer())
            SummonLilith(player);
    }

    void OnRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        Player* player = GetTarget()->ToPlayer();
        if (!player)
            return;

        bool const offering = player->IsInWorld() && IsOfferingDomination(player);
        for (TempSummon* lilith : GetLiliths(player))
        {
            bool const present = player->IsInWorld() && lilith->IsInWorld() && lilith->IsAlive();
            SendLilithAway(lilith, present ? (offering ? LilithDominationDelay : LilithLeaveDelay) : 0, present && offering);
        }

        player->RemoveAurasDueToSpell(SPELL_SI7_DISGUISE);
        player->RemoveAurasDueToSpell(SPELL_SUMMON_LILITH);
    }

    void CalcPeriodic(AuraEffect const* /*aurEff*/, bool& isPeriodic, int32& amplitude)
    {
        isPeriodic = true;
        amplitude = 5 * IN_MILLISECONDS;
    }

    void OnPeriodic(AuraEffect const* /*aurEff*/)
    {
        Player* player = GetTarget()->ToPlayer();
        if (!player || !player->IsInWorld())
            return;

        // spell_area does this at once; this is for what passes it by
        if (!WantsLilith(player))
        {
            Remove();
            return;
        }

        SummonLilith(player);
    }

    void Register() override
    {
        OnEffectApply += AuraEffectApplyFn(spell_hillsbrad_lilith_summon_controller::OnApply, EFFECT_0, SPELL_AURA_DUMMY, AURA_EFFECT_HANDLE_REAL);
        AfterEffectRemove += AuraEffectRemoveFn(spell_hillsbrad_lilith_summon_controller::OnRemove, EFFECT_0, SPELL_AURA_DUMMY, AURA_EFFECT_HANDLE_REAL);
        DoEffectCalcPeriodic += AuraEffectCalcPeriodicFn(spell_hillsbrad_lilith_summon_controller::CalcPeriodic, EFFECT_0, SPELL_AURA_DUMMY);
        OnEffectPeriodic += AuraEffectPeriodicFn(spell_hillsbrad_lilith_summon_controller::OnPeriodic, EFFECT_0, SPELL_AURA_DUMMY);
    }
};

// The SI:7 disguise (91395, permanent) is saved at logout: the save comes before the logout takes the controller off, and Aura::
// CanBeSaved keeps auras cast by a plain TempSummon such as Lilith (it skips only guardians, pets, totems and vehicles,
// Unit::isAnySummons). Logged out after Infiltration with Deception and Trickery still to take (the controller's keeping state,
// which does not cast it again at login), or with the server going down, a player would have logged in an SI:7 Operative for
// good, with no Lilith to take it away. At login the disguise goes unless the controller is already back; with a quest in the
// log spell_area casts the controller again and Lilith disguises the player within a few seconds (ours).
class player_hillsbrad_lilith_disguise_login : public PlayerScript
{
public:
    player_hillsbrad_lilith_disguise_login() : PlayerScript("player_hillsbrad_lilith_disguise_login") { }

    void OnLogin(Player* player) override
    {
        if (player->HasAura(SPELL_LILITH_SUMMON_CONTROLLER))
            return;

        if (player->HasAura(SPELL_SI7_DISGUISE))
        {
            TC_LOG_DEBUG("scripts", "player_hillsbrad_lilith_disguise_login: %s logged in with the SI:7 disguise and no Lilith, removing it", player->GetName());
            player->RemoveAurasDueToSpell(SPELL_SI7_DISGUISE);
        }

        // Summon Lilith's dummy aura on the caster (91393 effect 1, permanent, cast by the player) is saved the same way
        player->RemoveAurasDueToSpell(SPELL_SUMMON_LILITH);
    }
};

/*######
## Cry of the Banshee (28538): the Banshee carries the agent off
######*/

enum BansheeCarry
{
    NPC_BANSHEE                         = 48752,

    SPELL_BANSHEE_MIRROR                = 90976,    // Call of the Banshee, the item's spell; it triggers 90871, which summons her
    SPELL_GAZE_OF_THE_BANSHEE           = 90903,    // on the agent: stun and pacify; the mirror's conditions refuse an agent that has it
    SPELL_CARRIED_BY_BANSHEE            = 90874,    // area script (10 yd): the agent casts the ride, 90873, on her

    DATA_CARRIED_AGENT                  = 1,

    TALK_BANSHEE_CARRY                  = 0,
    TALK_AGENT_MIRROR_HINT              = 0,

    POINT_BANSHEE_APPROACH              = 1,
    POINT_BANSHEE_AWAY                  = 2,

    EVENT_BANSHEE_NO_AGENT              = 1,
    EVENT_BANSHEE_GRAB                  = 2,
    EVENT_BANSHEE_NOT_SEATED            = 3,
    EVENT_BANSHEE_LIFT                  = 4,
    EVENT_BANSHEE_END                   = 5
};

namespace
{
    // The wiki's caption has her "taking an SI:7 Operative back to Tarren Mill": she heads there. All the rest of the path is ours.
    Position const BansheeTarrenMillPos = { -30.0f, -900.0f, 57.0f, 0.0f };

    float const BansheeApproachSpeed    = 10.0f;    // yd/s: she was summoned 10 yd behind the agent
    float const BansheeFlightSpeed      = 5.0f;     // yd/s: time for a ranged player to finish the agent off
    float const BansheeFlightDistance   = 35.0f;
    float const BansheeRises[]          = { 16.0f, 10.0f, 6.0f };

    uint32 const AgentNeverSeatedDelay  = 8 * IN_MILLISECONDS;
    uint32 const AgentDroppedDelay      = 4 * IN_MILLISECONDS;

    Position BansheeCurvePoint(Position const& a, Position const& c, Position const& b, float t)
    {
        float const u = 1.0f - t;
        return { u * u * a.GetPositionX() + 2.0f * u * t * c.GetPositionX() + t * t * b.GetPositionX(),
                 u * u * a.GetPositionY() + 2.0f * u * t * c.GetPositionY() + t * t * b.GetPositionY(),
                 u * u * a.GetPositionZ() + 2.0f * u * t * c.GetPositionZ() + t * t * b.GetPositionZ(), 0.0f };
    }
}

// 48741 - SI:7 Operative, 48742 - SI:7 Assassin
// They fight as Legion's generic AI makes them (AggressorAI: their creature_template_spell lists, Spyglass, flee for help at 15%):
// a script without that base would drop their abilities (ReactorAI/AggressorAI cast them only for creatures without a script).
// Added: the mirror's credit, Gaze of the Banshee and the hint, which MoP had in SmartAI rows, and what being carried needs.
// From the mirror's hit until it goes the agent neither fights nor evades: an evade would run a passenger home, and clear the
// gaze that makes the mirror's credit once-only. Respawning resets it all (Creature::Respawn: react state, AI Reset; the
// corpse's removal takes the auras).
struct npc_hillsbrad_si7_agent : public AggressorAI
{
    explicit npc_hillsbrad_si7_agent(Creature* creature) : AggressorAI(creature), _state(CARRY_NONE), _despawnTimer(0), _hinted(false) { }

    void Reset() override
    {
        _state = CARRY_NONE;
        _despawnTimer = 0;
        _hinted = false;
        _casterGUID.Clear();
        me->SetReactState(REACT_AGGRESSIVE);
        AggressorAI::Reset();
    }

    // "Call in a Banshee with the Banshee Mirror!" once the agent is low enough for the mirror (its TargetAuraState: 35% health),
    // to the player who brought it there (MoP: to a player on the threat list)
    void DamageTaken(Unit* attacker, uint32& damage, DamageEffectType dmgType) override
    {
        AggressorAI::DamageTaken(attacker, damage, dmgType);

        if (_hinted || _state != CARRY_NONE || !attacker || !me->HealthBelowPctDamaged(35, damage))
            return;

        Unit* owner = attacker->GetCharmerOrOwnerOrSelf();
        if (Player* player = owner ? owner->ToPlayer() : nullptr)
        {
            _hinted = true;
            TalkToPlayer(me, TALK_AGENT_MIRROR_HINT, player);
        }
    }

    void SpellHit(Unit* caster, SpellInfo const* spell) override
    {
        AggressorAI::SpellHit(caster, spell);

        if (spell->Id != SPELL_BANSHEE_MIRROR || _state != CARRY_NONE || !caster)
            return;

        // The capture counts as soon as the mirror's cast gets off (Wowhead comments on 28538); for the caster and their group,
        // as MoP's SmartAI credit did (Player::RewardPlayerAndGroupAtEvent)
        if (Player* player = caster->ToPlayer())
            player->RewardPlayerAndGroupAtEvent(NPC_BANSHEE, me);

        _state = CARRY_HELD;
        _casterGUID = caster->GetGUID();
        _despawnTimer = AgentNeverSeatedDelay;

        me->CastSpell(me, SPELL_GAZE_OF_THE_BANSHEE, true);
        me->AttackStop();
        me->SetReactState(REACT_PASSIVE);
        me->GetMotionMaster()->Clear(false);
        me->GetMotionMaster()->MoveIdle();
    }

    void EnterEvadeMode() override
    {
        if (_state == CARRY_NONE)
            AggressorAI::EnterEvadeMode();
    }

    void AttackStart(Unit* who) override
    {
        if (_state == CARRY_NONE)
            AggressorAI::AttackStart(who);
    }

    void MoveInLineOfSight(Unit* who) override
    {
        if (_state == CARRY_NONE)
            AggressorAI::MoveInLineOfSight(who);
    }

    void JustDied(Unit* killer) override
    {
        AggressorAI::JustDied(killer);

        // Killed in the air: the corpse falls (MoveFall does nothing on the ground)
        if (_state != CARRY_NONE)
            me->GetMotionMaster()->MoveFall();
    }

    void UpdateAI(uint32 diff) override
    {
        if (_state == CARRY_NONE)
        {
            AggressorAI::UpdateAI(diff);
            return;
        }

        if (!me->IsAlive())
            return;

        switch (_state)
        {
            case CARRY_HELD:
                if (me->GetVehicle())
                {
                    _state = CARRY_SEATED;
                    _despawnTimer = 0;
                    return;
                }
                GiveToBanshee();
                break;
            case CARRY_SEATED:
                // Let go of alive: she was unsummoned (her owner died, logged out or left the map). It falls, stays held and goes
                // soon after; meanwhile it can be killed. Legion's AI has no hook for leaving a vehicle: polled here. The fall is
                // ours to start: Unit::_ExitVehicle leaves a creature where it was (its MoveFall is commented out)
                if (!me->GetVehicle())
                {
                    _state = CARRY_DROPPED;
                    _despawnTimer = AgentDroppedDelay;
                    me->GetMotionMaster()->MoveFall();
                }
                break;
            default:
                break;
        }

        if (!_despawnTimer)
            return;

        // At once and in plain sight
        if (_despawnTimer <= diff)
        {
            _despawnTimer = 0;
            me->DespawnOrUnsummon();
        }
        else
            _despawnTimer -= diff;
    }

private:
    enum CarryState
    {
        CARRY_NONE,
        CARRY_HELD,
        CARRY_SEATED,
        CARRY_DROPPED
    };

    // Tells the Banshee this mirror called which agent she came for. The mirror has a 5 s cooldown, so its caster has one Banshee
    // waiting for an agent; an earlier one may still be in the air, having left alone. She is the caster's summon (Summon Properties
    // 3083, ally: owner and summoner are the player), kept in the player's summon list by entry (TempSummon::InitStats).
    void GiveToBanshee()
    {
        if (_casterGUID.IsEmpty())
            return;

        Player* player = ObjectAccessor::GetPlayer(*me, _casterGUID);
        if (!player)
        {
            _casterGUID.Clear();
            return;
        }

        GuidList const summons = *player->GetSummonList(NPC_BANSHEE);
        for (ObjectGuid const& guid : summons)
        {
            Creature* banshee = ObjectAccessor::GetCreature(*me, guid);
            if (!banshee || !banshee->IsInWorld() || !banshee->IsAlive() || !banshee->IsAIEnabled || !banshee->AI()->GetData(DATA_CARRIED_AGENT))
                continue;

            banshee->AI()->SetGUID(me->GetGUID(), DATA_CARRIED_AGENT);
            _casterGUID.Clear();
            return;
        }
    }

    CarryState _state;
    uint32 _despawnTimer;
    bool _hinted;
    ObjectGuid _casterGUID;
};

// 48752 - Banshee
// Sourced: the spells (90871 summons her behind the agent, for 30 s; 90874 and 90873 Carried by Banshee, 7.3.5 DB2 = 5.4.8), her
// lines (broadcast 48962-48965) and the event: comments on 28538 and 48752 have the agent carried off while she speaks, killable and
// lootable by ranged players on the way, and the wiki has her taking it to Tarren Mill. Ours: Vehicle 1348 (no source gives her a
// vehicle, see the SQL), the approach, when she speaks, the flight and that both then vanish. She flies a curve up and towards
// Tarren Mill, out of melee reach within a few seconds; she leaves the same way if the agent is dead or lost. The agent's death
// mid-flight drops it (npc_hillsbrad_si7_agent) and she flies on. Never in combat. Her lines are a world event seen by everyone
// near (she is not a personal summon).
struct npc_hillsbrad_banshee : public ScriptedAI
{
    explicit npc_hillsbrad_banshee(Creature* creature) : ScriptedAI(creature), _flying(false) { }

    void IsSummonedBy(Unit* /*summoner*/) override
    {
        me->SetReactState(REACT_PASSIVE);
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);
        KeepAloft(me);
        me->SetWalk(false);
        me->setActive(true);    // the flight goes on if the player runs off

        _events.ScheduleEvent(EVENT_BANSHEE_NO_AGENT, 2s);
    }

    // Not a return to her owner (CreatureAI::EnterEvadeMode makes an owned creature follow it)
    void EnterEvadeMode() override { }
    void AttackStart(Unit* /*who*/) override { }
    void MoveInLineOfSight(Unit* /*who*/) override { }

    ObjectGuid GetGUID(int32 id) override
    {
        return id == DATA_CARRIED_AGENT ? _agentGUID : ObjectGuid::Empty;
    }

    // Still waiting to be told her agent
    uint32 GetData(uint32 id) const override
    {
        return id == DATA_CARRIED_AGENT && !_flying && _agentGUID.IsEmpty() ? 1 : 0;
    }

    void SetGUID(ObjectGuid const& guid, int32 id) override
    {
        if (id != DATA_CARRIED_AGENT || _flying)
            return;

        _agentGUID = guid;
        _events.CancelEvent(EVENT_BANSHEE_NO_AGENT);

        Creature* agent = ObjectAccessor::GetCreature(*me, _agentGUID);
        if (!agent || !agent->IsAlive())
        {
            FlyOff();
            return;
        }

        // Up to the agent's shoulder, from where she is
        float const angle = agent->GetAngle(me);
        G3D::Vector3 const path[2] =
        {
            { me->GetPositionX(), me->GetPositionY(), me->GetPositionZ() },
            { agent->GetPositionX() + 2.0f * std::cos(angle), agent->GetPositionY() + 2.0f * std::sin(angle), agent->GetPositionZ() + 1.0f }
        };
        SetFlightSpeed(BansheeApproachSpeed);
        me->GetMotionMaster()->Clear();
        me->GetMotionMaster()->MoveSmoothFlyPath(POINT_BANSHEE_APPROACH, path, 2);

        _events.ScheduleEvent(EVENT_BANSHEE_GRAB, 3s);  // should the spline not report
    }

    void MovementInform(uint32 type, uint32 pointId) override
    {
        if (type != EFFECT_MOTION_TYPE)
            return;

        if (pointId == POINT_BANSHEE_APPROACH && !_flying)
        {
            _events.CancelEvent(EVENT_BANSHEE_GRAB);
            _events.ScheduleEvent(EVENT_BANSHEE_GRAB, 0ms);
        }
        else if (pointId == POINT_BANSHEE_AWAY)
        {
            _events.CancelEvent(EVENT_BANSHEE_END);
            _events.ScheduleEvent(EVENT_BANSHEE_END, 0ms);
        }
    }

    void PassengerBoarded(Unit* /*who*/, int8 /*seatId*/, bool apply) override
    {
        if (apply)
        {
            _events.CancelEvent(EVENT_BANSHEE_NOT_SEATED);
            Talk(TALK_BANSHEE_CARRY);
            _events.ScheduleEvent(EVENT_BANSHEE_LIFT, 800ms);
        }
        else if (!_flying)  // Dead or despawned before she took off (in the air the flight just goes on)
        {
            _events.CancelEvent(EVENT_BANSHEE_LIFT);
            _events.ScheduleEvent(EVENT_BANSHEE_LIFT, 0ms);
        }
    }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_BANSHEE_NO_AGENT:
                case EVENT_BANSHEE_NOT_SEATED:
                case EVENT_BANSHEE_LIFT:
                    FlyOff();
                    break;
                case EVENT_BANSHEE_GRAB:
                {
                    Creature* agent = ObjectAccessor::GetCreature(*me, _agentGUID);
                    if (!agent || !agent->IsAlive())
                    {
                        FlyOff();
                        break;
                    }

                    me->CastSpell(me, SPELL_CARRIED_BY_BANSHEE, true);
                    // The boarding is a VehicleJoinEvent on the agent's next update in Legion: give it time
                    _events.ScheduleEvent(EVENT_BANSHEE_NOT_SEATED, 1500ms);
                    break;
                }
                case EVENT_BANSHEE_END:
                    if (Creature* agent = ObjectAccessor::GetCreature(*me, _agentGUID))
                        if (agent->GetVehicleBase() == me)
                            agent->DespawnOrUnsummon();
                    me->DespawnOrUnsummon();
                    return;
                default:
                    break;
            }
        }
    }

private:
    void SetFlightSpeed(float speed)
    {
        me->SetSpeed(MOVE_RUN, speed / baseMoveSpeed[MOVE_RUN]);
        me->SetSpeed(MOVE_FLIGHT, speed / baseMoveSpeed[MOVE_FLIGHT]);
    }

    bool LineIsClear(Position const& from, Position const& to) const
    {
        return me->GetMap()->isInLineOfSight(from.GetPositionX(), from.GetPositionY(), from.GetPositionZ(),
            to.GetPositionX(), to.GetPositionY(), to.GetPositionZ(), me->GetPhases(), VMAP::ModelIgnoreFlags::Nothing);
    }

    // The curve from here over the control point to the end clears the terrain, the buildings and the trees (they are in the vmaps)
    bool CurveIsClear(Position const& here, Position const& control, Position const& end) const
    {
        Position from = here;
        for (uint32 i = 1; i <= 8; ++i)
        {
            float const t = float(i) / 8.0f;
            Position const to = BansheeCurvePoint(here, control, end, t);
            if (!LineIsClear(from, to))
                return false;

            // Near the start she may still be low over the ground she took the agent from
            float const ground = me->GetMap()->GetHeight(me->GetPhases(), to.GetPositionX(), to.GetPositionY(), to.GetPositionZ() + 40.0f, true, 120.0f);
            if (ground > INVALID_HEIGHT && to.GetPositionZ() < ground + (t < 0.5f ? 2.0f : 6.0f))
                return false;

            from = to;
        }
        return true;
    }

    // Spawns are spread over the hill, so the path is relative and checked here: towards Tarren Mill if that is clear, else the
    // nearest clear heading, higher if that helps; else straight up.
    void FlyOff()
    {
        if (_flying)
            return;

        _flying = true;
        _events.CancelEvent(EVENT_BANSHEE_NO_AGENT);
        _events.CancelEvent(EVENT_BANSHEE_GRAB);
        _events.CancelEvent(EVENT_BANSHEE_NOT_SEATED);
        _events.CancelEvent(EVENT_BANSHEE_LIFT);

        Position const here = me->GetPosition();

        float rise = 0.0f;
        for (float candidate : BansheeRises)
        {
            if (LineIsClear(here, { here.GetPositionX(), here.GetPositionY(), here.GetPositionZ() + candidate, 0.0f }))
            {
                rise = candidate;
                break;
            }
        }

        Position const control = { here.GetPositionX(), here.GetPositionY(), here.GetPositionZ() + rise, 0.0f };
        Position end = control;
        bool found = false;

        float const heading = me->GetAngle(BansheeTarrenMillPos.GetPositionX(), BansheeTarrenMillPos.GetPositionY());
        float const offsets[] = { 0.0f, 0.79f, -0.79f, 1.57f, -1.57f, 2.36f, -2.36f, 3.14f };
        for (float offset : offsets)
        {
            float const x = here.GetPositionX() + BansheeFlightDistance * std::cos(heading + offset);
            float const y = here.GetPositionY() + BansheeFlightDistance * std::sin(heading + offset);
            for (float extra : { 6.0f, 12.0f, 18.0f, 24.0f })
            {
                Position const candidate = { x, y, control.GetPositionZ() + extra, 0.0f };
                if (CurveIsClear(here, control, candidate))
                {
                    end = candidate;
                    found = true;
                    break;
                }
            }

            if (found)
                break;
        }

        // Evenly spaced points: a smooth spline's speed jumps at uneven ones
        Position last = here;
        float length = 0.0f;
        std::vector<Position> dense;
        dense.push_back(here);
        for (uint32 i = 1; i <= 64; ++i)
        {
            dense.push_back(BansheeCurvePoint(here, control, end, float(i) / 64.0f));
            length += last.GetExactDist(dense.back());
            last = dense.back();
        }

        if (length < 1.0f)  // Under a roof with nowhere to go
        {
            _events.ScheduleEvent(EVENT_BANSHEE_END, 2s);
            return;
        }

        size_t const count = std::max<size_t>(2, size_t(std::lround(length / 3.0f)));
        float const spacing = length / count;
        std::vector<G3D::Vector3> path;
        path.emplace_back(here.GetPositionX(), here.GetPositionY(), here.GetPositionZ());
        float walked = 0.0f;
        float next = spacing;
        for (size_t i = 0; i + 1 < dense.size(); ++i)
        {
            float const segment = dense[i].GetExactDist(dense[i + 1]);
            while (segment > 0.0f && walked + segment >= next && path.size() < count)
            {
                float const f = (next - walked) / segment;
                path.emplace_back(dense[i].GetPositionX() + (dense[i + 1].GetPositionX() - dense[i].GetPositionX()) * f,
                    dense[i].GetPositionY() + (dense[i + 1].GetPositionY() - dense[i].GetPositionY()) * f,
                    dense[i].GetPositionZ() + (dense[i + 1].GetPositionZ() - dense[i].GetPositionZ()) * f);
                next += spacing;
            }
            walked += segment;
        }
        path.emplace_back(end.GetPositionX(), end.GetPositionY(), end.GetPositionZ());

        SetFlightSpeed(BansheeFlightSpeed);
        me->GetMotionMaster()->Clear();
        me->GetMotionMaster()->MoveSmoothFlyPath(POINT_BANSHEE_AWAY, path.data(), path.size());

        // Should the spline not report; well inside her 30 s
        _events.ScheduleEvent(EVENT_BANSHEE_END, Milliseconds(uint32(length / BansheeFlightSpeed * IN_MILLISECONDS) + 2 * IN_MILLISECONDS));
    }

    EventMap _events;
    ObjectGuid _agentGUID;
    bool _flying;
};

// 90874 - Carried by Banshee
// Its area would take any unit in 10 yd: she takes the agent she came for, and two Banshees side by side don't swap. The script
// effect's value is the ride, which the agent casts on her.
class spell_hillsbrad_carried_by_banshee : public SpellScript
{
    PrepareSpellScript(spell_hillsbrad_carried_by_banshee);

    void FilterTargets(std::list<WorldObject*>& targets)
    {
        Creature* caster = GetCaster() ? GetCaster()->ToCreature() : nullptr;
        ObjectGuid const agent = caster && caster->IsAIEnabled ? caster->AI()->GetGUID(DATA_CARRIED_AGENT) : ObjectGuid::Empty;
        targets.remove_if([agent](WorldObject* target) { return target->GetGUID() != agent; });
    }

    void HandleScript(SpellEffIndex /*effIndex*/)
    {
        if (Unit* agent = GetHitUnit())
            agent->CastSpell(GetCaster(), uint32(GetEffectValue()), true);
    }

    void Register() override
    {
        OnObjectAreaTargetSelect += SpellObjectAreaTargetSelectFn(spell_hillsbrad_carried_by_banshee::FilterTargets, EFFECT_0, TARGET_UNIT_SRC_AREA_ENTRY);
        OnEffectHitTarget += SpellEffectFn(spell_hillsbrad_carried_by_banshee::HandleScript, EFFECT_0, SPELL_EFFECT_SCRIPT_EFFECT);
    }
};

void AddSC_hillsbrad_headland()
{
    RegisterCreatureAI(npc_hillsbrad_lilith);
    RegisterAuraScript(spell_hillsbrad_lilith_summon_controller);
    new player_hillsbrad_lilith_disguise_login();
    RegisterCreatureAI(npc_hillsbrad_si7_agent);
    RegisterCreatureAI(npc_hillsbrad_banshee);
    RegisterSpellScript(spell_hillsbrad_carried_by_banshee);
}
