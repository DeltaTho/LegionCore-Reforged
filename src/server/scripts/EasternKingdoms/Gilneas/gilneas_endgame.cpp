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

// Gilneas: Keel Harbor and Endgame (the gunship).
//
// 26706 "Endgame" (Lorna Crowley 43727, Keel Harbor). Wowhead: "Jump on a Hippogryph when Tobias signals you and destroy
// the Horde Gunship. Requirements: Gunship destroyed". Wowpedia "Endgame (quest)" Notes: Tobias makes the party wait, then
// signals; a hippogryph carries the player to the gunship; Lorna's boarding party takes the deck, rappels down, takes the
// navigator prisoner, plants explosives in the furnace room; Korm Bonegrind appears; the ship blows up and the party escapes
// on wyverns.
//
// Ported from the LoA MoP core (zone_gilneas.cpp, the fork's #479 / #506 work and its follow-ups #1024, #1028, #1029, all
// smoke-tested there), which builds it on a static gunship (GO 800100) hanging above Keel Harbor instead of the retail
// moving transport: the hippogryph drops the player on the top deck, Lorna 43566 runs the boarding timeline, a top-deck rope
// takes the player to the rafters, Korm is released at the furnace beat, and the explosion (Korm's death, or 45 s after the
// furnace beat) puts every 26706 player on a wyvern (81779: summon + KILL_CREDIT 43729) that flies back to Keel Harbor.
// MoP's own port source is ShatterCore gilneas_chapter_4.cpp (cited per block in the MoP file).
//
// Legion differences: the hippogryph 43747 keeps Legion's sniffed spellclick 43747 -> 81877 (= TDB) instead of MoP's gossip,
// so Tobias' "wait" gate is a SpellScript on 81877 (spellclick casts before the AI's OnSpellClick); spline paths take
// G3D::Vector3; there is no personal text range, so the lines that must reach a player far below Lorna are whispered.

#include "ScriptMgr.h"
#include "ScriptedCreature.h"
#include "CreatureTextMgr.h"
#include "GameObject.h"
#include "Player.h"
#include "SpellScript.h"
#include "TaskScheduler.h"
#include "Vehicle.h"

namespace GilneasEndgame
{
    enum
    {
        QUEST_ENDGAME                   = 26706,
        NPC_TOBIAS_MISTMANTLE_ENDGAME   = 43749,
        NPC_FINALE_CREDIT               = 43729,
        NPC_KORM_BONEGRIND              = 43567,
        NPC_GUNSHIP_GRUNT               = 42141,
        NPC_WORGEN_WARRIOR_SHIP         = 43651,
        NPC_GILNEAN_SHARPSHOOTER        = 43703,
        NPC_GUNSHIP_NAVIGATOR           = 43767,

        SPELL_SUMMON_WYVERN_RIDE        = 81779,   // summon 43713 (SummonProperties 3038, vehicle) + KILL_CREDIT 43729

        SAY_TOBIAS_WAIT                 = 0,       // random waiting line
        SAY_TOBIAS_GO                   = 1,       // "Hop on a hippogryph, now's our chance!"
        SAY_TOBIAS_GO_2                 = 2,       // "Time to go!"

        SAY_LORNA_RAFTERS               = 0,       // "Secure the rafters!"
        SAY_LORNA_RAPPEL                = 1,       // "I want two sharpshooters to stay behind..."
        SAY_LORNA_HANDS_UP              = 2,       // "Hands up, greenskins!..."
        SAY_LORNA_DOWNSTAIRS            = 3,       // "The rest of you, follow me downstairs!"
        SAY_LORNA_FURNACE               = 4,       // "We've got the explosives in the furnace room..."
        SAY_LORNA_BIG_ORC               = 5,       // "That's... one big orc."
        SAY_LORNA_WYVERNS               = 6,       // "It's about to blow, jump on the Wyverns!"
        SAY_LORNA_ATTACK                = 7,       // "Attack!"
        SAY_NAVIGATOR_DABU              = 0,       // "Dabu?" (Orcish)

        DATA_TOBIAS_SIGNAL              = 1,
        GUID_TOBIAS_EARLY_CLICK         = 1,       // a player clicked a hippogryph before the signal

        POINT_OVER_GUNSHIP              = 1,
        POINT_HIPPOGRYPH_DEPART         = 2,
        POINT_WYVERN_LOOP               = 3,
        POINT_WYVERN_ESCAPE             = 4,
    };

    // Element 0 of each path is replaced by the current position (MoveSplineInit::Launch).
    G3D::Vector3 const OutboundPath[] =
    {
        { -1306.0f,  2133.04f,  13.08f  },
        { -1234.43f, 2227.21f,  46.465f },
        { -1153.69f, 2390.74f,  79.506f },
        { -1192.23f, 2675.32f, 121.651f },
        { -1371.0f,  3040.16f, 165.304f },
        { -1465.44f, 3254.44f, 190.387f },
    };

    // Drop point over the top deck (~13 yd fall onto z 178.6) and the hippogryph's departure.
    Position const HippogryphEjectPos = { -1465.15f, 3256.89f, 191.68f, 2.3074f };
    G3D::Vector3 const HippogryphDepartPath[] =
    {
        { -1465.44f, 3254.44f, 190.387f },
        { -1525.01f, 3322.89f, 105.88f },
        { -1566.10f, 3316.15f, 105.88f },
    };

    // Wyvern loop around the static ship, then the escape to Keel Harbor.
    G3D::Vector3 const WyvernLoopPath[] =
    {
        { -1508.77f, 3168.55f, 113.94f },
        { -1508.77f, 3168.55f, 113.94f },
        { -1528.32f, 3156.63f, 122.52f },
        { -1544.67f, 3169.84f, 123.02f },
        { -1586.64f, 3222.29f, 141.24f },
    };
    G3D::Vector3 const WyvernEscapePath[] =
    {
        { -1586.64f, 3222.29f, 141.24f },
        { -1315.28f, 2030.00f,  63.73f },
        { -1336.09f, 2097.85f,  14.60f },
        { -1336.09f, 2097.85f,   5.63f },
    };
    Position const WyvernEjectPos = { -1336.10f, 2097.88f, 13.87f, 1.8684f };

    // Rope-bottom marks on the mid ("rafters") level.
    Position const SquadMidLevelPos[] =
    {
        { -1454.60f, 3268.34f, 128.70f, 2.14f },
        { -1459.38f, 3265.42f, 128.49f, 2.14f },
        { -1483.42f, 3250.66f, 128.58f, 2.14f },
        { -1485.68f, 3251.26f, 128.67f, 2.14f },
    };

    bool IsOnEndgame(Player const* player)
    {
        return player->GetQuestStatus(QUEST_ENDGAME) == QUEST_STATUS_INCOMPLETE;
    }
}

// 43749 - Tobias Mistmantle at Keel Harbor: waits ~60 s (a waiting line every 20 s while a 26706 player is near), signals,
// and keeps the window open ~60 s.
struct npc_tobias_mistmantle_endgame : public ScriptedAI
{
    npc_tobias_mistmantle_endgame(Creature* creature) : ScriptedAI(creature) { }

    void Reset() override
    {
        _signal = false;
        _waitTicks = 0;
        _scheduler.CancelAll();
        ScheduleWait();
    }

    uint32 GetData(uint32 type) const override
    {
        return type == GilneasEndgame::DATA_TOBIAS_SIGNAL ? uint32(_signal) : 0;
    }

    // A click before the signal gets a waiting line, at most one per player every 10 s (spam-clicking spammed chat).
    void SetGUID(ObjectGuid const& guid, int32 id) override
    {
        if (id != GilneasEndgame::GUID_TOBIAS_EARLY_CLICK)
            return;

        uint32 const now = getMSTime();
        auto itr = _lastEarlyClick.find(guid);
        if (itr != _lastEarlyClick.end() && getMSTimeDiff(itr->second, now) < 10 * IN_MILLISECONDS)
            return;

        _lastEarlyClick[guid] = now;
        Talk(GilneasEndgame::SAY_TOBIAS_WAIT, guid);
    }

    void UpdateAI(uint32 diff) override
    {
        _scheduler.Update(diff);
    }

private:
    // The wait counts only while a 26706 player is near: three waiting lines 20 s apart, then the signal. With nobody on the
    // quest around, Tobias stays quiet and the count starts again when someone comes (no signals to an empty harbor).
    void ScheduleWait()
    {
        _waitTicks = 0;
        _scheduler.Schedule(20s, [this](TaskContext context)
        {
            if (!AnyQuestPlayerNear())
            {
                _waitTicks = 0;
                context.Repeat(20s);
                return;
            }

            Talk(GilneasEndgame::SAY_TOBIAS_WAIT);
            if (++_waitTicks < 3)
                context.Repeat(20s);
            else
                _scheduler.Schedule(1s, [this](TaskContext /*signal*/) { Signal(); });
        });
    }

    void Signal()
    {
        _signal = true;
        Talk(GilneasEndgame::SAY_TOBIAS_GO);
        _scheduler.Schedule(5s, [this](TaskContext /*context*/) { Talk(GilneasEndgame::SAY_TOBIAS_GO_2); });
        _scheduler.Schedule(60s, [this](TaskContext /*context*/)
        {
            _signal = false;
            ScheduleWait();
        });
    }

    bool AnyQuestPlayerNear() const
    {
        std::list<Player*> players;
        me->GetPlayerListInGrid(players, 40.0f);
        for (Player* player : players)
            if (GilneasEndgame::IsOnEndgame(player))
                return true;
        return false;
    }

    TaskScheduler _scheduler;
    bool _signal = false;
    uint8 _waitTicks = 0;
    std::unordered_map<ObjectGuid, uint32> _lastEarlyClick;
};

// 81877 - Summon Hippogryph (spellclick of the Keel Harbor hippogryphs 43747; conditions: 26706 taken).
// Before Tobias' signal the click does nothing and Tobias tells the player to wait (MoP's gossip gate, moved here because
// Legion casts the spellclick spell before the creature AI hears of the click).
class spell_gilneas_summon_hippogryph : public SpellScript
{
    PrepareSpellScript(spell_gilneas_summon_hippogryph);

    SpellCastResult CheckCast()
    {
        using namespace GilneasEndgame;

        Player* player = GetCaster()->ToPlayer();
        if (!player)
            return SPELL_CAST_OK;

        if (player->GetVehicle())
            return SPELL_FAILED_DONT_REPORT;

        if (Creature* tobias = player->FindNearestCreature(NPC_TOBIAS_MISTMANTLE_ENDGAME, 60.0f))
        {
            if (tobias->IsAIEnabled && !tobias->AI()->GetData(DATA_TOBIAS_SIGNAL))
            {
                tobias->AI()->SetGUID(player->GetGUID(), GUID_TOBIAS_EARLY_CLICK);
                return SPELL_FAILED_DONT_REPORT;
            }
        }

        return SPELL_CAST_OK;
    }

    void Register() override
    {
        OnCheckCast += SpellCheckCastFn(spell_gilneas_summon_hippogryph::CheckCast);
    }
};

// 43751 - Hippogryph (vehicle 641, summoned and ridden through 81877): flies the rider from Keel Harbor to the static
// gunship and drops them on its top deck.
struct npc_hippogryph : public ScriptedAI
{
    npc_hippogryph(Creature* creature) : ScriptedAI(creature) { }

    void Reset() override
    {
        me->SetReactState(REACT_PASSIVE);
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);
    }

    void AttackStart(Unit* /*who*/) override { }
    void EnterEvadeMode() override { }
    // Seat 7546 can control (VEHICLE_SEAT_FLAG_CAN_CONTROL): the rider charms the hippogryph, and the default
    // CreatureAI::OnCharmed would switch this AI off.
    void OnCharmed(bool /*apply*/) override { }

    void PassengerBoarded(Unit* who, int8 /*seatId*/, bool apply) override
    {
        using namespace GilneasEndgame;

        Player* player = who ? who->ToPlayer() : nullptr;
        if (!player)
            return;

        if (!apply)
        {
            if (!_landed)
                me->DespawnOrUnsummon(1000);
            return;
        }

        if (!IsOnEndgame(player))
        {
            _scheduler.Schedule(100ms, [this](TaskContext /*context*/)
            {
                if (Vehicle* kit = me->GetVehicleKit())
                    kit->RemoveAllPassengers();
                me->DespawnOrUnsummon(1000);
            });
            return;
        }

        _riderGuid = player->GetGUID();
        player->SetClientControl(me, false);
        me->SetCanFly(true);
        me->SetDisableGravity(true);
        me->SetSpeed(MOVE_RUN, 3.0f, true);
        me->SetSpeed(MOVE_FLIGHT, 3.0f, true);

        _scheduler.Schedule(1500ms, [this](TaskContext /*context*/)
        {
            me->GetMotionMaster()->MoveSmoothFlyPath(POINT_OVER_GUNSHIP, OutboundPath, std::extent<decltype(OutboundPath)>::value);
        });
    }

    void MovementInform(uint32 type, uint32 pointId) override
    {
        using namespace GilneasEndgame;

        if (type != EFFECT_MOTION_TYPE)
            return;

        if (pointId == POINT_OVER_GUNSHIP && !_landed)
        {
            _landed = true;
            // Eject and fly off outside this movement generator's finalize.
            _scheduler.Schedule(500ms, [this](TaskContext /*context*/)
            {
                Player* rider = ObjectAccessor::GetPlayer(*me, _riderGuid);
                if (Vehicle* kit = me->GetVehicleKit())
                    kit->RemoveAllPassengers();
                if (rider)
                    rider->NearTeleportTo(HippogryphEjectPos);
            });
            _scheduler.Schedule(1500ms, [this](TaskContext /*context*/)
            {
                me->GetMotionMaster()->MoveSmoothFlyPath(POINT_HIPPOGRYPH_DEPART, HippogryphDepartPath, std::extent<decltype(HippogryphDepartPath)>::value);
            });
            me->DespawnOrUnsummon(12000);
        }
        else if (pointId == POINT_HIPPOGRYPH_DEPART)
            me->DespawnOrUnsummon(1000);
    }

    void UpdateAI(uint32 diff) override
    {
        _scheduler.Update(diff);
    }

private:
    TaskScheduler _scheduler;
    ObjectGuid _riderGuid;
    bool _landed = false;
};

// 43566 - Lorna Crowley on the static gunship's top deck: the boarding timeline. Offsets from arming (a 26706 player within
// 40 yd of her), Korm Bonegrind 43567 is released at the furnace beat; his death, or the explosion 45 s later, launches the
// wyverns (81779 = credit + ride); the event re-arms 123 s later. Lorna stays out of the fight (template IMMUNE_TO_NPC, as
// TDB): the timeline lives in her AI, so she must not die. A player who comes back already at the furnace (relog, restart,
// reset) resumes at the furnace beat.
struct npc_lorna_crowley_endgame : public ScriptedAI
{
    enum
    {
        EVENT_ENDGAME_ATTACK = 1,
        EVENT_ENDGAME_RAFTERS,
        EVENT_ENDGAME_RAPPEL,
        EVENT_ENDGAME_DESCEND,
        EVENT_ENDGAME_HANDS_UP,
        EVENT_ENDGAME_DABU,
        EVENT_ENDGAME_DOWNSTAIRS,
        EVENT_ENDGAME_FURNACE,
        EVENT_ENDGAME_BIG_ORC,
        EVENT_ENDGAME_KORM_POLL,
        EVENT_ENDGAME_EXPLOSION,
        EVENT_ENDGAME_WYVERN_YELL,
        EVENT_ENDGAME_LAUNCH,
        EVENT_ENDGAME_RESET,
    };

    npc_lorna_crowley_endgame(Creature* creature) : ScriptedAI(creature) { }

    void Reset() override
    {
        // An evade must not restart a running boarding.
        if (_running)
            return;
        _events.Reset();
        _armTimer = 2000;
        _kormGuid.Clear();
        _abandonedPolls = 0;
    }

    void AttackStart(Unit* /*who*/) override { }
    void MoveInLineOfSight(Unit* /*who*/) override { }

    void UpdateAI(uint32 diff) override
    {
        using namespace GilneasEndgame;

        if (_armTimer <= diff)
        {
            _armTimer = 2000;
            if (!_kormReleased)
                SecureKorm();
            if (!_running)
            {
                if (HasEligiblePlayerNearby(40.0f))
                    Arm();
                else if (HasEligiblePlayerAtFurnace())
                    ArmAtFurnace();
            }
        }
        else
            _armTimer -= diff;

        _events.Update(diff);

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_ENDGAME_ATTACK:
                    Talk(SAY_LORNA_ATTACK);
                    EngageDeckWave(178.0f, 190.0f);
                    break;
                case EVENT_ENDGAME_RAFTERS:
                    Talk(SAY_LORNA_RAFTERS);
                    break;
                case EVENT_ENDGAME_RAPPEL:
                    Talk(SAY_LORNA_RAPPEL);
                    break;
                case EVENT_ENDGAME_DESCEND:
                    SquadDescend();
                    break;
                case EVENT_ENDGAME_HANDS_UP:
                    Talk(SAY_LORNA_HANDS_UP);
                    break;
                case EVENT_ENDGAME_DABU:
                    if (Creature* navigator = me->FindNearestCreature(NPC_GUNSHIP_NAVIGATOR, 100.0f))
                        SayToBoarders(navigator, SAY_NAVIGATOR_DABU);
                    break;
                case EVENT_ENDGAME_DOWNSTAIRS:
                    Talk(SAY_LORNA_DOWNSTAIRS);
                    break;
                case EVENT_ENDGAME_FURNACE:
                    SayToBoarders(me, SAY_LORNA_FURNACE);
                    ActivateKorm();
                    _events.ScheduleEvent(EVENT_ENDGAME_KORM_POLL, 2s);
                    _events.ScheduleEvent(EVENT_ENDGAME_EXPLOSION, 45s);
                    break;
                case EVENT_ENDGAME_BIG_ORC:
                    SayToBoarders(me, SAY_LORNA_BIG_ORC);
                    break;
                case EVENT_ENDGAME_KORM_POLL:
                    if (IsKormDead())
                        BeginEscape();
                    else
                    {
                        // After Korm kills the player (or evades) he goes home idle: release him again and send him at the
                        // nearest 26706 player within 60 yd, as at the furnace beat.
                        if (Creature* korm = ObjectAccessor::GetCreature(*me, _kormGuid))
                        {
                            if (korm->IsAlive() && !korm->isInCombat() && !korm->IsInEvadeMode())
                            {
                                korm->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC);
                                korm->SetReactState(REACT_AGGRESSIVE);
                                if (Player* target = korm->SelectNearestPlayer(60.0f))
                                    if (target->IsAlive() && IsOnEndgame(target) && korm->IsAIEnabled)
                                        korm->AI()->AttackStart(target);
                            }
                        }
                        // Nobody left to kill Korm for ~3 minutes: reset.
                        if (HasEligiblePlayerNearby(250.0f))
                            _abandonedPolls = 0;
                        else if (++_abandonedPolls >= 90)
                        {
                            ResetEvent();
                            break;
                        }
                        _events.ScheduleEvent(EVENT_ENDGAME_KORM_POLL, 2s);
                    }
                    break;
                case EVENT_ENDGAME_EXPLOSION:
                    BeginEscape();
                    break;
                case EVENT_ENDGAME_WYVERN_YELL:
                    Talk(SAY_LORNA_WYVERNS);
                    break;
                case EVENT_ENDGAME_LAUNCH:
                    LaunchWyverns();
                    break;
                case EVENT_ENDGAME_RESET:
                    ResetEvent();
                    break;
                default:
                    break;
            }
        }
    }

private:
    void Arm()
    {
        _running = true;
        _kormGuid.Clear();
        _events.Reset();

        _events.ScheduleEvent(EVENT_ENDGAME_ATTACK, 2100ms);
        _events.ScheduleEvent(EVENT_ENDGAME_RAFTERS, 63700ms);
        _events.ScheduleEvent(EVENT_ENDGAME_RAPPEL, 79900ms);
        _events.ScheduleEvent(EVENT_ENDGAME_DESCEND, 94000ms);
        _events.ScheduleEvent(EVENT_ENDGAME_HANDS_UP, 115600ms);
        _events.ScheduleEvent(EVENT_ENDGAME_DABU, 119600ms);
        _events.ScheduleEvent(EVENT_ENDGAME_DOWNSTAIRS, 126900ms);
        _events.ScheduleEvent(EVENT_ENDGAME_FURNACE, 172300ms);
        _events.ScheduleEvent(EVENT_ENDGAME_BIG_ORC, 183600ms);
    }

    void ArmAtFurnace()
    {
        _running = true;
        _kormGuid.Clear();
        _events.Reset();

        _events.ScheduleEvent(EVENT_ENDGAME_FURNACE, 2s);
        _events.ScheduleEvent(EVENT_ENDGAME_BIG_ORC, 13300ms);
    }

    bool HasEligiblePlayerAtFurnace() const
    {
        Creature* korm = me->FindNearestCreature(GilneasEndgame::NPC_KORM_BONEGRIND, 250.0f);
        if (!korm)
            return false;

        std::list<Player*> players;
        korm->GetPlayerListInGrid(players, 40.0f);
        for (Player* player : players)
            if (player->IsAlive() && GilneasEndgame::IsOnEndgame(player))
                return true;
        return false;
    }

    // Lorna stays on the top deck in this static version (retail: she leads the party down), and the Navigator sits 72 yd
    // from it: a say (40 yd) would not reach a player who followed the party down to Korm ~85 yd below. These lines go to
    // every 26706 player of the boarding (same 150 yd as LaunchWyverns) as a whisper, text and sound to that player only.
    void SayToBoarders(Creature* speaker, uint8 group)
    {
        std::list<Player*> players;
        me->GetPlayerListInGrid(players, 150.0f);
        for (Player* player : players)
            if (GilneasEndgame::IsOnEndgame(player))
                sCreatureTextMgr->SendChat(speaker, group, player->GetGUID(), CHAT_MSG_MONSTER_WHISPER, LANG_ADDON, TEXT_RANGE_NORMAL);
    }

    bool HasEligiblePlayerNearby(float range) const
    {
        std::list<Player*> players;
        me->GetPlayerListInGrid(players, range);
        for (Player* player : players)
            if (player->IsAlive() && GilneasEndgame::IsOnEndgame(player))
                return true;
        return false;
    }

    void GetSquad(std::list<Creature*>& squad, float radius) const
    {
        me->GetCreatureListWithEntryInGrid(squad, GilneasEndgame::NPC_WORGEN_WARRIOR_SHIP, radius);
        me->GetCreatureListWithEntryInGridAppend(squad, GilneasEndgame::NPC_GILNEAN_SHARPSHOOTER, radius);
    }

    Creature* FindNearestGruntInBand(WorldObject* from, float minZ, float maxZ) const
    {
        Creature* nearest = nullptr;
        std::list<Creature*> grunts;
        me->GetCreatureListWithEntryInGrid(grunts, GilneasEndgame::NPC_GUNSHIP_GRUNT, 120.0f);
        for (Creature* grunt : grunts)
        {
            if (!grunt->IsAlive() || grunt->GetPositionZ() < minZ || grunt->GetPositionZ() > maxZ)
                continue;
            if (!nearest || from->GetExactDist(grunt) < from->GetExactDist(nearest))
                nearest = grunt;
        }
        return nearest;
    }

    // The boarding party on the top deck attacks the grunts there (Lorna herself stays out).
    void EngageDeckWave(float minZ, float maxZ)
    {
        std::list<Creature*> squad;
        GetSquad(squad, 50.0f);
        for (Creature* member : squad)
        {
            if (!member->IsAlive() || member->isInCombat() || member->GetPositionZ() < minZ || !member->IsAIEnabled)
                continue;
            if (Creature* grunt = FindNearestGruntInBand(member, minZ, maxZ))
                member->AI()->AttackStart(grunt);
        }
    }

    // Cosmetic rappel: up to four warriors from the top deck to the rope-bottom marks on the rafters.
    void SquadDescend()
    {
        using namespace GilneasEndgame;

        std::list<Creature*> warriors;
        me->GetCreatureListWithEntryInGrid(warriors, NPC_WORGEN_WARRIOR_SHIP, 60.0f);
        size_t slot = 0;
        for (Creature* warrior : warriors)
        {
            if (slot >= std::extent<decltype(SquadMidLevelPos)>::value)
                break;
            if (!warrior->IsAlive() || warrior->GetPositionZ() < 170.0f)
                continue;

            warrior->AttackStop();
            warrior->CombatStop(true);
            warrior->NearTeleportTo(SquadMidLevelPos[slot]);
            if (Creature* grunt = FindNearestGruntInBand(warrior, 120.0f, 140.0f))
                if (warrior->IsAIEnabled)
                    warrior->AI()->AttackStart(grunt);
            ++slot;
        }
    }

    // Korm's template (unit_flags 768) keeps him IMMUNE_TO_PC|IMMUNE_TO_NPC until this beat; a respawn restores it. Only the
    // player is released ("Korm Bonegrind appears! Finish him off.", Wowpedia): he keeps IMMUNE_TO_NPC, so the squad on the
    // decks can't pull him out of the furnace room (the ship has no navmesh), and he waits there for a player.
    void ActivateKorm()
    {
        if (Creature* korm = me->FindNearestCreature(GilneasEndgame::NPC_KORM_BONEGRIND, 250.0f))
        {
            _kormGuid = korm->GetGUID();
            _kormReleased = true;
            korm->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC);
            korm->SetReactState(REACT_AGGRESSIVE);
            Player* target = korm->SelectNearestPlayer(60.0f);
            if (target && korm->IsAIEnabled)
                korm->AI()->AttackStart(target);
        }
        else
            TC_LOG_ERROR("scripts", "Gilneas Endgame: no live Korm Bonegrind %u within 250 yd of Lorna at the furnace beat", uint32(GilneasEndgame::NPC_KORM_BONEGRIND));
    }

    bool IsKormDead()
    {
        if (_kormGuid.IsEmpty())
        {
            if (Creature* korm = me->FindNearestCreature(GilneasEndgame::NPC_KORM_BONEGRIND, 250.0f))
            {
                _kormGuid = korm->GetGUID();
                return !korm->IsAlive();
            }
            return true; // already killed and not yet respawned
        }

        Creature* korm = ObjectAccessor::GetCreature(*me, _kormGuid);
        return !korm || !korm->IsAlive();
    }

    // The explosives go off on the ship's own clock: Korm (elite, 30x health) is sized for the boarding party that fights
    // beside the player on retail, and a quest-level player alone can't kill him (MoP smoke test). Wowpedia "Korm
    // Bonegrind": "If he does not spawn, the event will eventually go on". His death brings the escape forward; otherwise
    // it starts 45 s after the furnace beat, when "hold them off" is over.
    void BeginEscape()
    {
        // The ship blows: a Korm still alive goes back to waiting, immune, at once (not 2 min later at the reset).
        _kormReleased = false;
        SecureKorm();
        _events.CancelEvent(EVENT_ENDGAME_KORM_POLL);
        _events.CancelEvent(EVENT_ENDGAME_EXPLOSION);
        _abandonedPolls = 0;
        _events.ScheduleEvent(EVENT_ENDGAME_WYVERN_YELL, 750ms);
        _events.ScheduleEvent(EVENT_ENDGAME_LAUNCH, 3200ms);
        _events.ScheduleEvent(EVENT_ENDGAME_RESET, 123s);
    }

    // Korm waits immune in the furnace room except between the furnace beat and the explosion. Legion's respawn does not
    // restore the template's unit_flags (768), so a Korm who died and respawned comes back attackable: checked every 2 s.
    void SecureKorm()
    {
        Creature* korm = me->FindNearestCreature(GilneasEndgame::NPC_KORM_BONEGRIND, 250.0f);
        if (!korm || korm->HasFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC))
            return;

        korm->AttackStop();
        korm->CombatStop(true);
        korm->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);
        Position const home = korm->GetHomePosition();
        if (korm->GetExactDist(&home) > 5.0f)
            korm->NearTeleportTo(home);
    }

    // 81779 gives the credit, summons the wyvern and seats the caster.
    void LaunchWyverns()
    {
        using namespace GilneasEndgame;

        std::list<Player*> players;
        me->GetPlayerListInGrid(players, 150.0f);
        for (Player* player : players)
        {
            if (!player->IsAlive() || !IsOnEndgame(player))
                continue;

            if (!player->GetVehicle())
                player->CastSpell(player, SPELL_SUMMON_WYVERN_RIDE, true);
            else
                player->KilledMonsterCredit(NPC_FINALE_CREDIT);
        }
    }

    void ResetEvent()
    {
        _kormReleased = false;
        SecureKorm();

        std::list<Creature*> squad;
        GetSquad(squad, 250.0f);
        for (Creature* member : squad)
        {
            if (!member->IsAlive())
                continue;
            member->AttackStop();
            member->CombatStop(true);
            member->NearTeleportTo(member->GetHomePosition());
        }

        _events.Reset();
        _kormGuid.Clear();
        _abandonedPolls = 0;
        _running = false; // grunts and Korm come back through their respawn timers
    }

    EventMap _events;
    bool _running = false;
    bool _kormReleased = false;
    uint32 _armTimer = 2000;
    uint32 _abandonedPolls = 0;
    ObjectGuid _kormGuid;
};

// 204428 - Rope (the two ropes on the static gunship's top deck): the player's way down. Lorna yells "Everyone else, use
// the ropes to rappel down". In the ship's collision model the top deck (z 178.6) has no walkable link to the rafters
// (z ~128.5), which reach the furnace room (Korm, z 105.4) by a ramp, and the DB2 rope chain (81425 -> 81422 / 81992) has
// no rope-vehicle movement in any source. The click moves the player to the rope-bottom mark under that rope.
class go_gilneas_gunship_rope : public GameObjectScript
{
public:
    go_gilneas_gunship_rope() : GameObjectScript("go_gilneas_gunship_rope") { }

    bool OnGossipHello(Player* player, GameObject* go) override
    {
        using namespace GilneasEndgame;

        if (go->GetMapId() != 654 || go->GetPositionZ() < 170.0f)
            return false; // not a top-deck rope of the static gunship: default use

        if (!player->IsAlive() || player->GetVehicle())
            return true;

        Position const* bottom = nullptr;
        for (Position const& pos : SquadMidLevelPos)
            if (!bottom || go->GetExactDist2dSq(&pos) < go->GetExactDist2dSq(bottom))
                bottom = &pos;

        player->NearTeleportTo(bottom->GetPositionX(), bottom->GetPositionY(), bottom->GetPositionZ() + 0.5f, bottom->GetOrientation());
        return true;
    }
};

// 43713 - Wyvern (vehicle 983, summoned and ridden through 81779): a loop off the ship, then the escape to Keel Harbor.
struct npc_wyvern_endgame : public ScriptedAI
{
    npc_wyvern_endgame(Creature* creature) : ScriptedAI(creature) { }

    void Reset() override
    {
        me->SetReactState(REACT_PASSIVE);
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);
    }

    void AttackStart(Unit* /*who*/) override { }
    void EnterEvadeMode() override { }
    // Seat 8258 can control: keep this AI when the rider charms the wyvern.
    void OnCharmed(bool /*apply*/) override { }

    void PassengerBoarded(Unit* who, int8 /*seatId*/, bool apply) override
    {
        using namespace GilneasEndgame;

        Player* player = who ? who->ToPlayer() : nullptr;
        if (!player)
            return;

        if (!apply)
        {
            if (!_arrived)
                me->DespawnOrUnsummon(2000);
            return;
        }

        if (!_riderGuid.IsEmpty())
            return;

        _riderGuid = player->GetGUID();
        player->SetClientControl(me, false);
        me->SetCanFly(true);
        me->SetDisableGravity(true);
        me->SetSpeed(MOVE_RUN, 16.0f / 7.0f, true);
        me->SetSpeed(MOVE_FLIGHT, 16.0f / 7.0f, true);

        _scheduler.Schedule(2s, [this](TaskContext /*context*/)
        {
            me->GetMotionMaster()->MoveSmoothFlyPath(POINT_WYVERN_LOOP, WyvernLoopPath, std::extent<decltype(WyvernLoopPath)>::value);
        });
    }

    void MovementInform(uint32 type, uint32 pointId) override
    {
        using namespace GilneasEndgame;

        if (type != EFFECT_MOTION_TYPE)
            return;

        if (pointId == POINT_WYVERN_LOOP)
        {
            me->SetSpeed(MOVE_RUN, 24.0f / 7.0f, true);
            me->SetSpeed(MOVE_FLIGHT, 24.0f / 7.0f, true);
            // Start the next spline outside this movement generator's finalize.
            _scheduler.Schedule(100ms, [this](TaskContext /*context*/)
            {
                me->GetMotionMaster()->MoveSmoothFlyPath(POINT_WYVERN_ESCAPE, WyvernEscapePath, std::extent<decltype(WyvernEscapePath)>::value);
            });
        }
        else if (pointId == POINT_WYVERN_ESCAPE && !_arrived)
        {
            _arrived = true;
            _scheduler.Schedule(500ms, [this](TaskContext /*context*/)
            {
                Player* rider = ObjectAccessor::GetPlayer(*me, _riderGuid);
                if (Vehicle* kit = me->GetVehicleKit())
                    kit->RemoveAllPassengers();
                if (rider)
                    rider->NearTeleportTo(WyvernEjectPos);
                me->DespawnOrUnsummon(2000);
            });
        }
    }

    void UpdateAI(uint32 diff) override
    {
        _scheduler.Update(diff);
    }

private:
    TaskScheduler _scheduler;
    ObjectGuid _riderGuid;
    bool _arrived = false;
};

// A player who abandons 26706 on the static gunship loses its phase (74096) at once: the ship vanishes for them and they
// would fall ~180 yd into the sea (the hull exists only for players on the quest). They are set down at Keel Harbor,
// where the wyvern lands, instead. A rider on a hippogryph or wyvern is left alone (the mount carries on and despawns).
class player_gilneas_endgame_abandon : public PlayerScript
{
public:
    player_gilneas_endgame_abandon() : PlayerScript("player_gilneas_endgame_abandon") { }

    void OnQuestAbandon(Player* player, Quest const* quest) override
    {
        using namespace GilneasEndgame;

        if (quest->GetQuestId() != QUEST_ENDGAME || player->GetMapId() != 654 || player->GetVehicle())
            return;

        // the static ship (GO 800100 at -1465.76 3251.48 z 93.8): decks from z ~100 to ~185
        if (player->GetPositionZ() < 90.0f || player->GetExactDist2d(-1465.76f, 3251.48f) > 110.0f)
            return;

        player->NearTeleportTo(WyvernEjectPos);
    }
};

void AddSC_gilneas_endgame()
{
    new player_gilneas_endgame_abandon();
    RegisterCreatureAI(npc_tobias_mistmantle_endgame);
    RegisterSpellScript(spell_gilneas_summon_hippogryph);
    RegisterCreatureAI(npc_hippogryph);
    RegisterCreatureAI(npc_lorna_crowley_endgame);
    new go_gilneas_gunship_rope();
    RegisterCreatureAI(npc_wyvern_endgame);
}
