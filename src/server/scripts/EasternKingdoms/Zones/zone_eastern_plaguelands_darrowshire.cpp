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

// Eastern Plaguelands: Darrowshire (Pamela's Doll, the Battle of Darrowshire) and Omasum Blighthoof's Death Grip (Guardians of
// Stratholme, ported with the Darrowshire rows of the MoP pass).

#include "ScriptMgr.h"
#include "ScriptedCreature.h"
#include "GameObjectAI.h"
#include "SpellScript.h"
#include "SpellAuras.h"
#include "Player.h"
#include "TemporarySummon.h"
#include "CreatureTextMgr.h"
#include "Chat.h"
#include "Timer.h"

/*######
## Pamela's Doll (27384): one Ghost of the Past per doll part
######*/

namespace EplDarrowshireDoll
{
    enum
    {
        NPC_GHOST_OF_THE_PAST   = 10940,
    };

    // A living ghost this close to the trap is the part's own (3D: two parts lie 4.9 yd apart on two floors of one house, 38211
    // upstairs and 38212 downstairs, and each keeps its own ghost)
    float const GhostCapRange   = 4.5f;
    // A living ghost already fighting the player the trap fired for may have followed him off the part
    float const GhostChaseRange = 40.0f;
    // 17132's range: the farthest a looter can stand from the trap the part's link fires
    float const GhostLooterRange = 5.0f;
}

// 17132 - Pamela's Doll Trap (SUMMON 10940, SummonProperties 64, at the caster, 5 min)
// Its caster is the 100 ms World Trigger GameObject::CastSpell puts on the trap 176117, with the player as target and original caster.
// The trap fires on approach (Data2 4: about 2.7 yd, then it despawns for its 300 s respawn) and through the doll part's linked trap
// on every opening of the part's loot window (GameObject::TriggeringLinkedGameObject applies neither the trap's cooldown nor its
// despawn), so a player who opens a part twice would get two ghosts. Sourced: one ghost per part (OLD comment 2004-12-20 reply [+41],
// OLD 2010-01-06). As MoP ed9afe25.
class spell_darrowshire_pamelas_doll_trap : public SpellScript
{
    PrepareSpellScript(spell_darrowshire_pamelas_doll_trap);

    void HandleSummon(SpellEffIndex effIndex)
    {
        using namespace EplDarrowshireDoll;

        Unit* caster = GetCaster();
        if (!caster)
            return;

        if (caster->FindNearestCreature(NPC_GHOST_OF_THE_PAST, GhostCapRange, true))
        {
            PreventHitDefaultEffect(effIndex);
            return;
        }

        // 17132 needs only a destination, so Legion drops the player from the spell's targets (GetExplTargetUnit is null); he is the
        // spell's original caster (GameObject::CastSpell passes the target's guid), else the nearest player within the link's 5 yd
        Unit* player = GetOriginalCaster();
        if (!player || !player->IsPlayer() || player == caster)
            player = caster->ToCreature() ? caster->ToCreature()->SelectNearestPlayer(GhostLooterRange) : nullptr;
        if (player)
        {
            std::list<Creature*> ghosts;
            caster->GetCreatureListWithEntryInGrid(ghosts, NPC_GHOST_OF_THE_PAST, GhostChaseRange);
            for (Creature* ghost : ghosts)
                if (ghost->IsAlive() && ghost->getVictim() == player)
                {
                    PreventHitDefaultEffect(effIndex);
                    return;
                }
        }
    }

    void Register() override
    {
        OnEffectHit += SpellEffectFn(spell_darrowshire_pamelas_doll_trap::HandleSummon, EFFECT_0, SPELL_EFFECT_SUMMON);
    }
};

/*######
## Guardians of Stratholme (27525): Omasum Blighthoof's Death Grip
######*/

namespace EplLieutenants
{
    enum
    {
        NPC_OMASUM_BLIGHTHOOF   = 45867,
        SPELL_DEATH_GRIP_JUMP   = 168563,   // JUMP_DEST to TARGET_DEST_DEST, speed 150 (Legion's Ashran death knights pull with it)
    };

    // A target this close is already at the caster's feet
    float const DeathGripMinDistance = 5.0f;
}

// 79894 - Death Grip (Omasum Blighthoof 45867, from his creature_template_spell list through the generic AI)
// Its only effect is a dummy on the target. As a player death knight's grip, the target is pulled to the caster: here it jumps to
// a spot 2 yd in front of Omasum. Only for Omasum: Legion's Ashran captains also cast 79894 and pull in their own AI
// (SpellHitTarget -> 168563), so their targets must not be pulled twice; any other caster keeps the plain dummy. Not for a target
// already in melee range, on a vehicle or a taxi, or deflecting all spells. As MoP fb7d32e6, with 7.3.5's 168563 (49575 targets
// a unit in 7.3.5: TARGET_DEST_TARGET_FRONT).
class spell_epl_lieutenant_death_grip : public SpellScript
{
    PrepareSpellScript(spell_epl_lieutenant_death_grip);

    void HandleDummy(SpellEffIndex /*effIndex*/)
    {
        using namespace EplLieutenants;

        Unit* caster = GetCaster();
        Unit* target = GetHitUnit();
        if (!caster || !target || caster->GetEntry() != NPC_OMASUM_BLIGHTHOOF || target == caster || target->GetVehicle()
            || target->isInFlight() || caster->IsWithinMeleeRange(target) || caster->GetExactDist2d(target) < DeathGripMinDistance
            || target->GetTotalAuraModifier(SPELL_AURA_DEFLECT_SPELLS) >= 100)
            return;

        Position const dest = caster->GetNearPosition(2.0f, 0.0f);
        target->CastSpell(dest, SPELL_DEATH_GRIP_JUMP, true);
    }

    void Register() override
    {
        OnEffectHitTarget += SpellEffectFn(spell_epl_lieutenant_death_grip::HandleDummy, EFFECT_0, SPELL_EFFECT_DUMMY);
    }
};

/*######
## The Battle of Darrowshire (27390)
######*/

// What the player sees, and where it comes from (MoP research dossiers\darrowshire.md "Event brief (second pass)", translated from
// MoP f905230d; "classic" = the pre-4.0 script, used for positions and order only):
//  0. The Relic Bundle (item 15209 -> 18987, needs the town square focus 177528 within 20 yd) puts down a Relic Bundle 177526 for 60 s.
//     Its first update starts the battle unless one already runs within 100 yd (sourced: a second bundle does nothing while a battle
//     runs, comments 2010-11-24 reply, 2011-05-14 [+9]; the hotfix of 2010-11-30 lets the bundle start it again after a failure). The
//     battle lives on an invisible World Trigger at the well (ours: the bundle only lasts 60 s).
//  1. A Darrowshire Defender appears at the well: raid emote 45680 "Help Joseph Carlin's troops defend Darrowshire!", yell 7358 (wiki;
//     2010-12-12 [+8]) and runs to the first defender point (classic).
//  2. Waves to the end: Marauding Corpses / Skeletons come from the north-east attacker points and march on the defender points,
//     Defenders appear at the defender points (OLD npc pages; comments 2010-11-24, 2011-06-21 [+135]). Event mobs attack anyone,
//     players without the quest too (OLD npc 10954; 2012-11-23 [+2]).
//  3. Davil Lightfire comes from the well and runs up the road (2011-06-21 [+135]): yell 7343, raid emote 45681 (wiki). Silver Hand
//     Disciples join (OLD npc page); Servants of Horgus come just before Horgus.
//  4. Horgus the Ravager appears beside Davil and attacks him: yell 7344, raid emote 45682; Davil answers 7346 (wiki; 2010-11-30 [+25];
//     2011-01-19). FAIL: Davil dies while Horgus lives -> raid emote 7366 "Davil Lightfire is defeated! Darrowshire is lost!".
//  5. Horgus dies: a Defender yells 7368; Davil says 7227, emote 7367 and dies shortly after (OLD npc 10944; 2011-01-19 [+7]); then
//     Captain Redpath comes from the well: yell 7355, raid emote 45683 (OLD npc 10937; wiki). Redpath Militia, Bloodletters (elite)
//     and Darrowshire Betrayers join (OLD npc pages; 2011-12-29 reply). FAIL: Redpath killed by the Scourge before Marduk -> a Defender
//     yells 7369 "Captain Redpath is slain!".
//  6. Marduk the Black rides up (mount 10718 from the template addon), says 7471 and casts Corrupt Redpath 18666; Redpath is dazed and
//     dies on the spot; Marduk leaves (wiki; 2011-12-04, 2011-05-20 [+8], 2012-07-13).
//  7. Redpath the Corrupted stands up at Captain Redpath's corpse: raid emote 45684, yell 7356 (wiki; 2011-06-21, 2011-01-08).
//  8. His death ends it at once: a Defender yells 7407, raid emote 45685 "Speak with Joseph Redpath in the center of Darrowshire.", every
//     event creature goes, also those fighting players (2011-12-04, 2011-12-29 reply).
//  9. Joseph Redpath's spirit at the well and Davil Crokford at his point (wiki). Anyone with 27390 not complete who talks to Joseph
//     gets "Accept Redpath's Forgiveness", also from a Joseph someone else earned (2010-12-19 [+9] and replies to 5.3). A player who
//     has turned 27390 in and talks to him starts the reunion with Pamela (2010-12-18 [+12] and replies); else he goes by himself after
//     some minutes (reply "after 5+ minutes"; 2013-06-07 [+12]).
// Legion: the raid emotes are sent to the whole area (TEXT_RANGE_AREA; creature_text has no TextRange column); every actor is a summon
// of the controller without SummonProperties, so it keeps its template faction and AI (SmartAI rows of 2026_11_21_65) and measures its
// leash from its home (Creature::canCreatureAttack): every walk-in sets the home where the actor is to fight. Balance (dossier D
// section 3): the heroes' dmg_multiplier 7.5 (TDB) lets Davil kill Horgus alone in about 45 s with half his health left.
// Ours (test sheet): every timing below; the wave sizes and caps; the despawn 3 s after the end; the reset after 2 minutes with no
// player within 260 yd and at 20 minutes, with a system line to players around; Joseph's fallback at 5 minutes; Davil Crokford for
// 2 minutes; Pamela back at her spot 12 s after the reunion; Captain Redpath's corpse taken away as the Corrupted stands up; the daze
// aura; the Corrupted marching on the defender line when nobody fights him (so the Defenders end it for an idle player).

namespace EplDarrowshireBattle
{
    enum
    {
        QUEST_BATTLE_OF_DARROWSHIRE     = 27390,

        NPC_JOSEPH_REDPATH              = 10936,
        NPC_CAPTAIN_REDPATH             = 10937,
        NPC_REDPATH_THE_CORRUPTED       = 10938,
        NPC_MARDUK_THE_BLACK            = 10939,
        NPC_DAVIL_LIGHTFIRE             = 10944,
        NPC_DAVIL_CROKFORD              = 10945,
        NPC_HORGUS_THE_RAVAGER          = 10946,
        NPC_DARROWSHIRE_BETRAYER        = 10947,
        NPC_DARROWSHIRE_DEFENDER        = 10948,
        NPC_SILVER_HAND_DISCIPLE        = 10949,
        NPC_REDPATH_MILITIA             = 10950,
        NPC_MARAUDING_CORPSE            = 10951,
        NPC_MARAUDING_SKELETON          = 10952,
        NPC_SERVANT_OF_HORGUS           = 10953,
        NPC_BLOODLETTER                 = 10954,
        NPC_PAMELA_REDPATH              = 10926,

        SPELL_CORRUPT_REDPATH           = 18666,
        SPELL_DAZED_STUN                = 9179,     // "Stun", self, aura 12: the stunned animation (ours)

        // creature_text groups (2026_11_21_65)
        SAY_DEFENDER_TO_ARMS            = 0,        // 7358
        SAY_DEFENDER_HORGUS_SLAIN       = 1,        // 7368
        SAY_DEFENDER_REDPATH_SLAIN      = 2,        // 7369
        SAY_DEFENDER_VICTORY            = 3,        // 7407
        EMOTE_DEFENDER_SPEAK_WITH_JOSEPH= 4,        // 45685, raid emote
        EMOTE_DEFENDER_HELP             = 5,        // 45680, raid emote
        SAY_DAVIL_NO_HOPE_LOST          = 0,        // 7343
        SAY_DAVIL_CHALLENGE             = 1,        // 7346
        SAY_DAVIL_WOUNDS                = 2,        // 7227
        EMOTE_DAVIL_SUCCUMBED           = 3,        // 7367, monster emote
        EMOTE_DAVIL_PROTECT             = 4,        // 45681, raid emote
        EMOTE_DAVIL_DEFEATED            = 5,        // 7366, raid emote
        SAY_HORGUS_APPEARS              = 0,        // 7344
        EMOTE_HORGUS_APPEARED           = 1,        // 45682, raid emote
        SAY_HORGUS_TIME_OF_DEATH        = 2,        // 7345
        SAY_REDPATH_RALLY               = 0,        // 7355
        EMOTE_REDPATH_APPEARED          = 1,        // 45683, raid emote
        SAY_MARDUK_LIFE_ENDS            = 0,        // 7471
        SAY_CORRUPTED_DOOMED            = 0,        // 7356
        EMOTE_CORRUPTED                 = 1,        // 45684, raid emote
        SAY_MILITIA_RANDOM              = 0,        // 7347-7354
        SAY_JOSEPH_PAMELA               = 0,        // 7397
        SAY_JOSEPH_HOME                 = 1,        // 7403
        SAY_JOSEPH_LAUGH                = 2,        // 7398
        SAY_PAMELA_DADDY                = 10,       // 7399
        SAY_PAMELA_BACK                 = 11,       // 7400
        SAY_PAMELA_PLAY                 = 12,       // 7401
        SAY_PAMELA_MISSED               = 13,       // 7402

        DATA_DARROWSHIRE_BATTLE_RUNNING = 1,
        DATA_JOSEPH_REUNION             = 2,

        POINT_ADVANCE                   = 1,
    };

    enum Events
    {
        EVENT_START = 1,
        EVENT_WAVE_ATTACKERS,
        EVENT_WAVE_DEFENDERS,
        EVENT_DAVIL,
        EVENT_WAVE_SERVANTS,
        EVENT_WAVE_DISCIPLES,
        EVENT_HORGUS,
        EVENT_DAVIL_CHALLENGE,
        EVENT_HORGUS_TIME_OF_DEATH,
        EVENT_DAVIL_WOUNDS,
        EVENT_DAVIL_DIES,
        EVENT_REDPATH,
        EVENT_WAVE_MILITIA,
        EVENT_WAVE_BLOODLETTERS,
        EVENT_WAVE_BETRAYERS,
        EVENT_MARDUK,
        EVENT_MARDUK_CAST,
        EVENT_REDPATH_DAZED,
        EVENT_REDPATH_DIES,
        EVENT_REMOVE_REDPATH_CORPSE,
        EVENT_PATROL,
        EVENT_JOSEPH,
        EVENT_CONTROLLER_GONE,
    };

    enum Stage
    {
        STAGE_DEFENCE,          // start until Davil
        STAGE_DAVIL,            // Davil up, Horgus not yet
        STAGE_HORGUS,           // Horgus up
        STAGE_HORGUS_DEAD,      // Horgus dead, Davil dying, Redpath not yet
        STAGE_REDPATH,          // Captain Redpath up, Marduk not yet
        STAGE_MARDUK,           // Marduk came: Redpath's death is the corruption
        STAGE_CORRUPTED,        // Redpath the Corrupted up
        STAGE_OVER,             // won, failed or reset
    };

    // Classic positions (terrain re-read on the 5.4.8 maps by the MoP dossier; the town square focus 177528, Pamela and the doll parts
    // stand on the same spots in both cores)
    Position const AttackerPoints[3] =
    {
        { 1500.04f, -3662.67f, 82.83f, 3.708f },
        { 1506.17f, -3686.72f, 82.88f, 5.759f },
        { 1512.81f, -3724.64f, 87.12f, 1.642f },
    };
    Position const BloodletterPoint  = { 1537.60f, -3677.10f, 88.70f, 3.149f };
    Position const DefenderPoints[3] =
    {
        { 1484.68f, -3668.74f, 80.70f, 0.237f },
        { 1493.53f, -3695.01f, 80.13f, 0.264f },
        { 1505.28f, -3718.83f, 83.34f, 1.369f },
    };
    Position const WellPoint         = { 1446.80f, -3694.27f, 76.60f, 0.402f };
    Position const CrokfordPoint     = { 1465.43f, -3678.48f, 78.08f, 0.040f };

    // Ours: timings (classic in brackets) and limits, as MoP
    uint32 const BattleMaxMs            = 20 * MINUTE * IN_MILLISECONDS;    // whole battle, whatever happens
    uint32 const BattleNoPlayerMs       = 2 * MINUTE * IN_MILLISECONDS;     // no player within range -> reset
    float  const BattlePlayerRange      = 260.0f;   // the farthest spawn of area 2262 Darrowshire lies 260 yd from the well;
                                                    // the entrance hill of the guides 136-159 yd
    float  const BattleResetNoticeRange = 400.0f;
    uint32 const PlayerCheckMs          = 1000;
    uint32 const DavilDelayMs           = 60 * IN_MILLISECONDS;             // [120-180 s]
    uint32 const HorgusDelayMs          = 45 * IN_MILLISECONDS;             // after Davil [60 s]
    uint32 const DavilWoundsDelayMs     = 8 * IN_MILLISECONDS;              // after Horgus' death [3 s]
    uint32 const RedpathDelayMs         = 10 * IN_MILLISECONDS;             // after Davil's death [10 s]
    uint32 const MardukDelayMinMs       = 120 * IN_MILLISECONDS;            // after Redpath [300-350 s]
    uint32 const MardukDelayMaxMs       = 150 * IN_MILLISECONDS;
    uint32 const MardukLifetimeMs       = 12 * IN_MILLISECONDS;
    uint32 const JosephDelayMs          = 5 * IN_MILLISECONDS;              // after the victory
    uint32 const JosephLifetimeMs       = 8 * MINUTE * IN_MILLISECONDS;     // cap; the reunion starts at 5 min at the latest
    uint32 const CrokfordLifetimeMs     = 2 * MINUTE * IN_MILLISECONDS;
    uint32 const WaveLifetimeMs         = 2 * MINUTE * IN_MILLISECONDS;     // out of combat (classic)
    uint32 const EndDespawnMs           = 3 * IN_MILLISECONDS;
    uint32 const MaxAttackersAlive      = 8;
    uint32 const MaxDefendersAlive      = 8;
    float  const HorgusDavilMinPct      = 70.0f;                            // Horgus waits for Davil above this ...
    uint32 const HorgusMaxWaitMs        = 30 * IN_MILLISECONDS;             // ... at most this long
    float  const MardukRideDistance     = 25.0f;                            // he rides in from this far
    float  const BattleRunningRange     = 100.0f;                           // a bundle this close to a running battle does nothing

    bool IsAttackerEntry(uint32 entry)
    {
        switch (entry)
        {
            case NPC_MARAUDING_CORPSE:
            case NPC_MARAUDING_SKELETON:
            case NPC_SERVANT_OF_HORGUS:
            case NPC_BLOODLETTER:
            case NPC_DARROWSHIRE_BETRAYER:
                return true;
            default:
                return false;
        }
    }

    bool IsDefenderEntry(uint32 entry)
    {
        return entry == NPC_DARROWSHIRE_DEFENDER || entry == NPC_SILVER_HAND_DISCIPLE || entry == NPC_REDPATH_MILITIA;
    }

    // Raid and monster emotes reach only the text-emote listen range in Legion (CreatureTextMgr): send them to the speaker's whole
    // area, as MoP's TextRange 1
    void TalkArea(Creature* speaker, uint8 group)
    {
        sCreatureTextMgr->SendChat(speaker, group, ObjectGuid::Empty, CHAT_MSG_ADDON, LANG_ADDON, TEXT_RANGE_AREA);
    }

    // A creature that is already leaving (dead TempSummon, or given a despawn time) ignores DespawnOrUnsummon (m_despawn set):
    // TempSummon::UnSummon takes it anyway
    void Unsummon(Creature* creature, uint32 delayMs)
    {
        if (TempSummon* summon = creature->ToTempSummon())
            summon->UnSummon(delayMs);
        else
            creature->DespawnOrUnsummon(delayMs);
    }
}

// The battle's director: an invisible World Trigger 12999 summoned at the well by the Relic Bundle, with this AI installed
// (WorldObject::SummonTrigger replaces the template's OutdoorPvPObjectiveAI). Every actor is its summon and tracked by guid; nothing
// is a static spawn.
struct npc_darrowshire_battle_controller : public ScriptedAI
{
    npc_darrowshire_battle_controller(Creature* creature) : ScriptedAI(creature)
    {
        me->SetReactState(REACT_PASSIVE);
        // Active: the grid around the well keeps updating while the only player watches from the entrance hill
        me->setActive(true);
        _startMs = getMSTime();
        _lastPlayerMs = _startMs;
        _lastUpdateMs = _startMs;
        _events.ScheduleEvent(EplDarrowshireBattle::EVENT_START, 1000);
    }

    uint32 GetData(uint32 type) const override
    {
        if (type == EplDarrowshireBattle::DATA_DARROWSHIRE_BATTLE_RUNNING)
            return _stage != EplDarrowshireBattle::STAGE_OVER ? 1 : 0;
        return 0;
    }

    void Reset() override { }
    void AttackStart(Unit* /*who*/) override { }
    void MoveInLineOfSight(Unit* /*who*/) override { }
    void EnterEvadeMode() override { }

    void JustSummoned(Creature* summon) override
    {
        _summons.push_back(summon->GetGUID());
    }

    void SummonedCreatureDies(Creature* summon, Unit* /*killer*/) override
    {
        using namespace EplDarrowshireBattle;

        if (_stage == STAGE_OVER)
            return;

        switch (summon->GetEntry())
        {
            case NPC_DAVIL_LIGHTFIRE:
                // Davil must live until Horgus is dead (objective; broadcast 7366). His death after that is the script's own.
                if (_stage < STAGE_HORGUS_DEAD)
                {
                    TalkArea(summon, EMOTE_DAVIL_DEFEATED);
                    EndBattle(false);
                }
                break;
            case NPC_HORGUS_THE_RAVAGER:
                if (_stage == STAGE_HORGUS)
                    HorgusDied();
                break;
            case NPC_CAPTAIN_REDPATH:
                // Killed by the Scourge before Marduk came: failed (objective; broadcast 7369). Once Marduk is here his death is the
                // corruption, however it comes
                if (_stage < STAGE_MARDUK)
                {
                    if (Creature* speaker = GetDefenderSpeaker())
                        speaker->AI()->Talk(SAY_DEFENDER_REDPATH_SLAIN);
                    EndBattle(false);
                }
                else if (_stage == STAGE_MARDUK)
                    Corrupt(summon);
                break;
            case NPC_REDPATH_THE_CORRUPTED:
                if (_stage == STAGE_CORRUPTED)
                    Victory();
                break;
            default:
                break;
        }
    }

    void UpdateAI(uint32 diff) override
    {
        using namespace EplDarrowshireBattle;

        uint32 now = getMSTime();

        // A gap means the map did not update this creature for that long: the battle ends
        bool frozen = getMSTimeDiff(_lastUpdateMs, now) > BattleNoPlayerMs;
        _lastUpdateMs = now;

        if (_stage == STAGE_OVER)
        {
            // only the victory's Joseph and the controller's own despawn are left
            _events.Update(diff);
            while (uint32 eventId = _events.ExecuteEvent())
            {
                if (eventId == EVENT_JOSEPH)
                    SummonJosephAndCrokford();
                else if (eventId == EVENT_CONTROLLER_GONE)
                {
                    Unsummon(me, 0);
                    return;
                }
            }
            return;
        }

        if (frozen || getMSTimeDiff(_startMs, now) > BattleMaxMs)
        {
            ResetBattle();
            return;
        }

        if (_playerCheckMs <= diff)
        {
            _playerCheckMs = PlayerCheckMs;
            _playerNear = IsPlayerNear();
        }
        else
            _playerCheckMs -= diff;

        if (_playerNear)
            _lastPlayerMs = now;
        else
        {
            if (getMSTimeDiff(_lastPlayerMs, now) > BattleNoPlayerMs)
                ResetBattle();
            // Nothing spawns and no stage advances while no player is near
            return;
        }

        _events.Update(diff);
        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_START:
                    if (Creature* defender = me->SummonCreature(NPC_DARROWSHIRE_DEFENDER, WellPoint, TEMPSUMMON_TIMED_DESPAWN_OUT_OF_COMBAT, WaveLifetimeMs))
                    {
                        TalkArea(defender, EMOTE_DEFENDER_HELP);
                        defender->AI()->Talk(SAY_DEFENDER_TO_ARMS);
                        defender->SetWalk(false);
                        defender->SetHomePosition(DefenderPoints[0]);
                        defender->GetMotionMaster()->MovePoint(POINT_ADVANCE, DefenderPoints[0]);
                    }
                    _events.ScheduleEvent(EVENT_WAVE_ATTACKERS, 15000);
                    _events.ScheduleEvent(EVENT_WAVE_DEFENDERS, 17000);
                    _events.ScheduleEvent(EVENT_DAVIL, DavilDelayMs);
                    _events.ScheduleEvent(EVENT_PATROL, 5000);
                    break;
                case EVENT_WAVE_ATTACKERS:
                    // one per attacker point, as many as the defenders get: the line holds and the heroes tip it
                    for (Position const& point : AttackerPoints)
                        SummonAttacker(urand(0, 1) ? NPC_MARAUDING_CORPSE : NPC_MARAUDING_SKELETON, point);
                    _events.ScheduleEvent(EVENT_WAVE_ATTACKERS, 30000);
                    break;
                case EVENT_WAVE_DEFENDERS:
                    for (Position const& point : DefenderPoints)
                        SummonDefender(NPC_DARROWSHIRE_DEFENDER, point);
                    _events.ScheduleEvent(EVENT_WAVE_DEFENDERS, 30000);
                    break;
                case EVENT_DAVIL:
                    if (Creature* davil = SummonHero(NPC_DAVIL_LIGHTFIRE))
                    {
                        _davil = davil->GetGUID();
                        davil->AI()->Talk(SAY_DAVIL_NO_HOPE_LOST);
                        TalkArea(davil, EMOTE_DAVIL_PROTECT);
                        _stage = STAGE_DAVIL;
                        _events.ScheduleEvent(EVENT_WAVE_SERVANTS, 4000);
                        _events.ScheduleEvent(EVENT_WAVE_DISCIPLES, 6000);
                        _events.ScheduleEvent(EVENT_HORGUS, HorgusDelayMs);
                    }
                    else
                        ResetBattle();
                    break;
                case EVENT_WAVE_SERVANTS:
                    if (_stage == STAGE_DAVIL || _stage == STAGE_HORGUS)
                    {
                        for (Position const& point : AttackerPoints)
                            SummonAttacker(NPC_SERVANT_OF_HORGUS, point);
                        _events.ScheduleEvent(EVENT_WAVE_SERVANTS, 35000);
                    }
                    break;
                case EVENT_WAVE_DISCIPLES:
                    SummonDefender(NPC_SILVER_HAND_DISCIPLE, DefenderPoints[urand(0, 2)]);
                    _events.ScheduleEvent(EVENT_WAVE_DISCIPLES, 45000);
                    break;
                case EVENT_HORGUS:
                {
                    Creature* davil = GetCreature(_davil);
                    if (!davil || !davil->IsAlive())
                        break;
                    // Horgus' fight is the test of the battle; it starts with Davil fit for it (out of combat he regenerates and the
                    // Disciples heal him): wait while he is below 70 %, at most 30 s (ours)
                    if (davil->GetHealthPct() < HorgusDavilMinPct && _horgusWaitMs < HorgusMaxWaitMs)
                    {
                        _horgusWaitMs += 5000;
                        _events.ScheduleEvent(EVENT_HORGUS, 5000);
                        break;
                    }
                    float x, y, z;
                    me->GetRandomPoint(*davil, 6.0f, x, y, z);
                    if (Creature* horgus = me->SummonCreature(NPC_HORGUS_THE_RAVAGER, x, y, z, davil->GetAngle(x, y) + float(M_PI), TEMPSUMMON_TIMED_DESPAWN, BattleMaxMs))
                    {
                        _horgus = horgus->GetGUID();
                        _stage = STAGE_HORGUS;
                        horgus->AI()->Talk(SAY_HORGUS_APPEARS);
                        TalkArea(horgus, EMOTE_HORGUS_APPEARED);
                        // In combat from the first tick: his Unholy Aura row (SmartAI 10946 id 0, out of combat, 1 s after spawn) then
                        // never fires in the duel, only after an evade (SmartAI OOC timers do not run in combat), as on MoP
                        horgus->SetInCombatWith(davil);
                        davil->SetInCombatWith(horgus);
                        horgus->AddThreat(davil, 1.0f);
                        horgus->AI()->AttackStart(davil);
                        _events.ScheduleEvent(EVENT_DAVIL_CHALLENGE, 3000);
                        _events.ScheduleEvent(EVENT_HORGUS_TIME_OF_DEATH, 15000);
                    }
                    else
                        ResetBattle();
                    break;
                }
                case EVENT_DAVIL_CHALLENGE:
                    if (Creature* davil = GetCreature(_davil))
                        if (davil->IsAlive())
                        {
                            davil->AI()->Talk(SAY_DAVIL_CHALLENGE);
                            if (Creature* horgus = GetCreature(_horgus))
                                if (horgus->IsAlive() && davil->getVictim() != horgus)
                                    davil->AI()->AttackStart(horgus);
                        }
                    break;
                case EVENT_HORGUS_TIME_OF_DEATH:
                    if (Creature* horgus = GetCreature(_horgus))
                        if (horgus->IsAlive())
                            horgus->AI()->Talk(SAY_HORGUS_TIME_OF_DEATH);
                    break;
                case EVENT_DAVIL_WOUNDS:
                    if (Creature* davil = GetCreature(_davil))
                        if (davil->IsAlive())
                        {
                            davil->AI()->Talk(SAY_DAVIL_WOUNDS);
                            davil->AttackStop();
                            davil->SetReactState(REACT_PASSIVE);
                            davil->StopMoving();
                        }
                    _events.ScheduleEvent(EVENT_DAVIL_DIES, 3000);
                    break;
                case EVENT_DAVIL_DIES:
                    if (Creature* davil = GetCreature(_davil))
                        if (davil->IsAlive())
                        {
                            TalkArea(davil, EMOTE_DAVIL_SUCCUMBED);
                            davil->Kill(davil, false);
                        }
                    _events.ScheduleEvent(EVENT_REDPATH, RedpathDelayMs);
                    break;
                case EVENT_REDPATH:
                    if (Creature* redpath = SummonHero(NPC_CAPTAIN_REDPATH))
                    {
                        _redpath = redpath->GetGUID();
                        _stage = STAGE_REDPATH;
                        redpath->AI()->Talk(SAY_REDPATH_RALLY);
                        TalkArea(redpath, EMOTE_REDPATH_APPEARED);
                        _events.ScheduleEvent(EVENT_WAVE_BLOODLETTERS, 4000);
                        _events.ScheduleEvent(EVENT_WAVE_MILITIA, 6000);
                        _events.ScheduleEvent(EVENT_WAVE_BETRAYERS, 20000);
                        _events.ScheduleEvent(EVENT_MARDUK, urand(MardukDelayMinMs, MardukDelayMaxMs));
                    }
                    else
                        ResetBattle();
                    break;
                case EVENT_WAVE_MILITIA:
                {
                    bool yelled = false;
                    for (Position const& point : DefenderPoints)
                        if (Creature* militia = SummonDefender(NPC_REDPATH_MILITIA, point))
                            if (!yelled)
                            {
                                militia->AI()->Talk(SAY_MILITIA_RANDOM);
                                yelled = true;
                            }
                    _events.ScheduleEvent(EVENT_WAVE_MILITIA, 45000);
                    break;
                }
                case EVENT_WAVE_BLOODLETTERS:
                    SummonAttacker(NPC_BLOODLETTER, BloodletterPoint);
                    _events.ScheduleEvent(EVENT_WAVE_BLOODLETTERS, 60000);
                    break;
                case EVENT_WAVE_BETRAYERS:
                    SummonAttacker(NPC_DARROWSHIRE_BETRAYER, AttackerPoints[urand(0, 2)]);
                    _events.ScheduleEvent(EVENT_WAVE_BETRAYERS, 40000);
                    break;
                case EVENT_MARDUK:
                {
                    Creature* redpath = GetCreature(_redpath);
                    if (!redpath || !redpath->IsAlive())
                        break;
                    // he rides up on his horse (2011-12-04): appears 25 yd off and gallops to Redpath (distance ours)
                    float angle = frand(0.0f, 2.0f * float(M_PI));
                    float x = redpath->GetPositionX() + MardukRideDistance * std::cos(angle);
                    float y = redpath->GetPositionY() + MardukRideDistance * std::sin(angle);
                    float z = redpath->GetPositionZ();
                    redpath->UpdateGroundPositionZ(x, y, z);
                    if (Creature* marduk = me->SummonCreature(NPC_MARDUK_THE_BLACK, x, y, z, angle + float(M_PI), TEMPSUMMON_TIMED_DESPAWN, MardukLifetimeMs))
                    {
                        _marduk = marduk->GetGUID();
                        _stage = STAGE_MARDUK;
                        marduk->SetReactState(REACT_PASSIVE);
                        marduk->SetWalk(false);
                        float cx, cy, cz;
                        redpath->GetContactPoint(marduk, cx, cy, cz, 4.0f);
                        marduk->GetMotionMaster()->MovePoint(POINT_ADVANCE, cx, cy, cz);
                        marduk->AI()->Talk(SAY_MARDUK_LIFE_ENDS);
                        _events.ScheduleEvent(EVENT_MARDUK_CAST, 5000);
                        _events.ScheduleEvent(EVENT_REDPATH_DAZED, 7000);
                        _events.ScheduleEvent(EVENT_REDPATH_DIES, 9000);
                    }
                    else
                        ResetBattle();
                    break;
                }
                case EVENT_MARDUK_CAST:
                    if (Creature* marduk = GetCreature(_marduk))
                        if (Creature* redpath = GetCreature(_redpath))
                            if (redpath->IsAlive())
                            {
                                marduk->SetFacingToObject(redpath);
                                marduk->CastSpell(redpath, SPELL_CORRUPT_REDPATH, false);
                            }
                    break;
                case EVENT_REDPATH_DAZED:
                    if (Creature* redpath = GetCreature(_redpath))
                        if (redpath->IsAlive())
                        {
                            redpath->AttackStop();
                            redpath->SetReactState(REACT_PASSIVE);
                            redpath->StopMoving();
                            if (Aura* daze = redpath->AddAura(SPELL_DAZED_STUN, redpath))
                            {
                                daze->SetMaxDuration(3000);
                                daze->SetDuration(3000);
                            }
                        }
                    break;
                case EVENT_REDPATH_DIES:
                    if (Creature* redpath = GetCreature(_redpath))
                        if (redpath->IsAlive())
                            redpath->Kill(redpath, false);     // -> SummonedCreatureDies -> Corrupt
                    break;
                case EVENT_REMOVE_REDPATH_CORPSE:
                    if (Creature* redpath = GetCreature(_redpath))
                        Unsummon(redpath, 0);
                    break;
                case EVENT_PATROL:
                    Patrol();
                    _events.ScheduleEvent(EVENT_PATROL, 5000);
                    break;
                default:
                    break;
            }

            if (_stage == STAGE_OVER)
                return;     // ended or reset by this event (its queue is reset, the controller may be leaving)
        }
    }

private:
    Creature* GetCreature(ObjectGuid guid) const
    {
        return guid ? me->GetMap()->GetCreature(guid) : nullptr;
    }

    // Dead players count too: one who died in the battle and has not released is still here. GMs do not keep a battle going.
    bool IsPlayerNear() const
    {
        Map::PlayerList const& players = me->GetMap()->GetPlayers();
        for (Map::PlayerList::const_iterator itr = players.begin(); itr != players.end(); ++itr)
            if (Player* player = itr->getSource())
                if (player->IsInWorld() && !player->isGameMaster() && me->IsWithinDistInMap(player, EplDarrowshireBattle::BattlePlayerRange))
                    return true;
        return false;
    }

    uint32 CountAlive(uint32 entry) const
    {
        uint32 count = 0;
        for (ObjectGuid const& guid : _summons)
            if (Creature* creature = GetCreature(guid))
                if (creature->IsAlive() && creature->GetEntry() == entry)
                    ++count;
        return count;
    }

    uint32 CountAliveSide(bool attackers) const
    {
        uint32 count = 0;
        for (ObjectGuid const& guid : _summons)
            if (Creature* creature = GetCreature(guid))
                if (creature->IsAlive() && (attackers ? EplDarrowshireBattle::IsAttackerEntry(creature->GetEntry()) : EplDarrowshireBattle::IsDefenderEntry(creature->GetEntry())))
                    ++count;
        return count;
    }

    Creature* SummonAttacker(uint32 entry, Position const& point)
    {
        using namespace EplDarrowshireBattle;

        if (CountAliveSide(true) >= MaxAttackersAlive)
            return nullptr;
        if ((entry == NPC_BLOODLETTER && CountAlive(NPC_BLOODLETTER) >= 1) ||
            (entry == NPC_DARROWSHIRE_BETRAYER && CountAlive(NPC_DARROWSHIRE_BETRAYER) >= 2) ||
            (entry == NPC_SERVANT_OF_HORGUS && CountAlive(NPC_SERVANT_OF_HORGUS) >= 3))
            return nullptr;

        float x, y, z;
        me->GetRandomPoint(point, 5.0f, x, y, z);
        Creature* attacker = me->SummonCreature(entry, x, y, z, point.GetOrientation(), TEMPSUMMON_TIMED_DESPAWN_OUT_OF_COMBAT, WaveLifetimeMs);
        if (!attacker)
            return nullptr;

        // They march on the town and come back to it after an evade (classic: the Bloodletters walk, the rest move at random)
        Position const& target = DefenderPoints[urand(0, 2)];
        attacker->SetWalk(entry == NPC_BLOODLETTER);
        attacker->SetHomePosition(target);
        attacker->GetMotionMaster()->MovePoint(POINT_ADVANCE, target);
        return attacker;
    }

    Creature* SummonDefender(uint32 entry, Position const& point)
    {
        using namespace EplDarrowshireBattle;

        if (CountAliveSide(false) >= MaxDefendersAlive)
            return nullptr;
        if (entry == NPC_SILVER_HAND_DISCIPLE && CountAlive(NPC_SILVER_HAND_DISCIPLE) >= 2)
            return nullptr;

        float x, y, z;
        me->GetRandomPoint(point, 5.0f, x, y, z);
        Creature* defender = me->SummonCreature(entry, x, y, z, point.GetOrientation(), TEMPSUMMON_TIMED_DESPAWN_OUT_OF_COMBAT, WaveLifetimeMs);
        if (!defender)
            return nullptr;

        defender->SetHomePosition(point);
        defender->GetMotionMaster()->MoveRandom(6.0f);
        return defender;
    }

    // Davil and Captain Redpath come from the well and run up the road (2011-06-21 [+135])
    Creature* SummonHero(uint32 entry)
    {
        using namespace EplDarrowshireBattle;

        Creature* hero = me->SummonCreature(entry, WellPoint, TEMPSUMMON_TIMED_DESPAWN, BattleMaxMs);
        if (!hero)
            return nullptr;

        hero->SetWalk(false);
        hero->SetHomePosition(DefenderPoints[0]);
        hero->GetMotionMaster()->MovePoint(POINT_ADVANCE, DefenderPoints[0]);
        return hero;
    }

    // Every 5 s: an idle actor out of combat takes up its role again (after an arrival or an evade). The heroes and the Bloodletters
    // roam between the defender points and the well ("he runs off a lot", 2011-02-20; classic), the attackers and the Corrupted push
    // on to a defender point, the defenders wander at their point. Horgus, back home after an evade, goes for Davil again (his duel is the
    // stage: standing at his summon spot he would hold the battle until the 20-minute reset); his home moves to Davil (leash from home).
    void Patrol()
    {
        using namespace EplDarrowshireBattle;

        for (ObjectGuid const& guid : _summons)
        {
            Creature* creature = GetCreature(guid);
            if (!creature || !creature->IsAlive() || creature->isInCombat())
                continue;
            if (creature->GetMotionMaster()->GetCurrentMovementGeneratorType() != IDLE_MOTION_TYPE)
                continue;

            uint32 entry = creature->GetEntry();
            if (entry == NPC_DAVIL_LIGHTFIRE || entry == NPC_CAPTAIN_REDPATH || entry == NPC_BLOODLETTER)
            {
                if (creature->HasReactState(REACT_PASSIVE))
                    continue;           // dying or dazed
                uint32 pick = urand(0, 3);
                Position const& target = pick < 3 ? DefenderPoints[pick] : WellPoint;
                creature->SetHomePosition(target);
                creature->GetMotionMaster()->MovePoint(POINT_ADVANCE, target);
            }
            else if (IsAttackerEntry(entry) || entry == NPC_REDPATH_THE_CORRUPTED)
            {
                Position const& target = DefenderPoints[urand(0, 2)];
                creature->SetHomePosition(target);
                creature->GetMotionMaster()->MovePoint(POINT_ADVANCE, target);
            }
            else if (IsDefenderEntry(entry))
                creature->GetMotionMaster()->MoveRandom(6.0f);
            else if (entry == NPC_HORGUS_THE_RAVAGER)
            {
                Creature* davil = GetCreature(_davil);
                if (!davil || !davil->IsAlive() || davil->HasReactState(REACT_PASSIVE))
                    continue;
                creature->SetHomePosition(davil->GetPosition());
                creature->AI()->AttackStart(davil);
            }
        }
    }

    // A living Defender says the battle's news; failing that any of them (a corpse still speaks), failing that one comes to the well
    Creature* GetDefenderSpeaker()
    {
        using namespace EplDarrowshireBattle;

        Creature* fallback = nullptr;
        for (ObjectGuid const& guid : _summons)
            if (Creature* creature = GetCreature(guid))
                if (creature->GetEntry() == NPC_DARROWSHIRE_DEFENDER)
                {
                    if (creature->IsAlive())
                        return creature;
                    fallback = creature;
                }
        if (fallback)
            return fallback;
        return me->SummonCreature(NPC_DARROWSHIRE_DEFENDER, WellPoint, TEMPSUMMON_TIMED_DESPAWN, 10 * IN_MILLISECONDS);
    }

    void HorgusDied()
    {
        using namespace EplDarrowshireBattle;

        _stage = STAGE_HORGUS_DEAD;
        _events.CancelEvent(EVENT_HORGUS_TIME_OF_DEATH);
        if (Creature* speaker = GetDefenderSpeaker())
            speaker->AI()->Talk(SAY_DEFENDER_HORGUS_SLAIN);
        _events.ScheduleEvent(EVENT_DAVIL_WOUNDS, DavilWoundsDelayMs);
    }

    void Corrupt(Creature* redpath)
    {
        using namespace EplDarrowshireBattle;

        _stage = STAGE_CORRUPTED;
        _events.CancelEvent(EVENT_MARDUK_CAST);
        _events.CancelEvent(EVENT_REDPATH_DAZED);
        _events.CancelEvent(EVENT_REDPATH_DIES);

        if (Creature* corrupted = me->SummonCreature(NPC_REDPATH_THE_CORRUPTED, redpath->GetPosition(), TEMPSUMMON_TIMED_DESPAWN, BattleMaxMs))
        {
            _corrupted = corrupted->GetGUID();
            TalkArea(corrupted, EMOTE_CORRUPTED);
            corrupted->AI()->Talk(SAY_CORRUPTED_DOOMED);
        }
        else
        {
            ResetBattle();
            return;
        }
        _events.ScheduleEvent(EVENT_REMOVE_REDPATH_CORPSE, 2000);
    }

    void Victory()
    {
        using namespace EplDarrowshireBattle;

        if (Creature* speaker = GetDefenderSpeaker())
        {
            speaker->AI()->Talk(SAY_DEFENDER_VICTORY);
            TalkArea(speaker, EMOTE_DEFENDER_SPEAK_WITH_JOSEPH);
        }
        EndBattle(true);
    }

    // Victory or failure: every actor goes within 3 s (also those fighting players), the controller after Joseph
    void EndBattle(bool victory)
    {
        using namespace EplDarrowshireBattle;

        _stage = STAGE_OVER;
        _events.Reset();
        DespawnActors(EndDespawnMs);
        if (victory)
        {
            _events.ScheduleEvent(EVENT_JOSEPH, JosephDelayMs);
            _events.ScheduleEvent(EVENT_CONTROLLER_GONE, JosephDelayMs + 1000);
        }
        else
            _events.ScheduleEvent(EVENT_CONTROLLER_GONE, EndDespawnMs + 1000);
    }

    // No player near for 2 minutes, the 20 minute cap, or an actor that could not be summoned: everything goes, and players
    // around are told so (ours: no source has a line for it)
    void ResetBattle()
    {
        using namespace EplDarrowshireBattle;

        Map::PlayerList const& players = me->GetMap()->GetPlayers();
        for (Map::PlayerList::const_iterator itr = players.begin(); itr != players.end(); ++itr)
            if (Player* player = itr->getSource())
                if (player->IsInWorld() && me->IsWithinDistInMap(player, BattleResetNoticeRange))
                    ChatHandler(player->GetSession()).SendSysMessage("The Battle of Darrowshire fades away. Place the Relic Bundle in the town square to begin it again.");

        _stage = STAGE_OVER;
        _events.Reset();
        DespawnActors(0);
        Unsummon(me, 0);
    }

    void DespawnActors(uint32 delayMs)
    {
        for (ObjectGuid const& guid : _summons)
            if (Creature* creature = GetCreature(guid))
            {
                if (delayMs && creature->IsAlive())
                {
                    creature->AttackStop();
                    creature->SetReactState(REACT_PASSIVE);
                }
                EplDarrowshireBattle::Unsummon(creature, delayMs);
            }
        _summons.clear();
    }

    void SummonJosephAndCrokford()
    {
        using namespace EplDarrowshireBattle;

        // A Joseph of an earlier victory who is still waiting at the well gives way to the new one; one on his way to Pamela stays
        std::list<Creature*> josephs;
        me->GetCreatureListWithEntryInGrid(josephs, NPC_JOSEPH_REDPATH, 150.0f);
        for (Creature* joseph : josephs)
            if (joseph->isSummon() && joseph->IsAIEnabled && !joseph->AI()->GetData(DATA_JOSEPH_REUNION))
                Unsummon(joseph, 0);

        std::list<Creature*> crokfords;
        me->GetCreatureListWithEntryInGrid(crokfords, NPC_DAVIL_CROKFORD, 150.0f);
        for (Creature* crokford : crokfords)
            if (crokford->isSummon())
                Unsummon(crokford, 0);

        me->SummonCreature(NPC_JOSEPH_REDPATH, WellPoint, TEMPSUMMON_TIMED_DESPAWN, JosephLifetimeMs);
        me->SummonCreature(NPC_DAVIL_CROKFORD, CrokfordPoint, TEMPSUMMON_TIMED_DESPAWN, CrokfordLifetimeMs);
        _summons.clear();       // they outlive the controller on their own timers
    }

    EventMap _events;
    std::vector<ObjectGuid> _summons;
    ObjectGuid _davil;
    ObjectGuid _horgus;
    ObjectGuid _redpath;
    ObjectGuid _marduk;
    ObjectGuid _corrupted;
    EplDarrowshireBattle::Stage _stage = EplDarrowshireBattle::STAGE_DEFENCE;
    uint32 _startMs = 0;
    uint32 _lastPlayerMs = 0;
    uint32 _lastUpdateMs = 0;
    uint32 _horgusWaitMs = 0;
    uint32 _playerCheckMs = 0;
    bool _playerNear = false;
};

static CreatureAI* GetDarrowshireBattleAI(Creature* creature)
{
    return new npc_darrowshire_battle_controller(creature);
}

// 177526 - Relic Bundle (put down by 18987, 60 s): at Darrowshire's well, starts the battle unless one runs within 100 yd
struct go_darrowshire_relic_bundle : public GameObjectAI
{
    go_darrowshire_relic_bundle(GameObject* gameObject) : GameObjectAI(gameObject) { }

    void UpdateAI(uint32 /*diff*/) override
    {
        using namespace EplDarrowshireBattle;

        if (_checked)
            return;
        _checked = true;

        // Only Darrowshire's own square: world_legion has a second Town Square focus 177528 in Western Plaguelands (gameobject
        // 300015), where 18987 also places the bundle (the Darrowshire focus stands 9.4 yd from the well)
        if (!go->IsWithinDist2d(&WellPoint, BattleRunningRange))
            return;

        std::list<Creature*> triggers;
        go->GetCreatureListWithEntryInGrid(triggers, WORLD_TRIGGER, BattleRunningRange);
        for (Creature* trigger : triggers)
            if (trigger->IsAlive() && trigger->IsAIEnabled && trigger->AI()->GetData(DATA_DARROWSHIRE_BATTLE_RUNNING))
                return;

        // The controller's own checks end the battle by 20 minutes; its summon timer is the backstop
        go->SummonTrigger(WellPoint.GetPositionX(), WellPoint.GetPositionY(), WellPoint.GetPositionZ(), WellPoint.GetOrientation(),
            BattleMaxMs + MINUTE * IN_MILLISECONDS, GetDarrowshireBattleAI);
    }

private:
    bool _checked = false;
};

/*######
## Joseph Redpath 10936: forgiveness (27390's credit) and the reunion with Pamela
######*/

namespace EplDarrowshireJoseph
{
    enum Events
    {
        EVENT_REUNION_FALLBACK = 1,
        EVENT_PAMELA_CALLS,
        EVENT_PAMELA_PLAY,
        EVENT_JOSEPH_LAUGH,
        EVENT_PAMELA_MISSED,
        EVENT_PAMELA_VANISHES,
        EVENT_JOSEPH_HOME,
        EVENT_REUNION_TIMEOUT,
    };

    enum Points
    {
        POINT_JOSEPH_1 = 1,
        POINT_JOSEPH_2,
        POINT_JOSEPH_3,
        POINT_JOSEPH_PAMELA,
    };

    // Classic walk from the square to Pamela's house; Pamela steps out to meet him
    Position const JosephPath[3] =
    {
        { 1431.50f, -3684.23f, 75.73f, 0.0f },
        { 1434.22f, -3668.76f, 76.67f, 0.0f },
        { 1438.53f, -3632.73f, 78.27f, 0.0f },
    };
    Position const PamelaStep           = { 1450.73f, -3599.97f, 85.62f, 0.0f };
    uint32 const ReunionFallbackMs      = 5 * MINUTE * IN_MILLISECONDS;
    uint32 const ReunionTimeoutMs       = 2 * MINUTE * IN_MILLISECONDS;
    uint32 const PamelaRespawnS         = 12;
    float  const PamelaSearchRange      = 150.0f;
    float  const ForgivenessWaitRange   = 100.0f;      // ours: about the town square and its approaches
}

// Credit: anyone with 27390 in progress who talks to him, also to a Joseph someone else earned. Legion runs the AI's gossip hello
// after the core sent the menu (NPCHandler.cpp: ScriptMgr OnGossipHello false -> menu 3861, then AI()->sGossipHello), so the menu
// shows as always. MoP's group credit (for its playerbots, which never open a menu without options) is not ported: Legion has none,
// and each player takes the forgiveness himself, as the sources say.
struct npc_darrowshire_joseph_redpath : public ScriptedAI
{
    npc_darrowshire_joseph_redpath(Creature* creature) : ScriptedAI(creature)
    {
        _events.ScheduleEvent(EplDarrowshireJoseph::EVENT_REUNION_FALLBACK, EplDarrowshireJoseph::ReunionFallbackMs);
    }

    void Reset() override { }

    uint32 GetData(uint32 type) const override
    {
        return type == EplDarrowshireBattle::DATA_JOSEPH_REUNION && _reunion ? 1 : 0;
    }

    void sGossipHello(Player* player) override
    {
        using namespace EplDarrowshireBattle;

        if (player->GetQuestStatus(QUEST_BATTLE_OF_DARROWSHIRE) == QUEST_STATUS_INCOMPLETE)
            player->KilledMonsterCredit(NPC_JOSEPH_REDPATH, me->GetGUID());
        else if (player->GetQuestRewardStatus(QUEST_BATTLE_OF_DARROWSHIRE) && !SomeoneStillNeedsForgiveness())
            StartReunion();
    }

    void MovementInform(uint32 type, uint32 id) override
    {
        using namespace EplDarrowshireJoseph;

        if (type != POINT_MOTION_TYPE)
            return;

        switch (id)
        {
            case POINT_JOSEPH_1:
                me->GetMotionMaster()->MovePoint(POINT_JOSEPH_2, JosephPath[1]);
                break;
            case POINT_JOSEPH_2:
                Talk(EplDarrowshireBattle::SAY_JOSEPH_PAMELA);
                me->GetMotionMaster()->MovePoint(POINT_JOSEPH_3, JosephPath[2]);
                _events.ScheduleEvent(EVENT_PAMELA_CALLS, 3000);
                break;
            case POINT_JOSEPH_3:
                if (Creature* pamela = GetPamela())
                {
                    pamela->AI()->Talk(EplDarrowshireBattle::SAY_PAMELA_BACK);
                    float x, y, z;
                    pamela->GetContactPoint(me, x, y, z, 1.0f);
                    me->SetWalk(false);
                    me->GetMotionMaster()->MovePoint(POINT_JOSEPH_PAMELA, x, y, z);
                }
                else
                    _events.ScheduleEvent(EVENT_JOSEPH_HOME, 1000);
                break;
            case POINT_JOSEPH_PAMELA:
                if (Creature* pamela = GetPamela())
                {
                    me->SetFacingToObject(pamela);
                    pamela->SetFacingToObject(me);
                }
                _events.ScheduleEvent(EVENT_PAMELA_PLAY, 2000);
                break;
            default:
                break;
        }
    }

    void UpdateAI(uint32 diff) override
    {
        using namespace EplDarrowshireJoseph;

        _events.Update(diff);
        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_REUNION_FALLBACK:
                    StartReunion();
                    break;
                case EVENT_PAMELA_CALLS:
                    if (Creature* pamela = GetPamela())
                    {
                        pamela->AI()->Talk(EplDarrowshireBattle::SAY_PAMELA_DADDY);
                        pamela->GetMotionMaster()->MovePoint(0, PamelaStep);
                    }
                    break;
                case EVENT_PAMELA_PLAY:
                    if (Creature* pamela = GetPamela())
                        pamela->AI()->Talk(EplDarrowshireBattle::SAY_PAMELA_PLAY);
                    _events.ScheduleEvent(EVENT_JOSEPH_LAUGH, 5000);
                    break;
                case EVENT_JOSEPH_LAUGH:
                    Talk(EplDarrowshireBattle::SAY_JOSEPH_LAUGH);
                    _events.ScheduleEvent(EVENT_PAMELA_MISSED, 3000);
                    break;
                case EVENT_PAMELA_MISSED:
                    if (Creature* pamela = GetPamela())
                        pamela->AI()->Talk(EplDarrowshireBattle::SAY_PAMELA_MISSED);
                    _events.ScheduleEvent(EVENT_PAMELA_VANISHES, 4000);
                    break;
                case EVENT_PAMELA_VANISHES:
                    PamelaVanishes();
                    _events.ScheduleEvent(EVENT_JOSEPH_HOME, 1000);
                    break;
                case EVENT_JOSEPH_HOME:
                    _events.CancelEvent(EVENT_REUNION_TIMEOUT);
                    Talk(EplDarrowshireBattle::SAY_JOSEPH_HOME);
                    EplDarrowshireBattle::Unsummon(me, 6000);
                    break;
                case EVENT_REUNION_TIMEOUT:
                    // stuck on the way: Pamela goes back to her spot, Joseph goes
                    PamelaVanishes();
                    EplDarrowshireBattle::Unsummon(me, 0);
                    return;
                default:
                    break;
            }
        }
    }

private:
    // A player near Joseph with 27390 still in progress keeps him at the well: a group member who already handed it in would
    // otherwise walk him off before the others took the credit (ours; the sources only say that talking after the turn-in starts it).
    // The 5-minute fallback still starts the reunion.
    bool SomeoneStillNeedsForgiveness() const
    {
        Map::PlayerList const& players = me->GetMap()->GetPlayers();
        for (Map::PlayerList::const_iterator itr = players.begin(); itr != players.end(); ++itr)
            if (Player* other = itr->getSource())
                if (other->IsInWorld() && me->IsWithinDistInMap(other, EplDarrowshireJoseph::ForgivenessWaitRange)
                    && other->GetQuestStatus(EplDarrowshireBattle::QUEST_BATTLE_OF_DARROWSHIRE) == QUEST_STATUS_INCOMPLETE)
                    return true;
        return false;
    }

    void StartReunion()
    {
        using namespace EplDarrowshireJoseph;

        if (_reunion)
            return;
        _reunion = true;
        _events.CancelEvent(EVENT_REUNION_FALLBACK);
        _events.ScheduleEvent(EVENT_REUNION_TIMEOUT, ReunionTimeoutMs);
        me->SetWalk(true);
        me->GetMotionMaster()->MovePoint(POINT_JOSEPH_1, JosephPath[0]);
    }

    Creature* GetPamela() const
    {
        return me->FindNearestCreature(EplDarrowshireBattle::NPC_PAMELA_REDPATH, EplDarrowshireJoseph::PamelaSearchRange, true);
    }

    // She vanishes and is back at her spot in 12 s, for everyone (she ends 27390 and starts 27391; her own respawn time is 120 s): the
    // forced respawn time serves this despawn only (Creature::ForcedDespawn restores her respawn delay)
    void PamelaVanishes()
    {
        Creature* pamela = GetPamela();
        if (!pamela || pamela->isSummon())
            return;
        pamela->ForcedDespawn(0, Seconds(EplDarrowshireJoseph::PamelaRespawnS));
    }

    EventMap _events;
    bool _reunion = false;
};

void AddSC_eastern_plaguelands_darrowshire()
{
    RegisterSpellScript(spell_darrowshire_pamelas_doll_trap);
    RegisterSpellScript(spell_epl_lieutenant_death_grip);
    RegisterGameObjectAI(go_darrowshire_relic_bundle);
    RegisterCreatureAI(npc_darrowshire_joseph_redpath);
}
