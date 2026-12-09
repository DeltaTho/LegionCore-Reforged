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
#include "GameObject.h"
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

// 66795 Gather Lumber, key of the Reprogrammed Shredder on 14134 The Captain's Logs: effect 0 gives the player the 47050
// Azshara Lumber, effect 1 (ACTIVATE_OBJECT "Open", nearest 195361 Azshara Lumber Pile) opens the pile. A spell focus
// object has no use of its own in GameObject::Use, so the pile stayed where it was and the same one could be gathered six
// times. The pile that gave the lumber now goes and comes back after its own respawn time (TDB: 120 s). Effect 1 only
// reaches a pile because of its type 13 condition (SQL 2026_12_31_33).
class spell_azshara_gather_lumber : public SpellScript
{
    PrepareSpellScript(spell_azshara_gather_lumber);

    void HandlePile(SpellEffIndex /*effIndex*/)
    {
        GameObject* pile = GetHitGObj();
        if (!pile || pile->GetEntry() != 195361)
            return;

        pile->SetLootState(GO_JUST_DEACTIVATED, GetCaster());
    }

    void Register() override
    {
        OnEffectHitTarget += SpellEffectFn(spell_azshara_gather_lumber::HandlePile, EFFECT_1, SPELL_EFFECT_ACTIVATE_OBJECT);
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

// --- S-A2: 14165 Stone Cold, 14194 Refleshification, 14130 Friends Come In All Colors ---

#include "CreatureTextMgr.h"
#include "QuestData.h"
#include "SpellAuraEffects.h"
#include "SpellInfo.h"
#include "SpellMgr.h"

enum AzsharaStoneCold
{
    QUEST_STONE_COLD                = 14165,

    NPC_MOUNTAINFOOT_MINER          = 35257,
    NPC_HORZAK_ZIGNIBBLE            = 35091,

    SPELL_LUGGING_A_GOBLIN          = 67032, // the carrier's aura: vehicle kit 464 (one seat), a Shapeshift Check 83023 every 2 s
    SPELL_GOBLIN_SHATTER_CUE        = 69621, // dummy on a nearby Mountainfoot Miner (conditions), spell visual 98
    SPELL_RIDE_VEHICLE_HARDCODED    = 46598, // the miner takes a seat of its carrier's kit

    TEXT_MINER_OOPS                 = 1,     // "Oops." (broadcast text 36768)

    MINER_SHATTER_DESPAWN_MS        = 1500,
    MINER_WATCH_MS                  = 3000,  // longer than the 2 s between two Shapeshift Checks
    MINER_DELIVERY_RANGE            = 10,    // yards from Horzak
    MINER_PET_RECALL_MS             = 500,   // after the miner's VehicleJoinEvent (next update)
};

// A carrier who leaves the map (portal, summon, dungeon finder) is taken out of the world with his vehicle kit before any
// aura goes (Unit::RemoveFromWorld: RemoveVehicleKit first), so no aura script sees the miner drop and it would stand where
// he left, stone and for ever. From the pickup on, and at every Shapeshift Check, the miner takes a look at itself a little
// later than the next check is due: no longer carried and still about means its carrier is gone, and it goes too. The event
// lives in the miner's own function list, so it dies with the object; a miner that despawned meanwhile is not alive.
static void WatchCarriedMiner(Creature* miner)
{
    miner->AddDelayedEvent(MINER_WATCH_MS, [miner]() -> void
    {
        if (miner->IsInWorld() && miner->IsAlive() && !miner->GetVehicle() && !miner->waitOnSeat)
            miner->DespawnOrUnsummon(MINER_SHATTER_DESPAWN_MS);
    });
}

// 67032 Lugging a Goblin, the spellclick spell of a Mountainfoot Miner (npc_spellclick_spells, cast by the clicker,
// untriggered). Effect 0 gives the player vehicle kit 464, effect 2 is a dummy on the miner. Legion's SmartAI did the rest
// (on spellclick: take the stone aura off, cast Ride Vehicle on the clicker); that list also ran when the click's own cast
// had failed (mounted, shapeshifted) and left a flesh miner standing for good. Now the miner, still stone, boards from the
// dummy: its cast is triggered, because the Stonified stun makes an untriggered cast fail (Spell::CheckCasterAuras), and a
// miner on somebody's back cannot be picked up again.
class spell_azshara_lugging_pickup : public SpellScript
{
    PrepareSpellScript(spell_azshara_lugging_pickup);

    SpellCastResult CheckTarget()
    {
        // one miner at a time: kit 464 has one seat, and a second miner's boarding would be aborted for want of a seat
        // while its ride aura stayed on the carrier (Vehicle::AddPassenger), so the watch would despawn it without a word
        if (Unit* caster = GetCaster())
            if (caster->HasAura(SPELL_LUGGING_A_GOBLIN))
                return SPELL_FAILED_BAD_TARGETS;

        if (Unit* target = GetExplTargetUnit())
            if (target->GetEntry() == NPC_MOUNTAINFOOT_MINER && (target->GetVehicle() || target->waitOnSeat))
                return SPELL_FAILED_BAD_TARGETS;

        return SPELL_CAST_OK;
    }

    void HandleDummy(SpellEffIndex /*effIndex*/)
    {
        Unit* carrier = GetCaster();
        Creature* miner = GetHitCreature();
        if (!carrier || !miner || miner->GetEntry() != NPC_MOUNTAINFOOT_MINER || miner->GetVehicle() || !carrier->GetVehicleKit())
            return;

        // AuraEffect::HandleAuraControlVehicle unsummons the carrier's pet and battle pet whenever anything boards him
        // (SpellAuraEffects.cpp, apply branch): they are called back once the miner sits (ours: no source says a goblin on
        // the back sends pets away; the same recall as S-C1e's Heart of Arkkoroc).
        Player* player = carrier->ToPlayer();
        bool const hadPet = player && !player->GetPetGUID().IsEmpty();
        bool const hadBattlePet = player && !player->GetGuidValue(PLAYER_FIELD_SUMMONED_BATTLE_PET_GUID).IsEmpty();

        miner->CastSpell(carrier, SPELL_RIDE_VEHICLE_HARDCODED, true);

        if (player && (hadPet || hadBattlePet))
            player->AddDelayedEvent(MINER_PET_RECALL_MS, [player, hadPet, hadBattlePet]() -> void
            {
                if (!player->IsInWorld() || !player->IsAlive() || player->GetVehicle())
                    return;

                if (hadPet && player->GetPetGUID().IsEmpty())
                    player->ResummonPetTemporaryUnSummonedIfAny();

                if (hadBattlePet && player->GetGuidValue(PLAYER_FIELD_SUMMONED_BATTLE_PET_GUID).IsEmpty())
                    player->SummonLastSummonedBattlePet();
            });

        // Legion seats a passenger one update later (Vehicle::AddPassenger schedules a VehicleJoinEvent); the ride aura on
        // the carrier, cast by the miner, says the boarding is under way.
        if (!carrier->HasAuraTypeWithCaster(SPELL_AURA_CONTROL_VEHICLE, miner->GetGUID()))
            return;

        // The miner is this carrier's now: no cogwheel for anyone (a respawn restores the template's npcflag).
        miner->RemoveFlag(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_SPELLCLICK);
        WatchCarriedMiner(miner);
    }

    void Register() override
    {
        OnCheckCast += SpellCheckCastFn(spell_azshara_lugging_pickup::CheckTarget);
        OnEffectHitTarget += SpellEffectFn(spell_azshara_lugging_pickup::HandleDummy, EFFECT_2, SPELL_EFFECT_DUMMY);
    }
};

// 67032 Lugging a Goblin, the aura. Sourced (Wowhead 2010-11-23 [+50], 2014-05-13 [+1]): when the player mounts or clicks
// the buff off, the miner falls off, shatters ("Oops.") and another one has to be fetched. Before, the miner was set down
// where the aura ended and stood there, clickable, until the next restart.
// Ours: the form of the shatter. The carrier casts the client's Goblin Shatter Cue on it, the miner says "Oops." and is
// gone 1.5 s later; it comes back at its spawn after its respawn time.
class spell_azshara_lugging_a_goblin : public AuraScript
{
    PrepareAuraScript(spell_azshara_lugging_a_goblin);

    // Script remove handlers run before the default one (AuraEffect::HandleEffect), so the kit still holds the miner. A
    // delivery takes the miner off before it removes the aura: then there is nobody here.
    void HandleRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        Unit* carrier = GetTarget();
        Vehicle* kit = carrier->GetVehicleKit();
        if (!kit)
            return;

        Unit* passenger = kit->GetPassenger(0);
        Creature* miner = passenger ? passenger->ToCreature() : nullptr;
        if (!miner || miner->GetEntry() != NPC_MOUNTAINFOOT_MINER)
            return;

        miner->RemoveFlag(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_SPELLCLICK);

        if (carrier->IsInWorld())
        {
            if (carrier->IsAlive())
                carrier->CastSpell(miner, SPELL_GOBLIN_SHATTER_CUE, true);
            sCreatureTextMgr->SendChat(miner, TEXT_MINER_OOPS, carrier->GetGUID());
        }

        miner->DespawnOrUnsummon(MINER_SHATTER_DESPAWN_MS);
    }

    void Register() override
    {
        OnEffectRemove += AuraEffectRemoveFn(spell_azshara_lugging_a_goblin::HandleRemove, EFFECT_0, SPELL_AURA_SET_VEHICLE_ID, AURA_EFFECT_HANDLE_REAL);
    }
};

// 83023 Shapeshift Check: cast on the carrier every 2 s by 67032's periodic effect; a script effect nothing handled.
// - Nobody on his back (the carrier came back from another map or logged in again with the aura): the buff goes.
// - Within 10 yd of Horzak: the carrier's own miner is set down, he is credited (AreaExploredOrEventHappens sets the
//   event objective 267630 and completes the quest) and the miner goes. Legion's SmartAI did this from Horzak's side,
//   for every Stone Cold player within 5 yd of any miner, and took the load off all of them.
// - Mounted, on a vehicle, or in one of the forms 67032 cannot be cast in (SpellShapeshift ShapeshiftExclude: cat, tree,
//   travel, aquatic, bear, ghost wolf, flight): the miner drops and shatters through the aura script. Mounting already ends
//   the aura by its interrupt flags; shifting after the pickup did not. Ours (as on MoP), inferred from the spell's name.
class spell_azshara_lugging_shapeshift_check : public SpellScript
{
    PrepareSpellScript(spell_azshara_lugging_shapeshift_check);

    void HandleScript(SpellEffIndex /*effIndex*/)
    {
        Unit* carrier = GetCaster();
        if (!carrier || !carrier->HasAura(SPELL_LUGGING_A_GOBLIN))
            return;

        Vehicle* kit = carrier->GetVehicleKit();
        Unit* passenger = kit ? kit->GetPassenger(0) : nullptr;
        Creature* miner = passenger ? passenger->ToCreature() : nullptr;
        if (!miner || miner->GetEntry() != NPC_MOUNTAINFOOT_MINER)
        {
            carrier->RemoveAurasDueToSpell(SPELL_LUGGING_A_GOBLIN);
            return;
        }

        miner->RemoveFlag(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_SPELLCLICK);
        WatchCarriedMiner(miner);

        if (carrier->FindNearestCreature(NPC_HORZAK_ZIGNIBBLE, float(MINER_DELIVERY_RANGE)))
        {
            miner->ExitVehicle();
            carrier->RemoveAurasDueToSpell(SPELL_LUGGING_A_GOBLIN);
            if (Player* player = carrier->ToPlayer())
                player->AreaExploredOrEventHappens(QUEST_STONE_COLD);
            miner->DespawnOrUnsummon();
            return;
        }

        bool drop = carrier->IsMounted() || carrier->GetVehicle();
        if (!drop)
        {
            uint32 form = uint32(carrier->GetShapeshiftForm());
            SpellInfo const* lugging = sSpellMgr->GetSpellInfo(SPELL_LUGGING_A_GOBLIN);
            if (lugging && form && form <= 64 && (lugging->Shapeshift.ShapeshiftExclude & (UI64LIT(1) << (form - 1))))
                drop = true;
        }

        if (drop)
            carrier->RemoveAurasDueToSpell(SPELL_LUGGING_A_GOBLIN);
    }

    void Register() override
    {
        OnEffectHitTarget += SpellEffectFn(spell_azshara_lugging_shapeshift_check::HandleScript, EFFECT_0, SPELL_EFFECT_SCRIPT_EFFECT);
    }
};

// 67362 Refleshification (item 49038 The Refleshifier, quest 14194): refused on a miner that rides on a Stone Cold player's
// back (or is boarding): it would be turned to flesh there, credited to the Refleshification player and despawned, and its
// carrier would lose his load without a word (ours, as on MoP; no source describes the two quests meeting on one miner).
// Anything that is not a Mountainfoot Miner is refused too (also a source-17 condition).
class spell_azshara_refleshification : public SpellScript
{
    PrepareSpellScript(spell_azshara_refleshification);

    SpellCastResult CheckTarget()
    {
        Unit* target = GetExplTargetUnit();
        if (!target || target->GetEntry() != NPC_MOUNTAINFOOT_MINER || target->GetVehicle() || target->waitOnSeat)
            return SPELL_FAILED_BAD_TARGETS;

        return SPELL_CAST_OK;
    }

    void Register() override
    {
        OnCheckCast += SpellCheckCastFn(spell_azshara_refleshification::CheckTarget);
    }
};

// The ways a carried miner outlived its carrier's part in Stone Cold:
// - logout: OnLogout runs on the map thread before the player leaves the world; removing the buff there shatters the miner
//   as above (otherwise RemoveFromWorld drops the kit first and the watch above is the only cleanup);
// - abandoning the quest: the player would go on carrying a miner nobody can deliver. OnQuestAbandon runs on the world
//   thread (CMSG_QUEST_LOG_REMOVE_QUEST is PROCESS_THREADUNSAFE) and only on a real abandon (QuestHandler.cpp), so the
//   removal, which touches the miner, is handed to the player's own delayed events (run in Unit::Update, map thread).
class player_azshara_stone_cold : public PlayerScript
{
public:
    player_azshara_stone_cold() : PlayerScript("player_azshara_stone_cold") { }

    void OnLogout(Player* player) override
    {
        if (player->HasAura(SPELL_LUGGING_A_GOBLIN))
            player->RemoveAurasDueToSpell(SPELL_LUGGING_A_GOBLIN);
    }

    void OnQuestAbandon(Player* player, Quest const* quest) override
    {
        if (!quest || quest->GetQuestId() != QUEST_STONE_COLD)
            return;

        player->AddDelayedEvent(1, [player]() -> void
        {
            if (player->IsInWorld() && player->HasAura(SPELL_LUGGING_A_GOBLIN))
                player->RemoveAurasDueToSpell(SPELL_LUGGING_A_GOBLIN);
        });
    }
};

enum AzsharaKalecCrossing
{
    QUEST_FRIENDS_COME_IN_ALL_COLORS    = 14130,
    SPELL_KALEC_WATER_WALKING           = 93395, // cast by Kalec 35867 on the player who accepts the quest (SmartAI)
};

// Quest 14130 Friends Come In All Colors: Kalec's five minutes of Water Walking belong to the errand. Abandoning the quest
// ends them (ours, as on MoP; retaking it gives them again, Wowhead 2010-11-23 reply). Legion calls OnQuestAbandon only
// from the abandon handler, while the quest is still in the log, never at the hand-in: the buff stays for the way back
// without MoP's delayed status check. It touches only the player, so the world thread the handler runs on is fine.
class player_azshara_kalec_crossing : public PlayerScript
{
public:
    player_azshara_kalec_crossing() : PlayerScript("player_azshara_kalec_crossing") { }

    void OnQuestAbandon(Player* player, Quest const* quest) override
    {
        if (quest && quest->GetQuestId() == QUEST_FRIENDS_COME_IN_ALL_COLORS)
            player->RemoveAurasDueToSpell(SPELL_KALEC_WATER_WALKING);
    }
};

// --- end S-A2 ---

// --- S-A3e: 14202 Survey the Lakeshore, 14215 Memories of the Dead, 14258 Mortar the Point, 14261 Ice Cold ---
// Research: internal notes A3-lake-mennar-and-southern-coast.md (event briefs E1-E3, U-1) and
// internal notes S-A3e.md (state walks, what is sourced and what is ours). Ported from MoP 5.4.8's
// zone_azshara_a2.cpp, adapted to this core.

#include "ObjectAccessor.h"
#include "TemporarySummon.h"

enum AzsharaLakeMennar
{
    NPC_GOBLIN_SURVEYOR             = 35485,
    NPC_SABLE_DRAKE                 = 36640,

    QUEST_ICE_COLD                  = 14261,

    SPELL_MORTAR_MISSILE            = 67916,
    SPELL_CRYOMATIC_FROZEN          = 69202,
    SPELL_FROST_EXPLOSION           = 69252,

    SURVEY_MARKER_REACH             = 15,                       // yards between a marker and the surveyor that surveyed it
    MORTAR_BARRAGE_LENGTH           = 25 * IN_MILLISECONDS,     // Target Mortar Barrage 67923's mark on the ground
    FREEZER_CREDIT_DELAY            = 1 * IN_MILLISECONDS,      // the kill reward reaches quests 50 ms after the death
    VISION_SPARRING_FLOOR_PCT       = 85,
};

// 67570 - Escorting a Surveyor (Survey the Lakeshore 14202)
// What the player sees: his Goblin Surveyor leaves him when the buff goes: at the hand-in, on abandoning the quest
// (spell_area rows keyed on 14202), or when he leaves Lake Mennar and the Rocketway Exchange (the spell's AreaGroup). He
// can then call a new one with the beacon (Summon Goblin Surveyor 67569 is refused while the buff is up).
// Sourced: the buff and the surveyor come from the beacon's spells; that one goes with the other is MoP's.
// The buff is never saved (Aura::CanBeSaved: spells with spell_area rows), and a logout or the player's death unsummons
// his guardians (Unit::RemoveAllControlled), so neither a relog nor a death leaves a surveyor without its buff or a buff
// without its surveyor. A dead surveyor is left to its corpse timer: his death is what removed the buff (his SmartAI).
class spell_azshara_escorting_a_surveyor : public AuraScript
{
    PrepareAuraScript(spell_azshara_escorting_a_surveyor);

    void AfterRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        if (GetTargetApplication()->GetRemoveMode() == AURA_REMOVE_BY_DEATH)
            return;

        // the player's own list of minions, not a search around him
        std::list<Creature*> surveyors;
        GetTarget()->GetAllMinionsByEntry(surveyors, NPC_GOBLIN_SURVEYOR);
        for (Creature* surveyor : surveyors)
            if (surveyor->IsAlive())
                surveyor->DespawnOrUnsummon();
    }

    void Register() override
    {
        AfterEffectRemove += AuraEffectRemoveFn(spell_azshara_escorting_a_surveyor::AfterRemove, EFFECT_0, SPELL_AURA_DUMMY, AURA_EFFECT_HANDLE_REAL);
    }
};

// 67585 - North Survey Complete, 67586 - West Survey Complete, 67587 - East Survey Complete (Survey the Lakeshore 14202)
// Cast by a Survey Equipment marker on itself when its 22 s survey ends: kill credit and a marker aura for every unit
// within the spell's radius (TARGET_UNIT_DEST_AREA_ENTRY without conditions), so one player's survey completed the
// objective of every player at the lake. What the player sees now: only the player whose surveyor surveyed the marker
// is a target (as on MoP). His credit still reaches his group: effect 0 is SPELL_EFFECT_KILL_CREDIT (134), which
// Spell::EffectKillCredit (SpellEffects.cpp:7668) hands to Player::RewardPlayerAndGroupAtEvent (Player.cpp:32592), so
// every group member within group reward distance gets the marker too. A player outside his group needs his own survey.
// Which surveyor did the work: the marker's SmartAI keeps as its last invoker the caster of Surveying 67588 (its only
// row with an invoker, On Spellhit Surveying; the data signals pass none). MoP read the surveyor's SmartAI phase, which
// Legion's SmartScript does not expose. A survey goes on over the body of its surveyor: a dead one counts.
class spell_azshara_survey_complete : public SpellScript
{
    PrepareSpellScript(spell_azshara_survey_complete);

    void FilterTargets(std::list<WorldObject*>& targets)
    {
        Unit* marker = GetCaster();
        ObjectGuid ownerGUID;
        if (Creature* creature = marker ? marker->ToCreature() : nullptr)
            if (SmartAI* ai = dynamic_cast<SmartAI*>(creature->AI()))
                if (Unit* surveyor = ObjectAccessor::GetUnit(*creature, ai->GetScript()->mLastInvoker))
                    if (surveyor->GetEntry() == NPC_GOBLIN_SURVEYOR && surveyor->IsWithinDist(creature, float(SURVEY_MARKER_REACH)))
                    {
                        ownerGUID = surveyor->GetOwnerGUID();
                        if (ownerGUID.IsEmpty())
                            if (TempSummon* summon = surveyor->ToTempSummon())
                                ownerGUID = summon->GetSummonerGUID();
                    }

        targets.remove_if([ownerGUID](WorldObject* target)
        {
            return ownerGUID.IsEmpty() || !target->ToPlayer() || target->GetGUID() != ownerGUID;
        });
    }

    void Register() override
    {
        OnObjectAreaTargetSelect += SpellObjectAreaTargetSelectFn(spell_azshara_survey_complete::FilterTargets, EFFECT_ALL, TARGET_UNIT_DEST_AREA_ENTRY);
    }
};

// 35563 Mennar Defender, 35565 Mennar Acolyte, 35583 Legion Defiler, 35584 Imp Desecrator (Memories of the Dead 14215)
// What the player sees: inside Kalytha's vision (phase mask 4, Memories of the Dead 67704) the Highborne defenders and the
// demons fight on and on; NPC blows wear a fighter down to 85 % health and no further. The player's own blows count in
// full: the demons he attacks die as usual (they stay hostile to him, MoP's Q3).
// Sourced: the quest text and MR evidence quest_14215 (a battle under way at the pavilion). Ours: the 85 % floor, MoP's
// creature_sparring_template value; Legion has no sparring table, so it is this AI (user ruling U5, 2026-12-09). Their
// own SmartAI rows keep running: the AI is a SmartAI (the defenders' says, the acolytes' ward beam, the Imp's Firebolt).
struct npc_azshara_kalytha_vision_fighter : public SmartAI
{
    explicit npc_azshara_kalytha_vision_fighter(Creature* creature) : SmartAI(creature) { }

    void DamageTaken(Unit* attacker, uint32& damage, DamageEffectType dmgType) override
    {
        SmartAI::DamageTaken(attacker, damage, dmgType);

        if (!damage || (attacker && attacker->GetCharmerOrOwnerPlayerOrPlayerItself()))
            return;

        // the blow is on the attacker's scale of this creature's health (Unit::DealDamage divides it afterwards)
        float const scale = attacker ? me->GetHealthMultiplierForTarget(attacker) : 1.0f;
        uint64 const floor = me->CountPctFromMaxHealth(VISION_SPARRING_FLOOR_PCT);
        uint64 const health = me->GetHealth();
        if (health <= floor)
        {
            damage = 0;
            return;
        }

        double const allowed = double(health - floor) * scale;
        if (double(damage) > allowed)
            damage = uint32(allowed);
    }
};

// 35761 - Mortar Barrage (Artillery Signal 49042, the reward of Mortar the Point 14258)
// What the player sees: he uses a signal on the Storm Cliffs, and for 25 s mortar shells fall within a few yards of the
// spot he chose, hurting the Spitelash naga there; the kills are his.
// Sourced: the 7.3.5 spell chain (Target Mortar Barrage 67923 summons this bunny through 67914 and marks the ground for
// 25 s; Mortar Missile 67916 strikes a random spot within 5 yd with Mortar Damage 67928). Ours (MoP's): the
// shell rhythm (first after 0.5 s, then every 1.5-2.5 s). Nothing in Legion cast 67916: the bunny had no AI.
// The shells are cast with the caller as original caster (passed on by the missile, Spell::EffectTriggerMissileSpell),
// so the damage, the tap and the kills are his, where a bunny's own damage would have denied him the reward.
struct npc_azshara_mortar_barrage : public ScriptedAI
{
    explicit npc_azshara_mortar_barrage(Creature* creature) : ScriptedAI(creature) { }

    void InitializeAI() override
    {
        me->SetReactState(REACT_PASSIVE);
    }

    void IsSummonedBy(Unit* summoner) override
    {
        _callerGUID = summoner->GetGUID();
        _shellTimer = 500;
        _elapsed = 0;
        _firing = true;
    }

    void MoveInLineOfSight(Unit* /*who*/) override { }
    void AttackStart(Unit* /*who*/) override { }
    void EnterEvadeMode() override { }

    void UpdateAI(uint32 diff) override
    {
        if (!_firing)
            return;

        _elapsed += diff;
        if (_elapsed >= uint32(MORTAR_BARRAGE_LENGTH))
        {
            _firing = false;
            me->DespawnOrUnsummon(3 * IN_MILLISECONDS); // the last shell is still in the air
            return;
        }

        if (_shellTimer > diff)
        {
            _shellTimer -= diff;
            return;
        }

        _shellTimer = urand(1500, 2500);
        me->CastSpell(me, SPELL_MORTAR_MISSILE, true, nullptr, nullptr, _callerGUID);
    }

private:
    ObjectGuid _callerGUID;
    uint32 _shellTimer = 0;
    uint32 _elapsed = 0;
    bool _firing = false;
};

// 69202 - Cryomatic 16 Freeze Lens (the 10 s freeze on a Sable Drake, Ice Cold 14261; its base points name Frost
// Explosion 69252)
// What the player sees: the drake he froze is held in ice (the aura's visual), stunned, and drops out of the sky; when the
// freeze runs out it shatters (Frost Explosion's visual) and dies by his hand: loot, experience and the quest kill. If no
// player who froze it is left on the map it thaws and flies on. A drake killed by hand while frozen just dies.
// Sourced: the 7.3.5 spells (69230's channel triggers this aura, whose base points name 69252) and their visuals. Ours
// (MoP's): the fall, the shatter at expiry, the freezer list. Legion's rows (UWOW's) stunned the drake in the
// air the moment the beam began, killed it 7 s later and gave the last invoker a bare credit, without loot or experience.
// A frozen drake does not evade: the Cryomatic reaches 80 yd and the leash (Creature::canCreatureAttack) is 60 yd from
// where the drake was, and nothing in a freeze is damage that suspends it; its SmartAI's evade is off while the aura
// lasts. The stun is the script's own (the aura is a dummy), so another stun running out on the drake would set it free:
// the aura's update puts it back. The aura does not stack across casters, so a drake is frozen once; a second player
// who finishes his beam on a frozen drake joins its freezers (SetGuid, from spell_azshara_cryomatic_freeze_lens). At the
// shatter the first freezer on the map deals the kill; every freezer whose objective the core's kill reward did not
// raise (another group, out of reward range, or a passer-by had tapped the drake) gets the objective credit a moment
// later, once the reward (50 ms after the death, KillRewarder) has had its turn.
class spell_azshara_cryomatic_frozen : public AuraScript
{
    PrepareAuraScript(spell_azshara_cryomatic_frozen);

    void SetGuid(uint32 /*type*/, ObjectGuid const& guid) override
    {
        AddFreezer(guid);
    }

    void AddFreezer(ObjectGuid guid)
    {
        if (!guid.IsEmpty() && std::find(_freezers.begin(), _freezers.end(), guid) == _freezers.end())
            _freezers.push_back(guid);
    }

    void OnApply(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        Creature* drake = GetTarget()->ToCreature();
        if (!drake)
            return;

        AddFreezer(GetCasterGUID());

        if (Unit* caster = GetCaster())
        {
            if (!drake->hasLootRecipient())
            {
                drake->SetLootRecipient(caster);
                _tapped = true;
            }
        }

        HoldEvade(drake, true);
        drake->SetControlled(true, UNIT_STATE_STUNNED);
        // as a flying creature's death does (Creature::setDeathState): gravity on, then the fall
        drake->SetHover(false);
        drake->SetCanFly(false);
        drake->SetDisableGravity(false);
        drake->GetMotionMaster()->MoveFall();
    }

    void OnUpdate(uint32 /*diff*/)
    {
        Unit* drake = GetUnitOwner();
        if (drake && drake->IsAlive() && !drake->HasUnitState(UNIT_STATE_STUNNED))
            drake->SetControlled(true, UNIT_STATE_STUNNED);
    }

    void AfterRemove(AuraEffect const* aurEff, AuraEffectHandleModes /*mode*/)
    {
        Creature* drake = GetTarget()->ToCreature();
        if (!drake)
            return;

        HoldEvade(drake, false);
        drake->SetControlled(false, UNIT_STATE_STUNNED);

        if (!drake->IsAlive())
            return;

        // a dispel or the like: the drake fights on, or evades by itself now that it may again
        if (GetTargetApplication()->GetRemoveMode() != AURA_REMOVE_BY_EXPIRE)
        {
            ReleaseTap(drake);
            return;
        }

        Quest const* quest = sQuestDataStore->GetQuestTemplate(QUEST_ICE_COLD);
        std::vector<std::pair<Player*, int32>> freezers;
        for (ObjectGuid const& guid : _freezers)
            if (Player* player = ObjectAccessor::GetPlayer(*drake, guid))
                freezers.emplace_back(player, quest ? player->GetQuestObjectiveData(quest, 0) : 0);

        if (freezers.empty())
        {
            // nobody left to shatter it for: it thaws and returns to where it flew or sat (still in combat: its AI finds
            // nobody to fight on its next update and evades, which it may again)
            ReleaseTap(drake);
            if (!drake->getVictim() && !drake->isInCombat())
                drake->GetMotionMaster()->MoveTargetedHome();
            return;
        }

        ObjectGuid const drakeGUID = drake->GetGUID();
        drake->CastSpell(drake, SPELL_FROST_EXPLOSION, true, nullptr, aurEff, freezers.front().first->GetGUID());

        if (drake->IsAlive() || !quest)
            return;

        for (auto const& freezer : freezers)
        {
            Player* player = freezer.first;
            int32 const before = freezer.second;
            // the event lives in the player's own list and dies with him
            player->AddDelayedEvent(FREEZER_CREDIT_DELAY, [player, quest, before, drakeGUID]() -> void
            {
                if (player->GetQuestStatus(QUEST_ICE_COLD) == QUEST_STATUS_INCOMPLETE && player->GetQuestObjectiveData(quest, 0) == before)
                    player->KilledMonsterCredit(NPC_SABLE_DRAKE, drakeGUID);
            });
        }
    }

    static void HoldEvade(Creature* drake, bool hold)
    {
        if (SmartAI* ai = dynamic_cast<SmartAI*>(drake->AI()))
            ai->SetEvadeDisabled(hold);
    }

    void ReleaseTap(Creature* drake)
    {
        if (_tapped && !drake->isInCombat())
            drake->SetLootRecipient(nullptr);
        _tapped = false;
    }

    void Register() override
    {
        OnEffectApply += AuraEffectApplyFn(spell_azshara_cryomatic_frozen::OnApply, EFFECT_0, SPELL_AURA_DUMMY, AURA_EFFECT_HANDLE_REAL);
        OnAuraUpdate += AuraUpdateFn(spell_azshara_cryomatic_frozen::OnUpdate);
        AfterEffectRemove += AuraEffectRemoveFn(spell_azshara_cryomatic_frozen::AfterRemove, EFFECT_0, SPELL_AURA_DUMMY, AURA_EFFECT_HANDLE_REAL);
    }

    std::vector<ObjectGuid> _freezers;
    bool _tapped = false;
};

// 69230 - Cryomatic 16 Freeze Lens (Ice Cold 14261; the 3 s channel of item 49596, the aura on the drake)
// Its periodic effect triggers 69202 on the channel target, cast by the player; the tick comes at the end of the channel,
// when Spell::SendChannelUpdate(0) may already have cleared his channel object, so the trigger can find no target. The
// freeze is applied directly instead, at the tick and, failing that, at the aura's expiry (a completed channel ends in an
// expiry; an interrupted one removes it by cancel and freezes nothing). A frozen drake is not frozen again (that would
// replace the first player's freeze and restart its 10 s): the player joins its freezers.
class spell_azshara_cryomatic_freeze_lens : public AuraScript
{
    PrepareAuraScript(spell_azshara_cryomatic_freeze_lens);

    void Freeze()
    {
        Unit* caster = GetCaster();
        Unit* drake = GetTarget();
        if (!caster || !drake || !caster->IsAlive() || !drake->IsAlive() || !caster->IsInMap(drake))
            return;

        if (Aura* frozen = drake->GetAura(SPELL_CRYOMATIC_FROZEN))
        {
            frozen->SetScriptGuid(0, caster->GetGUID());
            return;
        }

        caster->AddAura(SPELL_CRYOMATIC_FROZEN, drake);
    }

    void HandlePeriodic(AuraEffect const* /*aurEff*/)
    {
        PreventDefaultAction();
        Freeze();
    }

    void AfterRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        if (GetTargetApplication()->GetRemoveMode() == AURA_REMOVE_BY_EXPIRE)
            Freeze();
    }

    void Register() override
    {
        OnEffectPeriodic += AuraEffectPeriodicFn(spell_azshara_cryomatic_freeze_lens::HandlePeriodic, EFFECT_0, SPELL_AURA_PERIODIC_TRIGGER_SPELL);
        AfterEffectRemove += AuraEffectRemoveFn(spell_azshara_cryomatic_freeze_lens::AfterRemove, EFFECT_0, SPELL_AURA_PERIODIC_TRIGGER_SPELL, AURA_EFFECT_HANDLE_REAL);
    }
};

// 69252 - Frost Explosion (cast by the frozen drake on itself; original caster = a player who froze it)
// The drake shatters and dies by the player's hand: dealt as his damage, so the kill rewards him (a creature no player
// has damaged gives no loot or reward, Creature::IsDamageEnoughForLootingAndReward), not by a bare Unit::Kill. The blow
// is sized on the player's scale of the drake's health (Unit::DealDamage divides it by the level-scaling ratio); a
// drake still standing after it is killed outright, the player's damage being on record by then.
class spell_azshara_cryomatic_frost_explosion : public SpellScript
{
    PrepareSpellScript(spell_azshara_cryomatic_frost_explosion);

    void HandleDummy(SpellEffIndex /*effIndex*/)
    {
        Creature* drake = GetHitUnit() ? GetHitUnit()->ToCreature() : nullptr;
        Unit* originalCaster = GetOriginalCaster();
        Player* player = originalCaster ? originalCaster->ToPlayer() : nullptr;
        if (!drake || !player || !drake->IsAlive() || drake->GetEntry() != NPC_SABLE_DRAKE)
            return;

        double const blow = double(drake->GetHealth()) * drake->GetHealthMultiplierForTarget(player) + 1.0;
        player->DealDamage(drake, blow >= double(std::numeric_limits<uint32>::max()) ? std::numeric_limits<uint32>::max() : uint32(blow), nullptr, DIRECT_DAMAGE, SPELL_SCHOOL_MASK_FROST, GetSpellInfo(), false);
        if (drake->IsAlive())
            player->Kill(drake, false, GetSpellInfo());
    }

    void Register() override
    {
        OnEffectHitTarget += SpellEffectFn(spell_azshara_cryomatic_frost_explosion::HandleDummy, EFFECT_0, SPELL_EFFECT_DUMMY);
    }
};

// --- S-A4: 14226 Trouble Under Foot ---
#include "PetDefines.h"
#include "CharmInfo.h"

namespace AzsharaArcaneAssistant
{
    enum
    {
        QUEST_TROUBLE_UNDER_FOOT        = 14226,
        NPC_PERSONAL_ARCANE_ASSISTANT   = 35178,
        SPELL_RETURN_TO_CAMP            = 68945,    // the assistant's second button: its master -> spell_target_position
        ZONE_AZSHARA                    = 16,
        LEASH_DISTANCE                  = 100,      // the reach of the assistant's heartbeat 69951
        CHECK_INTERVAL                  = 1000,
        CHECK_GRACE                     = 3000,     // after a summon or a teleport, before the leash applies
    };

    static bool IsQuestActive(Player* player)
    {
        QuestStatus status = player->GetQuestStatus(QUEST_TROUBLE_UNDER_FOOT);
        return status == QUEST_STATUS_INCOMPLETE || status == QUEST_STATUS_COMPLETE;
    }

    // Unsummons the player's assistants; with onlyStale it keeps one that is alive and within its leash and says
    // whether there is one.
    static bool DismissAssistants(Player* player, bool onlyStale)
    {
        std::list<Creature*> assistants;
        player->GetAllMinionsByEntry(assistants, NPC_PERSONAL_ARCANE_ASSISTANT);

        bool kept = false;
        for (Creature* assistant : assistants)
        {
            if (onlyStale && assistant->IsAlive() && assistant->IsWithinDist(player, float(LEASH_DISTANCE)))
            {
                kept = true;
                continue;
            }

            // The unsummon is finished only at the end of the map update, after the new assistant's summon: free the pet
            // slot now, or Unit::SetMinion keeps the old guid there (same entry) and drops it with the old one, leaving the
            // new assistant out of the slot that HandlePetCastSpellOpcode reads (macro and targeting-cursor casts).
            if (player->GetPetGUID() == assistant->GetGUID())
                player->SetPetGUID(ObjectGuid::Empty);
            assistant->DespawnOrUnsummon();
        }
        return kept;
    }
}

// Personal Arcane Assistant 35178 (quest 14226 Trouble Under Foot), summoned by 67842 as its master's controllable
// guardian (SummonProperties 2201, Control PET): the core gives it a pet bar with Polymorph Insect 67794 and Return to
// Camp 68945 (creature_template spell1/2) and, without this script, PetAI and REACT_AGGRESSIVE, so it ran at every
// Legashi demon in reach.
// Sourced (Wowhead 2010-11-27, 2010-12-02, 2013-01-18): it does nothing in a fight; it is lost when its master goes away
// (heartbeat 69951: 100 yd, Azshara only) and a new one comes from the Image of Archmage Xylem.
// Ours: it stays while the quest is in the log, complete included, so Return to Camp still serves the turn-in; it goes
// within a second of the turn-in or an abandon; Return to Camp brings it along; the heartbeat aura is not cast (a hidden
// dummy nothing reads), the leash is checked directly. Leaving Azshara is also covered by the core (TempSummon takes
// 67842's RequiredAreasID 16); logout and map change unsummon it as any guardian.
struct npc_azshara_arcane_assistant : public ScriptedAI
{
    npc_azshara_arcane_assistant(Creature* creature) : ScriptedAI(creature) { }

    uint32 checkTimer = AzsharaArcaneAssistant::CHECK_GRACE;
    bool returning = false;

    void IsSummonedBy(Unit* /*summoner*/) override
    {
        // Runs from TempSummon::InitSummon, after Guardian::InitStats set REACT_AGGRESSIVE and before
        // Guardian::InitSummon sends the bar to the client.
        me->SetReactState(REACT_PASSIVE);

        // Its master can leave in one step (Return to Camp, a spirit healer): the leash must run then too.
        me->setActive(true);

        // Unit::SetMinion made it the master's pet (summon category PET) and it stays there: HandlePetCastSpellOpcode
        // accepts casts only from GetGuardianPet (macros, targeting-cursor casts). A class pet cannot be called meanwhile
        // (ALREADY_HAVE_SUMMON), as the spell is built.
    }

    // The pet handler calls AttackStart after a button cast at an enemy and on the Attack command: it never fights.
    void AttackStart(Unit* /*who*/) override { }
    void MoveInLineOfSight(Unit* /*who*/) override { }

    void SpellHitTarget(Unit* target, SpellInfo const* spell) override
    {
        if (spell->Id == AzsharaArcaneAssistant::SPELL_RETURN_TO_CAMP && target->GetGUID() == me->GetOwnerGUID())
        {
            returning = true;
            checkTimer = AzsharaArcaneAssistant::CHECK_INTERVAL;
        }
    }

    void JustDied(Unit* /*killer*/) override
    {
        me->DespawnOrUnsummon(1000);
    }

    void UpdateAI(uint32 diff) override
    {
        if (checkTimer > diff)
        {
            checkTimer -= diff;
            return;
        }
        checkTimer = AzsharaArcaneAssistant::CHECK_INTERVAL;

        Unit* ownerUnit = me->GetOwner();
        Player* owner = ownerUnit ? ownerUnit->ToPlayer() : nullptr;
        if (!owner || !owner->IsInWorld() || owner->GetMap() != me->GetMap())
        {
            me->DespawnOrUnsummon();
            return;
        }

        // Quest handed in or abandoned.
        if (!AzsharaArcaneAssistant::IsQuestActive(owner))
        {
            me->DespawnOrUnsummon();
            return;
        }

        if (returning)
        {
            // Return to Camp moved the master far beyond the leash: wait for the teleport to finish, then join him.
            if (owner->IsBeingTeleported())
                return;

            returning = false;
            if (!me->IsWithinDist(owner, 20.0f))
            {
                float x, y, z;
                owner->GetClosePoint(x, y, z, me->GetObjectSize(), PET_FOLLOW_DIST, me->GetFollowAngle());
                me->NearTeleportTo(x, y, z, owner->GetOrientation());
                checkTimer = AzsharaArcaneAssistant::CHECK_GRACE;
                return;
            }
        }
        else if (owner->GetZoneId() != AzsharaArcaneAssistant::ZONE_AZSHARA || !me->IsWithinDist(owner, float(AzsharaArcaneAssistant::LEASH_DISTANCE)))
        {
            me->DespawnOrUnsummon();
            return;
        }

        // A button cast clears the motion master (Spell::preparePetCast): follow again unless told to stay.
        CharmInfo* charmInfo = me->GetCharmInfo();
        if (!me->HasUnitState(UNIT_STATE_CASTING) && !(charmInfo && charmInfo->IsAtStay())
            && me->GetMotionMaster()->GetCurrentMovementGeneratorType() != FOLLOW_MOTION_TYPE)
            me->GetMotionMaster()->MoveFollow(owner, PET_FOLLOW_DIST, me->GetFollowAngle());
    }
};

// Forcecast Summon Personal Arcane Assistant 67843: the Image of Archmage Xylem casts it on the player on accepting 14226
// and on every hello while the quest is in the log (SmartAI 35187 ids 10/11); the player then casts 67842. Talking to
// the Image again is the sourced way to a new assistant, so a lost one must not stand in the way:
//  - a live assistant within its leash: nothing happens (no second assistant);
//  - any other assistant of the player (dead, left behind) is unsummoned first.
// A class pet out is dismissed by 67842 itself (SPELL_ATTR1_DISMISS_PET; Unit::SetMinion replaces it), as the spell is
// built.
class spell_azshara_forcecast_arcane_assistant : public SpellScript
{
    PrepareSpellScript(spell_azshara_forcecast_arcane_assistant);

    void HandleForceCast(SpellEffIndex effIndex)
    {
        Player* player = GetHitPlayer();
        if (!player)
            return;

        if (!AzsharaArcaneAssistant::IsQuestActive(player) || AzsharaArcaneAssistant::DismissAssistants(player, true))
            PreventHitDefaultEffect(effIndex);
    }

    void Register() override
    {
        OnEffectHitTarget += SpellEffectFn(spell_azshara_forcecast_arcane_assistant::HandleForceCast, EFFECT_0, SPELL_EFFECT_FORCE_CAST);
    }
};
// --- end S-A4 ---

// --- S-B1: 14295 Sisters of the Sea, 14323 Absorbent, 14324 Full of Hot Water, 14345 Wash Out ---
// Research: internal notes B1-sea-shrine-ergll-and-xylem-intro.md (event briefs E1-E4) and
// internal notes S-B1.md (state walks, what is sourced and what is ours). Ported from MoP 5.4.8's
// zone_azshara_b1.cpp, adapted to this core.

#include "MotionMaster.h"
#include "SmartScriptMgr.h"
#include <vector>

enum AzsharaSeaSisters
{
    NPC_LADY_SILISTHRA          = 35880,    // elite, spawned
    NPC_LADY_VESTHRA            = 35881,
    NPC_LADY_SILISTHRA_WEAK     = 35884,    // her normal twin, never spawned
    NPC_LADY_VESTHRA_WEAK       = 35883,
    NPC_SILISTHRA_POWER_STONE   = 35892,
    NPC_VESTHRA_POWER_STONE     = 35968,

    SPELL_FORCE_SHIELD_BLUE     = 46933,    // Cosmetic - Arcane Force Shield, Silisthra
    SPELL_FORCE_SHIELD_GREEN    = 68268,    // Vesthra

    SAY_SISTER_STONE_DISABLED   = 1,        // creature_text group 1 (group 0 is read by her 15 % flee row)

    DATA_POWER_STONE            = 0,        // "data set 0 1": to her from the clicked stone, to the stone to channel again
    SISTER_STONE_RANGE          = 30,
    SISTER_WHOLE_AGAIN_MS       = 2 * MINUTE * IN_MILLISECONDS,
    SISTER_FIRST_SIGNAL_MS      = 1500,
    SISTER_SIGNAL_RETRY_MS      = 5000,
};

// 35880 - Lady Silisthra, 35881 - Lady Vesthra, and their twins 35884 / 35883 (14295 Sisters of the Sea)
// What the player sees: a sister is an elite under a force shield while her power stone channels Empowered into her. He
// clicks the stone (only with Sisters of the Sea in progress): the stone stops channelling, her shield drops, she emotes
// ("emits a piercing scream" / "hisses with horror and rage") and her frame loses the elite dragon: she is her normal
// twin now, with the same share of health and mana as before the click and the same look. A sister he was already
// fighting keeps fighting. Killing either form counts for the quest (the twin's KillCredit1). Left alone she is whole
// again (elite, stone channelling, shield up) once she is home after an evade or after two minutes out of combat; a
// stone clicked while she runs home takes effect when she arrives.
// Sourced: the stones "de-elite" them (Wowhead 2010-11-29, 2010-12-21; quest text); the twins 35884 / 35883 exist in
// the client data (Classification 0); broadcast texts 36101 / 36098. Ours: that the change is an entry change at the
// click, that health, mana and display are kept across it, the 1.5 s before the first signal and when she is whole again.
// Why a script: only an entry change de-elites a unit frame, and Creature::UpdateEntry refills health and mana, zeroes
// the player-damage tally (SelectLevel) and rewrites the unit and dynamic flags (in combat, the tap, a running stun).
// Her smart_scripts rows (UWOW's combat rows) keep running: this AI is a SmartAI and survives the entry change.
// Creature::Respawn puts the original entry back by itself. Legion fires SMART_EVENT_RESPAWN at grid load, when the
// stone may not be there yet, so the first signal to the stone comes from a timer.
struct npc_azshara_sea_sister : public SmartAI
{
    npc_azshara_sea_sister(Creature* creature) : SmartAI(creature), _rowsMissing(creature->GetEntry() != creature->GetOriginalEntry()) { }

    bool IsSilisthra() const { return me->GetOriginalEntry() == NPC_LADY_SILISTHRA; }
    bool IsWeakened() const { return me->GetEntry() != me->GetOriginalEntry(); }

    void SetData(uint32 id, uint32 value) override
    {
        SmartAI::SetData(id, value);

        if (id != DATA_POWER_STONE || value != 1 || !me->IsAlive() || IsWeakened())
            return;

        // Running home: JustReachedHome would undo it on arrival. Remembered instead.
        if (me->IsInEvadeMode())
        {
            _weakenAtHome = true;
            return;
        }

        Weaken();
    }

    void JustReachedHome() override
    {
        SmartAI::JustReachedHome();

        if (_weakenAtHome)
        {
            _weakenAtHome = false;
            Weaken();
            return;
        }

        // The evade removed her auras (CreatureAI::_EnterEvadeMode), which ended the stone's channel and her shield
        MakeWhole();
    }

    void JustDied(Unit* killer) override
    {
        SmartAI::JustDied(killer);
        _weakenAtHome = false;
        _aloneTimer = 0;
        _signalTimer = 0;
    }

    // Called at load (InitializeAI) and at respawn (Creature::Respawn, JustRespawned), after the original entry is back
    void Reset() override
    {
        LoadMissingRows();
        SmartAI::Reset();
        _signalTimer = SISTER_FIRST_SIGNAL_MS;
    }

    void UpdateAI(uint32 diff) override
    {
        SmartAI::UpdateAI(diff);

        if (!me->IsAlive())
            return;

        if (_signalTimer)
        {
            if (me->isInCombat() || me->IsInEvadeMode())
                _signalTimer = 0;                           // JustReachedHome makes her whole
            else if (_signalTimer <= diff)
            {
                _signalTimer = 0;
                MakeWhole();
            }
            else
                _signalTimer -= diff;
        }

        if (!IsWeakened() || me->isInCombat() || me->IsInEvadeMode())
        {
            _aloneTimer = 0;
            return;
        }

        _aloneTimer += diff;
        if (_aloneTimer >= SISTER_WHOLE_AGAIN_MS)
            MakeWhole();
    }

private:
    void Weaken()
    {
        _aloneTimer = 0;
        _signalTimer = 0;
        me->RemoveAurasDueToSpell(IsSilisthra() ? SPELL_FORCE_SHIELD_BLUE : SPELL_FORCE_SHIELD_GREEN);
        Talk(SAY_SISTER_STONE_DISABLED);                    // before the change: the text is looked up by her entry
        ChangeEntry(IsSilisthra() ? NPC_LADY_SILISTHRA_WEAK : NPC_LADY_VESTHRA_WEAK);
    }

    // Elite again, her stone channels into her again (so it can be clicked again) and her shield is up
    void MakeWhole()
    {
        _aloneTimer = 0;
        ChangeEntry(me->GetOriginalEntry());

        Creature* stone = me->FindNearestCreature(IsSilisthra() ? NPC_SILISTHRA_POWER_STONE : NPC_VESTHRA_POWER_STONE, float(SISTER_STONE_RANGE));
        if (stone && stone->IsAIEnabled)
            stone->AI()->SetData(DATA_POWER_STONE, 1);
        else
            _signalTimer = SISTER_SIGNAL_RETRY_MS;          // the stone's grid cell is not there yet

        uint32 const shield = IsSilisthra() ? SPELL_FORCE_SHIELD_BLUE : SPELL_FORCE_SHIELD_GREEN;
        if (!me->HasAura(shield))
            me->CastSpell(me, shield, true);
    }

    void ChangeEntry(uint32 entry)
    {
        if (me->GetEntry() == entry || !me->IsAlive())
            return;

        float const healthPct = me->GetHealthPct();
        Powers const power = me->GetPowerType();
        float const powerPct = me->GetPowerPct(power);
        uint32 const display = me->GetDisplayId();
        uint32 const damageDone = me->m_PlayerDamageReq;
        uint32 const unitFlags = me->GetUInt32Value(UNIT_FIELD_FLAGS);
        uint32 const unitFlags2 = me->GetUInt32Value(UNIT_FIELD_FLAGS_2);
        uint32 const dynamicFlags = me->GetUInt32Value(OBJECT_FIELD_DYNAMIC_FLAGS);

        if (!me->UpdateEntry(entry))
        {
            TC_LOG_ERROR("scripts", "npc_azshara_sea_sister: creature_template %u is missing, spawn " UI64FMTD " keeps entry %u", entry, me->GetDBTableGUIDLow(), me->GetEntry());
            return;
        }

        // The twins are the same siren model in another skin (displays 4979 / 11263 against 11261)
        me->SetDisplayId(display);

        // A wounded sister stays as wounded as she was: the click must not heal her
        me->SetHealth(std::max<uint64>(1, uint64(float(me->GetMaxHealth()) * healthPct / 100.0f)));
        if (me->GetPowerType() == power)
            me->SetPower(power, int32(float(me->GetMaxPower(power)) * powerPct / 100.0f));

        // This core counts player damage upwards and rewards a kill when it is above 0 (Creature.h,
        // IsDamageEnoughForLootingAndReward); SelectLevel has just zeroed it. What players did stays theirs.
        me->m_PlayerDamageReq = damageDone;

        // Both entries have the same template flags (unit_flags 32768, unit_flags2 2048, dynamicflags 0), so her flags
        // as they stood are right for the new entry and keep what UpdateEntry wiped: in combat, the tap, a running stun
        me->SetUInt32Value(UNIT_FIELD_FLAGS, unitFlags);
        me->SetUInt32Value(UNIT_FIELD_FLAGS_2, unitFlags2);
        me->SetUInt32Value(OBJECT_FIELD_DYNAMIC_FLAGS, dynamicFlags);

        LoadMissingRows();
    }

    // This AI was created while she was the twin: no smart_scripts rows were found under the twin's entry
    void LoadMissingRows()
    {
        if (!_rowsMissing || IsWeakened())
            return;

        _rowsMissing = false;
        GetScript()->OnInitialize(me);
    }

    uint32 _aloneTimer = 0;
    uint32 _signalTimer = 0;
    bool _weakenAtHome = false;
    bool _rowsMissing;
};

enum AzsharaVileSplash
{
    SPLASH_CORPSE_MS            = 2500,     // the 2 s of 68419's beam aura on the player, and a moment
};

// 36131 - Vile Splash (14323 Absorbent)
// What the player sees: a splash within reach of the sponge's pulse (Spongy! 68413 -> 68411 every 4 s) dissolves toward
// him: its smart_scripts rows give him a Simmering Water Droplet (68412) and cast 68419, whose first effect is a 2 s
// aura on him and whose second kills the splash in the same cast; its remains are gone 2.5 s later. A splash he damaged
// first stays as a corpse like any kill, with experience and loot.
// Sourced: "dissolve toward you" (wiki Absorbent); a splash hit before it is absorbed gives XP and loot (Wowhead
// 2011-01-08). Ours: the 2.5 s. The self-kill sets no loot recipient (Creature::SetLootRecipient takes only a player's
// unit) and earns no reward unless a player did damage (IsDamageEnoughForLootingAndReward).
struct npc_azshara_vile_splash : public SmartAI
{
    npc_azshara_vile_splash(Creature* creature) : SmartAI(creature) { }

    void JustDied(Unit* killer) override
    {
        SmartAI::JustDied(killer);

        if (killer == me && !me->hasLootRecipient())
            me->DespawnOrUnsummon(SPLASH_CORPSE_MS);
    }
};

// 36130 - Scalding Water Lord (14324 Full of Hot Water)
// What the player sees: the Lord he summoned at the stone stays for as long as the fight lasts and his body lies for the
// usual corpse time, to be looted of the Globe of Boiling Water. A Lord nobody fights is gone 90 s after the summon, or
// 90 s after his last fight ended.
// 68422 summons him for 90 s through SummonProperties 66, which Spell::EffectSummonType makes a TEMPSUMMON_TIMED_DESPAWN:
// removed at 90 s whatever he is doing, alive or as a corpse with the quest item in it. The summon keeps its 90 s but
// counts them only while he is alive and out of combat (TEMPSUMMON_TIMED_OR_DEAD_DESPAWN, TempSummon::Update), and goes
// with his corpse. Legion's own smart_scripts rows (run, step out, yell at his summoner, attack him, Searing Strike and
// Boiling Burn) run as before. Ours: no source says what became of a Lord at 90 s.
// The type is set on the first AI tick, not in IsSummonedBy: WorldObject::SummonCreature (Object.cpp:3004) puts the
// spell's type back after Map::SummonCreature, and with it InitSummon -> IsSummonedBy, has returned. Creature::Update
// runs UpdateAI (Creature.cpp:1160) before TempSummon::Update reads the type, so the first tick already counts this way.
struct npc_azshara_scalding_water_lord : public SmartAI
{
    npc_azshara_scalding_water_lord(Creature* creature) : SmartAI(creature) { }

    bool _summonTypeSet = false;

    void UpdateAI(uint32 diff) override
    {
        if (!_summonTypeSet)
        {
            _summonTypeSet = true;
            if (TempSummon* summon = me->ToTempSummon())
                summon->SetTempSummonType(TEMPSUMMON_TIMED_OR_DEAD_DESPAWN);
        }

        SmartAI::UpdateAI(diff);
    }
};

enum AzsharaGurgllRide
{
    NPC_SORATA_FIRESPINNER      = 36210,
    QUEST_WASH_OUT              = 14345,

    SAY_GURGLL_ARRIVAL          = 0,        // 36502, emote

    POINT_GURGLL_STEP           = 1,

    EVENT_GURGLL_BOARD_CHECK    = 1,
    EVENT_GURGLL_START,
    EVENT_GURGLL_STUCK,
    EVENT_GURGLL_SET_DOWN,
    EVENT_GURGLL_QUEST_CHECK,
};

// 36531 - Gurgll the Tracking Turtle (14345 Wash Out)
// Sourced: Ergll puts the player on the turtle at once (Wowhead 2010-11-25); the ride lasts around four minutes
// (2011-01-07); a button lets the rider leave (wiki, 2012-02-02); on arrival Gurgll "makes a heavy snort as he sniffs and
// nibbles at Sorata's clothes" (broadcast 36502) and despawns (wiki); a fast turtle on a roundabout way (wiki Wash_Out).
// DB2 7.3.5: Ergll's 69943 makes the player cast 68911, which summons 36531 for 600 s through SummonProperties 1201
// (Control 4, vehicle: the summoner is seated at once, Spell::EffectSummonType, only when the template has a VehicleId);
// vehicle 526 has one seat, 6066 (flags 0x4210800F: can be left, gives no control).
// Ours: the exact road and the speed. No sniff, TDB or TCPP row has Gurgll's path; it was laid on MoP from the height,
// liquid and collision maps (into the sea off Ergll's beach, round the Arkkoran point, ashore, up the slope behind the
// ruins and west over the plateau, ending 4 yd short of Sorata) and is kept in `waypoints` (path 36531) with the speed in
// creature_template.speed_run (12 yd/s), so both can be changed without a build: about 2,600 yd in 3 min 40 s. Also ours:
// the 2 s before he sets off, the 3 s at Sorata, that nothing on the road fights the turtle or his rider, and that a rider
// who abandons the quest is set down.
// What the player sees: he is on the turtle's back the moment he accepts Wash Out; two seconds later Gurgll walks off the
// beach into the sea, swims round the point, comes ashore and climbs to Sorata Firespinner in the Ruins of Nordressa.
// There he turns to her, snorts and nibbles at her clothes (emote), sets the rider down and is gone. Leaving the seat
// earlier (the leave button, death, logout, a teleport) makes the turtle vanish where he is; the quest never needed him.
// Legion: the summon is the player's minion (Map::SummonCreature, vehicle category) and takes his faction after this hook;
// the core also removes it shortly after its owner leaves the seat. The road is driven one leg at a time (MovePoint), never
// as one spline (a 2,600 yd spline would wrap: offsets are packed in +-256 yd).
struct npc_azshara_gurgll : public ScriptedAI
{
    npc_azshara_gurgll(Creature* creature) : ScriptedAI(creature) { }

    void IsSummonedBy(Unit* /*summoner*/) override
    {
        // Level 1 and of the rider's faction: without this the first crab on the beach would start a fight
        me->SetReactState(REACT_PASSIVE);
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);
        me->SetWalk(false);

        _events.Reset();
        _events.ScheduleEvent(EVENT_GURGLL_BOARD_CHECK, 5s);
    }

    void MoveInLineOfSight(Unit* /*who*/) override { }
    void AttackStart(Unit* /*who*/) override { }
    void EnterEvadeMode() override { }

    void PassengerBoarded(Unit* passenger, int8 /*seatId*/, bool apply) override
    {
        Player* player = passenger->ToPlayer();
        if (!player)
            return;

        if (apply)
        {
            if (_ended || !_riderGUID.IsEmpty())
                return;

            _riderGUID = player->GetGUID();

            // Nothing on the road picks a fight with the rider (ours: a creature cannot attack a unit immune to NPCs).
            // Given back the moment he leaves the seat, whatever the reason, and only if the ride set it.
            if (!player->HasFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_NPC))
            {
                player->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_NPC);
                _shielded = true;
            }

            _events.ScheduleEvent(EVENT_GURGLL_START, 2s);
            _events.ScheduleEvent(EVENT_GURGLL_QUEST_CHECK, 1s);
            return;
        }

        if (player->GetGUID() != _riderGUID)
            return;

        if (_shielded)
            player->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_NPC);
        _shielded = false;

        // The rider left (or was set down): the turtle goes
        End();
    }

    void UpdateAI(uint32 diff) override
    {
        if (_ended)
            return;

        _events.Update(diff);
        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_GURGLL_BOARD_CHECK:
                    // The summoner was never seated (his ride spell failed): no turtle is left standing on the beach
                    if (_riderGUID.IsEmpty())
                        End();
                    break;
                case EVENT_GURGLL_START:
                    if (GetRider())
                        Start();
                    else
                        End();
                    break;
                case EVENT_GURGLL_STUCK:
                    if (_arrived)
                        break;
                    if (!_retried)
                    {
                        _retried = true;
                        TC_LOG_ERROR("scripts", "npc_azshara_gurgll: no arrival at point %u of the road, retrying in a straight line", uint32(_next + 1));
                        MoveNext(false);
                    }
                    else
                    {
                        TC_LOG_ERROR("scripts", "npc_azshara_gurgll: stuck before point %u of the road, the ride ends here", uint32(_next + 1));
                        SetDown();
                    }
                    break;
                case EVENT_GURGLL_SET_DOWN:
                    SetDown();
                    break;
                case EVENT_GURGLL_QUEST_CHECK:
                    // Abandoned on the way: the status is COMPLETE from accept (no objectives), NONE once it is dropped
                    if (Player* player = GetRider())
                        if (player->GetQuestStatus(QUEST_WASH_OUT) == QUEST_STATUS_NONE)
                        {
                            SetDown();
                            break;
                        }
                    _events.ScheduleEvent(EVENT_GURGLL_QUEST_CHECK, 1s);
                    break;
                default:
                    break;
            }
            if (_ended)
                return;
        }
    }

    void MovementInform(uint32 type, uint32 id) override
    {
        if (type != POINT_MOTION_TYPE || id != POINT_GURGLL_STEP || _ended || _arrived || _road.empty())
            return;

        ++_next;
        _retried = false;
        MoveNext(true);
    }

private:
    void Start()
    {
        WPPath const* path = sSmartWaypointMgr->GetPath(me->GetEntry());
        if (!path || path->empty())
        {
            TC_LOG_ERROR("scripts", "npc_azshara_gurgll: no `waypoints` path %u, the ride ends where it began", me->GetEntry());
            SetDown();
            return;
        }

        _road.clear();
        for (uint32 id = 1; id <= path->size(); ++id)
        {
            auto itr = path->find(id);
            if (itr == path->end())
                break;
            _road.emplace_back(itr->second->x, itr->second->y, itr->second->z);
        }

        _next = 0;
        MoveNext(true);
    }

    void MoveNext(bool findPath)
    {
        _events.CancelEvent(EVENT_GURGLL_STUCK);

        if (_next >= _road.size())
        {
            Arrive();
            return;
        }

        Position const& point = _road[_next];

        // He swims as fast as he runs (Creature::InitEntry gives every creature swim rate 1.0), set before every leg
        // because Unit::UpdateSpeed puts the rate back
        if (float swimBase = me->GetSpeed(MOVE_SWIM) / std::max(me->GetSpeedRate(MOVE_SWIM), 0.01f))
            me->SetSpeed(MOVE_SWIM, me->GetSpeed(MOVE_RUN) / swimBase);

        // A leg between two points in the water is swum in a straight line at the waypoint's depth: path finding would
        // send him along the sea bed in the shallows (the navmesh lies on the terrain)
        bool swimLeg = _next > 0 && IsWaterPoint(_road[_next - 1]) && IsWaterPoint(point);
        me->GetMotionMaster()->MovePoint(POINT_GURGLL_STEP, point, findPath && !swimLeg);

        // A leg that never reports its end is retried once in a straight line, then the ride ends where it stands
        float speed = std::max(me->GetSpeed(MOVE_RUN), 1.0f);
        _events.ScheduleEvent(EVENT_GURGLL_STUCK, uint32(me->GetExactDist(&point) / speed * IN_MILLISECONDS) + 10 * IN_MILLISECONDS);
    }

    // The swimming points lie 1 yd under the surface; the two on the waterline stand on the sea bed. A position below the
    // ground counts as dry, so the point is tested half a yard higher
    bool IsWaterPoint(Position const& point) const
    {
        return me->GetMap()->IsInWater(point.GetPositionX(), point.GetPositionY(), point.GetPositionZ() + 0.5f);
    }

    void Arrive()
    {
        _arrived = true;
        if (Creature* sorata = me->FindNearestCreature(NPC_SORATA_FIRESPINNER, 30.0f))
            me->SetFacingToObject(sorata);
        Talk(SAY_GURGLL_ARRIVAL);
        _events.ScheduleEvent(EVENT_GURGLL_SET_DOWN, 3s);
    }

    Player* GetRider() const
    {
        if (Player* player = ObjectAccessor::GetPlayer(*me, _riderGUID))
            if (player->GetVehicleBase() == me)
                return player;
        return nullptr;
    }

    // Sets the rider down beside the turtle; PassengerBoarded(false) then gives his flag back and ends the ride
    void SetDown()
    {
        if (Player* player = GetRider())
            player->ExitVehicle();
        End();
    }

    void End()
    {
        if (_ended)
            return;
        _ended = true;
        _events.Reset();
        me->GetMotionMaster()->Clear();
        me->GetMotionMaster()->MoveIdle();
        me->DespawnOrUnsummon(500);
    }

    EventMap _events;
    ObjectGuid _riderGUID;
    std::vector<Position> _road;
    size_t _next = 0;
    bool _shielded = false;
    bool _retried = false;
    bool _arrived = false;
    bool _ended = false;
};

// --- end S-B1 ---

// --- S-B2a: Xylem's trials - the portals (shared base of the four trials), 14296 Watch Your Step, 14300 The Trial of Fire ---
// Ported from MoP 5.4.8's zone_azshara_b2.cpp (final state of). Its comments mark what
// is sourced and what is ours; the Legion points are marked "Legion". Everything lives in namespace XylemTrials: the frost and
// shadow trials (section S-B2b) reopen it below this block and use IsTrialTarget, WhisperTrialInstructions and
// spell_azshara_trial_stack_credit (bind 68189 / 69862 to it in spell_script_names; its table already knows both).

#include "GameObject.h"
#include "GameObjectAI.h"
#include "MoveSpline.h"
#include "SpellAuras.h"
#include "QuestDef.h"
#include "WorldSession.h"
#include <map>
#include <mutex>
#include <set>

namespace XylemTrials
{
enum XylemTrialsP
{
    // Portal stones and portals at the summit
    SPELL_SEE_SHADOW_PORTAL             = 68694,
    SPELL_SEE_FIRE_PORTAL               = 68695,
    SPELL_SEE_FROST_PORTAL              = 68696,

    GO_GRIM_INTENTION                   = 195364,   // shadow portal, seen with 68694 (invisibility type 7)
    GO_BURNING_DETERMINATION            = 195678,   // fire portal, seen with 68695 (type 8)
    GO_ICY_MORALITY                     = 195680,   // frost portal, seen with 68696 (type 9)

    AREA_TRIAL_OF_FIRE                  = 4799,
    AREA_TRIAL_OF_SHADOW                = 4800,
    AREA_ARCANE_PINNACLE                = 4801,
    AREA_TRIAL_OF_FROST                 = 5333,

    NPC_IMAGE_OF_XYLEM_BASE             = 36334,
    NPC_IMAGE_OF_XYLEM_FIRE             = 36335,
    NPC_IMAGE_OF_XYLEM_FROST            = 36336,
    NPC_IMAGE_OF_XYLEM_SHADOW           = 36337,
    NPC_IMAGE_OF_XYLEM_SUMMIT           = 36361,
    NPC_ZOEY_WIZZLESPARK                = 36365,

    // The trials' counters and the credit each one's last stack gives
    SPELL_FIRE_DANCING                  = 66212,
    SPELL_ESSENCE_OF_ICE                = 68189,
    SPELL_SHADOW_BAIT                   = 69862,
    SPELL_FIRE_PUZZLE_CREDIT            = 68648,
    SPELL_FROST_PUZZLE_CREDIT           = 68649,
    SPELL_SHADOW_PUZZLE_CREDIT          = 68651,

    // The Images' instruction lines (creature_text groups, boss whispers)
    TRIAL_INSTRUCTION_FIRST_DELAY       = 1500,
    TRIAL_INSTRUCTION_INTERVAL          = 6000
};

// A living player in the world who is not a game master
static bool IsTrialTarget(Player const* player)
{
    return player && player->IsInWorld() && player->IsAlive() && !player->isGameMaster();
}

// The instruction lines of a trial ("a series of warnings flash across the screen", broadcast texts 50209-50232): the trial's
// Image whispers them to one player, one line every six seconds. Each line looks its speaker up again, so a player who has left
// hears no more of them. When they are said is ours: nothing describes it.
// Legion: the lines are queued on the player (Unit::AddDelayedEvent, run in his own update on the map thread) and go with him.
static void WhisperTrialInstructions(Player* player, uint32 speakerEntry, uint8 firstGroup, uint8 count, uint32 areaId)
{
    for (uint8 i = 0; i < count; ++i)
    {
        uint8 group = firstGroup + i;
        player->AddDelayedEvent(TRIAL_INSTRUCTION_FIRST_DELAY + i * TRIAL_INSTRUCTION_INTERVAL, [player, speakerEntry, group, areaId]()
        {
            if (!player->IsInWorld() || !player->GetSession() || player->GetSession()->PlayerLogout() || player->GetAreaId() != areaId)
                return;

            if (Creature* speaker = player->FindNearestCreature(speakerEntry, 150.0f))
                sCreatureTextMgr->SendChat(speaker, group, player->GetGUID());
        });
    }
}

// 68694 - See Shadow Portal, 68695 - See Fire Portal, 68696 - See Frost Portal
// The portal stones. Three portals stand on one spot at the summit, each seen only with its own stone's detection; effects 1
// and 2 of each spell name the other two, which a new stone takes away: "click the different stones and the portal will change
// colors appropriately"
class spell_azshara_see_trial_portal : public SpellScript
{
    PrepareSpellScript(spell_azshara_see_trial_portal);

    void HandleAfterHit()
    {
        Unit* target = GetHitUnit();
        if (!target)
            return;

        for (uint32 spellId : { SPELL_SEE_SHADOW_PORTAL, SPELL_SEE_FIRE_PORTAL, SPELL_SEE_FROST_PORTAL })
            if (spellId != GetSpellInfo()->Id)
                target->RemoveAurasDueToSpell(spellId);
    }

    void Register() override
    {
        AfterHit += SpellHitFn(spell_azshara_see_trial_portal::HandleAfterHit);
    }
};

// 195364 Grim Intention, 195678 Burning Determination, 195680 Icy Morality
// The three trial portals on one spot. On MoP their invisibility came from gameobject_addon; Legion has no such table, so the
// object's own invisibility is set here: the type its stone's aura detects (68694 / 68695 / 68696: misc 7 / 8 / 9, amount 1000),
// strength 1. A player without that detection does not see the portal and so cannot click it (WorldObject::
// CanDetectInvisibilityOf takes an object's m_invisibility whatever its type; zone_frostfire_ridge.cpp does the same).
struct go_azshara_trial_portal : public GameObjectAI
{
    go_azshara_trial_portal(GameObject* go) : GameObjectAI(go) { }

    void InitializeAI() override
    {
        InvisibilityType type;
        switch (go->GetEntry())
        {
            case GO_GRIM_INTENTION:         type = INVISIBILITY_UNK7; break;
            case GO_BURNING_DETERMINATION:  type = INVISIBILITY_UNK8; break;
            case GO_ICY_MORALITY:           type = INVISIBILITY_UNK9; break;
            default:
                return;
        }

        go->m_invisibility.AddFlag(type);
        go->m_invisibility.SetValue(type, 1);
    }
};

// 66212 - Fire Dancing, 68189 - Essence of Ice, 69862 - Shadow Bait
// The three trials' counters. The stack that fills the aura (CumulativeAura 10 / 20 / 20 in the 7.3.5 DB2) makes its owner
// cast the trial's credit spell (the value of the aura's dummy effect: 68648 / 68649 / 68651), once.
// Legion: the table below replaces MoP's reading of StackAmount and of effect 0's value
class spell_azshara_trial_stack_credit : public SpellScript
{
    PrepareSpellScript(spell_azshara_trial_stack_credit);

    struct TrialCounter
    {
        uint32 counterSpell;
        uint32 stacksNeeded;
        uint32 creditSpell;
    };

    static TrialCounter const* FindCounter(uint32 spellId)
    {
        static TrialCounter const counters[] =
        {
            { SPELL_FIRE_DANCING,   10, SPELL_FIRE_PUZZLE_CREDIT },
            { SPELL_ESSENCE_OF_ICE, 20, SPELL_FROST_PUZZLE_CREDIT },
            { SPELL_SHADOW_BAIT,    20, SPELL_SHADOW_PUZZLE_CREDIT }
        };

        for (TrialCounter const& counter : counters)
            if (counter.counterSpell == spellId)
                return &counter;

        return nullptr;
    }

    uint32 StacksOf(Unit* target)
    {
        return target ? target->GetAuraCount(GetSpellInfo()->Id) : 0;
    }

    void HandleBeforeHit()
    {
        if (Unit* target = GetHitUnit())
            _stacksBefore[target->GetGUID()] = StacksOf(target);
    }

    void HandleAfterHit()
    {
        Unit* target = GetHitUnit();
        TrialCounter const* counter = FindCounter(GetSpellInfo()->Id);
        if (!target || !target->IsPlayer() || !counter)
            return;

        if (StacksOf(target) < counter->stacksNeeded || _stacksBefore[target->GetGUID()] >= counter->stacksNeeded)
            return;

        target->CastSpell(target, counter->creditSpell, true);
    }

    void Register() override
    {
        BeforeHit += SpellHitFn(spell_azshara_trial_stack_credit::HandleBeforeHit);
        AfterHit += SpellHitFn(spell_azshara_trial_stack_credit::HandleAfterHit);
    }

    std::map<ObjectGuid, uint32> _stacksBefore;
};



// 14296 Watch Your Step

enum XylemTrialsClimb
{
    QUEST_WATCH_YOUR_STEP               = 14296,
    SPELL_ENERGIZED                     = 68613,
    SPELL_ARCANE_DETONATION_TRIGGER     = 68606,
    SPELL_ARCANE_DETONATION             = 68602,
    SPELL_ARCANE_PUZZLE_CREDIT_FORCE    = 68681,
    NPC_ARCANE_DETONATION               = 36295,
    GO_LATENT_ENERGY                    = 195367,
    GO_LATENT_ENERGY_2                  = 196407,
    SPAWN_ARCANE_CREDIT_BUNNY_SUMMIT    = 147002509,
    ENERGIZED_STACKS_NEEDED             = 6,
    ENERGY_PAD_ARMING_MIN               = 800,
    ENERGY_PAD_ARMING_MAX               = 2600,     // Legion's trap catches 1.0-2.3 s apart (see spell_azshara_energy_jump)
    ARCANE_DETONATION_LIFETIME          = 4500,
    TEXT_SUMMIT_CONGRATULATION          = 0
};

struct EnergyPadLanding
{
    uint64 padSpawnId;
    float x, y, z;
    float arc;
};

// Where each Latent Energy pad throws the player: onto the ledge of the next pad, 12 to 26 yd short of it, with that ledge's
// Energy Conduit on the way ("the conduits are stationary on some of the platform between where you land and where you take
// off", "keep running toward the next jump pad and click the conduits on the way"). The points are ours (no source gives
// them): level ground for 3 yd around, a walk to the pad without a step, the conduit 5 to 8 yd ahead and within 4 yd of the
// straight line. The order is ours too: the twelve pads alternate between the two templates (195367 casts Energy Jump, 196407
// Energy Jump 2) and wind once and three quarters round the pinnacle. Pad 25960513 stands on a slope with no level ground at
// its height within 30 yd: its landing is the gentlest spot beside it (28 degrees), 3.4 yd from the pad. Heights are the
// terrain's; arc is the top of the flight above the straight line, the least that clears the terrain by 1.5 yd.
// Legion: keyed by the Legion spawn of each pad (MoP spawn in the comment); the water pad 35183 is Legion's own sniffed row
static EnergyPadLanding const energyPadLandings[] =
{
    { 35183,    4840.95f, -6441.34f,  19.7f, 17.0f }, // MoP 183663, in the water -> the first ledge: the Image, conduit 35098, 32 yd to pad 25960507
    { 25960507, 4853.96f, -6502.41f,  26.3f, 12.0f }, // MoP 183662 -> conduit 35120 -> pad 25960514 (16 yd)
    { 25960514, 4894.67f, -6541.92f,  32.1f, 11.0f }, // MoP 183664 -> pad 25960508 (15 yd)
    { 25960508, 4944.67f, -6545.52f,  38.1f, 12.0f }, // MoP 183665 -> conduit 35122 -> pad 25960512 (26 yd)
    { 25960512, 4991.37f, -6496.10f,  63.4f, 20.0f }, // MoP 183655 -> pad 25960504 (16 yd)
    { 25960504, 4992.52f, -6439.27f,  83.3f, 17.0f }, // MoP 183659 -> conduit 35100 -> pad 25960511 (21 yd)
    { 25960511, 4932.40f, -6406.51f,  89.2f, 12.0f }, // MoP 183654 -> pad 25960505 (14 yd)
    { 25960505, 4902.54f, -6434.17f, 121.2f, 22.0f }, // MoP 183660 -> the slope beside pad 25960513 (3.4 yd)
    { 25960513, 4886.25f, -6471.94f, 108.6f, 14.0f }, // MoP 183656 -> conduit 35099 -> pad 25960506 (15 yd)
    { 25960506, 4935.55f, -6503.29f, 121.6f, 17.0f }, // MoP 183661 -> pad 25960510 (12 yd)
    { 25960510, 4971.07f, -6474.85f, 134.3f, 14.0f }, // MoP 183653 -> conduit 35123 -> pad 25960509 (15 yd)
    { 25960509, 4940.07f, -6458.68f, 161.0f, 19.0f }  // MoP 183666 -> the summit, beside Xylem's Image
};

// 66860 - Energy Jump, 68583 - Energy Jump 2
// Cast by the player a Latent Energy pad caught (the pad is a trap: every second it makes the nearest player within its reach
// cast this). The jump's destination is "a nearby entry" with nothing to say which; Legion lands it on the pad's trigger
// (Spell::SelectImplicitNearbyTargets takes the explicit unit target, EffectForceCast sets the trigger), a hop on the spot:
// the pad he stands on names the landing instead.
// "Pause next to or on them, it takes them just a sec to activate"; "running over it wrecked it": a pad's catch only arms it
// for the players standing on it, and its next catch, a second later, throws those it had armed. Everybody within the pad's
// 3 yd is taken at each catch, not only the nearest player the trap picked, so that several climbers on one pad are armed
// and thrown together. The trap's own one second arming (startDelay) is applied by the core to owned traps only
// Legion: the trap's cooldown is counted in whole seconds (GameObject.cpp:583/670, GameTime): with cooldown 1 the pad
// catches again when the clock reaches the second after next, 1.0-2.0 s after the arming catch, every later catch about
// 2 s apart, plus the 200 ms object update step (GameObject.cpp:434-436). The window takes all of these (0.8-2.6 s), so a
// climber who stops on a pad is thrown at its next catch.
class spell_azshara_energy_jump : public SpellScript
{
    PrepareSpellScript(spell_azshara_energy_jump);

    struct ArmedPad
    {
        uint64 padSpawnId;
        uint32 time;
    };

    // Was this player armed by the same pad at its last catch? If not he is armed now.
    // Legion: a map's objects can be updated by several threads (Map.cpp's object updater), so the table is locked
    static bool IsArmed(Unit const* climber, uint64 padSpawnId)
    {
        static std::map<ObjectGuid, ArmedPad> armed;
        static std::mutex armedLock;
        std::lock_guard<std::mutex> guard(armedLock);

        uint32 now = getMSTime();
        std::map<ObjectGuid, ArmedPad>::iterator itr = armed.find(climber->GetGUID());
        if (itr != armed.end() && itr->second.padSpawnId == padSpawnId)
        {
            uint32 waited = getMSTimeDiff(itr->second.time, now);
            if (waited < ENERGY_PAD_ARMING_MIN)
                return false;

            if (waited <= ENERGY_PAD_ARMING_MAX)
            {
                armed.erase(itr);
                return true;
            }
        }

        if (armed.size() > 200)
            armed.clear();

        armed[climber->GetGUID()] = { padSpawnId, now };
        return false;
    }

    void HandleJump(SpellEffIndex effIndex)
    {
        PreventHitDefaultEffect(effIndex);

        Unit* caster = GetCaster();

        GameObject* pad = nullptr;
        for (uint32 entry : { GO_LATENT_ENERGY, GO_LATENT_ENERGY_2 })
            if (GameObject* go = caster->FindNearestGameObject(entry, 8.0f))
                if (!pad || caster->GetExactDistSq(go) < caster->GetExactDistSq(pad))
                    pad = go;

        if (!pad)
            return;

        EnergyPadLanding const* landing = nullptr;
        for (EnergyPadLanding const& candidate : energyPadLandings)
            if (candidate.padSpawnId == pad->GetDBTableGUIDLow())
                landing = &candidate;

        if (!landing)
            return;

        std::list<Player*> climbers;
        caster->GetPlayerListInGrid(climbers, 8.0f);
        for (Player* climber : climbers)
        {
            if (!IsTrialTarget(climber) || climber->isInFlight() || !climber->movespline->Finalized() || climber->GetExactDist(pad) > 3.0f)
                continue;

            if (!IsArmed(climber, landing->padSpawnId))
                continue;

            // About two seconds in the air
            float dist = climber->GetExactDist2d(landing->x, landing->y);
            float speedXY = std::max(15.0f, std::min(dist / 2.0f, 35.0f));
            float speedZ = std::sqrt(2.0f * float(Movement::gravity) * landing->arc);
            climber->GetMotionMaster()->MoveJump(Position(landing->x, landing->y, landing->z), speedXY, speedZ);
        }
    }

    void Register() override
    {
        OnEffectLaunch += SpellEffectFn(spell_azshara_energy_jump::HandleJump, EFFECT_0, SPELL_EFFECT_JUMP_DEST);
    }
};

// 68612 - Arcane Detonation Targetting
// Every 5 s from each Arcane Detonation Bunny, at the players within 30 yd: the bunny sends a missile (68606) to where each one
// stands, and an Arcane Detonation (68601) appears there. One orb for each climber at each pulse; an orb is gone before the
// next pulse (npc_azshara_arcane_detonation), so a bunny never has more of them than it has climbers.
// Legion: 68612 has a missile speed and the bunny is friendly (faction 35); Spell.cpp evades only negative spells there, and
// this dummy is positive (SpellInfo::_IsPositiveEffect)
class spell_azshara_arcane_detonation_targetting : public SpellScript
{
    PrepareSpellScript(spell_azshara_arcane_detonation_targetting);

    void FilterTargets(std::list<WorldObject*>& targets)
    {
        targets.remove_if([](WorldObject* target) { return !IsTrialTarget(target->ToPlayer()); });
    }

    void HandleDummy(SpellEffIndex /*effIndex*/)
    {
        if (Unit* target = GetHitUnit())
            GetCaster()->CastSpell(target, SPELL_ARCANE_DETONATION_TRIGGER, true);
    }

    void Register() override
    {
        OnObjectAreaTargetSelect += SpellObjectAreaTargetSelectFn(spell_azshara_arcane_detonation_targetting::FilterTargets, EFFECT_0, TARGET_UNIT_SRC_AREA_ENTRY);
        OnEffectHitTarget += SpellEffectFn(spell_azshara_arcane_detonation_targetting::HandleDummy, EFFECT_0, SPELL_EFFECT_DUMMY);
    }
};

// 36295 - Arcane Detonation
// The orb that falls where a climber stood. It only waits: its aura 67921 pulses every 2 s (below). Ours: an orb that caught
// nobody on its second pulse is gone after 4.5 s instead of the summon's 60 s. The landing spots are the same for everybody,
// and an orb left lying on one would blast the next climber as he touched down, which no source describes.
// Legion: the lifetime is counted by the AI itself (IsSummonedBy runs only when the summoner is still there)
struct npc_azshara_arcane_detonation : public ScriptedAI
{
    npc_azshara_arcane_detonation(Creature* creature) : ScriptedAI(creature), _lifetime(ARCANE_DETONATION_LIFETIME) { }

    void Reset() override
    {
        me->SetReactState(REACT_PASSIVE);
    }

    void AttackStart(Unit* /*who*/) override { }
    void MoveInLineOfSight(Unit* /*who*/) override { }
    void EnterEvadeMode() override { }

    void DamageTaken(Unit* /*attacker*/, uint32& damage, DamageEffectType /*dmgType*/) override
    {
        damage = 0;
    }

    void UpdateAI(uint32 diff) override
    {
        if (!_lifetime)
            return;

        if (_lifetime > diff)
        {
            _lifetime -= diff;
            return;
        }

        _lifetime = 0;
        me->DespawnOrUnsummon();
    }

private:
    uint32 _lifetime;
};

// 67926 - Arcane Detection Pulse
// Every 2 s from an Arcane Detonation: a player within 10 yd sets it off (68602), once, and it is gone. The 2 s are the time a
// climber has to move on. The pulse's own targets are every unit within 10 yd (an area of "entries"; the conditions table
// narrows it to players): the script looks for a living player who is not a game master itself.
// The same pulse is the Arcane Charge's (35762, Renewable Resource 14250), which looks for Balboa and must never go off on a
// player: only the trial's orb is handled here
class spell_azshara_arcane_detection_pulse : public SpellScript
{
    PrepareSpellScript(spell_azshara_arcane_detection_pulse);

    void HandleAfterCast()
    {
        Creature* caster = GetCaster()->ToCreature();
        if (!caster || caster->GetEntry() != NPC_ARCANE_DETONATION || !caster->IsAlive())
            return;

        std::list<Player*> players;
        caster->GetPlayerListInGrid(players, 10.0f);
        for (Player* player : players)
        {
            if (!IsTrialTarget(player))
                continue;

            caster->CastSpell(caster, SPELL_ARCANE_DETONATION, true);
            caster->DespawnOrUnsummon(500);
            return;
        }
    }

    void Register() override
    {
        AfterCast += SpellCastFn(spell_azshara_arcane_detection_pulse::HandleAfterCast);
    }
};

// 68602 - Arcane Detonation
// 47 to 52 damage, a knockback (24 / 18) and 20 s of safe fall for whoever is within 8 yd: "hurl you into the waters below".
// All three effects take every unit within 8 yd (an area of "entries", which looks at no faction): pets, other orbs and game
// masters too. The conditions table narrows it to players; the living players in reach are taken by hand here
class spell_azshara_arcane_detonation : public SpellScript
{
    PrepareSpellScript(spell_azshara_arcane_detonation);

    void SelectPlayers(std::list<WorldObject*>& targets)
    {
        targets.clear();

        std::list<Player*> players;
        GetCaster()->GetPlayerListInGrid(players, 8.0f);
        for (Player* player : players)
            if (IsTrialTarget(player))
                targets.push_back(player);
    }

    void Register() override
    {
        OnObjectAreaTargetSelect += SpellObjectAreaTargetSelectFn(spell_azshara_arcane_detonation::SelectPlayers, EFFECT_0, TARGET_UNIT_DEST_AREA_ENTRY);
        OnObjectAreaTargetSelect += SpellObjectAreaTargetSelectFn(spell_azshara_arcane_detonation::SelectPlayers, EFFECT_1, TARGET_UNIT_DEST_AREA_ENTRY);
        OnObjectAreaTargetSelect += SpellObjectAreaTargetSelectFn(spell_azshara_arcane_detonation::SelectPlayers, EFFECT_2, TARGET_UNIT_DEST_AREA_ENTRY);
    }
};

// Standing at the top with all six charges and the quest still open: not flying, not falling and not still in the last pad's
// arc ("didn't turn yellow until I actually landed")
static bool HasFinishedTheClimb(Player const* player)
{
    return IsTrialTarget(player)
        && player->GetQuestStatus(QUEST_WATCH_YOUR_STEP) == QUEST_STATUS_INCOMPLETE
        && player->GetAuraCount(SPELL_ENERGIZED) >= ENERGIZED_STACKS_NEEDED
        && !player->IsFlying() && !player->IsFalling() && player->movespline->Finalized();
}

// 36408 - Arcane Credit Bunny
// Four stand at the summit. Three are the glow of the portal stones; the one beside Xylem's Image (spawn 147002509, MoP
// 311456) is the end of the climb: once a second it casts 68681 while somebody within 20 yd has earned it (the second is ours)
struct npc_azshara_arcane_credit_bunny : public ScriptedAI
{
    npc_azshara_arcane_credit_bunny(Creature* creature) : ScriptedAI(creature), _timer(1 * IN_MILLISECONDS) { }

    void Reset() override
    {
        me->SetReactState(REACT_PASSIVE);
    }

    void AttackStart(Unit* /*who*/) override { }
    void MoveInLineOfSight(Unit* /*who*/) override { }

    void UpdateAI(uint32 diff) override
    {
        if (me->GetDBTableGUIDLow() != SPAWN_ARCANE_CREDIT_BUNNY_SUMMIT)
            return;

        if (_timer > diff)
        {
            _timer -= diff;
            return;
        }

        _timer = 1 * IN_MILLISECONDS;

        std::list<Player*> players;
        me->GetPlayerListInGrid(players, 20.0f);
        for (Player* player : players)
        {
            if (HasFinishedTheClimb(player))
            {
                me->CastSpell(me, SPELL_ARCANE_PUZZLE_CREDIT_FORCE, true);
                return;
            }
        }
    }

private:
    uint32 _timer;
};

// 68681 - Arcane Puzzle Credit Forcecast
// Makes the players within 20 yd of the summit bunny cast 68650 (credit) on themselves. The credit spell carries no check of its
// own: only those who landed at the top with six charges of Energized are let through. Zoey, then Xylem's Image congratulate
// the climber by name (Legion: said aloud as their creature_text rows are, not to him alone as on MoP)
class spell_azshara_arcane_puzzle_credit_forcecast : public SpellScript
{
    PrepareSpellScript(spell_azshara_arcane_puzzle_credit_forcecast);

    void FilterTargets(std::list<WorldObject*>& targets)
    {
        targets.remove_if([](WorldObject* target) { return !HasFinishedTheClimb(target->ToPlayer()); });
    }

    void HandleForceCast(SpellEffIndex /*effIndex*/)
    {
        Player* player = GetHitPlayer();
        if (!player)
            return;

        if (Creature* zoey = player->FindNearestCreature(NPC_ZOEY_WIZZLESPARK, 50.0f))
            zoey->AI()->Talk(TEXT_SUMMIT_CONGRATULATION, player->GetGUID());

        player->AddDelayedEvent(3 * IN_MILLISECONDS, [player]()
        {
            if (!player->IsInWorld() || !player->GetSession() || player->GetSession()->PlayerLogout())
                return;

            if (Creature* xylem = player->FindNearestCreature(NPC_IMAGE_OF_XYLEM_SUMMIT, 50.0f))
                xylem->AI()->Talk(TEXT_SUMMIT_CONGRATULATION, player->GetGUID());
        });
    }

    void Register() override
    {
        OnObjectAreaTargetSelect += SpellObjectAreaTargetSelectFn(spell_azshara_arcane_puzzle_credit_forcecast::FilterTargets, EFFECT_0, TARGET_UNIT_SRC_AREA_ENTRY);
        OnEffectHitTarget += SpellEffectFn(spell_azshara_arcane_puzzle_credit_forcecast::HandleForceCast, EFFECT_0, SPELL_EFFECT_FORCE_CAST);
    }
};

// 14296 - Watch Your Step
// Taken from the Image at the foot of the pinnacle, who then explains the climb (broadcast texts 50228-50232).
// Legion: quest_template_addon has no ScriptName; the PlayerScript hook runs for every accept with a giver, a shared one too
class player_azshara_watch_your_step : public PlayerScript
{
public:
    player_azshara_watch_your_step() : PlayerScript("player_azshara_watch_your_step") { }

    void OnQuestAccept(Player* player, Quest const* quest) override
    {
        if (quest->GetQuestId() == QUEST_WATCH_YOUR_STEP && player->GetAreaId() == AREA_ARCANE_PINNACLE)
            WhisperTrialInstructions(player, NPC_IMAGE_OF_XYLEM_BASE, 0, 5, AREA_ARCANE_PINNACLE);
    }
};

// 14300 The Trial of Fire

enum XylemTrialsFire
{
    SPELL_PRE_STRIKE                    = 66189,
    SPELL_FLAME_STRIKE                  = 66190,
    SPELL_ACTIVATION_TRIGGER            = 66194,
    SPELL_FIZZLE                        = 66222,
    NPC_FIRE_PILLAR_BUNNY               = 34773,
    NPC_FIRE_PILLAR_CONTROLLER          = 34774,
    NPC_DARWIN                          = 36368,
    FIRE_PULSE_INTERVAL                 = 4500,
    FIRE_FIRST_PULSE                    = 4000,
    FIRE_DARWIN_DELAY                   = 1000,
    FIRE_GLOWING_MIN                    = 7,
    FIRE_GLOWING_MAX                    = 9,
    FIRE_IDLE_RUNES                     = 3
};

template <class T>
static void ShuffleFireRunes(std::vector<T>& items)
{
    for (uint32 i = items.size(); i > 1; --i)
        std::swap(items[i - 1], items[urand(0, i - 1)]);
}

// 34774 - Fire Pillar Controller Bunny
// Runs the field of fifteen fire runes (Fire Pillar Bunny 34773) while a player is on the platform, with the trial's own
// spells (the DB2 block 66187-66222; achievement 5448 counts hits of 66212 and starts over on a hit of 66190).
// A rune that is going to burst glows for four seconds (66189 Pre Strike). Every 4.5 s comes the burst: most of the glowing
// runes strike (66190 Flame Strike: 87 to 102 fire damage within 5 yd) and each of those sends bolts (66194 Activation
// Trigger, a missile that reaches the runes within 12 yd) to one or more of the runes beside it, which glow in turn and
// burst next. Some of the glowing runes fizzle with black smoke instead (66222 Fizzle): no bolt goes to them at that burst,
// they do not fire in the following one, and a player who stands on one when that burst comes gains Fire Dancing (66212).
// A smoking rune goes on smoking, and giving Fire Dancing at every burst, until a bolt jumps to it: then it glows and
// bursts next ("sometimes you can even stand on the same rune as long as no fireball jumps to it"). About two runes
// smoke at a time, one at least; a smoking rune keeps on for 1.4 bursts on average before a bolt finds it. A player struck
// in two bursts running loses all his Fire Dancing ("getting hit by multiple bursts in a row will require you to start
// over", 50221); one hit costs health and the achievement only. Darwin goes to a smoking rune a second after each burst.
// Sourced: the bursts every few seconds, the bolts that name the next runes, the puffs of smoke on runes that fizzle "rather
// than burst flame" and will not fire in the following burst, "watch for one of these to happen nearby then run to it, stand on
// it as the others burst" (broadcast texts 50216-50220, Wowhead 14300 2010-07-08), Darwin (2010-11-28).
// Ours: the 4.5 s (the four seconds of the glow plus the bolt's flight; the smoke is kept up as long), how many runes glow
// (seven to nine if the bolts can reach as many) and smoke, "in a row" read as two consecutive bursts, Darwin's one slip in
// six, and that Fire Dancing comes with the burst: in the data Fizzle gives it at once, to whoever happens to stand on the
// rune as it starts to smoke, which rewards nobody for reading the field. Nothing throws the player: no source has it.
// Legion: the runes, the controller and Darwin stand within 30 yd of each other, so the map's object updater never runs
// them in two threads at once; the controller's sets are only touched from their updates (the runes' spells included)
struct npc_azshara_fire_pillar_controller : public ScriptedAI
{
    npc_azshara_fire_pillar_controller(Creature* creature) : ScriptedAI(creature),
        _checkTimer(1 * IN_MILLISECONDS), _pulseTimer(0), _darwinTimer(0), _running(false) { }

    void Reset() override
    {
        me->SetReactState(REACT_PASSIVE);
    }

    void AttackStart(Unit* /*who*/) override { }
    void MoveInLineOfSight(Unit* /*who*/) override { }
    void EnterEvadeMode() override { }

    bool IsBoltTarget(ObjectGuid from, ObjectGuid to) const
    {
        return _bolts.count(std::make_pair(from, to)) != 0;
    }

    // A player a Flame Strike hit. Struck at the last burst too: he starts over
    void PlayerStruck(Player* player)
    {
        _struck.insert(player->GetGUID());
        if (_struckLastBurst.count(player->GetGUID()))
            player->RemoveAurasDueToSpell(SPELL_FIRE_DANCING);
    }

    void UpdateAI(uint32 diff) override
    {
        if (_checkTimer <= diff)
        {
            _checkTimer = 1 * IN_MILLISECONDS;
            CheckPlayers();
        }
        else
            _checkTimer -= diff;

        if (!_running)
            return;

        if (_darwinTimer)
        {
            if (_darwinTimer <= diff)
            {
                _darwinTimer = 0;
                MoveDarwin();
            }
            else
                _darwinTimer -= diff;
        }

        if (_pulseTimer <= diff)
        {
            _pulseTimer = FIRE_PULSE_INTERVAL;
            Burst();
        }
        else
            _pulseTimer -= diff;
    }

private:
    void CheckPlayers()
    {
        std::list<Player*> players;
        me->GetPlayerListInGrid(players, 60.0f);

        bool present = false;
        for (Player* player : players)
        {
            if (!IsTrialTarget(player) || player->GetAreaId() != AREA_TRIAL_OF_FIRE)
                continue;

            present = true;

            // The Image explains the trial once a visit, not again after a death or a relog on the platform
            if (_instructed.insert(player->GetGUID()).second)
                WhisperTrialInstructions(player, NPC_IMAGE_OF_XYLEM_FIRE, 0, 6, AREA_TRIAL_OF_FIRE);
        }

        // A player who has left the platform (in the world, somewhere else) hears the lines again on his next visit.
        // Legion: one who is now on another map is let go too
        for (std::set<ObjectGuid>::iterator itr = _instructed.begin(); itr != _instructed.end();)
        {
            Player* player = ObjectAccessor::FindPlayer(*itr);
            if (player && player->IsInWorld() && (player->GetMapId() != me->GetMapId() || player->GetAreaId() != AREA_TRIAL_OF_FIRE))
                itr = _instructed.erase(itr);
            else
                ++itr;
        }

        // A strike puts its rune in combat with the players it burned; the runes never fight, so it is dropped at once and
        // the players can mount between bursts, as they did
        for (Creature* rune : GetRunes())
            if (rune->isInCombat())
                rune->CombatStop();

        if (!present)
        {
            _running = false;
            _glowing.clear();
            _smoking.clear();
            _bolts.clear();
            _struck.clear();
            _struckLastBurst.clear();
            _darwinTimer = 0;
            return;
        }

        if (_running)
            return;

        // A new round: the first runes glow, the first burst follows when the glow ends
        std::vector<Creature*> runes = GetRunes();
        if (runes.size() <= FIRE_IDLE_RUNES)
            return;

        Glow(runes, urand(FIRE_GLOWING_MIN, FIRE_GLOWING_MAX));

        _running = true;
        _pulseTimer = FIRE_FIRST_PULSE;
        _darwinTimer = FIRE_DARWIN_DELAY;
    }

    std::vector<Creature*> GetRunes() const
    {
        std::list<Creature*> found;
        me->GetCreatureListWithEntryInGrid(found, NPC_FIRE_PILLAR_BUNNY, 60.0f);

        std::vector<Creature*> runes;
        for (Creature* rune : found)
            if (rune->IsAlive())
                runes.push_back(rune);

        return runes;
    }

    // Without a bursting rune to send bolts (the start of a round): runes that do not smoke begin to glow by themselves
    void Glow(std::vector<Creature*> runes, uint32 count)
    {
        ShuffleFireRunes(runes);
        for (Creature* rune : runes)
        {
            if (_glowing.size() >= count || _glowing.size() + _smoking.size() + FIRE_IDLE_RUNES >= runes.size())
                break;

            if (_smoking.count(rune->GetGUID()))
                continue;

            rune->CastSpell(rune, SPELL_PRE_STRIKE, true);
            _glowing.insert(rune->GetGUID());
        }
    }

    // The smoke lasts 4 s by itself: kept up until the burst at which the rune gives Fire Dancing
    void Smoke(Creature* rune)
    {
        rune->CastSpell(rune, SPELL_FIZZLE, true);
        if (Aura* smoke = rune->GetAura(SPELL_FIZZLE))
        {
            smoke->SetMaxDuration(FIRE_PULSE_INTERVAL + 500);
            smoke->SetDuration(FIRE_PULSE_INTERVAL + 500);
        }
        _smoking.insert(rune->GetGUID());
    }

    void Burst()
    {
        std::vector<Creature*> runes = GetRunes();
        if (runes.size() <= FIRE_IDLE_RUNES)
            return;

        _struckLastBurst.swap(_struck);
        _struck.clear();

        // The smoking runes kept their word: Fire Dancing for the players standing on them
        for (Creature* rune : runes)
            if (_smoking.count(rune->GetGUID()))
                rune->CastSpell(rune, SPELL_FIRE_DANCING, true);

        std::vector<Creature*> glowing;
        for (Creature* rune : runes)
            if (_glowing.count(rune->GetGUID()))
                glowing.push_back(rune);

        // Glowing runes fizzle until three or four smoke in all (the bolts then end the smoke of one or two); one always strikes
        ShuffleFireRunes(glowing);
        uint32 smokeWanted = urand(3, 4);
        uint32 fizzles = _smoking.size() < smokeWanted ? smokeWanted - _smoking.size() : 0;
        if (fizzles + 1 > glowing.size())
            fizzles = glowing.empty() ? 0 : glowing.size() - 1;

        std::set<ObjectGuid> smokingBefore;
        smokingBefore.swap(_smoking);
        _glowing.clear();
        _bolts.clear();

        std::vector<Creature*> bursting;
        for (Creature* rune : glowing)
        {
            rune->RemoveAurasDueToSpell(SPELL_PRE_STRIKE);
            if (_smoking.size() < fizzles)
                Smoke(rune);
            else
            {
                rune->CastSpell(rune, SPELL_FLAME_STRIKE, true);
                bursting.push_back(rune);
            }
        }

        // The bolts. The runes stand on a 10.5 yd grid and a bolt reaches 12 yd: the runes beside this one, not the diagonal
        // ones. A rune that fizzled just now takes none; one that was smoking before does, and that ends its smoke
        std::vector<std::pair<Creature*, Creature*>> reach;
        for (Creature* rune : bursting)
            for (Creature* other : runes)
                if (other != rune && !_smoking.count(other->GetGUID()) && other->GetExactDist2d(rune) <= 12.0f)
                    reach.push_back(std::make_pair(rune, other));

        ShuffleFireRunes(reach);

        uint32 free = runes.size() > _smoking.size() + FIRE_IDLE_RUNES ? runes.size() - _smoking.size() - FIRE_IDLE_RUNES : 0;
        uint32 wanted = std::min<uint32>(urand(FIRE_GLOWING_MIN, FIRE_GLOWING_MAX), free);

        // "A bolt of fire will travel to one or more nearby runes": one from every bursting rune, then more until enough glow
        std::set<ObjectGuid> senders;
        for (uint32 pass = 0; pass < 2; ++pass)
        {
            for (std::pair<Creature*, Creature*> const& bolt : reach)
            {
                ObjectGuid from = bolt.first->GetGUID();
                ObjectGuid to = bolt.second->GetGUID();
                if (pass == 0 ? senders.count(from) != 0 : (_glowing.size() >= wanted || _glowing.count(to) != 0))
                    continue;

                senders.insert(from);
                _glowing.insert(to);
                _bolts.insert(std::make_pair(from, to));
            }
        }

        // The struck runes begin to glow when the bolt arrives (spell_azshara_activation_trigger)
        for (Creature* rune : bursting)
            if (senders.count(rune->GetGUID()))
                rune->CastSpell(rune, SPELL_ACTIVATION_TRIGGER, true);

        // Never a round without a burst
        if (_glowing.empty())
            Glow(runes, urand(FIRE_GLOWING_MIN, FIRE_GLOWING_MAX));

        // The runes that smoked before and took no bolt go on smoking
        for (Creature* rune : runes)
            if (smokingBefore.count(rune->GetGUID()) && !_glowing.count(rune->GetGUID()))
                Smoke(rune);

        // Never a burst without a stack to be had: a quiet rune fizzles by itself
        if (_smoking.empty())
        {
            ShuffleFireRunes(runes);
            for (Creature* rune : runes)
            {
                if (_glowing.count(rune->GetGUID()))
                    continue;

                Smoke(rune);
                break;
            }
        }

        _darwinTimer = FIRE_DARWIN_DELAY;
    }

    // "She always jumps and moves to the safe spot"; "Darwin the apprentice isn't failproof"
    void MoveDarwin()
    {
        Creature* darwin = me->FindNearestCreature(NPC_DARWIN, 80.0f);
        if (!darwin)
            return;

        std::vector<Creature*> runes = GetRunes();
        if (runes.empty())
            return;

        // The nearest smoking rune; before the first burst, the nearest that does not glow
        Creature* goal = nullptr;
        if (roll_chance_i(17))
            goal = runes[urand(0, runes.size() - 1)];
        else
        {
            for (Creature* rune : runes)
            {
                bool safe = _smoking.empty() ? !_glowing.count(rune->GetGUID()) : _smoking.count(rune->GetGUID()) != 0;
                if (safe && (!goal || darwin->GetExactDist2dSq(rune) < darwin->GetExactDist2dSq(goal)))
                    goal = rune;
            }
        }

        if (!goal || darwin->GetExactDist2d(goal) < 1.5f)
            return;

        if (darwin->GetExactDist2d(goal) > 8.0f)
            darwin->GetMotionMaster()->MoveJump(Position(goal->GetPositionX(), goal->GetPositionY(), goal->GetPositionZ()), 14.0f, 9.0f);
        else
        {
            darwin->SetWalk(false);
            darwin->GetMotionMaster()->MovePoint(1, goal->GetPositionX(), goal->GetPositionY(), goal->GetPositionZ());
        }
    }

    uint32 _checkTimer;
    uint32 _pulseTimer;
    uint32 _darwinTimer;
    bool _running;
    std::set<ObjectGuid> _instructed;
    std::set<ObjectGuid> _glowing;
    std::set<ObjectGuid> _smoking;
    std::set<ObjectGuid> _struck;
    std::set<ObjectGuid> _struckLastBurst;
    std::set<std::pair<ObjectGuid, ObjectGuid>> _bolts;
};

// 66194 - Activation Trigger
// The bolt of a bursting rune: a missile (speed 20) to every "entry" within 12 yd of it, by the conditions table every fire
// rune. Only the runes the controller picked for this rune are kept; each begins to glow (66189 Pre Strike, 4 s) when its bolt
// arrives, about half a second later: "watch these bolts of fire closely to see which runes are not hit"
class spell_azshara_activation_trigger : public SpellScript
{
    PrepareSpellScript(spell_azshara_activation_trigger);

    void FilterTargets(std::list<WorldObject*>& targets)
    {
        Unit* caster = GetCaster();
        npc_azshara_fire_pillar_controller* controller = nullptr;
        if (Creature* creature = caster->FindNearestCreature(NPC_FIRE_PILLAR_CONTROLLER, 80.0f))
            controller = CAST_AI(npc_azshara_fire_pillar_controller, creature->AI());

        targets.remove_if([caster, controller](WorldObject* target)
        {
            return !controller || !controller->IsBoltTarget(caster->GetGUID(), target->GetGUID());
        });
    }

    void HandleDummy(SpellEffIndex /*effIndex*/)
    {
        if (Creature* rune = GetHitCreature())
        {
            if (rune->GetEntry() == NPC_FIRE_PILLAR_BUNNY)
            {
                rune->RemoveAurasDueToSpell(SPELL_FIZZLE);
                rune->CastSpell(rune, SPELL_PRE_STRIKE, true);
            }
        }
    }

    void Register() override
    {
        OnObjectAreaTargetSelect += SpellObjectAreaTargetSelectFn(spell_azshara_activation_trigger::FilterTargets, EFFECT_0, TARGET_UNIT_SRC_AREA_ENTRY);
        OnEffectHitTarget += SpellEffectFn(spell_azshara_activation_trigger::HandleDummy, EFFECT_0, SPELL_EFFECT_DUMMY);
    }
};

// 66222 - Fizzle
// Effect 0 is the smoke (a 4 s aura on the rune). Effect 1 triggers Fire Dancing at the rune at once: held back, the
// controller has the rune cast it when the burst it sits out comes. The effect aims at a point (the caster's), so the core
// handles it at launch; the hook on the launch at a target is there in case a core change moves it
class spell_azshara_fizzle : public SpellScript
{
    PrepareSpellScript(spell_azshara_fizzle);

    void HandleTrigger(SpellEffIndex effIndex)
    {
        PreventHitDefaultEffect(effIndex);
    }

    void Register() override
    {
        OnEffectLaunch += SpellEffectFn(spell_azshara_fizzle::HandleTrigger, EFFECT_1, SPELL_EFFECT_TRIGGER_SPELL);
        OnEffectLaunchTarget += SpellEffectFn(spell_azshara_fizzle::HandleTrigger, EFFECT_1, SPELL_EFFECT_TRIGGER_SPELL);
    }
};

// The living players within 5 yd of a rune, game masters left out
static void SelectFireRunePlayers(Unit* rune, std::list<WorldObject*>& targets)
{
    targets.clear();

    std::list<Player*> players;
    rune->GetPlayerListInGrid(players, 5.0f);
    for (Player* player : players)
        if (IsTrialTarget(player))
            targets.push_back(player);
}

// 66212 - Fire Dancing (effect 0, the counter), 71233 - Flame Strike (effect 0, the flames' 3 s mark; triggered by 66190)
// Both take every unit within 5 yd of the rune (an area of "entries", which looks at no faction): Darwin, the controller and
// pets too. The living players in reach are taken by hand
class spell_azshara_fire_rune_players : public SpellScript
{
    PrepareSpellScript(spell_azshara_fire_rune_players);

    void SelectPlayers(std::list<WorldObject*>& targets)
    {
        SelectFireRunePlayers(GetCaster(), targets);
    }

    void Register() override
    {
        OnObjectAreaTargetSelect += SpellObjectAreaTargetSelectFn(spell_azshara_fire_rune_players::SelectPlayers, EFFECT_0, TARGET_UNIT_DEST_AREA_ENTRY);
    }
};

// 66190 - Flame Strike
// The burst of a rune: 87 to 102 fire damage (effect 0) and a 3 s mark (effect 1) for whoever is within 5 yd, both areas of
// "entries" like the above. Achievement 5448 starts over on a hit of this spell; the controller is told who was burned, and
// takes Fire Dancing from a player burned at two bursts running
class spell_azshara_flame_strike : public SpellScript
{
    PrepareSpellScript(spell_azshara_flame_strike);

    void HandleDamage(SpellEffIndex /*effIndex*/)
    {
        Player* player = GetHitPlayer();
        if (!player)
            return;

        if (Creature* creature = GetCaster()->FindNearestCreature(NPC_FIRE_PILLAR_CONTROLLER, 80.0f))
            if (npc_azshara_fire_pillar_controller* controller = CAST_AI(npc_azshara_fire_pillar_controller, creature->AI()))
                controller->PlayerStruck(player);
    }

    void SelectPlayers(std::list<WorldObject*>& targets)
    {
        SelectFireRunePlayers(GetCaster(), targets);
    }

    void Register() override
    {
        OnObjectAreaTargetSelect += SpellObjectAreaTargetSelectFn(spell_azshara_flame_strike::SelectPlayers, EFFECT_0, TARGET_UNIT_DEST_AREA_ENTRY);
        OnObjectAreaTargetSelect += SpellObjectAreaTargetSelectFn(spell_azshara_flame_strike::SelectPlayers, EFFECT_1, TARGET_UNIT_DEST_AREA_ENTRY);
        OnEffectHitTarget += SpellEffectFn(spell_azshara_flame_strike::HandleDamage, EFFECT_0, SPELL_EFFECT_SCHOOL_DAMAGE);
    }
};

static void AddScriptsB2a()
{
    RegisterSpellScript(spell_azshara_see_trial_portal);
    RegisterGameObjectAI(go_azshara_trial_portal);
    RegisterSpellScript(spell_azshara_trial_stack_credit);
    RegisterSpellScript(spell_azshara_energy_jump);
    RegisterSpellScript(spell_azshara_arcane_detonation_targetting);
    RegisterCreatureAI(npc_azshara_arcane_detonation);
    RegisterSpellScript(spell_azshara_arcane_detection_pulse);
    RegisterSpellScript(spell_azshara_arcane_detonation);
    RegisterCreatureAI(npc_azshara_arcane_credit_bunny);
    RegisterSpellScript(spell_azshara_arcane_puzzle_credit_forcecast);
    new player_azshara_watch_your_step();
    RegisterCreatureAI(npc_azshara_fire_pillar_controller);
    RegisterSpellScript(spell_azshara_activation_trigger);
    RegisterSpellScript(spell_azshara_fizzle);
    RegisterSpellScript(spell_azshara_fire_rune_players);
    RegisterSpellScript(spell_azshara_flame_strike);
}
} // namespace XylemTrials
// --- end S-B2a ---

// --- S-B2b: Xylem's trials - 24478 The Trial of Frost, 24479 The Trial of Shadow ---
// Ported from MoP 5.4.8's zone_azshara_b2.cpp (final state of). Its comments mark what is
// sourced and what is ours; the Legion points are marked "Legion". Reopens namespace XylemTrials of block S-B2a above and uses
// its IsTrialTarget, WhisperTrialInstructions and spell_azshara_trial_stack_credit (68189 and 69862 are bound to it in SQL).

#include "Map.h"
#include <algorithm>
#include <limits>

namespace XylemTrials
{
enum XylemTrialsFrost
{
    SPELL_SEE_QUEST_INVIS_1             = 68653,

    // 24478 The Trial of Frost
    SPELL_CHILLED_GROUND                = 66757,
    SPELL_ROTATE_360                    = 66730,
    SPELL_FROST_BURST                   = 66743,
    NPC_EYE_OF_FROST                    = 35064,
    NPC_EYE_OF_FROST_BEAM_BUNNY         = 35065,
    CHILLED_GROUND_INTERVAL             = 118000,
    FROSTBURN_REACH_HEIGHT              = 4
};

// 68653 - See Quest Invis 1
// Given by spell_area on the frost and the shadow platform. It lands when a player arrives, so it starts the Image's instruction
// lines (broadcast texts 50222-50226 on the frost platform, 50209 "touch the altar" on the shadow platform); each series is only
// said in its own area, and once a visit (ours): not again after a relog or a step out of the area's edge and back, but again
// when he comes back from elsewhere.
// Legion: the map object updater runs distant parts of map 1 in parallel (Map.cpp), so the set is locked

static std::mutex trialInstructionsLock;
static std::set<std::pair<ObjectGuid, uint32>> trialInstructionsTold;

static bool IsFirstTrialInstruction(Player const* player, uint32 series)
{
    std::lock_guard<std::mutex> guard(trialInstructionsLock);
    return trialInstructionsTold.insert(std::make_pair(player->GetGUID(), series)).second;
}

// He has left the platform: on his next visit the lines are said again
static void ForgetTrialInstructions(Player const* player)
{
    std::lock_guard<std::mutex> guard(trialInstructionsLock);
    trialInstructionsTold.erase(trialInstructionsTold.lower_bound(std::make_pair(player->GetGUID(), uint32(0))),
        trialInstructionsTold.upper_bound(std::make_pair(player->GetGUID(), std::numeric_limits<uint32>::max())));
}

class spell_azshara_trial_arrival : public AuraScript
{
    PrepareAuraScript(spell_azshara_trial_arrival);

    void HandleApply(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        Player* player = GetTarget()->ToPlayer();
        if (!player || !player->IsInWorld())
            return;

        uint32 areaId = player->GetAreaId();
        if (areaId == AREA_TRIAL_OF_FROST && IsFirstTrialInstruction(player, NPC_IMAGE_OF_XYLEM_FROST))
            WhisperTrialInstructions(player, NPC_IMAGE_OF_XYLEM_FROST, 0, 5, AREA_TRIAL_OF_FROST);
        else if (areaId == AREA_TRIAL_OF_SHADOW && IsFirstTrialInstruction(player, NPC_IMAGE_OF_XYLEM_SHADOW))
            WhisperTrialInstructions(player, NPC_IMAGE_OF_XYLEM_SHADOW, 0, 1, AREA_TRIAL_OF_SHADOW);
    }

    // The aura goes when he leaves the area (spell_area). A logout is not a departure
    void HandleRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        Player* player = GetTarget()->ToPlayer();
        if (player && player->IsInWorld() && player->GetSession() && !player->GetSession()->PlayerLogout())
            ForgetTrialInstructions(player);
    }

    void Register() override
    {
        AfterEffectApply += AuraEffectApplyFn(spell_azshara_trial_arrival::HandleApply, EFFECT_0, SPELL_AURA_MOD_INVISIBILITY_DETECT, AURA_EFFECT_HANDLE_REAL);
        AfterEffectRemove += AuraEffectRemoveFn(spell_azshara_trial_arrival::HandleRemove, EFFECT_0, SPELL_AURA_MOD_INVISIBILITY_DETECT, AURA_EFFECT_HANDLE_REAL);
    }
};

// 24478 The Trial of Frost

struct EyeOfFrostBeam
{
    uint64 eyeSpawnId;
    uint64 beamSpawnId;
};

// Which Beam Bunny circles which Eye of Frost (Legion spawn guids; MoP 311489/245234, 311496/245235, 311497/4101950)
static EyeOfFrostBeam const eyeOfFrostBeams[] =
{
    { 770420, 147002530 },
    { 770421, 147002531 },
    { 770422, 147002532 }
};

// Beam Aura 01 / 02 / 03 and the Beam Dummy each one triggers
static uint32 const beamAuras[3][2] =
{
    { 69032, 66764 },
    { 69033, 69025 },
    { 69036, 69026 }
};

// 35064 - Eye of Frost
// Three spheres. Each keeps Chilled Ground (66757, 120 s) under itself and, through its aura 66730, breathes Frostburn (66731: a
// cone of 8 degrees, 18 yd) every half second. Frostburn's own visual, drawn along the Eye's facing, is the stream of frost:
// nothing else in the id block shows anything (66730, the Beam Auras and the Beam Dummies have no visual). The Eye's Beam Bunny
// 35065 runs a circle round it, one turn in 9.5 s ("they turn slightly faster than you can run around them"); the Eye turns
// to it, a little ahead of it ("it hits a little ahead of its graphic"), and each turn is sent to the clients as a facing
// move, so that the stream is seen to sweep.
// Sourced: the spells, the bunnies' sniffed circles. Ours: that the cone follows the bunny, and the lead of 7 degrees.
// Legion: a refused tick of a periodic aura ends it (Spell::prepare sets the duration to 0), and an addon aura only comes back
// at an evade, which the Eye never has: Rotate 360 is put back if it is gone
struct npc_azshara_eye_of_frost : public ScriptedAI
{
    npc_azshara_eye_of_frost(Creature* creature) : ScriptedAI(creature), _chillTimer(0), _turnTimer(0), _lastAngle(0.0f), _lead(0.0f),
        _tickFacing(0.0f), _hasTick(false), _pairingReported(false) { }

    // How far the Eye has turned since its last Frostburn (radians, counter-clockwise positive); 0 before the first one
    float TurnedSinceLastFrostburn() const
    {
        if (!_hasTick)
            return 0.0f;

        float turned = Position::NormalizeOrientation(me->GetOrientation() - _tickFacing);
        return turned > float(M_PI) ? turned - 2.0f * float(M_PI) : turned;
    }

    void FrostburnCast()
    {
        _tickFacing = me->GetOrientation();
        _hasTick = true;
    }

    void Reset() override
    {
        me->SetReactState(REACT_PASSIVE);
        _chillTimer = 0;
    }

    void AttackStart(Unit* /*who*/) override { }
    void MoveInLineOfSight(Unit* /*who*/) override { }
    void EnterEvadeMode() override { }

    void UpdateAI(uint32 diff) override
    {
        if (_chillTimer <= diff)
        {
            _chillTimer = CHILLED_GROUND_INTERVAL;
            me->CastSpell(me, SPELL_CHILLED_GROUND, true);
        }
        else
            _chillTimer -= diff;

        if (_turnTimer > diff)
        {
            _turnTimer -= diff;
            return;
        }

        _turnTimer = 250;

        // Frostburn puts the Eye in combat with whom it burns. It never fights: dropped at once, so that players can mount
        if (me->isInCombat())
            me->CombatStop();

        if (!me->HasAura(SPELL_ROTATE_360))
            me->AddAura(SPELL_ROTATE_360, me);

        Creature* beam = ObjectAccessor::GetCreature(*me, _beamGUID);
        if (!beam || !beam->IsAlive())
        {
            // The bunny whose circle is round this Eye, by spawn: another Eye's bunny can pass nearer than its own
            uint64 beamSpawnId = 0;
            for (EyeOfFrostBeam const& pair : eyeOfFrostBeams)
                if (pair.eyeSpawnId == me->GetDBTableGUIDLow())
                    beamSpawnId = pair.beamSpawnId;

            beam = nullptr;
            std::list<Creature*> beams;
            me->GetCreatureListWithEntryInGrid(beams, NPC_EYE_OF_FROST_BEAM_BUNNY, 40.0f);
            for (Creature* candidate : beams)
                if (candidate->IsAlive() && candidate->GetDBTableGUIDLow() == beamSpawnId)
                    beam = candidate;

            if (!beam)
            {
                // Spawn ids changed: say so once and take the nearest bunny
                if (!_pairingReported)
                {
                    _pairingReported = true;
                    TC_LOG_ERROR("scripts", "npc_azshara_eye_of_frost: Eye of Frost (spawn " UI64FMTD ") has no Beam Bunny of spawn " UI64FMTD ", using the nearest", me->GetDBTableGUIDLow(), beamSpawnId);
                }

                beam = me->FindNearestCreature(NPC_EYE_OF_FROST_BEAM_BUNNY, 20.0f);
            }

            _beamGUID = beam ? beam->GetGUID() : ObjectGuid::Empty;
            if (!beam)
                return;

            // The beam itself is the bunny's aura, which ticks every two minutes and not as it lands: draw it now
            for (uint32 const* aura : { beamAuras[0], beamAuras[1], beamAuras[2] })
                if (beam->HasAura(aura[0]))
                    beam->CastSpell(beam, aura[1], true);

            _lastAngle = me->GetAngle(beam);
        }

        float angle = me->GetAngle(beam);
        float turned = Position::NormalizeOrientation(angle - _lastAngle);
        if (turned > float(M_PI))
            turned -= 2.0f * float(M_PI);

        if (turned > 0.005f)
            _lead = 0.12f;
        else if (turned < -0.005f)
            _lead = -0.12f;

        _lastAngle = angle;
        me->SetFacingTo(Position::NormalizeOrientation(angle + _lead));
    }

private:
    uint32 _chillTimer;
    uint32 _turnTimer;
    float _lastAngle;
    float _lead;
    float _tickFacing;
    bool _hasTick;
    bool _pairingReported;
    ObjectGuid _beamGUID;
};

// 66764, 69025, 69026 - Eye of Frost Beam Dummy 01, 02, 03
// The beam a Beam Bunny draws to "a nearby" Eye of Frost: the nearest one, which on part of a circle is another bunny's Eye. The
// bunny's own Eye is given
class spell_azshara_eye_of_frost_beam : public SpellScript
{
    PrepareSpellScript(spell_azshara_eye_of_frost_beam);

    void SelectOwnEye(WorldObject*& target)
    {
        Creature* caster = GetCaster()->ToCreature();
        if (!caster)
            return;

        uint64 eyeSpawnId = 0;
        for (EyeOfFrostBeam const& pair : eyeOfFrostBeams)
            if (pair.beamSpawnId == caster->GetDBTableGUIDLow())
                eyeSpawnId = pair.eyeSpawnId;

        std::list<Creature*> eyes;
        caster->GetCreatureListWithEntryInGrid(eyes, NPC_EYE_OF_FROST, 40.0f);
        for (Creature* eye : eyes)
            if (eye->IsAlive() && eye->GetDBTableGUIDLow() == eyeSpawnId)
                target = eye;
    }

    void Register() override
    {
        OnObjectTargetSelect += SpellObjectTargetSelectFn(spell_azshara_eye_of_frost_beam::SelectOwnEye, EFFECT_0, TARGET_UNIT_NEARBY_ENTRY);
    }
};

// 66731 - Frostburn
// The stream of an Eye of Frost: 20 damage (effect 0) and the loss of a stack (effect 1, a forced cast of 69888), both for the
// "enemies" in a cone of 8 degrees and 18 yd, twice a second. The Eye turns 19 degrees between two casts, so the cone as it
// stands at each cast would burn a standing player on every pass or on none, by where he stands. Everything the stream has
// passed over since the last cast is taken instead: the arc from the cone's leading edge then to its leading edge now, so that
// each pass burns once. Players only: their pets were burned too. The stream runs along the ground, and a player in the air
// is over it: "you can use the rune traps to jump over them as they rotate by". The arc and the 4 yd are ours
class spell_azshara_frostburn : public SpellScript
{
    PrepareSpellScript(spell_azshara_frostburn);

    void SelectSwept(std::list<WorldObject*>& targets)
    {
        targets.clear();

        Creature* eye = GetCaster()->ToCreature();
        npc_azshara_eye_of_frost* eyeAI = eye ? dynamic_cast<npc_azshara_eye_of_frost*>(eye->AI()) : nullptr;
        if (!eyeAI)
            return;

        float const half = 4.0f * float(M_PI) / 180.0f;
        float turned = eyeAI->TurnedSinceLastFrostburn();

        // Standing still, the first cast or a jump of the facing: the cone itself
        float from = -half;
        float to = half;
        if (turned > 0.01f && turned < 1.2f)
        {
            from = half - turned;
            to = half;
        }
        else if (turned < -0.01f && turned > -1.2f)
        {
            from = -half;
            to = -half - turned;
        }

        std::list<Player*> players;
        eye->GetPlayerListInGrid(players, 18.0f);
        for (Player* player : players)
        {
            if (!IsTrialTarget(player) || !player->IsWithinDist3d(eye, 18.0f))
                continue;

            float ground = player->GetMap()->GetHeight(player->GetPhases(), player->GetPositionX(), player->GetPositionY(), player->GetPositionZ());
            if (ground > INVALID_HEIGHT && player->GetPositionZ() - ground > float(FROSTBURN_REACH_HEIGHT))
                continue;

            // The player's bearing from the Eye's facing now, counter-clockwise positive
            float bearing = Position::NormalizeOrientation(eye->GetAngle(player) - eye->GetOrientation());
            if (bearing > float(M_PI))
                bearing -= 2.0f * float(M_PI);

            if (bearing >= from && bearing <= to)
                targets.push_back(player);
        }
    }

    void HandleAfterCast()
    {
        if (Creature* eye = GetCaster()->ToCreature())
            if (npc_azshara_eye_of_frost* eyeAI = dynamic_cast<npc_azshara_eye_of_frost*>(eye->AI()))
                eyeAI->FrostburnCast();
    }

    void Register() override
    {
        OnObjectAreaTargetSelect += SpellObjectAreaTargetSelectFn(spell_azshara_frostburn::SelectSwept, EFFECT_0, TARGET_UNIT_CONE_ENEMY_24);
        OnObjectAreaTargetSelect += SpellObjectAreaTargetSelectFn(spell_azshara_frostburn::SelectSwept, EFFECT_1, TARGET_UNIT_CONE_ENEMY_24);
        AfterCast += SpellCastFn(spell_azshara_frostburn::HandleAfterCast);
    }
};

// 68189 - Essence of Ice
// Cast for an orb, by a trigger standing on it, at the player who came within 2 yd. Its aura takes every player within 5 yd
// of the orb; the orbs are shared and players compete for them (Wowhead 24478 2010-11-26), so an orb is one player's: the
// nearest, who is the one the orb picked
class spell_azshara_essence_of_ice : public SpellScript
{
    PrepareSpellScript(spell_azshara_essence_of_ice);

    void FilterTargets(std::list<WorldObject*>& targets)
    {
        if (targets.size() <= 1)
            return;

        Unit* orb = GetCaster();
        WorldObject* taker = targets.front();
        for (WorldObject* target : targets)
            if (orb->GetExactDistSq(target) < orb->GetExactDistSq(taker))
                taker = target;

        targets.clear();
        targets.push_back(taker);
    }

    void Register() override
    {
        OnObjectAreaTargetSelect += SpellObjectAreaTargetSelectFn(spell_azshara_essence_of_ice::FilterTargets, EFFECT_0, TARGET_UNIT_DEST_AREA_ENTRY);
    }
};

// 69888 - Cancel Frost Credit Application
// Cast by a player Frostburn hit: one stack of Essence of Ice is lost
class spell_azshara_cancel_frost_credit : public SpellScript
{
    PrepareSpellScript(spell_azshara_cancel_frost_credit);

    void HandleScript(SpellEffIndex /*effIndex*/)
    {
        if (Unit* target = GetHitUnit())
            target->RemoveAuraFromStack(SPELL_ESSENCE_OF_ICE);
    }

    void Register() override
    {
        OnEffectHitTarget += SpellEffectFn(spell_azshara_cancel_frost_credit::HandleScript, EFFECT_0, SPELL_EFFECT_SCRIPT_EFFECT);
    }
};

// 35076 - Frost Burst Bunny
// Summoned for 4 s by a Frost Rune a player stepped on (66746): it bursts at once (66743) and flings whoever is within 4 yd into
// the air. The rune's spell is cast for it with the player as the original caster and summon properties 61 make a guardian, so the
// bunny is that player's guardian for its 4 s: it is rooted so that it does not follow him, and bursts as it appears.
// Legion: IsSummonedBy runs only while the summoner exists; the quarter-second timer bursts it otherwise
struct npc_azshara_frost_burst_bunny : public ScriptedAI
{
    npc_azshara_frost_burst_bunny(Creature* creature) : ScriptedAI(creature), _burstTimer(250), _burst(false) { }

    void IsSummonedBy(Unit* /*summoner*/) override
    {
        Burst();
    }

    void Reset() override
    {
        me->SetReactState(REACT_PASSIVE);
    }

    void AttackStart(Unit* /*who*/) override { }
    void MoveInLineOfSight(Unit* /*who*/) override { }
    void EnterEvadeMode() override { }

    void UpdateAI(uint32 diff) override
    {
        if (_burst)
            return;

        if (_burstTimer > diff)
        {
            _burstTimer -= diff;
            return;
        }

        Burst();
    }

private:
    void Burst()
    {
        if (_burst)
            return;

        _burst = true;
        me->SetReactState(REACT_PASSIVE);
        me->SetControlled(true, UNIT_STATE_ROOT);
        me->CastSpell(me, SPELL_FROST_BURST, true);
    }

    uint32 _burstTimer;
    bool _burst;
};

// 24479 The Trial of Shadow

enum XylemTrialsShadow
{
    SPELL_UNDER_THE_LOOMING_SHADOW      = 69863,
    SPELL_SOUL_CONSUMPTION              = 68242,
    SPELL_SUMMON_WEEPING_SOUL_MISSILE   = 69881,
    NPC_WEEPING_SOUL                    = 35913,
    NPC_SHADOW_PORTAL_BUNNY             = 36345,
    GO_SHADOW_RUNE                      = 195661,
    MAX_WEEPING_SOULS_PER_PLAYER        = 12,
    WEEPING_SOUL_SLOW_TICKS             = 5,
    SHADOW_FLIGHT_MAX                   = 6000,
    POINT_WEEPING_SOUL_PORTAL           = 1
};

static uint32 CountWeepingSoulsOf(Unit* summoner)
{
    std::list<Creature*> souls;
    summoner->GetCreatureListWithEntryInGrid(souls, NPC_WEEPING_SOUL, 120.0f);

    uint32 count = 0;
    for (Creature* soul : souls)
        if (soul->IsAlive())
            if (TempSummon* summon = soul->ToTempSummon())
                if (summon->GetSummonerGUID() == summoner->GetGUID())
                    ++count;

    return count;
}

// The shadows of each player that are on their way to a portal (the time each left). A shadow flies for up to 4 s and counts
// toward the cap of souls from the moment it leaves.
// Legion: the map object updater runs distant parts of map 1 in parallel, so the table is locked and only touched here
static std::mutex shadowsInFlightLock;
static std::map<ObjectGuid, std::vector<uint32>> shadowsInFlight;

static std::vector<uint32>& ShadowFlightsLocked(ObjectGuid playerGUID)
{
    std::vector<uint32>& flights = shadowsInFlight[playerGUID];
    uint32 now = getMSTime();
    flights.erase(std::remove_if(flights.begin(), flights.end(), [now](uint32 left) { return getMSTimeDiff(left, now) > SHADOW_FLIGHT_MAX; }), flights.end());
    return flights;
}

static uint32 CountShadowsInFlight(ObjectGuid playerGUID)
{
    std::lock_guard<std::mutex> guard(shadowsInFlightLock);
    std::vector<uint32>& flights = ShadowFlightsLocked(playerGUID);
    uint32 count = flights.size();
    if (!count)
        shadowsInFlight.erase(playerGUID);
    return count;
}

static void ShadowLeft(ObjectGuid playerGUID)
{
    std::lock_guard<std::mutex> guard(shadowsInFlightLock);
    ShadowFlightsLocked(playerGUID).push_back(getMSTime());
}

static void ShadowArrived(ObjectGuid playerGUID)
{
    std::lock_guard<std::mutex> guard(shadowsInFlightLock);
    std::vector<uint32>& flights = ShadowFlightsLocked(playerGUID);
    if (!flights.empty())
        flights.erase(flights.begin());
    if (flights.empty())
        shadowsInFlight.erase(playerGUID);
}

// "Shadows from under you will periodically break free, traveling to a nearby portal": 69881 is a missile (speed 20) whose
// arrival summons a Weeping Soul (68233, 60 s) with the player as its summoner. Its destination is "the caster of the channel"
// and there is no channel: a random Shadow Portal Bunny within 80 yd is given instead. Ours: no more than twelve souls of one
// player at a time.
// Legion: TARGET_DEST_CHANNEL_CASTER takes the unit target as the destination (Spell::SelectImplicitDestDestTargets), so the
// shadow is cast at the portal's position, with no unit target; the checks of MoP's 69881 SpellScript are made here
static void LaunchShadow(Player* player)
{
    if (!player->IsInWorld() || !player->IsAlive() || player->HasAura(SPELL_SHADOW_PUZZLE_CREDIT))
        return;

    if (CountWeepingSoulsOf(player) + CountShadowsInFlight(player->GetGUID()) >= MAX_WEEPING_SOULS_PER_PLAYER)
        return;

    std::list<Creature*> found;
    player->GetCreatureListWithEntryInGrid(found, NPC_SHADOW_PORTAL_BUNNY, 80.0f);

    std::vector<Creature*> portals;
    for (Creature* portal : found)
        if (portal->IsAlive())
            portals.push_back(portal);

    if (portals.empty())
        return;

    Creature* portal = portals[urand(0, portals.size() - 1)];
    ShadowLeft(player->GetGUID());
    player->CastSpell(portal->GetPositionX(), portal->GetPositionY(), portal->GetPositionZ(), SPELL_SUMMON_WEEPING_SOUL_MISSILE, true);
}

// 69863 - Under the Looming Shadow
// The trial's own aura, from the altar "Touch to Begin": every 4 s a shadow leaves the player (69881). When it lands the Image
// explains the trial (broadcast texts 50210-50214), once to each player.
// "Two or three souls up at first", "before they start spawning faster", 14 to 20 gathered at once by a mounted level 85: the
// first five shadows leave one every 4 s, as the aura ticks; after that a second one leaves between two ticks, one every 2 s.
// The numbers are ours (five slow ones, then double, twelve souls at most).
// The tick's shadow is cast from here, not by the aura: the core ends a periodic aura whose own triggered spell is refused
// (Legion too: Spell::prepare, Spell.cpp:3943-3946), so the first tick that met the twelve souls would take the trial away for
// good. A refused shadow now only waits for the next tick: the trial runs until the credit (68651) or until the player has
// left the platform (ours: the area), has died or has logged out.
// Legion: the aura is saved with the character (infinite, no spell_area row); one loaded at login is taken off, so a relog
// ends the trial as on MoP (the souls are gone with their player) and the altar starts it again
class spell_azshara_under_the_looming_shadow : public AuraScript
{
    PrepareAuraScript(spell_azshara_under_the_looming_shadow);

    void HandleApply(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        Player* player = GetTarget()->ToPlayer();
        if (!player)
            return;

        if (!player->IsInWorld() || (player->GetSession() && player->GetSession()->PlayerLoading()))
        {
            player->AddDelayedEvent(100, [player]()
            {
                player->RemoveAurasDueToSpell(SPELL_UNDER_THE_LOOMING_SHADOW);
            });
            return;
        }

        if (IsFirstTrialInstruction(player, SPELL_UNDER_THE_LOOMING_SHADOW))
            WhisperTrialInstructions(player, NPC_IMAGE_OF_XYLEM_SHADOW, 1, 5, AREA_TRIAL_OF_SHADOW);
    }

    void HandlePeriodic(AuraEffect const* aurEff)
    {
        PreventDefaultAction();

        Player* player = GetTarget()->ToPlayer();
        if (!player || !player->IsInWorld())
            return;

        if (player->GetAreaId() != AREA_TRIAL_OF_SHADOW)
        {
            Remove();
            return;
        }

        LaunchShadow(player);

        if (aurEff->GetTickNumber() <= WEEPING_SOUL_SLOW_TICKS)
            return;

        player->AddDelayedEvent(aurEff->GetPeriod() / 2, [player]()
        {
            if (player->IsInWorld() && player->HasAura(SPELL_UNDER_THE_LOOMING_SHADOW) && player->GetAreaId() == AREA_TRIAL_OF_SHADOW)
                LaunchShadow(player);
        });
    }

    void Register() override
    {
        AfterEffectApply += AuraEffectApplyFn(spell_azshara_under_the_looming_shadow::HandleApply, EFFECT_0, SPELL_AURA_PERIODIC_TRIGGER_SPELL, AURA_EFFECT_HANDLE_REAL);
        OnEffectPeriodic += AuraEffectPeriodicFn(spell_azshara_under_the_looming_shadow::HandlePeriodic, EFFECT_0, SPELL_AURA_PERIODIC_TRIGGER_SPELL);
    }
};

// 35913 - Weeping Soul
// Appears at a shadow portal and goes straight for the player whose shadow it was, and for nobody else. On a Shadow Rune that is
// up it sets the rune off (68242): the rune consumes it, its player gains a stack of Shadow Bait, and the rune is gone for a few
// seconds. It leaves when its player is dead, gone from the platform or done (68651).
// Sourced: "lure them into the rune traps", a stack per trapped soul, runes that take a few seconds to return, killing a soul
// by hand gives nothing (broadcast texts 50210-50214, Wowhead 24479 2010-07-08, 2010-11-27). Ours: the 2 yd, and a soul that
// lost its player by more than 100 yd goes.
// "Take off and they break off combat and return to their entrance; land and they go on" (Wowhead 24479 2011-01-05,
// 2012-09-15): while its player flies the soul lets go of him and walks back to the portal it came from.
// Legion: the summoner is kept from the summon itself as well (IsSummonedBy runs only while the summoner exists)
struct npc_azshara_weeping_soul : public ScriptedAI
{
    npc_azshara_weeping_soul(Creature* creature) : ScriptedAI(creature), _checkTimer(250), _brokenOff(false), _arrived(false) { }

    void IsSummonedBy(Unit* summoner) override
    {
        _summonerGUID = summoner->GetGUID();
        Arrive();

        me->SetReactState(REACT_AGGRESSIVE);
        ScriptedAI::AttackStart(summoner);
    }

    void AttackStart(Unit* who) override
    {
        if (!_brokenOff && who && who->GetGUID() == _summonerGUID)
            ScriptedAI::AttackStart(who);
    }

    void MoveInLineOfSight(Unit* /*who*/) override { }
    void EnterEvadeMode() override { }

    void JustDied(Unit* /*killer*/) override
    {
        me->DespawnOrUnsummon(3 * IN_MILLISECONDS);
    }

    void UpdateAI(uint32 diff) override
    {
        if (!me->IsAlive())
            return;

        if (_checkTimer <= diff)
        {
            _checkTimer = 250;

            if (_summonerGUID.IsEmpty())
                if (TempSummon* summon = me->ToTempSummon())
                    _summonerGUID = summon->GetSummonerGUID();
            Arrive();

            Player* summoner = ObjectAccessor::GetPlayer(*me, _summonerGUID);
            if (!summoner || !summoner->IsAlive() || summoner->GetAreaId() != AREA_TRIAL_OF_SHADOW
                || summoner->HasAura(SPELL_SHADOW_PUZZLE_CREDIT) || !me->IsWithinDistInMap(summoner, 100.0f))
            {
                me->DespawnOrUnsummon();
                return;
            }

            if (summoner->IsFlying())
            {
                if (!_brokenOff)
                {
                    _brokenOff = true;
                    me->AttackStop();
                    me->CombatStop(true);
                    me->GetMotionMaster()->MovePoint(POINT_WEEPING_SOUL_PORTAL, me->GetHomePosition());
                }

                return;
            }

            _brokenOff = false;

            if (GameObject* rune = me->FindNearestGameObject(GO_SHADOW_RUNE, 2.0f))
            {
                if (rune->isSpawned() && rune->getLootState() == GO_READY)
                {
                    // Consumes every soul on the rune, this one included (spell_azshara_soul_consumption)
                    rune->CastSpell(nullptr, SPELL_SOUL_CONSUMPTION);
                    rune->SetLootState(GO_JUST_DEACTIVATED);
                    return;
                }
            }

            if (me->getVictim() != summoner)
                ScriptedAI::AttackStart(summoner);
        }
        else
            _checkTimer -= diff;

        if (me->getVictim())
            DoMeleeAttackIfReady();
    }

private:
    // Its shadow has arrived: one fewer in flight for its player
    void Arrive()
    {
        if (_arrived || _summonerGUID.IsEmpty())
            return;

        _arrived = true;
        ShadowArrived(_summonerGUID);
    }

    uint32 _checkTimer;
    bool _brokenOff;
    bool _arrived;
    ObjectGuid _summonerGUID;
};

// 68242 - Soul Consumption
// A Shadow Rune's instant kill of every unit within 2 yd (an area of "entries"), which for a trap that only players can spring
// was the player: stepping on a rune killed him. It takes the Weeping Souls on the rune and nothing else, and each soul gives its
// own player a stack of Shadow Bait (69862) as it goes.
// Legion: the stack is cast by the player on himself (MoP: by the soul on its player). Legion keeps a separate aura per caster
// for summons and pets (Unit::_TryStackingOrRefreshingExistingAura); one caster for every stack keeps them in one aura of 20
class spell_azshara_soul_consumption : public SpellScript
{
    PrepareSpellScript(spell_azshara_soul_consumption);

    void SelectSouls(std::list<WorldObject*>& targets)
    {
        targets.clear();

        std::list<Creature*> souls;
        GetCaster()->GetCreatureListWithEntryInGrid(souls, NPC_WEEPING_SOUL, 3.0f);
        for (Creature* soul : souls)
            if (soul->IsAlive())
                targets.push_back(soul);
    }

    void HandleKill(SpellEffIndex /*effIndex*/)
    {
        Creature* soul = GetHitCreature();
        if (!soul || soul->GetEntry() != NPC_WEEPING_SOUL)
            return;

        if (TempSummon* summon = soul->ToTempSummon())
            if (Player* player = ObjectAccessor::GetPlayer(*soul, summon->GetSummonerGUID()))
                if (IsTrialTarget(player))
                    player->CastSpell(player, SPELL_SHADOW_BAIT, true);
    }

    void Register() override
    {
        OnObjectAreaTargetSelect += SpellObjectAreaTargetSelectFn(spell_azshara_soul_consumption::SelectSouls, EFFECT_0, TARGET_UNIT_DEST_AREA_ENTRY);
        OnEffectHitTarget += SpellEffectFn(spell_azshara_soul_consumption::HandleKill, EFFECT_0, SPELL_EFFECT_INSTAKILL);
    }
};

// 69884 - Consume Shadow Aura
// A Weeping Soul's melee hit: "each time a Weeping Soul strikes you, you will lose a stack of Shadow Bait". The aura triggers
// 69883 Consume Shadow (a script effect on the unit target).
// Legion: MoP marked 69883 negative in spell_custom_attribute so that the proc cast it on the victim; Legion has no such
// table. The stack is taken from the struck player here, on a hit only, and the proc's own cast is prevented
class spell_azshara_weeping_soul_strike : public AuraScript
{
    PrepareAuraScript(spell_azshara_weeping_soul_strike);

    void HandleProc(AuraEffect const* /*aurEff*/, ProcEventInfo& eventInfo)
    {
        PreventDefaultAction();

        if (!(eventInfo.GetHitMask() & (PROC_EX_NORMAL_HIT | PROC_EX_CRITICAL_HIT)))
            return;

        if (Unit* victim = eventInfo.GetProcTarget())
            if (victim->IsPlayer())
                victim->RemoveAuraFromStack(SPELL_SHADOW_BAIT);
    }

    void Register() override
    {
        OnEffectProc += AuraEffectProcFn(spell_azshara_weeping_soul_strike::HandleProc, EFFECT_0, SPELL_AURA_PROC_TRIGGER_SPELL);
    }
};

// 68651 - Shadow Puzzle Credit
// Cast by the player on the twentieth stack of Shadow Bait: the credit, and the end of the shadows (effect 1 names 69863). His
// souls see the 20 s aura and leave
class spell_azshara_shadow_puzzle_credit : public SpellScript
{
    PrepareSpellScript(spell_azshara_shadow_puzzle_credit);

    void HandleScript(SpellEffIndex /*effIndex*/)
    {
        GetCaster()->RemoveAurasDueToSpell(SPELL_UNDER_THE_LOOMING_SHADOW);
    }

    void Register() override
    {
        OnEffectHitTarget += SpellEffectFn(spell_azshara_shadow_puzzle_credit::HandleScript, EFFECT_1, SPELL_EFFECT_SCRIPT_EFFECT);
    }
};

static void AddScriptsB2bShadow()
{
    RegisterAuraScript(spell_azshara_under_the_looming_shadow);
    RegisterCreatureAI(npc_azshara_weeping_soul);
    RegisterSpellScript(spell_azshara_soul_consumption);
    RegisterAuraScript(spell_azshara_weeping_soul_strike);
    RegisterSpellScript(spell_azshara_shadow_puzzle_credit);
}

static void AddScriptsB2bFrost()
{
    RegisterAuraScript(spell_azshara_trial_arrival);
    RegisterCreatureAI(npc_azshara_eye_of_frost);
    RegisterSpellScript(spell_azshara_eye_of_frost_beam);
    RegisterSpellScript(spell_azshara_frostburn);
    RegisterSpellScript(spell_azshara_essence_of_ice);
    RegisterSpellScript(spell_azshara_cancel_frost_credit);
    RegisterCreatureAI(npc_azshara_frost_burst_bunny);
}
} // namespace XylemTrials
// --- end S-B2b ---

// --- S-B3: 14299 Xylem's Asylum, 14389 Wasn't It Obvious?, 14390 Easy is Boring, 14391 Turning the Tables ---
// Ported from MoP 5.4.8's zone_azshara_b3.cpp (final state of). Its
// comments mark what is sourced and what is ours; the Legion points are marked "Legion". Everything lives in namespace
// AzuregosRefuge, registered from AddScriptsB3().

#include <list>

namespace AzuregosRefuge
{
// 68694 - See Shadow Portal, 68695 - See Fire Portal, 68696 - See Frost Portal (the portal stones at the summit, section S-B2a)
// Xylem's Retreat 201606 stands on the trial portals' spot and shows in phase 2270, given by phase_definitions 16/30 to a
// player with Xylem's Asylum taken, complete or rewarded and without a stone's detection: one portal at a time, the last
// choice stands (MoP; a stone click hides the retreat, Xylem's greeting gives it back by taking the detections off).
// Legion: PhaseMgr recalculates the definitions on quest, area and zone changes, not when an aura comes or goes, so without
// this the retreat would stay (or stay away) until the next quest or area change. This tells the player's next update to
// recalculate and resend his phases, as PhaseMgr::NotifyConditionChanged does for a quest. It covers the stone click, Xylem's
// SmartAI removing the detections and leaving the summit (the spells' AreaGroup 1843) alike.
class spell_azshara_stone_detection_rephase : public AuraScript
{
    PrepareAuraScript(spell_azshara_stone_detection_rephase);

    void Rephase(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        if (Player* player = GetTarget()->ToPlayer())
        {
            player->NeedPhaseRecalculate = true;
            player->NeedPhaseUpdate = true;
        }
    }

    void Register() override
    {
        AfterEffectApply += AuraEffectApplyFn(spell_azshara_stone_detection_rephase::Rephase, EFFECT_0, SPELL_AURA_MOD_INVISIBILITY_DETECT, AURA_EFFECT_HANDLE_REAL);
        AfterEffectRemove += AuraEffectRemoveFn(spell_azshara_stone_detection_rephase::Rephase, EFFECT_0, SPELL_AURA_MOD_INVISIBILITY_DETECT, AURA_EFFECT_HANDLE_REAL);
    }
};

enum BearsHead
{
    AREA_BEARS_HEAD                 = 1224,     // AreaGroup 2103 of Death? 69812, Death? 2 94606 and Safe Fall 82655
    SPELL_SAFE_FALL                 = 82655,    // safe fall 999, 10 min, castable in Bear's Head only
    QUEST_XYLEMS_ASYLUM             = 14299,
    SPELL_ARCANE_PORTAL             = 66827,    // the Waning Sanity portals' teleport to the summit (section S-B2a's destination row)
};

// Safe Fall 82655 in Bear's Head. Sourced: players who drop off the plateau live - "If you fall off when you're transported,
// there is a portal at the base of the mountain ... that will take you up to the top" (Wowhead 14299, 2012-12-22), "if you
// simply jump off the cliff and land in the area where Azuregos is you won't take even 1hp of fall damage" (14389,
// 2010-11-29); the spell is limited to Bear's Head (AreaGroup 2103) and lasts ten minutes, and the only cast in the data is
// the Fall to Death Portal's.
// Ours (as on MoP): a spell_area row casts it on everybody who enters Bear's Head, whatever his quests, and this script casts
// it again when it runs out or is clicked off there, since spell_area is not read again while the player stays in the area.
// Legion: Xylem's Tower is area 8495 in 7.3.5 (a WMO area inside Bear's Head, outside AreaGroup 2103): the aura drops there
// (Player::UpdateAreaDependentAuras, remove mode default: no re-cast) and spell_area gives it back on stepping out.
class spell_azshara_bears_head_safe_fall : public AuraScript
{
    PrepareAuraScript(spell_azshara_bears_head_safe_fall);

    void HandleRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        AuraRemoveMode const removeMode = GetTargetApplication()->GetRemoveMode();
        if (removeMode != AURA_REMOVE_BY_EXPIRE && removeMode != AURA_REMOVE_BY_CANCEL)
            return;

        Player* player = GetTarget()->ToPlayer();
        if (!player)
            return;

        // Not from inside the aura's own removal; run in the player's next update (map thread). A cast outside Bear's Head fails.
        player->AddDelayedEvent(1, [player]()
        {
            if (player->IsInWorld() && player->GetAreaId() == AREA_BEARS_HEAD && !player->HasAura(SPELL_SAFE_FALL))
                player->CastSpell(player, SPELL_SAFE_FALL, true);
        });
    }

    void Register() override
    {
        AfterEffectRemove += AuraEffectRemoveFn(spell_azshara_bears_head_safe_fall::HandleRemove, EFFECT_0, SPELL_AURA_SAFE_FALL, AURA_EFFECT_HANDLE_REAL);
    }
};

// Xylem's Asylum 14299 abandoned on the plateau: the phase of both Xylem's Retreat portals and of Waning Sanity on the hub
// goes with the quest, and the only giver is Xylem's Image at the summit. The player is sent there (ours, as on MoP)
// by the spell Waning Sanity casts.
// Legion: OnQuestAbandon runs while the quest is still in the log; the cast waits for the player's own update.
class player_azshara_xylems_asylum_abandon : public PlayerScript
{
public:
    player_azshara_xylems_asylum_abandon() : PlayerScript("player_azshara_xylems_asylum_abandon") { }

    void OnQuestAbandon(Player* player, Quest const* quest) override
    {
        if (!quest || quest->GetQuestId() != QUEST_XYLEMS_ASYLUM)
            return;

        player->AddDelayedEvent(1, [player]()
        {
            if (player->IsInWorld() && player->IsAlive() && player->GetAreaId() == AREA_BEARS_HEAD)
                player->CastSpell(player, SPELL_ARCANE_PORTAL, true);
        });
    }
};

enum SpiritWorld
{
    NPC_DEAD_PLAYER                 = 37053,
    SPELL_FALL_TO_DEATH_AURA        = 75404,    // dummy aura naming 69812, removed by landing (AuraInterruptFlags 0x02000000) + REMOVE_AURA 68744
    SPELL_DEATH                     = 69812,    // phase mask 4 / phase 171, linked 94606 (pacify, silence, grey screen), summons 37053
    SPELL_DEATH_2                   = 94606,    // Death? 2: pacify + silence, grey screen 1426, allow only ability
    SPELL_CLONE_ME                  = 45204,    // the target takes the caster's look (mirror image data)
    PHASEMASK_SPIRIT_WORLD          = 4,        // Anara 37040 and the Spirit of Azuregos 36436
};

// Where a player falling from Ambitious Reach lands (the destination of 68744 is straight above it).
Position const SpiritWorldLandingSpot = { 3880.52f, -4902.86f, 146.7f, 0.88f };

// Fall to Death Portal 68744 (quest 14389 Wasn't It Obvious?). Ambitious Reach 196474 makes its user cast 69814, which
// force-casts this on him: he is moved above the refuge (spell_target_position) with Safe Fall 82655, and effect 2 ticks
// every 100 ms with Fall to Death Aura 75404 as its amount.
// Sourced (7.3.5 DB2): the chain 68744 -> 75404 -> 69812. The tick puts 75404 on the falling player; 75404's second effect
// removes this aura, and 75404 itself is removed by landing (SpellInterrupts: AuraInterruptFlags 0x02000000 = LANDING,
// removed in Player::HandleFall on the client's fall-land packet).
// Ours (as on MoP): 75404 is handed over only once the teleport is acknowledged and the player is in the air and not flying,
// and this aura gives up without a death when he is dead or outside Bear's Head, never airborne within 10 s (no
// destination) or still flying after 60 s (a druid's flight form).
// Legion: the tick waits out the near teleport (HandleMoveTeleportAck clears the semaphore and updates the area in one go),
// so the area test never sees the tower (area 8495) the cast started in.
class spell_azshara_fall_to_death_portal : public AuraScript
{
    PrepareAuraScript(spell_azshara_fall_to_death_portal);

    enum
    {
        MIN_AIRBORNE_HEIGHT     = 3,        // yd above the floor: higher than a jump, far below the 33 yd of the arrival
        NEVER_AIRBORNE_TIMEOUT  = 10000,
        FLYING_TIMEOUT          = 60000,
    };

    uint32 elapsed = 0;

    void HandlePeriodic(AuraEffect const* aurEff)
    {
        Player* player = GetTarget()->ToPlayer();
        if (!player || !player->IsInWorld())
            return;

        if (player->IsBeingTeleported())
            return;

        if (!player->IsAlive() || player->GetAreaId() != AREA_BEARS_HEAD)
        {
            Remove();
            return;
        }

        // Handed over already; 75404's REMOVE_AURA takes this aura away on the next update (Legion delays it 10 ms).
        if (player->HasAura(SPELL_FALL_TO_DEATH_AURA))
            return;

        elapsed += aurEff->GetPeriod() > 0 ? uint32(aurEff->GetPeriod()) : 100;

        // The movement flags are the client's and may predate the teleport; the height is the server's own.
        float const floorZ = player->GetHeight(player->GetPositionX(), player->GetPositionY(), player->GetPositionZ() + 0.5f);
        bool const airborne = player->IsFalling() || player->GetPositionZ() - floorZ >= float(MIN_AIRBORNE_HEIGHT);

        if (airborne && !player->IsFlying())
        {
            player->CastSpell(player, SPELL_FALL_TO_DEATH_AURA, true);
            return;
        }

        if (elapsed >= uint32(airborne ? FLYING_TIMEOUT : NEVER_AIRBORNE_TIMEOUT))
            Remove();
    }

    void Register() override
    {
        OnEffectPeriodic += AuraEffectPeriodicFn(spell_azshara_fall_to_death_portal::HandlePeriodic, EFFECT_2, SPELL_AURA_PERIODIC_DUMMY);
    }
};

// Fall to Death Aura 75404: removed by landing, whatever the height or speed of the fall ("even after casting Levitate you
// still die when you contact the ground", Wowhead 14389 2010-11-29). The script casts the spell the aura names when it goes
// that way: Death? 69812 - phase mask 4 / phase 171 with the grey screen, pacified and silenced (94606), where Anara and the
// Spirit of Azuregos stand, and Dead Player 37053 summoned on the spot. He is alive throughout ("does not count as a death in
// the statistics", Wowhead 14389 2012-02-26).
// Ours (as on MoP): Death? only for a living player in Bear's Head, cast in his next update.
// Legion: no areatrigger report as on MoP - the quest's credit is Legion's own SmartAI 36436 id 0 (players within 50 yd of the
// Spirit, found by phase mask, so only those under Death?); the landing spot is 46 yd from him.
class spell_azshara_fall_to_death_aura : public AuraScript
{
    PrepareAuraScript(spell_azshara_fall_to_death_aura);

    void HandleRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        if (GetTargetApplication()->GetRemoveMode() != AURA_REMOVE_BY_INTERRUPT)
            return;

        Player* player = GetTarget()->ToPlayer();
        if (!player)
            return;

        player->AddDelayedEvent(1, [player]()
        {
            if (!player->IsInWorld() || !player->IsAlive() || player->GetAreaId() != AREA_BEARS_HEAD)
                return;

            if (!player->HasAura(SPELL_DEATH))
                player->CastSpell(player, SPELL_DEATH, true);
        });
    }

    void Register() override
    {
        AfterEffectRemove += AuraEffectRemoveFn(spell_azshara_fall_to_death_aura::HandleRemove, EFFECT_0, SPELL_AURA_DUMMY, AURA_EFFECT_HANDLE_REAL);
    }
};

// Death? 69812: "Return me to life" (Anara's SmartAI removes 69812) brings the player back without the grey screen, so that he
// can attack, cast, mount and use the foot portal again.
// Legion: 69812's second effect (SPELL_AURA_LINKED) applies Death? 2 94606, but AuraEffect::HandleAuraLinked removes it with
// effect mask 9 (SpellAuraEffects.cpp:6673), and Unit::RemoveAura(spellId, caster, reqEffMask, mode) (Unit.cpp:5222) takes
// only an aura holding both effects 0 and 3; 94606 has effects 0-2, so the link never took it off and it stayed until the
// player walked out of Bear's Head (its AreaGroup 2103). The script takes it off with 69812, however 69812 goes.
class spell_azshara_death_spirit_world : public AuraScript
{
    PrepareAuraScript(spell_azshara_death_spirit_world);

    void HandleRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        GetTarget()->RemoveAurasDueToSpell(SPELL_DEATH_2);
    }

    void Register() override
    {
        AfterEffectRemove += AuraEffectRemoveFn(spell_azshara_death_spirit_world::HandleRemove, EFFECT_1, SPELL_AURA_LINKED, AURA_EFFECT_HANDLE_REAL);
    }
};

// Login: 75404 has no duration and is saved, so a player who logged out during the fall would carry it to his next landing
// in Bear's Head; it goes at load (ours). Death? 69812 is saved too, so a player who logs out in the spirit world comes back
// as a "ghost", but his body left the world with him: it is put back at the landing spot (ours).
// Legion: OnLoadFromDB runs before the player is on the map (player only); the summon waits for his first update on the map.
class player_azshara_spirit_world : public PlayerScript
{
public:
    player_azshara_spirit_world() : PlayerScript("player_azshara_spirit_world") { }

    void OnLoadFromDB(Player* player) override
    {
        player->RemoveAurasDueToSpell(SPELL_FALL_TO_DEATH_AURA);
    }

    void OnLogin(Player* player) override
    {
        // World thread: no aura read here; the event runs in the player's own update.
        player->AddDelayedEvent(1000, [player]()
        {
            if (player->IsInWorld() && player->IsAlive() && player->HasAura(SPELL_DEATH) && player->GetAreaId() == AREA_BEARS_HEAD)
                player->SummonCreature(NPC_DEAD_PLAYER, SpiritWorldLandingSpot, TEMPSUMMON_MANUAL_DESPAWN, 0, 0, player->GetGUID());
        });
    }
};

// Dead Player 37053: the third effect of Death? 69812 summons it where the player landed (SummonProperties 942: personal).
// Sourced: "if you talk to Anara and 'return' to the land of the living, you'll find your original body where you landed and
// 'died'" (Wowhead 14391, 2012-08-27).
// Ours (as on MoP): seen from both sides (spirit world and living), one body per player, gone when its owner leaves Bear's
// Head or the world, or after half an hour; a player in a shapeshift form leaves a body of his own race.
// Legion: a summon inherits the summoner's phase mask AND phase ids (Map::SummonCreature); the body gets mask 1 | 4 and no
// phase id, so the ghost (171) and the returned player both see it. Its template displays 169 / 27823 have no trigger flag,
// so the owner's native display is set before the clone. A summon made in the tick the player's phase changes may never
// reach his client (dc335855): the check also resends the body when the owner's client does not have it.
struct npc_azshara_dead_player : public ScriptedAI
{
    npc_azshara_dead_player(Creature* creature) : ScriptedAI(creature) { }

    enum
    {
        CHECK_INTERVAL  = 2000,
        MAX_LIFETIME    = 30 * MINUTE * IN_MILLISECONDS,
    };

    ObjectGuid ownerGuid;
    uint32 checkTimer = 1000;
    uint32 lifetime = 0;

    void IsSummonedBy(Unit* summoner) override
    {
        me->SetReactState(REACT_PASSIVE);
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);

        Player* owner = summoner ? summoner->ToPlayer() : nullptr;
        if (!owner)
        {
            me->DespawnOrUnsummon(1);
            return;
        }

        ownerGuid = owner->GetGUID();

        // One body per player: an earlier one (he was returned to life and fell again) goes.
        std::list<Creature*> bodies;
        me->GetCreatureListWithEntryInGrid(bodies, NPC_DEAD_PLAYER, 200.0f);
        for (Creature* body : bodies)
            if (body != me && body->isSummon() && body->ToTempSummon()->GetSummonerGUID() == ownerGuid)
                body->DespawnOrUnsummon();

        me->SetPhaseMask(PHASEMASK_NORMAL | PHASEMASK_SPIRIT_WORLD, false);
        me->SetPhaseId(std::set<uint32>(), false);

        me->SetDisplayId(owner->GetNativeDisplayId());
        owner->CastSpell(me, SPELL_CLONE_ME, true);
        if (owner->GetDisplayId() != owner->GetNativeDisplayId())
        {
            // No mirror image data is sent for a player out of his own shape: show the race's model without asking for it.
            me->SetDisplayId(owner->GetNativeDisplayId());
            me->RemoveFlag(UNIT_FIELD_FLAGS_2, UNIT_FLAG2_MIRROR_IMAGE);
        }

        me->SetStandState(UNIT_STAND_STATE_DEAD);
        me->UpdateObjectVisibility();
    }

    void AttackStart(Unit* /*who*/) override { }
    void MoveInLineOfSight(Unit* /*who*/) override { }

    void UpdateAI(uint32 diff) override
    {
        lifetime += diff;

        if (checkTimer > diff)
        {
            checkTimer -= diff;
            return;
        }

        checkTimer = CHECK_INTERVAL;

        Player* owner = ObjectAccessor::GetPlayer(*me, ownerGuid);
        if (!owner || !owner->IsInWorld() || owner->GetMapId() != me->GetMapId() || owner->GetAreaId() != AREA_BEARS_HEAD || lifetime >= MAX_LIFETIME)
        {
            me->DespawnOrUnsummon();
            return;
        }

        if (!owner->HaveAtClient(me))
            me->UpdateObjectVisibility();
    }
};

static void AddScriptsB3()
{
    RegisterAuraScript(spell_azshara_stone_detection_rephase);
    RegisterAuraScript(spell_azshara_bears_head_safe_fall);
    new player_azshara_xylems_asylum_abandon();
    RegisterAuraScript(spell_azshara_fall_to_death_portal);
    RegisterAuraScript(spell_azshara_fall_to_death_aura);
    RegisterAuraScript(spell_azshara_death_spirit_world);
    new player_azshara_spirit_world();
    RegisterCreatureAI(npc_azshara_dead_player);
}
} // namespace AzuregosRefuge
// --- end S-B3 ---

// --- S-B4e: 14423 Dozercism, 24436 Halo Drops, 14308 / 14310 Fireliminator ---

#include "MoveSpline.h"
#include "MoveSplineInit.h"
#include "Player.h"
#include "SmartAI.h"
#include "SpellInfo.h"
#include "SpellScript.h"
#include "Vehicle.h"

enum AzsharaAirbornePriests
{
    NPC_AZ_CLUBNIKS_DOZER               = 35526,
    NPC_AZ_AIRBORNE_GOBLIN_PRIEST       = 36552,

    SPELL_AZ_COSMETIC_PARACHUTE         = 56093,    // aura 4 dummy, permanent, its own visual (MoP: the Dozercism priest's addon aura)
    SPELL_AZ_MECHANICAL_DIFFICULTIES    = 67685,    // the idle dozer's stun (template addon)

    // Clubnik's Dozer SmartAI (sql 2026_12_29_70): idle = stunned by 67685 at its default faction; data 1 1 = the priest is
    // aboard (heard only while a priest is inbound); enraged = faction 14 until its reset restores the default one
    AZ_DOZER_FACTION_ENRAGED            = 14,
    AZ_DOZER_TARGET_LIST_FLARE_USER     = 1,
    AZ_DOZER_DATA_PRIEST_ABOARD         = 1,
};

// Slow Fall's terminal velocity, yd/s: how fast a priest comes down under his parachute (MoP's figure)
static float const AzPriestDescentSpeed = 7.0f;
// Dozercism: where the sniffed parachute path of the priest touched the ground (MoP's research); he is summoned at the same
// x, y at z 164.439 (the dozer's SmartAI, sql 2026_12_29_70), 10 yd from the dozer
static Position const AzDozercismLanding = { 2900.53f, -5027.48f, 127.281f, 5.67f };

// The descent both priests share. A creature summoned in the air without a Flight row in creature_template_movement has its
// gravity flags put back every update (Creature::UpdateMovementFlags), so the priest is not taken off gravity: he comes down
// on a flying spline at Slow Fall's speed under the parachute, as the Lost Isles paratroopers do (lost_isles.cpp, 25024),
// and is an ordinary ground creature when it ends. He is an active object for his whole short life (a summon beyond a
// player's view range would hang frozen in the air), never fights and cannot be fought.
struct npc_azshara_airborne_priest_base : public ScriptedAI
{
    npc_azshara_airborne_priest_base(Creature* creature) : ScriptedAI(creature) { }

    void InitializeAI() override
    {
        me->SetReactState(REACT_PASSIVE);
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);
    }

    void AttackStart(Unit* /*who*/) override { }
    void MoveInLineOfSight(Unit* /*who*/) override { }
    void EnterEvadeMode() override { }

    void IsSummonedBy(Unit* summoner) override
    {
        summonerGUID = summoner->GetGUID();
        if (!OnSummoned(summoner))
        {
            me->DespawnOrUnsummon();
            return;
        }

        me->setActive(true);
        landing = GetLandingPosition();
        if (me->GetPositionZ() - landing.GetPositionZ() < 1.0f)
        {
            Land();
            return;
        }

        me->CastSpell(me, SPELL_AZ_COSMETIC_PARACHUTE, true);
        descentLimit = uint32((me->GetPositionZ() - landing.GetPositionZ()) / AzPriestDescentSpeed * IN_MILLISECONDS) + 5000;
        Descend();
        descending = true;
    }

    void JustDied(Unit* /*killer*/) override
    {
        descending = false;
        landedTimer = 0;
        events.Reset();
        me->DespawnOrUnsummon(10000);
    }

    void UpdateAI(uint32 diff) override
    {
        if (descending)
        {
            descentTime += diff;
            if (me->movespline->Finalized())
            {
                // something stopped the flight short of the ground: float on down, unless it has taken far too long
                if (me->GetExactDist(&landing) > 2.0f && descentTime < descentLimit)
                    Descend();
                else
                    Land();
            }
            return;
        }

        // the landing may have teleported him in this tick: what turns or moves him waits for a later update
        if (landedTimer)
        {
            if (landedTimer <= diff)
            {
                landedTimer = 0;
                OnLanded();
            }
            else
                landedTimer -= diff;
            return;
        }

        events.Update(diff);
        while (uint32 eventId = events.ExecuteEvent())
            HandleEvent(eventId);
    }

protected:
    // false: the summon makes no sense (wrong summoner), leave at once
    virtual bool OnSummoned(Unit* summoner) = 0;
    virtual Position GetLandingPosition() const = 0;
    virtual void OnLanded() = 0;
    virtual void HandleEvent(uint32 eventId) = 0;

    Player* GetPlayer(ObjectGuid guid) const
    {
        Player* player = guid ? ObjectAccessor::GetPlayer(*me, guid) : nullptr;
        return player && player->IsInWorld() ? player : nullptr;
    }

    EventMap events;
    ObjectGuid summonerGUID;

private:
    void Descend()
    {
        me->GetMotionMaster()->MoveIdle();
        Movement::MoveSplineInit init(*me);
        init.MoveTo(landing.GetPositionX(), landing.GetPositionY(), landing.GetPositionZ(), false, true);
        init.SetFly();
        init.SetVelocity(AzPriestDescentSpeed);
        init.Launch();
    }

    void Land()
    {
        descending = false;
        me->RemoveAurasDueToSpell(SPELL_AZ_COSMETIC_PARACHUTE);
        // the flight was cut short: he is not left hanging in the air (the facing goes with the teleport)
        if (me->GetExactDist(&landing) > 2.0f)
        {
            me->StopMoving();
            me->NearTeleportTo(landing.GetPositionX(), landing.GetPositionY(), landing.GetPositionZ(), me->GetOrientation());
        }
        me->SetHomePosition(landing);
        landedTimer = 300;
    }

    Position landing;
    bool descending = false;
    uint32 descentTime = 0;
    uint32 descentLimit = 0;
    uint32 landedTimer = 0;
};

// Clubnik's Dozer's state, read from outside its SmartAI (this core's SmartAI has no phase accessor)
static bool AzDozerIsIdle(Creature* dozer)
{
    return dozer->IsAlive() && !dozer->IsInEvadeMode() && !dozer->isInCombat() && dozer->HasAura(SPELL_AZ_MECHANICAL_DIFFICULTIES)
        && dozer->getFaction() != AZ_DOZER_FACTION_ENRAGED;
}

static bool AzDozerIsEnraged(Creature* dozer)
{
    return dozer->IsAlive() && !dozer->IsInEvadeMode() && dozer->getFaction() == AZ_DOZER_FACTION_ENRAGED;
}

// Airdrop a Priest 68007 (Blessed Flaregun 49350, quest 14423). The flare is refused, not spent, when no dozer can take a
// priest: none in range ("Out of range"), or the one there is busy ("You can't do that right now") - enraged, walking home,
// dead, or a priest of an earlier flare still about, alive or dead. The dozer's phase is not readable from here: a priest near
// an idle dozer stands for "priest inbound", which also keeps the dozer's "summon despawned" row honest (that event cannot
// tell one priest from another).
class spell_azshara_airdrop_a_priest : public SpellScript
{
    PrepareSpellScript(spell_azshara_airdrop_a_priest);

    SpellCastResult CheckDozer()
    {
        std::list<Creature*> dozers;
        GetCaster()->GetCreatureListWithEntryInGrid(dozers, NPC_AZ_CLUBNIKS_DOZER, GetSpellInfo()->GetMaxRange(false));
        if (dozers.empty())
            return SPELL_FAILED_OUT_OF_RANGE;

        for (Creature* dozer : dozers)
        {
            if (!AzDozerIsIdle(dozer))
                continue;

            // FindNearestCreature's last argument is the alive state that must match: false finds only corpses
            if (dozer->FindNearestCreature(NPC_AZ_AIRBORNE_GOBLIN_PRIEST, 100.0f, true) || dozer->FindNearestCreature(NPC_AZ_AIRBORNE_GOBLIN_PRIEST, 100.0f, false))
                continue;

            return SPELL_CAST_OK;
        }

        return SPELL_FAILED_CANT_DO_THAT_RIGHT_NOW;
    }

    void Register() override
    {
        OnCheckCast += SpellCheckCastFn(spell_azshara_airdrop_a_priest::CheckDozer);
    }
};

// Airborne Goblin Priest 36552 (quest 14423 Dozercism). Clubnik's Dozer summons him when the Blessed Flaregun's flare reaches
// it while it is idle (its SmartAI, sql 2026_12_29_70) and keeps the flare's user in its target list 1.
// Sourced (MoP research: wiki, Wowhead 2013-08-02, broadcast texts 36503-36514): he parachutes in beside the dozer, greets the
// player by name, walks up to it, says two more lines and gets on the dozer, which only then becomes enraged and attackable;
// he bangs on it with a pickaxe and shouts the exorcism while it jumps about; if it is still alive after "I could use a little
// help here?" he dies and the dozer can still be killed for the credit; the lines of a win and of a reset.
// Ours (MoP's): the gaps between the lines, who tells whom (he tells the dozer he is aboard; he watches it for its death and
// its reset), that nothing can attack him, that he sends an enraged dozer home when it has had nobody to fight for 3 s, the
// mining emote state as the pickaxe, and the hops (every 4-7 s a 4-7 yd jump in a random direction while it fights). Not
// built, no spell id found: the cone of fire the wiki mentions.
struct npc_azshara_airborne_goblin_priest : public npc_azshara_airborne_priest_base
{
    npc_azshara_airborne_goblin_priest(Creature* creature) : npc_azshara_airborne_priest_base(creature) { }

    enum
    {
        SAY_GREETING            = 0,    // 36503, to the flare's user ($n, $g)
        SAY_GHOST               = 1,    // 36504
        SAY_EXORCISM            = 2,    // 36505
        SAY_LIVE_ONE            = 3,    // 36506
        SAY_CAST_OUT            = 4,    // 36507
        SAY_POWER_TOOLS         = 5,    // 36508
        SAY_HOLY_FIRE           = 6,    // 36509
        SAY_HELP                = 7,    // 36514
        SAY_WON_1               = 8,    // 36511
        SAY_WON_2               = 9,    // 36512
        SAY_RESET               = 10,   // 36513

        EVENT_GREETING          = 1,
        EVENT_WALK,
        EVENT_GHOST,
        EVENT_EXORCISM,
        EVENT_BOARD,
        EVENT_LIVE_ONE,
        EVENT_CAST_OUT,
        EVENT_POWER_TOOLS,
        EVENT_HOLY_FIRE,
        EVENT_HELP,
        EVENT_DIE,
        EVENT_WATCH_DOZER,
        EVENT_WON_2,
        EVENT_LEAVE,

        POINT_DOZER             = 1,

        WATCH_INTERVAL          = 500,
        IDLE_CHECKS_BEFORE_HOME = 6,    // an enraged dozer with nobody to fight for 3 s goes home
    };

    void MovementInform(uint32 type, uint32 id) override
    {
        // beside the dozer: the next line follows at once
        if (type == POINT_MOTION_TYPE && id == POINT_DOZER && walking)
        {
            walking = false;
            events.RescheduleEvent(EVENT_GHOST, 500);
        }
    }

protected:
    bool OnSummoned(Unit* summoner) override
    {
        return summoner->GetTypeId() == TYPEID_UNIT && summoner->GetEntry() == NPC_AZ_CLUBNIKS_DOZER;
    }

    Position GetLandingPosition() const override
    {
        return AzDozercismLanding;
    }

    void OnLanded() override
    {
        events.ScheduleEvent(EVENT_GREETING, 200);
    }

    void HandleEvent(uint32 eventId) override
    {
        switch (eventId)
        {
            case EVENT_GREETING:
                // the line names the flare's user ($n): it is not said when he is gone
                if (Player* player = GetFlareUser())
                {
                    me->SetFacingToObject(player);
                    Talk(SAY_GREETING, player->GetGUID());
                }
                events.ScheduleEvent(EVENT_WALK, 3500);
                break;
            case EVENT_WALK:
                WalkToDozer();
                break;
            case EVENT_GHOST:
                walking = false;
                if (Creature* dozer = GetDozer())
                    me->SetFacingToObject(dozer);
                Talk(SAY_GHOST);
                events.ScheduleEvent(EVENT_EXORCISM, 4000);
                break;
            case EVENT_EXORCISM:
                Talk(SAY_EXORCISM);
                events.ScheduleEvent(EVENT_BOARD, 3000);
                break;
            case EVENT_BOARD:
                Board();
                break;
            case EVENT_LIVE_ONE:
                Talk(SAY_LIVE_ONE);
                events.ScheduleEvent(EVENT_CAST_OUT, 5000);
                break;
            case EVENT_CAST_OUT:
                Talk(SAY_CAST_OUT);
                events.ScheduleEvent(EVENT_POWER_TOOLS, 5000);
                break;
            case EVENT_POWER_TOOLS:
                Talk(SAY_POWER_TOOLS);
                events.ScheduleEvent(EVENT_HOLY_FIRE, 5000);
                break;
            case EVENT_HOLY_FIRE:
                Talk(SAY_HOLY_FIRE);
                events.ScheduleEvent(EVENT_HELP, 6000);
                break;
            case EVENT_HELP:
                Talk(SAY_HELP);
                events.ScheduleEvent(EVENT_DIE, 4000);
                break;
            case EVENT_DIE:
                // the dozer outlived the exorcism: it goes on fighting and can still be killed for the credit
                events.Reset();
                Dismount();
                me->Kill(me);
                break;
            case EVENT_WATCH_DOZER:
                WatchDozer();
                break;
            case EVENT_WON_2:
                Talk(SAY_WON_2);
                events.ScheduleEvent(EVENT_LEAVE, 4000);
                break;
            case EVENT_LEAVE:
                me->DespawnOrUnsummon();
                break;
            default:
                break;
        }
    }

private:
    Creature* GetDozer() const
    {
        Creature* dozer = ObjectAccessor::GetCreature(*me, summonerGUID);
        return dozer && dozer->IsInWorld() ? dozer : nullptr;
    }

    // the player whose flare called the priest: the dozer's SmartAI stored him when the flare hit
    Player* GetFlareUser()
    {
        if (!flareUserGUID)
        {
            Creature* dozer = GetDozer();
            SmartAI* dozerAI = dozer && dozer->IsAIEnabled ? dynamic_cast<SmartAI*>(dozer->AI()) : nullptr;
            if (dozerAI)
            {
                if (ObjectList* stored = dozerAI->GetScript()->ResolveTargetList(AZ_DOZER_TARGET_LIST_FLARE_USER))
                {
                    for (WorldObject* object : *stored)
                    {
                        if (object->GetTypeId() == TYPEID_PLAYER)
                        {
                            flareUserGUID = object->GetGUID();
                            break;
                        }
                    }
                    delete stored;
                }
            }
        }

        return GetPlayer(flareUserGUID);
    }

    // "He walks up to the bulldozer": to its side, on the line he stands on
    void WalkToDozer()
    {
        Creature* dozer = GetDozer();
        float const gap = dozer ? dozer->GetObjectSize() + 2.0f : 0.0f;
        if (!dozer || me->GetExactDist2d(dozer->GetPositionX(), dozer->GetPositionY()) <= gap + 1.0f)
        {
            events.ScheduleEvent(EVENT_GHOST, 500);
            return;
        }

        float const angle = dozer->GetAngle(me);
        float x = dozer->GetPositionX() + gap * std::cos(angle);
        float y = dozer->GetPositionY() + gap * std::sin(angle);
        float z = dozer->GetPositionZ();
        me->UpdateGroundPositionZ(x, y, z);
        me->SetWalk(true);
        me->GetMotionMaster()->MovePoint(POINT_DOZER, x, y, z);
        walking = true;
        // the line waits for his arrival (MovementInform); this is the net under a move that never reports
        events.ScheduleEvent(EVENT_GHOST, 6000);
    }

    void Dismount()
    {
        me->SetUInt32Value(UNIT_FIELD_EMOTE_STATE, 0);
        if (me->GetVehicle())
            me->ExitVehicle();
    }

    void Board()
    {
        Creature* dozer = GetDozer();
        SmartAI* dozerAI = dozer && dozer->IsAIEnabled ? dynamic_cast<SmartAI*>(dozer->AI()) : nullptr;
        // still the stunned dozer that waits for him (vehicle 528 has one seat, 6106: not CAN_CONTROL, so the dozer keeps its
        // SmartAI while he rides)
        if (!dozerAI || !AzDozerIsIdle(dozer) || !dozer->GetVehicleKit() || !dozer->GetVehicleKit()->HasEmptySeat(0))
        {
            Leave(SAY_RESET);
            return;
        }

        me->EnterVehicle(dozer, 0, true);
        // "banging it with a pickaxe"
        me->SetUInt32Value(UNIT_FIELD_EMOTE_STATE, EMOTE_STATE_WORK_MINING);
        jumpTimer = urand(2000, 4000);
        // its SmartAI drops the stun and the immunity, turns hostile, emotes and goes for the flare's user. It hears this only
        // while a priest is inbound (phase 3): an idle dozer that did not turn was not waiting for him
        dozerAI->SetData(AZ_DOZER_DATA_PRIEST_ABOARD, AZ_DOZER_DATA_PRIEST_ABOARD);
        if (!AzDozerIsEnraged(dozer))
        {
            Leave(SAY_RESET);
            return;
        }

        events.ScheduleEvent(EVENT_LIVE_ONE, 2000);
        events.ScheduleEvent(EVENT_WATCH_DOZER, WATCH_INTERVAL);
    }

    // the possessed dozer jumps about under its rider; the chase is taken up again when it lands
    void BuckDozer(Creature* dozer)
    {
        if (dozer->HasUnitState(UNIT_STATE_ROOT | UNIT_STATE_STUNNED | UNIT_STATE_JUMPING) || !dozer->getVictim())
            return;

        Position spot = dozer->GetFirstCollisionPosition(frand(4.0f, 7.0f), frand(0.0f, 2.0f * float(M_PI)));
        dozer->GetMotionMaster()->MoveJump(spot, 12.0f, 8.0f);
    }

    void WatchDozer()
    {
        Creature* dozer = GetDozer();
        if (!dozer || !dozer->IsAlive())
        {
            // killed while the priest lives
            events.Reset();
            Dismount();
            Talk(SAY_WON_1);
            events.ScheduleEvent(EVENT_WON_2, 4000);
            return;
        }

        if (!AzDozerIsEnraged(dozer))
        {
            // it reset: green and stunned again, the flare works again
            Leave(SAY_RESET);
            return;
        }

        if (dozer->isInCombat())
        {
            idleChecks = 0;
            if (jumpTimer <= WATCH_INTERVAL)
            {
                BuckDozer(dozer);
                jumpTimer = urand(4000, 7000);
            }
            else
                jumpTimer -= WATCH_INTERVAL;
        }
        else if (++idleChecks >= IDLE_CHECKS_BEFORE_HOME)
        {
            // enraged with nobody to fight (the flare's user died or left): its evade and reset restore the idle state
            if (dozer->IsAIEnabled)
                dozer->AI()->EnterEvadeMode();
            Leave(SAY_RESET);
            return;
        }

        events.ScheduleEvent(EVENT_WATCH_DOZER, WATCH_INTERVAL);
    }

    void Leave(uint8 text)
    {
        events.Reset();
        Dismount();
        Talk(text);
        events.ScheduleEvent(EVENT_LEAVE, 4000);
    }

    bool walking = false;
    uint32 jumpTimer = 0;
    uint32 idleChecks = 0;
    ObjectGuid flareUserGUID;
};

enum AzsharaHaloDrops
{
    NPC_AZ_WOUNDED_SOLDIER              = 36922,

    SPELL_AZ_RESURRECTION               = 69640,    // 3 s cast, a nearby Wounded Soldier still down (conditions, sql 2026_12_29_76)
    SPELL_AZ_PERMANENT_FEIGN_DEATH      = 29266,    // the soldier is still down (Legion = TDB 12.1; MoP 114371)

    AZ_PRIEST_DATA_SOLDIER_RAISED       = 1,        // Wounded Soldier SmartAI -> the priest whose Resurrection raised it
};

// Halo Drops: how far above the flare's spot the priest appears. Ours (MoP's), no source gives it.
static float const AzHaloDropHeight = 20.0f;
// Halo Drops: Sergeant Hort's camp on the Shattered Strand, where a raised soldier runs to, and how far he gets before his
// despawn hides him. Ours (MoP's).
static Position const AzHaloDropsCamp = { 3398.0f, -5655.1f, 7.3f, 0.0f };
static float const AzHaloSoldierRun = 20.0f;

// Airborne Priest 36937 (quest 24436 Halo Drops). Summon Airborne Priest 69624 (Sanctified Flaregun 49679) puts him in front of
// a Wounded Soldier that is still down, AzHaloDropHeight above the ground (spell_azshara_summon_airborne_priest).
// Sourced (MoP research: wiki, Wowhead comments; broadcast texts 36793-36809): he comes down from the air, says a landing
// line, raises the soldier with Resurrection 69640 and says an after-line; the credit is the flare user's. The sources are
// silent on groups: his group in reward distance shares it (the core's rule for event credit).
// Ours (MoP's): the height, the 8 s he stays after landing, that the soldier runs toward Sergeant Hort's camp, and the
// parachute (the sniffed data carries 56093 on the Dozercism priest only).
struct npc_azshara_airborne_priest : public npc_azshara_airborne_priest_base
{
    npc_azshara_airborne_priest(Creature* creature) : npc_azshara_airborne_priest_base(creature) { }

    enum
    {
        SAY_LANDING             = 0,
        SAY_AFTER_REVIVE        = 1,

        EVENT_AFTER_REVIVE      = 1,
        EVENT_LEAVE,
    };

    void SetData(uint32 id, uint32 /*value*/) override
    {
        // the soldier this priest's Resurrection hit has stood up (its SmartAI)
        if (id != AZ_PRIEST_DATA_SOLDIER_RAISED || credited)
            return;

        credited = true;
        // the flare's owner and, as for any event credit, his group within reward distance
        if (Player* player = GetPlayer(summonerGUID))
            player->RewardPlayerAndGroupAtEvent(NPC_AZ_WOUNDED_SOLDIER, player);
        events.ScheduleEvent(EVENT_AFTER_REVIVE, 1000);
    }

protected:
    bool OnSummoned(Unit* summoner) override
    {
        return summoner->GetTypeId() == TYPEID_PLAYER;
    }

    Position GetLandingPosition() const override
    {
        // back to where the spell had put its destination: on the soldier's own floor, in front of him. The height is not
        // searched from up here (a roof or a branch between the two would win); only the last step is left to the map.
        Position landing = me->GetPosition();
        landing.m_positionZ -= AzHaloDropHeight;
        float ground = me->GetMap()->GetHeight(me->GetPhases(), landing.GetPositionX(), landing.GetPositionY(), landing.GetPositionZ() + 2.0f);
        if (ground > INVALID_HEIGHT && std::fabs(ground - landing.GetPositionZ()) <= 3.0f)
            landing.m_positionZ = ground;
        return landing;
    }

    void OnLanded() override
    {
        Creature* soldier = FindSoldier(true);
        if (!soldier)
        {
            // somebody else's priest was quicker
            events.ScheduleEvent(EVENT_LEAVE, 3000);
            return;
        }

        me->SetFacingToObject(soldier);
        if (Player* player = GetPlayer(summonerGUID))
            Talk(SAY_LANDING, player->GetGUID());
        else
            Talk(SAY_LANDING);
        me->CastSpell(soldier, SPELL_AZ_RESURRECTION, false);
        events.ScheduleEvent(EVENT_LEAVE, 8000);
    }

    void HandleEvent(uint32 eventId) override
    {
        switch (eventId)
        {
            case EVENT_AFTER_REVIVE:
                if (Player* player = GetPlayer(summonerGUID))
                    Talk(SAY_AFTER_REVIVE, player->GetGUID());
                else
                    Talk(SAY_AFTER_REVIVE);
                SendSoldierOff();
                break;
            case EVENT_LEAVE:
                me->DespawnOrUnsummon();
                break;
            default:
                break;
        }
    }

private:
    // the nearest soldier within 15 yd that is still down (down = true) or has just been raised
    Creature* FindSoldier(bool down) const
    {
        Creature* soldier = nullptr;
        std::list<Creature*> soldiers;
        me->GetCreatureListWithEntryInGrid(soldiers, NPC_AZ_WOUNDED_SOLDIER, 15.0f);
        for (Creature* candidate : soldiers)
            if (candidate->IsAlive() && candidate->HasAura(SPELL_AZ_PERMANENT_FEIGN_DEATH) == down
                && (!soldier || me->GetExactDist(candidate) < me->GetExactDist(soldier)))
                soldier = candidate;
        return soldier;
    }

    // "The Wounded Soldier then runs off": the one just raised, toward the camp. The point is taken along the ground (it stops
    // at the first obstacle) and the move is pathfound, so slopes and the waterline are followed.
    void SendSoldierOff()
    {
        Creature* soldier = FindSoldier(false);
        if (!soldier)
            return;

        float const reach = std::min(AzHaloSoldierRun, soldier->GetExactDist2d(AzHaloDropsCamp.GetPositionX(), AzHaloDropsCamp.GetPositionY()));
        Position spot = soldier->GetFirstCollisionPosition(reach, soldier->GetAngle(&AzHaloDropsCamp) - soldier->GetOrientation());
        soldier->SetWalk(false);
        soldier->GetMotionMaster()->MovePoint(0, spot);
    }

    bool credited = false;
};

// Summon Airborne Priest 69624 (Sanctified Flaregun 49679, quest 24436). Effect 0 summons the priest in front of a nearby
// Wounded Soldier still down (conditions, sql 2026_12_29_76; without such a soldier the core fails the cast itself with
// "Invalid target", Spell::SelectImplicitNearbyTargets). This core has no destination hook: the summon point is lifted in
// the effect handler, which runs before the summon (Spell::HandleEffects), so that the priest drops in.
class spell_azshara_summon_airborne_priest : public SpellScript
{
    PrepareSpellScript(spell_azshara_summon_airborne_priest);

    void LiftSummonPoint(SpellEffIndex /*effIndex*/)
    {
        if (WorldLocation* dest = GetHitDest())
            dest->m_positionZ += AzHaloDropHeight;
    }

    void Register() override
    {
        OnEffectHit += SpellEffectFn(spell_azshara_summon_airborne_priest::LiftSummonPoint, EFFECT_0, SPELL_EFFECT_SUMMON);
    }
};

// Extinguish 68283 (Fireliminator X-21 49132, quests 14308 and 14310): "Requires Opposable Thumbs" in an animal form (sourced:
// MoP research, the retail error of this item). Legion's conditions have no ErrorType, so the custom error comes from here;
// the script runs before the core's own shapeshift check (Spell::CheckCast). The form is checked, not MoP's aura list (783
// is a dummy master aura in 7.3.5). Whom the spray reaches is decided by entry in conditions 13/1/68283 (sql 2026_12_29_72),
// not by selectability: the lab fires are not selectable.
class spell_azshara_fireliminator : public SpellScript
{
    PrepareSpellScript(spell_azshara_fireliminator);

    SpellCastResult CheckThumbs()
    {
        switch (GetCaster()->GetShapeshiftForm())
        {
            case FORM_CAT:
            case FORM_TRAVEL:
            case FORM_AQUA:
            case FORM_BEAR:
            case FORM_GHOSTWOLF:
            case FORM_FLIGHT_EPIC:
            case FORM_FLIGHT:
                SetCustomCastResultMessage(SPELL_CUSTOM_ERROR_REQUIRE_OPPOSABLE_THUMBS);
                return SPELL_FAILED_CUSTOM_ERROR;
            default:
                return SPELL_CAST_OK;
        }
    }

    void Register() override
    {
        OnCheckCast += SpellCheckCastFn(spell_azshara_fireliminator::CheckThumbs);
    }
};

// --- S-B5: Nine's Plan (14408), Raptor Raptor Rocket (14422) ---


enum AzsharaSecretLab
{
    QUEST_NINES_PLAN                    = 14408,
    SPELL_SEE_BUZZER_SPARKLES           = 96302,
    DATA_ARCHIVES_OPEN                  = 1,
};

// Secret Lab Archives 196475 (Nine's Plan): the Mutant Goblin's summon row and the Emergency Hatch Release open it
// through SetData. SmartAI's own ACTIVATE_GOBJECT sets the door ready first (SmartScript.cpp, SMART_ACTION_ACTIVATE_GOBJECT)
// and so shuts a door that is still open: a second ring or the hatch inside the 3 s would close it on the player.
struct go_azshara_secret_lab_archives : public GameObjectAI
{
    go_azshara_secret_lab_archives(GameObject* gameObject) : GameObjectAI(gameObject) { }

    bool wasOpen = false;

    void SetData(uint32 type, uint32 /*value*/) override
    {
        if (type == DATA_ARCHIVES_OPEN && go->getLootState() == GO_READY)
            go->UseDoorOrButton();
    }

    // OnStateChanged(GO_ACTIVATED) arrives twice per opening for a door (SetLootState and UseDoorOrButton): the
    // closing is read off the loot state instead.
    void UpdateAI(uint32 /*diff*/) override
    {
        bool open = go->getLootState() == GO_ACTIVATED;
        if (wasOpen && !open)
        {
            // Ring Buzzer 68752 took the buzzer's sparkles away (it removes 96302); spell_area gives them back only at
            // the next area or quest update. Once the door has shut they mark the buzzer again for whoever still
            // needs the plans.
            std::list<Player*> players;
            go->GetPlayerListInGrid(players, 40.0f);
            for (Player* player : players)
                if (player->IsAlive() && player->GetQuestStatus(QUEST_NINES_PLAN) == QUEST_STATUS_INCOMPLETE &&
                    !player->HasAura(SPELL_SEE_BUZZER_SPARKLES))
                    player->CastSpell(player, SPELL_SEE_BUZZER_SPARKLES, true);
        }
        wasOpen = open;
    }
};

// Raptor Raptor Rocket (14422). The design is in the 7.3.5 spell data (field-identical to 5.4.8):
//   Specimen Cage 196486 (goober, usable while 14422 is incomplete) casts 68796 on its opener
//   -> the opener casts 68801 "Raptor Cage: Cue from Player" (dummy on one Experimental Raptor 36509 within 10 yd)
//      68801 takes one target at random and the cages stand 13 yd apart, so the cue could reach the neighbour's
//      raptor: here the opened cage itself tells its own raptor who opened it (go_azshara_specimen_cage)
//   -> the caged raptor casts 69707 "Unleash the Raptor" on him
//   -> he casts 69704 "Babysitting Raptors" on himself: vehicle kit 523 (five seats), one stack per raptor, and a
//      Nine's Baby Raptor 36984 summoned where the caged raptor stood. The baby boards the player.
//   69704 is interrupted by mounting, entering a vehicle, stealth / invisibility / immunity and a map change; the
//   babies then drop off and run away.
//   The Velocistar 36527 casts 68822 "Cue from Rocket to Player" on a carrier
//   -> he casts 68823 "Cue from Player to Raptors" (target type 105, not implemented: see its script)
//   -> each baby casts 68836 "Cancel Player Vehicle Aura" on him (kill credit 36534 + script effect: one stack off)
//      and leaves for the rocket.
// Ours (no source): radii, timings, the walk point and the flight of the launch scene.

#include "MoveSplineInit.h"

enum RaptorRaptorRocket
{
    QUEST_RAPTOR_RAPTOR_ROCKET          = 14422,

    NPC_SUBJECT_NINE                    = 36500,
    NPC_EXPERIMENTAL_RAPTOR             = 36509,
    NPC_THE_VELOCISTAR                  = 36527,
    NPC_NINES_BABY_RAPTOR               = 36984,

    SPELL_SELF_STUN_FOREVER             = 31539,
    SPELL_ROCKET_BLAST                  = 66110,    // dummy aura on self, no duration (DurationIndex 21), visual 14050 only
    SPELL_CUE_FROM_ROCKET_TO_PLAYER     = 68822,
    SPELL_CANCEL_PLAYER_VEHICLE_AURA    = 68836,
    SPELL_BABYSITTING_RAPTORS           = 69704,
    SPELL_UNLEASH_THE_RAPTOR            = 69707,

    MAX_BABY_RAPTORS                    = 5,        // 69704 stacks to 5, vehicle 523 has five seats

    RAPTOR_BACK_AFTER_OPENING           = 118,      // s; the cage closes again after 120 (Data3), it never despawns
    ROCKET_BACK_AFTER_LEAVING           = 20,       // s after the rocket left the sky
    NINE_BACK_AFTER_BOARDING            = 40,       // s after she hopped in

    DATA_RAPTOR_RELEASED                = 1,
    ACTION_BABY_DELIVER                 = 1,
    ACTION_ROCKET_LAUNCH                = 1,

    SAY_NINE_PROGENY                    = 0,
    SAY_NINE_FAREWELL                   = 1,
    SAY_NINE_CANDLE                     = 2,
};

// The parked rocket (spawn 147004001) and the spot beside it where Nine stops.
static Position const velocistarPos   = { 2595.4f,  -5704.25f, 111.057f, 0.0f };
static Position const nineAtRocketPos = { 2592.95f, -5703.73f, 110.9f,   0.0f };

static uint32 CarriedRaptors(Unit const* unit)
{
    if (Aura const* aura = unit->GetAura(SPELL_BABYSITTING_RAPTORS))
        return aura->GetStackAmount();
    return 0;
}

// Unit::RemoveVehicleKit does nothing while the player is teleporting, so a 69704 removed by a map change can leave
// its kit behind, and Unit::CreateVehicleKit would build a second one over it at the next cage. Drop such a kit.
static void RemoveStaleRaptorKit(Player* player)
{
    if (Vehicle* kit = player->GetVehicleKit())
        if (kit->GetRecAura() == SPELL_BABYSITTING_RAPTORS && !player->HasAura(SPELL_BABYSITTING_RAPTORS))
            player->RemoveVehicleKit();
}

// Experimental Raptor 36509: sits in its Specimen Cage until the opener's cue arrives.
struct npc_azshara_experimental_raptor : public ScriptedAI
{
    npc_azshara_experimental_raptor(Creature* creature) : ScriptedAI(creature) { }

    bool released = false;
    uint32 sinceOpened = 0;     // ms since the cage was opened
    uint32 leaveAfter = 0;      // ms after the opening at which the raptor is gone

    void Reset() override
    {
        released = false;
        sinceOpened = 0;
        leaveAfter = 0;
        me->SetVisible(true);
        me->SetReactState(REACT_PASSIVE);
    }

    uint32 GetData(uint32 type) const override
    {
        return type == DATA_RAPTOR_RELEASED && released ? 1 : 0;
    }

    // From its cage (go_azshara_specimen_cage): this player has opened it.
    void SetGUID(ObjectGuid const& guid, int32 /*type*/) override
    {
        if (released)
            return;

        Player* player = ObjectAccessor::GetPlayer(*me, guid);
        if (!player || !player->IsAlive())
            return;

        released = true;
        sinceOpened = 0;

        // A sixth raptor finds no room and runs away.
        if (CarriedRaptors(player) >= MAX_BABY_RAPTORS)
        {
            me->SetWalk(false);
            me->GetMotionMaster()->MovePoint(0, me->GetNearPosition(10.0f, frand(0.0f, float(2 * M_PI))));
            leaveAfter = 2500;
            return;
        }

        // Mounting drops the raptors, so nobody carries them mounted: the raptor in the face takes the rider off his
        // mount (ours). Dismounting later would also remove the kit under the aura (Unit::Dismount removes any kit).
        if (player->IsMounted())
        {
            player->Dismount();
            player->RemoveAurasByType(SPELL_AURA_MOUNTED);
        }

        RemoveStaleRaptorKit(player);

        // 69704 summons the baby where this raptor stands (the triggered chain runs at once); the baby takes its place.
        me->CastSpell(player, SPELL_UNLEASH_THE_RAPTOR, true);
        me->SetVisible(false);
        leaveAfter = 1000;
    }

    void UpdateAI(uint32 diff) override
    {
        if (!leaveAfter)
            return;

        sinceOpened += diff;
        if (sinceOpened < leaveAfter)
            return;

        // Back in the cage 118 s after the opening, two seconds before the cage closes again. A forced respawn timer
        // sets exactly that (Creature::ForcedDespawn: respawn delay = the timer, corpse delay 0).
        uint32 back = RAPTOR_BACK_AFTER_OPENING - std::min<uint32>(sinceOpened / IN_MILLISECONDS, RAPTOR_BACK_AFTER_OPENING - 1);
        leaveAfter = 0;
        me->DespawnOrUnsummon(0, Seconds(back));
    }
};

// Specimen Cage 196486: tells its own raptor who opened it, and does not stay open on nothing.
struct go_azshara_specimen_cage : public GameObjectAI
{
    go_azshara_specimen_cage(GameObject* gameObject) : GameObjectAI(gameObject) { }

    bool closeAgain = false;

    // GameObject::Use (goober) -> SetLootState(GO_ACTIVATED, user), after ActivateToQuest let the user through.
    void OnStateChanged(uint32 state, Unit* unit) override
    {
        if (state != GO_ACTIVATED || !unit || !unit->IsPlayer())
            return;

        std::list<Creature*> raptors;
        go->GetCreatureListWithEntryInGrid(raptors, NPC_EXPERIMENTAL_RAPTOR, 4.0f);
        for (Creature* raptor : raptors)
        {
            if (!raptor->IsAlive() || !raptor->IsAIEnabled || raptor->AI()->GetData(DATA_RAPTOR_RELEASED))
                continue;

            raptor->AI()->SetGUID(unit->GetGUID(), 0);
            if (raptor->AI()->GetData(DATA_RAPTOR_RELEASED))
                return;
        }

        // Nobody home: close on the next update (GameObject::Use is still setting this opening up).
        closeAgain = true;
    }

    void UpdateAI(uint32 /*diff*/) override
    {
        if (!closeAgain)
            return;

        closeAgain = false;
        if (go->getLootState() == GO_ACTIVATED)
        {
            // as the goober's own auto-close does (GameObject::Update, GO_ACTIVATED)
            go->RemoveFlag(GAMEOBJECT_FIELD_FLAGS, GO_FLAG_IN_USE);
            go->SetLootState(GO_JUST_DEACTIVATED);
        }
    }
};

// Nine's Baby Raptor 36984: summoned by 69704 for one player, rides him until delivered or dropped.
struct npc_azshara_nines_baby_raptor : public ScriptedAI
{
    npc_azshara_nines_baby_raptor(Creature* creature) : ScriptedAI(creature) { }

    enum State
    {
        STATE_NONE,
        STATE_BOARDING,     // summoned, about to jump on the owner
        STATE_SEATING,      // ride aura cast, waiting for the seat
        STATE_RIDING,
        STATE_DONE,         // delivered or running off
    };

    ObjectGuid ownerGUID;
    State state = STATE_NONE;
    uint32 timer = 0;
    Position ownerPos;      // where the owner was at the last update while riding
    bool hasOwnerPos = false;

    void Reset() override
    {
        me->SetReactState(REACT_PASSIVE);
    }

    void IsSummonedBy(Unit* summoner) override
    {
        if (!summoner || !summoner->IsPlayer())
        {
            me->DespawnOrUnsummon(1);
            return;
        }

        ownerGUID = summoner->GetGUID();
        state = STATE_BOARDING;
        timer = 400;
    }

    void DoAction(int32 const action) override
    {
        if (action != ACTION_BABY_DELIVER || state != STATE_RIDING)
            return;

        state = STATE_DONE;

        // Credit and one stack off; the last stack takes the aura and the kit away, which unseats every baby.
        if (Player* owner = ObjectAccessor::GetPlayer(*me, ownerGUID))
            me->CastSpell(owner, SPELL_CANCEL_PLAYER_VEHICLE_AURA, true);

        me->ExitVehicle();
        me->GetMotionMaster()->MoveJump(velocistarPos, 20.0f, 10.0f);
        me->DespawnOrUnsummon(1500);
    }

    // The baby is not on its owner (any more) and was not delivered: it runs away.
    void RunOff()
    {
        state = STATE_DONE;
        me->ExitVehicle();
        me->SetWalk(false);
        me->GetMotionMaster()->MovePoint(0, me->GetNearPosition(12.0f, frand(0.0f, float(2 * M_PI))));
        me->DespawnOrUnsummon(3000);
    }

    void UpdateAI(uint32 diff) override
    {
        if (state == STATE_NONE || state == STATE_DONE)
            return;

        Player* owner = ObjectAccessor::GetPlayer(*me, ownerGUID);
        if (!owner || !owner->IsInWorld())
        {
            state = STATE_DONE;
            me->DespawnOrUnsummon(1);
            return;
        }

        // The kit marks its owner as a player vehicle whenever a seat is free (Vehicle constructor, RemovePassenger),
        // and a group member could then board the carrier's face: the seats are the raptors'.
        owner->RemoveFlag(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_PLAYER_VEHICLE);

        switch (state)
        {
            case STATE_BOARDING:
                if (timer > diff)
                {
                    timer -= diff;
                    break;
                }

                if (!owner->IsAlive() || !owner->HasAura(SPELL_BABYSITTING_RAPTORS) || !owner->GetVehicleKit() ||
                    !owner->GetVehicleKit()->GetAvailableSeatCount())
                {
                    // one stack was added for this baby
                    owner->RemoveAuraFromStack(SPELL_BABYSITTING_RAPTORS);
                    RemoveStaleRaptorKit(owner);
                    RunOff();
                    break;
                }

                me->EnterVehicle(owner);
                state = STATE_SEATING;
                timer = 2000;
                break;
            case STATE_SEATING:
                if (me->GetVehicle())
                {
                    state = STATE_RIDING;
                    break;
                }

                if (timer > diff)
                {
                    timer -= diff;
                    break;
                }

                owner->RemoveAuraFromStack(SPELL_BABYSITTING_RAPTORS);
                RemoveStaleRaptorKit(owner);
                RunOff();
                break;
            case STATE_RIDING:
                if (me->GetVehicle())
                {
                    // The raptors go with the quest: handed in or abandoned, they leave. And with a teleport on the same
                    // map (hearth, portal), which shows as a jump no run, fall or flight path makes in one update.
                    QuestStatus status = owner->GetQuestStatus(QUEST_RAPTOR_RAPTOR_ROCKET);
                    bool teleported = hasOwnerPos && owner->GetExactDist(&ownerPos) > 80.0f;
                    ownerPos = owner->GetPosition();
                    hasOwnerPos = true;
                    if (teleported || (status != QUEST_STATUS_INCOMPLETE && status != QUEST_STATUS_COMPLETE))
                    {
                        owner->RemoveAurasDueToSpell(SPELL_BABYSITTING_RAPTORS);
                        RemoveStaleRaptorKit(owner);
                        RunOff();
                        break;
                    }

                    // belt for the flag above: a player who got onto the kit all the same is set down
                    if (Vehicle* kit = owner->GetVehicleKit())
                    {
                        std::vector<Player*> riders;
                        for (SeatMap::const_iterator itr = kit->Seats.begin(); itr != kit->Seats.end(); ++itr)
                            if (itr->second.Passenger.Guid.IsPlayer())
                                if (Player* rider = ObjectAccessor::GetPlayer(*me, itr->second.Passenger.Guid))
                                    riders.push_back(rider);

                        for (Player* rider : riders)
                            rider->ExitVehicle();
                    }
                    break;
                }

                // Unseated without a delivery: the aura went (mount, vehicle, stealth, map change, death, clicked off)
                // or the kit went from under it. No baby stays behind on a stack.
                owner->RemoveAurasDueToSpell(SPELL_BABYSITTING_RAPTORS);
                RemoveStaleRaptorKit(owner);
                RunOff();
                break;
            default:
                break;
        }
    }
};

// The Velocistar 36527: the parked rocket beside Subject Nine. Stunned (template flag + Self Stun Forever from its
// template addon), so it looks for carriers on a timer, not through MoveInLineOfSight.
struct npc_azshara_velocistar : public ScriptedAI
{
    npc_azshara_velocistar(Creature* creature) : ScriptedAI(creature) { }

    TaskScheduler launchScheduler;
    bool launched = false;
    uint32 checkTimer = 1000;

    void Reset() override
    {
        launchScheduler.CancelAll();
        launched = false;
        checkTimer = 1000;
        me->SetReactState(REACT_PASSIVE);
        me->RemoveAurasDueToSpell(SPELL_ROCKET_BLAST);
        // a respawn does not restore unit_flags; the addon puts 31539 back itself
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_STUNNED);
        me->SetCanFly(false);
        me->SetDisableGravity(false);
        me->setActive(false);
    }

    void DoAction(int32 const action) override
    {
        if (action != ACTION_ROCKET_LAUNCH || launched)
            return;

        launched = true;
        me->setActive(true);    // seen from afar while it climbs; its cell keeps updating
        me->RemoveAurasDueToSpell(SPELL_SELF_STUN_FOREVER);
        me->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_STUNNED);
        me->CastSpell(me, SPELL_ROCKET_BLAST, true);

        launchScheduler.Schedule(Milliseconds(1500), [this](TaskContext /*context*/)
        {
            // creature_template_movement Flight 1 keeps UpdateMovementFlags from undoing this in the air
            me->SetCanFly(true);
            me->SetDisableGravity(true);

            // straight up 150 yd: one short spline, well inside the +-128 yd compression limit per half
            Movement::MoveSplineInit init(*me);
            init.MoveTo(me->GetPositionX(), me->GetPositionY(), me->GetPositionZ() + 150.0f, false);
            init.SetFly();
            init.SetVelocity(18.0f);
            init.Launch();

            launchScheduler.Schedule(Milliseconds(8500), [this](TaskContext /*context*/)
            {
                me->DespawnOrUnsummon(0, Seconds(ROCKET_BACK_AFTER_LEAVING));
            });
        });
    }

    void UpdateAI(uint32 diff) override
    {
        launchScheduler.Update(diff);

        if (launched)
            return;

        if (checkTimer > diff)
        {
            checkTimer -= diff;
            return;
        }
        checkTimer = 1000;

        // At the rocket or at Subject Nine beside it (12 yd apart): the hand-over happens where she greets them.
        Creature* nine = me->FindNearestCreature(NPC_SUBJECT_NINE, 30.0f);
        std::list<Player*> players;
        me->GetPlayerListInGrid(players, 25.0f);
        for (Player* player : players)
        {
            if (!player->IsAlive() || !player->HasAura(SPELL_BABYSITTING_RAPTORS))
                continue;

            if (!me->IsWithinDist(player, 10.0f) && !(nine && nine->IsWithinDist(player, 10.0f)))
                continue;

            // Only for a player on the quest (the babies leave a player who handed it in or abandoned it).
            QuestStatus status = player->GetQuestStatus(QUEST_RAPTOR_RAPTOR_ROCKET);
            if (status == QUEST_STATUS_INCOMPLETE || status == QUEST_STATUS_COMPLETE)
                me->CastSpell(player, SPELL_CUE_FROM_ROCKET_TO_PLAYER, true);
        }
    }
};

// Subject Nine 36500: greets her progeny, and leaves on the rocket once Raptor Raptor Rocket is handed in.
struct npc_azshara_subject_nine : public ScriptedAI
{
    npc_azshara_subject_nine(Creature* creature) : ScriptedAI(creature) { }

    TaskScheduler leaveScheduler;
    bool leaving = false;
    uint32 progenyCooldown = 0;
    uint32 progenyCheck = 1000;

    void Reset() override
    {
        leaveScheduler.CancelAll();
        leaving = false;
        progenyCooldown = 0;
        progenyCheck = 1000;
        // also after an evade in the middle of her leaving
        me->SetUInt32Value(UNIT_FIELD_NPC_FLAGS, me->GetCreatureTemplate()->npcflag);
    }

    // Player::RewardQuest -> the giver's CreatureAI::OnQuestReward
    void OnQuestReward(Player* /*player*/, Quest const* quest) override
    {
        if (quest->GetQuestId() != QUEST_RAPTOR_RAPTOR_ROCKET || leaving)
            return;

        leaving = true;
        Talk(SAY_NINE_FAREWELL);

        // She stays a quest giver and ender until she hops in: others can still hand in while she walks.
        leaveScheduler.Schedule(Seconds(4), [this](TaskContext /*context*/)
        {
            me->SetWalk(true);
            me->GetMotionMaster()->MovePoint(1, nineAtRocketPos);
        });

        leaveScheduler.Schedule(Milliseconds(9500), [this](TaskContext /*context*/)
        {
            if (Creature* rocket = me->FindNearestCreature(NPC_THE_VELOCISTAR, 40.0f))
                me->SetFacingToObject(rocket);
            Talk(SAY_NINE_CANDLE);
        });

        leaveScheduler.Schedule(Milliseconds(11500), [this](TaskContext /*context*/)
        {
            me->SetUInt32Value(UNIT_FIELD_NPC_FLAGS, 0);
            me->GetMotionMaster()->MoveJump(velocistarPos, 10.0f, 8.0f);
        });

        leaveScheduler.Schedule(Milliseconds(12500), [this](TaskContext /*context*/)
        {
            if (Creature* rocket = me->FindNearestCreature(NPC_THE_VELOCISTAR, 40.0f))
                if (rocket->IsAIEnabled)
                    rocket->AI()->DoAction(ACTION_ROCKET_LAUNCH);
            // back at her spot with her flags 40 s later
            me->DespawnOrUnsummon(0, Seconds(NINE_BACK_AFTER_BOARDING));
        });
    }

    void UpdateAI(uint32 diff) override
    {
        leaveScheduler.Update(diff);

        if (progenyCooldown)
            progenyCooldown = progenyCooldown > diff ? progenyCooldown - diff : 0;

        // A standing NPC gets MoveInLineOfSight only from relocation notifiers: look for carriers on a timer.
        if (progenyCheck > diff)
            progenyCheck -= diff;
        else
        {
            progenyCheck = 1000;
            if (!leaving && !progenyCooldown)
            {
                std::list<Player*> players;
                me->GetPlayerListInGrid(players, 15.0f);
                for (Player* player : players)
                {
                    if (player->IsAlive() && player->HasAura(SPELL_BABYSITTING_RAPTORS))
                    {
                        Talk(SAY_NINE_PROGENY);
                        progenyCooldown = 30000;
                        break;
                    }
                }
            }
        }

        if (!UpdateVictim())
            return;

        DoMeleeAttackIfReady();
    }
};

// Babysitting Raptors 69704: only for a raptor that has just been let out, and the baby appears where that raptor is.
class spell_azshara_babysitting_raptors : public SpellScript
{
    PrepareSpellScript(spell_azshara_babysitting_raptors);

    Creature* FindReleasedRaptor()
    {
        Unit* caster = GetCaster();
        std::list<Creature*> raptors;
        caster->GetCreatureListWithEntryInGrid(raptors, NPC_EXPERIMENTAL_RAPTOR, 13.0f);

        Creature* nearest = nullptr;
        float nearestDist = 0.0f;
        for (Creature* raptor : raptors)
        {
            if (!raptor->IsAlive() || !raptor->IsAIEnabled || !raptor->AI()->GetData(DATA_RAPTOR_RELEASED))
                continue;

            float dist = caster->GetExactDist(raptor);
            if (!nearest || dist < nearestDist)
            {
                nearest = raptor;
                nearestDist = dist;
            }
        }

        return nearest;
    }

    SpellCastResult CheckCast()
    {
        // Without one the summon has no destination; a sixth stack has no seat.
        if (CarriedRaptors(GetCaster()) >= MAX_BABY_RAPTORS || !FindReleasedRaptor())
            return SPELL_FAILED_BAD_TARGETS;

        return SPELL_CAST_OK;
    }

    // Spell::SelectImplicitNearbyTargets calls this for TARGET_DEST_NEARBY_ENTRY after the condition search (13/2/69704)
    // found the nearest Experimental Raptor: the released one is the one in the opened cage.
    void SelectRaptor(WorldObject*& target)
    {
        if (Creature* raptor = FindReleasedRaptor())
            target = raptor;
    }

    void HandleAfterCast()
    {
        // the new kit has free seats and flags the player as a vehicle others may board: see the baby's UpdateAI
        GetCaster()->RemoveFlag(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_PLAYER_VEHICLE);
    }

    void Register() override
    {
        OnCheckCast += SpellCheckCastFn(spell_azshara_babysitting_raptors::CheckCast);
        OnObjectTargetSelect += SpellObjectTargetSelectFn(spell_azshara_babysitting_raptors::SelectRaptor, EFFECT_1, TARGET_DEST_NEARBY_ENTRY);
        AfterCast += SpellCastFn(spell_azshara_babysitting_raptors::HandleAfterCast);
    }
};

// Cue from Player to Raptors 68823: its target type (105) is not implemented (SpellInfo target table: NYI); the raptors
// are the caster's passengers.
class spell_azshara_cue_from_player_to_raptors : public SpellScript
{
    PrepareSpellScript(spell_azshara_cue_from_player_to_raptors);

    void HandleAfterCast()
    {
        Vehicle* kit = GetCaster()->GetVehicleKit();
        if (!kit)
            return;

        // collect first: the last delivery removes the kit
        std::vector<Creature*> babies;
        for (SeatMap::const_iterator itr = kit->Seats.begin(); itr != kit->Seats.end(); ++itr)
            if (Creature* passenger = ObjectAccessor::GetCreature(*GetCaster(), itr->second.Passenger.Guid))
                if (passenger->GetEntry() == NPC_NINES_BABY_RAPTOR && passenger->IsAIEnabled)
                    babies.push_back(passenger);

        for (Creature* baby : babies)
            baby->AI()->DoAction(ACTION_BABY_DELIVER);
    }

    void Register() override
    {
        AfterCast += SpellCastFn(spell_azshara_cue_from_player_to_raptors::HandleAfterCast);
    }
};

// Cancel Player Vehicle Aura 68836: effect 0 credits 36534 (group credit), effect 1 takes one raptor's stack off.
class spell_azshara_cancel_player_vehicle_aura : public SpellScript
{
    PrepareSpellScript(spell_azshara_cancel_player_vehicle_aura);

    void HandleScript(SpellEffIndex /*effIndex*/)
    {
        if (Unit* target = GetHitUnit())
            target->RemoveAuraFromStack(SPELL_BABYSITTING_RAPTORS);
    }

    void Register() override
    {
        OnEffectHitTarget += SpellEffectFn(spell_azshara_cancel_player_vehicle_aura::HandleScript, EFFECT_1, SPELL_EFFECT_SCRIPT_EFFECT);
    }
};

// --- end S-B5 ---

// --- S-B6: 14388 Azsharite Experiment Number Two ---

// 68710 - Shrunkified (Azsharite Experiment Number Two 14388, cast by Assistant Greely's gossip)
// A Rocketway Rat 36437 can be ridden only by a shrunk player (conditions 18/36437/68726, aura 68710 effect 0). The
// click flag is sent per player (Unit::BuildValuesUpdate hides UNIT_NPC_FLAG_SPELLCLICK when Player::canSeeSpellClickOn
// fails) and nothing re-sends it when an aura lands or fades: rats already in sight would stay unclickable after the
// shrink and clickable after it ends. Player::UpdateForQuestWorldObjects re-sends the flags of creatures whose click
// conditions name a quest (the rats' do), so it is called when the shrink lands and when it ends.
class spell_azshara_shrunkified : public AuraScript
{
    PrepareAuraScript(spell_azshara_shrunkified);

    void Refresh(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        if (Player* player = GetTarget()->ToPlayer())
            if (player->IsInWorld())
                player->UpdateForQuestWorldObjects();
    }

    void Register() override
    {
        AfterEffectApply += AuraEffectApplyFn(spell_azshara_shrunkified::Refresh, EFFECT_0, SPELL_AURA_MOD_SCALE, AURA_EFFECT_HANDLE_REAL);
        AfterEffectRemove += AuraEffectRemoveFn(spell_azshara_shrunkified::Refresh, EFFECT_0, SPELL_AURA_MOD_SCALE, AURA_EFFECT_HANDLE_REAL);
    }
};

// --- end S-B6 ---

// --- S-C1e: 14487 Still Beating Heart, 24449 Shore Leave ---

#include "PassiveAI.h"

enum AzsharaHeartOfArkkoroc
{
    QUEST_SHORE_LEAVE               = 24449,

    SPELL_HEART_OF_ARKKOROC         = 69437, // SET_VEHICLE_ID 557, area group 16 (Azshara); item 49642's spell, trigger 7
    NPC_HEART_OF_ARKKOROC           = 36854,
    ITEM_HEART_OF_ARKKOROC          = 49642,
    VEHICLE_HEART_CARRIER           = 557,   // one seat, 6527
    SEAT_HEART                      = 0,
    ZONE_AZSHARA                    = 16,

    HEART_CHECK_MS                  = 500,
    HEART_FIRST_CHECK_MS            = 250,
    HEART_SEAT_WAIT_MS              = 3000,  // a summoned Heart that is not seated by then is gone
    HEART_MAX_FAILED_SEATINGS       = 5,
    HEART_DEAD_RETRY_MS             = 1000,
};

// Gives the carry aura to a player who holds the Heart in his bags in Azshara and lacks it. Runs on the map thread (from
// the player's own delayed events). A dead player is looked at again every second while he is in Azshara with the Heart,
// so the Heart is back on his back once he lives (ours: the sources only say it is carried while in Azshara).
static void GiveHeartCarry(Player* player)
{
    if (!player->IsInWorld() || player->HasAura(SPELL_HEART_OF_ARKKOROC) || player->GetZoneId() != ZONE_AZSHARA
        || !player->HasItemCount(ITEM_HEART_OF_ARKKOROC, 1))
        return;

    if (!player->IsAlive() || player->GetVehicle())
    {
        player->AddDelayedEvent(HEART_DEAD_RETRY_MS, [player]() -> void { GiveHeartCarry(player); });
        return;
    }

    player->CastSpell(player, SPELL_HEART_OF_ARKKOROC, true);
}

// The hooks below run on the world thread (loot, quest accept, login: PROCESS_THREADUNSAFE handlers): the cast, which
// summons the Heart, is handed to the player's own delayed events, run in Unit::Update on the map thread.
static void ScheduleHeartCarry(Player* player, uint64 delay)
{
    player->AddDelayedEvent(delay, [player]() -> void { GiveHeartCarry(player); });
}

// 69437 Heart of Arkkoroc (Still Beating Heart 14487, Shore Leave 24449)
// What the player sees: from looting the Heart at the statue in the Ruins of Eldarath until it is handed to Captain Tork,
// and again from accepting Shore Leave until it is handed to Uncle Bedlam, a large red heart sits on his back for everyone
// to see. Sourced: Wowhead 14487, 2011-08-23 [+6] ("You can't carry it around on your back wherever you go ... It'll
// disappear as soon as you leave the area"); the aura is the item's own (ItemEffect 11238), and its vehicle 557 has one
// seat, 6527, attached to the back. Inferred: that the passenger is creature 36854 "Heart of Arkkoroc" (the Heart's model,
// summoned by no spell, spawned by neither TDB). Ours: every recast and the upkeep below.
//
// The aura gives the kit (AuraEffect::HandleAuraSetVehicle); this script puts the Heart in the seat and keeps it there
// twice a second while the aura lasts (OnAuraUpdate, map thread):
// - the Heart left the bags (hand-in to Tork or Bedlam, item destroyed or banked): the aura goes, the Heart with it;
// - the kit is gone though the aura is not (Unit::Dismount drops a player's kit whatever made it, also at the end of a
//   taxi flight): the aura is cast anew once he is on his feet and not on a vehicle;
// - the seat is empty (the first check after the cast, or the Heart was put off): a Heart is summoned and seated;
// - somebody else sits there (a raid member who used the empty seat, HandleRideVehicleInteract): he is put off.
// A kit of another kind (a vehicle mount, which replaces the kit) is left alone until it goes.
// The aura goes by itself on leaving Azshara (its area group), on a map change (interrupt flag) and on death.
// Legion's vehicle_template_accessory can seat an accessory on an aura-296 kit (-spell rows) but is not used: the aura is
// saved, and at login its handler runs inside Player::LoadFromDB on the world thread, where an accessory summon would be
// added to a map that is updating.
class spell_azshara_heart_of_arkkoroc : public AuraScript
{
    PrepareAuraScript(spell_azshara_heart_of_arkkoroc);

    uint32 _checkTimer = HEART_FIRST_CHECK_MS;
    uint32 _failedSeatings = 0;
    ObjectGuid _heartGuid;
    bool _restorePet = false;
    bool _restoreBattlePet = false;

    void AfterApply(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        Player* player = GetTarget()->ToPlayer();
        if (!player || !player->IsInWorld())    // loading: player_azshara_heart_carry casts it again once he is in
            return;

        // the empty seat marks the carrier as a vehicle raid members may board (Vehicle::Vehicle); the Heart takes it
        // at the first check
        player->RemoveFlag(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_PLAYER_VEHICLE);
        _checkTimer = HEART_FIRST_CHECK_MS;
    }

    // Script handlers run before the aura's own, so the kit still holds the Heart: it goes at once instead of being set
    // down at the player's feet.
    void OnRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        Unit* target = GetTarget();
        if (Vehicle* kit = target->GetVehicleKit())
            if (kit->GetVehicleInfo()->ID == VEHICLE_HEART_CARRIER)
                if (Unit* passenger = kit->GetPassenger(SEAT_HEART))
                    if (Creature* heart = passenger->ToCreature())
                        if (heart->GetEntry() == NPC_HEART_OF_ARKKOROC)
                            heart->DespawnOrUnsummon();

        if (Creature* heart = ObjectAccessor::GetCreature(*target, _heartGuid))
            if (heart->GetEntry() == NPC_HEART_OF_ARKKOROC && !heart->GetVehicle())
                heart->DespawnOrUnsummon();

        // died with the Heart: on his back again once he lives
        if (GetTargetApplication()->GetRemoveMode() == AURA_REMOVE_BY_DEATH)
            if (Player* player = target->ToPlayer())
                if (player->IsInWorld())
                    ScheduleHeartCarry(player, HEART_DEAD_RETRY_MS);
    }

    void SeatHeart(Player* player)
    {
        if (_failedSeatings >= HEART_MAX_FAILED_SEATINGS)
            return;

        // a Heart is on its way into the seat
        if (Creature* heart = ObjectAccessor::GetCreature(*player, _heartGuid))
            if (heart->IsInWorld() && heart->IsAlive() && heart->waitOnSeat)
                return;

        player->RemoveFlag(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_PLAYER_VEHICLE);

        TempSummon* heart = player->SummonCreature(NPC_HEART_OF_ARKKOROC, player->GetPosition(), TEMPSUMMON_MANUAL_DESPAWN);
        if (!heart)
        {
            ++_failedSeatings;
            TC_LOG_ERROR("scripts", "spell_azshara_heart_of_arkkoroc: could not summon the Heart of Arkkoroc for %s", player->GetName());
            return;
        }

        // seat 6527 has PASSENGER_NOT_SELECTABLE, which the core applies only to hidden passengers
        heart->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE);
        heart->SetReactState(REACT_PASSIVE);

        // AuraEffect::HandleAuraControlVehicle unsummons the carrier's pet and battle pet when anything boards him: they
        // are called back once the Heart sits (ours: nothing says the Heart sends pets away)
        _restorePet = _restorePet || !player->GetPetGUID().IsEmpty();
        _restoreBattlePet = _restoreBattlePet || !player->GetGuidValue(PLAYER_FIELD_SUMMONED_BATTLE_PET_GUID).IsEmpty();

        // Ride Vehicle Hardcoded on the carrier, triggered, seat 0; Vehicle::AddPassenger seats it at the Heart's next
        // update (VehicleJoinEvent)
        heart->EnterVehicle(player, SEAT_HEART, true);
        if (!heart->waitOnSeat && heart->GetVehicleBase() != player)
        {
            ++_failedSeatings;
            TC_LOG_ERROR("scripts", "spell_azshara_heart_of_arkkoroc: the Heart of Arkkoroc could not board %s", player->GetName());
            heart->DespawnOrUnsummon();
            return;
        }

        _heartGuid = heart->GetGUID();
    }

    void RestorePets(Player* player)
    {
        if (player->GetVehicle() || !player->IsAlive())
            return;

        if (_restorePet)
        {
            _restorePet = false;
            if (player->GetPetGUID().IsEmpty())
                player->ResummonPetTemporaryUnSummonedIfAny();
        }

        if (_restoreBattlePet)
        {
            _restoreBattlePet = false;
            if (player->GetGuidValue(PLAYER_FIELD_SUMMONED_BATTLE_PET_GUID).IsEmpty())
                player->SummonLastSummonedBattlePet();
        }
    }

    void HandleUpdate(uint32 diff)
    {
        if (_checkTimer > diff)
        {
            _checkTimer -= diff;
            return;
        }
        _checkTimer = HEART_CHECK_MS;

        Unit* owner = GetUnitOwner();
        Player* player = owner ? owner->ToPlayer() : nullptr;
        if (!player || !player->IsInWorld() || GetAura()->IsRemoved())
            return;

        // removals and recasts are left to the player's delayed events, outside this aura's own update
        if (!player->HasItemCount(ITEM_HEART_OF_ARKKOROC, 1))
        {
            player->AddDelayedEvent(1, [player]() -> void
            {
                if (player->IsInWorld() && player->HasAura(SPELL_HEART_OF_ARKKOROC) && !player->HasItemCount(ITEM_HEART_OF_ARKKOROC, 1))
                    player->RemoveAurasDueToSpell(SPELL_HEART_OF_ARKKOROC);
            });
            return;
        }

        Vehicle* kit = player->GetVehicleKit();
        if (!kit)
        {
            if (player->IsAlive() && !player->GetVehicle() && !player->isInFlight())
                player->AddDelayedEvent(1, [player]() -> void
                {
                    if (!player->IsInWorld() || player->GetVehicleKit() || !player->HasAura(SPELL_HEART_OF_ARKKOROC))
                        return;

                    player->RemoveAurasDueToSpell(SPELL_HEART_OF_ARKKOROC);
                    GiveHeartCarry(player);
                });
            return;
        }

        if (kit->GetVehicleInfo()->ID != VEHICLE_HEART_CARRIER)
            return;

        if (Unit* passenger = kit->GetPassenger(SEAT_HEART))
        {
            if (passenger->GetEntry() == NPC_HEART_OF_ARKKOROC && passenger->GetTypeId() == TYPEID_UNIT)
            {
                _heartGuid = passenger->GetGUID();
                _failedSeatings = 0;
                RestorePets(player);
            }
            else
                passenger->ExitVehicle();           // the next check seats the Heart
            return;
        }

        SeatHeart(player);
    }

    void Register() override
    {
        AfterEffectApply += AuraEffectApplyFn(spell_azshara_heart_of_arkkoroc::AfterApply, EFFECT_0, SPELL_AURA_SET_VEHICLE_ID, AURA_EFFECT_HANDLE_REAL);
        OnEffectRemove += AuraEffectRemoveFn(spell_azshara_heart_of_arkkoroc::OnRemove, EFFECT_0, SPELL_AURA_SET_VEHICLE_ID, AURA_EFFECT_HANDLE_REAL);
        OnAuraUpdate += AuraUpdateFn(spell_azshara_heart_of_arkkoroc::HandleUpdate);
    }
};

// 36854 Heart of Arkkoroc, the carried one. It exists only on the back of a player who has the carry aura. Off it (the
// kit was dropped by a dismount, a vehicle mount replaced the kit, the aura went) or not seated within 3 s of its summon,
// it is gone at once instead of standing at his feet; the carrier's upkeep seats a new one.
struct npc_azshara_heart_of_arkkoroc : public NullCreatureAI
{
    npc_azshara_heart_of_arkkoroc(Creature* creature) : NullCreatureAI(creature), _unseatedTime(0) { }

    void UpdateAI(uint32 diff) override
    {
        Unit* base = me->GetVehicleBase();
        if (!base)
        {
            _unseatedTime += diff;
            if (!me->waitOnSeat || _unseatedTime >= HEART_SEAT_WAIT_MS)
                me->DespawnOrUnsummon();
            return;
        }

        _unseatedTime = 0;
        if (base->GetTypeId() != TYPEID_PLAYER || base->GetVehicleKit() != me->GetVehicle()
            || !base->HasAura(SPELL_HEART_OF_ARKKOROC))
            me->DespawnOrUnsummon();
    }

private:
    uint32 _unseatedTime;
};

// The ways the carry aura is given, as item spell trigger 7 would on retail (Player::StoreItem casts trigger 5 only):
// - looting the Heart at the statue (Still Beating Heart): OnLootItem;
// - accepting Shore Leave, whose start item is the Heart: OnQuestAccept (the item is stored in AddQuest, before the hook);
// - logging in with it: the aura is saved, but its kit was made inside LoadFromDB before the player was in the world, and
//   no Heart sat in it. It is dropped and cast again once he is in;
// - coming (back) into Azshara with it: OnUpdateZone. Leaving Azshara removes the aura (its area group).
// Ending it needs no hook: the aura's upkeep removes it within half a second of the Heart leaving the bags (the hand-in to
// Tork, whose Shore Leave gives it back at once, and to Bedlam; abandoning Shore Leave destroys its start item, the Heart).
class player_azshara_heart_carry : public PlayerScript
{
public:
    player_azshara_heart_carry() : PlayerScript("player_azshara_heart_carry") { }

    void OnLootItem(Player* player, Item* item, uint32 /*count*/) override
    {
        if (item && item->GetEntry() == ITEM_HEART_OF_ARKKOROC)
            ScheduleHeartCarry(player, 1);
    }

    void OnQuestAccept(Player* player, Quest const* quest) override
    {
        if (quest && quest->GetQuestId() == QUEST_SHORE_LEAVE)
            ScheduleHeartCarry(player, 1);
    }

    void OnLogin(Player* player) override
    {
        player->AddDelayedEvent(1000, [player]() -> void
        {
            if (!player->IsInWorld())
                return;

            player->RemoveAurasDueToSpell(SPELL_HEART_OF_ARKKOROC);
            GiveHeartCarry(player);
        });
    }

    void OnUpdateZone(Player* player, uint32 newZone, uint32 /*newArea*/) override
    {
        if (newZone == ZONE_AZSHARA)
            ScheduleHeartCarry(player, 500);
    }
};

// --- S-C2: 14480 Extermination, 14484 Head of the Snake, 14485 Ticker Required, 14486 Handling the Goods (Gob Squad) ---

// Azshara, Ruins of Eldarath: the Gob Squad (Gob Squad Flare 49629 / 69310) of Extermination 14480, Head of the Snake
// 14484, Ticker Required 14485, Handling the Goods 14486 and Still Beating Heart 14487. Ported from MoP 5.4.8's
// zone_azshara_c2.cpp onto Legion's API; what differs from MoP is said where it is done.
//
// Who holds what:
//  - The squad exists while its owner carries Gob Squad Master Heartbeat 69555. The aura's script
//    (spell_azshara_gob_squad_heartbeat) is the squad controller: it ticks once a second on the owner and ends the squad
//    when its reason goes. Taking the aura off, by anything, sends the five away.
//  - The five goblins (npc_azshara_gob_squad_member) only follow, fight and talk. As a second line each leaves by himself
//    when his owner has carried no heartbeat for 3 s.
//  - The flare (spell_azshara_gob_squad_flare) always starts from nothing: it takes the aura and every squad member the
//    player still owns away first.
//  - Threads: the item use (CMSG_USE_ITEM), the gossip choice and the quest abandon are handled on the world thread in
//    this core (Opcodes.cpp: PROCESS_THREADUNSAFE) while the maps update on theirs; everything that touches the squad from
//    there is handed to the player's own delayed events (Unit::Update, map thread).

#include "CellImpl.h"
#include "DB2Stores.h"
#include "GridNotifiers.h"
#include "GridNotifiersImpl.h"
#include "Group.h"
#include "EasternKingdoms/Zones/zone_hillsbrad_scene.h"   // TalkToPlayer: a line to one player only (Legion's creature_text has no personal range)
#include <unordered_map>

namespace AzsharaGobSquad
{
enum GobSquad
{
    QUEST_EXTERMINATION             = 14480,
    QUEST_HEAD_OF_THE_SNAKE         = 14484,
    QUEST_TICKER_REQUIRED           = 14485,
    QUEST_HANDLING_THE_GOODS        = 14486,
    QUEST_STILL_BEATING_HEART       = 14487,

    NPC_TICKER                      = 36750,
    NPC_PATCH                       = 36780,
    NPC_VOLT                        = 36781,
    NPC_NEWT                        = 36782,
    NPC_GRIT                        = 36783,
    NPC_RUNESTONE_BUNNY             = 36843,
    NPC_SPITELASH_BATTLEMASTER      = 7885,
    NPC_SPITELASH_ENCHANTRESS       = 7886,
    NPC_SPITELASH_SERPENT_GUARD     = 6194,
    NPC_SPITELASH_MYRMIDON          = 6196,

    GO_SPITELASH_RUNESTONE          = 199333,

    SPELL_SUMMON_GRIT               = 69309,
    SPELL_SUMMON_PATCH              = 69311,
    SPELL_SUMMON_NEWT               = 69312,
    SPELL_SUMMON_VOLT               = 69313,
    SPELL_SUMMON_TICKER             = 69314,
    SPELL_MASTER_HEARTBEAT          = 69555,    // area aura (pet) on the owner, dummy, no duration: "the squad is with you"
    SPELL_PARACHUTE                 = 76403,    // Cosmetic - Parachute (one dummy aura on self, no duration)

    SPELL_VOLT_FLAMETHROWER         = 69359,
    SPELL_VOLT_HOOKED_NET           = 69360,
    SPELL_PATCH_HEAL_BOMB           = 69361,
    SPELL_PATCH_SHOOT               = 69362,
    SPELL_TICKER_AZSHARITE_GRENADE  = 69368,
    SPELL_GRIT_SHOOT                = 69373,
    SPELL_NEWT_SHOOT                = 69374,

    SPELL_EXPLODING_RUNESTONE       = 69417,    // knockback within 10 yd of the caster (conditions: players on 14485)
    SPELL_RUNESTONE_REMAINS         = 69418,    // 60 s visual on the caster
    // 69432 Spitelash Runestone Credit is not cast: it credits the caster's master and his whole group at once

    SUMMON_PROPERTIES_GOB_SQUAD     = 2541,     // of 69309-69314: Control ALLY, Title 0, Flags 0x70A (0x200: guardian)
    DISPLAY_INVISIBLE_BUNNY         = 17200,    // Runestone Bunny's invisible display (its other one, 20570, is an imp)

    ZONE_AZSHARA                    = 16,
    MAP_KALIMDOR                    = 1,

    // creature_text groups; 0-3 exist for all five
    SAY_SPOT                        = 0,
    SAY_KILL                        = 1,
    SAY_MEDIC                       = 2,
    SAY_GESTURE_REPLY               = 3,
    SAY_PATCH_REPORT                = 4,
    SAY_PATCH_ORDER                 = 5,
    SAY_PATCH_READY                 = 6,
    SAY_TICKER_ON_IT                = 4,
    SAY_TICKER_ALMOST_DONE          = 5,
    SAY_TICKER_SET                  = 6,
    SAY_TICKER_DOWN                 = 7,        // ours: an emote for the owner alone

    GOSSIP_MENU_PATCH               = 12253,
    GOSSIP_OPTION_DISMISSED         = 0,        // menu 12253
    GOSSIP_OPTION_HAND_GESTURES     = 1,

    POINT_LANDED                    = 1,
    POINT_PLANT                     = 2,
};

enum BarkType
{
    BARK_SPOT,
    BARK_KILL,
    BARK_MEDIC,
    BARK_MAX
};

struct MemberInfo
{
    uint32 Entry;
    uint32 SummonSpell;
    float FollowAngle;      // around the owner: Patch and Grit at his sides, Newt and Volt behind them, Ticker last
    float FollowDist;
    float ChaseDist;        // 0: fights in melee
};

MemberInfo const Members[] =
{
    { NPC_GRIT,   SPELL_SUMMON_GRIT,   float(3 * M_PI / 2), 2.5f, 20.0f },
    { NPC_PATCH,  SPELL_SUMMON_PATCH,  float(M_PI / 2),     2.5f, 18.0f },
    { NPC_NEWT,   SPELL_SUMMON_NEWT,   float(3 * M_PI / 4), 4.0f, 25.0f },
    { NPC_VOLT,   SPELL_SUMMON_VOLT,   float(5 * M_PI / 4), 4.0f, 0.0f  },
    { NPC_TICKER, SPELL_SUMMON_TICKER, float(M_PI),         3.5f, 15.0f },
};

uint32 const SquadQuests[] =
{
    QUEST_EXTERMINATION, QUEST_HEAD_OF_THE_SNAKE, QUEST_TICKER_REQUIRED, QUEST_HANDLING_THE_GOODS, QUEST_STILL_BEATING_HEART
};

float const DROP_HEIGHT             = 18.0f;    // ours: no source gives the height or the time of the drop
float const DROP_SPEED              = 8.0f;
float const SQUAD_REJOIN_DISTANCE   = 70.0f;    // 69551 Teleport to Master (Min Range): 70-150 yd
float const SQUAD_STUCK_DISTANCE    = 30.0f;    // ours: standing still this far from the owner, or out of his sight,
uint32 const SQUAD_STUCK_TICKS      = 3;        //       for 3 s, a goblin is brought to him
float const SQUAD_ASSIST_RANGE      = 40.0f;
float const SQUAD_BASE_SPEED_RATE   = 1.14286f; // creature_template.speed_run of the five
uint32 const SQUAD_TICK             = 1 * IN_MILLISECONDS;
uint32 const SQUAD_BARK_COOLDOWN    = 30 * IN_MILLISECONDS;
uint32 const SQUAD_CORPSE_TIME      = 10 * IN_MILLISECONDS;

float const RUNESTONE_NOTICE_RANGE  = 20.0f;    // the owner this close to a runestone starts the event
float const RUNESTONE_CLEAR_RANGE   = 30.0f;    // Wowhead: "clear the Naga from about 30 yards around the runestone"
float const RUNESTONE_LEASH_RANGE   = 50.0f;    // the owner leaving the runestone further than this calls it off
float const RUNESTONE_COLUMN_RANGE  = 4.0f;     // Legion's Runestone Bunnies of a stone stand within 4 yd (2D) of its axis
uint32 const RUNESTONE_WALK_TIME    = 10 * IN_MILLISECONDS;
uint32 const RUNESTONE_PLANT_TIME   = 15 * IN_MILLISECONDS; // ours: no source gives the time
uint32 const RUNESTONE_FUSE_TIME    = 3 * IN_MILLISECONDS;
uint32 const RUNESTONE_RETRY_TIME   = 3 * IN_MILLISECONDS;
int32 const RUNESTONE_GONE_TIME     = 60;                   // seconds, as long as 69418 Runestone Remains Aura
uint32 const RUNESTONE_DEFENDERS    = 3;                    // ours: no source gives the number
uint32 const RUNESTONE_DEFENDER_TIME = 30 * IN_MILLISECONDS; // out of combat (TEMPSUMMON_TIMED_OR_DEAD_DESPAWN counts only then)

MemberInfo const* GetMemberInfo(uint32 entry)
{
    for (MemberInfo const& info : Members)
        if (info.Entry == entry)
            return &info;
    return nullptr;
}

// One of the five Eldarath quests in the log, finished or not (but the one being abandoned: Legion calls OnQuestAbandon
// while that quest is still in the log)
bool HasSquadQuest(Player* player, uint32 except = 0)
{
    for (uint32 quest : SquadQuests)
    {
        if (quest == except)
            continue;

        QuestStatus status = player->GetQuestStatus(quest);
        if (status == QUEST_STATUS_INCOMPLETE || status == QUEST_STATUS_COMPLETE || status == QUEST_STATUS_FAILED)
            return true;
    }
    return false;
}

bool IsSquadQuest(uint32 quest)
{
    for (uint32 id : SquadQuests)
        if (id == quest)
            return true;
    return false;
}

// Every squad member the unit owns, wherever on the map it stands (the owner's control list, Unit::GetAllMinionsByEntry,
// not a grid search). A guardian goes into the list in Minion::InitStats (Unit::SetMinion) and leaves it in RemoveFromWorld.
void GetSquad(Unit* owner, std::vector<Creature*>& squad, bool aliveOnly)
{
    for (MemberInfo const& info : Members)
    {
        std::list<Creature*> minions;
        owner->GetAllMinionsByEntry(minions, info.Entry);
        for (Creature* minion : minions)
        {
            if (!minion->IsInWorld())
                continue;
            if (aliveOnly && !minion->IsAlive())
                continue;
            squad.push_back(minion);
        }
    }
}

// Unsummons at once (no delayed event: a member left far behind is not updated)
void DespawnSquadMembers(Unit* owner)
{
    std::vector<Creature*> squad;
    GetSquad(owner, squad, false);
    for (Creature* member : squad)
        member->DespawnOrUnsummon();
}

// The end of a squad from the owner's side: the aura's removal sends the members away and calls off a planting; the
// second call takes what a lost aura may have left behind. Map thread only.
void EndSquad(Player* player)
{
    // The owned aura, not its application: a banished owner keeps the aura and loses the application for a while
    player->RemoveOwnedAura(SPELL_MASTER_HEARTBEAT);
    DespawnSquadMembers(player);
}

struct npc_azshara_gob_squad_member;
npc_azshara_gob_squad_member* GetMemberAI(Creature* member);

// 69555 - Gob Squad Master Heartbeat, on the squad's owner: the squad controller.
// Ours: the client data names it and gives it no duration; what the retail script did with it is not known. Here it stands
// for "this player has a squad out". A one-second tick on the owner
//  - ends the squad when the owner is dead, off Kalimdor, outside Azshara, or carries none of the five quests any more
//    (the aura also goes at death by itself; an abandon also comes through the PlayerScript below),
//  - ends it when no member is left alive (also the case of an aura that came back from the character's save: the core
//    saves it, Aura::CanBeSaved, and unsummons the squad at logout, Unit::RemoveFromWorld -> RemoveAllControlled),
//  - brings members that fell more than 70 yd behind to the owner once he stands on the ground; while he flies or rides a
//    flight path they wait where he left them, and while he sits in a vehicle they wait where they stand,
//  - brings a member that has stood still for 3 s more than 30 yd from him or out of his sight,
//  - runs the runestone event of Ticker Required.
class spell_azshara_gob_squad_heartbeat : public AuraScript
{
    PrepareAuraScript(spell_azshara_gob_squad_heartbeat);

public:
    // A line of the squad for its owner alone, at most one of each kind per 30 s for the whole squad
    void Bark(BarkType type, Creature* speaker, Player* owner);

    // The runestone Ticker is busy with (empty when he is not)
    ObjectGuid GetRunestone() const { return _state != RUNESTONE_IDLE ? _stoneGUID : ObjectGuid::Empty; }

private:
    void CalcPeriodic(AuraEffect const* /*aurEff*/, bool& isPeriodic, int32& amplitude)
    {
        isPeriodic = true;
        amplitude = SQUAD_TICK;
    }

    void OnPeriodic(AuraEffect const* /*aurEff*/);
    void AfterRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/);
    void RejoinStragglers(Player* owner, std::vector<Creature*> const& squad);

    enum RunestoneState
    {
        RUNESTONE_IDLE,
        RUNESTONE_WALK,     // Ticker walks to the stone
        RUNESTONE_PLANT,    // Ticker works on the charge, the defenders come
        RUNESTONE_FUSE,     // "Get clear!"
    };

    void UpdateRunestone(Player* owner, std::vector<Creature*> const& squad);
    void TryStartRunestone(Player* owner, Creature* ticker, std::vector<Creature*> const& squad);
    void SummonDefenders(Creature* ticker);
    void Detonate(Player* owner, GameObject* stone);
    void AbortRunestone(Player* owner);
    bool TimerPassed();

    RunestoneState _state = RUNESTONE_IDLE;
    ObjectGuid _stoneGUID;
    Position _plantPos;
    uint32 _timer = 0;
    uint32 _retryTimer = 0;
    bool _halfWaySaid = false;
    ObjectGuid _doneStoneTold;      // the finished runestone Patch has already answered at
    ObjectGuid _failedStone;        // the runestone Ticker could not walk to; left alone until the owner has been away
    std::vector<ObjectGuid> _defenders;

    uint32 _barkCooldown[BARK_MAX] = { };

    void Register() override
    {
        DoEffectCalcPeriodic += AuraEffectCalcPeriodicFn(spell_azshara_gob_squad_heartbeat::CalcPeriodic, EFFECT_0, SPELL_AURA_DUMMY);
        OnEffectPeriodic += AuraEffectPeriodicFn(spell_azshara_gob_squad_heartbeat::OnPeriodic, EFFECT_0, SPELL_AURA_DUMMY);
        AfterEffectRemove += AuraEffectRemoveFn(spell_azshara_gob_squad_heartbeat::AfterRemove, EFFECT_0, SPELL_AURA_DUMMY, AURA_EFFECT_HANDLE_REAL);
    }
};

// Legion's Aura keeps its loaded scripts in a public list (SpellAuras.h, m_loadedScripts); MoP looked them up by name
spell_azshara_gob_squad_heartbeat* GetController(Unit* owner)
{
    if (Aura* aura = owner->GetOwnedAura(SPELL_MASTER_HEARTBEAT))
        for (AuraScript* script : aura->m_loadedScripts)
            if (spell_azshara_gob_squad_heartbeat* controller = dynamic_cast<spell_azshara_gob_squad_heartbeat*>(script))
                return controller;
    return nullptr;
}

// 36783 Grit, 36780 Patch, 36782 Newt, 36781 Volt, 36750 Ticker - the Gob Squad at its owner's side.
// Sourced (wiki, Wowhead quest and item comments): they parachute in at the flare, follow the player about, help him fight
// the naga near him, talk, stay with him from one runestone to the next, and Patch dismisses the squad when told.
// As Legion's core makes them (Map::SummonCreature with SummonProperties 2541 -> Guardian, Map.cpp:4270-4285): guardians
// of the player at his level and of his faction (Minion::InitStats, Guardian::InitStats), owner = creator field, seen by
// everybody; what they hit is tapped for the player (Creature::SetLootRecipient) and their kills are his. A class pet is
// not touched (no summon slot, not a pet). The summon spells' area group 16 (Azshara) unsummons them outside the zone
// (TempSummon::CheckLocation).
// Ours:
//  - Defensive: they never start a fight. They take on what attacks their owner or has him on its threat list, what their
//    owner has selected and is fighting, and what attacks one of the squad; while the owner rides, only what has turned
//    on themselves.
//  - Who uses which of the squad's spells (the block 69359-69374) and how often; the damage is what the spells give.
//  - Who says which of the unassigned lines (36681-36703); one line of a kind per 30 s for the whole squad. The fight lines
//    (spotted, kill, hurt) go to the owner alone (TalkToPlayer). The landing, the runestone lines and the answers to the
//    gestures are ordinary says.
//  - Against an elite or a rare the squad's share-of-health spells count that health as an ordinary creature's of its
//    level.
//  - The drop: 18 yd under Cosmetic - Parachute 76403 at 8 yd a second.
struct npc_azshara_gob_squad_member : public ScriptedAI
{
    npc_azshara_gob_squad_member(Creature* creature) : ScriptedAI(creature), _info(GetMemberInfo(creature->GetEntry())) { }

    void IsSummonedBy(Unit* summoner) override
    {
        if (!_info || !summoner->IsPlayer())
            return;

        _ownerGUID = summoner->GetGUID();

        // Guardian::InitStats left him aggressive (TemporarySummon.cpp:617): he would pull every pack the player passes
        me->SetReactState(REACT_DEFENSIVE);

        // A creature is updated only while a player is near it (about 90 yd); its owner can leave in one step (a hearthstone
        // inside Azshara, a flight). Active, he keeps following; his lifetime does not rest on this (see the controller).
        me->setActive(true);

        // Guardian::InitStatsForLevel took the base health of the owner's level and left the template's HpMulti out
        if (CreatureTemplate const* cinfo = me->GetCreatureTemplate())
            if (cinfo->HpMulti > 0.0f && cinfo->HpMulti != 1.0f)
            {
                me->SetCreateHealth(uint32(me->GetCreateHealth() * cinfo->HpMulti));
                me->UpdateMaxHealth();
                me->SetFullHealth();
            }

        StartDrop();
    }

    Player* GetOwnerPlayer() const
    {
        return ObjectAccessor::GetPlayer(*me, _ownerGUID);
    }

    bool IsDropping() const { return _dropping; }
    bool IsBusy() const { return _dropping || _planting; }
    bool IsHolding() const { return _holding; }

    // His own fight: a victim or somebody attacking him. Not the bare combat flag, which he also carries for his owner's
    // fights (Unit::SetInCombatState passes it to every controlled unit). A player's guardian has no threat list
    // (Unit::CanHaveThreatList), so MoP's combat manager check becomes the attacker list.
    bool IsFighting() const { return me->getVictim() || !me->getAttackers()->empty(); }

    // What the player sees: the goblin hangs under a parachute above the flare and sinks to the ground.
    // Creature::UpdateMovementFlags turns gravity back on at every update unless the movement data allows flight: the drop
    // gives him a flight movement of his own (DisableGravity only: no flying pose) and takes it back on the ground.
    void StartDrop()
    {
        float const ground = me->GetMap()->GetHeight(me->GetPhases(), me->GetPositionX(), me->GetPositionY(), me->GetPositionZ(), true, DROP_HEIGHT + 10.0f);
        if (ground <= INVALID_HEIGHT || me->GetPositionZ() - ground < 3.0f)
        {
            Landed();
            return;
        }

        _dropping = true;
        _landPos.Relocate(me->GetPositionX(), me->GetPositionY(), ground + 0.1f, me->GetOrientation());
        _dropTimer = uint32((me->GetPositionZ() - ground) / DROP_SPEED * IN_MILLISECONDS) + 1500;

        me->SetFlightMovement(CreatureFlightMovementType::DisableGravity);
        me->SetDisableGravity(true);
        me->CastSpell(me, SPELL_PARACHUTE, true);

        Movement::MoveSplineInit init(*me);
        init.MoveTo(_landPos.GetPositionX(), _landPos.GetPositionY(), _landPos.GetPositionZ(), false);
        init.SetVelocity(DROP_SPEED);
        init.SetAnimation(AnimTier::Ground);
        me->GetMotionMaster()->LaunchMoveSpline(std::move(init), POINT_LANDED, MOTION_SLOT_ACTIVE, EFFECT_MOTION_TYPE);
    }

    void Landed()
    {
        bool const dropped = _dropping;
        _dropping = false;
        me->RemoveAurasDueToSpell(SPELL_PARACHUTE);
        me->SetFlightMovement(CreatureFlightMovementType::None);
        me->SetDisableGravity(false);

        // The spline did not bring him down in time: put him there
        if (dropped && me->GetExactDist(&_landPos) > 2.0f)
            me->NearTeleportTo(_landPos.GetPositionX(), _landPos.GetPositionY(), _landPos.GetPositionZ(), _landPos.GetOrientation());

        if (me->GetEntry() == NPC_PATCH)
            Talk(SAY_PATCH_REPORT);

        FollowOwner();
    }

    // On the ground. The landing itself waits for the next UpdateAI: this is called from inside the movement generator
    // (GenericMovementGenerator::MovementInform), whose finalization would drop a follow given here.
    void MovementInform(uint32 type, uint32 id) override
    {
        if (_dropping && type == EFFECT_MOTION_TYPE && id == POINT_LANDED)
            _dropTimer = 0;
    }

    void FollowOwner()
    {
        if (_holding)
        {
            me->GetMotionMaster()->Clear(false);
            me->GetMotionMaster()->MoveIdle();
            return;
        }

        if (Player* owner = GetOwnerPlayer())
        {
            // Unit::SetMinion re-spreads the stored follow angle of every minion on each new one: give the follow its own
            me->SetFollowAngle(_info->FollowAngle);
            me->GetMotionMaster()->Clear(false);
            me->GetMotionMaster()->MoveFollow(owner, _info->FollowDist, _info->FollowAngle);
        }
    }

    void KeepFollowing()
    {
        if (!_holding && !me->HasUnitState(UNIT_STATE_CASTING) && me->GetMotionMaster()->GetCurrentMovementGeneratorType() != FOLLOW_MOTION_TYPE)
            FollowOwner();
    }

    // From the controller: the owner flew off and is more than 70 yd away, or sits in a vehicle. He waits where he stands;
    // Rejoin brings him when the owner has landed or got out.
    void Hold()
    {
        if (_holding || IsBusy())
            return;

        _holding = true;
        if (!me->getVictim())
        {
            me->StopMoving();
            FollowOwner();
        }
    }

    // From the controller: the owner is back within 70 yd
    void Release()
    {
        if (!_holding)
            return;

        _holding = false;
        if (!IsBusy() && !me->getVictim())
            FollowOwner();
    }

    bool IsMoving() const { return me->isMoving() || !me->movespline->Finalized(); }

    // From the controller, once a second while the owner is on the ground: has he stood still for 3 s away from the owner
    // (more than 30 yd, or more than 10 yd and out of his sight)? Not while he fights something he can reach from where he
    // stands.
    bool IsStuck(Player* owner)
    {
        bool stuck = false;
        if (!IsMoving() && !me->HasUnitState(UNIT_STATE_CASTING))
        {
            Unit* victim = me->getVictim();
            if (!victim || !me->IsWithinDistInMap(victim, SQUAD_ASSIST_RANGE) || !me->IsWithinLOSInMap(victim))
                stuck = me->GetExactDist(owner) > SQUAD_STUCK_DISTANCE || (me->GetExactDist(owner) > 10.0f && !me->IsWithinLOSInMap(owner));
        }

        _stuckTicks = stuck ? _stuckTicks + 1 : 0;
        return _stuckTicks >= SQUAD_STUCK_TICKS;
    }

    // From the controller: the owner is on the ground and more than 70 yd away, or this goblin is stuck
    void Rejoin(Player* owner)
    {
        _holding = false;
        _stuckTicks = 0;
        if (me->isInCombat() || me->getVictim())
            EnterEvadeMode();

        Position pos = owner->GetNearPosition(_info->FollowDist, _info->FollowAngle);
        me->NearTeleportTo(pos.GetPositionX(), pos.GetPositionY(), pos.GetPositionZ(), owner->GetOrientation());
        FollowOwner();
    }

    // Ticker only. From the controller: walk to the runestone and stay out of every fight until told otherwise.
    void StartPlant(Position const& pos)
    {
        _planting = true;
        me->AttackStop();
        me->InterruptNonMeleeSpells(false);
        me->GetMotionMaster()->Clear(false);
        me->GetMotionMaster()->MovePoint(POINT_PLANT, pos);
    }

    // What the player sees: Ticker stands at the stone, turned to it, working with both hands
    void StartWork(GameObject* stone)
    {
        me->StopMoving();
        me->GetMotionMaster()->Clear(false);
        me->GetMotionMaster()->MoveIdle();
        me->SetFacingToObject(stone);
        me->SetUInt32Value(UNIT_FIELD_EMOTE_STATE, EMOTE_STATE_USE_STANDING);
    }

    void StopPlant()
    {
        if (!_planting)
            return;

        _planting = false;
        me->SetUInt32Value(UNIT_FIELD_EMOTE_STATE, EMOTE_ONESHOT_NONE);
        if (me->IsAlive())
            FollowOwner();
    }

    void MoveInLineOfSight(Unit* /*who*/) override { }

    void AttackStart(Unit* who) override
    {
        if (!who || !_info || IsBusy())
            return;

        // Riding past: only what has turned on him
        if (Player* owner = GetOwnerPlayer())
            if (owner->IsMounted() && who->getVictim() != me)
                return;

        bool const wasFighting = me->getVictim() != nullptr;

        if (_info->ChaseDist > 0.0f)
            AttackStartCaster(who, _info->ChaseDist);
        else
            ScriptedAI::AttackStart(who);

        if (!wasFighting && me->getVictim())
            Bark(BARK_SPOT);
    }

    // The owner's side ends the fight; CreatureAI's version would also follow the owner, at the core's spread angle, and
    // Reset; this one keeps a planting Ticker or a dropping goblin where he is
    void EnterEvadeMode() override
    {
        if (!_EnterEvadeMode())
            return;

        if (!IsBusy())
            FollowOwner();
    }

    void KilledUnit(Unit* victim) override
    {
        if (victim->IsCreature())
            Bark(BARK_KILL);
    }

    void DamageTaken(Unit* /*attacker*/, uint32& damage, DamageEffectType /*dmgType*/) override
    {
        if (me->HealthBelowPctDamaged(30, damage) && damage < me->GetHealth())
            Bark(BARK_MEDIC);
    }

    // Ours: the share-of-health spells (69359, 69360, 69362, 69368, 69373) against an elite or a rare do what they would do
    // to an ordinary creature of its level. Unscaled, the five take about 12 % of any health a second and Lord Kassarus
    // (HpMulti 14, Classification 1) dies in ten seconds without his spines. Newt's shot is a plain 26 and stays.
    // (The combat log still shows the spell's own number.)
    void DamageDealt(Unit* victim, uint32& damage, DamageEffectType damageType) override
    {
        if (damageType == DIRECT_DAMAGE || !damage || me->GetEntry() == NPC_NEWT)
            return;

        Creature* creature = victim->ToCreature();
        if (!creature || creature->IsControlledByPlayer())
            return;

        CreatureTemplate const* cinfo = creature->GetCreatureTemplate();
        if (cinfo->Classification != CREATURE_CLASSIFICATION_NORMAL && cinfo->HpMulti > 1.0f)
            damage = std::max<uint32>(1, uint32(damage / cinfo->HpMulti));
    }

    void JustDied(Unit* /*killer*/) override
    {
        _dropping = false;
        _planting = false;
        _holding = false;

        // Ticker Required cannot go on without Ticker: the owner is told, in his chat alone
        if (me->GetEntry() == NPC_TICKER)
            if (Player* owner = GetOwnerPlayer())
                if (owner->GetQuestStatus(QUEST_TICKER_REQUIRED) == QUEST_STATUS_INCOMPLETE)
                    TalkToPlayer(me, SAY_TICKER_DOWN, owner);

        // The squad goes on without him; the next flare brings all five again
        me->DespawnOrUnsummon(SQUAD_CORPSE_TIME);
    }

    void Bark(BarkType type)
    {
        if (Player* owner = GetOwnerPlayer())
            if (spell_azshara_gob_squad_heartbeat* controller = GetController(owner))
                controller->Bark(type, me, owner);
    }

    // Patch's menu belongs to his own player. The core has already sent the template's menu 12253 with its two orders
    // (NPCHandler.cpp: PrepareGossipMenu, then the AI's sGossipHello); anybody else gets the greeting again without them
    // (the options' conditions can only tell which Patch it is, not whose).
    void sGossipHello(Player* player) override
    {
        if (me->GetEntry() != NPC_PATCH || player->GetGUID() == _ownerGUID)
            return;

        player->PlayerTalkClass->ClearMenus();
        player->PlayerTalkClass->SendGossipMenu(player->GetGossipTextId(GOSSIP_MENU_PATCH, me), me->GetGUID());
    }

    // Patch's menu 12253: "Dismissed!" and "<Make a series of complicated hand gestures.>" (wiki: the first sends the squad
    // away, the second does nothing). Ours: the gestures get one of the replies 36927-36935 from a random member. Only the
    // squad's own player commands it. The core then closes the window (Player::OnGossipSelect, option type None with no
    // action menu). The choice comes on the world thread: the squad is handled from the player's delayed events.
    void sGossipSelect(Player* player, uint32 menuId, uint32 gossipListId) override
    {
        if (me->GetEntry() != NPC_PATCH || menuId != GOSSIP_MENU_PATCH)
            return;

        player->PlayerTalkClass->SendCloseGossip();
        if (player->GetGUID() != _ownerGUID)
            return;

        if (gossipListId == GOSSIP_OPTION_DISMISSED)
        {
            player->AddDelayedEvent(1, [player]() -> void
            {
                if (player->IsInWorld())
                    EndSquad(player);
            });
        }
        else if (gossipListId == GOSSIP_OPTION_HAND_GESTURES)
        {
            player->AddDelayedEvent(1, [player]() -> void
            {
                if (!player->IsInWorld())
                    return;

                std::vector<Creature*> squad;
                GetSquad(player, squad, true);
                std::vector<Creature*> speakers;
                for (Creature* member : squad)
                    if (npc_azshara_gob_squad_member* ai = GetMemberAI(member))
                        if (!ai->IsBusy() && member->IsWithinDistInMap(player, 30.0f))
                            speakers.push_back(member);

                if (!speakers.empty())
                    speakers[urand(0, speakers.size() - 1)]->AI()->Talk(SAY_GESTURE_REPLY);
            });
        }
    }

    // Has the unit the owner as its victim or on its threat list (MoP's IsInCombatWith): the owner's hostile references
    static bool IsFightingOwner(Player* owner, Unit* unit)
    {
        if (unit->getVictim() == owner || owner->getVictim() == unit)
            return true;

        for (HostileReference* ref = owner->getHostileRefManager().getFirst(); ref; ref = ref->next())
            if (ref->getSource() && ref->getSource()->getOwner() == unit)
                return true;
        return false;
    }

    // What he may take on, in this order: his victim until it dies or he evades; what attacks his owner or has him on its
    // threat list (spells give an attacker no melee victim); what his owner has selected and is fighting; what attacks a
    // squad mate; what attacks him. A mounted owner fights nothing, so then only the last.
    Unit* SelectTarget(bool keepVictim) const
    {
        auto canFight = [this](Unit* target)
        {
            return target && target->IsInWorld() && target->IsAlive() && me->IsWithinDistInMap(target, SQUAD_ASSIST_RANGE) && me->IsValidAttackTarget(target);
        };

        if (keepVictim && canFight(me->getVictim()))
            return me->getVictim();

        Player* owner = GetOwnerPlayer();
        if (owner && owner->IsAlive() && !owner->IsMounted())
        {
            for (Unit* attacker : *owner->getAttackers())
                if (canFight(attacker))
                    return attacker;

            for (HostileReference* ref = owner->getHostileRefManager().getFirst(); ref; ref = ref->next())
                if (ref->getSource())
                    if (Unit* hater = ref->getSource()->getOwner())
                        if (canFight(hater))
                            return hater;

            if (owner->isInCombat())
                if (Unit* selected = ObjectAccessor::GetUnit(*owner, owner->GetSelection()))
                    if (selected != owner && IsFightingOwner(owner, selected) && canFight(selected))
                        return selected;

            std::vector<Creature*> squad;
            GetSquad(owner, squad, true);
            for (Creature* mate : squad)
                if (mate != me)
                    for (Unit* attacker : *mate->getAttackers())
                        if (canFight(attacker))
                            return attacker;
        }

        for (Unit* attacker : *me->getAttackers())
            if (canFight(attacker))
                return attacker;

        return nullptr;
    }

    void UpdateAI(uint32 diff) override
    {
        if (!_info)
            return;

        if (_dropping)
        {
            if (_dropTimer <= diff)
                Landed();
            else
                _dropTimer -= diff;
            return;
        }

        if (_checkTimer <= diff)
        {
            _checkTimer = SQUAD_TICK;

            // The controller ends the squad; this is for a member that outlived it (a few ticks of grace: the flare gives
            // the aura right after the summons)
            Player* owner = GetOwnerPlayer();
            if (!owner || !owner->IsInWorld() || !owner->GetOwnedAura(SPELL_MASTER_HEARTBEAT))
            {
                if (++_orphanTicks >= 3)
                {
                    me->DespawnOrUnsummon();
                    return;
                }
            }
            else
            {
                _orphanTicks = 0;

                // Keeps up with a mounted owner; his own pace in a fight
                float const rate = me->getVictim() ? SQUAD_BASE_SPEED_RATE : std::max(SQUAD_BASE_SPEED_RATE, owner->GetSpeedRate(MOVE_RUN) * 1.05f);
                if (std::fabs(me->GetSpeedRate(MOVE_RUN) - rate) > 0.01f)
                    me->SetSpeed(MOVE_RUN, rate);

                if (!IsBusy() && !me->getVictim())
                    if (Unit* target = SelectTarget(false))
                        AttackStart(target);

                // Between fights Patch patches up whoever is below 90 %, every 6 s
                if (me->GetEntry() == NPC_PATCH && !IsBusy() && !me->getVictim())
                {
                    Tick(_abilityTimer[1], SQUAD_TICK);
                    if (!_abilityTimer[1] && !me->HasUnitState(UNIT_STATE_CASTING))
                        if (Unit* hurt = SelectHurtAlly(90.0f))
                        {
                            DoCast(hurt, SPELL_PATCH_HEAL_BOMB);
                            _abilityTimer[1] = 6000;
                        }
                }
            }
        }
        else
            _checkTimer -= diff;

        if (_planting)
            return;

        // Not UpdateVictim: the core's victim selection would fall back to the owner's victim and his pet's attackers
        if (!me->isInCombat() && !me->getVictim())
        {
            KeepFollowing();
            return;
        }

        Unit* target = SelectTarget(true);
        if (target && target != me->getVictim())
        {
            AttackStart(target);
            if (target != me->getVictim())
                target = nullptr;       // refused: a mounted owner, an attack that cannot start
        }

        if (!target)
        {
            // Nothing of his to fight. With a victim that is the end of his fight. Without one he is only flagged: the core
            // flags a player's guardians when the player enters combat (Unit::SetInCombatState passes it to m_Controlled).
            // One that never got a fight of his own would carry it for good and never regenerate, so it is taken off here
            // once nobody attacks him and the owner's fight is over. Not an evade: he keeps his follow.
            if (me->getVictim())
                EnterEvadeMode();
            else
            {
                Player* owner = GetOwnerPlayer();
                if (me->getAttackers()->empty() && (!owner || !owner->isInCombat()))
                    me->ClearInCombat();
                KeepFollowing();
            }
            return;
        }

        UpdateAbilities(diff, target);
        DoMeleeAttackIfReady();
    }

    static void Tick(uint32& timer, uint32 diff)
    {
        timer = timer > diff ? timer - diff : 0;
    }

    void UpdateAbilities(uint32 diff, Unit* target)
    {
        Tick(_abilityTimer[0], diff);
        Tick(_abilityTimer[1], diff);

        if (me->HasUnitState(UNIT_STATE_CASTING))
            return;

        float const dist = me->GetDistance(target);

        switch (me->GetEntry())
        {
            case NPC_GRIT:
                if (!_abilityTimer[0] && dist >= 10.0f && dist <= 40.0f)
                {
                    DoCast(target, SPELL_GRIT_SHOOT);
                    _abilityTimer[0] = 4000;
                }
                break;
            case NPC_NEWT:
                if (!_abilityTimer[0] && dist >= 10.0f && dist <= 70.0f)
                {
                    DoCast(target, SPELL_NEWT_SHOOT);
                    _abilityTimer[0] = 3000;
                }
                break;
            case NPC_PATCH:
                if (!_abilityTimer[1])
                {
                    _abilityTimer[1] = 2000;
                    if (Unit* hurt = SelectHurtAlly(50.0f))
                    {
                        DoCast(hurt, SPELL_PATCH_HEAL_BOMB);
                        _abilityTimer[1] = 12000;
                        break;
                    }
                }
                if (!_abilityTimer[0] && dist <= 30.0f)
                {
                    DoCast(target, SPELL_PATCH_SHOOT);
                    _abilityTimer[0] = 3500;
                }
                break;
            case NPC_VOLT:
                if (!_abilityTimer[0] && dist <= 10.0f && !target->HasAura(SPELL_VOLT_HOOKED_NET))
                {
                    DoCast(target, SPELL_VOLT_HOOKED_NET);
                    _abilityTimer[0] = urand(14000, 18000);
                }
                else if (!_abilityTimer[1] && dist <= 6.0f && !WouldPull(me, 10.0f))
                {
                    DoCast(target, SPELL_VOLT_FLAMETHROWER);
                    _abilityTimer[1] = urand(18000, 22000);
                }
                break;
            case NPC_TICKER:
                if (!_abilityTimer[0] && dist >= 5.0f && dist <= 30.0f && !WouldPull(target, 8.0f))
                {
                    DoCast(target, SPELL_TICKER_AZSHARITE_GRENADE);
                    _abilityTimer[0] = urand(9000, 11000);
                }
                break;
            default:
                break;
        }
    }

    // Volt's flamethrower and Ticker's grenade hit every enemy in their area: with a hostile creature there that is in no
    // fight yet they are not used, or the squad would pull what its owner left alone (ours)
    bool WouldPull(WorldObject* center, float range) const
    {
        std::list<Unit*> units;
        Trinity::AnyUnfriendlyUnitInObjectRangeCheck check(center, me, range);
        Trinity::UnitListSearcher<Trinity::AnyUnfriendlyUnitInObjectRangeCheck> searcher(center, units, check);
        center->VisitNearbyObject(range, searcher);
        for (Unit* unit : units)
            if (unit->IsCreature() && unit->IsAlive() && !unit->isInCombat() && me->IsHostileTo(unit) && me->IsValidAttackTarget(unit))
                return true;
        return false;
    }

    // Patch's Heal Bomb: the owner or a squad member below the given health (half, in a fight) within 30 yd, the worst off
    // first
    Unit* SelectHurtAlly(float below) const
    {
        Player* owner = GetOwnerPlayer();
        if (!owner)
            return nullptr;

        Unit* hurt = nullptr;
        float lowest = below;
        auto consider = [&](Unit* unit)
        {
            if (unit->IsAlive() && unit->GetHealthPct() < lowest && me->IsWithinDistInMap(unit, 30.0f) && me->IsWithinLOSInMap(unit))
            {
                lowest = unit->GetHealthPct();
                hurt = unit;
            }
        };

        consider(owner);
        std::vector<Creature*> squad;
        GetSquad(owner, squad, true);
        for (Creature* mate : squad)
            consider(mate);
        return hurt;
    }

private:
    MemberInfo const* _info;
    ObjectGuid _ownerGUID;
    Position _landPos;
    uint32 _dropTimer = 0;
    uint32 _checkTimer = SQUAD_TICK;
    uint32 _orphanTicks = 0;
    uint32 _stuckTicks = 0;
    uint32 _abilityTimer[2] = { 2000, 6000 };
    bool _dropping = false;
    bool _planting = false;
    bool _holding = false;
};

npc_azshara_gob_squad_member* GetMemberAI(Creature* member)
{
    return member->IsAIEnabled ? dynamic_cast<npc_azshara_gob_squad_member*>(member->AI()) : nullptr;
}

void spell_azshara_gob_squad_heartbeat::Bark(BarkType type, Creature* speaker, Player* owner)
{
    if (type >= BARK_MAX || _barkCooldown[type] || !speaker->IsAlive())
        return;

    _barkCooldown[type] = SQUAD_BARK_COOLDOWN;
    // MoP: creature_text TextRange 5. Legion has no text range: to the owner alone through TalkToPlayer
    TalkToPlayer(speaker, type == BARK_SPOT ? SAY_SPOT : type == BARK_KILL ? SAY_KILL : SAY_MEDIC, owner);
}

void spell_azshara_gob_squad_heartbeat::OnPeriodic(AuraEffect const* /*aurEff*/)
{
    PreventDefaultAction();

    // The area aura also reaches the owner's class pet (SPELL_EFFECT_APPLY_AREA_AURA_PET): only the owner's tick counts
    Player* owner = GetTarget()->ToPlayer();
    if (!owner || !owner->IsInWorld() || owner->GetGUID() != GetCasterGUID())
        return;

    if (!owner->IsAlive() || owner->GetMapId() != MAP_KALIMDOR || owner->GetZoneId() != ZONE_AZSHARA || !HasSquadQuest(owner))
    {
        Remove();
        return;
    }

    std::vector<Creature*> squad;
    GetSquad(owner, squad, true);
    if (squad.empty())
    {
        // All five dead, or an aura that came back from the character's save without a squad
        Remove();
        return;
    }

    for (uint32& cooldown : _barkCooldown)
        cooldown = cooldown > SQUAD_TICK ? cooldown - SQUAD_TICK : 0;

    RejoinStragglers(owner, squad);
    UpdateRunestone(owner, squad);
}

void spell_azshara_gob_squad_heartbeat::RejoinStragglers(Player* owner, std::vector<Creature*> const& squad)
{
    // Not into the air, into a vehicle or to a place the client has not confirmed yet. A flying owner (a flying mount, a
    // flight path) is not run after either: left more than 70 yd behind they wait and are brought when he has landed. An
    // owner in a vehicle (the gyrocopter, a mortar, the rocketway) is waited for where they stand and joined, on foot or
    // brought, when he gets out.
    bool const flying = owner->IsFlying() || owner->isInFlight();
    bool const riding = owner->GetVehicle() != nullptr;
    bool const noTeleport = flying || riding || owner->IsFalling() || owner->IsBeingTeleported();

    for (Creature* member : squad)
    {
        npc_azshara_gob_squad_member* ai = GetMemberAI(member);
        if (!ai || ai->IsBusy() || member->GetMap() != owner->GetMap())
            continue;

        bool const behind = member->GetExactDist(owner) > SQUAD_REJOIN_DISTANCE;
        if (riding || (flying && behind))
            ai->Hold();
        else if (behind)
        {
            if (!noTeleport)
                ai->Rejoin(owner);
        }
        else
        {
            ai->Release();
            if (!noTeleport && ai->IsStuck(owner))
                ai->Rejoin(owner);
        }
    }
}

// The aura left the owner: death, the flare used again, "Dismissed!", the controller's own checks, the PlayerScript, or
// anything else that takes it off. The five go at once in every case. At logout and on leaving the map the core has
// already unsummoned the squad (Unit::RemoveFromWorld -> RemoveAllControlled) and the owner is no longer in the world.
// Not an end: the aura staying while its application is taken off for a while. That happens to an area aura while its
// owner is banished (UnitAura::FillTargetMap gives it no targets under UNIT_STATE_ISOLATED, SpellAuras.cpp:3585); the tick
// rests then and goes on afterwards. The pet's application ending (out of the 12 yd, dismissed) is not an end either.
void spell_azshara_gob_squad_heartbeat::AfterRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
{
    Player* owner = GetTarget()->ToPlayer();
    if (!owner || !owner->IsInWorld() || owner->GetGUID() != GetCasterGUID())
        return;

    if (!GetAura()->IsRemoved() && owner->IsAlive() && owner->HasUnitState(UNIT_STATE_ISOLATED)
        && GetTargetApplication()->GetRemoveMode() != AURA_REMOVE_BY_DEATH)
        return;

    AbortRunestone(owner);
    DespawnSquadMembers(owner);
}

// Ticker Required 14485: the runestone event.
// Sourced (Wowhead 2010-11-23 and its reply, 2011-11-20, 2013-07-12; the wiki's quest page): with the squad out, go to a
// Spitelash Runestone; the squad waits until the naga within about 30 yd of it are dead; Patch orders ("Ticker, blow this
// thing."), Ticker answers "On it.", sets the charge ("Almost done.", "It's set. Get clear!") while naga come to defend
// the stone - their kills count for Extermination -; the stone blows up and counts. Three runestones.
// From the spell data: 69417 Exploding Runestone (knockback 10 yd, explosion), 69418 Runestone Remains Aura (60 s).
// "Bring Ticker into the ruins and cover him as he sets up bombs at 3 of the Spitelash Runestones" (the quest's log text),
// "then head for the next one" (2013-07-12): three different stones. A stone a player has had counted is remembered for
// him (below) and does not start the event for him again; Patch says "Lead the way." there.
// Ours: the distances that start and call off the event, 15 s of work, three Spitelash Battlemasters 22-28 yd out that go
// for Ticker, the 3 s fuse; a blown stone is gone for the minute its remains smoke and closed to everybody for that time,
// as it is while another squad's Ticker works on it; any of the ten runestones serves (nine have Runestone Bunnies in
// Legion; at the one at 3210,-5353 a bunny is summoned for the explosion).
// Legion-only: only naga the owner can see count as "not cleared" (C1 gives the mortar valley's Myrmidons 6196 an
// invisibility that only the mortar quests detect; 12 of them stand within 30 yd of the runestone at 3277,-5256).

// The runestones each character has had counted for Ticker Required: character guid -> gameobject spawn guids. Kept here
// and not on the controller, which goes with every flare, death and "Dismissed!". Cleared when the quest is abandoned. It
// outlives a logout; a server restart loses it, after which the stones already counted would serve again for what is left
// of the three. A rewarded quest cannot be taken again, so its record is never read again. Map threads and the world
// thread (the abandon) use it.
static std::mutex DoneRunestonesLock;
static std::unordered_map<ObjectGuid::LowType, std::vector<uint64>> DoneRunestones;

static bool IsRunestoneDone(Player* player, GameObject* stone)
{
    std::lock_guard<std::mutex> guard(DoneRunestonesLock);
    auto itr = DoneRunestones.find(player->GetGUID().GetCounter());
    if (itr == DoneRunestones.end())
        return false;
    return std::find(itr->second.begin(), itr->second.end(), stone->GetDBTableGUIDLow()) != itr->second.end();
}

static void SetRunestoneDone(Player* player, GameObject* stone)
{
    std::lock_guard<std::mutex> guard(DoneRunestonesLock);
    std::vector<uint64>& done = DoneRunestones[player->GetGUID().GetCounter()];
    if (std::find(done.begin(), done.end(), stone->GetDBTableGUIDLow()) == done.end())
        done.push_back(stone->GetDBTableGUIDLow());
}

static void ClearDoneRunestones(Player* player)
{
    std::lock_guard<std::mutex> guard(DoneRunestonesLock);
    DoneRunestones.erase(player->GetGUID().GetCounter());
}

bool spell_azshara_gob_squad_heartbeat::TimerPassed()
{
    if (_timer > SQUAD_TICK)
    {
        _timer -= SQUAD_TICK;
        return false;
    }
    _timer = 0;
    return true;
}

// The Runestone Bunnies of a stone: the column up its axis and the one on the ground beside it
static void GetRunestoneBunnies(GameObject* stone, std::vector<Creature*>& bunnies)
{
    std::list<Creature*> nearby;
    stone->GetCreatureListWithEntryInGrid(nearby, NPC_RUNESTONE_BUNNY, 20.0f);
    for (Creature* bunny : nearby)
        if (bunny->IsAlive() && bunny->GetExactDist2d(stone) <= RUNESTONE_COLUMN_RANGE)
            bunnies.push_back(bunny);
}

static bool IsRunestoneInRemains(GameObject* stone)
{
    std::vector<Creature*> bunnies;
    GetRunestoneBunnies(stone, bunnies);
    for (Creature* bunny : bunnies)
        if (bunny->HasAura(SPELL_RUNESTONE_REMAINS))
            return true;
    return false;
}

// Another squad's Ticker at work on this stone
static bool IsRunestoneTaken(GameObject* stone, Player* owner)
{
    std::list<Creature*> tickers;
    stone->GetCreatureListWithEntryInGrid(tickers, NPC_TICKER, RUNESTONE_LEASH_RANGE + 10.0f);
    for (Creature* ticker : tickers)
    {
        if (!ticker->IsAlive() || ticker->GetOwnerGUID() == owner->GetGUID())
            continue;

        if (Unit* other = ticker->GetOwner())
            if (spell_azshara_gob_squad_heartbeat* controller = GetController(other))
                if (controller->GetRunestone() == stone->GetGUID())
                    return true;
    }
    return false;
}

// Naga the owner could fight around the stone: alive and seen by him (an invisible Myrmidon cannot be cleared)
static bool HasNagaNear(GameObject* stone, Player* owner)
{
    for (uint32 entry : { uint32(NPC_SPITELASH_BATTLEMASTER), uint32(NPC_SPITELASH_ENCHANTRESS), uint32(NPC_SPITELASH_SERPENT_GUARD), uint32(NPC_SPITELASH_MYRMIDON) })
    {
        std::list<Creature*> naga;
        stone->GetCreatureListWithEntryInGrid(naga, entry, RUNESTONE_CLEAR_RANGE);
        for (Creature* creature : naga)
            if (creature->IsAlive() && owner->canSeeOrDetect(creature))
                return true;
    }
    return false;
}

void spell_azshara_gob_squad_heartbeat::UpdateRunestone(Player* owner, std::vector<Creature*> const& squad)
{
    Creature* ticker = nullptr;
    for (Creature* member : squad)
        if (member->GetEntry() == NPC_TICKER)
            ticker = member;

    if (_state == RUNESTONE_IDLE)
    {
        if (_retryTimer > SQUAD_TICK)
            _retryTimer -= SQUAD_TICK;
        else
        {
            _retryTimer = 0;
            if (ticker)
                TryStartRunestone(owner, ticker, squad);
        }
        return;
    }

    npc_azshara_gob_squad_member* tickerAI = ticker ? GetMemberAI(ticker) : nullptr;
    GameObject* stone = ObjectAccessor::GetGameObject(*owner, _stoneGUID);

    // Called off: the quest abandoned (or finished by a group member's stone), the stone gone, and, until the charge is
    // set, Ticker dead or gone or the owner off. After "Get clear!" the owner is meant to run and the charge needs nobody.
    if (!stone || !stone->isSpawned() || owner->GetQuestStatus(QUEST_TICKER_REQUIRED) != QUEST_STATUS_INCOMPLETE
        || (_state != RUNESTONE_FUSE && (!tickerAI || !owner->IsWithinDistInMap(stone, RUNESTONE_LEASH_RANGE))))
    {
        AbortRunestone(owner);
        return;
    }

    switch (_state)
    {
        case RUNESTONE_WALK:
        {
            bool const arrived = ticker->GetExactDist(&_plantPos) <= 3.0f;
            if (!arrived && !TimerPassed())
                break;

            if (!arrived && ticker->GetExactDist(&_plantPos) > 10.0f)
            {
                // He could not get there (a stone he cannot path to): not tried again, and the two lines not said again,
                // until the owner has been away from it
                _failedStone = _stoneGUID;
                AbortRunestone(owner);
                break;
            }

            tickerAI->StartWork(stone);
            SummonDefenders(ticker);
            _state = RUNESTONE_PLANT;
            _timer = RUNESTONE_PLANT_TIME;
            _halfWaySaid = false;
            break;
        }
        case RUNESTONE_PLANT:
            if (!_halfWaySaid && _timer <= RUNESTONE_PLANT_TIME / 2)
            {
                _halfWaySaid = true;
                ticker->AI()->Talk(SAY_TICKER_ALMOST_DONE);
            }

            if (!TimerPassed())
                break;

            ticker->AI()->Talk(SAY_TICKER_SET);
            tickerAI->StopPlant();
            _state = RUNESTONE_FUSE;
            _timer = RUNESTONE_FUSE_TIME;
            break;
        case RUNESTONE_FUSE:
            if (!TimerPassed())
                break;

            Detonate(owner, stone);
            break;
        default:
            break;
    }
}

void spell_azshara_gob_squad_heartbeat::TryStartRunestone(Player* owner, Creature* ticker, std::vector<Creature*> const& squad)
{
    if (owner->GetQuestStatus(QUEST_TICKER_REQUIRED) != QUEST_STATUS_INCOMPLETE || owner->IsMounted() || owner->GetVehicle())
        return;

    npc_azshara_gob_squad_member* tickerAI = GetMemberAI(ticker);
    if (!tickerAI || tickerAI->IsBusy() || !ticker->IsWithinDistInMap(owner, 30.0f))
        return;

    // The nearest runestone that stands and has not counted for this player yet
    std::list<GameObject*> stones;
    owner->GetGameObjectListWithEntryInGrid(stones, GO_SPITELASH_RUNESTONE, RUNESTONE_NOTICE_RANGE);
    GameObject* stone = nullptr;
    GameObject* doneStone = nullptr;
    bool failedInRange = false;
    for (GameObject* candidate : stones)
    {
        if (!candidate->isSpawned())
            continue;

        if (candidate->GetGUID() == _failedStone)
        {
            failedInRange = true;
            continue;
        }

        GameObject*& best = IsRunestoneDone(owner, candidate) ? doneStone : stone;
        if (!best || owner->GetExactDist(candidate) < owner->GetExactDist(best))
            best = candidate;
    }

    if (!failedInRange)
        _failedStone.Clear();

    // A fight of the squad's own, not the combat flag: a goblin carries that for his owner's fights too
    bool fighting = owner->isInCombat();
    for (Creature* member : squad)
        if (npc_azshara_gob_squad_member* ai = GetMemberAI(member))
            fighting |= ai->IsFighting();

    if (!stone)
    {
        // Only a stone that has counted already: Patch says so, once per visit, instead of the squad standing silent
        if (!doneStone)
            _doneStoneTold.Clear();
        else if (doneStone->GetGUID() != _doneStoneTold && !fighting)
        {
            _doneStoneTold = doneStone->GetGUID();
            for (Creature* member : squad)
                if (member->GetEntry() == NPC_PATCH && member->IsAIEnabled && member->IsWithinDistInMap(owner, 30.0f))
                    member->AI()->Talk(SAY_PATCH_READY);
        }
        return;
    }

    if (IsRunestoneInRemains(stone) || IsRunestoneTaken(stone, owner))
        return;

    // "The Gob Squad will just stand there waiting until you do": no fight going on and no naga left around the stone
    if (fighting || HasNagaNear(stone, owner))
        return;

    // Ticker's place: the Runestone Bunny that stands on the ground beside the stone (the others are on its axis); at a
    // stone without bunnies, 2 yd from it on the owner's side
    std::vector<Creature*> bunnies;
    GetRunestoneBunnies(stone, bunnies);
    Creature* ground = nullptr;
    float off = 0.5f;
    for (Creature* bunny : bunnies)
        if (bunny->GetExactDist2d(stone) > off)
        {
            off = bunny->GetExactDist2d(stone);
            ground = bunny;
        }

    if (ground)
        _plantPos = ground->GetPosition();
    else
    {
        float const angle = stone->GetAngle(owner);
        float const x = stone->GetPositionX() + 2.0f * std::cos(angle);
        float const y = stone->GetPositionY() + 2.0f * std::sin(angle);
        float z = owner->GetMap()->GetHeight(owner->GetPhases(), x, y, owner->GetPositionZ() + 2.0f);
        if (z <= INVALID_HEIGHT || std::fabs(z - owner->GetPositionZ()) > 10.0f)
            z = owner->GetPositionZ();
        _plantPos.Relocate(x, y, z, 0.0f);
    }

    _stoneGUID = stone->GetGUID();
    _state = RUNESTONE_WALK;
    _timer = RUNESTONE_WALK_TIME;

    for (Creature* member : squad)
        if (member->GetEntry() == NPC_PATCH && member->IsAIEnabled)
            member->AI()->Talk(SAY_PATCH_ORDER);

    ticker->AI()->Talk(SAY_TICKER_ON_IT);
    tickerAI->StartPlant(_plantPos);
}

// What the player sees: three Spitelash Battlemasters come running from 22-28 yd out and go for Ticker
void spell_azshara_gob_squad_heartbeat::SummonDefenders(Creature* ticker)
{
    float const start = frand(0.0f, float(2 * M_PI));
    for (uint32 i = 0; i < RUNESTONE_DEFENDERS; ++i)
    {
        // GetFirstCollisionPosition takes the angle from the facing: Ticker faces the stone, which is all the same here
        Position pos = ticker->GetFirstCollisionPosition(frand(22.0f, 28.0f), start + i * float(2 * M_PI / RUNESTONE_DEFENDERS));
        TempSummon* defender = ticker->SummonCreature(NPC_SPITELASH_BATTLEMASTER, pos, TEMPSUMMON_TIMED_OR_DEAD_DESPAWN, RUNESTONE_DEFENDER_TIME);
        if (!defender)
            continue;

        _defenders.push_back(defender->GetGUID());
        if (defender->IsAIEnabled)
            defender->AI()->AttackStart(ticker);
    }
}

// What the player sees: the stone goes up (players on the quest within 10 yd are thrown back) and is gone, its remains
// smoke for a minute, then it stands again; the quest counts one runestone, for the owner and for the group members with
// him who have not had this stone counted before. The defenders still alive fight on; one that is out of combat for 30 s
// leaves.
void spell_azshara_gob_squad_heartbeat::Detonate(Player* owner, GameObject* stone)
{
    std::vector<Creature*> bunnies;
    GetRunestoneBunnies(stone, bunnies);
    if (bunnies.empty())
    {
        // The runestone without a bunny (3210,-5353 in Legion): a bunny for the explosion, gone after the remains
        Position pos = stone->GetPosition();
        pos.m_positionZ += 2.0f;
        if (TempSummon* bunny = stone->SummonCreature(NPC_RUNESTONE_BUNNY, pos, TEMPSUMMON_TIMED_DESPAWN, 65 * IN_MILLISECONDS))
        {
            bunny->SetDisplayId(DISPLAY_INVISIBLE_BUNNY);
            bunnies.push_back(bunny);
        }
    }

    // One knockback, from the bunny on the ground beside the stone (the one furthest off its axis); the remains on all
    Creature* blast = nullptr;
    for (Creature* bunny : bunnies)
        if (!blast || bunny->GetExactDist2d(stone) > blast->GetExactDist2d(stone))
            blast = bunny;

    for (Creature* bunny : bunnies)
    {
        if (bunny == blast)
            bunny->CastSpell(bunny, SPELL_EXPLODING_RUNESTONE, true);
        bunny->CastSpell(bunny, SPELL_RUNESTONE_REMAINS, true);
    }

    // The credit, player by player: the owner and the group members with him who have the quest open and have not had this
    // stone counted. Spitelash Runestone Credit 69432 is not cast for it: it credits the caster's master and his whole
    // group at once, also a member whose own squad already blew this stone.
    std::vector<Player*> credited;
    credited.push_back(owner);
    if (Group* group = owner->GetGroup())
    {
        for (GroupReference* itr = group->GetFirstMember(); itr != nullptr; itr = itr->next())
            if (Player* member = itr->getSource())
                if (member != owner && member->IsInMap(owner) && member->IsAtGroupRewardDistance(owner))
                    credited.push_back(member);
    }

    for (Player* player : credited)
    {
        if (player->GetQuestStatus(QUEST_TICKER_REQUIRED) != QUEST_STATUS_INCOMPLETE || IsRunestoneDone(player, stone))
            continue;

        SetRunestoneDone(player, stone);
        player->KilledMonsterCredit(NPC_RUNESTONE_BUNNY);
    }

    std::vector<Creature*> squad;
    GetSquad(owner, squad, true);
    for (Creature* member : squad)
        if (npc_azshara_gob_squad_member* ai = GetMemberAI(member))
            if (member->GetEntry() == NPC_PATCH && !ai->IsFighting())
                member->AI()->Talk(SAY_PATCH_READY);

    // The stone is gone while its remains smoke (a bunny summoned above stays its 65 s)
    stone->SetRespawnTime(RUNESTONE_GONE_TIME);
    stone->SetLootState(GO_JUST_DEACTIVATED);

    _defenders.clear();
    _stoneGUID.Clear();
    _state = RUNESTONE_IDLE;
    _retryTimer = RUNESTONE_RETRY_TIME;
}

// No credit; Ticker comes back to the squad; a defender that is in no fight goes, one that is fighting is left to it and
// leaves 30 s after its fight
void spell_azshara_gob_squad_heartbeat::AbortRunestone(Player* owner)
{
    if (_state == RUNESTONE_IDLE)
        return;

    _state = RUNESTONE_IDLE;
    _stoneGUID.Clear();
    _retryTimer = RUNESTONE_RETRY_TIME;

    if (!owner->IsInWorld() || owner->GetMapId() != MAP_KALIMDOR)
    {
        // The defenders leave by themselves, 30 s after their fight
        _defenders.clear();
        return;
    }

    std::vector<Creature*> squad;
    GetSquad(owner, squad, false);
    for (Creature* member : squad)
        if (member->GetEntry() == NPC_TICKER)
            if (npc_azshara_gob_squad_member* ai = GetMemberAI(member))
                ai->StopPlant();

    for (ObjectGuid const& guid : _defenders)
    {
        Creature* defender = ObjectAccessor::GetCreature(*owner, guid);
        if (!defender || !defender->IsAlive() || defender->GetEntry() != NPC_SPITELASH_BATTLEMASTER)
            continue;

        if (defender->isInCombat() || defender->getVictim())
            continue;

        defender->DespawnOrUnsummon();
    }
    _defenders.clear();
}

// The squad comes down at the flare: the old one goes first, five guardians are made as their spells make them, only in
// the air above the flare instead of on the ground, and the heartbeat goes on the owner. Map thread (a delayed event).
static void CallSquad(Player* player, Position const& spot)
{
    SummonPropertiesEntry const* properties = sSummonPropertiesStore.LookupEntry(SUMMON_PROPERTIES_GOB_SQUAD);
    if (!properties || !player->IsInWorld() || !player->IsAlive() || player->GetMapId() != MAP_KALIMDOR)
        return;

    // Whatever is left of an earlier squad goes first: with or without its aura, near or far, alive or dead
    EndSquad(player);

    uint32 index = 0;
    for (MemberInfo const& info : Members)
    {
        float const angle = float(2 * M_PI / 5) * index++;
        float const x = spot.GetPositionX() + 2.5f * std::cos(angle);
        float const y = spot.GetPositionY() + 2.5f * std::sin(angle);
        float ground = player->GetMap()->GetHeight(player->GetPhases(), x, y, spot.GetPositionZ() + 2.0f);
        if (ground <= INVALID_HEIGHT || std::fabs(ground - spot.GetPositionZ()) > 6.0f)
            ground = spot.GetPositionZ();

        // Under a roof or an arch there is no sky to come from: he appears at the spot
        bool const openSky = player->GetMap()->isInLineOfSight(x, y, ground + 2.0f, x, y, ground + DROP_HEIGHT, player->GetPhases(), VMAP::ModelIgnoreFlags::Nothing);
        float const z = openSky ? ground + DROP_HEIGHT : ground + 0.5f;

        Position pos;
        pos.Relocate(x, y, z, 0.0f);
        pos.SetOrientation(pos.GetAngle(player));
        if (!player->GetMap()->SummonCreature(info.Entry, pos, properties, 0, player, ObjectGuid::Empty, info.SummonSpell))
            TC_LOG_ERROR("scripts", "Gob Squad: creature %u could not be summoned for player %s", info.Entry, player->GetGUID().ToString().c_str());
    }

    player->CastSpell(player, SPELL_MASTER_HEARTBEAT, true);
}

// 69310 - Gob Squad Flare (item 49629, the start item of the five Eldarath quests)
// "Signals the Gob Squad to parachute in and come to your aid": a flare on the ground within 30 yd, castable in the Ruins
// of Eldarath only (the spell's area group 2003 = {1221}; not inside the Temple of Zin-Malor). Its dummy effect had no
// handler and the five summons 69309 / 69311-69314 no caster (Legion's own stand-in, an override of this spell's effects
// in hotfixes_legion summoning the Bilgewater Harbor five through made-up spells, is removed with this script).
// What the player sees: flare smoke at the spot (effect 0, 20 s), five goblins come down on parachutes around it, Patch
// reports.
// Ours: using the flare with a squad out replaces it (sourced only as "summon the Squad again"); a player without one of the
// five quests in his log gets no squad.
class spell_azshara_gob_squad_flare : public SpellScript
{
    PrepareSpellScript(spell_azshara_gob_squad_flare);

    SpellCastResult CheckCast()
    {
        Player* player = GetCaster()->ToPlayer();
        if (!player || !HasSquadQuest(player))
            return SPELL_FAILED_DONT_REPORT;
        return SPELL_CAST_OK;
    }

    void HandleDummy(SpellEffIndex /*effIndex*/)
    {
        Player* player = GetCaster()->ToPlayer();
        WorldLocation const* dest = GetExplTargetDest();
        if (!player || !dest)
            return;

        // The item is used on the world thread in this core (CMSG_USE_ITEM is PROCESS_THREADUNSAFE): the summons and the
        // removal of an old squad are made on the map thread, at the player's next update
        Position const spot(dest->GetPositionX(), dest->GetPositionY(), dest->GetPositionZ());
        player->AddDelayedEvent(1, [player, spot]() -> void
        {
            CallSquad(player, spot);
        });
    }

    void Register() override
    {
        OnCheckCast += SpellCheckCastFn(spell_azshara_gob_squad_flare::CheckCast);
        OnEffectHit += SpellEffectFn(spell_azshara_gob_squad_flare::HandleDummy, EFFECT_1, SPELL_EFFECT_DUMMY);
    }
};

// The owner's side of the squad's lifetime at the moment it happens: the last of the five quests abandoned. The controller's
// tick sees a hand-in, a zone change and a login with a saved heartbeat a second later (Legion calls OnQuestAbandon only on
// a real abandon, with the quest still in the log, QuestHandler.cpp; its quest-reward hook for players is never called).
// The runestones counted for Ticker Required are forgotten when that quest is abandoned. The abandon comes on the world
// thread: the squad is handled from the player's delayed events.
class player_azshara_gob_squad : public PlayerScript
{
public:
    player_azshara_gob_squad() : PlayerScript("player_azshara_gob_squad") { }

    void OnQuestAbandon(Player* player, Quest const* quest) override
    {
        if (!quest || !IsSquadQuest(quest->GetQuestId()))
            return;

        uint32 const questId = quest->GetQuestId();
        if (questId == QUEST_TICKER_REQUIRED)
            ClearDoneRunestones(player);

        player->AddDelayedEvent(1, [player, questId]() -> void
        {
            if (player->IsInWorld() && !HasSquadQuest(player, questId))
                EndSquad(player);
        });
    }
};
} // namespace AzsharaGobSquad
// --- end S-C2 ---

// --- S-C3e: 14464 Lightning Strike Assassination, 24467 Fade to Black ---

#include "DynamicObject.h"

// Ported from MoP 5.4.8's zone_azshara_c4.cpp, in a namespace of their own so that the names of the
// other sections of this file cannot collide with theirs.
namespace azshara_c3e
{

// Holds the player in the air (gravity off, sent to the client even if the server already has the flag) and gives the gravity
// back later: zone_hillsbrad_scene.cpp's HoldInAir / RestoreGravity / ScheduleGravityRestore (that header is in another
// script directory).
void HoldInAir(Player* player)
{
    if (player->IsLevitating())
        player->RemoveUnitMovementFlag(MOVEMENTFLAG_DISABLE_GRAVITY);
    player->SetDisableGravity(true);
}

void RestoreGravity(Player* player)
{
    if (!player->IsInWorld() || player->GetVehicle() || player->isInFlight() || player->HasAuraType(SPELL_AURA_FLY)
        || player->HasAuraType(SPELL_AURA_MOD_INCREASE_MOUNTED_FLIGHT_SPEED))
        return;

    if (!player->IsLevitating())
        player->AddUnitMovementFlag(MOVEMENTFLAG_DISABLE_GRAVITY);
    player->SetDisableGravity(false);
}

void ScheduleGravityRestore(Player* player)
{
    for (uint32 delay : { 100, 1500 })
        player->AddDelayedEvent(delay, [player]()
        {
            azshara_c3e::RestoreGravity(player);
        });
}

enum LightningStrikeAssassination
{
    QUEST_LIGHTNING_STRIKE_ASSASSINATION    = 14464,
    ITEM_GRUNWALDS_HEAD                     = 49540,

    NPC_CAPTAIN_GRUNWALD                    = 36680,
    NPC_MARIEL_DAWNSONG                     = 36687,
    NPC_TOWER_SEAT_01                       = 36716,    // Tower Scaling Vehicle Seat 01-03: the player's three stages
    NPC_TOWER_SEAT_02                       = 36718,
    NPC_TOWER_SEAT_03                       = 36720,
    NPC_TOWER_NPC_SEAT_01                   = 36753,    // Tower Scaling Vehicle NPC Seat 01-03: Slinky's
    NPC_TOWER_NPC_SEAT_02                   = 36754,
    NPC_TOWER_NPC_SEAT_03                   = 36755,
    NPC_SHARPSHIVS_EXPLOSIVES               = 36758,
    NPC_SHARPSHIVS_PARACHUTE                = 36761,

    SPELL_RAPPEL_UP_BUILDING_1              = 69213,    // CONTROL_VEHICLE seat 0 on the nearby 36716 / 36718 / 36720
    SPELL_RAPPEL_UP_BUILDING_2              = 69214,    // (conditions, sql 2026_12_30_29); designed callers 69224-69226
    SPELL_RAPPEL_UP_BUILDING_3              = 69215,
    SPELL_ARM_EXPLOSIVES                    = 69265,    // 2 s cast, summons 36758 at its spell_target_position
    SPELL_READY_PARACHUTE                   = 69272,    // 2 s cast, dummy on the passenger of seat 0 (the parachute)
    SPELL_EXPLOSION                         = 62987,
    SPELL_LOW_POLY_FIRE                     = 52855,
    SPELL_PARACHUTE                         = 45472,

    GOSSIP_MENU_SLINKY                      = 10846,
    GOSSIP_OPTION_READY                     = 0,

    SAY_FOLLOW_MY_LEAD                      = 0,
    SAY_ARMING_EXPLOSIVES                   = 1,
    SAY_SET_TO_BLOW                         = 2,
    SAY_HOP_ON                              = 3,
    SAY_WAIT_FOR_GRUNWALD                   = 4,        // MoP's own, as the two below
    SAY_ONE_AT_A_TIME                       = 5,        // whispered
    SAY_RUN_OVER                            = 6,

    SEAT_PARACHUTE                          = 0,        // VehicleSeat 6386, at her hip
    SEAT_RIDER                              = 1,        // VehicleSeat 6391, 1 yd under her

    RUN_TICK                                = 500,
    RUN_ACCEPT_DELAY                        = 5000,     // "after a few seconds" (wiki); the gossip option skips it
    RUN_TIME_LIMIT                          = 240000,   // MoP's: the fight and the loot; the next player waits no longer
    RUN_GRUNWALD_RETRY                      = 2000,
    RUN_FIRE_TIME                           = 60000
};

enum SlinkyState
{
    STATE_IDLE,             // at the foot of the tower, quest giver
    STATE_PRIMED,           // quest accepted, waiting the few seconds or for the gossip option
    STATE_CLIMB_1,          // both on their first seats
    STATE_CLIMB_2,
    STATE_CLIMB_3,
    STATE_ROOF,             // fighting beside the player until Grunwald is dead
    STATE_ARMING,           // casting Arm Explosives
    STATE_READYING,         // casting Ready Parachute, the parachute on her back
    STATE_WAIT_HEAD,        // waiting for the player to loot the head
    STATE_HOP_ON,           // parachute clickable
    STATE_GLIDE,            // down with the player under her
    STATE_RETURN            // down alone (run given up)
};

float const SlinkyStartRange    = 20.0f;    // the runner must be this close when the run starts
float const SlinkyRunRange      = 120.0f;   // further than this from Slinky the runner has left the run
float const SlinkyGlideSpeed    = 12.0f;    // MoP's
float const SeatEnterSpeed      = 7.0f;     // VehicleSeat EnterSpeed of seats 6346 / 6349 (7.3.5 DB2)
float const TowerRoofRadius     = 12.0f;    // inside the parapet, from TowerMiddle
float const TowerRoofMinZ       = 175.0f;   // the roof floor is at 179.78

// MoP's: both spots lie between the sniffed roof spawns (Grunwald and Mariel at z 179.861; Legion's 97991 / 97992 stand on the
// same spots)
Position const PlayerRoofPos    = { 2867.9f, -4028.5f, 179.87f, 1.2f };
Position const SlinkyRoofPos    = { 2870.4f, -4027.0f, 179.87f, 1.2f };
Position const ExplosivesPos    = { 2868.7f, -4022.0f, 179.861f, 0.0f };   // as spell_target_position 69265
Position const TowerMiddle      = { 2868.5f, -4027.0f, 0.0f, 0.0f };
// Slinky's post on the ground (her spawn, Legion 98011): where a runner whose run ends on the roof is set down, and one who
// logs in up there or in the air beside the tower (player_azshara_tower_login)
Position const TowerFootPos     = { 2900.95f, -4063.19f, 122.6f, 0.0f };
// Over the parapet on the side of her post, then down to it (MoP's). This point is outside the wall
Position const GlideRimPos      = { 2877.8f, -4037.4f, 183.0f, 0.0f };

// 36729 - Slinky Sharpshiv
// What the player sees (wiki Lightning_Strike_Assassination notes; Wowhead 14464 2010-11-29 [+9], 2012-09-17 [+6]; one at a
// time from a late comment on 14462's page, 2024-05-05 [+1]; quoted in MoP's): on accepting the quest Slinky says
// "Follow my lead, $n!". A few seconds later, or at once on "I'm ready, Slinky. Let's do this.", the two of them go up the
// outside of the tower in three stages and stand on the roof beside Captain Grunwald and Mariel Dawnsong; Slinky fights with
// the player. When Grunwald dies she says "Grab the Captain's head - I'm arming the explosives." and sets a barrel on the
// roof, then "Okay, this place is set to blow. Let's get out of here!" and readies the parachute on her back. Once the player
// has the head: "Hop on!". He clicks the parachute, hangs under her, and they glide down to her post; as they land the tower
// top blows up and burns. One player at a time: while she is away nobody can talk to her.
//
// Blizzard's where the data shows it: the six sniffed seat bunnies on the wall and Rappel Up Building 69213-69215 for the
// climb, Arm Explosives 69265, Ready Parachute 69272, Geronimo! 69282 from the parachute's spellclick for seat 1.
// MoP's own: every timing; the two landing spots on the roof and the glide path; Slinky cannot be killed during a run; what
// ends a run early (the runner dead, gone, further than 120 yd, out of his seat on the wall, without the quest once on the
// roof, or four minutes): she goes back to her post alone. Nobody falls: a living runner left in the air gets a parachute,
// one left on the roof is told so and set down at her post; once the glide has begun she lands whatever becomes of the quest
// or the clock. A logout up there is dealt with at the next login (player_azshara_tower_login). The run does not start while
// Grunwald is dead: she says so and waits at her post while the runner stays beside her with the quest.
//
// Legion's runtime (this port):
// - Boarding is asynchronous (Vehicle::AddPassenger schedules a VehicleJoinEvent and sets Unit::waitOnSeat): a runner is on
//   his seat when he has it or waits for it.
// - Grunwald's head: Legion gives no loot and no credit for a kill without player damage (Unit::Kill reads
//   Creature::IsDamageEnoughForLootingAndReward, m_PlayerDamageReq > 0, which only player-controlled attackers raise). The
//   runner is made his loot recipient and given that share while she fights him, so a kill that was all hers still leaves
//   the head (MoP only needed the recipient).
// - A unit gets its exit spot from its vehicle's AI only (Unit::_ExitVehicle -> CreatureAI::CalcExitVehiclePos): her roof spot
//   comes from her last seat 36755 (npc_azshara_tower_seat).
// - Her glide: Creature::UpdateMovementFlags gives a creature without a flight movement its gravity back on every update, so
//   she is given one for the glide (Creature::SetFlightMovement) and her ground movement back on landing.
// - Her vehicle kit adds the spellclick npc flag at install and whenever a seat empties (Vehicle.cpp): at her post her flags
//   are kept at the template's.
struct npc_azshara_slinky_sharpshiv : public ScriptedAI
{
    npc_azshara_slinky_sharpshiv(Creature* creature) : ScriptedAI(creature)
    {
        // Her spawn point, not the current home: the home moves to the roof during a run
        if (CreatureData const* data = creature->GetCreatureData())
            _postPos.Relocate(data->posX, data->posY, data->posZ, data->orientation);
        else
            _postPos = creature->GetHomePosition();
        _npcFlags = creature->GetCreatureTemplate()->npcflag;
    }

    void Reset() override
    {
        // A spawn, a respawn, an evade at her post. Never during a run: EnterEvadeMode keeps the run's state then
        if (_state == STATE_IDLE || !me->IsAlive())
        {
            ClearRun();
            RestorePost(false);
        }
    }

    void JustDied(Unit* /*killer*/) override
    {
        // Only at her post: DamageTaken keeps her alive during a run
        DismissSummons();
        ClearRun();
    }

    void sQuestAccept(Player* player, Quest const* quest) override
    {
        if (quest->GetQuestId() != QUEST_LIGHTNING_STRIKE_ASSASSINATION || _state != STATE_IDLE)
            return;

        Talk(SAY_FOLLOW_MY_LEAD, player->GetGUID());
        _runnerGUID = player->GetGUID();
        _state = STATE_PRIMED;
        _stateTime = 0;
        _runTime = 0;
        _tick = RUN_TICK;
        _saidWait = false;
    }

    void sGossipSelect(Player* player, uint32 menuId, uint32 gossipListId) override
    {
        if (menuId != GOSSIP_MENU_SLINKY || gossipListId != GOSSIP_OPTION_READY)
            return;

        player->PlayerTalkClass->SendCloseGossip();

        if (_state != STATE_IDLE && _state != STATE_PRIMED)
            return;

        // Somebody else's run is about to start, or waits for Grunwald: it is not taken over
        if (_state == STATE_PRIMED && _runnerGUID != player->GetGUID() && GetRunner())
        {
            Talk(SAY_ONE_AT_A_TIME, player->GetGUID());
            return;
        }

        if (player->GetQuestStatus(QUEST_LIGHTNING_STRIKE_ASSASSINATION) != QUEST_STATUS_INCOMPLETE || player->HasItemCount(ITEM_GRUNWALDS_HEAD))
            return;

        _runnerGUID = player->GetGUID();
        _runTime = 0;
        _tick = RUN_TICK;
        _saidWait = false;
        // Not from inside the gossip handler: on the next update
        _state = STATE_PRIMED;
        _stateTime = RUN_ACCEPT_DELAY;
    }

    void PassengerBoarded(Unit* passenger, int8 seatId, bool apply) override
    {
        if (!apply || passenger->GetTypeId() != TYPEID_PLAYER)
            return;

        if (_state == STATE_HOP_ON && seatId == SEAT_RIDER && passenger->GetGUID() == _runnerGUID)
            _boarded = true;
        else
            _strangers = true;      // dealt with on the next update, not from inside the boarding event
    }

    void JustSummoned(Creature* summon) override
    {
        if (summon->GetEntry() == NPC_SHARPSHIVS_EXPLOSIVES)
            _explosivesGUID = summon->GetGUID();
    }

    void DamageTaken(Unit* /*attacker*/, uint32& damage, DamageEffectType /*dmgType*/) override
    {
        if (_state > STATE_PRIMED && damage >= me->GetHealth())
            damage = me->GetHealth() > 1 ? uint32(me->GetHealth() - 1) : 0;
    }

    void EnterEvadeMode() override
    {
        if (_state <= STATE_PRIMED)
        {
            ScriptedAI::EnterEvadeMode();
            return;
        }

        // On the roof and on the way: no run home, no reset
        me->DeleteThreatList();
        me->CombatStop(true);
    }

    void UpdateAI(uint32 diff) override
    {
        if (_state != STATE_IDLE)
        {
            _stateTime += diff;
            // The four minutes are for the run itself, not for the wait at her post
            if (_state != STATE_PRIMED)
                _runTime += diff;

            if (_strangers)
            {
                _strangers = false;
                EjectStrangers();
            }

            if (_tick <= diff)
            {
                _tick = RUN_TICK;
                UpdateRun();
            }
            else
                _tick -= diff;
        }
        else if (!_away && me->GetUInt32Value(UNIT_FIELD_NPC_FLAGS) != _npcFlags)
            me->SetUInt32Value(UNIT_FIELD_NPC_FLAGS, _npcFlags);    // the vehicle kit's spellclick flag (install, emptied seat)

        switch (_state)
        {
            case STATE_IDLE:
            case STATE_PRIMED:
            case STATE_ROOF:
            case STATE_WAIT_HEAD:
            case STATE_HOP_ON:
                break;
            default:
                return;     // climbing, casting, gliding: no melee
        }

        if (!UpdateVictim())
            return;

        DoMeleeAttackIfReady();
    }

private:
    Player* GetRunner() const
    {
        return ObjectAccessor::GetPlayer(*me, _runnerGUID);
    }

    // The runner while he can still take part in the run
    Player* GetValidRunner(bool needsQuest) const
    {
        Player* runner = GetRunner();
        if (!runner || !runner->IsInWorld() || !runner->IsAlive() || runner->GetMapId() != me->GetMapId())
            return nullptr;

        if (runner->GetExactDist(me) > SlinkyRunRange)
            return nullptr;

        if (needsQuest)
        {
            QuestStatus status = runner->GetQuestStatus(QUEST_LIGHTNING_STRIKE_ASSASSINATION);
            if (status != QUEST_STATUS_INCOMPLETE && status != QUEST_STATUS_COMPLETE)
                return nullptr;
        }

        return runner;
    }

    void SetState(SlinkyState state)
    {
        _state = state;
        _stateTime = 0;
    }

    void UpdateRun()
    {
        if (_state == STATE_RETURN)
        {
            if (_stateTime >= 1000 && (me->movespline->Finalized() || _stateTime >= 20000))
                RestorePost(true);
            return;
        }

        // The quest is looked at on the roof only: nobody is dropped off the wall for abandoning it half way up, and once the
        // glide has begun she lands, whatever became of the quest or the clock
        bool gliding = _state == STATE_GLIDE;
        Player* runner = GetValidRunner(_state >= STATE_ROOF && !gliding);
        if (!runner || (!gliding && _runTime >= RUN_TIME_LIMIT) || HasLeftHisSeat(runner))
        {
            GiveUp();
            return;
        }

        switch (_state)
        {
            case STATE_PRIMED:
                if (_stateTime >= RUN_ACCEPT_DELAY)
                    StartClimb(runner);
                break;
            case STATE_CLIMB_1:
                if (_stateTime >= _stageTime)
                    Climb(runner, NPC_TOWER_SEAT_02, NPC_TOWER_NPC_SEAT_02, SPELL_RAPPEL_UP_BUILDING_2, STATE_CLIMB_2);
                break;
            case STATE_CLIMB_2:
                if (_stateTime >= _stageTime)
                    Climb(runner, NPC_TOWER_SEAT_03, NPC_TOWER_NPC_SEAT_03, SPELL_RAPPEL_UP_BUILDING_3, STATE_CLIMB_3);
                break;
            case STATE_CLIMB_3:
                if (_stateTime >= _stageTime)
                    ReachRoof(runner);
                break;
            case STATE_ROOF:
                UpdateRoof(runner);
                break;
            case STATE_ARMING:
                if (_stateTime >= 3000)
                    ReadyParachute(runner);
                break;
            case STATE_READYING:
                if (_stateTime >= 2500)
                    SetState(STATE_WAIT_HEAD);
                break;
            case STATE_WAIT_HEAD:
                AssistRunner(runner);
                if (runner->HasItemCount(ITEM_GRUNWALDS_HEAD))
                {
                    Talk(SAY_HOP_ON, runner->GetGUID());
                    if (Creature* parachute = ObjectAccessor::GetCreature(*me, _parachuteGUID))
                        parachute->SetFlag(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_SPELLCLICK);
                    SetState(STATE_HOP_ON);
                }
                break;
            case STATE_HOP_ON:
                AssistRunner(runner);
                if (_boarded)
                    StartGlide();
                break;
            case STATE_GLIDE:
                if (_stateTime >= 1000 && (me->movespline->Finalized() || _stateTime >= 20000))
                    Land(runner);
                break;
            default:
                break;
        }
    }

    void StartClimb(Player* runner)
    {
        if (runner->GetExactDist(me) > SlinkyStartRange || runner->GetVehicle() || runner->waitOnSeat || me->isInCombat())
        {
            // He walked off, sits on something else, or she is under attack: nothing started, the gossip option stays
            ClearRun();
            return;
        }

        // Nobody goes up to wait for a respawn with her away from her post; they wait down here
        if (!me->FindNearestCreature(NPC_CAPTAIN_GRUNWALD, 150.0f))
        {
            // The wait lasts while he stays beside her with the quest (checked above and here); the run's clock is not running
            if (runner->GetQuestStatus(QUEST_LIGHTNING_STRIKE_ASSASSINATION) != QUEST_STATUS_INCOMPLETE)
            {
                ClearRun();
                return;
            }

            if (!_saidWait)
            {
                _saidWait = true;
                Talk(SAY_WAIT_FOR_GRUNWALD, runner->GetGUID());
            }
            _stateTime = RUN_ACCEPT_DELAY - RUN_GRUNWALD_RETRY;
            return;
        }

        // Left over from a run he logged out of
        RemoveRappelAuras(runner);
        _runTime = 0;

        me->SetUInt32Value(UNIT_FIELD_NPC_FLAGS, 0);
        me->SetReactState(REACT_PASSIVE);
        _away = true;

        Climb(runner, NPC_TOWER_SEAT_01, NPC_TOWER_NPC_SEAT_01, SPELL_RAPPEL_UP_BUILDING_1, STATE_CLIMB_1);
    }

    // One stage of the climb: the runner onto his seat, Slinky onto hers. A seat is taken on the next update
    // (VehicleJoinEvent); until then its passenger waits for it (waitOnSeat)
    void Climb(Player* runner, uint32 seatEntry, uint32 npcSeatEntry, uint32 rappelSpell, SlinkyState next)
    {
        Creature* seat = me->FindNearestCreature(seatEntry, 150.0f);
        Creature* npcSeat = me->FindNearestCreature(npcSeatEntry, 150.0f);
        if (!seat || !npcSeat || !seat->IsVehicle() || !npcSeat->IsVehicle())
        {
            TC_LOG_ERROR("scripts", "npc_azshara_slinky_sharpshiv: tower seat %u or %u is missing, run of %s given up",
                seatEntry, npcSeatEntry, runner->GetGUID().ToString().c_str());
            GiveUp();
            return;
        }

        float distance = runner->GetExactDist(seat);

        runner->CastSpell(runner, rappelSpell, true);
        if (!runner->waitOnSeat && runner->GetVehicleBase() != seat)
        {
            // The spell found no seat: its dummy half is on the runner all the same
            runner->RemoveAurasDueToSpell(rappelSpell);
            runner->EnterVehicle(seat, 0, true);
        }

        if (!runner->waitOnSeat && runner->GetVehicleBase() != seat)
        {
            TC_LOG_ERROR("scripts", "npc_azshara_slinky_sharpshiv: %s could not board tower seat %u, run given up",
                runner->GetGUID().ToString().c_str(), seatEntry);
            GiveUp();
            return;
        }

        me->EnterVehicle(npcSeat, 0, true);

        // The client moves the rider onto the seat at the seat's enter speed
        _stageTime = uint32(std::min(std::max(distance / SeatEnterSpeed, 2.0f), 9.0f) * IN_MILLISECONDS) + 500;
        SetState(next);
    }

    void ReachRoof(Player* runner)
    {
        // Both leave their last seat for a spot on the roof, which the seats' own script names (a plain exit would use the
        // seat bunny's own position, on the rim)
        runner->ExitVehicle();
        RemoveRappelAuras(runner);
        me->ExitVehicle();

        // She fights up here: the leash is measured from the home position
        me->SetHomePosition(SlinkyRoofPos);
        me->SetReactState(REACT_AGGRESSIVE);
        _sawGrunwald = false;
        SetState(STATE_ROOF);
    }

    void UpdateRoof(Player* runner)
    {
        Creature* grunwald = me->FindNearestCreature(NPC_CAPTAIN_GRUNWALD, 60.0f);
        if (grunwald)
        {
            _sawGrunwald = true;
            // Her damage sets no loot recipient (Creature::SetLootRecipient wants a player or what he controls), and a kill
            // without player damage gives no loot at all: both for the runner. His evade or respawn clears them again
            if (!grunwald->hasLootRecipient())
                grunwald->SetLootRecipient(runner);
            if (!grunwald->IsDamageEnoughForLootingAndReward())
                grunwald->LowerPlayerDamageReq(1);
            if (!me->getVictim() && _stateTime >= 1500)
                AttackStart(grunwald);
            return;
        }

        // Dead in this run, or dead before it with the head already looted by the runner
        if (!_sawGrunwald && !runner->HasItemCount(ITEM_GRUNWALDS_HEAD))
        {
            AssistRunner(runner);
            return;
        }

        Talk(SAY_ARMING_EXPLOSIVES, runner->GetGUID());
        me->InterruptNonMeleeSpells(false);
        me->AttackStop();
        DoCast(me, SPELL_ARM_EXPLOSIVES);
        SetState(STATE_ARMING);
    }

    // Mariel, or whatever else is on the runner
    void AssistRunner(Player* runner)
    {
        if (me->getVictim())
            return;

        if (Creature* mariel = me->FindNearestCreature(NPC_MARIEL_DAWNSONG, 40.0f))
            if (mariel->isInCombat() && mariel->getVictim() && (mariel->getVictim() == runner || mariel->getVictim() == me))
                AttackStart(mariel);
    }

    void ReadyParachute(Player* runner)
    {
        // The cast was interrupted or found no destination: the barrel all the same
        if (!ObjectAccessor::GetCreature(*me, _explosivesGUID))
            me->SummonCreature(NPC_SHARPSHIVS_EXPLOSIVES, ExplosivesPos, TEMPSUMMON_TIMED_DESPAWN, 180000);

        Talk(SAY_SET_TO_BLOW, runner->GetGUID());

        if (TempSummon* parachute = me->SummonCreature(NPC_SHARPSHIVS_PARACHUTE, me->GetPosition(), TEMPSUMMON_TIMED_DESPAWN, RUN_TIME_LIMIT))
        {
            _parachuteGUID = parachute->GetGUID();
            parachute->EnterVehicle(me, SEAT_PARACHUTE, true);
        }

        me->InterruptNonMeleeSpells(false);
        me->AttackStop();
        DoCast(me, SPELL_READY_PARACHUTE);
        SetState(STATE_READYING);
    }

    void StartGlide()
    {
        if (Creature* parachute = ObjectAccessor::GetCreature(*me, _parachuteGUID))
            parachute->RemoveFlag(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_SPELLCLICK);

        LaunchGlide();
        SetState(STATE_GLIDE);
    }

    void LaunchGlide()
    {
        me->SetReactState(REACT_PASSIVE);
        me->InterruptNonMeleeSpells(false);
        me->AttackStop();
        me->DeleteThreatList();
        me->CombatStop(true);
        me->GetMotionMaster()->Clear();
        me->GetMotionMaster()->MoveIdle();
        // Kept aloft until she lands
        me->SetFlightMovement(CreatureFlightMovementType::DisableGravity);
        me->SetCanFly(true);
        me->SetDisableGravity(true);

        Movement::PointsArray path;
        path.push_back(G3D::Vector3(me->GetPositionX(), me->GetPositionY(), me->GetPositionZ()));
        // From the roof over the parapet; from anywhere else (a run given up on the wall) straight down
        if (me->GetPositionZ() > GlideRimPos.GetPositionZ() - 10.0f && me->GetExactDist2d(&TowerMiddle) < 12.0f)
            path.push_back(G3D::Vector3(GlideRimPos.GetPositionX(), GlideRimPos.GetPositionY(), GlideRimPos.GetPositionZ()));
        path.push_back(G3D::Vector3(_postPos.GetPositionX(), _postPos.GetPositionY(), _postPos.GetPositionZ()));

        // About 80 yd at most, far inside the compressed spline's reach; sent uncompressed all the same
        Movement::MoveSplineInit init(*me);
        init.MovebyPath(path);
        init.SetFly();
        init.SetUncompressed();
        init.SetVelocity(SlinkyGlideSpeed);
        init.Launch();
    }

    void Land(Player* runner)
    {
        if (runner->GetVehicleBase() == me)
            runner->ExitVehicle();

        // "As the duo lands, the tower explodes" (wiki): the barrel's own blast and fire
        if (Creature* explosives = ObjectAccessor::GetCreature(*me, _explosivesGUID))
        {
            explosives->CastSpell(explosives, SPELL_EXPLOSION, true);
            explosives->CastSpell(explosives, SPELL_LOW_POLY_FIRE, true);
            explosives->DespawnOrUnsummon(RUN_FIRE_TIME);
        }
        _explosivesGUID.Clear();

        RestorePost(true);
    }

    // The run ends without the ride down
    void GiveUp()
    {
        Player* runner = GetRunner();
        bool wasAway = _away;

        if (runner && runner->IsInWorld())
        {
            bool wasRiding = false;
            if (Unit* base = runner->GetVehicleBase())
            {
                if (base == me || IsTowerSeat(base->GetEntry()))
                {
                    runner->ExitVehicle();
                    wasRiding = true;
                }
            }
            RemoveRappelAuras(runner);

            // Nobody falls and nobody is left up there. Out of a seat on the wall or from under her he is in the air (he may
            // have stepped out by himself a moment ago): a parachute. Standing on the roof (the four minutes, the quest
            // abandoned): she tells him and he is set down at her post, where the gossip option starts another run
            if (wasAway && runner->IsAlive() && runner->GetMapId() == me->GetMapId())
            {
                bool onRoof = !wasRiding && runner->GetPositionZ() > TowerRoofMinZ && runner->GetExactDist2d(&TowerMiddle) < TowerRoofRadius;
                bool aboveGround = runner->GetPositionZ() > _postPos.GetPositionZ() + 5.0f && runner->GetExactDist2d(&TowerMiddle) < 80.0f;
                if (runner->GetExactDist(me) < 60.0f)
                    Talk(SAY_RUN_OVER, runner->GetGUID());
                if (onRoof)
                    runner->NearTeleportTo(TowerFootPos.GetPositionX(), TowerFootPos.GetPositionY(), TowerFootPos.GetPositionZ(), runner->GetOrientation());
                else if (wasRiding || aboveGround)
                    runner->CastSpell(runner, SPELL_PARACHUTE, true);
            }
        }

        DismissSummons();
        ClearRun();

        if (!wasAway)
            return;

        if (me->GetVehicleBase())
            me->ExitVehicle();

        // Still at her post (the first seat was missing): nothing to fly
        if (me->GetExactDist(&_postPos) < 5.0f)
        {
            RestorePost(true);
            return;
        }

        LaunchGlide();
        _tick = RUN_TICK;
        SetState(STATE_RETURN);
    }

    void DismissSummons()
    {
        if (Creature* parachute = ObjectAccessor::GetCreature(*me, _parachuteGUID))
        {
            // Out of the seat first, then gone
            parachute->ExitVehicle();
            parachute->DespawnOrUnsummon();
        }
        _parachuteGUID.Clear();

        if (Creature* explosives = ObjectAccessor::GetCreature(*me, _explosivesGUID))
            explosives->DespawnOrUnsummon();
        _explosivesGUID.Clear();
    }

    void EjectStrangers()
    {
        Vehicle* kit = me->GetVehicleKit();
        if (!kit)
            return;

        std::list<Unit*> strangers;
        for (auto const& seat : kit->Seats)
            if (Unit* passenger = ObjectAccessor::GetUnit(*me, seat.second.Passenger.Guid))
                if (passenger->GetTypeId() == TYPEID_PLAYER && passenger->GetGUID() != _runnerGUID)
                    strangers.push_back(passenger);

        for (Unit* passenger : strangers)
            passenger->ExitVehicle();
    }

    static void RemoveRappelAuras(Player* runner)
    {
        runner->RemoveAurasDueToSpell(SPELL_RAPPEL_UP_BUILDING_1);
        runner->RemoveAurasDueToSpell(SPELL_RAPPEL_UP_BUILDING_2);
        runner->RemoveAurasDueToSpell(SPELL_RAPPEL_UP_BUILDING_3);
    }

    // The seats can be left (VehicleSeat flag CAN_ENTER_OR_EXIT): a runner who did is falling, and the run is over. One who
    // waits for his next seat (waitOnSeat, the join event of the next update) is still on his way
    bool HasLeftHisSeat(Player* runner) const
    {
        Unit* base = runner->GetVehicleBase();
        switch (_state)
        {
            case STATE_CLIMB_1:
            case STATE_CLIMB_2:
            case STATE_CLIMB_3:
                return !runner->waitOnSeat && (!base || !IsTowerSeat(base->GetEntry()));
            case STATE_GLIDE:
                return !runner->waitOnSeat && base != me;
            default:
                return false;
        }
    }

    static bool IsTowerSeat(uint32 entry)
    {
        return entry == NPC_TOWER_SEAT_01 || entry == NPC_TOWER_SEAT_02 || entry == NPC_TOWER_SEAT_03;
    }

    void ClearRun()
    {
        _runnerGUID.Clear();
        _state = STATE_IDLE;
        _stateTime = 0;
        _runTime = 0;
        _stageTime = 0;
        _boarded = false;
        _strangers = false;
        _sawGrunwald = false;
        _saidWait = false;
    }

    // Back at the foot of the tower as the quest giver
    void RestorePost(bool arrived)
    {
        DismissSummons();
        ClearRun();

        me->SetFlightMovement(CreatureFlightMovementType::None);
        me->SetCanFly(false);
        me->SetDisableGravity(false);
        me->SetHomePosition(_postPos);
        if (arrived)
        {
            me->GetMotionMaster()->Clear();
            me->GetMotionMaster()->MoveIdle();
            me->DeleteThreatList();
            me->CombatStop(true);
            // The facing goes with the teleport
            me->NearTeleportTo(_postPos.GetPositionX(), _postPos.GetPositionY(), _postPos.GetPositionZ(), _postPos.GetOrientation());
        }

        me->SetReactState(REACT_AGGRESSIVE);
        // Absolute: an emptied seat sets the spellclick flag on its vehicle (Vehicle::RemovePassenger)
        me->SetUInt32Value(UNIT_FIELD_NPC_FLAGS, _npcFlags);
        _away = false;
    }

    Position _postPos;
    uint32 _npcFlags;
    ObjectGuid _runnerGUID;
    ObjectGuid _explosivesGUID;
    ObjectGuid _parachuteGUID;
    SlinkyState _state = STATE_IDLE;
    uint32 _stateTime = 0;
    uint32 _runTime = 0;
    uint32 _stageTime = 0;
    uint32 _tick = RUN_TICK;
    bool _away = false;         // not at her post (npcflag 0, passive or fighting on the roof)
    bool _boarded = false;
    bool _strangers = false;
    bool _sawGrunwald = false;
    bool _saidWait = false;     // "wait for Grunwald" is said once per run
};

float const TowerLoginRange     = 60.0f;    // from TowerMiddle: the wall seats, the roof and her glide to the post (48 yd)
float const TowerLoginMidAirYd  = 5.0f;
uint32 const MapKalimdor        = 1;

// A runner who logged out on a wall seat or under Slinky is saved where he sat, 26 to 60 yd up, and one who logged out on the
// roof logs in on it with Slinky gone. At login (MoP's rule): a living player within 60 yd of the tower who is more than 5 yd
// above the ground with nothing holding him up (no vehicle, transport, taxi, mount or flight), or who stands on its roof with
// the quest in his log, is set down at Slinky's post. Nobody else is touched: not a player on the stairs or the floors of the
// tower (the ground is under his feet), not one on the roof without the quest.
// Threads (Legion): OnLogin runs on the world thread while the map may already update the player, so the check is queued on
// the player (Unit::AddDelayedEvent, run by Player::Update on the map thread), as zone_badlands_fuselight.cpp does. MoP's
// timing is kept: held in the air at once, set down 3 s later (the client is still on its loading screen at first).
class player_azshara_tower_login : public PlayerScript
{
public:
    player_azshara_tower_login() : PlayerScript("player_azshara_tower_login") { }

    void OnLogin(Player* player) override
    {
        if (player->GetMapId() != MapKalimdor)
            return;

        player->AddDelayedEvent(1, [player]() -> void
        {
            if (!player->IsInWorld() || !IsStranded(player))
                return;

            azshara_c3e::HoldInAir(player);
            player->AddDelayedEvent(3000, [player]() -> void
            {
                if (!player->IsInWorld())
                    return;

                if (!player->IsBeingTeleported() && IsStranded(player))
                {
                    player->SetFallInformation(0, TowerFootPos.GetPositionZ());
                    player->NearTeleportTo(TowerFootPos.GetPositionX(), TowerFootPos.GetPositionY(), TowerFootPos.GetPositionZ(), player->GetOrientation());
                }

                azshara_c3e::ScheduleGravityRestore(player);
            });
        });
    }

private:
    static bool IsHeldUp(Player* player)
    {
        return player->GetVehicle() || player->GetTransport() || player->isInFlight() || player->IsMounted()
            || player->HasAuraType(SPELL_AURA_FLY) || player->HasAuraType(SPELL_AURA_MOD_INCREASE_MOUNTED_FLIGHT_SPEED);
    }

    static bool IsStranded(Player* player)
    {
        if (player->GetMapId() != MapKalimdor || !player->IsAlive() || player->isGameMaster() || IsHeldUp(player))
            return false;

        if (player->GetExactDist2d(&TowerMiddle) > TowerLoginRange || player->GetPositionZ() < TowerFootPos.GetPositionZ() + TowerLoginMidAirYd)
            return false;

        float const ground = player->GetMap()->GetHeight(player->GetPhases(), player->GetPositionX(), player->GetPositionY(),
            player->GetPositionZ(), true, 500.0f);
        if (ground <= INVALID_HEIGHT || player->GetPositionZ() - ground > TowerLoginMidAirYd)
            return true;

        // On the roof itself
        if (player->GetPositionZ() < TowerRoofMinZ || player->GetExactDist2d(&TowerMiddle) > TowerRoofRadius)
            return false;

        QuestStatus status = player->GetQuestStatus(QUEST_LIGHTNING_STRIKE_ASSASSINATION);
        return status == QUEST_STATUS_INCOMPLETE || status == QUEST_STATUS_COMPLETE;
    }
};

// 36716, 36718, 36720 - Tower Scaling Vehicle Seat 01-03 (the runner's); 36755 - Tower Scaling Vehicle NPC Seat 03 (Slinky's)
// The last stage of the climb hangs its rider on the outside of the parapet (VehicleSeat 6349, 4 yd behind and 5 yd below the
// bunny), and a rider who leaves a seat is put at the vehicle's own position, here on the rim of the roof. Whoever leaves a
// third seat, however the ride ended, is set down on the roof itself instead (MoP's spots). Legion asks the exit spot of the
// vehicle's AI only (Unit::_ExitVehicle -> CreatureAI::CalcExitVehiclePos), so Slinky's own last seat names hers.
// A logout on a seat is player_azshara_tower_login's business.
struct npc_azshara_tower_seat : public NullCreatureAI
{
    npc_azshara_tower_seat(Creature* creature) : NullCreatureAI(creature) { }

    void CalcExitVehiclePos(Position& pos) override
    {
        if (me->GetEntry() == NPC_TOWER_SEAT_03)
            pos.Relocate(PlayerRoofPos);
        else if (me->GetEntry() == NPC_TOWER_NPC_SEAT_03)
            pos.Relocate(SlinkyRoofPos);
    }
};

enum FadeToBlack
{
    NPC_KATRANA                     = 36638,
    NPC_MALICION                    = 36649,
    NPC_KALECGOS                    = 36689,

    SPELL_TWILIGHT_BARRIER          = 69135,    // -50 % damage taken, 20 s
    SPELL_FLAME_BURST_TRIGGER       = 69114,    // missile at the target's place, lands as 69115
    SPELL_FLAME_BURST_AREA          = 69115,    // Malicion's flame patch: knock-back (sql: players only), 40 s dummy patch
    SPELL_FLAME_BURST_FIRE          = 88596,    // its fire, 10 damage a tick to Malicion's enemies

    SPELL_RIDE_VEHICLE              = 43671,    // the captive's ride on Malicion (vehicle 571, seat 6746)
    SPELL_FROSTFIRE_BREATH          = 69841,    // Kalecgos's (SmartAI), condition: Malicion only
    SPELL_MALICION_KILL_CREDIT      = 69853,    // KILL_CREDIT2 36649, castable while dead; sql condition: players

    SAY_KATRANA_AGGRO               = 0,        // 36908 "You've come seeking your death? Happy to oblige."
    SAY_MALICION_CAPTIVE            = 0,        // 36897 "You may have saved Azuregos, $r, but your life ends here."

    // SetData(0, <value>), Katrana -> Malicion
    DATA_MALICION_GRAB              = 1,        // Katrana died: the grab and Kalecgos
    DATA_MALICION_LIFT_OFF          = 2,        // Katrana fights: up over the altar, watching, breathing flames
    DATA_MALICION_STAND_DOWN        = 4,        // Katrana does not fight: back to the ground

    POINT_MALICION_WATCH            = 1,
    POINT_MALICION_SWOOP            = 2,
    POINT_MALICION_CARRY            = 3,

    MALICION_GRAB_TIME_LIMIT        = 90000,
    MALICION_SIGNAL_TIME_LIMIT      = 15000,    // watching without a word from Katrana (she signals every 5 s)
    MALICION_COMBAT_CHECK_TIME      = 1000,
    MALICION_CORPSE_DELAY           = 60,       // seconds
    MALICION_WAIT_FOR_KATRANA       = 600,      // seconds; his respawn while she is dead: she brings him back sooner

    KATRANA_FLAME_CHECK_TIME        = 500,
    KATRANA_LIFT_OFF_TIME           = 5000,
    KATRANA_STAND_DOWN_TIME         = 10000
};

float const MalicionSignalRange = 80.0f;        // his watch point is 16 yd above her; a fight can drag her a long way
float const MalicionPairRange   = 150.0f;       // the two looking for each other's corpse or empty spawn
float const MalicionCombatRange = 100.0f;       // an attacker further away than this is let go

// 36638 - Twilight Lord Katrana
// What the player sees (Fade to Black 24467; Wowhead 2012-05-19, 2012-01-18, 2013-06-02, wiki; as MoP): pulling
// Katrana or Malicion starts both: she yells "You've come seeking your death? Happy to oblige." and fights, and Malicion lifts
// off and watches from over the altar. Below 60 % health she raises a Twilight Barrier now and then; when she stands in one of
// the fire patches Malicion breathes at her attackers the barrier is gone at once ("dragging her through his flames"). When she
// dies, to anyone, Malicion comes down for a player (npc_azshara_malicion below).
// Replaces Legion's three SmartAI rows (aggro line, barrier at 60 %, SetData 1 1 to Malicion on death). MoP's own: how close
// to a patch counts (its radius plus 1.5 yd); that Malicion goes back to the ground within ten seconds when she is not
// fighting; the 80 yd her death reaches him over; the pair's respawn: she is never there without him (when she appears or is
// pulled a dead Malicion is brought back; when she dies while he is dead, his respawn waits for hers).
// Legion: no JustAppeared hook here, so the pair is looked at on her first update after a spawn, respawn or evade (Reset).
struct npc_azshara_twilight_lord_katrana : public ScriptedAI
{
    npc_azshara_twilight_lord_katrana(Creature* creature) : ScriptedAI(creature) { }

    void Reset() override
    {
        _barrierTimer = 0;
        _flameTimer = KATRANA_FLAME_CHECK_TIME;
        _liftOffTimer = KATRANA_LIFT_OFF_TIME;
        _standDownTimer = KATRANA_STAND_DOWN_TIME;
        _pairCheck = true;
    }

    void EnterCombat(Unit* /*who*/) override
    {
        Talk(SAY_KATRANA_AGGRO);
        // Killed by hand a moment ago: he is back for her fight
        BringMalicion();
        SignalMalicion(DATA_MALICION_LIFT_OFF);
    }

    void JustDied(Unit* /*killer*/) override
    {
        if (me->FindNearestCreature(NPC_MALICION, MalicionSignalRange))
            SignalMalicion(DATA_MALICION_GRAB);
        else if (Creature* malicion = me->FindNearestCreature(NPC_MALICION, MalicionPairRange, false))
            malicion->SetRespawnTime(MALICION_WAIT_FOR_KATRANA);    // not back before her
    }

    void UpdateAI(uint32 diff) override
    {
        if (_pairCheck)
        {
            _pairCheck = false;
            BringMalicion();
        }

        if (!UpdateVictim())
        {
            // Not fighting: Malicion has nothing to watch
            if (_standDownTimer <= diff)
            {
                _standDownTimer = KATRANA_STAND_DOWN_TIME;
                if (!me->isInCombat())
                    SignalMalicion(DATA_MALICION_STAND_DOWN);
            }
            else
                _standDownTimer -= diff;
            return;
        }

        // Malicion lands again when everyone he burned is gone; while she fights he belongs over the altar
        if (_liftOffTimer <= diff)
        {
            _liftOffTimer = KATRANA_LIFT_OFF_TIME;
            SignalMalicion(DATA_MALICION_LIFT_OFF);
        }
        else
            _liftOffTimer -= diff;

        if (_flameTimer <= diff)
        {
            _flameTimer = KATRANA_FLAME_CHECK_TIME;
            if (me->HasAura(SPELL_TWILIGHT_BARRIER) && IsInMalicionsFlames())
                me->RemoveAurasDueToSpell(SPELL_TWILIGHT_BARRIER);
        }
        else
            _flameTimer -= diff;

        if (me->HasUnitState(UNIT_STATE_CASTING))
            return;

        if (me->HealthBelowPct(60))
        {
            if (_barrierTimer <= diff)
            {
                DoCast(me, SPELL_TWILIGHT_BARRIER);
                _barrierTimer = urand(28000, 32000);
            }
            else
                _barrierTimer -= diff;
        }

        DoMeleeAttackIfReady();
    }

private:
    void BringMalicion()
    {
        if (me->FindNearestCreature(NPC_MALICION, MalicionPairRange))
            return;

        if (Creature* malicion = me->FindNearestCreature(NPC_MALICION, MalicionPairRange, false))
            malicion->Respawn(true);
    }

    void SignalMalicion(uint32 value)
    {
        if (Creature* malicion = me->FindNearestCreature(NPC_MALICION, MalicionSignalRange))
            if (malicion->IsAIEnabled)
                malicion->AI()->SetData(0, value);
    }

    bool IsInMalicionsFlames() const
    {
        Creature* malicion = me->FindNearestCreature(NPC_MALICION, MalicionSignalRange);
        if (!malicion)
            return false;

        std::list<DynamicObject*> patches;
        malicion->GetDynObjectList(patches, SPELL_FLAME_BURST_AREA);
        malicion->GetDynObjectList(patches, SPELL_FLAME_BURST_FIRE);
        for (DynamicObject* patch : patches)
            if (me->GetExactDist(patch) <= patch->GetRadius() + 1.5f)
                return true;

        return false;
    }

    uint32 _barrierTimer = 0;
    uint32 _flameTimer = KATRANA_FLAME_CHECK_TIME;
    uint32 _liftOffTimer = KATRANA_LIFT_OFF_TIME;
    uint32 _standDownTimer = KATRANA_STAND_DOWN_TIME;
    bool _pairCheck = true;
};

Position const MalicionWatchPos   = { 4764.37f, -7325.12f, 142.045f, 0.0f };    // over the altar (MoP's, from his old script)
Position const MalicionCarryPos   = { 4782.98f, -7319.07f, 135.516f, 0.0f };    // MoP's
Position const KalecgosSummonPos  = { 4730.54f, -7317.54f, 150.84f, 0.0f };     // MoP's, from his old script

// 36649 - Malicion
// What the player sees (Fade to Black 24467; sources at Katrana above): pulled, or when Katrana is, he lifts off and watches
// from over the altar, breathing a fire patch at the nearest player every 9-12 s. When Katrana dies he swoops on the living
// player closest to her, carries him off in front of where he started and says "You may have saved Azuregos, $r, but your
// life ends here."; Kalecgos arrives, yells "I don't think so, little wyrm." and kills him with one Frostfire Breath; every
// player near has the kill; Kalecgos becomes Kalec, says "And so it is done." and takes the quest for two minutes (Kalecgos'
// SmartAI rows, sql 2026_12_30_30).
// He never fights: AttackStart does nothing, he has no victim and never chases. He can be fought: a hit puts him in combat,
// he dies to enough damage and his death by anyone's hand gives the same kill to every player near (69853) and ends the scene.
// Being in combat on the ground is what starts the scene: he sends Katrana at whoever hit him and lifts off from the next
// update. While he watches or carries, an evade is refused unless the script asks for it.
// MoP's own: the timings; the 40 yd of the flames and the 60 yd of the grab; "closest to Katrana" among living players; the 90 s
// after which a grab that did not end in his death is given up; standing down after 15 s without a signal from Katrana; his
// corpse lies 60 s and he returns with Katrana, or by himself 120 s after his death while she lives.
// Legion (ours, this port): no combat manager, so an attacker further than 100 yd is taken off his threat list (which ends
// that player's combat with him); his flames' knock-back puts a player in combat with him (no spell_custom_attribute table
// here to stop it, and it was M6 on MoP): that lasts until the scene ends, he stands down or the player is 100 yd away. He
// flies by Legion's own movement row (Flight 1): the take-off turns his gravity off before each flight so its spline is a
// flight. No DamageModifier column: he never swings.
struct npc_azshara_malicion : public ScriptedAI
{
    npc_azshara_malicion(Creature* creature) : ScriptedAI(creature)
    {
        // Combat begun while he rises would take a point in the air for his home
        if (CreatureData const* data = creature->GetCreatureData())
            _homePos.Relocate(data->posX, data->posY, data->posZ, data->orientation);
        else
            _homePos = creature->GetHomePosition();
        creature->SetCorpseDelay(MALICION_CORPSE_DELAY);
    }

    void Reset() override
    {
        _state = STATE_GROUND;
        _stepTime = 0;
        _grabTime = 0;
        _flameTimer = 0;
        _signalTime = 0;
        _liftOff = false;
        _captiveGUID.Clear();
        me->SetCorpseDelay(MALICION_CORPSE_DELAY);
        RemoveFlames();
        me->SetReactState(REACT_AGGRESSIVE);
        ClearClickFlag();
    }

    // He attacks nobody, in any state: no victim, no chase to replace his flights
    void AttackStart(Unit* /*who*/) override { }

    void SetData(uint32 id, uint32 value) override
    {
        if (id != 0 || !me->IsAlive())
            return;

        switch (value)
        {
            case DATA_MALICION_LIFT_OFF:
                // From the next update, never from inside the call that pulled her or him
                if (_state == STATE_GROUND)
                    _liftOff = true;
                else if (_state == STATE_WATCH)
                    _signalTime = 0;
                break;
            case DATA_MALICION_STAND_DOWN:
                if (_state == STATE_WATCH)
                    StandDown();
                break;
            case DATA_MALICION_GRAB:
                if (_state == STATE_GROUND || _state == STATE_WATCH)
                    StartGrab();
                break;
            default:
                break;
        }
    }

    void EnterEvadeMode() override
    {
        // Watching or carrying: only the script sends him home
        if (_state == STATE_GROUND || _standingDown)
            ScriptedAI::EnterEvadeMode();
    }

    void MovementInform(uint32 type, uint32 id) override
    {
        if (type == POINT_MOTION_TYPE && id == POINT_MALICION_CARRY && _state == STATE_CARRY)
            Speak();
    }

    void SpellHit(Unit* /*caster*/, SpellInfo const* spell) override
    {
        if (spell->Id == SPELL_FROSTFIRE_BREATH && me->IsAlive())
            me->Kill(me);
    }

    void JustDied(Unit* /*killer*/) override
    {
        // His death ends the captive's ride; then the kill for every player near, the captive among them
        if (Vehicle* kit = me->GetVehicleKit())
            kit->RemoveAllPassengers();
        ClearClickFlag();
        me->CastSpell(me, SPELL_MALICION_KILL_CREDIT, true);
        RemoveFlames();
        me->SetDisableGravity(false);
        me->GetMotionMaster()->MoveFall();

        // Katrana dead: she brings him back when she returns. While she lives he returns by himself (60 s corpse + 60 s spawn
        // time), or at once when she is pulled
        if (!me->FindNearestCreature(NPC_KATRANA, MalicionPairRange) && me->FindNearestCreature(NPC_KATRANA, MalicionPairRange, false))
            me->SetRespawnTime(MALICION_WAIT_FOR_KATRANA);
    }

    void UpdateAI(uint32 diff) override
    {
        // An attacker who left is let go; the others stay in combat with him until the scene ends
        if (_combatTimer <= diff)
        {
            _combatTimer = MALICION_COMBAT_CHECK_TIME;
            if (me->isInCombat())
                LetGoOfLeavers();
        }
        else
            _combatTimer -= diff;

        switch (_state)
        {
            case STATE_GROUND:
                if (me->HasFlag(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_SPELLCLICK))
                    ClearClickFlag();     // put back by CreatureAI::EnterEvadeMode's Vehicle::Reset after Reset ran

                if (me->IsInEvadeMode())
                    return;

                // Either pull starts both: hit himself, he sends Katrana at whoever did it, and her fight lifts him off
                if (me->isInCombat())
                {
                    std::list<HostileReference*>& threats = me->getThreatManager().getThreatList();
                    if (threats.empty())
                    {
                        // Nobody left to burn: back to his spot
                        EnterEvadeMode();
                        return;
                    }

                    if (Creature* katrana = me->FindNearestCreature(NPC_KATRANA, MalicionSignalRange))
                    {
                        if (!katrana->isInCombat() && !katrana->IsInEvadeMode() && katrana->IsAIEnabled)
                            if (Unit* puller = threats.front()->getTarget())
                                if (katrana->IsValidAttackTarget(puller))
                                    katrana->AI()->AttackStart(puller);

                        if (katrana->isInCombat())
                            _liftOff = true;
                    }
                }

                if (_liftOff)
                    LiftOff();
                return;
            case STATE_WATCH:
                _signalTime += diff;
                if (_signalTime >= MALICION_SIGNAL_TIME_LIMIT)
                {
                    // Katrana is gone, dead out of reach or silent: nothing to watch
                    StandDown();
                    return;
                }

                // Knocked or pulled off his way, or the flight replaced: back to the watch point
                if (me->GetExactDist(&MalicionWatchPos) > 2.0f && me->GetMotionMaster()->GetCurrentMovementGeneratorType() != POINT_MOTION_TYPE)
                    FlyTo(POINT_MALICION_WATCH, MalicionWatchPos);

                if (_flameTimer <= diff)
                {
                    _flameTimer = urand(9000, 12000);
                    if (Player* target = SelectPlayer(me, 40.0f))
                        me->CastSpell(target, SPELL_FLAME_BURST_TRIGGER, true);
                }
                else
                    _flameTimer -= diff;
                return;
            default:
                break;
        }

        // The grab
        _stepTime += diff;
        _grabTime += diff;
        if (_grabTime >= MALICION_GRAB_TIME_LIMIT)
        {
            // Kalecgos did not kill him
            StandDown();
            return;
        }

        switch (_state)
        {
            case STATE_SWOOP:
                if (_stepTime >= 1000)
                    Seize();
                break;
            case STATE_CARRY:
                if (_stepTime >= 15000)     // the point was not reported
                    Speak();
                break;
            case STATE_SPEAK:
                if (_stepTime >= 2000)
                {
                    me->SummonCreature(NPC_KALECGOS, KalecgosSummonPos, TEMPSUMMON_MANUAL_DESPAWN);
                    SetState(STATE_AWAIT_KALECGOS);
                }
                break;
            default:
                break;
        }
    }

private:
    enum MalicionState
    {
        STATE_GROUND,           // at his spawn
        STATE_WATCH,            // over the altar while Katrana fights
        STATE_SWOOP,            // down on the captive
        STATE_CARRY,            // with him to the carry point
        STATE_SPEAK,            // his line
        STATE_AWAIT_KALECGOS    // until the breath
    };

    void SetState(MalicionState state)
    {
        _state = state;
        _stepTime = 0;
    }

    void RemoveFlames()
    {
        me->RemoveDynObject(SPELL_FLAME_BURST_AREA);
        me->RemoveDynObject(SPELL_FLAME_BURST_FIRE);
    }

    // His vehicle kit (VehicleId 571) sets the spellclick npc flag at install and whenever his seat empties (Vehicle.cpp
    // Install / RemovePassenger), and he has no npc_spellclick_spells row: a click cursor that does nothing (as MoP's C8 fix)
    void ClearClickFlag()
    {
        me->RemoveFlag(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_SPELLCLICK);
    }

    // Legion has no combat manager: a target taken off the threat list is out of combat with him (HostileRefManager)
    void LetGoOfLeavers()
    {
        std::list<Unit*> leavers;
        for (HostileReference* ref : me->getThreatManager().getThreatList())
            if (Unit* target = ref->getTarget())
                if (target->GetExactDist(me) > MalicionCombatRange)
                    leavers.push_back(target);

        for (Unit* target : leavers)
            me->DeleteFromThreatList(target);
    }

    // A flight, not a walk through the air: the gravity goes before the spline is made (MoveSplineInit flies a levitating
    // unit); his movement row (Flight 1) keeps it off while he is above the ground
    void FlyTo(uint32 pointId, Position const& pos)
    {
        me->SetDisableGravity(true);
        me->GetMotionMaster()->MovePoint(pointId, pos, false);
    }

    void TakeOff()
    {
        _liftOff = false;
        me->AttackStop();
        me->SetReactState(REACT_PASSIVE);
        me->SetWalk(false);
    }

    void LiftOff()
    {
        SetState(STATE_WATCH);
        _flameTimer = urand(5000, 7000);
        _signalTime = 0;
        TakeOff();
        FlyTo(POINT_MALICION_WATCH, MalicionWatchPos);
    }

    // Home, landed, the scene ready again
    void StandDown()
    {
        if (Vehicle* kit = me->GetVehicleKit())
            kit->RemoveAllPassengers();
        ClearClickFlag();

        // No patch burns on after the scene
        RemoveFlames();
        me->SetHomePosition(_homePos);
        _standingDown = true;
        ScriptedAI::EnterEvadeMode();
        _standingDown = false;
    }

    void StartGrab()
    {
        SetState(STATE_SWOOP);
        _grabTime = 0;
        TakeOff();

        // "Whoever is closest to her" (Wowhead 2013-06-02); chosen once
        Creature* katrana = me->FindNearestCreature(NPC_KATRANA, MalicionSignalRange, false);
        Player* captive = SelectPlayer(katrana ? static_cast<WorldObject*>(katrana) : me, 60.0f);
        if (!captive)
            return;

        _captiveGUID = captive->GetGUID();
        FlyTo(POINT_MALICION_SWOOP, Position(captive->GetPositionX(), captive->GetPositionY(), captive->GetPositionZ() + 3.0f));
    }

    void Seize()
    {
        Player* captive = ObjectAccessor::GetPlayer(*me, _captiveGUID);
        if (!captive || !captive->IsAlive() || captive->GetExactDist(me) > 60.0f)
        {
            // Dead or gone in that second: the next one
            captive = SelectPlayer(me, 60.0f);
            _captiveGUID = captive ? captive->GetGUID() : ObjectGuid::Empty;
        }

        // Triggered: not refused to a casting player; off his mount first (Unit::EnterVehicle's own rule)
        if (captive)
        {
            captive->RemoveAurasByType(SPELL_AURA_MOUNTED);
            captive->CastSpell(me, SPELL_RIDE_VEHICLE, true);
        }

        SetState(STATE_CARRY);
        FlyTo(POINT_MALICION_CARRY, MalicionCarryPos);
    }

    void Speak()
    {
        SetState(STATE_SPEAK);
        Player* captive = ObjectAccessor::GetPlayer(*me, _captiveGUID);
        if (captive)
            me->SetFacingToObject(captive);
        Talk(SAY_MALICION_CAPTIVE, captive ? captive->GetGUID() : ObjectGuid::Empty);
    }

    // The living player closest to the reference point, no further than range from Malicion
    Player* SelectPlayer(WorldObject* reference, float range) const
    {
        Player* best = nullptr;
        float bestDist = 0.0f;
        Map::PlayerList const& players = me->GetMap()->GetPlayers();
        for (Map::PlayerList::const_iterator itr = players.begin(); itr != players.end(); ++itr)
        {
            Player* player = itr->getSource();
            if (!player || !player->IsInWorld() || !player->IsAlive() || player->isGameMaster() || !player->InSamePhase(me))
                continue;

            if (player->GetExactDist(me) > range)
                continue;

            float dist = player->GetExactDist(reference);
            if (!best || dist < bestDist)
            {
                best = player;
                bestDist = dist;
            }
        }

        return best;
    }

    Position _homePos;
    ObjectGuid _captiveGUID;
    MalicionState _state = STATE_GROUND;
    uint32 _stepTime = 0;
    uint32 _grabTime = 0;
    uint32 _flameTimer = 0;
    uint32 _signalTime = 0;
    uint32 _combatTimer = MALICION_COMBAT_CHECK_TIME;
    bool _liftOff = false;          // asked to lift off: done from UpdateAI
    bool _standingDown = false;
};

} // namespace azshara_c3e

// --- end S-C3e ---

// --- S-Da: 26374 Ready the Ground Troops, 26337 Beating the Market, 26361 Smoot's Samophlange ---

#include "Spell.h"
#include "World.h"
#include <utility>

// Player::RewardPlayerAndGroupAtEvent is no use for a credit given by a creature: it asks TalkedToCreature first, which
// credits the player alone and returns, and for the group it calls KilledMonsterCredit(credit, source guid), which counts
// the source's own entry instead of the credit (Player.cpp, KilledMonsterCredit: real_entry = killed->GetEntry()). This
// gives the credit entry itself to the player and to his group members within reward distance (alive, or dead without a
// released corpse), as the group half of RewardPlayerAndGroupAtEvent meant to.
static void MobilizationCredit(Player* player, uint32 creditEntry, WorldObject* source)
{
    if (!player || !player->IsInWorld() || !source || !source->IsInWorld())
        return;

    if (Group* group = player->GetGroup())
    {
        group->ForEachMemberInMap(player->GetMap(), [creditEntry, source](Player* member)
        {
            if (member->IsInWorld() && member->IsAtGroupRewardDistance(source) && (member->IsAlive() || !member->GetCorpse()))
                member->KilledMonsterCredit(creditEntry);
        });
    }
    else
        player->KilledMonsterCredit(creditEntry);
}

// The player's side of a scripted fight: the player himself, his group (raid) and their pets and guardians.
static bool MobilizationIsOnSide(Creature const* me, ObjectGuid const& playerGUID, Unit const* unit)
{
    if (!unit || playerGUID.IsEmpty())
        return false;

    Player const* player = unit->GetCharmerOrOwnerPlayerOrPlayerItself();
    if (!player)
        return false;

    if (player->GetGUID() == playerGUID)
        return true;

    Player const* owner = ObjectAccessor::GetPlayer(*me, playerGUID);
    return owner && player->IsInSameRaidWith(owner);
}

// Ends a scripted fight at once: auras other units put on him (bleeds, curses would start it again), threat and combat.
static void MobilizationEndFight(Creature* me)
{
    std::vector<std::pair<uint32, ObjectGuid>> foreign;
    for (auto const& itr : me->GetAppliedAuras())
        if (itr.second && itr.second->GetBase() && itr.second->GetBase()->GetCasterGUID() != me->GetGUID())
            foreign.emplace_back(itr.second->GetBase()->GetId(), itr.second->GetBase()->GetCasterGUID());

    for (auto const& aura : foreign)
        me->RemoveAurasDueToSpell(aura.first, aura.second);

    me->DeleteThreatList();
    me->CombatStop(true);
    me->GetMotionMaster()->Clear();
    me->StopMoving();
}

enum AzsharaGroundTroops
{
    NPC_AWOL_GRUNT                  = 42646,
    NPC_AWOL_GRUNT_CREDIT           = 42893,    // quest_objectives 265908: 12

    QUEST_READY_THE_GROUND_TROOPS   = 26374,
    SPELL_CHEWING_OUT               = 80017,    // spellclick, cast by the player, 2.5 s
    BROADCAST_CHEWS_OUT             = 42814,    // "chews out an AWOL grunt." (the base points of both effects of 80017)

    TALK_GRUNT_CHALLENGE            = 0,        // turns on the player
    TALK_GRUNT_YIELD                = 1,        // beaten
    TALK_GRUNT_APOLOGY              = 2,

    POINT_GRUNT_LEAVE               = 1,
    FACTION_GRUNT_BRAWL             = 16,
    GRUNT_CLAIM_MS                  = 4000,     // a click stays valid this long: the 2.5 s cast and some slack
};

// AWOL Grunt 42646 - Ready the Ground Troops (26374)
// Sourced (MoP: broadcast texts 42803-42824 in one block, Wowhead 2010-12-20 "or just beat them", 2012-12-28):
// the player yells at a grunt (spellclick 80017, 2.5 s cast); the grunt either apologizes and leaves, or turns on the
// player, is beaten down, gives in and reports for duty. Either way he counts once (credit 42893) and is gone until he
// respawns (120 s). Ours: the 50/50 split, the walk-off, a grunt belongs to one player at a time.
// A click is remembered here; when the cast lands, the spell script hands this grunt to ChewedOutBy(). In the brawl he
// fights his player alone (faction 16 with IMMUNE_TO_NPC: guards stay out, passers-by are not pulled, REACT_DEFENSIVE);
// that player, his group and their pets may hurt him, nobody else's hit counts, and he gives in instead of dying.
struct npc_azshara_awol_grunt : public ScriptedAI
{
    npc_azshara_awol_grunt(Creature* creature) : ScriptedAI(creature), state(STATE_IDLE) { }

    enum States
    {
        STATE_IDLE,     // clickable
        STATE_BRAWL,    // fighting his player
        STATE_LEAVING,  // answered and credited: walking off, never clickable again in this life
    };

    void Reset() override
    {
        // spawn, respawn and evade (the player fled, died or logged out): a fresh grunt again
        scheduler.CancelAll();
        claims.clear();
        ownerGUID = ObjectGuid::Empty;
        state = STATE_IDLE;
        me->setFaction(me->GetCreatureTemplate()->faction);
        me->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);
        me->SetReactState(REACT_AGGRESSIVE);

        // CreatureAI::EnterEvadeMode calls this with UNIT_STATE_EVADE set while he walks home, when he can neither
        // attack nor be hurt: no click until JustReachedHome (or the check in UpdateAI)
        if (me->IsInEvadeMode())
            me->RemoveFlag(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_SPELLCLICK);
        else
            me->SetFlag(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_SPELLCLICK);
    }

    void JustReachedHome() override
    {
        if (state == STATE_IDLE)
            me->SetFlag(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_SPELLCLICK);
    }

    // Unit::HandleSpellClick calls this right after it started the player's cast, and also when the cast was refused
    // (mounted, moving, already casting). Only a cast this click started counts: 80017 is the player's current
    // spell and its timer has not run yet.
    void OnSpellClick(Unit* clicker) override
    {
        if (state != STATE_IDLE || me->isInCombat() || me->IsInEvadeMode() || !clicker)
            return;

        Player* player = clicker->ToPlayer();
        if (!player)
            return;

        Spell* spell = player->GetCurrentSpell(CURRENT_GENERIC_SPELL);
        if (!spell || spell->GetSpellInfo()->Id != SPELL_CHEWING_OUT || spell->GetRemainingCastTime() != spell->GetCastTime())
            return;

        claims[player->GetGUID()] = getMSTime();
    }

    // Age in ms of this player's click on this grunt, or -1 if he has none still valid. The claim is used up.
    int32 TakeClaim(ObjectGuid const& playerGUID)
    {
        auto itr = claims.find(playerGUID);
        if (itr == claims.end())
            return -1;

        uint32 age = getMSTimeDiff(itr->second, getMSTime());
        claims.erase(itr);
        return age <= GRUNT_CLAIM_MS ? int32(age) : -1;
    }

    // true while nobody has him: idle, alive, not fighting, not walking home
    bool IsFree() const
    {
        return state == STATE_IDLE && me->IsAlive() && !me->isInCombat() && !me->IsInEvadeMode();
    }

    // true if he answered the yell
    bool ChewedOutBy(Player* player)
    {
        if (!IsFree() || player->GetQuestStatus(QUEST_READY_THE_GROUND_TROOPS) != QUEST_STATUS_INCOMPLETE)
            return false;

        claims.clear();
        ownerGUID = player->GetGUID();
        me->RemoveFlag(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_SPELLCLICK);
        me->StopMoving();
        me->SetStandState(UNIT_STAND_STATE_STAND);
        me->SetFacingToObject(player);

        if (roll_chance_i(50))
        {
            state = STATE_LEAVING;
            Talk(TALK_GRUNT_APOLOGY, player->GetGUID());
            MobilizationCredit(player, NPC_AWOL_GRUNT_CREDIT, me);
            ScheduleLeave();
            return true;
        }

        state = STATE_BRAWL;
        Talk(TALK_GRUNT_CHALLENGE, player->GetGUID());
        me->setFaction(FACTION_GRUNT_BRAWL);
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_NPC);
        me->SetReactState(REACT_DEFENSIVE);
        AttackStart(player);

        // refused (a game master, an unreachable player): no brawl, back to a fresh grunt
        if (me->getVictim() != player || !me->isInCombat())
            EnterEvadeMode();

        return true;
    }

    // Spell::EffectTaunt and the threat list come through here. In the brawl only his player's side may turn him (a
    // taunt from the group's tank or a pet holds him while its aura lasts); anybody else's taunt does nothing
    // (Creature::SelectVictim keeps getVictim() under a taunt aura).
    void AttackStart(Unit* who) override
    {
        if (state == STATE_LEAVING || !who)
            return;

        if (state == STATE_BRAWL && !MobilizationIsOnSide(me, ownerGUID, who))
            return;

        ScriptedAI::AttackStart(who);
    }

    // In the brawl he goes for nobody but his player (ThreatManager::getHostilTarget skips the rest through
    // Creature::canCreatureAttack): when that player is gone he evades.
    bool CanAIAttack(Unit const* target) const override
    {
        if (state == STATE_IDLE)
            return true;

        return state == STATE_BRAWL && target && target->GetGUID() == ownerGUID;
    }

    void DamageTaken(Unit* attacker, uint32& damage, DamageEffectType /*dmgType*/) override
    {
        if (state == STATE_IDLE)
            return;

        if (state == STATE_LEAVING || !MobilizationIsOnSide(me, ownerGUID, attacker))
        {
            damage = 0;
            return;
        }

        if (damage < me->GetHealth())
            return;

        // beaten, not killed
        damage = 0;
        state = STATE_LEAVING;
        scheduler.CancelAll();
        me->setFaction(me->GetCreatureTemplate()->faction);
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);
        me->SetReactState(REACT_PASSIVE);
        me->AttackStop();

        // Unit::DealDamage goes on after this hook and would put him back into combat: end it on the next update
        scheduler.Schedule(Milliseconds(1), [this](TaskContext /*context*/)
        {
            MobilizationEndFight(me);
            me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);

            if (Player* owner = ObjectAccessor::GetPlayer(*me, ownerGUID))
            {
                me->SetFacingToObject(owner);
                Talk(TALK_GRUNT_YIELD, owner->GetGUID());
                MobilizationCredit(owner, NPC_AWOL_GRUNT_CREDIT, me);
            }

            ScheduleLeave();
        });
    }

    void MovementInform(uint32 type, uint32 pointId) override
    {
        if (type == POINT_MOTION_TYPE && pointId == POINT_GRUNT_LEAVE && state == STATE_LEAVING)
            me->DespawnOrUnsummon(100);
    }

    void EnterEvadeMode() override
    {
        // a grunt who answered stays locked until he is gone; Reset() would make him clickable again
        if (state == STATE_LEAVING)
            return;

        ScriptedAI::EnterEvadeMode();
    }

    void UpdateAI(uint32 diff) override
    {
        scheduler.Update(diff);

        if (state == STATE_LEAVING)
            return;

        if (state == STATE_BRAWL && !me->isInCombat())
        {
            // a brawl without combat would never end (UpdateVictim does nothing out of combat)
            EnterEvadeMode();
            return;
        }

        if (state == STATE_IDLE && !me->isInCombat() && !me->IsInEvadeMode() && !me->HasFlag(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_SPELLCLICK))
            me->SetFlag(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_SPELLCLICK);

        if (!UpdateVictim())
            return;

        DoMeleeAttackIfReady();
    }

private:
    TaskScheduler scheduler;
    std::map<ObjectGuid, uint32> claims;    // player -> getMSTime() of his click
    ObjectGuid ownerGUID;
    States state;

    void ScheduleLeave()
    {
        scheduler.Schedule(Seconds(2), [this](TaskContext /*context*/)
        {
            me->SetWalk(false);
            me->GetMotionMaster()->MovePoint(POINT_GRUNT_LEAVE, me->GetNearPosition(15.0f, frand(0.0f, float(2 * M_PI))));
        });

        // whether or not he gets there
        scheduler.Schedule(Seconds(10), [this](TaskContext /*context*/)
        {
            me->DespawnOrUnsummon(100);
        });
    }
};

// Chewing Out 80017 (the AWOL Grunt's spellclick, cast by the player, 2.5 s). Effect 0 is a dummy on units within
// 10 yd of the caster (TARGET_UNIT_SRC_AREA_ENTRY with no conditions), effect 1 a script effect on the caster; both
// carry broadcast text 42814 as base points.
// One yell disciplines one grunt: the one the caster clicked (his latest click), also when that grunt walked on
// during the cast (20 yd covers 2.5 s of walking from click range). If another player's yell took that grunt first,
// the nearest free grunt within the spell's 10 yd hears it; if there is none, "Invalid target".
// Before, 80017 had no script and nothing gave credit 42893: the quest could not be completed.
class spell_azshara_chewing_out : public SpellScript
{
    PrepareSpellScript(spell_azshara_chewing_out);

    void SelectClickedGrunt(std::list<WorldObject*>& targets)
    {
        targets.clear();

        Player* caster = GetCaster()->ToPlayer();
        if (!caster)
            return;

        std::list<Creature*> grunts;
        caster->GetCreatureListWithEntryInGrid(grunts, NPC_AWOL_GRUNT, 20.0f);

        Creature* clicked = nullptr;
        int32 clickedAge = 0;
        Creature* nearestFree = nullptr;
        for (Creature* grunt : grunts)
        {
            if (!grunt->IsAIEnabled)
                continue;

            npc_azshara_awol_grunt* ai = dynamic_cast<npc_azshara_awol_grunt*>(grunt->AI());
            if (!ai)
                continue;

            int32 age = ai->TakeClaim(caster->GetGUID());
            if (!ai->IsFree())
                continue;

            if (age >= 0 && (!clicked || age < clickedAge))
            {
                clicked = grunt;
                clickedAge = age;
            }

            if (caster->GetExactDist(grunt) <= 10.0f && (!nearestFree || caster->GetExactDist(grunt) < caster->GetExactDist(nearestFree)))
                nearestFree = grunt;
        }

        if (!clicked)
            clicked = nearestFree;

        if (clicked)
            targets.push_back(clicked);
        else
            GetSpell()->SendCastResult(caster, GetSpellInfo(), SPELL_FAILED_BAD_TARGETS);
    }

    // the emote is the player's, once per grunt who answered ("<name> chews out an AWOL grunt.")
    void HandleGrunt(SpellEffIndex /*effIndex*/)
    {
        Player* caster = GetCaster()->ToPlayer();
        Creature* grunt = GetHitCreature();
        if (!caster || !grunt || !grunt->IsAIEnabled)
            return;

        if (npc_azshara_awol_grunt* ai = dynamic_cast<npc_azshara_awol_grunt*>(grunt->AI()))
            if (ai->ChewedOutBy(caster))
                caster->Talk(BROADCAST_CHEWS_OUT, CHAT_MSG_EMOTE, sWorld->getFloatConfig(CONFIG_LISTEN_RANGE_TEXTEMOTE), grunt);
    }

    // done in HandleGrunt: the order in which the caster's and the grunt's effects are hit is not fixed
    void HandleScript(SpellEffIndex effIndex)
    {
        PreventHitDefaultEffect(effIndex);
    }

    void Register() override
    {
        OnObjectAreaTargetSelect += SpellObjectAreaTargetSelectFn(spell_azshara_chewing_out::SelectClickedGrunt, EFFECT_0, TARGET_UNIT_SRC_AREA_ENTRY);
        OnEffectHitTarget += SpellEffectFn(spell_azshara_chewing_out::HandleGrunt, EFFECT_0, SPELL_EFFECT_DUMMY);
        OnEffectHitTarget += SpellEffectFn(spell_azshara_chewing_out::HandleScript, EFFECT_1, SPELL_EFFECT_SCRIPT_EFFECT);
    }
};


enum AzsharaBeatingTheMarket
{
    QUEST_BEATING_THE_MARKET        = 26337,
    NPC_FOREMAN_INTIMIDATED_CREDIT  = 42798,    // quest_objectives 265357
    GOSSIP_MENU_FOREMAN             = 11659,    // option 0: "Nobody shorts Garrosh Hellscream. ..."

    SPELL_FOREMAN_STRIKE            = 11976,
    SPELL_FOREMAN_CLEAVE            = 15284,

    SAY_FOREMAN_REFUSE              = 0,        // "Nobody tells me how to run my business here."
    SAY_FOREMAN_EXCUSE_1            = 1,        // 1-4: excuses while he is losing
    SAY_FOREMAN_STOP                = 5,        // "Okay okay, stop! Stop! You make a compelling argument."
    SAY_FOREMAN_PROMISE             = 6,        // "I'll double the worker shifts ..."

    EVENT_FOREMAN_STRIKE            = 1,
    EVENT_FOREMAN_CLEAVE            = 2,

    FACTION_FOREMAN_FIGHT           = 14,
};

// health percentages of the four excuses and of the yield (ours: the sources say "once his HP is low enough")
static int32 const foremanExcusePct[4] = { 85, 65, 45, 30 };
static int32 const foremanYieldPct = 15;

// Bilgewater Foreman 42777 - Beating the Market (26337)
// Sourced (Wowhead 2011-01-06, both TDBs' menu 11659 and texts 42724, 42738-42743, Strike 11976 / Cleave 15284): the
// player threatens a foreman through his gossip, the foreman refuses and fights, makes excuses as he loses, and at low
// health gives in and promises to finish the ships (credit 42798). Ours: the health steps, and that he fights the
// threatening player alone and stays for the next one.
// Idle he is an ordinary Bilgewater Cartel NPC with a gossip. The threat (option 0, offered with the quest in the log)
// makes him fight the player who made it: faction 14 with IMMUNE_TO_NPC (guards stay out), REACT_DEFENSIVE (nobody
// else is pulled), melee and Strike on his victim only (no Cleave, which chains to players beside the victim). The
// challenger, his group and their pets can hurt him; anybody else's hit does nothing. At 15 % he gives in instead of
// dying, credits the challenger and his group, and walks back to his post as he was.
// Replaces UWOW's SmartAI, which turned him faction 14 for everyone around, credited the last invoker alone and
// despawned him for his respawn time.
struct npc_azshara_bilgewater_foreman : public ScriptedAI
{
    npc_azshara_bilgewater_foreman(Creature* creature) : ScriptedAI(creature), state(STATE_IDLE), excusesSaid(0) { }

    enum States
    {
        STATE_IDLE,     // gossip; fights like any NPC if somebody attacks him
        STATE_FIGHT,    // threatened: fights the challenger only
        STATE_YIELDED,  // gave in: friendly, passive, untouchable until the scene is over
    };

    void Reset() override
    {
        // spawn, respawn, evade (the challenger fled, died or logged out) and the end of the yield scene
        scheduler.CancelAll();
        events.Reset();
        challengerGUID = ObjectGuid::Empty;
        excusesSaid = 0;
        state = STATE_IDLE;
        me->setFaction(me->GetCreatureTemplate()->faction);
        me->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);
        me->SetReactState(REACT_AGGRESSIVE);

        // no gossip while he walks home (UNIT_STATE_EVADE): JustReachedHome or the check in UpdateAI opens it again
        if (!me->IsInEvadeMode())
            me->SetFlag(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_GOSSIP);
        else
            me->RemoveFlag(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_GOSSIP);
    }

    void JustReachedHome() override
    {
        if (state == STATE_IDLE)
        {
            me->SetFullHealth();
            me->SetFlag(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_GOSSIP);
        }
    }

    // WorldSession::HandleGossipSelectOption calls this before it checks the option against the menu shown, then
    // Player::OnGossipSelect closes the window (the option has no action menu).
    void sGossipSelect(Player* player, uint32 menuId, uint32 gossipListId) override
    {
        if (menuId != GOSSIP_MENU_FOREMAN || gossipListId != 0)
            return;

        player->PlayerTalkClass->SendCloseGossip();

        if (state != STATE_IDLE || me->isInCombat() || me->IsInEvadeMode())
            return;

        if (player->GetQuestStatus(QUEST_BEATING_THE_MARKET) != QUEST_STATUS_INCOMPLETE)
            return;

        state = STATE_FIGHT;
        challengerGUID = player->GetGUID();
        excusesSaid = 0;
        me->RemoveFlag(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_GOSSIP);
        Talk(SAY_FOREMAN_REFUSE, player->GetGUID());
        me->setFaction(FACTION_FOREMAN_FIGHT);
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_NPC);
        me->SetReactState(REACT_DEFENSIVE);
        AttackStart(player);

        // refused (a game master, an unreachable player): no fight, back to idle
        if (me->getVictim() != player || !me->isInCombat())
            EnterEvadeMode();
    }

    void EnterCombat(Unit* /*who*/) override
    {
        events.Reset();
        events.ScheduleEvent(EVENT_FOREMAN_STRIKE, urand(5000, 7000));
        events.ScheduleEvent(EVENT_FOREMAN_CLEAVE, urand(8000, 12000));
    }

    // an outsider's taunt is refused and he keeps his victim
    void AttackStart(Unit* who) override
    {
        if (state == STATE_YIELDED || !who)
            return;

        if (state == STATE_FIGHT && !MobilizationIsOnSide(me, challengerGUID, who))
            return;

        ScriptedAI::AttackStart(who);
    }

    bool CanAIAttack(Unit const* target) const override
    {
        if (state == STATE_IDLE)
            return true;

        return state == STATE_FIGHT && target && target->GetGUID() == challengerGUID;
    }

    void DamageTaken(Unit* attacker, uint32& damage, DamageEffectType /*dmgType*/) override
    {
        if (state == STATE_IDLE)
            return;

        if (state == STATE_YIELDED || !MobilizationIsOnSide(me, challengerGUID, attacker))
        {
            damage = 0;
            return;
        }

        if (damage < me->GetHealth() && !me->HealthBelowPctDamaged(foremanYieldPct, damage))
        {
            // one excuse per hit at most: a big hit skips to the latest one
            while (excusesSaid < 4 && me->HealthBelowPctDamaged(foremanExcusePct[excusesSaid], damage))
            {
                if (excusesSaid == 3 || !me->HealthBelowPctDamaged(foremanExcusePct[excusesSaid + 1], damage))
                    Talk(SAY_FOREMAN_EXCUSE_1 + excusesSaid);
                ++excusesSaid;
            }

            return;
        }

        // gives in, never dies
        if (damage >= me->GetHealth())
            damage = me->GetHealth() - 1;

        state = STATE_YIELDED;
        events.Reset();
        scheduler.CancelAll();
        me->setFaction(me->GetCreatureTemplate()->faction);
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);
        me->SetReactState(REACT_PASSIVE);
        me->AttackStop();

        // Unit::DealDamage goes on after this hook and would put him back into combat: end it on the next update
        scheduler.Schedule(Milliseconds(1), [this](TaskContext /*context*/)
        {
            MobilizationEndFight(me);
            me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);

            Player* challenger = ObjectAccessor::GetPlayer(*me, challengerGUID);
            if (challenger)
                me->SetFacingToObject(challenger);

            Talk(SAY_FOREMAN_STOP, challengerGUID);
        });

        scheduler.Schedule(Seconds(3), [this](TaskContext /*context*/)
        {
            Talk(SAY_FOREMAN_PROMISE, challengerGUID);
            if (Player* challenger = ObjectAccessor::GetPlayer(*me, challengerGUID))
                MobilizationCredit(challenger, NPC_FOREMAN_INTIMIDATED_CREDIT, me);
        });

        scheduler.Schedule(Seconds(7), [this](TaskContext /*context*/)
        {
            // back to his post and to STATE_IDLE: the evade walks him home and calls Reset()
            state = STATE_IDLE;
            EnterEvadeMode();
        });
    }

    void EnterEvadeMode() override
    {
        // the yield scene ends by itself
        if (state == STATE_YIELDED)
            return;

        ScriptedAI::EnterEvadeMode();
    }

    void UpdateAI(uint32 diff) override
    {
        scheduler.Update(diff);

        if (state == STATE_YIELDED)
            return;

        if (state == STATE_FIGHT && !me->isInCombat())
        {
            // a fight without combat would never end (UpdateVictim does nothing out of combat)
            EnterEvadeMode();
            return;
        }

        if (state == STATE_IDLE && !me->isInCombat() && !me->IsInEvadeMode() && !me->HasFlag(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_GOSSIP))
            me->SetFlag(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_GOSSIP);

        if (!UpdateVictim())
            return;

        events.Update(diff);

        if (me->HasUnitState(UNIT_STATE_CASTING))
            return;

        while (uint32 eventId = events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_FOREMAN_STRIKE:
                    DoCastVictim(SPELL_FOREMAN_STRIKE);
                    events.ScheduleEvent(EVENT_FOREMAN_STRIKE, urand(17000, 22000));
                    break;
                case EVENT_FOREMAN_CLEAVE:
                    // 15284 chains to two more enemies within 5 yd of the victim: only in an ordinary fight
                    if (state == STATE_IDLE)
                        DoCastVictim(SPELL_FOREMAN_CLEAVE);
                    events.ScheduleEvent(EVENT_FOREMAN_CLEAVE, urand(15000, 19000));
                    break;
                default:
                    break;
            }
        }

        DoMeleeAttackIfReady();
    }

private:
    TaskScheduler scheduler;
    EventMap events;
    ObjectGuid challengerGUID;
    States state;
    uint8 excusesSaid;
};

enum AzsharaSmootsSamophlange
{
    QUEST_SMOOTS_SAMOPHLANGE        = 26361,
    ITEM_INDUCTION_SAMOPHLANGE      = 58224,
    GO_INDUCTION_SAMOPHLANGE        = 204091,

    SPELL_SLAM_SMOOT                = 79936,    // spellclick, cast by the player: stun 10 s
    SPELL_SUMMON_SAMOPHLANGE        = 79948,    // gameobject 204091 behind the caster for 20 s
    SPELL_CARRYING_A_SAMOPHLANGE    = 79919,

    SAY_SMOOT_SAMOPHLANGE           = 0,        // "All hail Samophlange!" and six more
    EMOTE_SMOOT_TACKLED             = 1,        // "$n stiff-arms Smoot and throws him to the ground."
    SAY_SMOOT_FAILED                = 2,        // "Oh samophlange... I have failed you!"

    GROUP_SMOOT_CARRY               = 1,
    GROUP_SMOOT_CHEST               = 2,
};

// Smoot 42644 - Smoot's Samophlange (26361)
// Sourced (the 7.3.5 quest text "He's running all over town with it"; Wowhead 2013-08-24: he runs a set route, click
// him, "after about five seconds the samophlange appears on the ground next to him", 2011-12-02 the lament; both TDBs:
// spellclick 79936, template aura 79919, gameobject 204091 loot 58224 at 100 %, no spawn of 204091): he runs his route
// carrying the samophlange; Slam Smoot stuns him; five seconds later the Induction Samophlange lies by him for 20 s.
// Ours: when he says his Samophlange lines.
// The dropped object is a chest summoned by a spell: it can go as soon as one player has looted it. So every player
// who tackled Smoot for this samophlange is remembered, and when it is gone (looted or expired) those who still lack the
// part, and their group members nearby, are handed it. One samophlange lies at a time; a tackle while one is pending
// or lying joins it. A player whose bags were full stays owed and gets it within 5 minutes once he has room.
// Before, Smoot stood still and the click only stunned him; four static samophlanges (in neither TDB) gave the part.
struct npc_azshara_smoot : public ScriptedAI
{
    npc_azshara_smoot(Creature* creature) : ScriptedAI(creature), dropPending(false), chestChecks(0), owedTimer(0) { }

    void Reset() override
    {
        scheduler.CancelAll();
        dropPending = false;
        SettleTacklers();

        scheduler.Schedule(Seconds(15), Seconds(30), [this](TaskContext context)
        {
            if (!me->isInCombat() && !me->HasUnitState(UNIT_STATE_STUNNED) && me->HasAura(SPELL_CARRYING_A_SAMOPHLANGE))
                Talk(SAY_SMOOT_SAMOPHLANGE);

            context.Repeat(Seconds(30), Seconds(60));
        });
    }

    void SpellHit(Unit* caster, SpellInfo const* spell) override
    {
        Player* player = caster ? caster->ToPlayer() : nullptr;
        if (!player || spell->Id != SPELL_SLAM_SMOOT)
            return;

        Talk(EMOTE_SMOOT_TACKLED, player->GetGUID());
        tacklers.insert(player->GetGUID());

        if (dropPending || !chestGUID.IsEmpty())
            return;

        dropPending = true;
        scheduler.Schedule(Seconds(5), [this](TaskContext /*context*/)
        {
            dropPending = false;
            Talk(SAY_SMOOT_FAILED);
            dropPos = me->GetPosition();
            // triggered: he is still stunned
            me->CastSpell(me, SPELL_SUMMON_SAMOPHLANGE, true);
            if (GameObject* chest = me->FindNearestGameObject(GO_INDUCTION_SAMOPHLANGE, 10.0f))
                chestGUID = chest->GetGUID();

            me->RemoveAurasDueToSpell(SPELL_CARRYING_A_SAMOPHLANGE);

            // he carries one again when the dropped one is gone
            scheduler.CancelGroup(GROUP_SMOOT_CARRY);
            scheduler.Schedule(Seconds(20), GROUP_SMOOT_CARRY, [this](TaskContext /*context*/)
            {
                me->CastSpell(me, SPELL_CARRYING_A_SAMOPHLANGE, true);
            });

            // watch the samophlange: looted (gone) or expired after its 20 s
            chestChecks = 0;
            scheduler.CancelGroup(GROUP_SMOOT_CHEST);
            scheduler.Schedule(Seconds(1), GROUP_SMOOT_CHEST, [this](TaskContext context)
            {
                GameObject* chest = chestGUID.IsEmpty() ? nullptr : ObjectAccessor::GetGameObject(*me, chestGUID);
                if (chest && chest->isSpawned() && ++chestChecks <= 21)
                {
                    context.Repeat(Seconds(1));
                    return;
                }

                SettleTacklers();
            });
        });
    }

    void UpdateAI(uint32 diff) override
    {
        scheduler.Update(diff);

        // not a scheduler task: Reset() (evade, respawn) must not drop what is owed
        if (!owed.empty())
        {
            owedTimer += diff;
            if (owedTimer >= 3000)
            {
                owedTimer = 0;
                PayOwed();
            }
        }

        if (!UpdateVictim())
            return;

        DoMeleeAttackIfReady();
    }

private:
    TaskScheduler scheduler;
    std::set<ObjectGuid> tacklers;
    std::map<ObjectGuid, uint32> owed;      // player -> tries left
    uint32 owedTimer;
    ObjectGuid chestGUID;
    Position dropPos;
    bool dropPending;
    uint32 chestChecks;

    void GiveSamophlange(Player* player)
    {
        if (!player || !player->IsInWorld() || !player->IsAlive() || player->GetMap() != me->GetMap())
            return;

        if (player->GetExactDist(&dropPos) > 40.0f)
            return;

        if (player->GetQuestStatus(QUEST_SMOOTS_SAMOPHLANGE) != QUEST_STATUS_INCOMPLETE || player->HasItemCount(ITEM_INDUCTION_SAMOPHLANGE, 1, true))
            return;

        // no room: he reads the bag error once and stays owed (PayOwed tries again quietly)
        ItemPosCountVec dest;
        InventoryResult msg = player->CanStoreNewItem(NULL_BAG, NULL_SLOT, dest, ITEM_INDUCTION_SAMOPHLANGE, 1);
        if (msg != EQUIP_ERR_OK)
        {
            player->SendEquipError(msg, nullptr, nullptr, ITEM_INDUCTION_SAMOPHLANGE);
            owed[player->GetGUID()] = 100;
            return;
        }

        if (!player->AddItem(ITEM_INDUCTION_SAMOPHLANGE, 1))
            owed[player->GetGUID()] = 100;
    }

    void PayOwed()
    {
        for (auto itr = owed.begin(); itr != owed.end();)
        {
            Player* player = ObjectAccessor::GetPlayer(*me, itr->first);
            if (!player || !itr->second || player->GetQuestStatus(QUEST_SMOOTS_SAMOPHLANGE) != QUEST_STATUS_INCOMPLETE
                || player->HasItemCount(ITEM_INDUCTION_SAMOPHLANGE, 1, true))
            {
                itr = owed.erase(itr);
                continue;
            }

            --itr->second;

            ItemPosCountVec dest;
            if (player->IsAlive() && player->CanStoreNewItem(NULL_BAG, NULL_SLOT, dest, ITEM_INDUCTION_SAMOPHLANGE, 1) == EQUIP_ERR_OK
                && player->AddItem(ITEM_INDUCTION_SAMOPHLANGE, 1))
            {
                itr = owed.erase(itr);
                continue;
            }

            ++itr;
        }
    }

    // the samophlange is gone: nobody who threw Smoot down for it leaves without the part
    void SettleTacklers()
    {
        chestGUID = ObjectGuid::Empty;

        for (ObjectGuid const& guid : tacklers)
        {
            Player* player = ObjectAccessor::GetPlayer(*me, guid);
            if (!player)
                continue;

            if (Group* group = player->GetGroup())
                group->ForEachMemberInMap(me->GetMap(), [this](Player* member) { GiveSamophlange(member); });
            else
                GiveSamophlange(player);
        }

        tacklers.clear();
    }
};

// --- S-Da end ---
// --- S-Db: 28849 / 26388 Twilight Skies ---
//
// The flight of the Spear of Durotar from the Southern Rocketway Terminus to the Twilight Highlands (26388), ported
// from MoP's zone_azshara_d2.cpp, and the countdown on the terminus roof.
//
// go_azshara_spear_of_durotar                 the zeppelin 203626 (GameObjectAI): phase 236 for whoever is aboard, the
//                                             crew's lines, the fleet, the attack, the parachutes, the end of the flight
// npc_azshara_rampless_debarkation_device     50368, the parachute a passenger rides down to Admiral Stonefist
// npc_azshara_deck_parachute                  42603: a mounted passenger's click works too
// spell_azshara_parachute_fling               79418 / 94154: the jumper leaves the zeppelin before the device appears
// spell_azshara_transport_phase_aura_aboard   85287: the party area aura reaches only group members who are aboard
//
// Legion differences from MoP's script (each read in this tree):
// - TransportScript has no OnUpdate here (Transport::Update: sScriptMgr->OnTransportUpdate is commented out), and a
//   TransportScript cannot share the gameobject's ScriptName with a GameObjectScript (ScriptRegistryCompositum::
//   SetScriptNameInContext asserts on a name registered twice). The whole flight is the gameobject's AI: UpdateAI runs
//   at the start of every Transport::Update, and the path node is read from the transport's clock and key frames.
// - The path's two teleport frames (node 24, the last on Kalimdor, and node 119 above Dragonmaw Port) are left in the
//   tick they are reached (Transport::Update -> TeleportTransport). What must happen on the old map is done a second
//   before arrival there, by the clock: the gunners go before node 24; everyone aboard is flung and every summon
//   despawned before node 119 (TeleportTransport only RemovePassenger's summoned passengers, it does not unsummon them).
// - A creature's text reaches only players in its phase here (PlayerDistWorker -> InSamePhase), so the lines are plain
//   creature texts: no personal sending as on MoP. Say range is 40 yd (worldserver.conf ListenRange.Say); the deck is
//   35 yd long.
// - A phase aura's removal recalculates from the definitions and the remaining auras (PhaseMgr::
//   UnRegisterPhasingAuraEffect -> Recalculate): MoP's spell_azshara_transport_phase_aura is not needed.
// - Vehicle::AddPassenger seats a unit on its next update (VehicleJoinEvent): a summoned rider cannot be checked right
//   after EnterVehicle. It is kept with the summons either way and goes with them.
// - TARGET_DEST_DB never reaches a spell script's destination hook (Spell::SelectImplicitCasterDestTargets returns
//   first). Parachute Fling therefore has no spell_target_position row. The row-less fall-back (Spell.cpp:1251-1255)
//   summons the device at the spell's explicit target: the clicked deck parachute on a click (cast_flags 1: the clicker
//   casts on the parachute), the jumper himself on a self cast (the automatic fling 94154, a mounted clicker's second
//   79418). MoP's script put it at the jumper by relocating the destination; here a clicker's device appears where the
//   parachute stood, within click range, and the boarding spline slides him the few yards onto it.

#include "CreatureTextMgr.h"
#include "GameObjectAI.h"
#include "MoveSpline.h"
#include "MoveSplineInit.h"
#include "TemporarySummon.h"
#include "Transport.h"
#include "TransportMgr.h"
#include "Vehicle.h"
#include <algorithm>
#include <atomic>
#include <cmath>
#include <list>
#include <mutex>

namespace TwilightSkies
{
    enum Data
    {
        QUEST_TWILIGHT_SKIES            = 26388,
        NPC_TWILIGHT_SKIES_CREDIT       = 42977,
        GO_THE_SPEAR_OF_DUROTAR         = 203626,
        NPC_RAMPLESS_DEBARKATION_DEVICE = 50368,
        PHASE_SPEAR_OF_DUROTAR          = 236,

        // the Spear's crew: creature rows on map 741, loaded as its static passengers
        NPC_CAPTAIN_KRAZZ               = 42195,
        NPC_FERGUS_GEARCHUM             = 42243,
        NPC_KORKRON_AIR_MARINE          = 42300,
        NPC_AIR_DEFENSE_CANNON          = 42314,
        NPC_FORMATION_BUNNY_02          = 42245,    // vehicle 878: The Indomitable, The Impervious
        NPC_FORMATION_BUNNY_03          = 42246,    // vehicle 879: The Skyshredder
        NPC_FORMATION_BUNNY_04          = 42247,    // vehicle 880: Heart of Orgrimmar
        NPC_AIR_SUPPORT_BUNNY           = 42255,    // vehicle 881: the air support squadrons
        NPC_GARROSH_FORMATION_BUNNY     = 42267,    // vehicle 883: Garrosh's Airship
        NPC_DRAKE_RIGGING_BUNNY         = 42576,    // vehicle 905: the drakes that board the Spear
        NPC_DEATHWING_RIDE_VEHICLE      = 51033,    // vehicle 1435: Deathwing
        NPC_EXPLOSION_BUNNY             = 43868,
        NPC_EXPLOSION_BUNNY_LARGE       = 43869,
        NPC_SOUND_BUNNY                 = 51137,

        // summoned for the flight
        NPC_THE_INDOMITABLE             = 42204,    // vehicle 902
        NPC_THE_IMPERVIOUS              = 42205,    // vehicle 889
        NPC_THE_SKYSHREDDER             = 42206,
        NPC_HEART_OF_ORGRIMMAR          = 42207,
        NPC_MAIN_AIR_SUPPORT_FLEET      = 42254,
        NPC_AIR_SUPPORT_FLEET_LEFT      = 42257,
        NPC_AIR_SUPPORT_FLEET_RIGHT     = 42258,
        NPC_GARROSHS_AIRSHIP            = 42268,    // vehicle 884
        NPC_GARROSH_HELLSCREAM          = 42277,
        NPC_ZEPPELIN_EATER              = 42320,
        NPC_ZEPPELIN_EATER_2            = 42519,
        NPC_ZEPPELIN_EATER_3A           = 42561,
        NPC_ZEPPELIN_EATER_3B           = 42566,
        NPC_ZEPPELIN_EATER_3C           = 42567,
        NPC_ZEPPELIN_EATER_3D           = 42568,
        NPC_TWILIGHT_DRAKE_SWARMER      = 42577,
        NPC_DEATHWING                   = 50369,
        NPC_DECK_PARACHUTE              = 42603,
        NPC_KRAZZWORKS_SKY_MARSHALL     = 48535,    // the gunner of each deck cannon (vehicle 1431 seat 0)

        SPELL_TRANSPORT_PHASE_AURA      = 85287,    // party area aura, phase 236, 2 s
        SPELL_LOAD_SCREEN_PHASE_AURA    = 85297,    // phase 236, 70 s
        SPELL_PARACHUTE_FLING           = 79418,
        SPELL_PARACHUTE_FLING_AUTO      = 94154,
        SPELL_EXPLOSION_FIRE_ENORMOUS   = 94174,    // unsourced for this flight (MoP's choice)
        SPELL_PARACHUTE                 = 45472,
        SPELL_FLAK_BARRAGE              = 87985,
        SPELL_LARGE_AIR_FLEET_FX        = 78843,
        SPELL_SMALL_AIR_FLEET_FX_LEFT   = 78844,
        SPELL_SMALL_AIR_FLEET_FX_RIGHT  = 78860,
        SPELL_GARROSH_AIRSHIP_FX        = 78865,
        SPELL_AIR_FLEET_VEERS_OFF       = 78911,
        SPELL_SPINNING_OUT_OF_CONTROL   = 78905,
        SPELL_SOUND_ENGINE_STARTUP      = 94206,
        SPELL_SOUND_ENGINE_LOOP         = 94209,
        SPELL_SOUND_ENGINE_LOOP_ZEP_2   = 94212,
        SPELL_SOUND_ENGINE_LOOP_ZEP_3   = 94213,
        SPELL_SOUND_MAIN_SQUADRON       = 94217,
        SPELL_SOUND_SQUADRON_VEER_AWAY  = 94219,
        SPELL_SOUND_LEFT_SQUADRON       = 94220,
        SPELL_SOUND_RIGHT_SQUADRON      = 94221,
        SPELL_SOUND_ZEP_AMBIENT         = 94225,
        SPELL_SOUND_OUT_OF_CONTROL      = 94268,
        SPELL_SOUND_EXPLOSION           = 94274,
        SPELL_SOUND_OUT_OF_CONTROL_LOOP = 94277,
        SPELL_SOUND_KLAXON_LOOP         = 94278,
        SPELL_SOUND_DRAGON_ATTACK       = 94290,
        SPELL_SOUND_DEATHWING_AGGRO     = 94292,
        SPELL_SOUND_DRAGON_ON_ZEPPELIN  = 94308,
        SPELL_SOUND_DRAGON_BREATH       = 94309,

        // TaxiPathNode 2265 (7.3.5 DB2: nodes 0-25 on Kalimdor, 26-120 on Eastern Kingdoms)
        NODE_FIRST                      = 1,        // first key frame of a round (node 0 is a spline control point)
        NODE_TERMINUS                   = 15,       // map 1, 40 s stop
        NODE_BEFORE_THE_SEA             = 23,
        NODE_LAST_ON_KALIMDOR           = 24,       // teleport frame: the continent change happens on arrival
        NODE_BARADIN_BAY                = 27,       // map 0, 30 s stop, first frame after the continent change
        NODE_THANDOL_SPAN               = 56,       // the Heart of Orgrimmar goes down
        NODE_HIGHLANDS_COAST            = 85,       // the air guard leaves
        NODE_WARCHIEF                   = 99,       // Garrosh's Airship goes down
        NODE_BREAKING_UP                = 101,
        NODE_PARACHUTES                 = 109,      // 817 yd of path before the last node
        NODE_LAST                       = 119,      // above Dragonmaw Port; teleport frame back to Kalimdor

        BARADIN_WAIT                    = 20 * IN_MILLISECONDS,   // for the first passenger to come out of the loading screen
        BAIL_OUT_BEFORE_LAST_NODE       = 7 * IN_MILLISECONDS,    // the automatic fling, counted back from node 119
        BEFORE_TELEPORT                 = 1 * IN_MILLISECONDS,    // what must happen on the old map, before a teleport frame

        SUMMON_LIFETIME                 = 10 * MINUTE * IN_MILLISECONDS    // backstop; the script despawns its summons itself
    };

    // When the Spear next docks at the terminus (getMSTime clock), for the Loudspeaker's countdown. The transport is
    // updated by the map it is on, the Loudspeaker by Kalimdor: an atomic is all they share.
    std::atomic<uint32> SpearDockAt{ 0 };
    std::atomic<bool> SpearDockKnown{ false };

    // The groups of those who left the Spear by parachute on this flight (written by spell_azshara_parachute_fling in
    // the jumper's map thread, read and cleared by the Spear's AI).
    std::mutex JumpedGroupsLock;
    std::vector<ObjectGuid> JumpedGroups;

    // Where the Emergency Rampless Debarkation Device sets its rider down. Retail's device came down on Admiral
    // Stonefist's ship (-3907.5 -6785.8 10.0, phase 229 in both TDBs); world_legion has no ship there and stands
    // Stonefist on the quay at -3814.66 -6632.6 14.8, so the device lands beside him, on the spot UWOW's own stand-in
    // teleported players to (smart_scripts 50367 id 1).
    Position const StonefistLanding = { -3814.11f, -6634.07f, 15.178f, 5.2879f };

    // riding the Debarkation Device (and not, say, the back seat of somebody's mount)
    bool IsOnTheDevice(Unit const* unit)
    {
        Unit const* base = unit->GetVehicleBase();
        return base && base->GetEntry() == NPC_RAMPLESS_DEBARKATION_DEVICE;
    }

    enum StepKind
    {
        STEP_TALK,      // a = entry, b = text group, side
        STEP_CAST,      // a = entry, b = spell, side: the crew member casts it on itself
        STEP_DO         // a = action
    };

    enum StepAction
    {
        DO_LOAD_SCREEN,
        DO_FLEET,
        DO_HEART_TOO_LOW,
        DO_HEART_CRASH,
        DO_AIR_SUPPORT_VEERS_OFF,
        DO_AIR_SUPPORT_GONE,
        DO_DRAGONS_ATTACK,
        DO_CANNONS_FIRE,
        DO_WARCHIEF_BOARDED,
        DO_WARCHIEF_DOWN,
        DO_DEATHWING,
        DO_DEATHWING_MOVES,
        DO_DEATHWING_LEAVES,
        DO_DRAKES_BOARD,
        DO_OUT_OF_CONTROL,
        DO_PARACHUTES
    };

    // side: which of two crew members of one entry, by its place on the deck. 0 = any, 1 = fore (offset x > 0), -1 = aft
    struct Step
    {
        uint32 node;
        uint32 delay;
        StepKind kind;
        uint32 a;
        uint32 b;
        int8 side;
    };

    // The order of the lines is the sniffed order of their text groups and of the players' accounts; which path node
    // each sits on and the seconds between them are MoP's (unchanged). Delays count from the arrival at the node.
    Step const Steps[] =
    {
        // leaving the terminus (the stop is 40 s)
        { NODE_TERMINUS,       40500, STEP_TALK, NPC_CAPTAIN_KRAZZ,        0, 0 },   // Take us out, Mister Gearchum.
        { NODE_TERMINUS,       43500, STEP_TALK, NPC_FERGUS_GEARCHUM,      0, 0 },   // Aye aye, sir.
        { NODE_TERMINUS,       44000, STEP_CAST, NPC_SOUND_BUNNY,          SPELL_SOUND_ENGINE_STARTUP, -1 },
        { NODE_TERMINUS,       45000, STEP_CAST, NPC_SOUND_BUNNY,          SPELL_SOUND_ZEP_AMBIENT, -1 },
        { NODE_TERMINUS,       48500, STEP_TALK, NPC_CAPTAIN_KRAZZ,        1, 0 },   // Chart a course east ...
        { NODE_BEFORE_THE_SEA,     0, STEP_DO,   DO_LOAD_SCREEN,           0, 0 },

        // Baradin Bay: the fleet and the Warchief's speech (30 s stop)
        { NODE_BARADIN_BAY,     6000, STEP_DO,   DO_FLEET,                 0, 0 },
        { NODE_BARADIN_BAY,     9000, STEP_TALK, NPC_CAPTAIN_KRAZZ,        2, 0 },   // Signal the fleet to fall into formation.
        { NODE_BARADIN_BAY,    13000, STEP_TALK, NPC_GARROSH_HELLSCREAM,   0, 0 },
        { NODE_BARADIN_BAY,    18000, STEP_TALK, NPC_GARROSH_HELLSCREAM,   1, 0 },
        { NODE_BARADIN_BAY,    24000, STEP_TALK, NPC_GARROSH_HELLSCREAM,   2, 0 },
        { NODE_BARADIN_BAY,    30000, STEP_TALK, NPC_GARROSH_HELLSCREAM,   3, 0 },
        { NODE_BARADIN_BAY,    31500, STEP_TALK, NPC_CAPTAIN_KRAZZ,        3, 0 },   // Order the fleet into close formation.
        { NODE_BARADIN_BAY,    36000, STEP_TALK, NPC_GARROSH_HELLSCREAM,   4, 0 },
        { NODE_BARADIN_BAY,    42000, STEP_TALK, NPC_GARROSH_HELLSCREAM,   5, 0 },
        { NODE_BARADIN_BAY,    47000, STEP_TALK, NPC_GARROSH_HELLSCREAM,   6, 0 },
        { NODE_BARADIN_BAY,    53000, STEP_TALK, NPC_GARROSH_HELLSCREAM,   7, 0 },   // FOR THE HORDE!

        // the Thandol Span: the Heart of Orgrimmar goes down
        { 49,                      0, STEP_TALK, NPC_KORKRON_AIR_MARINE,   0, 1 },   // Look - dwarves.
        { 52,                      0, STEP_TALK, NPC_FERGUS_GEARCHUM,      1, 0 },   // Approaching the Thandol Span, sir.
        { 56,                      0, STEP_TALK, NPC_CAPTAIN_KRAZZ,        4, 0 },   // Heart of Orgrimmar, you're coming in too low.
        { 56,                   1000, STEP_DO,   DO_HEART_TOO_LOW,         0, 0 },
        { 56,                   3500, STEP_TALK, NPC_CAPTAIN_KRAZZ,        5, 0 },   // Pull up! Pull down! PULL SOMETHING!
        { 56,                   6000, STEP_DO,   DO_HEART_CRASH,           0, 0 },
        { 56,                   8000, STEP_TALK, NPC_FERGUS_GEARCHUM,      2, 0 },   // Oh, the Goblinity!
        // groups 6 and 7 in their sniffed order; no account places either line
        { 56,                  13000, STEP_TALK, NPC_CAPTAIN_KRAZZ,        6, 0 },   // The valley should mask our movements.
        { 73,                      0, STEP_TALK, NPC_CAPTAIN_KRAZZ,        7, 0 },   // I don't want to see any more mistakes!

        // the Highlands coast: the air guard leaves
        { 81,                      0, STEP_TALK, NPC_FERGUS_GEARCHUM,      3, 0 },   // Coming up on the Twilight Highlands, Captain.
        { 85,                      0, STEP_TALK, NPC_FERGUS_GEARCHUM,      4, 0 },   // Alliance naval fleet sighted ...
        { 85,                   4000, STEP_TALK, NPC_GARROSH_HELLSCREAM,   8, 0 },
        { 85,                   8000, STEP_TALK, NPC_GARROSH_HELLSCREAM,   9, 0 },   // Air guard, attack!!
        { 85,                   9500, STEP_DO,   DO_AIR_SUPPORT_VEERS_OFF, 0, 0 },
        { 85,                  12000, STEP_TALK, NPC_CAPTAIN_KRAZZ,        8, 0 },   // What - WHAT!?
        { 85,                  17000, STEP_TALK, NPC_CAPTAIN_KRAZZ,        9, 0 },
        { 85,                  21000, STEP_TALK, NPC_KORKRON_AIR_MARINE,   1, -1 },  // A winner.
        { 85,                  22000, STEP_DO,   DO_AIR_SUPPORT_GONE,      0, 0 },
        { 85,                  23500, STEP_TALK, NPC_CAPTAIN_KRAZZ,        10, 0 },  // Defensive formations!

        // the attack
        { 92,                      0, STEP_TALK, NPC_CAPTAIN_KRAZZ,        11, 0 },  // interlocking fields of fire
        { 92,                   5000, STEP_TALK, NPC_CAPTAIN_KRAZZ,        12, 0 },  // What the WHAT!?
        { 92,                   5500, STEP_CAST, NPC_SOUND_BUNNY,          SPELL_SOUND_DRAGON_ATTACK, -1 },
        { 92,                   6000, STEP_DO,   DO_DRAGONS_ATTACK,        0, 0 },
        { 92,                   8000, STEP_TALK, NPC_KORKRON_AIR_MARINE,   2, 1 },   // It's an attack!
        { 92,                  10500, STEP_TALK, NPC_CAPTAIN_KRAZZ,        13, 0 },  // The guns, man the guns!
        { 92,                  12500, STEP_DO,   DO_CANNONS_FIRE,          0, 0 },
        { 92,                  16500, STEP_DO,   DO_CANNONS_FIRE,          0, 0 },
        { 92,                  20500, STEP_DO,   DO_CANNONS_FIRE,          0, 0 },
        { 92,                  26500, STEP_DO,   DO_CANNONS_FIRE,          0, 0 },
        { 92,                  32500, STEP_DO,   DO_CANNONS_FIRE,          0, 0 },
        { 99,                      0, STEP_TALK, NPC_KORKRON_AIR_MARINE,   3, -1 },  // They're after the Warchief -
        { 99,                    500, STEP_DO,   DO_WARCHIEF_BOARDED,      0, 0 },
        { 99,                   2500, STEP_TALK, NPC_GARROSH_HELLSCREAM,   10, 0 },  // GET!
        { 99,                   3700, STEP_TALK, NPC_GARROSH_HELLSCREAM,   11, 0 },  // OFF!
        { 99,                   4900, STEP_TALK, NPC_GARROSH_HELLSCREAM,   12, 0 },  // MY!
        { 99,                   6100, STEP_TALK, NPC_GARROSH_HELLSCREAM,   13, 0 },  // SHIP!
        { 99,                   6500, STEP_DO,   DO_DEATHWING,             0, 0 },
        { 99,                   8500, STEP_TALK, NPC_KORKRON_AIR_MARINE,   4, 1 },   // The Warchief's zeppelin is in flames!
        { 99,                   9000, STEP_DO,   DO_WARCHIEF_DOWN,         0, 0 },
        { NODE_BREAKING_UP,        0, STEP_DO,   DO_DRAKES_BOARD,          0, 0 },
        { NODE_BREAKING_UP,     1500, STEP_CAST, NPC_SOUND_BUNNY,          SPELL_SOUND_DRAGON_BREATH, -1 },
        { NODE_BREAKING_UP,     2500, STEP_TALK, NPC_FERGUS_GEARCHUM,      5, 0 },   // It's tangled up in the rigging.
        { NODE_BREAKING_UP,     4000, STEP_DO,   DO_DEATHWING_MOVES,       0, 0 },
        { NODE_BREAKING_UP,     6000, STEP_TALK, NPC_CAPTAIN_KRAZZ,        14, 0 },  // One's aboard. Shoot it! Kill it!
        { NODE_BREAKING_UP,    12000, STEP_TALK, NPC_CAPTAIN_KRAZZ,        15, 0 },  // Somebody, DO SOMETHING!
        { NODE_BREAKING_UP,    15000, STEP_DO,   DO_CANNONS_FIRE,          0, 0 },
        { NODE_BREAKING_UP,    18000, STEP_DO,   DO_DEATHWING_MOVES,       0, 0 },

        // the Spear breaks up (still on the leg 101 -> 109, about 35 s long)
        { NODE_BREAKING_UP,    21000, STEP_CAST, NPC_SOUND_BUNNY,          SPELL_SOUND_OUT_OF_CONTROL, -1 },
        { NODE_BREAKING_UP,    22500, STEP_DO,   DO_OUT_OF_CONTROL,        0, 0 },
        { NODE_BREAKING_UP,    24000, STEP_TALK, NPC_CAPTAIN_KRAZZ,        16, 0 },  // Rudder for the shore.
        { NODE_BREAKING_UP,    29500, STEP_TALK, NPC_FERGUS_GEARCHUM,      6, 0 },   // She's breaking up, sir!

        // The bail-out: parachutes along the railings from node 109 on. The automatic fling is not a step: it goes by
        // the transport's own clock, BAIL_OUT_BEFORE_LAST_NODE before the arrival at node 119 (see Pulse).
        { NODE_PARACHUTES,         0, STEP_TALK, NPC_CAPTAIN_KRAZZ,        17, 0 },  // Everyone, to the parachutes!
        { NODE_PARACHUTES,         0, STEP_DO,   DO_PARACHUTES,            0, 0 },
        { NODE_PARACHUTES,      2000, STEP_TALK, NPC_EXPLOSION_BUNNY_LARGE, 0, 0 },  // She's going to blow! Get a parachute and jump!
        { NODE_PARACHUTES,      3000, STEP_DO,   DO_DEATHWING_LEAVES,      0, 0 },
        { NODE_PARACHUTES,      6000, STEP_TALK, NPC_CAPTAIN_KRAZZ,        18, 0 },  // Mayday! ... BAIL!
        { NODE_PARACHUTES,     12000, STEP_TALK, NPC_EXPLOSION_BUNNY_LARGE, 0, 0 }
    };

    // the deck parachutes, as the six passenger rows of map 741 in both TDBs
    Position const ParachuteOffsets[] =
    {
        { -11.8241f, -14.34f,    -17.0428f, 1.23918f },
        { -11.8937f,  -1.48265f, -16.8544f, 4.85202f },
        {   9.70767f, -15.2628f, -17.4463f, 1.5708f  },
        {   9.84694f,  -0.555471f, -17.5018f, 4.66003f },
        {  -5.21494f, -15.6542f, -17.6817f, 1.39626f },
        {  -5.51011f,  -0.325175f, -17.5899f, 4.7822f }
    };
}

// The Spear of Durotar 203626. One transport, one AI object: the flight's state lives here and travels with the
// transport across the continent change (TeleportTransport hands the same gameobject, and its AI, to the other map).
struct go_azshara_spear_of_durotar : public GameObjectAI
{
    explicit go_azshara_spear_of_durotar(GameObject* go) : GameObjectAI(go) { }

    void UpdateAI(uint32 diff) override
    {
        using namespace TwilightSkies;

        Transport* transport = go->ToTransport();
        if (!transport || !transport->IsInWorld())
            return;

        KeyFrameVec const& frames = transport->GetKeyFrames();
        uint32 const period = transport->GetTransportPeriod();
        if (frames.size() < 2 || !period)
            return;

        uint32 const timer = transport->GetTimer() % period;

        // The key frame the Spear last arrived at. Every frame passed since the last update is a node arrival, in order
        // (MoP's TransportScript::OnRelocate).
        size_t current = 0;
        for (size_t i = 0; i < frames.size() && frames[i].ArriveTime <= timer; ++i)
            current = i;

        if (!_frameKnown)
        {
            _frameKnown = true;
            _frame = current;
        }
        while (_frame != current)
        {
            _frame = (_frame + 1) % frames.size();
            OnNode(transport, frames[_frame].Node->NodeIndex);
        }

        // What must be done on the old map before a teleport frame is reached (Transport::Update teleports in the tick
        // of the arrival, before this AI runs again).
        for (KeyFrame const& frame : frames)
        {
            if (!frame.IsTeleportFrame() || timer >= frame.ArriveTime || timer + BEFORE_TELEPORT < frame.ArriveTime)
                continue;

            uint32 const node = frame.Node->NodeIndex;
            if (node == NODE_LAST && !_lastNodeDone)
            {
                _lastNodeDone = true;
                // Whoever was not flung by the clock (a login in these seconds) goes now; then the flight is over.
                BailOut(transport);
                DropVehicleRiders(transport);
                Cleanup(transport);
            }
            else if (node == NODE_LAST_ON_KALIMDOR && !_kalimdorDone)
            {
                _kalimdorDone = true;
                // the gunners boarded on Kalimdor would stay behind in the air when the cannons unload
                DespawnSummons(transport);
                _gunners = false;
            }
        }

        if (_pulse <= diff)
        {
            _pulse = 1000;
            Pulse(transport);
        }
        else
            _pulse -= diff;

        for (size_t i = 0; i < _queue.size();)
        {
            if (_queue[i].delay > diff)
            {
                _queue[i].delay -= diff;
                ++i;
                continue;
            }

            TwilightSkies::Step const* step = _queue[i].step;
            _queue.erase(_queue.begin() + i);
            Run(transport, *step);
        }
    }

private:
    struct Pending
    {
        uint32 delay;
        TwilightSkies::Step const* step;
    };

    typedef std::vector<Player*> Riders;

    void OnNode(Transport* transport, uint32 node)
    {
        using namespace TwilightSkies;

        switch (node)
        {
            case NODE_FIRST:
                Cleanup(transport);
                // a new round: the hooks before the two teleport frames are due again
                _lastNodeDone = false;
                _kalimdorDone = false;
                break;
            case NODE_LAST:
                // reached after the continent change (everything of the end was done before it, by the clock)
                Cleanup(transport);
                return;
            case NODE_BARADIN_BAY:
                // First frame after the continent change: the passengers are in a loading screen. The stop's steps
                // start when the first passenger is back (Pulse).
                _gunners = false;
                _baradinWait = BARADIN_WAIT;
                return;
            default:
                break;
        }

        Queue(node);
    }

    void Queue(uint32 node)
    {
        for (TwilightSkies::Step const& step : TwilightSkies::Steps)
            if (step.node == node)
                _queue.push_back({ step.delay, &step });
    }

    // The players standing on the deck. Not one in a loading screen (the continent change), and not one riding a
    // parachute down (spell_azshara_parachute_fling takes those off the transport; a late movement packet can put one
    // back for a moment, see DropVehicleRiders).
    static void GetRiders(Transport* transport, Riders& riders)
    {
        for (WorldObject* passenger : transport->GetPassengers())
            if (Player* player = passenger->ToPlayer())
                if (player->IsInWorld() && !player->IsBeingTeleported() && player->FindMap() == transport->GetMap() && !TwilightSkies::IsOnTheDevice(player))
                    riders.push_back(player);
    }

    // A player riding the Debarkation Device does not belong to the Spear's passengers: WorldSession::RelocateMover
    // re-adds a player whose movement packet still names the transport, and TeleportTransport would take him along.
    static void DropVehicleRiders(Transport* transport)
    {
        std::vector<Player*> gone;
        for (WorldObject* passenger : transport->GetPassengers())
            if (Player* player = passenger->ToPlayer())
                if (TwilightSkies::IsOnTheDevice(player))
                    gone.push_back(player);

        for (Player* player : gone)
            transport->RemovePassenger(player);
    }

    // The automatic Parachute Fling 94154: the device, and the credit for those who still need it (the spell's
    // condition).
    static void Fling(Player* rider)
    {
        if (rider->IsMounted())
        {
            rider->Dismount();
            rider->RemoveAurasByType(SPELL_AURA_MOUNTED);
        }
        if (rider->GetVehicle())
            rider->ExitVehicle();       // somebody's passenger seat
        rider->CastSpell(rider, TwilightSkies::SPELL_PARACHUTE_FLING_AUTO, true);
    }

    // When one of a group jumps, the rest of the group aboard follows within a second: party bots do not click
    // parachutes, and a friend without the quest came for the quester.
    void FlingFollowers(Transport* transport)
    {
        std::vector<ObjectGuid> groups;
        {
            std::lock_guard<std::mutex> guard(TwilightSkies::JumpedGroupsLock);
            groups = TwilightSkies::JumpedGroups;
        }
        if (groups.empty())
            return;

        Riders riders;
        GetRiders(transport, riders);
        for (Player* rider : riders)
            if (Group const* group = rider->GetGroup())
                if (rider->IsAlive() && std::find(groups.begin(), groups.end(), group->GetGUID()) != groups.end())
                    Fling(rider);
    }

    // Nobody rides through the continent change at node 119: every living passenger is flung, with the quest or
    // without, and a dead one is laid beside Admiral Stonefist, body or ghost (TeleportTransport would raise him and
    // take him to Kalimdor).
    void BailOut(Transport* transport)
    {
        using namespace TwilightSkies;

        Riders riders;
        GetRiders(transport, riders);
        if (riders.empty())
            return;

        if (!_exploded)
        {
            _exploded = true;
            if (Creature* bunny = GetCrew(transport, NPC_EXPLOSION_BUNNY_LARGE))
            {
                bunny->CastSpell(bunny, SPELL_SOUND_EXPLOSION, true);
                bunny->CastSpell(bunny, SPELL_EXPLOSION_FIRE_ENORMOUS, true);
            }
        }

        for (Player* rider : riders)
        {
            if (rider->IsAlive())
                Fling(rider);
            else
            {
                transport->RemovePassenger(rider);
                rider->TeleportTo(rider->GetMapId(), StonefistLanding.GetPositionX(), StonefistLanding.GetPositionY(),
                    StonefistLanding.GetPositionZ(), StonefistLanding.GetOrientation());
            }
        }
    }

    static Creature* GetCrew(Transport* transport, uint32 entry, int8 side = 0)
    {
        for (WorldObject* passenger : transport->_staticPassengers)
            if (Creature* creature = passenger->ToCreature())
                if (creature->GetEntry() == entry && creature->IsAlive() && creature->IsInWorld())
                {
                    float const x = creature->m_movementInfo.transport.Pos.GetPositionX();
                    if (!side || (side > 0) == (x > 0.0f))
                        return creature;
                }

        return nullptr;
    }

    void GetSummons(Transport* transport, uint32 entry, std::vector<Creature*>& out) const
    {
        for (ObjectGuid const& guid : _summons)
            if (Creature* creature = ObjectAccessor::GetCreature(*transport, guid))
                if (creature->GetEntry() == entry && creature->IsAlive())
                    out.push_back(creature);
    }

    Creature* GetSummon(Transport* transport, uint32 entry) const
    {
        std::vector<Creature*> found;
        GetSummons(transport, entry, found);
        return found.empty() ? nullptr : found.front();
    }

    // Puts a summoned rider on a seat of a vehicle that travels with the Spear. The seat is taken on the rider's next
    // update (VehicleJoinEvent); a rider that could not sit goes with the other summons.
    Creature* Board(Unit* vehicle, uint32 entry, int8 seat)
    {
        if (!vehicle || !vehicle->IsVehicle() || !vehicle->GetVehicleKit()->HasEmptySeat(seat))
            return nullptr;

        TempSummon* rider = vehicle->SummonCreature(entry, *vehicle, TEMPSUMMON_TIMED_DESPAWN, uint32(TwilightSkies::SUMMON_LIFETIME));
        if (!rider)
            return nullptr;

        // a summon takes its summoner's phases: the static passengers' 236 (creature.PhaseId); set again for certain
        rider->SetPhaseId({ uint32(TwilightSkies::PHASE_SPEAR_OF_DUROTAR) }, true);
        rider->SetReactState(REACT_PASSIVE);
        rider->EnterVehicle(vehicle, seat, true);
        _summons.push_back(rider->GetGUID());
        return rider;
    }

    // Every second: phase 236 for whoever is aboard, the docking time for the Loudspeaker, and the fleet for passengers
    // who were not there when it formed up (a long loading screen, a login aboard).
    void Pulse(Transport* transport)
    {
        using namespace TwilightSkies;

        PublishDockTime(transport);

        Riders riders;
        GetRiders(transport, riders);

        // Retail's source is Aura Generator Bunny 45749 with 85358, which casts 85287 every second: a party area aura,
        // and a creature's only reaches units grouped with it. Each passenger carries it instead (AddAura: no target
        // selection). It lasts 2 s, so whoever leaves the deck loses the fleet at once.
        for (Player* rider : riders)
            if (rider->IsAlive())
                rider->AddAura(SPELL_TRANSPORT_PHASE_AURA, rider);

        DropVehicleRiders(transport);

        // Baradin Bay: the stop's steps wait for the first passenger out of the loading screen (the stop is 30 s)
        if (_baradinWait)
        {
            if (!riders.empty() || _baradinWait <= 1000)
            {
                _baradinWait = 0;
                Queue(NODE_BARADIN_BAY);
            }
            else
                _baradinWait -= 1000;
        }

        if (riders.empty())
            return;

        // both TDBs: vehicle_template_accessory 42314 -> 48535 seat 0 (world_legion has no accessory row). Boarded here
        // for the same reason as the fleet. Done only once both cannons are in the world (after the continent change the
        // crew reloads after this AI's first updates); a gunner boarded last second has taken his seat by now
        // (VehicleJoinEvent, on his next update).
        if (!_gunners)
        {
            uint8 cannons = 0;
            for (int8 side : { int8(1), int8(-1) })
                if (Creature* cannon = GetCrew(transport, NPC_AIR_DEFENSE_CANNON, side))
                {
                    ++cannons;
                    if (cannon->GetVehicleKit() && !cannon->GetVehicleKit()->GetPassenger(0))
                        Board(cannon, NPC_KRAZZWORKS_SKY_MARSHALL, 0);
                }
            _gunners = cannons == 2;
        }

        uint32 const node = CurrentNode(transport);

        if (!_fleet && !_baradinPending && !_baradinWait && transport->GetMapId() == 0 && node >= NODE_BARADIN_BAY && node < NODE_PARACHUTES)
            SummonFleet(transport, node);

        if (node >= NODE_PARACHUTES && node < NODE_LAST && transport->GetMapId() == 0)
        {
            FlingFollowers(transport);

            // The bail-out, by the transport's clock: the Spear must be empty before it arrives at node 119. Checked
            // every second from then on, so a passenger who was in a loading screen is caught the next time.
            if (uint32 const period = transport->GetTransportPeriod())
                if (transport->GetTimer() % period + BAIL_OUT_BEFORE_LAST_NODE >= LastNodeArrival(transport))
                    BailOut(transport);
        }
    }

    uint32 CurrentNode(Transport* transport) const
    {
        KeyFrameVec const& frames = transport->GetKeyFrames();
        return _frameKnown && _frame < frames.size() ? frames[_frame].Node->NodeIndex : 0;
    }

    static uint32 LastNodeArrival(Transport* transport)
    {
        for (KeyFrame const& frame : transport->GetKeyFrames())
            if (frame.Node->NodeIndex == TwilightSkies::NODE_LAST)
                return frame.ArriveTime;

        return 0;       // not found: bail out at once
    }

    static void PublishDockTime(Transport* transport)
    {
        uint32 const period = transport->GetTransportPeriod();
        if (!period)
            return;

        for (KeyFrame const& frame : transport->GetKeyFrames())
            if (frame.Node->NodeIndex == TwilightSkies::NODE_TERMINUS)
            {
                uint32 const timer = transport->GetTimer() % period;
                TwilightSkies::SpearDockAt.store(getMSTime() + (frame.ArriveTime + period - timer) % period);
                TwilightSkies::SpearDockKnown.store(true);
                return;
            }
    }

    void SummonFleet(Transport* transport, uint32 node)
    {
        using namespace TwilightSkies;

        _fleet = true;

        // Zeppelins. The two TDBs seat The Skyshredder and the Heart of Orgrimmar on formation bunnies 03 and 04 and
        // name the summon spells of The Indomitable and The Impervious (78787 / 78818 "Summon Zep 1 / 2"); bunny 02 is
        // the passenger without a rider, so it carries those two (MoP's choice).
        if (Creature* ship = Board(GetCrew(transport, NPC_FORMATION_BUNNY_03), NPC_THE_SKYSHREDDER, 0))
            ship->AddAura(SPELL_SOUND_ENGINE_LOOP_ZEP_3, ship);
        // (a fleet summoned late, for a passenger who logged in aboard, comes without what has already gone)
        if (node < NODE_THANDOL_SPAN)
            if (Creature* ship = Board(GetCrew(transport, NPC_FORMATION_BUNNY_04), NPC_HEART_OF_ORGRIMMAR, 0))
                ship->AddAura(SPELL_SOUND_ENGINE_LOOP, ship);

        Creature* bunny = GetCrew(transport, NPC_FORMATION_BUNNY_02);
        if (Creature* ship = Board(bunny, NPC_THE_INDOMITABLE, 0))
        {
            ship->AddAura(SPELL_SOUND_ENGINE_LOOP, ship);
            // the dragons wait in the hidden seats (VehicleSeat flag 0x200) 0, 2, 4, 6 of vehicle 902
            Board(ship, NPC_ZEPPELIN_EATER_3A, 0);
            Board(ship, NPC_ZEPPELIN_EATER_3B, 2);
            Board(ship, NPC_ZEPPELIN_EATER_3C, 4);
            Board(ship, NPC_ZEPPELIN_EATER_3D, 6);
        }
        if (Creature* ship = Board(bunny, NPC_THE_IMPERVIOUS, 1))
        {
            ship->AddAura(SPELL_SOUND_ENGINE_LOOP_ZEP_2, ship);
            Board(ship, NPC_ZEPPELIN_EATER, 0);        // hidden seat of vehicle 889
        }

        // The air support (seats as both TDBs); the squadrons' looks are their FX auras
        bunny = node < NODE_HIGHLANDS_COAST ? GetCrew(transport, NPC_AIR_SUPPORT_BUNNY) : nullptr;
        for (int8 seat : { int8(1), int8(6) })
            if (Creature* squadron = Board(bunny, NPC_MAIN_AIR_SUPPORT_FLEET, seat))
            {
                squadron->AddAura(SPELL_LARGE_AIR_FLEET_FX, squadron);
                squadron->AddAura(SPELL_SOUND_MAIN_SQUADRON, squadron);
            }
        for (int8 seat : { int8(2), int8(3) })
            if (Creature* squadron = Board(bunny, NPC_AIR_SUPPORT_FLEET_LEFT, seat))
            {
                squadron->AddAura(SPELL_SMALL_AIR_FLEET_FX_LEFT, squadron);
                squadron->AddAura(SPELL_SOUND_LEFT_SQUADRON, squadron);
            }
        for (int8 seat : { int8(4), int8(5) })
            if (Creature* squadron = Board(bunny, NPC_AIR_SUPPORT_FLEET_RIGHT, seat))
            {
                squadron->AddAura(SPELL_SMALL_AIR_FLEET_FX_RIGHT, squadron);
                squadron->AddAura(SPELL_SOUND_RIGHT_SQUADRON, squadron);
            }

        // Garrosh's Airship with the Warchief and, in its hidden seat, the dragon that will board it. That the Garrosh
        // Formation Bunny carries it is MoP's (no TDB row).
        if (node >= NODE_WARCHIEF)
            return;
        if (Creature* airship = Board(GetCrew(transport, NPC_GARROSH_FORMATION_BUNNY), NPC_GARROSHS_AIRSHIP, 1))
        {
            airship->AddAura(SPELL_GARROSH_AIRSHIP_FX, airship);
            Board(airship, NPC_GARROSH_HELLSCREAM, 0);
            Board(airship, NPC_ZEPPELIN_EATER_2, 1);
        }
    }

    void Despawn(Transport* transport, uint32 entry, uint32 delay = 0)
    {
        std::vector<Creature*> found;
        GetSummons(transport, entry, found);
        for (Creature* creature : found)
            creature->DespawnOrUnsummon(delay);
    }

    void DespawnSummons(Transport* transport)
    {
        for (ObjectGuid const& guid : _summons)
            if (Creature* creature = ObjectAccessor::GetCreature(*transport, guid))
                creature->DespawnOrUnsummon();
        _summons.clear();
    }

    void ChangeSeat(Transport* transport, uint32 entry, int8 seat)
    {
        if (Creature* creature = GetSummon(transport, entry))
            if (creature->GetVehicle())
                creature->ChangeSeat(seat, false);
    }

    void Run(Transport* transport, TwilightSkies::Step const& step)
    {
        using namespace TwilightSkies;

        Riders riders;
        GetRiders(transport, riders);

        switch (step.kind)
        {
            case STEP_TALK:
            {
                Creature* speaker = GetCrew(transport, step.a, step.side);
                if (!speaker)
                    speaker = GetSummon(transport, step.a);
                // a creature's text reaches only players who share its phase (PlayerDistWorker): the passengers in 236
                if (speaker && !riders.empty())
                    sCreatureTextMgr->SendChat(speaker, uint8(step.b));
                return;
            }
            case STEP_CAST:
                if (Creature* caster = GetCrew(transport, step.a, step.side))
                    caster->CastSpell(caster, step.b, true);
                return;
            default:
                break;
        }

        switch (step.a)
        {
            case DO_LOAD_SCREEN:
                // keeps phase 236 through the loading screen of the continent change (no pulse reaches a player there)
                for (Player* rider : riders)
                    rider->AddAura(SPELL_LOAD_SCREEN_PHASE_AURA, rider);
                _baradinPending = true;
                break;
            case DO_FLEET:
                _baradinPending = false;
                if (!riders.empty() && !_fleet)
                    SummonFleet(transport, CurrentNode(transport));
                break;
            case DO_HEART_TOO_LOW:
                ChangeSeat(transport, NPC_HEART_OF_ORGRIMMAR, 2);      // vehicle 880: from seat 0 (z +8.5) to seat 2 (z -4)
                break;
            case DO_HEART_CRASH:
                if (Creature* heart = GetSummon(transport, NPC_HEART_OF_ORGRIMMAR))
                {
                    heart->RemoveAurasDueToSpell(SPELL_SOUND_ENGINE_LOOP);
                    heart->AddAura(SPELL_SPINNING_OUT_OF_CONTROL, heart);
                    heart->CastSpell(heart, SPELL_SOUND_EXPLOSION, true);
                    heart->DespawnOrUnsummon(2500);
                }
                break;
            case DO_AIR_SUPPORT_VEERS_OFF:
            {
                std::vector<Creature*> squadrons;
                GetSummons(transport, NPC_MAIN_AIR_SUPPORT_FLEET, squadrons);
                for (Creature* squadron : squadrons)
                {
                    squadron->RemoveAurasDueToSpell(SPELL_LARGE_AIR_FLEET_FX);
                    squadron->RemoveAurasDueToSpell(SPELL_SOUND_MAIN_SQUADRON);
                    squadron->AddAura(SPELL_AIR_FLEET_VEERS_OFF, squadron);
                    squadron->CastSpell(squadron, SPELL_SOUND_SQUADRON_VEER_AWAY, true);
                }
                squadrons.clear();
                GetSummons(transport, NPC_AIR_SUPPORT_FLEET_LEFT, squadrons);
                GetSummons(transport, NPC_AIR_SUPPORT_FLEET_RIGHT, squadrons);
                for (Creature* squadron : squadrons)
                    squadron->AddAura(SPELL_AIR_FLEET_VEERS_OFF, squadron);
                break;
            }
            case DO_AIR_SUPPORT_GONE:
                Despawn(transport, NPC_MAIN_AIR_SUPPORT_FLEET);
                Despawn(transport, NPC_AIR_SUPPORT_FLEET_LEFT);
                Despawn(transport, NPC_AIR_SUPPORT_FLEET_RIGHT);
                break;
            case DO_DRAGONS_ATTACK:
                // out of the hidden seats onto the open ones beside them
                ChangeSeat(transport, NPC_ZEPPELIN_EATER_3A, 1);
                ChangeSeat(transport, NPC_ZEPPELIN_EATER_3B, 3);
                ChangeSeat(transport, NPC_ZEPPELIN_EATER_3C, 5);
                ChangeSeat(transport, NPC_ZEPPELIN_EATER_3D, 7);
                ChangeSeat(transport, NPC_ZEPPELIN_EATER, 1);
                break;
            case DO_CANNONS_FIRE:
                if (riders.empty())
                    break;
                // Flak Barrage 87985 sends its missile at a channel's destination; the cannons have none, so each gets a
                // point off its own side of the ship. The impact 79266 only hurts the caster's enemies and the cannons
                // (faction 35) have none.
                for (int8 side : { int8(1), int8(-1) })
                    if (Creature* cannon = GetCrew(transport, NPC_AIR_DEFENSE_CANNON, side))
                    {
                        float const angle = cannon->GetOrientation() + frand(-0.5f, 0.5f);
                        float const dist = frand(45.0f, 70.0f);
                        cannon->CastSpell(cannon->GetPositionX() + dist * std::cos(angle), cannon->GetPositionY() + dist * std::sin(angle),
                            cannon->GetPositionZ() + frand(10.0f, 30.0f), SPELL_FLAK_BARRAGE, true);
                    }
                break;
            case DO_WARCHIEF_BOARDED:
                ChangeSeat(transport, NPC_ZEPPELIN_EATER_2, 2);
                break;
            case DO_WARCHIEF_DOWN:
                if (Creature* airship = GetSummon(transport, NPC_GARROSHS_AIRSHIP))
                {
                    airship->AddAura(SPELL_SPINNING_OUT_OF_CONTROL, airship);
                    airship->CastSpell(airship, SPELL_SOUND_EXPLOSION, true);
                }
                Despawn(transport, NPC_GARROSH_HELLSCREAM, 4000);
                Despawn(transport, NPC_ZEPPELIN_EATER_2, 4000);
                Despawn(transport, NPC_GARROSHS_AIRSHIP, 4000);
                break;
            case DO_DEATHWING:
                if (riders.empty())
                    break;
                if (Creature* bunny = GetCrew(transport, NPC_DEATHWING_RIDE_VEHICLE))
                    if (Board(bunny, NPC_DEATHWING, 1))
                        bunny->CastSpell(bunny, SPELL_SOUND_DEATHWING_AGGRO, true);
                break;
            case DO_DEATHWING_MOVES:
                // both TDBs list him on seats 1, 2 and 3 of vehicle 1435: one rider seen on each
                if (Creature* deathwing = GetSummon(transport, NPC_DEATHWING))
                    ChangeSeat(transport, NPC_DEATHWING, deathwing->GetTransSeat() == 1 ? 2 : 3);
                break;
            case DO_DEATHWING_LEAVES:
                Despawn(transport, NPC_DEATHWING);
                break;
            case DO_DRAKES_BOARD:
                if (riders.empty())
                    break;
                if (Creature* bunny = GetCrew(transport, NPC_DRAKE_RIGGING_BUNNY))
                {
                    // seats as both TDBs; they fight whoever comes close
                    for (int8 seat : { int8(1), int8(2) })
                        if (Creature* drake = Board(bunny, NPC_TWILIGHT_DRAKE_SWARMER, seat))
                            drake->SetReactState(REACT_AGGRESSIVE);
                    bunny->CastSpell(bunny, SPELL_SOUND_DRAGON_ON_ZEPPELIN, true);
                }
                break;
            case DO_OUT_OF_CONTROL:
                if (Creature* bunny = GetCrew(transport, NPC_SOUND_BUNNY, -1))
                {
                    bunny->RemoveAurasDueToSpell(SPELL_SOUND_ZEP_AMBIENT);
                    bunny->AddAura(SPELL_SOUND_OUT_OF_CONTROL_LOOP, bunny);
                    bunny->AddAura(SPELL_SOUND_KLAXON_LOOP, bunny);
                }
                if (Creature* bunny = GetCrew(transport, NPC_EXPLOSION_BUNNY))
                    bunny->AddAura(SPELL_SPINNING_OUT_OF_CONTROL, bunny);
                break;
            case DO_PARACHUTES:
                if (riders.empty() || _parachutes)
                    break;
                _parachutes = true;
                for (Position const& offset : ParachuteOffsets)
                    if (TempSummon* parachute = transport->SummonPassenger(NPC_DECK_PARACHUTE, offset, TEMPSUMMON_TIMED_DESPAWN, nullptr, MINUTE * IN_MILLISECONDS))
                    {
                        // Transport::SummonPassenger gives the transport's phases, and the Spear has none
                        parachute->SetPhaseId({ uint32(PHASE_SPEAR_OF_DUROTAR) }, true);
                        _summons.push_back(parachute->GetGUID());
                    }
                break;
            default:
                break;
        }
    }

    void Cleanup(Transport* transport)
    {
        using namespace TwilightSkies;

        DespawnSummons(transport);
        _queue.clear();
        {
            std::lock_guard<std::mutex> guard(JumpedGroupsLock);
            JumpedGroups.clear();
        }

        if (Creature* bunny = GetCrew(transport, NPC_SOUND_BUNNY, -1))
        {
            bunny->RemoveAurasDueToSpell(SPELL_SOUND_ZEP_AMBIENT);
            bunny->RemoveAurasDueToSpell(SPELL_SOUND_OUT_OF_CONTROL_LOOP);
            bunny->RemoveAurasDueToSpell(SPELL_SOUND_KLAXON_LOOP);
        }
        if (Creature* bunny = GetCrew(transport, NPC_EXPLOSION_BUNNY))
            bunny->RemoveAurasDueToSpell(SPELL_SPINNING_OUT_OF_CONTROL);

        _fleet = false;
        _gunners = false;
        _parachutes = false;
        _exploded = false;
        _baradinPending = false;
        _baradinWait = 0;
    }

    std::vector<Pending> _queue;
    std::vector<ObjectGuid> _summons;
    size_t _frame = 0;
    uint32 _pulse = 1000;
    uint32 _baradinWait = 0;           // > 0: Baradin Bay's steps are waiting for the first passenger
    bool _frameKnown = false;
    bool _fleet = false;
    bool _gunners = false;
    bool _parachutes = false;
    bool _exploded = false;
    bool _baradinPending = false;      // between the load screen and the fleet's own step at Baradin Bay
    bool _lastNodeDone = false;        // the hooks before the teleport frames, once per round
    bool _kalimdorDone = false;
};

// Emergency Rampless Debarkation Device 50368: Parachute Fling summons it at its explicit target (the clicked parachute,
// or the jumper on a self cast) and seats the jumper on it
// (SummonProperties 161, a vehicle; Spell::EffectSummonType makes the caster ride it). It has no path in any source: it
// glides from wherever the jump was made down beside Admiral Stonefist, where Twilight Skies is handed in, and lets the
// rider off (MoP's, landing spot adapted to Legion's Stonefist).
struct npc_azshara_rampless_debarkation_device : public ScriptedAI
{
    // its one seat (VehicleSeat 9426, flags 0x4200800F) does not give control, so the rider does not charm it
    npc_azshara_rampless_debarkation_device(Creature* creature) : ScriptedAI(creature) { }

    void Reset() override
    {
        me->SetReactState(REACT_PASSIVE);
        if (!me->isSummon())
            return;     // a world spawn of the entry (guid 152972 in the Twilight Highlands) is not a jump: left alone

        me->SetCanFly(true);
        me->SetDisableGravity(true);
    }

    void PassengerBoarded(Unit* who, int8 /*seat*/, bool apply) override
    {
        using namespace TwilightSkies;

        if (!me->isSummon())
            return;

        Player* player = who->ToPlayer();
        if (!apply)
        {
            // Left early (a dismount in mid-air, death, a logout): the device goes, the jumper keeps a parachute
            if (!_landed && player && player->IsAlive())
                player->CastSpell(player, SPELL_PARACHUTE, true);
            me->DespawnOrUnsummon(1);
            return;
        }

        if (!player || _started)
            return;
        _started = true;
        LeaveTransport(player);
        player->CombatStop(true);       // the drakes in the rigging stay behind

        // The credit is the spell's own second effect (an area around the jumper, players with the quest open); this
        // only makes sure the jumper is not missed by it.
        if (player->GetQuestStatus(QUEST_TWILIGHT_SKIES) == QUEST_STATUS_INCOMPLETE)
            player->KilledMonsterCredit(NPC_TWILIGHT_SKIES_CREDIT);

        Glide();
        _timer = 250;
    }

    void UpdateAI(uint32 diff) override
    {
        if (!_started || _landed)
            return;

        if (_timer > diff)
        {
            _timer -= diff;
            return;
        }
        _timer = 250;

        Vehicle* kit = me->GetVehicleKit();
        Unit* rider = kit ? kit->GetPassenger(0) : nullptr;

        // the whole way down, not only at the landing: the Spear changes continent a few seconds after the jump and
        // takes along every player it counts among its passengers. The device is its rider's minion, and
        // Transport::RemovePassenger moves a player's controlled units beside him (WorldObject::SetTratsport), which
        // ends the glide: it starts again from where the device now is.
        if (rider && LeaveTransport(rider))
        {
            Glide();
            return;
        }

        if (!me->movespline->Finalized())
            return;

        _landed = true;
        if (rider)
            rider->ExitVehicle();       // -> PassengerBoarded(false): despawn
        else
            me->DespawnOrUnsummon(1);
    }

private:
    // A movement packet the client sent before it knew of the jump still names the Spear, and WorldSession::
    // RelocateMover puts a player without a transport back on the one the packet names.
    static bool LeaveTransport(Unit* rider)
    {
        Transport* transport = rider->GetTransport();
        if (!transport)
            return false;

        transport->RemovePassenger(rider);
        return true;
    }

    // One smooth curve, flying and uncompressed (the drop is some 130-240 yd: a packed path cannot hold it). The jump can
    // be made anywhere on the last 800 yd of the Spear's path: two thirds of the way in a shallow glide, then down to a
    // point above the landing from the side the jumper comes from. The speed grows with the distance so that no descent
    // takes longer than about 18 s.
    void Glide()
    {
        Position const& land = TwilightSkies::StonefistLanding;
        float const dx = me->GetPositionX() - land.GetPositionX();
        float const dy = me->GetPositionY() - land.GetPositionY();
        float const dz = std::max(me->GetPositionZ() - land.GetPositionZ(), 0.0f);
        float const flat = std::sqrt(dx * dx + dy * dy);
        float const ux = flat > 1.0f ? dx / flat : 1.0f;
        float const uy = flat > 1.0f ? dy / flat : 0.0f;
        float const close = std::min(flat * 0.5f, 12.0f);

        Movement::MoveSplineInit init(*me);
        if (flat < 8.0f && dz < 8.0f)
        {
            // already above the landing (a glide started again near its end): straight down, no curve of points
            // too close together
            init.MoveTo(land.GetPositionX(), land.GetPositionY(), land.GetPositionZ(), false, true);
            init.SetFly();
            init.SetVelocity(16.0f);
            init.Launch();
            return;
        }
        init.Path().push_back(G3D::Vector3(me->GetPositionX(), me->GetPositionY(), me->GetPositionZ()));
        init.Path().push_back(G3D::Vector3(land.GetPositionX() + dx * 0.33f, land.GetPositionY() + dy * 0.33f, land.GetPositionZ() + dz * 0.6f));
        init.Path().push_back(G3D::Vector3(land.GetPositionX() + ux * close, land.GetPositionY() + uy * close, land.GetPositionZ() + std::min(dz * 0.5f, 30.0f)));
        init.Path().push_back(G3D::Vector3(land.GetPositionX(), land.GetPositionY(), land.GetPositionZ()));
        init.SetFly();
        init.SetUncompressed();
        init.SetSmooth();
        init.SetVelocity(std::min(std::max(std::sqrt(flat * flat + dz * dz) / 16.0f, 16.0f), 50.0f));
        init.Launch();
    }

    uint32 _timer = 0;
    bool _started = false;
    bool _landed = false;
};

// Deck parachute 42603. Its click makes the clicker cast 79418 untriggered, which a mounted player cannot ("You are
// mounted"). Unit::HandleSpellClick calls OnSpellClick after the cast: a mounted clicker who is still not on the device
// is taken off his mount and casts it again, triggered.
struct npc_azshara_deck_parachute : public ScriptedAI
{
    npc_azshara_deck_parachute(Creature* creature) : ScriptedAI(creature) { }

    void OnSpellClick(Unit* clicker) override
    {
        Player* player = clicker->ToPlayer();
        if (!player || !player->IsAlive() || !player->IsMounted() || TwilightSkies::IsOnTheDevice(player))
            return;

        player->Dismount();
        player->RemoveAurasByType(SPELL_AURA_MOUNTED);
        player->CastSpell(player, TwilightSkies::SPELL_PARACHUTE_FLING, true);
    }

    void UpdateAI(uint32 /*diff*/) override { }
};

// 79418 / 94154 Parachute Fling. Map::SummonCreature makes the summon a passenger of its summoner's transport, and
// Vehicle::AddPassenger leaves a boarding unit among its transport's passengers: the device would fly on with the
// Spear, and the Spear would take the jumper back to Kalimdor at its next map change. So the jumper leaves the
// zeppelin before the effects run (BeforeCast runs before Spell::SelectSpellTargets here). The device, which has no
// spell_target_position row, appears at the explicit target (Spell.cpp:1251-1255): the clicked parachute on a click, the
// jumper on a self cast.
class spell_azshara_parachute_fling : public SpellScript
{
    PrepareSpellScript(spell_azshara_parachute_fling);

    void LeaveTransport()
    {
        Unit* caster = GetCaster();
        Transport* transport = caster ? caster->GetTransport() : nullptr;
        if (!transport)
            return;

        transport->RemovePassenger(caster);

        // the jumper's group follows him (the Spear's AI, within a second)
        if (transport->GetEntry() == TwilightSkies::GO_THE_SPEAR_OF_DUROTAR)
            if (Player* player = caster->ToPlayer())
                if (Group const* group = player->GetGroup())
                {
                    std::lock_guard<std::mutex> guard(TwilightSkies::JumpedGroupsLock);
                    if (std::find(TwilightSkies::JumpedGroups.begin(), TwilightSkies::JumpedGroups.end(), group->GetGUID()) == TwilightSkies::JumpedGroups.end())
                        TwilightSkies::JumpedGroups.push_back(group->GetGUID());
                }
    }

    void Register() override
    {
        BeforeCast += SpellCastFn(spell_azshara_parachute_fling::LeaveTransport);
    }
};

// 85287 Transport Phase Aura is a party area aura (100 yd): carried by a passenger it would also give phase 236, and
// with it the fleet, to a group member flying alongside. Only who stands on the Spear keeps it.
class spell_azshara_transport_phase_aura_aboard : public AuraScript
{
    PrepareAuraScript(spell_azshara_transport_phase_aura_aboard);

    bool Aboard(Unit* target)
    {
        Transport const* transport = target->GetTransport();
        return transport && transport->GetEntry() == TwilightSkies::GO_THE_SPEAR_OF_DUROTAR;
    }

    void Register() override
    {
        DoCheckAreaTarget += AuraCheckAreaTargetFn(spell_azshara_transport_phase_aura_aboard::Aboard);
    }
};

// Loudspeaker 47206 on the roof of the Southern Rocketway Terminus: "Zeppelin arrival in six minutes" down to one, and
// between the announcements Hobart Grapplehammer and Assistant Greely show off the Spear of Durotar. The roof's six
// actors stand in phase 236 (phase_definitions 16/50: at the terminus with Twilight Skies under way), and a creature's
// text reaches only players in its phase here, so the lines are plain creature texts.
namespace TwilightSkies
{
    enum PreFlight
    {
        NPC_HOBART_GRAPPLEHAMMER    = 47209,
        NPC_ASSISTANT_GREELY        = 47208,
        NPC_TERMINUS_CANNON         = 47210,

        WHO_LOUDSPEAKER             = 0,
        WHO_HOBART,
        WHO_GREELY,
        WHO_CANNON,

        COUNTDOWN_LENGTH            = 6 * MINUTE * IN_MILLISECONDS,
        COUNTDOWN_LATE              = 4 * IN_MILLISECONDS      // a line older than this is not said any more
    };

    struct PreFlightLine
    {
        uint8 minute;       // 0 = "arrival in six minutes" .. 5 = "in one minute"
        uint8 who;
        uint8 group;        // creature_text group = broadcast_text id - 47302 / 47308 / 47336
        bool together;      // said with the line before it
    };

    // broadcast_text 47302-47356: each speaker's lines in id order, interleaved as the players of 2010 wrote the scene
    // down. The first line of a minute is the Loudspeaker's; the others share the rest of the minute evenly (MoP's).
    PreFlightLine const PreFlightLines[] =
    {
        { 0, WHO_LOUDSPEAKER, 0, false }, { 0, WHO_HOBART, 0, false }, { 0, WHO_HOBART, 1, false }, { 0, WHO_HOBART, 2, false },
        { 0, WHO_GREELY, 0, false }, { 0, WHO_HOBART, 3, false },

        { 1, WHO_LOUDSPEAKER, 1, false }, { 1, WHO_HOBART, 4, false }, { 1, WHO_GREELY, 1, false }, { 1, WHO_HOBART, 5, false },
        { 1, WHO_HOBART, 6, false }, { 1, WHO_GREELY, 2, false }, { 1, WHO_HOBART, 7, false }, { 1, WHO_HOBART, 8, false },
        { 1, WHO_GREELY, 3, false },

        { 2, WHO_LOUDSPEAKER, 2, false }, { 2, WHO_GREELY, 4, false }, { 2, WHO_HOBART, 9, false }, { 2, WHO_GREELY, 5, false },
        { 2, WHO_HOBART, 10, false }, { 2, WHO_GREELY, 6, false }, { 2, WHO_HOBART, 11, false }, { 2, WHO_GREELY, 7, false },

        { 3, WHO_LOUDSPEAKER, 3, false }, { 3, WHO_HOBART, 12, false }, { 3, WHO_HOBART, 13, false }, { 3, WHO_GREELY, 8, false },
        { 3, WHO_HOBART, 14, false }, { 3, WHO_GREELY, 9, false }, { 3, WHO_HOBART, 15, false }, { 3, WHO_GREELY, 10, false },

        { 4, WHO_LOUDSPEAKER, 4, false }, { 4, WHO_HOBART, 16, false }, { 4, WHO_HOBART, 17, false }, { 4, WHO_GREELY, 11, false },
        { 4, WHO_HOBART, 18, false }, { 4, WHO_GREELY, 12, false }, { 4, WHO_HOBART, 19, false }, { 4, WHO_GREELY, 13, false },
        { 4, WHO_CANNON, 0, false }, { 4, WHO_CANNON, 0, true }, { 4, WHO_CANNON, 0, true }, { 4, WHO_HOBART, 20, false }, { 4, WHO_GREELY, 14, false }, { 4, WHO_GREELY, 15, false },
        { 4, WHO_GREELY, 16, false },

        { 5, WHO_LOUDSPEAKER, 5, false }, { 5, WHO_HOBART, 21, false }, { 5, WHO_HOBART, 22, false }, { 5, WHO_GREELY, 17, false },
        { 5, WHO_HOBART, 23, false }, { 5, WHO_HOBART, 24, false }, { 5, WHO_GREELY, 18, false }, { 5, WHO_HOBART, 25, false },
        { 5, WHO_HOBART, 26, false }, { 5, WHO_GREELY, 19, false }, { 5, WHO_HOBART, 27, false }, { 5, WHO_GREELY, 20, true }
    };

    uint32 const PreFlightLineCount = sizeof(PreFlightLines) / sizeof(PreFlightLines[0]);
}

struct npc_azshara_spear_loudspeaker : public ScriptedAI
{
    npc_azshara_spear_loudspeaker(Creature* creature) : ScriptedAI(creature)
    {
        using namespace TwilightSkies;

        // when each line is said, in ms from "arrival in six minutes"
        uint32 perMinute[6] = { };
        for (PreFlightLine const& line : PreFlightLines)
            if (line.who != WHO_LOUDSPEAKER && !line.together)
                ++perMinute[line.minute];

        uint32 slot = 0;
        for (uint32 i = 0; i < PreFlightLineCount; ++i)
        {
            PreFlightLine const& line = PreFlightLines[i];
            uint32 const start = line.minute * MINUTE * IN_MILLISECONDS;
            if (line.who == WHO_LOUDSPEAKER)
            {
                slot = 0;
                _at[i] = start;
            }
            else if (line.together)
                _at[i] = _at[i - 1] + 1500;
            else
                _at[i] = start + 6000 + slot++ * (51000 / perMinute[line.minute]);
        }
    }

    void Reset() override
    {
        me->SetReactState(REACT_PASSIVE);
    }

    void UpdateAI(uint32 diff) override
    {
        using namespace TwilightSkies;

        if (_timer > diff)
        {
            _timer -= diff;
            return;
        }
        _timer = 1000;

        if (!SpearDockKnown.load())
            return;

        // The Spear's AI publishes its next arrival every second. A wrapped difference is "far away".
        uint32 const toDock = SpearDockAt.load() - getMSTime();
        if (toDock > uint32(COUNTDOWN_LENGTH))
        {
            _next = 0;      // docked, or more than six minutes out
            return;
        }

        uint32 const elapsed = COUNTDOWN_LENGTH - toDock;
        for (; _next < PreFlightLineCount && _at[_next] <= elapsed; ++_next)
            if (elapsed - _at[_next] <= uint32(COUNTDOWN_LATE))
                Say(PreFlightLines[_next]);
    }

private:
    void Say(TwilightSkies::PreFlightLine const& line)
    {
        using namespace TwilightSkies;

        Creature* speaker = me;
        switch (line.who)
        {
            case WHO_HOBART: speaker = me->FindNearestCreature(NPC_HOBART_GRAPPLEHAMMER, 40.0f); break;
            case WHO_GREELY: speaker = me->FindNearestCreature(NPC_ASSISTANT_GREELY, 40.0f); break;
            case WHO_CANNON: speaker = me->FindNearestCreature(NPC_TERMINUS_CANNON, 40.0f); break;
            default: break;
        }
        if (!speaker)
            return;

        if (line.who == WHO_CANNON)
        {
            // "Observe!": Flak Barrage over the sea, at a point of its own (see the Spear's cannons)
            float const angle = speaker->GetOrientation() + frand(-0.3f, 0.3f);
            speaker->CastSpell(speaker->GetPositionX() + 55.0f * std::cos(angle), speaker->GetPositionY() + 55.0f * std::sin(angle),
                speaker->GetPositionZ() + 30.0f, SPELL_FLAK_BARRAGE, true);
            return;
        }

        sCreatureTextMgr->SendChat(speaker, line.group);
    }

    uint32 _at[sizeof(TwilightSkies::PreFlightLines) / sizeof(TwilightSkies::PreFlightLines[0])] = { };
    uint32 _timer = 1000;
    uint32 _next = 0;
};

// --- S-Db end ---



void AddSC_azshara()
{
    // --- S-A1e: 14129-14155 ---
    new GenericCreatureScript<AzsharaRearGate::npc_azshara_runaway_shredder>("npc_azshara_runaway_shredder");
    new GenericCreatureScript<AzsharaRearGate::npc_azshara_reprogrammed_shredder>("npc_azshara_reprogrammed_shredder");
    new GenericSpellScriptLoader<AzsharaRearGate::spell_azshara_reprogramming>("spell_azshara_reprogramming");
    new GenericSpellScriptLoader<AzsharaRearGate::spell_azshara_gather_lumber>("spell_azshara_gather_lumber");
    new GenericCreatureScript<AzsharaRearGate::npc_azshara_talrendis_raider>("npc_azshara_talrendis_raider");
    new GenericCreatureScript<AzsharaRearGate::npc_azshara_agtor_bloodfist_gate>("npc_azshara_agtor_bloodfist_gate");
    new GenericCreatureScript<AzsharaRearGate::npc_azshara_talrendis_ancient>("npc_azshara_talrendis_ancient");
    new GenericSpellScriptLoader<AzsharaRearGate::spell_azshara_victory_aura>("spell_azshara_victory_aura");
    // --- end S-A1e ---
    // --- S-A2: 14165 Stone Cold, 14194 Refleshification, 14130 Friends Come In All Colors ---
    RegisterSpellScript(spell_azshara_lugging_pickup);
    RegisterAuraScript(spell_azshara_lugging_a_goblin);
    RegisterSpellScript(spell_azshara_lugging_shapeshift_check);
    RegisterSpellScript(spell_azshara_refleshification);
    new player_azshara_stone_cold();
    new player_azshara_kalec_crossing();
    // --- end S-A2 ---
    // --- S-A3e: 14202 Survey the Lakeshore, 14215 Memories of the Dead, 14258 Mortar the Point, 14261 Ice Cold ---
    RegisterAuraScript(spell_azshara_escorting_a_surveyor);
    RegisterSpellScript(spell_azshara_survey_complete);
    RegisterCreatureAI(npc_azshara_kalytha_vision_fighter);
    RegisterCreatureAI(npc_azshara_mortar_barrage);
    RegisterAuraScript(spell_azshara_cryomatic_frozen);
    RegisterAuraScript(spell_azshara_cryomatic_freeze_lens);
    RegisterSpellScript(spell_azshara_cryomatic_frost_explosion);
    // --- S-A4: 14226 Trouble Under Foot ---
    RegisterCreatureAI(npc_azshara_arcane_assistant);
    RegisterSpellScript(spell_azshara_forcecast_arcane_assistant);
    // --- end S-A4 ---
    // --- S-B1: 14295 Sisters of the Sea, 14323 Absorbent, 14324 Full of Hot Water, 14345 Wash Out ---
    RegisterCreatureAI(npc_azshara_sea_sister);
    RegisterCreatureAI(npc_azshara_vile_splash);
    RegisterCreatureAI(npc_azshara_scalding_water_lord);
    RegisterCreatureAI(npc_azshara_gurgll);
    // --- end S-B1 ---
    // --- S-B2a: Xylem's trials - portals, 14296 Watch Your Step, 14300 The Trial of Fire ---
    XylemTrials::AddScriptsB2a();
    // --- end S-B2a ---
    // --- S-B2b: Xylem's trials - 24478 The Trial of Frost, 24479 The Trial of Shadow ---
    XylemTrials::AddScriptsB2bFrost();
    XylemTrials::AddScriptsB2bShadow();
    // --- end S-B2b ---
    // --- S-B3: 14299 Xylem's Asylum, 14389-14391 the spirit world ---
    AzuregosRefuge::AddScriptsB3();
    // --- end S-B3 ---
    // --- S-B4e: 14423 Dozercism, 24436 Halo Drops, 14308 / 14310 Fireliminator ---
    RegisterSpellScript(spell_azshara_airdrop_a_priest);
    RegisterCreatureAI(npc_azshara_airborne_goblin_priest);
    RegisterCreatureAI(npc_azshara_airborne_priest);
    RegisterSpellScript(spell_azshara_summon_airborne_priest);
    RegisterSpellScript(spell_azshara_fireliminator);
    // --- S-B5: Nine's Plan (14408), Raptor Raptor Rocket (14422) ---
    RegisterGameObjectAI(go_azshara_secret_lab_archives);
    RegisterGameObjectAI(go_azshara_specimen_cage);
    RegisterCreatureAI(npc_azshara_experimental_raptor);
    RegisterCreatureAI(npc_azshara_nines_baby_raptor);
    RegisterCreatureAI(npc_azshara_velocistar);
    RegisterCreatureAI(npc_azshara_subject_nine);
    RegisterSpellScript(spell_azshara_babysitting_raptors);
    RegisterSpellScript(spell_azshara_cue_from_player_to_raptors);
    RegisterSpellScript(spell_azshara_cancel_player_vehicle_aura);
    // --- end S-B5 ---
    // --- S-B6: 14388 Azsharite Experiment Number Two ---
    RegisterAuraScript(spell_azshara_shrunkified);
    // --- S-C1e: 14487 Still Beating Heart, 24449 Shore Leave ---
    RegisterAuraScript(spell_azshara_heart_of_arkkoroc);
    RegisterCreatureAI(npc_azshara_heart_of_arkkoroc);
    new player_azshara_heart_carry();
    // --- S-C2: 14480 Extermination, 14484 Head of the Snake, 14485 Ticker Required, 14486 Handling the Goods (Gob Squad) ---
    {
        using namespace AzsharaGobSquad;
        RegisterCreatureAI(npc_azshara_gob_squad_member);
        RegisterAuraScript(spell_azshara_gob_squad_heartbeat);
        RegisterSpellScript(spell_azshara_gob_squad_flare);
        new player_azshara_gob_squad();
    }
    // --- end S-C2 ---
    // --- S-C3e: 14464 Lightning Strike Assassination, 24467 Fade to Black ---
    new GenericCreatureScript<azshara_c3e::npc_azshara_slinky_sharpshiv>("npc_azshara_slinky_sharpshiv");
    new GenericCreatureScript<azshara_c3e::npc_azshara_tower_seat>("npc_azshara_tower_seat");
    new azshara_c3e::player_azshara_tower_login();
    new GenericCreatureScript<azshara_c3e::npc_azshara_twilight_lord_katrana>("npc_azshara_twilight_lord_katrana");
    new GenericCreatureScript<azshara_c3e::npc_azshara_malicion>("npc_azshara_malicion");
    // --- end S-C3e ---
    // --- S-Da: 26374 Ready the Ground Troops, 26337 Beating the Market, 26361 Smoot's Samophlange ---
    RegisterCreatureAI(npc_azshara_awol_grunt);
    RegisterSpellScript(spell_azshara_chewing_out);
    RegisterCreatureAI(npc_azshara_bilgewater_foreman);
    RegisterCreatureAI(npc_azshara_smoot);
    // --- S-Db: 28849 / 26388 Twilight Skies ---
    RegisterGameObjectAI(go_azshara_spear_of_durotar);
    RegisterCreatureAI(npc_azshara_rampless_debarkation_device);
    RegisterCreatureAI(npc_azshara_deck_parachute);
    RegisterSpellScript(spell_azshara_parachute_fling);
    RegisterAuraScript(spell_azshara_transport_phase_aura_aboard);
    RegisterCreatureAI(npc_azshara_spear_loudspeaker);
}
