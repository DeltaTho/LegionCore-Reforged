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

// Gilneas: Tal'doren, the Hunt for Sylvanas, Lord Hewell's ride and the Battle for Gilneas City.
// Tobias' scene (24902), the Dark Scout ambush (24616) and Lord Hewell's gossip (24677) are SmartAI rows
// (sql/updates/world 2026_11_14_93/94); Hewell's horse 38765 runs the shared npc_stout_mountain_horse.

#include "ScriptMgr.h"
#include "ScriptedCreature.h"
#include "ScriptedGossip.h"
#include "TaskScheduler.h"
#include "TemporarySummon.h"
#include "ObjectAccessor.h"
#include "MotionMaster.h"
#include "SpellInfo.h"
#include "Player.h"

// ============================================================================================================
// 24904 "The Battle for Gilneas City", ported from the fork's GilneasBattle block in MoP zone_gilneas.cpp (#439/#478,
// smoke-tested in the fork's t439 runs, build 6).
// Intended (Wowpedia "The Battle for Gilneas City"): talk to Krennan Aranas ("Let us take back our city!") to start the
// battle; Liam gives his speech, then leads the militia over the bridge into the merchant district, on to the military
// district (abominations; Lorna brings the Emberstone cannons), to the jail where Darius Crowley's worgen fight Gorerot,
// then to Greymane Court where Genn leaps at Sylvanas; at 25% she wails, shoots at Genn, Liam takes the arrow and dies
// in his father's arms. Players who accept after the start can ask Krennan to join the army. Requirement "Battle for
// Gilneas City Complete" (credit 38854, quest objective 265467).
// Liam's route exists in no data set, so the march is the fork's: checkpoints on static spawn positions of each
// district, each held until its Forsaken are cleared or a time cap runs out, so the event never stalls. Credit: every
// player with the quest within 150 yd of Liam when he dies.
// Legion: the battle tableau stands in mask 0x40000 (spell 69485 from 24676 rewarded; sql 2026_11_14_91 moves it
// there); the summoned Liam is put in that mask and his summons inherit it.
// ============================================================================================================
namespace GilneasBattle
{
    enum
    {
        QUEST_THE_BATTLE_FOR_GILNEAS_CITY   = 24904,

        NPC_PRINCE_LIAM_BATTLE              = 38218,
        NPC_GILNEAN_MILITIA_BATTLE          = 38221,
        NPC_LORNA_CROWLEY_BATTLE            = 38426,
        NPC_GOREROT                         = 38331,
        NPC_DARIUS_CROWLEY_BATTLE           = 38415,
        NPC_SYLVANAS_BATTLE                 = 38469,
        NPC_GENN_BATTLE                     = 38470,
        NPC_BATTLE_CREDIT                   = 38854,
        NPC_FORSAKEN_CROSSBOWMAN            = 38210,
        NPC_VILE_ABOMINATION                = 38420,

        GOSSIP_MENU_KRENNAN_BATTLE          = 11061,    // option 0 "Let us take back our city!" (BT 38484)
        GOSSIP_ACTION_START_BATTLE          = 1001,
        GOSSIP_ACTION_GM_RESET              = 1002,
        GOSSIP_ACTION_JOIN_BATTLE           = 1003,

        SPELL_SOLDIER_OF_GILNEAS            = 72069,
        SPELL_BANSHEE_QUEENS_WAIL           = 72113,
        SPELL_SHOOT_LIAM                    = 72116,    // 8,000,000 damage, TARGET_UNIT_NEARBY_ENTRY (condition -> 38218)
        SPELL_GREYMANE_TRANSFORM_FX         = 86141,
        SPELL_KNEEL                         = 68442,
        SPELL_LIAM_SHOOT                    = 6660,     // Liam's creature_template_spell rows (Legion), lost to the C++ AI
        SPELL_LIAM_MULTI_SHOT               = 31942,

        PHASEMASK_BATTLE                    = 262144,
        MILITIA_COUNT                       = 30,

        // creature_text (sql 2026_11_14_91)
        SAY_LIAM_SPEECH_FIRST               = 0,        // 0..6 speech, 6 = "FOR GILNEAS!!!"
        SAY_LIAM_SPEECH_LAST                = 6,
        SAY_LIAM_ATTACK                     = 7,
        SAY_LIAM_PUSH_BACK                  = 8,
        SAY_LIAM_ABOMINATIONS               = 9,
        SAY_LIAM_LORNA                      = 10,
        SAY_LIAM_CROWLEY_AHEAD              = 11,
        SAY_LIAM_FATHER                     = 12,
        SAY_LIAM_WE_DID_IT                  = 13,
        SAY_LIAM_TOOK_BACK                  = 14,
        SAY_LORNA_CANNONS                   = 0,
        SAY_GOREROT_CRUSH                   = 0,
        SAY_CROWLEY_CATAPULTS               = 0,
        SAY_CROWLEY_JOIN_FATHER             = 1,
        SAY_GENN_BLOCK_RETREAT              = 0,
        SAY_GENN_SYLVANAS                   = 1,
        SAY_GENN_LIAM_NO                    = 2,
        SAY_SYLVANAS_ENOUGH                 = 0,
        SAY_SYLVANAS_STUBBORN               = 1,
        SAY_SYLVANAS_WASTE                  = 2,

        ACTION_START_BATTLE                 = 1,
        ACTION_RESET_BATTLE                 = 2,
        ACTION_START_FINALE                 = 3,

        DATA_BATTLE_RUNNING                 = 1,
        GUID_BATTLE_LIAM                    = 1,

        POINT_CHECKPOINT_BASE               = 100,
        POINT_FINALE_SHIELD                 = 200,
    };

    Position const LiamStartPos = { -1408.661f, 1260.017f, 36.51123f, 1.79f };
    Position const LornaCannonPos = { -1549.20f, 1285.96f, 10.48f, 3.47f };
    Position const SylvanasFleePos = { -1634.634f, 1631.859f, 21.21159f, 0.0f };
    // Legion's only Crowley 38415 stands in Greymane Court (guid 148210); TDB 4.4.2 (guid 256894, phase 187) and the fork
    // put the battle Crowley at the jail: Liam brings him in when the march reaches it.
    Position const CrowleyJailPos = { -1726.52f, 1394.22f, 21.3496f, 0.854063f };

    struct BattleCheckpoint
    {
        Position Pos;
        int8 LiamSay;            // on arrival, -1 none
        uint32 HoldEntry;        // stay until no living creature of this entry is within HoldRadius
        float HoldRadius;
        uint32 MaxHoldMs;
    };

    BattleCheckpoint const Checkpoints[] =
    {
        { { -1487.21f, 1338.23f, 35.64f, 0.0f }, SAY_LIAM_ATTACK,        NPC_FORSAKEN_CROSSBOWMAN, 30.0f,  45000 }, // over the bridge
        { { -1556.00f, 1327.00f, 35.64f, 0.0f }, SAY_LIAM_PUSH_BACK,     NPC_FORSAKEN_CROSSBOWMAN, 35.0f,  60000 }, // merchant district
        { { -1606.50f, 1309.89f, 18.15f, 0.0f }, SAY_LIAM_ABOMINATIONS,  NPC_VILE_ABOMINATION,     40.0f,  90000 }, // military district
        { { -1664.23f, 1344.06f, 15.22f, 0.0f }, SAY_LIAM_CROWLEY_AHEAD, NPC_VILE_ABOMINATION,     30.0f,  45000 },
        { { -1710.65f, 1409.97f, 21.75f, 0.0f }, -1,                     NPC_GOREROT,              80.0f, 180000 }, // the jail
        { { -1763.86f, 1510.76f, 26.31f, 0.0f }, -1,                     0,                         0.0f,   5000 },
        { { -1732.65f, 1596.46f, 20.57f, 0.0f }, -1,                     0,                         0.0f,   6000 }, // Greymane Court
        { { -1690.00f, 1615.00f, 20.50f, 0.0f }, -1,                     NPC_SYLVANAS_BATTLE,     100.0f, 120000 }, // Sylvanas
    };

    uint8 const CheckpointCount = uint8(sizeof(Checkpoints) / sizeof(Checkpoints[0]));
    uint8 const CheckpointMilitary = 2;
    uint8 const CheckpointJail = 4;
    uint8 const CheckpointCourt = 6;
    uint8 const CheckpointSylvanas = 7;
    // The fork's t439 build 6: Liam marches passive, legs are capped in or out of combat, and the cap runs from the
    // march start: worst case 8 legs x 120 s + holds 551 s = ~25 min < 40 min.
    uint32 const LegTimeoutMs = 120000;     // a leg that takes longer is finished by a short teleport (stall guard)
    uint32 const BattleTimeoutMs = 2400000; // 40 min after the march starts: the battle is abandoned without credit
}

// Prince Liam Greymane 38218: the battle leader when summoned by Krennan; a plain fighter as the static spawn.
struct npc_prince_liam_greymane_battle : public ScriptedAI
{
    npc_prince_liam_greymane_battle(Creature* creature) : ScriptedAI(creature), _summons(creature) { }

    void Reset() override
    {
        if (_started)
            return;
        _leader = me->isSummon();
    }

    void DoAction(int32 const action) override
    {
        using namespace GilneasBattle;

        if (action == ACTION_START_BATTLE && me->isSummon() && !_started)
        {
            _leader = true;
            StartBattle();
        }
        else if (action == ACTION_START_FINALE && _started && !_finale)
            StartFinale();
        else if (action == ACTION_RESET_BATTLE)
            EndBattle(false);
    }

    uint32 GetData(uint32 type) const override
    {
        return type == GilneasBattle::DATA_BATTLE_RUNNING ? uint32(_started && !_ended) : 0;
    }

    void StartBattle()
    {
        using namespace GilneasBattle;

        _started = true;
        _battleMs = 0;
        me->SetReactState(REACT_AGGRESSIVE);
        DoCast(me, SPELL_SOLDIER_OF_GILNEAS, true);

        // The army gathers around Liam during the speech (summons take Liam's mask).
        for (uint8 i = 0; i < MILITIA_COUNT; ++i)
        {
            float x, y, z;
            me->GetNearPoint(me, x, y, z, 0.0f, frand(3.0f, 12.0f), me->GetOrientation() + float(M_PI) + frand(-1.5f, 1.5f));
            if (TempSummon* militia = me->SummonCreature(NPC_GILNEAN_MILITIA_BATTLE, x, y, z, me->GetOrientation(), TEMPSUMMON_MANUAL_DESPAWN))
                militia->SetHomePosition(militia->GetPosition());
        }

        // Speech, then the march. Players have about a minute to join.
        uint32 delayMs = 5000;
        uint32 const gaps[] = { 10000, 10000, 12000, 10000, 12000, 5500, 1500 };
        for (uint8 line = SAY_LIAM_SPEECH_FIRST; line <= SAY_LIAM_SPEECH_LAST; ++line)
        {
            _scheduler.Schedule(std::chrono::milliseconds(delayMs), [this, line](TaskContext /*context*/) { Talk(line); });
            delayMs += gaps[line - SAY_LIAM_SPEECH_FIRST];
        }

        _scheduler.Schedule(std::chrono::milliseconds(delayMs), [this](TaskContext /*context*/)
        {
            for (ObjectGuid guid : _summons)
                if (Creature* militia = ObjectAccessor::GetCreature(*me, guid))
                    militia->HandleEmoteCommand(EMOTE_ONESHOT_BATTLE_ROAR);
            _marching = true;
            _checkpoint = 0;
            MoveToCheckpoint();
        });

        // Keep the army together and the morale aura up.
        _scheduler.Schedule(3s, [this](TaskContext context)
        {
            KeepArmyTogether();
            if (!me->HasAura(SPELL_SOLDIER_OF_GILNEAS))
                DoCast(me, SPELL_SOLDIER_OF_GILNEAS, true);
            if (!_ended)
                context.Repeat(3s);
        });
    }

    void KeepArmyTogether()
    {
        uint8 index = 0;
        for (ObjectGuid guid : _summons)
        {
            Creature* militia = ObjectAccessor::GetCreature(*me, guid);
            ++index;
            if (!militia || !militia->IsAlive() || militia->isInCombat() || militia->GetEntry() != GilneasBattle::NPC_GILNEAN_MILITIA_BATTLE)
                continue;

            militia->SetHomePosition(me->GetPosition());
            if (militia->GetMotionMaster()->GetCurrentMovementGeneratorType() != FOLLOW_MOTION_TYPE || !militia->IsWithinDistInMap(me, 30.0f))
                militia->GetMotionMaster()->MoveFollow(me, 2.0f + float(index % 6) * 1.5f, float(M_PI) / 2.0f + float(index) * float(M_PI) / float(GilneasBattle::MILITIA_COUNT));
        }
    }

    void MoveToCheckpoint(bool newLeg = true)
    {
        using namespace GilneasBattle;

        if (_checkpoint >= CheckpointCount)
            return;

        if (newLeg)
            _legMs = 0;
        _holding = false;
        // Lead the march: do not stop to duel every Forsaken on the way (the militia fight); fight at the checkpoints.
        me->SetReactState(REACT_PASSIVE);
        if (me->isInCombat())
            me->CombatStop(true);
        me->SetWalk(false);
        me->GetMotionMaster()->MovePoint(POINT_CHECKPOINT_BASE + _checkpoint, Checkpoints[_checkpoint].Pos);
    }

    void MovementInform(uint32 type, uint32 pointId) override
    {
        using namespace GilneasBattle;

        if (type != POINT_MOTION_TYPE || !_marching || _holding)
            return;

        if (pointId == uint32(POINT_CHECKPOINT_BASE + _checkpoint))
            _scheduler.Schedule(1ms, [this](TaskContext /*context*/) { ReachedCheckpoint(); });
    }

    void ReachedCheckpoint()
    {
        using namespace GilneasBattle;

        if (_holding || _checkpoint >= CheckpointCount || _finale || _ended)
            return;

        _holding = true;
        _holdMs = 0;
        BattleCheckpoint const& cp = Checkpoints[_checkpoint];
        me->SetHomePosition(me->GetPosition());
        me->SetReactState(REACT_AGGRESSIVE);

        if (cp.LiamSay >= 0)
            Talk(uint8(cp.LiamSay));

        switch (_checkpoint)
        {
            case CheckpointMilitary:
                // Lorna and the Emberstone villagers roll in the cannons. Legion's static Lorna stands at the cannons in
                // the battle stage (148896, TDB 256859): she speaks from there; only without her is one summoned.
                {
                    Creature* lorna = me->FindNearestCreature(NPC_LORNA_CROWLEY_BATTLE, 100.0f);
                    if (!lorna)
                    {
                        lorna = me->SummonCreature(NPC_LORNA_CROWLEY_BATTLE, LornaCannonPos, TEMPSUMMON_TIMED_DESPAWN, 120000);
                        if (lorna)
                        {
                            lorna->SetWalk(false);
                            lorna->GetMotionMaster()->MoveFollow(me, 3.0f, float(M_PI) / 2.0f);
                        }
                    }
                    if (!lorna)
                        break;
                    ObjectGuid lornaGuid = lorna->GetGUID();
                    _scheduler.Schedule(8s, [this, lornaGuid](TaskContext /*context*/)
                    {
                        if (Creature* lorna = ObjectAccessor::GetCreature(*me, lornaGuid))
                            if (lorna->IsAIEnabled)
                                lorna->AI()->Talk(SAY_LORNA_CANNONS);
                    });
                    _scheduler.Schedule(14s, [this](TaskContext /*context*/) { Talk(SAY_LIAM_LORNA); });
                }
                break;
            case CheckpointJail:
                if (TempSummon* crowley = me->SummonCreature(NPC_DARIUS_CROWLEY_BATTLE, CrowleyJailPos, TEMPSUMMON_MANUAL_DESPAWN))
                    _crowleyGuid = crowley->GetGUID();
                if (Creature* gorerot = me->FindNearestCreature(NPC_GOREROT, 80.0f))
                    if (gorerot->IsAIEnabled)
                        gorerot->AI()->Talk(SAY_GOREROT_CRUSH);
                _scheduler.Schedule(4s, [this](TaskContext /*context*/)
                {
                    if (Creature* crowley = ObjectAccessor::GetCreature(*me, _crowleyGuid))
                        if (crowley->IsAIEnabled)
                            crowley->AI()->Talk(SAY_CROWLEY_CATAPULTS);
                });
                break;
            case CheckpointCourt:
                // A battle within 300 s of the last finale finds Sylvanas despawned (static spawn, respawn timer): she
                // comes back before Genn's leap so the finale has its queen.
                if (!me->FindNearestCreature(NPC_SYLVANAS_BATTLE, 150.0f))
                    if (Creature* sylvanas = me->FindNearestCreature(NPC_SYLVANAS_BATTLE, 150.0f, false))
                        sylvanas->Respawn(true);
                if (Creature* genn = me->FindNearestCreature(NPC_GENN_BATTLE, 100.0f))
                {
                    _gennGuid = genn->GetGUID();
                    if (genn->IsAIEnabled)
                        genn->AI()->Talk(SAY_GENN_BLOCK_RETREAT);
                    ObjectGuid gennGuid = genn->GetGUID();
                    _scheduler.Schedule(4s, [this, gennGuid](TaskContext /*context*/)
                    {
                        Creature* genn = ObjectAccessor::GetCreature(*me, gennGuid);
                        if (!genn || !genn->IsAIEnabled)
                            return;
                        genn->AI()->Talk(SAY_GENN_SYLVANAS);
                        // His spawn stays out of the court's fights until now (sql 2026_11_14_91).
                        genn->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_NPC);
                        genn->CastSpell(genn, SPELL_GREYMANE_TRANSFORM_FX, true);
                        if (Creature* sylvanas = me->FindNearestCreature(NPC_SYLVANAS_BATTLE, 120.0f))
                            genn->AI()->AttackStart(sylvanas);
                    });
                }
                break;
            case CheckpointSylvanas:
                if (Creature* sylvanas = me->FindNearestCreature(NPC_SYLVANAS_BATTLE, 120.0f))
                {
                    if (sylvanas->IsAIEnabled)
                        sylvanas->AI()->SetGUID(me->GetGUID(), GUID_BATTLE_LIAM);
                    AttackStart(sylvanas);
                    for (ObjectGuid guid : _summons)
                        if (Creature* militia = ObjectAccessor::GetCreature(*me, guid))
                            if (militia->IsAlive() && militia->GetEntry() == NPC_GILNEAN_MILITIA_BATTLE && militia->IsAIEnabled)
                                militia->AI()->AttackStart(sylvanas);
                }
                break;
            default:
                break;
        }
    }

    bool HoldOver() const
    {
        using namespace GilneasBattle;

        BattleCheckpoint const& cp = Checkpoints[_checkpoint];
        if (_holdMs >= cp.MaxHoldMs)
            return true;
        if (_holdMs < 3000)
            return false;
        if (!cp.HoldEntry)
            return true;
        return me->FindNearestCreature(cp.HoldEntry, cp.HoldRadius, true) == nullptr;
    }

    void AdvanceCheckpoint()
    {
        using namespace GilneasBattle;

        if (_checkpoint == CheckpointJail)
            if (Creature* crowley = ObjectAccessor::GetCreature(*me, _crowleyGuid))
            {
                if (crowley->IsAIEnabled)
                    crowley->AI()->Talk(SAY_CROWLEY_JOIN_FATHER);
                if (crowley->IsAlive() && !crowley->isInCombat())
                    crowley->GetMotionMaster()->MoveFollow(me, 4.0f, float(M_PI) * 1.5f);
            }

        if (_checkpoint == CheckpointSylvanas)
        {
            // Time cap at Sylvanas: she breaks off the fight herself.
            StartFinale();
            return;
        }

        ++_checkpoint;
        MoveToCheckpoint();
    }

    void EnterEvadeMode() override
    {
        if (!_started || _ended)
        {
            ScriptedAI::EnterEvadeMode();
            return;
        }

        // Back to the march instead of the summon point.
        me->CombatStop(true);
        if (_finale)
            return;
        if (_marching && !_holding)
            MoveToCheckpoint(false);  // resume the same leg; its stall timer keeps running
        else
            me->GetMotionMaster()->MoveIdle();
    }

    void DamageTaken(Unit* /*attacker*/, uint32& damage, DamageEffectType /*dmgType*/) override
    {
        // The leader cannot fall before the end of the battle (Shoot Liam deals 8,000,000).
        if (_leader && !_allowDeath && me->HealthBelowPctDamaged(30, damage))
            damage = 0;
    }

    void SpellHit(Unit* /*caster*/, SpellInfo const* spell) override
    {
        if (spell->Id == GilneasBattle::SPELL_SHOOT_LIAM && _finale)
            me->SetStandState(UNIT_STAND_STATE_KNEEL);
    }

    void StartFinale()
    {
        using namespace GilneasBattle;

        if (_finale)
            return;

        _finale = true;
        _marching = false;
        me->CombatStop(true);
        me->SetReactState(REACT_PASSIVE);

        Creature* sylvanas = me->FindNearestCreature(NPC_SYLVANAS_BATTLE, 150.0f);
        Creature* genn = ObjectAccessor::GetCreature(*me, _gennGuid);
        if (!genn)
            genn = me->FindNearestCreature(NPC_GENN_BATTLE, 150.0f);
        _sylvanasGuid = sylvanas ? sylvanas->GetGUID() : ObjectGuid::Empty;
        _gennGuid = genn ? genn->GetGUID() : ObjectGuid::Empty;

        for (ObjectGuid guid : _summons)
            if (Creature* militia = ObjectAccessor::GetCreature(*me, guid))
            {
                militia->CombatStop(true);
                militia->SetReactState(REACT_PASSIVE);
            }

        if (sylvanas)
        {
            if (sylvanas->IsAIEnabled)
                sylvanas->AI()->DoAction(ACTION_START_FINALE);  // "Enough!", Banshee Queen's Wail, untargetable
            if (genn)
                genn->CombatStop(true);
        }

        _scheduler.Schedule(3s, [this](TaskContext /*context*/)
        {
            if (Creature* sylvanas = ObjectAccessor::GetCreature(*me, _sylvanasGuid))
                if (sylvanas->IsAIEnabled)
                    sylvanas->AI()->Talk(SAY_SYLVANAS_STUBBORN);
        });
        _scheduler.Schedule(5s, [this](TaskContext /*context*/)
        {
            // Liam throws himself in front of his father.
            Talk(SAY_LIAM_FATHER);
            Creature* genn = ObjectAccessor::GetCreature(*me, _gennGuid);
            Creature* sylvanas = ObjectAccessor::GetCreature(*me, _sylvanasGuid);
            if (genn && sylvanas)
            {
                float x = (genn->GetPositionX() + sylvanas->GetPositionX()) / 2.0f;
                float y = (genn->GetPositionY() + sylvanas->GetPositionY()) / 2.0f;
                me->GetMotionMaster()->MovePoint(POINT_FINALE_SHIELD, x, y, genn->GetPositionZ());
            }
        });
        _scheduler.Schedule(8s, [this](TaskContext /*context*/)
        {
            if (Creature* sylvanas = ObjectAccessor::GetCreature(*me, _sylvanasGuid))
            {
                sylvanas->SetFacingToObject(me);
                sylvanas->CastSpell(me, SPELL_SHOOT_LIAM, true);
            }
            me->SetStandState(UNIT_STAND_STATE_KNEEL);
        });
        _scheduler.Schedule(10s, [this](TaskContext /*context*/)
        {
            if (Creature* sylvanas = ObjectAccessor::GetCreature(*me, _sylvanasGuid))
            {
                if (sylvanas->IsAIEnabled)
                    sylvanas->AI()->Talk(SAY_SYLVANAS_WASTE);
                sylvanas->GetMotionMaster()->MovePoint(0, SylvanasFleePos);
                sylvanas->DespawnOrUnsummon(6000);  // static spawn: back on the DB respawn timer
            }
            if (Creature* genn = ObjectAccessor::GetCreature(*me, _gennGuid))
                if (genn->IsAIEnabled)
                    genn->AI()->Talk(SAY_GENN_LIAM_NO);
        });
        _scheduler.Schedule(13s, [this](TaskContext /*context*/)
        {
            if (Creature* genn = ObjectAccessor::GetCreature(*me, _gennGuid))
            {
                genn->RemoveAurasDueToSpell(SPELL_GREYMANE_TRANSFORM_FX);
                genn->GetMotionMaster()->MovePoint(0, me->GetPositionX(), me->GetPositionY(), me->GetPositionZ());
            }
        });
        _scheduler.Schedule(17s, [this](TaskContext /*context*/)
        {
            if (Creature* genn = ObjectAccessor::GetCreature(*me, _gennGuid))
            {
                genn->SetFacingToObject(me);
                genn->CastSpell(genn, SPELL_KNEEL, true);
            }
            Talk(SAY_LIAM_WE_DID_IT);
        });
        _scheduler.Schedule(22s, [this](TaskContext /*context*/) { Talk(SAY_LIAM_TOOK_BACK); });
        _scheduler.Schedule(27s, [this](TaskContext /*context*/)
        {
            EndBattle(true);
            _allowDeath = true;
            me->Kill(me);
        });
    }

    void EndBattle(bool victory)
    {
        using namespace GilneasBattle;

        if (_ended)
            return;
        _ended = true;
        _marching = false;

        if (victory)
        {
            std::list<Player*> players;
            me->GetPlayerListInGrid(players, 150.0f);
            for (Player* player : players)
                if (player->GetQuestStatus(QUEST_THE_BATTLE_FOR_GILNEAS_CITY) == QUEST_STATUS_INCOMPLETE)
                    player->KilledMonsterCredit(NPC_BATTLE_CREDIT);

            // Genn rises and goes back to his post 33 s later (the fork's 60 s after the finale start). Liam is dead
            // and despawning by then, so the event runs on Genn himself.
            if (Creature* genn = ObjectAccessor::GetCreature(*me, _gennGuid))
            {
                genn->AddDelayedEvent(33000, [genn]() -> void
                {
                    genn->RemoveAurasDueToSpell(SPELL_KNEEL);
                    if (genn->IsAlive() && genn->IsAIEnabled)
                        genn->AI()->EnterEvadeMode();
                    genn->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_NPC);
                });
            }
        }
        else if (Creature* genn = ObjectAccessor::GetCreature(*me, _gennGuid))
        {
            // A failed battle after the court: Genn goes back to his post and out of the fights.
            genn->RemoveAurasDueToSpell(SPELL_GREYMANE_TRANSFORM_FX);
            if (genn->IsAlive() && genn->IsAIEnabled)
                genn->AI()->EnterEvadeMode();
            genn->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_NPC);
        }

        // Take the list first: a 0 ms unsummon calls SummonedCreatureDespawn at once, which removes from _summons.
        GuidList summons;
        summons.swap(_summons);
        for (ObjectGuid guid : summons)
            if (Creature* summon = ObjectAccessor::GetCreature(*me, guid))
                summon->DespawnOrUnsummon(victory ? 5000 : 0);
        me->DespawnOrUnsummon(victory ? 60000 : 0);
    }

    void JustSummoned(Creature* summon) override
    {
        _summons.Summon(summon);
    }

    void SummonedCreatureDespawn(Creature* summon) override
    {
        _summons.Despawn(summon);
    }

    void JustDied(Unit* /*killer*/) override
    {
        if (_leader && !_ended)
            EndBattle(false);
    }

    void UpdateAI(uint32 diff) override
    {
        using namespace GilneasBattle;

        _scheduler.Update(diff);

        if (_started && !_ended)
        {
            if (_marching || _finale)
                _battleMs += diff;
            if (_battleMs >= BattleTimeoutMs)
            {
                EndBattle(false);
                return;
            }

            if (_marching && !_finale)
            {
                if (_holding)
                {
                    _holdMs += diff;
                    if (HoldOver())
                        AdvanceCheckpoint();
                }
                else
                {
                    _legMs += diff;
                    if (_legMs >= LegTimeoutMs)
                    {
                        // Stall guard: path blocked or kept in combat for too long.
                        me->CombatStop(true);
                        Position const& pos = Checkpoints[_checkpoint].Pos;
                        me->NearTeleportTo(pos.GetPositionX(), pos.GetPositionY(), pos.GetPositionZ(), me->GetOrientation());
                        _scheduler.Schedule(1s, [this](TaskContext /*context*/) { ReachedCheckpoint(); });
                        _legMs = 0;
                    }
                }
            }
        }

        if (!UpdateVictim())
            return;

        // Liam's own shots (Legion's template spells for 38218; SmartAI/C++ AIs don't cast them by themselves).
        if (_shotMs <= diff)
        {
            Unit* victim = me->getVictim();
            if (victim && !me->HasUnitState(UNIT_STATE_CASTING))
            {
                if (_multiShotMs <= diff)
                {
                    DoCast(victim, SPELL_LIAM_MULTI_SHOT);
                    _multiShotMs = urand(9000, 14000);
                }
                else if (!me->IsWithinMeleeRange(victim))
                    DoCast(victim, SPELL_LIAM_SHOOT);
            }
            _shotMs = 2000;
        }
        else
            _shotMs -= diff;
        if (_multiShotMs > diff)
            _multiShotMs -= diff;
        else
            _multiShotMs = 0;

        DoMeleeAttackIfReady();
    }

private:
    TaskScheduler _scheduler;
    SummonList _summons;
    uint32 _shotMs = 2000;
    uint32 _multiShotMs = 6000;
    ObjectGuid _sylvanasGuid;
    ObjectGuid _gennGuid;
    ObjectGuid _crowleyGuid;
    uint32 _battleMs = 0;
    uint32 _legMs = 0;
    uint32 _holdMs = 0;
    uint8 _checkpoint = 0;
    bool _leader = false;
    bool _started = false;
    bool _marching = false;
    bool _holding = false;
    bool _finale = false;
    bool _ended = false;
    bool _allowDeath = false;
};

// Lady Sylvanas Windrunner 38469 (static, Greymane Court): cannot be killed; at 25% (or on Liam's time cap) she wails
// and the finale runs - only while the battle Liam is near, otherwise she just stays above 25%. Her spawn carries
// UNIT_FLAG_IMMUNE_TO_PC (sql 2026_11_14_91) and she is passive until the battle Liam reaches her. Legion's respawn does not restore
// per-spawn unit flags (Creature::Respawn calls UpdateEntry only for a changed entry), so Reset puts the flag back
// whenever no battle Liam is set.
struct npc_lady_sylvanas_gilneas : public ScriptedAI
{
    npc_lady_sylvanas_gilneas(Creature* creature) : ScriptedAI(creature) { }

    void Reset() override
    {
        Creature* liam = ObjectAccessor::GetCreature(*me, _liamGuid);
        bool battle = liam && liam->IsAlive();
        if (battle && _finale)
            return; // an evade during the finale: she leaves on Liam's schedule

        _finale = false;
        _requestFinale = false;
        me->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NON_ATTACKABLE);
        if (!battle)
        {
            // Legion's IMMUNE_TO_PC is one-way (Unit::_IsValidAttackTarget checks only a player attacker,
            // Creature::canStartAttack only IMMUNE_TO_NPC): without REACT_PASSIVE the level-88 queen would attack
            // players who walk to Lorna 38611, 26 yd away. She engages nobody until the battle Liam reaches her.
            _liamGuid.Clear();
            me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC);
            me->SetReactState(REACT_PASSIVE);
        }
        else
            me->SetReactState(REACT_AGGRESSIVE);
    }

    void SetGUID(ObjectGuid const& guid, int32 id) override
    {
        if (id == GilneasBattle::GUID_BATTLE_LIAM)
        {
            _liamGuid = guid;
            // Players join the fight once Liam arrives.
            me->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC);
            me->SetReactState(REACT_AGGRESSIVE);
        }
    }

    void DamageTaken(Unit* /*attacker*/, uint32& damage, DamageEffectType /*dmgType*/) override
    {
        if (_finale)
        {
            damage = 0;
            return;
        }

        if (!me->HealthBelowPctDamaged(25, damage))
            return;

        damage = 0;
        _requestFinale = true;  // handled in UpdateAI, not inside the damage callback
    }

    void DoAction(int32 const action) override
    {
        using namespace GilneasBattle;

        if (action != ACTION_START_FINALE || _finale)
            return;

        _finale = true;
        me->CombatStop(true);
        me->SetReactState(REACT_PASSIVE);
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NON_ATTACKABLE);
        Talk(SAY_SYLVANAS_ENOUGH);
        DoCastAOE(SPELL_BANSHEE_QUEENS_WAIL, true);
    }

    void UpdateAI(uint32 /*diff*/) override
    {
        if (_requestFinale && !_finale)
        {
            _requestFinale = false;
            if (Creature* liam = ObjectAccessor::GetCreature(*me, _liamGuid))
                if (liam->IsAlive() && liam->IsAIEnabled)
                    liam->AI()->DoAction(GilneasBattle::ACTION_START_FINALE);
        }

        if (_finale || !UpdateVictim())
            return;

        DoMeleeAttackIfReady();
    }

private:
    ObjectGuid _liamGuid;
    bool _finale = false;
    bool _requestFinale = false;
};

// Krennan Aranas 38553 (Livery Outpost): starts the battle, or sends late players to the army.
class npc_krennan_aranas_battle : public CreatureScript
{
public:
    npc_krennan_aranas_battle() : CreatureScript("npc_krennan_aranas_battle") { }

    struct npc_krennan_aranas_battleAI : public ScriptedAI
    {
        npc_krennan_aranas_battleAI(Creature* creature) : ScriptedAI(creature) { }

        Creature* GetBattleLiam() const
        {
            Creature* liam = ObjectAccessor::GetCreature(*me, _liamGuid);
            if (liam && liam->IsAlive() && liam->IsAIEnabled && liam->AI()->GetData(GilneasBattle::DATA_BATTLE_RUNNING))
                return liam;
            return nullptr;
        }

        uint32 GetData(uint32 type) const override
        {
            return type == GilneasBattle::DATA_BATTLE_RUNNING ? uint32(GetBattleLiam() != nullptr) : 0;
        }

        ObjectGuid GetGUID(int32 id) override
        {
            if (id == GilneasBattle::GUID_BATTLE_LIAM)
                if (Creature* liam = GetBattleLiam())
                    return liam->GetGUID();
            return ObjectGuid::Empty;
        }

        void DoAction(int32 const action) override
        {
            using namespace GilneasBattle;

            if (action == ACTION_START_BATTLE)
            {
                if (GetBattleLiam())
                    return;
                if (TempSummon* liam = me->SummonCreature(NPC_PRINCE_LIAM_BATTLE, LiamStartPos, TEMPSUMMON_MANUAL_DESPAWN))
                {
                    liam->SetPhaseMask(PHASEMASK_BATTLE, true);
                    _liamGuid = liam->GetGUID();
                    if (liam->IsAIEnabled)
                        liam->AI()->DoAction(ACTION_START_BATTLE);
                }
            }
            else if (action == ACTION_RESET_BATTLE)
            {
                if (Creature* liam = ObjectAccessor::GetCreature(*me, _liamGuid))
                    if (liam->IsAIEnabled)
                        liam->AI()->DoAction(ACTION_RESET_BATTLE);
                _liamGuid.Clear();
            }
        }

    private:
        ObjectGuid _liamGuid;
    };

    bool OnGossipHello(Player* player, Creature* creature) override
    {
        using namespace GilneasBattle;

        player->PlayerTalkClass->ClearMenus();
        if (creature->isQuestGiver())
            player->PrepareQuestMenu(creature->GetGUID());

        if (player->GetQuestStatus(QUEST_THE_BATTLE_FOR_GILNEAS_CITY) == QUEST_STATUS_INCOMPLETE)
        {
            bool running = creature->AI()->GetData(DATA_BATTLE_RUNNING) != 0;
            player->ADD_GOSSIP_ITEM_DB(GOSSIP_MENU_KRENNAN_BATTLE, 0, GOSSIP_SENDER_MAIN, running ? GOSSIP_ACTION_JOIN_BATTLE : GOSSIP_ACTION_START_BATTLE);
        }

        if (player->isGameMaster())
            player->ADD_GOSSIP_ITEM(GossipOptionNpc::None, "(GM) Reset the Battle for Gilneas City", GOSSIP_SENDER_MAIN, GOSSIP_ACTION_GM_RESET);

        player->SEND_GOSSIP_MENU(player->GetGossipTextId(creature), creature->GetGUID());
        return true;
    }

    bool OnGossipSelect(Player* player, Creature* creature, uint32 /*sender*/, uint32 action) override
    {
        using namespace GilneasBattle;

        player->PlayerTalkClass->ClearMenus();
        player->CLOSE_GOSSIP_MENU();

        switch (action)
        {
            case GOSSIP_ACTION_START_BATTLE:
                if (player->GetQuestStatus(QUEST_THE_BATTLE_FOR_GILNEAS_CITY) == QUEST_STATUS_INCOMPLETE)
                    creature->AI()->DoAction(ACTION_START_BATTLE);
                break;
            case GOSSIP_ACTION_JOIN_BATTLE:
                if (Creature* liam = ObjectAccessor::GetCreature(*creature, creature->AI()->GetGUID(GUID_BATTLE_LIAM)))
                    player->NearTeleportTo(liam->GetPositionX(), liam->GetPositionY(), liam->GetPositionZ(), liam->GetOrientation());
                break;
            case GOSSIP_ACTION_GM_RESET:
                if (player->isGameMaster())
                    creature->AI()->DoAction(ACTION_RESET_BATTLE);
                break;
            default:
                break;
        }
        return true;
    }

    CreatureAI* GetAI(Creature* creature) const override
    {
        return new npc_krennan_aranas_battleAI(creature);
    }
};

void AddSC_gilneas_battle()
{
    new npc_krennan_aranas_battle();
    RegisterCreatureAI(npc_prince_liam_greymane_battle);
    RegisterCreatureAI(npc_lady_sylvanas_gilneas);
}
