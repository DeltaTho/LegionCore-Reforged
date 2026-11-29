/*
 * Copyright (C) 2008-2012 TrinityCore <http://www.trinitycore.org/>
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

#include "ScriptMgr.h"
#include "ScriptedCreature.h"
#include "SpellScript.h"
#include <set>

/*######
## Lazy Peons (37446; 25134 for characters who still hold it)
## npc_lazy_peon
######*/

enum LazyPeon
{
    SAY_PEON_AWOKEN             = 0,       // creature_text 10556 group 0: four lines, Sound 7514
    QUEST_LAZY_PEONS            = 37446,   // the 7.x quest Foreman Thazz'ril offers
    QUEST_LAZY_PEONS_OLD        = 25134,   // retired in 6.x/7.x; still credited for characters who have it in the log
    SPELL_PEON_SLEEPING         = 17743,   // root + sleep visual; 120 s in the DB2, kept on for as long as he sleeps
    SPELL_AWAKEN_PEON           = 19938,   // Foreman's Blackjack; Spell::CheckCast only lets it hit a peon with 17743
    GO_LUMBERPILE               = 175784,

    POINT_PEON_PILE             = 1,
    POINT_PEON_HOME             = 2,

    EVENT_PEON_STOP_WORK        = 1,
    EVENT_PEON_PILE_TIMEOUT,
    EVENT_PEON_HOME_TIMEOUT,
    EVENT_PEON_KEEP_ASLEEP
};

// 10556 - Lazy Peon
// Sourced: the peons sleep under the valley's trees; the Foreman's Blackjack wakes one (credit, one of four lines with the
// "boink" Sound 7514: TDB 4.4.2 / 12.1.0 creature_text), he goes back to work at the wood pile and falls asleep again about
// 1 min 20 s after the wake (Wowhead 2009-08-08 "they go to sleep 1min and 20secs after you wake them up"; wiki "a minute or
// two"). An awake peon cannot be hit ("wait for him to fall asleep", 2014-03-31; Spell.cpp's 17743 check).
// Ours (as MoP 5.4.8 c4a0c9c7): he walks (not runs) to the nearest pile within 20 yd, chops there for 80 s, walks back and
// sleeps at his spawn; without a pile he chops where he stands. A peon nobody wakes stays asleep (the old script woke every
// peon for 180 s of every 300). 17743 lasts 120 s in the DB2: the script keeps it on while he sleeps.
class npc_lazy_peon : public CreatureScript
{
public:
    npc_lazy_peon() : CreatureScript("npc_lazy_peon") {}

    CreatureAI* GetAI(Creature* creature) const override
    {
        return new npc_lazy_peonAI(creature);
    }

    struct npc_lazy_peonAI : public ScriptedAI
    {
        enum class PeonState { Asleep, ToPile, Chopping, ToHome, Fighting };

        npc_lazy_peonAI(Creature* creature) : ScriptedAI(creature), _state(PeonState::Asleep), _wakeTime(0) {}

        // Spawn (InitializeAI), respawn (JustRespawned) and an evade (CreatureAI::EnterEvadeMode calls Reset after
        // MoveTargetedHome, with UNIT_STATE_EVADE set: he falls asleep in JustReachedHome)
        void Reset() override
        {
            _events.Reset();
            me->SetUInt32Value(UNIT_FIELD_EMOTE_STATE, EMOTE_ONESHOT_NONE);

            if (me->HasUnitState(UNIT_STATE_EVADE))
                _state = PeonState::ToHome;
            else
                FallAsleep();
        }

        void SpellHit(Unit* caster, SpellInfo const* spell) override
        {
            if (spell->Id != SPELL_AWAKEN_PEON || !caster)
                return;

            Player* player = caster->ToPlayer();
            if (!player || (player->GetQuestStatus(QUEST_LAZY_PEONS) != QUEST_STATUS_INCOMPLETE
                && player->GetQuestStatus(QUEST_LAZY_PEONS_OLD) != QUEST_STATUS_INCOMPLETE))
                return;

            // A sleeping peon wakes and credits. A second player's Blackjack that passed CheckCast while he still slept (hits
            // landing within 1 s of the wake) credits that player too (ours); later hits on the awake peon cannot be cast
            if (_state == PeonState::Asleep)
            {
                _wakeTime = getMSTime();
                _wokenBy.clear();
            }
            else if ((_state != PeonState::ToPile && _state != PeonState::Chopping) || getMSTimeDiff(_wakeTime, getMSTime()) > 1000)
                return;

            if (!_wokenBy.insert(player->GetGUID()).second)
                return;

            // The objective is creature 10556 in both quests: one credit counts for whichever the player holds
            player->KilledMonsterCredit(me->GetEntry(), me->GetGUID());
            Talk(SAY_PEON_AWOKEN, player->GetGUID());

            if (_state == PeonState::Asleep)
            {
                me->RemoveAurasDueToSpell(SPELL_PEON_SLEEPING);
                GoToPile();
            }
        }

        void MovementInform(uint32 type, uint32 pointId) override
        {
            if (type != POINT_MOTION_TYPE)
                return;

            if (pointId == POINT_PEON_PILE && _state == PeonState::ToPile)
                StartChopping();
            else if (pointId == POINT_PEON_HOME && _state == PeonState::ToHome)
                FallAsleep();
        }

        // Attacked (an Alliance player: faction 29): he wakes and fights back
        void EnterCombat(Unit* /*who*/) override
        {
            _state = PeonState::Fighting;
            _events.Reset();
            me->SetUInt32Value(UNIT_FIELD_EMOTE_STATE, EMOTE_ONESHOT_NONE);
            me->RemoveAurasDueToSpell(SPELL_PEON_SLEEPING);
        }

        // The default evade walks him home (the template addon carries no 17743, so nothing roots him on the way)
        void JustReachedHome() override
        {
            FallAsleep();
        }

        void UpdateAI(uint32 diff) override
        {
            _events.Update(diff);
            while (uint32 eventId = _events.ExecuteEvent())
            {
                switch (eventId)
                {
                    case EVENT_PEON_PILE_TIMEOUT:
                        // No way to the pile: work where he is
                        if (_state == PeonState::ToPile)
                            StartChopping();
                        break;
                    case EVENT_PEON_STOP_WORK:
                        if (_state == PeonState::Chopping)
                            GoHome();
                        break;
                    case EVENT_PEON_HOME_TIMEOUT:
                        if (_state == PeonState::ToHome)
                        {
                            me->NearTeleportTo(me->GetHomePosition());
                            FallAsleep();
                        }
                        break;
                    case EVENT_PEON_KEEP_ASLEEP:
                        KeepAsleep();
                        _events.ScheduleEvent(EVENT_PEON_KEEP_ASLEEP, 5000);
                        break;
                    default:
                        break;
                }
            }

            if (!UpdateVictim())
                return;

            DoMeleeAttackIfReady();
        }

    private:
        void FallAsleep()
        {
            _state = PeonState::Asleep;
            _events.Reset();
            me->SetUInt32Value(UNIT_FIELD_EMOTE_STATE, EMOTE_ONESHOT_NONE);

            // At creation Reset runs before the peon is in the world: the first KEEP_ASLEEP puts the aura on
            if (me->IsInWorld())
            {
                if (me->GetHomePosition().GetExactDist2d(*me) < 1.0f)
                    me->SetFacingTo(me->GetHomePosition().GetOrientation());
                KeepAsleep();
            }

            _events.ScheduleEvent(EVENT_PEON_KEEP_ASLEEP, me->IsInWorld() ? 5000 : 1000);
        }

        // The sleep aura on, without its 120 s end: an untouched peon stays asleep
        void KeepAsleep()
        {
            if (_state != PeonState::Asleep || me->isInCombat() || !me->IsAlive())
                return;

            Aura* sleep = me->GetAura(SPELL_PEON_SLEEPING);
            if (!sleep)
                sleep = me->AddAura(SPELL_PEON_SLEEPING, me);
            if (sleep && sleep->GetMaxDuration() != -1)
            {
                sleep->SetMaxDuration(-1);
                sleep->SetDuration(-1);
            }
        }

        void GoToPile()
        {
            _events.Reset();
            _state = PeonState::ToPile;
            me->SetWalk(true);

            if (GameObject* pile = me->FindNearestGameObject(GO_LUMBERPILE, 20.0f))
            {
                _pileGUID = pile->GetGUID();
                // Beside the pile, on the side he comes from
                float angle = pile->GetAngle(me);
                me->GetMotionMaster()->MovePoint(POINT_PEON_PILE, pile->GetPositionX() + 1.5f * std::cos(angle),
                    pile->GetPositionY() + 1.5f * std::sin(angle), pile->GetPositionZ());
                _events.ScheduleEvent(EVENT_PEON_PILE_TIMEOUT, 20000);
            }
            else
            {
                _pileGUID.Clear();
                StartChopping();
            }
        }

        void StartChopping()
        {
            _events.Reset();
            _state = PeonState::Chopping;
            me->StopMoving();

            if (GameObject* pile = ObjectAccessor::GetGameObject(*me, _pileGUID))
                me->SetFacingToObject(pile);

            // The looping chop (emote state 234), set once: the old script sent the one-shot chop on every AI tick, asleep or not
            me->SetUInt32Value(UNIT_FIELD_EMOTE_STATE, EMOTE_STATE_WORK_CHOPWOOD);
            _events.ScheduleEvent(EVENT_PEON_STOP_WORK, 80000);
        }

        void GoHome()
        {
            _events.Reset();
            _state = PeonState::ToHome;
            me->SetUInt32Value(UNIT_FIELD_EMOTE_STATE, EMOTE_ONESHOT_NONE);

            if (me->GetHomePosition().GetExactDist2d(*me) < 1.0f)
            {
                FallAsleep();
                return;
            }

            me->SetWalk(true);
            me->GetMotionMaster()->MovePoint(POINT_PEON_HOME, me->GetHomePosition());
            _events.ScheduleEvent(EVENT_PEON_HOME_TIMEOUT, 30000);
        }

        EventMap _events;
        ObjectGuid _pileGUID;
        PeonState _state;
        uint32 _wakeTime;
        std::set<ObjectGuid> _wokenBy;
    };
};

enum VoodooSpells
{
    SPELL_BREW      = 16712, // Special Brew
    SPELL_GHOSTLY   = 16713, // Ghostly
    SPELL_HEX1      = 16707, // Hex
    SPELL_HEX2      = 16708, // Hex
    SPELL_HEX3      = 16709, // Hex
    SPELL_GROW      = 16711, // Grow
    SPELL_LAUNCH    = 16716, // Launch (Whee!)
};

// 17009
class spell_voodoo : public SpellScriptLoader
{
    public:
        spell_voodoo() : SpellScriptLoader("spell_voodoo") {}

        class spell_voodoo_SpellScript : public SpellScript
        {
            PrepareSpellScript(spell_voodoo_SpellScript);

            bool Validate(SpellInfo const* /*spell*/) override
            {
                if (!sSpellMgr->GetSpellInfo(SPELL_BREW) || !sSpellMgr->GetSpellInfo(SPELL_GHOSTLY) ||
                    !sSpellMgr->GetSpellInfo(SPELL_HEX1) || !sSpellMgr->GetSpellInfo(SPELL_HEX2) ||
                    !sSpellMgr->GetSpellInfo(SPELL_HEX3) || !sSpellMgr->GetSpellInfo(SPELL_GROW) ||
                    !sSpellMgr->GetSpellInfo(SPELL_LAUNCH))
                    return false;
                return true;
            }

            void HandleDummy(SpellEffIndex /*effIndex*/)
            {
                uint32 spellid = RAND(SPELL_BREW, SPELL_GHOSTLY, RAND(SPELL_HEX1, SPELL_HEX2, SPELL_HEX3), SPELL_GROW, SPELL_LAUNCH);
                if (Unit* target = GetHitUnit())
                    GetCaster()->CastSpell(target, spellid, false);
            }

            void Register() override
            {
                OnEffectHitTarget += SpellEffectFn(spell_voodoo_SpellScript::HandleDummy, EFFECT_0, SPELL_EFFECT_DUMMY);
            }
        };

        SpellScript* GetSpellScript() const
        {
            return new spell_voodoo_SpellScript();
        }
};

class npc_100874_illidari_enforcer_dh_questline : public CreatureScript
{
public:
    npc_100874_illidari_enforcer_dh_questline() : CreatureScript("npc_100874_illidari_enforcer_dh_questline") { }

    struct npc_100874_illidari_enforcer_dh_questlineAI : ScriptedAI
    {
        npc_100874_illidari_enforcer_dh_questlineAI(Creature* creature) : ScriptedAI(creature) {}

        EventMap events;

        void Reset() override
        {
            events.RescheduleEvent(EVENT_1, 2000);
        }

        void UpdateAI(uint32 diff) override
        {
            events.Update(diff);

            if (uint32 eventId = events.ExecuteEvent())
            {
                switch (eventId)
                {
                case EVENT_1:
                    events.ScheduleEvent(EVENT_1, 2000);

                    std::list<Player*> list;
                    me->GetPlayerListInGrid(list, 20.0f);
                    for (Player* player : list)
                        if (player->HasAura(188501) && player->GetQuestStatus(40982) == QUEST_STATUS_INCOMPLETE)
                            player->KilledMonsterCredit(102563);

                    break;
                }
            }
        }
    };

    CreatureAI* GetAI(Creature* creature) const override
    {
        return new npc_100874_illidari_enforcer_dh_questlineAI(creature);
    }
};

void AddSC_durotar()
{
    new npc_lazy_peon();
    new spell_voodoo();
    new npc_100874_illidari_enforcer_dh_questline();
}
