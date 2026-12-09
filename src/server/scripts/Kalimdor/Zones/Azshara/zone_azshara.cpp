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

/* ScriptData
SDName: Azshara
SD%Complete: 0
SDComment: Quest support:
SDCategory: Azshara
EndScriptData */

/* ContentData
EndContentData */

#include "ScriptMgr.h"
#include "ScriptedCreature.h"
#include "ScriptedGossip.h"

// --- S-A1e: 14129 Runaway Shredder!, 14134, 14135, 14146 Defend the Gates!, 14155 Arborcide ---

#include "CombatAI.h"
#include "Player.h"
#include "SmartAI.h"
#include "SpellScript.h"
#include "Vehicle.h"

namespace AzsharaRearGate
{
enum ShredderKit
{
    NPC_RUNAWAY_SHREDDER        = 35111,
    NPC_REPROGRAMMED_SHREDDER   = 35129,
    NPC_BACKUP_SHREDDER         = 35196,

    SPELL_REPROGRAMMING         = 66778, // spellclick of a beaten runaway / a Backup Shredder: 2 s, summons 35129, dummy on 10 yd
    SPELL_PILOT_A_SHREDDER      = 66787, // control vehicle aura, seat 0 of vehicle 460 (CAN_CONTROL)

    FACTION_SHREDDER_BEATEN     = 35,
    TEXT_RUNAWAY_GIVES_UP       = 0,     // "Syntax Error Line 14, Sequence: Flee for Life. Entering passive mode. *Click!*" (35339)

    RUNAWAY_BEATEN_DESPAWN_MS   = 60000,
    SHREDDER_BOARD_DELAY_MS     = 200,
    SHREDDER_UNBOARDED_MS       = 5000,
    SHREDDER_EMPTY_DESPAWN_MS   = 1000,

    DATA_RUNAWAY_CLICKER        = 1,     // GetGUID id: the player whose click on a beaten runaway started a Reprogramming
    REPROGRAMMING_RADIUS        = 10,    // 66778 effect 1, radius index 13

    EVENT_SHREDDER_BOARD        = 1,
    EVENT_SHREDDER_UNBOARDED    = 2,
    EVENT_SHREDDER_QUEST_POLL   = 3,

    QUEST_RUNAWAY_SHREDDER      = 14129,
    QUEST_THE_CAPTAINS_LOGS     = 14134,
    QUEST_UP_A_TREE             = 14135,
    QUEST_DEFEND_THE_GATES      = 14146,
    QUEST_ARBORCIDE             = 14155,

    TEXT_SHREDDER_BLADES        = 0,     // "Shredder Blades Activated." (35398), on taking Up a Tree
    TEXT_SHREDDER_GRENADES      = 1,     // "Grenade Launcher Armed." (35416), on taking Defend the Gates!
    TEXT_SHREDDER_RESERVES      = 2,     // "Emergency Power Reserves Online." (35443), on taking Arborcide

    SHREDDER_QUEST_POLL_MS      = 500,
};

// The quests the Reprogrammed Shredder's buttons follow (conditions of source type 21 on 35129), and the line each says when
// it is taken in the seat (-1: none)
static uint32 const ShredderQuests[5] = { QUEST_RUNAWAY_SHREDDER, QUEST_THE_CAPTAINS_LOGS, QUEST_UP_A_TREE, QUEST_DEFEND_THE_GATES, QUEST_ARBORCIDE };
static int8 const ShredderQuestTexts[5] = { -1, -1, TEXT_SHREDDER_BLADES, TEXT_SHREDDER_GRENADES, TEXT_SHREDDER_RESERVES };

// A beaten Runaway Shredder or a Backup Shredder at the gate: what Reprogramming may take.
static bool IsReprogrammable(Unit const* unit)
{
    Creature const* creature = unit ? unit->ToCreature() : nullptr;
    if (!creature || !creature->IsAlive() || !creature->IsInWorld())
        return false;

    if (creature->GetEntry() == NPC_BACKUP_SHREDDER)
        return true;

    return creature->GetEntry() == NPC_RUNAWAY_SHREDDER && creature->HasFlag(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_SPELLCLICK);
}

// The player who claimed this beaten runaway by clicking it and is still casting Reprogramming (empty for a Backup Shredder,
// which has no script, and once the claimer's cast is over or was interrupted)
static ObjectGuid GetRunawayClicker(Unit* unit)
{
    Creature* creature = unit ? unit->ToCreature() : nullptr;
    if (!creature || creature->GetEntry() != NPC_RUNAWAY_SHREDDER || !creature->IsAIEnabled)
        return ObjectGuid::Empty;

    ObjectGuid clicker = creature->AI()->GetGUID(DATA_RUNAWAY_CLICKER);
    if (clicker.IsEmpty())
        return clicker;

    Player* player = ObjectAccessor::GetPlayer(*creature, clicker);
    if (!player || !player->FindCurrentSpellBySpellId(SPELL_REPROGRAMMING))
        return ObjectGuid::Empty;

    return clicker;
}

// 35111 Runaway Shredder. Quest text of 14129: "hop inside once it's been significantly damaged". Beaten to its last point of
// health it gives up: it turns friendly, says its "Syntax Error" line, stops fighting and shows the gear; a click
// (Reprogramming) gives the player his own Reprogrammed Shredder and the runaway vanishes. Left alone it goes after a minute.
// Legion before: at 10 % its SmartAI made it friendly and gave the kill credit to whoever hit it last, without any boarding.
// Derived from SmartAI so the template's row 0 (Saw Blade on aggro) keeps running.
struct npc_azshara_runaway_shredder : public SmartAI
{
    explicit npc_azshara_runaway_shredder(Creature* creature) : SmartAI(creature) { }

    void InitializeAI() override
    {
        SmartAI::InitializeAI();
        Restore();
    }

    void JustRespawned() override
    {
        Restore();
        SmartAI::JustRespawned();
    }

    void DamageTaken(Unit* attacker, uint32& damage, DamageEffectType dmgType) override
    {
        SmartAI::DamageTaken(attacker, damage, dmgType);

        if (_beaten)
        {
            damage = 0;
            return;
        }

        if (damage < me->GetHealth())
            return;

        // stays at its last point of health; the rest of the surrender happens on the next update, outside the damage code
        damage = me->GetHealth() > 1 ? uint32(me->GetHealth() - 1) : 0;
        _beaten = true;
        _surrenderPending = true;
    }

    // Unit::HandleSpellClick calls this after it has started the clicker's Reprogramming cast (2 s), so the cast's target
    // filter, which runs when the cast ends, knows whose click this runaway is. It is called even when that cast failed
    // (a second player clicking a runaway the first one is reprogramming): the claim is taken only by a clicker who is now
    // casting Reprogramming, and only from nobody, from himself, or from a claimer who is no longer casting it (an
    // interrupted or finished cast leaves no claim behind).
    void OnSpellClick(Unit* clicker) override
    {
        SmartAI::OnSpellClick(clicker);
        if (!_beaten || !clicker || !clicker->IsPlayer() || !clicker->FindCurrentSpellBySpellId(SPELL_REPROGRAMMING))
            return;

        if (!_clickerGUID.IsEmpty() && _clickerGUID != clicker->GetGUID())
        {
            Player* claimer = ObjectAccessor::GetPlayer(*me, _clickerGUID);
            if (claimer && claimer->FindCurrentSpellBySpellId(SPELL_REPROGRAMMING))
                return;
        }

        _clickerGUID = clicker->GetGUID();
    }

    ObjectGuid GetGUID(int32 id) override
    {
        if (id == DATA_RUNAWAY_CLICKER)
            return _clickerGUID;

        return SmartAI::GetGUID(id);
    }

    void UpdateAI(uint32 diff) override
    {
        if (_surrenderPending)
        {
            _surrenderPending = false;
            Surrender();
            return;
        }

        if (_beaten)
            return;

        SmartAI::UpdateAI(diff);
    }

private:
    void Surrender()
    {
        me->setFaction(FACTION_SHREDDER_BEATEN);
        me->SetReactState(REACT_PASSIVE);
        me->AttackStop();
        me->CombatStop(true);
        me->DeleteThreatList();
        me->GetMotionMaster()->Clear();
        me->GetMotionMaster()->MoveIdle();
        me->StopMoving();
        // out of combat a creature regains a third of its health every 2 s; a beaten one stays beaten
        me->setRegeneratingHealth(false);
        me->SetFlag(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_SPELLCLICK);
        Talk(TEXT_RUNAWAY_GIVES_UP);
        me->DespawnOrUnsummon(RUNAWAY_BEATEN_DESPAWN_MS);
    }

    // Runtime flags and faction outlive a despawn and respawn of the spawn
    void Restore()
    {
        _beaten = false;
        _surrenderPending = false;
        _clickerGUID.Clear();
        me->RemoveFlag(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_SPELLCLICK);
        me->setRegeneratingHealth(true);
        me->SetReactState(REACT_AGGRESSIVE);
        if (me->getFaction() != me->GetCreatureTemplate()->faction)
            me->RestoreFaction();
    }

    ObjectGuid _clickerGUID;
    bool _beaten = false;
    bool _surrenderPending = false;
};

// 35129 Reprogrammed Shredder, summoned 2 yd in front of the player by Reprogramming (SummonProperties 1162: a plain summon,
// not the player's minion, so the core does not take it away when he leaves the seat). The player is seated in it at once,
// "Runaway Shredder Captured" is credited on boarding, and an empty shredder goes a second after its pilot leaves (Leave,
// death, logout) or 5 s after it appeared if nobody got in. Nobody else can climb into it (no spellclick).
// Legion before: anyone could click into any Reprogrammed Shredder, and every one despawned 45 s after it appeared, rider
// or not. Sourced: DB2 66778 / 66787, both TDBs (faction 35, npcflag 0, no spellclick row). Ours: the 0.2 / 5 / 1 s timers.
struct npc_azshara_reprogrammed_shredder : public VehicleAI
{
    explicit npc_azshara_reprogrammed_shredder(Creature* creature) : VehicleAI(creature) { }

    void IsSummonedBy(Unit* summoner) override
    {
        Player* player = summoner ? summoner->ToPlayer() : nullptr;
        if (!player)
        {
            me->DespawnOrUnsummon();
            return;
        }

        _pilotGUID = player->GetGUID();
        me->SetReactState(REACT_PASSIVE);
        _events.ScheduleEvent(EVENT_SHREDDER_BOARD, SHREDDER_BOARD_DELAY_MS);
        _events.ScheduleEvent(EVENT_SHREDDER_UNBOARDED, SHREDDER_UNBOARDED_MS);
    }

    void PassengerBoarded(Unit* passenger, int8 seatId, bool apply) override
    {
        Player* player = passenger ? passenger->ToPlayer() : nullptr;
        if (!player || player->GetGUID() != _pilotGUID || seatId != 0)
            return;

        if (apply)
        {
            _seated = true;
            player->KilledMonsterCredit(NPC_RUNAWAY_SHREDDER);
            ReadQuests(player, _questStatus);
            _events.ScheduleEvent(EVENT_SHREDDER_QUEST_POLL, SHREDDER_QUEST_POLL_MS);
            return;
        }

        // Called from inside Vehicle::RemovePassenger, which has just given the free seat the gear again
        _seated = false;
        me->RemoveFlag(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_SPELLCLICK);
        me->DespawnOrUnsummon(SHREDDER_EMPTY_DESPAWN_MS);
    }

    void UpdateAI(uint32 diff) override
    {
        VehicleAI::UpdateAI(diff);
        _events.Update(diff);

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_SHREDDER_BOARD:
                {
                    Player* player = ObjectAccessor::GetPlayer(*me, _pilotGUID);
                    if (!player || !player->IsAlive() || player->GetVehicle() || !player->IsWithinDistInMap(me, 20.0f))
                    {
                        me->DespawnOrUnsummon();
                        return;
                    }

                    // the ride aura is refused to a mounted or shapeshifted player
                    player->RemoveAurasByType(SPELL_AURA_MOUNTED);
                    player->RemoveAurasByType(SPELL_AURA_MOD_SHAPESHIFT);
                    player->CastSpell(me, SPELL_PILOT_A_SHREDDER, true);
                    break;
                }
                case EVENT_SHREDDER_UNBOARDED:
                    if (!_seated && !me->GetVehicleKit()->GetPassenger(0))
                        me->DespawnOrUnsummon();
                    break;
                case EVENT_SHREDDER_QUEST_POLL:
                    if (!_seated)
                        break;
                    PollQuests();
                    _events.ScheduleEvent(EVENT_SHREDDER_QUEST_POLL, SHREDDER_QUEST_POLL_MS);
                    break;
                default:
                    break;
            }
        }
    }

private:
    static void ReadQuests(Player* player, QuestStatus (&status)[5])
    {
        for (uint8 i = 0; i < 5; ++i)
            status[i] = player->GetQuestStatus(ShredderQuests[i]);
    }

    // The bar is built from the source-21 conditions only when it is sent, which the core does on boarding: a pilot who
    // took Up a Tree in the seat had no Buzzsaw until he got out and reprogrammed another shredder, and the chain is played
    // seated (each quest handed in from the log or at Grabbit, the next taken from the popup). Legion calls no script hook
    // on a quest reward, so the shredder looks at its pilot's five quests twice a second instead: any change (taken, done,
    // handed in, abandoned) sends the bar again; taking 14135 / 14146 / 14155 says what came online; handing in Arborcide
    // ends the ride (Wowhead 14155 2011-11-18 [+3]).
    void PollQuests()
    {
        Player* player = ObjectAccessor::GetPlayer(*me, _pilotGUID);
        if (!player || player->GetVehicleBase() != me)
            return;

        QuestStatus now[5];
        ReadQuests(player, now);

        bool changed = false;
        int8 text = -1;
        for (uint8 i = 0; i < 5; ++i)
        {
            if (now[i] == _questStatus[i])
                continue;

            changed = true;
            bool const taken = (now[i] == QUEST_STATUS_INCOMPLETE || now[i] == QUEST_STATUS_COMPLETE)
                && _questStatus[i] != QUEST_STATUS_INCOMPLETE && _questStatus[i] != QUEST_STATUS_COMPLETE;
            if (taken && ShredderQuestTexts[i] >= 0)
                text = ShredderQuestTexts[i];
            _questStatus[i] = now[i];
        }

        if (!changed)
            return;

        if (now[4] == QUEST_STATUS_REWARDED)
        {
            // PassengerBoarded removes the emptied shredder
            player->ExitVehicle();
            return;
        }

        player->VehicleSpellInitialize();
        if (text >= 0)
            Talk(uint8(text), player->GetGUID());
    }

    EventMap _events;
    ObjectGuid _pilotGUID;
    QuestStatus _questStatus[5] = { };
    bool _seated = false;
};

// 66778 Reprogramming. Effect 1 is a dummy on every unit within 10 yd (an entry target with no conditions): two players who
// beat their runaways side by side lost both to one cast, and nothing took the used-up shredder away. Now the cast needs a
// beaten runaway or a Backup Shredder within those 10 yd, effect 1 keeps one (the runaway this player clicked, else the
// nearest one nobody else clicked) and its hit removes it; the summoned Reprogrammed Shredder replaces it. A Backup Shredder
// respawns after 30 s.
// The clicked creature is not the spell's target: 66778's explicit target mask is SOURCE_LOCATION only (effect 0 DEST 47,
// effect 1 UNIT_SRC_AREA_ENTRY), so Spell::InitExplicitTargets drops the unit HandleSpellClick casts it on, and the cast
// check runs before the creature's OnSpellClick. Both steps therefore look around the caster.
class spell_azshara_reprogramming : public SpellScript
{
    PrepareSpellScript(spell_azshara_reprogramming);

    SpellCastResult CheckTarget()
    {
        Unit* caster = GetCaster();
        std::list<Creature*> shredders;
        caster->GetCreatureListWithEntryInGrid(shredders, NPC_RUNAWAY_SHREDDER, float(REPROGRAMMING_RADIUS));
        caster->GetCreatureListWithEntryInGrid(shredders, NPC_BACKUP_SHREDDER, float(REPROGRAMMING_RADIUS));
        for (Creature* shredder : shredders)
        {
            if (!IsReprogrammable(shredder) || !caster->InSamePhase(shredder))
                continue;

            ObjectGuid clicker = GetRunawayClicker(shredder);
            if (clicker.IsEmpty() || clicker == caster->GetGUID())
                return SPELL_CAST_OK;
        }

        return SPELL_FAILED_BAD_TARGETS;
    }

    void FilterTargets(std::list<WorldObject*>& targets)
    {
        Unit* caster = GetCaster();
        ObjectGuid const casterGUID = caster->GetGUID();
        targets.remove_if([casterGUID](WorldObject* object)
        {
            Unit* unit = object->ToUnit();
            if (!unit || !IsReprogrammable(unit))
                return true;

            ObjectGuid clicker = GetRunawayClicker(unit);
            return !clicker.IsEmpty() && clicker != casterGUID;
        });
        if (targets.size() < 2)
            return;

        WorldObject* keep = nullptr;
        for (WorldObject* object : targets)
            if (GetRunawayClicker(object->ToUnit()) == casterGUID)
                keep = object;

        if (!keep)
        {
            targets.sort(Trinity::ObjectDistanceOrderPred(caster));
            keep = targets.front();
        }

        targets.clear();
        targets.push_back(keep);
    }

    void HandleDummy(SpellEffIndex /*effIndex*/)
    {
        Creature* shredder = GetHitCreature();
        if (!shredder || !IsReprogrammable(shredder))
            return;

        shredder->RemoveFlag(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_SPELLCLICK);
        shredder->DespawnOrUnsummon();
    }

    void Register() override
    {
        OnCheckCast += SpellCheckCastFn(spell_azshara_reprogramming::CheckTarget);
        OnObjectAreaTargetSelect += SpellObjectAreaTargetSelectFn(spell_azshara_reprogramming::FilterTargets, EFFECT_1, TARGET_UNIT_SRC_AREA_ENTRY);
        OnEffectHitTarget += SpellEffectFn(spell_azshara_reprogramming::HandleDummy, EFFECT_1, SPELL_EFFECT_DUMMY);
    }
};

enum GateBattle
{
    NPC_TALRENDIS_RAIDER        = 35177,
    NPC_ORGRIMMAR_GATEKEEPER    = 35190,
    NPC_AGTOR_BLOODFIST_BATTLE  = 35194,

    GATE_NPC_DAMAGE_FLOOR_PCT   = 85,
    AGTOR_SEEK_RANGE            = 25,
    AGTOR_SEEK_MS               = 2000,
};

// The battle at the Orgrimmar Rear Gate (14146 Defend the Gates!, phase 170) is a standing fight: no NPC takes a raider, a
// gatekeeper or the fighting Ag'tor below 85 % (MoP: creature_sparring_template 85, which Legion does not have; user ruling
// U5, 2026-12-09: a floor in this script). A player, his pet or his shredder (anything a player owns or charms) hits
// normally, so the raiders die only to players and every kill is theirs.
static void ApplyGateNpcFloor(Unit* victim, Unit* attacker, uint32& damage)
{
    // damage with no known source (some periodic and environmental damage) is not a player's: capped too
    if (!victim || (attacker && attacker->GetCharmerOrOwnerPlayerOrPlayerItself()))
        return;

    uint64 const floor = victim->CountPctFromMaxHealth(GATE_NPC_DAMAGE_FLOOR_PCT);
    uint64 const health = victim->GetHealth();
    if (health <= floor)
        damage = 0;
    else if (uint64(damage) > health - floor)
        damage = uint32(health - floor);
}

// 35177 Talrendis Raider. Derived from SmartAI so its 22 rows (bow and melee, flee at 15 %) keep running. The floor for the
// raider itself, and, from the attacker's side, for the gatekeepers it hits: those keep guard_generic's AI.
struct npc_azshara_talrendis_raider : public SmartAI
{
    explicit npc_azshara_talrendis_raider(Creature* creature) : SmartAI(creature) { }

    void DamageTaken(Unit* attacker, uint32& damage, DamageEffectType dmgType) override
    {
        SmartAI::DamageTaken(attacker, damage, dmgType);
        ApplyGateNpcFloor(me, attacker, damage);
    }

    void DamageDealt(Unit* victim, uint32& damage, DamageEffectType dmgType) override
    {
        SmartAI::DamageDealt(victim, damage, dmgType);
        if (victim && (victim->GetEntry() == NPC_ORGRIMMAR_GATEKEEPER || victim->GetEntry() == NPC_AGTOR_BLOODFIST_BATTLE)
            && victim->IsCreature())
            ApplyGateNpcFloor(victim, me, damage);
    }
};

// 35194 Ag'tor Bloodfist, fighting beside the gatekeepers while the gate is under attack (spawned in phase 170 only). He
// stands still (as Ag'tor at his post), so he would only notice a raider that walks into him: every 2 s out of combat he
// attacks the nearest raider within 25 yd. He keeps giving and taking his quests (MoP ruling Q1, 2026-12-08).
struct npc_azshara_agtor_bloodfist_gate : public ScriptedAI
{
    explicit npc_azshara_agtor_bloodfist_gate(Creature* creature) : ScriptedAI(creature) { }

    void Reset() override
    {
        _seekTimer = AGTOR_SEEK_MS;
    }

    void DamageTaken(Unit* attacker, uint32& damage, DamageEffectType /*dmgType*/) override
    {
        ApplyGateNpcFloor(me, attacker, damage);
    }

    void UpdateAI(uint32 diff) override
    {
        if (!UpdateVictim())
        {
            if (_seekTimer > diff)
            {
                _seekTimer -= diff;
                return;
            }

            _seekTimer = AGTOR_SEEK_MS;
            if (me->IsInEvadeMode() || !me->IsAlive())
                return;

            if (Creature* raider = me->FindNearestCreature(NPC_TALRENDIS_RAIDER, float(AGTOR_SEEK_RANGE)))
                if (me->IsValidAttackTarget(raider) && me->IsWithinLOSInMap(raider))
                    AttackStart(raider);
            return;
        }

        DoMeleeAttackIfReady();
    }

private:
    uint32 _seekTimer = AGTOR_SEEK_MS;
};

enum TalrendisAncient
{
    NPC_TALRENDIS_ANCIENT       = 35198,

    SPELL_BUZZSAW               = 66811, // the Reprogrammed Shredder's key 1
    SPELL_VICTORY_AURA          = 66993, // Quest Phase - Victory Aura: castable while dead, kill credit 35198 within 100 yd

    FACTION_ANCIENT_FRIENDLY    = 35,    // his template faction (TDB 12.1)
    FACTION_ANCIENT_HOSTILE     = 84,    // his Talrendis camp: hostile to the Horde
    TEXT_ANCIENT_AGGRO          = 0,     // "Keep your machines away from me, $r! ..." (35481)

    ANCIENT_CORPSE_DELAY_S      = 30,
};

// 35198 Talrendis Ancient (14155 Arborcide). Sourced (Wowhead 2010-11-26 [+83], 2011-01-15 [+9], 2010-12-17 reply,
// 2010-11-27 [+9]; the wiki; TDB 12.1 faction 35, npcflag 1): he stands friendly on his spot and cannot be attacked; a
// shredder that stands under him and uses Buzzsaw makes him turn, yell and fight (Boulder at 5-30 yd, Roots, Smash, the
// howls: his SmartAI rows 1-5, kept, as both TDBs); he cannot move, so a pilot who backs off finishes him with grenades and
// Fling Blade. After a lost or left fight he is friendly again. When he dies every player within 100 yd who still has
// Arborcide unfinished is credited by his Victory Aura. Ours: turning on the first Buzzsaw hit or player damage, the yell
// once per spawn life (a pilot who cut him and left could otherwise repeat it zone-wide), a 30 s corpse and 30 s respawn.
// Legion before: hostile from the start (faction 14), greeting the player with his Alliance gossip line on aggro, Buzzsaw
// could not hit him, nothing cast 66993, back after two minutes plus a two-minute corpse.
struct npc_azshara_talrendis_ancient : public SmartAI
{
    explicit npc_azshara_talrendis_ancient(Creature* creature) : SmartAI(creature)
    {
        me->SetCorpseDelay(ANCIENT_CORPSE_DELAY_S);
    }

    void Reset() override
    {
        SmartAI::Reset();
        me->SetCorpseDelay(ANCIENT_CORPSE_DELAY_S);
        Calm();
    }

    void JustRespawned() override
    {
        _yelled = false;
        SmartAI::JustRespawned();
    }

    void EnterEvadeMode() override
    {
        SmartAI::EnterEvadeMode();
        Calm();
    }

    void SpellHit(Unit* caster, SpellInfo const* spellInfo) override
    {
        SmartAI::SpellHit(caster, spellInfo);
        if (spellInfo && spellInfo->Id == SPELL_BUZZSAW)
            Wake(caster);
    }

    void DamageTaken(Unit* attacker, uint32& damage, DamageEffectType dmgType) override
    {
        SmartAI::DamageTaken(attacker, damage, dmgType);
        if (!_awake && attacker && attacker->GetCharmerOrOwnerPlayerOrPlayerItself())
            Wake(attacker);
    }

    void JustDied(Unit* killer) override
    {
        SmartAI::JustDied(killer);
        _awake = false;
        me->CastSpell(me, SPELL_VICTORY_AURA, true);
    }

private:
    void Wake(Unit* who)
    {
        if (_awake || !who || !me->IsAlive())
            return;

        Player* player = who->GetCharmerOrOwnerPlayerOrPlayerItself();
        if (!player)
            return;

        _awake = true;
        me->setFaction(FACTION_ANCIENT_HOSTILE);
        if (!_yelled)
        {
            _yelled = true;
            Talk(TEXT_ANCIENT_AGGRO, player->GetGUID());
        }

        if (me->IsValidAttackTarget(who))
            AttackStart(who);
        else
            AttackStart(player);
    }

    void Calm()
    {
        if (me->isInCombat())
            return;

        _awake = false;
        if (me->getFaction() != FACTION_ANCIENT_FRIENDLY)
            me->setFaction(FACTION_ANCIENT_FRIENDLY);
    }

    bool _awake = false;
    bool _yelled = false;
};

// 66993 Quest Phase - Victory Aura, cast by the dead Ancient. Both effects hit "units within 100 yd" with no conditions:
// only players with Arborcide unfinished are kept (the killer and his group get the kill itself). Effect 0 is a one-hour
// detect-invisibility aura for a phase this core builds from quest state; it is taken off again.
class spell_azshara_victory_aura : public SpellScript
{
    PrepareSpellScript(spell_azshara_victory_aura);

    void FilterTargets(std::list<WorldObject*>& targets)
    {
        targets.remove_if([](WorldObject* object)
        {
            Player* player = object->ToPlayer();
            return !player || player->GetQuestStatus(QUEST_ARBORCIDE) != QUEST_STATUS_INCOMPLETE;
        });
    }

    void RemoveAura()
    {
        if (Unit* target = GetHitUnit())
            target->RemoveAurasDueToSpell(GetSpellInfo()->Id);
    }

    void Register() override
    {
        OnObjectAreaTargetSelect += SpellObjectAreaTargetSelectFn(spell_azshara_victory_aura::FilterTargets, EFFECT_0, TARGET_UNIT_DEST_AREA_ENTRY);
        OnObjectAreaTargetSelect += SpellObjectAreaTargetSelectFn(spell_azshara_victory_aura::FilterTargets, EFFECT_1, TARGET_UNIT_DEST_AREA_ENTRY);
        AfterHit += SpellHitFn(spell_azshara_victory_aura::RemoveAura);
    }
};
} // namespace AzsharaRearGate

// --- end S-A1e ---

void AddSC_azshara()
{
    // --- S-A1e: 14129-14155 ---
    new GenericCreatureScript<AzsharaRearGate::npc_azshara_runaway_shredder>("npc_azshara_runaway_shredder");
    new GenericCreatureScript<AzsharaRearGate::npc_azshara_reprogrammed_shredder>("npc_azshara_reprogrammed_shredder");
    new GenericSpellScriptLoader<AzsharaRearGate::spell_azshara_reprogramming>("spell_azshara_reprogramming");
    new GenericCreatureScript<AzsharaRearGate::npc_azshara_talrendis_raider>("npc_azshara_talrendis_raider");
    new GenericCreatureScript<AzsharaRearGate::npc_azshara_agtor_bloodfist_gate>("npc_azshara_agtor_bloodfist_gate");
    new GenericCreatureScript<AzsharaRearGate::npc_azshara_talrendis_ancient>("npc_azshara_talrendis_ancient");
    new GenericSpellScriptLoader<AzsharaRearGate::spell_azshara_victory_aura>("spell_azshara_victory_aura");
    // --- end S-A1e ---
}
