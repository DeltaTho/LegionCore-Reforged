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

// Burning Steppes: Flamestar Post, Chiselgrip and the zone-wide events (golem training).
// Research: internal notes A-flamestar-post-to-chiselgrip.md (rows A21/A22, event brief E-A1),
// coders\AG-flamestar-post-chiselgrip-and-zone-wide.md.

#include "ScriptMgr.h"
#include "ScriptedCreature.h"
#include "ObjectAccessor.h"
#include "Player.h"
#include "MotionMaster.h"
#include "GossipDef.h"
#include "ThreatManager.h"
#include "World.h"

/*######
## Golem Training 28227: Chiseled Golem 48037
######*/

// Sourced (warcraft.wiki.gg 28227 notes; Wowhead 2010-11-26 [+23], 2010-11-27 [+18] and its reply [+2], 2010-12-18 [+15]):
// "I'm here to help you with your combat training, golem." turns the golem hostile; at its first defeat it says a defeat line,
// repairs itself and learns Heave; at the second it repairs again and learns Flame Blast; at the third it says "Training level
// sufficient. Returning to guard duty. Thank you." and leaves. Four golems are needed; several at once credit correctly; a golem
// left in a training fight (it leashed) turns friendly and is gone.
// Ours (as MoP dd587b8f / 7ce63bf2): the text grouping (0 first defeat, 1 after each repair, 2 second defeat, 3 the end), the 5 s
// repair, Heave every 10.5 s from the first defeat and Flame Blast every 12-15 s from the second (both 2 s after the repair),
// despawn 4 s after the credit, despawn when the fight is left, a golem fights only its trainee. Well-Honed / Battle-Ready
// (180 s auras) are put back before a cast if they ran out: Heave and Flame Blast need them as caster auras
// (SpellAuraRestrictions 943 / 944); the defeat count, not the auras, decides the stage.
// Before (Legion SmartAI, replaced): an option "Start" with no text, one fight with Heave at 90/70 % and Flame Blast at 40/20 %,
// a random line at 5 % that could be "Self-training complete!", credit, friendly again; no repair, no despawn; aggressive while
// training, so it could pull passers-by, and a second player could select the option again.
enum GolemTraining
{
    QUEST_GOLEM_TRAINING            = 28227,
    MENU_GOLEM_TRAINING             = 12381,    // option 0 "I'm here to help you with your combat training, golem." (BroadcastText 48291)

    SPELL_WELL_HONED                = 89352,    // first defeat; Heave needs it
    SPELL_BATTLE_READY              = 89353,    // second defeat; Flame Blast needs it
    SPELL_PERFECTLY_TUNED           = 89355,    // third defeat
    SPELL_HEAVE                     = 91314,
    SPELL_FLAME_BLAST               = 91313,

    FACTION_GOLEM_IDLE              = 1474,     // template faction (neutral)
    FACTION_GOLEM_TRAINING          = 14,       // Legion's training faction (hostile to players only: EnemyGroup 1)

    TALK_DEFEAT_FIRST               = 0,        // 48288 / 48289
    TALK_REPAIRED                   = 1,        // 48294 "Self-training complete!"
    TALK_DEFEAT_SECOND              = 2,        // 48287 / 48286
    TALK_TRAINED                    = 3,        // 48295 "Training level sufficient. Returning to guard duty. Thank you."

    EVENT_GOLEM_REPAIRED            = 1,
    EVENT_GOLEM_HEAVE,
    EVENT_GOLEM_FLAME_BLAST,

    GOLEM_REPAIR_TIME               = 5000,
    GOLEM_DESPAWN_AFTER_CREDIT      = 4000,
    GOLEM_IDLE_EVADE_AFTER          = 10000,    // an idle golem nobody hits for this long leaves combat (ours)
};

struct npc_burning_steppes_chiseled_golem : public ScriptedAI
{
    npc_burning_steppes_chiseled_golem(Creature* creature) : ScriptedAI(creature) { }

    // Spawn, respawn and every evade end here; an evade while training despawns instead (EnterEvadeMode), so a golem is idle
    // and friendly whenever this runs.
    void Reset() override
    {
        _events.Reset();
        _trainee.Clear();
        _defeats = 0;
        _idleSinceHit = 0;
        _repairing = false;
        _done = false;
        me->setFaction(FACTION_GOLEM_IDLE);
        me->SetReactState(REACT_PASSIVE);
    }

    // WorldSession::HandleGossipSelectOption calls this before the menu check, so the quest state and the menu are checked
    // here as well as by the option's condition (15/12381/0 QUESTTAKEN 28227).
    void sGossipSelect(Player* player, uint32 menuId, uint32 gossipListId) override
    {
        if (menuId != MENU_GOLEM_TRAINING || gossipListId != 0)
            return;

        player->PlayerTalkClass->SendCloseGossip();

        // One trainee per golem: a golem already training (or done, or leaving) ignores a second player
        if (!_trainee.IsEmpty() || _done || !me->IsAlive() || player->GetQuestStatus(QUEST_GOLEM_TRAINING) != QUEST_STATUS_INCOMPLETE)
            return;

        _trainee = player->GetGUID();
        me->setFaction(FACTION_GOLEM_TRAINING);
        me->SetReactState(REACT_PASSIVE);   // passive keeps the victim it is given and never picks another (CreatureAI::UpdateVictim)
        AttackStart(player);
    }

    void DamageTaken(Unit* attacker, uint32& damage, DamageEffectType /*dmgType*/) override
    {
        if (_trainee.IsEmpty())
            _idleSinceHit = 0;

        if (_done || _repairing)
        {
            damage = 0;
            return;
        }

        // Unit::DealDamage kills when the damage, divided by the creature's health multiplier for that attacker, reaches its
        // health as that attacker sees it (level scaling): the same test here
        uint64 health = attacker ? me->GetHealth(attacker) : me->GetHealth();
        float multiplier = attacker ? me->GetHealthMultiplierForTarget(attacker) : 1.0f;
        if (multiplier <= 0.0f)
            multiplier = 1.0f;
        if (uint64(damage / multiplier) < health)
            return;

        // A golem is never killed (Legion's own SmartAI kept it at 1 %); only its trainee's fight counts as a defeat
        damage = 0;
        if (!_trainee.IsEmpty())
            Defeat();
    }

    void EnterEvadeMode() override
    {
        if (_done)
            return;                         // the despawn is already on its way

        if (!_trainee.IsEmpty())
        {
            // Sourced: a golem that leaves the fight turns friendly and is gone; it is back idle at its respawn (120 s)
            _done = true;
            _events.Reset();
            me->setFaction(FACTION_GOLEM_IDLE);
            me->DespawnOrUnsummon();
            return;
        }

        ScriptedAI::EnterEvadeMode();
    }

    // Creature::Respawn calls Reset and then InitializeReactState (Creature.cpp ~2859/2873), which makes the golem aggressive
    // again until JustRespawned runs on the next update; the base JustRespawned calls Reset, made explicit here. UpdateAI also
    // puts the passive state back whenever anything else (an evade's reset, SetImuneDelayEvent) changed it.
    void JustRespawned() override
    {
        Reset();
    }

    void UpdateAI(uint32 diff) override
    {
        if (_done)
            return;

        if (!me->HasReactState(REACT_PASSIVE))
            me->SetReactState(REACT_PASSIVE);

        // Idle: never fights back. Someone hitting it keeps it in combat; once nobody on its threat list is still on the map,
        // alive and within the threat radius of its home (the leash test of Creature::canCreatureAttack) it evades home. A
        // passive creature's UpdateVictim evades only on an empty threat list, so the reach is checked here.
        // Not canCreatureAttack itself: an idle golem is faction 1474 (Thorium Brotherhood, neutral), and Unit::
        // _IsValidAttackTarget refuses a neutral-neutral creature/player pair unless the player is at war with the faction, and
        // any friendly reaction outright, so it would refuse nearly every attacker and the golem would evade after every hit.
        // It also evades 10 s after the last hit (ours), so a player who poked it is not held in combat across the Chiselgrip hub.
        if (_trainee.IsEmpty())
        {
            if (!me->isInCombat())
            {
                _idleSinceHit = 0;
                return;
            }

            _idleSinceHit += diff;
            if (_idleSinceHit >= GOLEM_IDLE_EVADE_AFTER)
            {
                _idleSinceHit = 0;
                EnterEvadeMode();
                return;
            }

            Position const home = me->GetHomePosition();
            float const reach = sWorld->getFloatConfig(CONFIG_THREAT_RADIUS);
            for (HostileReference* ref : me->getThreatManager().getThreatList())
                if (Unit* attacker = ref->getTarget())
                    if (attacker->IsInMap(me) && attacker->IsAlive() && attacker->IsInDist(&home, reach))
                        return;

            EnterEvadeMode();
            return;
        }

        // Trainee dead, logged out, out of reach of the golem's home (Creature::canCreatureAttack: threat radius from home) or
        // no longer attackable: the fight is left
        Player* trainee = ObjectAccessor::GetPlayer(*me, _trainee);
        if (!trainee || !trainee->IsAlive() || !me->canCreatureAttack(trainee))
        {
            EnterEvadeMode();
            return;
        }

        _events.Update(diff);

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_GOLEM_REPAIRED:
                    me->SetFullHealth();
                    Talk(TALK_REPAIRED, _trainee);
                    _repairing = false;
                    AttackStart(trainee);
                    if (_defeats == 1)
                        _events.ScheduleEvent(EVENT_GOLEM_HEAVE, 2000);
                    else
                        _events.ScheduleEvent(EVENT_GOLEM_FLAME_BLAST, 2000);
                    break;
                case EVENT_GOLEM_HEAVE:
                    if (_repairing || me->HasUnitState(UNIT_STATE_CASTING))
                    {
                        _events.ScheduleEvent(EVENT_GOLEM_HEAVE, 1000);
                        break;
                    }
                    if (!me->HasAura(SPELL_WELL_HONED))
                        DoCast(me, SPELL_WELL_HONED, true);
                    DoCastVictim(SPELL_HEAVE);
                    _events.ScheduleEvent(EVENT_GOLEM_HEAVE, 10500);
                    break;
                case EVENT_GOLEM_FLAME_BLAST:
                    if (_repairing || me->HasUnitState(UNIT_STATE_CASTING))
                    {
                        _events.ScheduleEvent(EVENT_GOLEM_FLAME_BLAST, 1000);
                        break;
                    }
                    if (!me->HasAura(SPELL_BATTLE_READY))
                        DoCast(me, SPELL_BATTLE_READY, true);
                    DoCastVictim(SPELL_FLAME_BLAST);
                    _events.ScheduleEvent(EVENT_GOLEM_FLAME_BLAST, urand(12000, 15000));
                    break;
                default:
                    break;
            }
        }

        if (_repairing)
            return;

        // A taunt or anything else that moved it: back on the trainee (others' hits still count; they are never fought)
        if (me->getVictim() != trainee)
            AttackStart(trainee);

        if (!me->getVictim() || me->HasUnitState(UNIT_STATE_CASTING))
            return;

        DoMeleeAttackIfReady();
    }

private:
    void Defeat()
    {
        ++_defeats;
        if (_defeats >= 3)
        {
            Talk(TALK_TRAINED, _trainee);
            DoCast(me, SPELL_PERFECTLY_TUNED, true);
            if (Player* trainee = ObjectAccessor::GetPlayer(*me, _trainee))
                trainee->KilledMonsterCredit(me->GetEntry(), me->GetGUID());

            _done = true;
            _events.Reset();
            me->CombatStop(true);
            me->setFaction(FACTION_GOLEM_IDLE);
            me->GetMotionMaster()->Clear();
            me->GetMotionMaster()->MoveIdle();
            me->DespawnOrUnsummon(GOLEM_DESPAWN_AFTER_CREDIT);
            return;
        }

        // Stand still for the repair; the trainee stays on the threat list, so the golem stays in this fight
        _repairing = true;
        me->AttackStop();
        me->InterruptNonMeleeSpells(false);
        me->GetMotionMaster()->Clear();
        me->GetMotionMaster()->MoveIdle();
        if (_defeats == 1)
        {
            DoCast(me, SPELL_WELL_HONED, true);
            Talk(TALK_DEFEAT_FIRST, _trainee);
        }
        else
        {
            DoCast(me, SPELL_BATTLE_READY, true);
            Talk(TALK_DEFEAT_SECOND, _trainee);
        }
        _events.ScheduleEvent(EVENT_GOLEM_REPAIRED, GOLEM_REPAIR_TIME);
    }

    EventMap _events;
    ObjectGuid _trainee;
    uint8 _defeats = 0;
    uint32 _idleSinceHit = 0;
    bool _repairing = false;
    bool _done = false;
};

void AddSC_burning_steppes_flamestar()
{
    RegisterCreatureAI(npc_burning_steppes_chiseled_golem);
}
