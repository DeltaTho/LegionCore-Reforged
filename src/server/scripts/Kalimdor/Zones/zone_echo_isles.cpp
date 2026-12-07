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

/* Echo Isles: An Ancient Enemy, Vol'jin's visions, Darkspear Hold */

#include "ScriptMgr.h"
#include "ScriptedCreature.h"
#include "SpellScript.h"
#include "GameObject.h"
#include "GossipDef.h"
#include "MotionMaster.h"
#include "ObjectAccessor.h"
#include "Player.h"
#include "QuestDef.h"
#include "TemporarySummon.h"
#include <cmath>

/*######
## 24814 An Ancient Enemy
##
## MoP 5.4.8's user-tested SmartAI event (10190df2, 7474e4b0, e181082d, f338746d) rebuilt as one C++ conductor: Legion's
## SmartAI has no counters (SET_COUNTER / event 77) and no CONDITION_SAI_PHASE, which the MoP rows rest on. Vol'jin 38225
## conducts; Zar'jira 38306, Vanira 38437, Zuni 38423, the Fires of the Seas 38542, the channel bunny 38452 and the
## Manifestations 38302 have small AIs. What the player sees (Wowhead quest 24814 and its comments, MoP walk W1):
## "I am ready, Vol'jin." -> Vol'jin and Vanira walk up, Vol'jin and Zar'jira exchange yells, the fight starts; Manifestations
## of the Sea Witch rise ("Take care of her spirits!"); at half health she freezes Vanira and Zuni and drains Vol'jin through
## three Fires of the Seas until the players stamp them out; at low health she freezes them again, Zuni runs for the fires
## ("I'll get the fires dis time!"), she kills him ("Not so fast, little troll!") and dies; Vanira mourns, Vol'jin leaves,
## Vanira offers the way back to Darkspear Hold. Every way the event fails (nobody on the quest near her for ~30 s: death,
## abandon, logout, leaving) despawns the cast, which comes back fresh.
######*/

enum AncientEnemyData
{
    QUEST_AN_ANCIENT_ENEMY          = 24814,

    NPC_VOLJIN_ANCIENT_ENEMY        = 38225,
    NPC_ZARJIRA                     = 38306,
    NPC_VANIRA_ANCIENT_ENEMY        = 38437,
    NPC_ZUNI_ANCIENT_ENEMY          = 38423,
    NPC_SPITESCALE_SIREN            = 38301,
    NPC_MANIFESTATION_OF_SEA_WITCH  = 38302,
    NPC_SEA_WITCH_CHANNEL_BUNNY     = 38452,
    NPC_FIRE_OF_THE_SEAS            = 38542,
    NPC_HEALING_STREAM_TOTEM        = 38428,
    NPC_MANA_STREAM_TOTEM           = 39051,

    GOSSIP_MENU_VOLJIN_READY        = 11020,
    GOSSIP_MENU_VANIRA_TAKE_ME_BACK = 11107,

    FACTION_ZARJIRA_FIGHTING        = 2224, // hostile to the Darkspear (530); her own 2205 is neutral to them

    SPELL_SHOOT                     = 20463,
    SPELL_SHADOW_SHOCK              = 73087,
    SPELL_DELUGE_OF_SHADOW          = 72044, // Vol'jin -> channel bunny (conditions 13)
    SPELL_FROZEN_TORRENT            = 72045, // Zar'jira -> channel bunny (conditions 13)
    SPELL_FROSTBOLT                 = 46987,
    SPELL_FROST_NOVA_COSMETIC       = 34326,
    SPELL_FREEZING_TOUCH            = 73004,
    SPELL_COSMETIC_STUN_FREEZE      = 93199,
    SPELL_KNOCKBACK_SELF            = 66033,
    SPELL_FIRE_OF_THE_SEAS_VISUAL   = 72250,
    SPELL_FIRE_ENERGY_BEAM          = 73294, // fire -> Zar'jira (conditions 13)
    SPELL_FROST_EXPLOSION           = 69252,
    SPELL_PERMANENT_FEIGN_DEATH     = 114371,
    SPELL_HEALING_STREAM_TOTEM      = 71984,
    SPELL_MANA_STREAM_TOTEM         = 73393,
    SPELL_HEALING_STREAM            = 71976, // the totem's own spell: 50 health every 2 s for 10 s, players within 60 yd
    SPELL_MANA_STREAM               = 73394, // 50 mana every 2 s for 10 s, players within 60 yd
    // Zuni's Earth Shock 73255 (20 yd) is left out: from his spot, 23.6 yd from Zar'jira, it never lands (MoP W1)
    SPELL_LIGHTNING_BOLT            = 73254,
    SPELL_HEALING_WAVE              = 73253,

    SAY_VOLJIN_OPENING              = 0, // Legion's row (bt 38318)
    SAY_VOLJIN_FIRES                = 1, // raid boss whisper to each player on the quest
    SAY_VOLJIN_DONE                 = 2,
    SAY_VOLJIN_FATHER               = 3,
    SAY_VOLJIN_RETURN               = 4,

    SAY_ZARJIRA_OPENING             = 0, // Legion's row (bt 38294)
    SAY_ZARJIRA_FIRES_OUT           = 1,
    SAY_ZARJIRA_NOT_SO_FAST         = 3,
    SAY_ZARJIRA_TAUNT               = 4,

    // above Legion's timer-chatter groups 3/4 of these two entries
    SAY_VANIRA_SPIRITS              = 5,
    SAY_VANIRA_ZUNI                 = 6,
    SAY_VANIRA_NOTHING_TO_DO        = 7,
    SAY_VANIRA_WATCHERS             = 8,
    SAY_VANIRA_TAKE_US_BACK         = 9,
    SAY_ZUNI_FIRES                  = 5,


    POINT_FIGHT                     = 1,
    POINT_EXIT_1                    = 2,
    POINT_EXIT_2                    = 3,
    POINT_ZUNI_FIRES                = 4,
    POINT_VANIRA_KNEEL              = 5,

    // Vol'jin -> Vanira, Zuni
    ACTION_HELPER_WALK_IN           = 1,
    ACTION_HELPER_ATTACK            = 2,
    ACTION_HELPER_FREEZE            = 3,
    ACTION_HELPER_FREEZE_KNOCKBACK  = 4,
    ACTION_HELPER_UNFREEZE          = 5,
    ACTION_VANIRA_FREEZE_BRIEFLY    = 6,
    ACTION_ZUNI_RUN_FOR_THE_FIRES   = 7,
    ACTION_ZUNI_KILLED              = 8,
    ACTION_HELPER_STOP              = 9,
    ACTION_VANIRA_OUTRO             = 10,

    // Vol'jin -> Zar'jira
    ACTION_ZARJIRA_EVENT_START      = 20,
    ACTION_ZARJIRA_ENGAGE           = 21,
    ACTION_ZARJIRA_DRAIN            = 22,
    ACTION_ZARJIRA_IMMUNE           = 23,
    ACTION_ZARJIRA_FIRES_OUT        = 24,
    ACTION_ZARJIRA_FREEZE_FINAL     = 25,
    ACTION_ZARJIRA_KILL_ZUNI        = 26,
    ACTION_ZARJIRA_DESPAWN_SPIRITS  = 27,

    // Zar'jira / fires -> Vol'jin
    ACTION_VOLJIN_AT_50             = 40,
    ACTION_VOLJIN_AT_10             = 41,
    ACTION_VOLJIN_AT_2              = 42,
    ACTION_VOLJIN_ZARJIRA_DIED      = 43,
    ACTION_VOLJIN_FIRE_OUT          = 44,
    ACTION_VOLJIN_FIRST_SPIRITS     = 45,

    DATA_VOLJIN_GUID                = 1,
    DATA_BUNNY_GUID                 = 2,
};

Position const VoljinFightPos     = { -722.570f, -5597.480f, 25.510f, 0.0f };
Position const VaniraFightPos     = { -720.410f, -5600.990f, 25.510f, 0.0f };
Position const ZuniFightPos       = { -730.031f, -5594.710f, 25.624f, 0.0f };
Position const ZuniFiresPos       = { -712.563f, -5575.990f, 26.050f, 0.0f };
Position const VaniraKneelPos     = { -713.038f, -5578.650f, 25.499f, 0.0f };
Position const ChannelBunnyPos    = { -713.983f, -5587.530f, 27.672f, 4.00841f };
Position const VoljinExitPos1     = { -749.814f, -5621.620f, 23.690f, 0.0f };
Position const VoljinExitPos2     = { -774.014f, -5624.290f, 18.497f, 0.0f };
Position const FireOfTheSeasPos[3] =
{
    { -711.141f, -5574.350f, 26.053f, 0.0f },
    { -706.938f, -5578.520f, 26.019f, 0.0f },
    { -700.205f, -5579.720f, 26.018f, 0.0f },
};
Position const ManifestationPosA  = { -742.144f, -5579.740f, 28.000f, 5.6357f };
Position const ManifestationPosB  = { -703.477f, -5590.160f, 28.000f, 3.4007f };
Position const ManifestationPosC  = { -699.040f, -5595.670f, 25.755f, 0.0f };
Position const DarkspearHoldPos   = { -1286.52f, -5566.91f, 20.9266f, 3.94092f };

float const VaniraMournOrientation = 5.8883f;

// a player who can still finish the quest: alive, on 24814 (incomplete or complete), near the fight
static bool IsAncientEnemyPlayerPresent(Creature const* center, float range)
{
    std::list<Player*> players;
    center->GetPlayerListInGrid(players, range);
    for (Player* player : players)
    {
        if (!player->IsAlive() || player->isGameMaster())
            continue;

        QuestStatus status = player->GetQuestStatus(QUEST_AN_ANCIENT_ENEMY);
        if (status == QUEST_STATUS_INCOMPLETE || status == QUEST_STATUS_COMPLETE)
            return true;
    }
    return false;
}

// The Manifestations, the Fires of the Seas and the channel bunny have no spawns: every one near the cove was summoned by
// a run of the event. Found by entry, so one that its summoner no longer tracks goes as well.
static void DespawnAncientEnemySummons(Creature const* center, uint32 entry)
{
    if (!center->IsInWorld())
        return;

    std::list<Creature*> summons;
    center->GetCreatureListWithEntryInGrid(summons, entry, 150.0f);
    for (Creature* summon : summons)
        summon->DespawnOrUnsummon();
}

// Zar'jira's freeze (MoP: ADD_AURA 73004 + cast 93199, Vanira also knocked back by 66033)
static void SetFrozen(Creature* creature, bool apply, bool knockback)
{
    if (apply)
    {
        creature->InterruptNonMeleeSpells(false);
        creature->AttackStop();
        creature->StopMoving();
        if (knockback)
            creature->CastSpell(creature, SPELL_KNOCKBACK_SELF, true);
        creature->CastSpell(creature, SPELL_COSMETIC_STUN_FREEZE, true);
        creature->AddAura(SPELL_FREEZING_TOUCH, creature);
    }
    else
    {
        creature->RemoveAurasDueToSpell(SPELL_COSMETIC_STUN_FREEZE);
        creature->RemoveAurasDueToSpell(SPELL_FREEZING_TOUCH);
    }
}

// 38437 Vanira (through npc_echo_isles_vanira_ancient_enemy), 38423 Zuni: fight Zar'jira when Vol'jin says so
struct npc_echo_isles_ancient_enemy_helper : public ScriptedAI
{
    npc_echo_isles_ancient_enemy_helper(Creature* creature) : ScriptedAI(creature) { }

    enum HelperEvents
    {
        EVENT_HEALING_STREAM = 1,
        EVENT_MANA_STREAM,
        EVENT_LIGHTNING_BOLT,
        EVENT_HEALING_WAVE,
        EVENT_UNFREEZE_ATTACK,
        EVENT_ZUNI_RUN,
        EVENT_ZUNI_BODY_GONE,
        // Vanira's outro (MoP 3843702 / 3843703, timed from Zar'jira's death), on her own so it outlives Vol'jin's exit
        EVENT_OUTRO_FACE_ZUNI,
        EVENT_OUTRO_YELL,
        EVENT_OUTRO_RUN,
        EVENT_OUTRO_KNEEL,
        EVENT_OUTRO_NOTHING,
        EVENT_OUTRO_STAND,
        EVENT_OUTRO_TURN,
        EVENT_OUTRO_WATCHERS,
        EVENT_OUTRO_TAKE_US_BACK,
        EVENT_OUTRO_GOSSIP,
    };

    bool IsZuni() const { return me->GetEntry() == NPC_ZUNI_ANCIENT_ENEMY; }

    void Reset() override
    {
        _events.Reset();
        _attacking = false;
        _inEvent = false;
        _totemsDone = false;
        _totemPulseTimer = 0;
        _targetGuid.Clear();

        SetFrozen(me, false, false);
        me->RemoveAurasDueToSpell(SPELL_PERMANENT_FEIGN_DEATH);
        // respawn does not reset runtime flags: put the idle state back every time
        me->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC | UNIT_FLAG_STUNNED);
        me->RemoveFlag(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_GOSSIP);
        me->SetUInt32Value(UNIT_FIELD_EMOTE_STATE, 0);
        me->SetStandState(IsZuni() ? UNIT_STAND_STATE_SIT : UNIT_STAND_STATE_STAND); // Zuni sits (template addon)
        me->SetWalk(true);
        me->SetReactState(REACT_PASSIVE);
        SetCombatMovement(!IsZuni()); // Zuni casts from where he stands (MoP: combat movement off)
    }

    void EnterEvadeMode() override
    {
        // the conductor owns the fight: no walk home and no Reset in the middle of the event
        if (_inEvent)
        {
            me->CombatStop(true);
            me->DeleteThreatList();
            return;
        }

        ScriptedAI::EnterEvadeMode();
    }

    void StartAttacking()
    {
        Creature* zarjira = me->FindNearestCreature(NPC_ZARJIRA, 60.0f);
        if (!zarjira)
            return;

        _attacking = true;
        _targetGuid = zarjira->GetGUID();
        AttackStart(zarjira);

        _events.Reset();
        if (IsZuni())
        {
            _events.ScheduleEvent(EVENT_LIGHTNING_BOLT, 4000);
            _events.ScheduleEvent(EVENT_HEALING_WAVE, 10000);
        }
        else if (!_totemsDone)
        {
            _totemsDone = true;
            _events.ScheduleEvent(EVENT_HEALING_STREAM, 500);
            _events.ScheduleEvent(EVENT_MANA_STREAM, 1500);
            _totemPulseTimer = 2500;
        }
    }

    // Vanira's totems "heal / restore mana to group members ... every 2 seconds" (tooltips of 71984 / 73393), and they
    // are what keeps a level 5 player standing. Totem::InitSummon casts creature_template.spell1, which both totems
    // have empty (their spells are in creature_template_spell only), so here they cast nothing by themselves: each
    // casts its own 10 s spell again every 10 s for as long as it stands. The spells take players only, within 60 yd
    // (client attribute SPELL_ATTR3_ONLY_TARGET_PLAYERS): no pet, none of the three trolls.
    // A totem has 5 health: one that fell is set again at the next pulse, never a second one beside a living one;
    // while Vanira is frozen she can't, and the pulse after her thaw does it.
    void PulseTotems()
    {
        for (uint32 entry : { uint32(NPC_HEALING_STREAM_TOTEM), uint32(NPC_MANA_STREAM_TOTEM) })
        {
            bool const healing = entry == NPC_HEALING_STREAM_TOTEM;

            auto pulse = [&]() -> bool
            {
                bool found = false;
                std::list<Creature*> totems;
                me->GetCreatureListWithEntryInGrid(totems, entry, 30.0f);
                for (Creature* totem : totems)
                    if (TempSummon* summon = totem->ToTempSummon())
                        if (totem->IsAlive() && summon->GetSummonerGUID() == me->GetGUID())
                        {
                            found = true;
                            totem->CastSpell(totem, healing ? SPELL_HEALING_STREAM : SPELL_MANA_STREAM, true);
                        }
                return found;
            };

            if (pulse() || me->HasAura(SPELL_FREEZING_TOUCH))
                continue;

            DoCast(me, healing ? SPELL_HEALING_STREAM_TOTEM : SPELL_MANA_STREAM_TOTEM, true);
            pulse();
        }
    }

    void DoAction(int32 const action) override
    {
        switch (action)
        {
            case ACTION_HELPER_WALK_IN:
                _inEvent = true;
                me->SetStandState(UNIT_STAND_STATE_STAND);
                me->GetMotionMaster()->MovePoint(POINT_FIGHT, IsZuni() ? ZuniFightPos : VaniraFightPos);
                break;
            case ACTION_HELPER_ATTACK:
                StartAttacking();
                break;
            case ACTION_HELPER_FREEZE:
            case ACTION_HELPER_FREEZE_KNOCKBACK:
                _attacking = false;
                _events.Reset();
                SetFrozen(me, true, action == ACTION_HELPER_FREEZE_KNOCKBACK);
                break;
            case ACTION_HELPER_UNFREEZE:
                SetFrozen(me, false, false);
                StartAttacking();
                break;
            case ACTION_VANIRA_FREEZE_BRIEFLY:
                _attacking = false;
                _events.Reset();
                SetFrozen(me, true, true);
                _events.ScheduleEvent(EVENT_UNFREEZE_ATTACK, 2400);
                break;
            case ACTION_ZUNI_RUN_FOR_THE_FIRES:
                _attacking = false;
                _events.Reset();
                SetFrozen(me, true, false);
                _events.ScheduleEvent(EVENT_ZUNI_RUN, 3200);
                break;
            case ACTION_ZUNI_KILLED:
                _attacking = false;
                _events.Reset();
                SetFrozen(me, false, false);
                me->InterruptNonMeleeSpells(false);
                me->CombatStop(true);
                me->GetMotionMaster()->Clear();
                me->CastSpell(me, SPELL_FROST_EXPLOSION, true);
                me->AddAura(SPELL_PERMANENT_FEIGN_DEATH, me);
                // his body goes after 40 s (MoP 3842302 id 3); he comes back fresh with his respawn or Vol'jin's return
                _events.ScheduleEvent(EVENT_ZUNI_BODY_GONE, 40000);
                break;
            case ACTION_VANIRA_OUTRO:
                _events.Reset();
                _events.ScheduleEvent(EVENT_OUTRO_FACE_ZUNI, 800);
                _events.ScheduleEvent(EVENT_OUTRO_YELL, 1800);
                _events.ScheduleEvent(EVENT_OUTRO_RUN, 2800);
                _events.ScheduleEvent(EVENT_OUTRO_KNEEL, 7300);
                _events.ScheduleEvent(EVENT_OUTRO_NOTHING, 37200);
                _events.ScheduleEvent(EVENT_OUTRO_STAND, 41200);
                _events.ScheduleEvent(EVENT_OUTRO_TURN, 44200);
                _events.ScheduleEvent(EVENT_OUTRO_WATCHERS, 48200);
                _events.ScheduleEvent(EVENT_OUTRO_TAKE_US_BACK, 55800);
                _events.ScheduleEvent(EVENT_OUTRO_GOSSIP, 59800);
                break;
            case ACTION_HELPER_STOP:
                _attacking = false;
                _totemPulseTimer = 0;
                _events.Reset();
                SetFrozen(me, false, false);
                me->InterruptNonMeleeSpells(false);
                me->CombatStop(true);
                me->DeleteThreatList();
                break;
            default:
                break;
        }
    }

    void MovementInform(uint32 type, uint32 pointId) override
    {
        if (type != POINT_MOTION_TYPE || pointId != POINT_FIGHT)
            return;

        me->SetHomePosition(me->GetPosition());
        if (Creature* zarjira = me->FindNearestCreature(NPC_ZARJIRA, 60.0f))
            me->SetFacingToObject(zarjira);
    }

    void UpdateAI(uint32 diff) override
    {
        if (!_inEvent)
            return;

        // on its own timer: Zar'jira's freezes reset the event map, the totems go on
        if (_totemPulseTimer)
        {
            if (_totemPulseTimer <= diff)
            {
                PulseTotems();
                _totemPulseTimer = 10000;
            }
            else
                _totemPulseTimer -= diff;
        }

        _events.Update(diff);

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_HEALING_STREAM:
                    DoCast(me, SPELL_HEALING_STREAM_TOTEM, true);
                    break;
                case EVENT_MANA_STREAM:
                    DoCast(me, SPELL_MANA_STREAM_TOTEM, true);
                    break;
                case EVENT_LIGHTNING_BOLT:
                    if (Creature* target = ObjectAccessor::GetCreature(*me, _targetGuid))
                        DoCast(target, SPELL_LIGHTNING_BOLT);
                    _events.ScheduleEvent(EVENT_LIGHTNING_BOLT, 14000);
                    break;
                case EVENT_HEALING_WAVE:
                    if (Unit* friendly = DoSelectLowestHpFriendly(40.0f, 1))
                        DoCast(friendly, SPELL_HEALING_WAVE);
                    _events.ScheduleEvent(EVENT_HEALING_WAVE, 21000);
                    break;
                case EVENT_UNFREEZE_ATTACK:
                    SetFrozen(me, false, false);
                    StartAttacking();
                    break;
                case EVENT_ZUNI_RUN:
                    SetFrozen(me, false, false);
                    me->CombatStop(true);
                    me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);
                    Talk(SAY_ZUNI_FIRES);
                    me->SetWalk(false);
                    me->GetMotionMaster()->MovePoint(POINT_ZUNI_FIRES, ZuniFiresPos);
                    break;
                case EVENT_ZUNI_BODY_GONE:
                    me->DespawnOrUnsummon();
                    break;
                case EVENT_OUTRO_FACE_ZUNI:
                    if (Creature* zuni = me->FindNearestCreature(NPC_ZUNI_ANCIENT_ENEMY, 60.0f))
                        me->SetFacingToObject(zuni);
                    break;
                case EVENT_OUTRO_YELL:
                    Talk(SAY_VANIRA_ZUNI);
                    break;
                case EVENT_OUTRO_RUN:
                    me->SetWalk(false);
                    me->GetMotionMaster()->MovePoint(POINT_VANIRA_KNEEL, VaniraKneelPos);
                    break;
                case EVENT_OUTRO_KNEEL:
                    if (Creature* zuni = me->FindNearestCreature(NPC_ZUNI_ANCIENT_ENEMY, 60.0f))
                        me->SetFacingToObject(zuni);
                    me->SetStandState(UNIT_STAND_STATE_KNEEL);
                    break;
                case EVENT_OUTRO_NOTHING:
                    Talk(SAY_VANIRA_NOTHING_TO_DO);
                    break;
                case EVENT_OUTRO_STAND:
                    me->SetStandState(UNIT_STAND_STATE_STAND);
                    break;
                case EVENT_OUTRO_TURN:
                    me->SetFacingTo(VaniraMournOrientation);
                    break;
                case EVENT_OUTRO_WATCHERS:
                    Talk(SAY_VANIRA_WATCHERS);
                    break;
                case EVENT_OUTRO_TAKE_US_BACK:
                    Talk(SAY_VANIRA_TAKE_US_BACK);
                    break;
                case EVENT_OUTRO_GOSSIP:
                    // "Take me back to Darkspear Hold" for a minute, then she goes and comes back fresh (MoP 3843703)
                    me->SetFlag(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_GOSSIP);
                    me->DespawnOrUnsummon(60000);
                    break;
                default:
                    break;
            }
        }

        if (!_attacking)
            return;

        Creature* target = ObjectAccessor::GetCreature(*me, _targetGuid);
        if (!target || !target->IsAlive())
        {
            _attacking = false;
            return;
        }

        if (me->getVictim() != target)
            AttackStart(target);

        DoMeleeAttackIfReady();
    }

protected:
    EventMap _events;
    ObjectGuid _targetGuid;
    bool _attacking = false;
    bool _inEvent = false;
    bool _totemsDone = false;
    uint32 _totemPulseTimer = 0;
};

// 38437 Vanira: after the event her gossip takes the player back to Darkspear Hold (menu 11107)
struct npc_echo_isles_vanira_ancient_enemy : public npc_echo_isles_ancient_enemy_helper
{
    npc_echo_isles_vanira_ancient_enemy(Creature* creature) : npc_echo_isles_ancient_enemy_helper(creature) { }

    void sGossipSelect(Player* player, uint32 menuId, uint32 /*gossipListId*/) override
    {
        if (menuId != GOSSIP_MENU_VANIRA_TAKE_ME_BACK || !me->HasFlag(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_GOSSIP))
            return;

        player->PlayerTalkClass->SendCloseGossip();
        player->TeleportTo(me->GetMapId(), DarkspearHoldPos.GetPositionX(), DarkspearHoldPos.GetPositionY(),
            DarkspearHoldPos.GetPositionZ(), DarkspearHoldPos.GetOrientation());
    }
};

// 38306 Zar'jira: rooted, Frostbolt at Vol'jin, raises spirits; stops at 50 / 10 / 2 % and tells Vol'jin
struct npc_echo_isles_zarjira : public ScriptedAI
{
    npc_echo_isles_zarjira(Creature* creature) : ScriptedAI(creature), _summons(creature) { }

    enum ZarjiraPhase
    {
        ZARJIRA_IDLE,           // immune, taunts now and then
        ZARJIRA_OPENING,        // Vol'jin's and her yells: no damage
        ZARJIRA_FIGHT_TO_50,
        ZARJIRA_DRAIN,          // drawing power from the fires: no damage
        ZARJIRA_FIGHT_TO_10,
        ZARJIRA_FINAL_TO_2,     // Zuni runs for the fires
        ZARJIRA_KILLING_ZUNI,   // kept alive until Zuni has fallen
        ZARJIRA_MAY_DIE,
    };

    enum ZarjiraEvents
    {
        EVENT_TAUNT = 1,
        EVENT_FROSTBOLT,
        EVENT_SUMMON_SPIRITS,
        EVENT_REPORT,
    };

    void Reset() override
    {
        _events.Reset();
        DespawnSpirits();
        _phase = ZARJIRA_IDLE;
        _pendingReport = 0;
        _spiritsSummoned = false;
        _voljinGuid.Clear();
        _bunnyGuid.Clear();

        // respawn does not reset runtime flags or the faction: put the idle state back every time
        me->RestoreFaction();
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);
        me->setRegeneratingHealth(true);
        me->SetReactState(REACT_DEFENSIVE);
        SetCombatMovement(false);
        me->SetControlled(true, UNIT_STATE_ROOT);

        // MoP f338746d: idle taunts across the cove, only while no event runs
        _events.ScheduleEvent(EVENT_TAUNT, urand(20000, 40000));
    }

    bool InEvent() const { return _phase != ZARJIRA_IDLE; }

    // every spirit of this and of earlier runs, whether her list still holds it or not
    void DespawnSpirits()
    {
        _summons.DespawnAll();
        DespawnAncientEnemySummons(me, NPC_MANIFESTATION_OF_SEA_WITCH);
    }

    void EnterEvadeMode() override
    {
        // Vol'jin ends the event (despawn + respawn); an evade in the middle of it would heal her and keep her flags off
        if (InEvent())
            return;

        ScriptedAI::EnterEvadeMode();
    }

    void SetGUID(ObjectGuid const& guid, int32 id) override
    {
        if (id == DATA_VOLJIN_GUID)
            _voljinGuid = guid;
        else if (id == DATA_BUNNY_GUID)
            _bunnyGuid = guid;
    }

    Creature* GetVoljin() const { return ObjectAccessor::GetCreature(*me, _voljinGuid); }

    void TellVoljin(int32 action)
    {
        if (Creature* voljin = GetVoljin())
            if (voljin->IsAIEnabled)
                voljin->AI()->DoAction(action);
    }

    void ScheduleFightEvents()
    {
        _events.RescheduleEvent(EVENT_FROSTBOLT, 3000);
        _events.RescheduleEvent(EVENT_SUMMON_SPIRITS, 7000);
    }

    void CancelFightEvents()
    {
        _events.CancelEvent(EVENT_FROSTBOLT);
        _events.CancelEvent(EVENT_SUMMON_SPIRITS);
    }

    void DoAction(int32 const action) override
    {
        switch (action)
        {
            case ACTION_ZARJIRA_EVENT_START:
                DespawnSpirits(); // a run starts with none
                _events.CancelEvent(EVENT_TAUNT);
                _phase = ZARJIRA_OPENING;
                me->setRegeneratingHealth(false);
                break;
            case ACTION_ZARJIRA_ENGAGE:
            {
                _phase = ZARJIRA_FIGHT_TO_50;
                me->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);
                me->setFaction(FACTION_ZARJIRA_FIGHTING);

                // her two Spitescale Sirens on the hill go for the closest player (MoP 38301 data 1 1; ours, unsourced: the
                // spawns are sniffed, sending them at the player is not). Only those two
                // (5 and 6 yd from her, TDB 12.1.0 308736 / 308732): the list search measures in 2D, and at 40 yd it
                // also took the Sirens of the cavern 30-50 yd below the hill, who came up with the naga around them.
                std::list<Creature*> sirens;
                me->GetCreatureListWithEntryInGrid(sirens, NPC_SPITESCALE_SIREN, 15.0f);
                for (Creature* siren : sirens)
                    if (siren->IsAlive() && !siren->isInCombat() && siren->IsAIEnabled && std::fabs(siren->GetPositionZ() - me->GetPositionZ()) < 8.0f)
                        if (Player* player = siren->SelectNearestPlayer(50.0f))
                            siren->AI()->AttackStart(player);

                ScheduleFightEvents();
                break;
            }
            case ACTION_ZARJIRA_DRAIN:
                CancelFightEvents();
                me->InterruptNonMeleeSpells(false);
                break;
            case ACTION_ZARJIRA_IMMUNE:
                // "drawing power from the fires": her Torrent into the bunny, players can't touch her (MoP: unit flag 256)
                me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC);
                if (Creature* bunny = ObjectAccessor::GetCreature(*me, _bunnyGuid))
                    DoCast(bunny, SPELL_FROZEN_TORRENT, true);
                break;
            case ACTION_ZARJIRA_FIRES_OUT:
                me->InterruptNonMeleeSpells(false);
                me->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC);
                Talk(SAY_ZARJIRA_FIRES_OUT);
                _phase = ZARJIRA_FIGHT_TO_10;
                ScheduleFightEvents();
                break;
            case ACTION_ZARJIRA_FREEZE_FINAL:
                if (Creature* bunny = ObjectAccessor::GetCreature(*me, _bunnyGuid))
                    DoCast(bunny, SPELL_FROZEN_TORRENT, true);
                break;
            case ACTION_ZARJIRA_KILL_ZUNI:
                me->InterruptNonMeleeSpells(false);
                DoCast(me, SPELL_FROST_NOVA_COSMETIC, true);
                _phase = ZARJIRA_MAY_DIE;
                break;
            case ACTION_ZARJIRA_DESPAWN_SPIRITS:
                DespawnSpirits();
                break;
            default:
                break;
        }
    }

    // the 50 / 10 / 2 % windows can't be skipped by one big hit: she stops at each until its scene has run
    void DamageTaken(Unit* /*attacker*/, uint32& damage, DamageEffectType /*dmgType*/) override
    {
        int64 health = int64(me->GetHealth());

        auto stopAt = [&](uint32 pct) -> bool
        {
            int64 floor = int64(me->CountPctFromMaxHealth(pct));
            if (health - int64(damage) > floor)
                return false;
            damage = health > floor ? uint32(health - floor) : 0;
            return true;
        };

        auto report = [&](ZarjiraPhase next, int32 action)
        {
            _phase = next;
            _pendingReport = action;
            CancelFightEvents();
            _events.RescheduleEvent(EVENT_REPORT, 1);
        };

        switch (_phase)
        {
            case ZARJIRA_IDLE:
            case ZARJIRA_OPENING:
            case ZARJIRA_DRAIN:
                damage = 0;
                break;
            case ZARJIRA_FIGHT_TO_50:
                if (stopAt(50))
                    report(ZARJIRA_DRAIN, ACTION_VOLJIN_AT_50);
                break;
            case ZARJIRA_FIGHT_TO_10:
                if (stopAt(10))
                    report(ZARJIRA_FINAL_TO_2, ACTION_VOLJIN_AT_10);
                break;
            case ZARJIRA_FINAL_TO_2:
                if (stopAt(2))
                    report(ZARJIRA_KILLING_ZUNI, ACTION_VOLJIN_AT_2);
                break;
            case ZARJIRA_KILLING_ZUNI:
                damage = health > 1 ? uint32(std::min<int64>(int64(damage), health - 1)) : 0;
                break;
            default:
                break;
        }
    }

    void JustSummoned(Creature* summon) override
    {
        _summons.Summon(summon);
    }

    void JustDied(Unit* /*killer*/) override
    {
        _events.Reset();
        DespawnSpirits();

        // Legion's own death row (38306 id 3), kept: kill credit to every player within 50 yd (only quest holders count)
        std::list<Player*> players;
        me->GetPlayerListInGrid(players, 50.0f);
        for (Player* player : players)
            player->KilledMonsterCredit(NPC_ZARJIRA);

        TellVoljin(ACTION_VOLJIN_ZARJIRA_DIED);
    }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_TAUNT:
                    if (!InEvent())
                        Talk(SAY_ZARJIRA_TAUNT);
                    _events.ScheduleEvent(EVENT_TAUNT, urand(60000, 120000));
                    break;
                case EVENT_FROSTBOLT:
                    if (Creature* voljin = GetVoljin())
                        if (!me->HasUnitState(UNIT_STATE_CASTING))
                            DoCast(voljin, SPELL_FROSTBOLT);
                    _events.ScheduleEvent(EVENT_FROSTBOLT, 3000);
                    break;
                case EVENT_SUMMON_SPIRITS:
                {
                    // no spirit rises over the dead: nobody could take care of it (ours)
                    if (!IsAncientEnemyPlayerPresent(me, 80.0f))
                    {
                        _events.ScheduleEvent(EVENT_SUMMON_SPIRITS, 5000);
                        break;
                    }

                    switch (urand(0, 2))
                    {
                        case 0:
                            me->SummonCreature(NPC_MANIFESTATION_OF_SEA_WITCH, ManifestationPosA, TEMPSUMMON_TIMED_OR_DEAD_DESPAWN, 60000);
                            break;
                        case 1:
                            me->SummonCreature(NPC_MANIFESTATION_OF_SEA_WITCH, ManifestationPosB, TEMPSUMMON_TIMED_OR_DEAD_DESPAWN, 60000);
                            break;
                        default:
                            me->SummonCreature(NPC_MANIFESTATION_OF_SEA_WITCH, ManifestationPosC, TEMPSUMMON_CORPSE_TIMED_DESPAWN, 10000);
                            break;
                    }

                    if (!_spiritsSummoned)
                    {
                        _spiritsSummoned = true;
                        TellVoljin(ACTION_VOLJIN_FIRST_SPIRITS);
                    }
                    _events.ScheduleEvent(EVENT_SUMMON_SPIRITS, urand(15000, 20000));
                    break;
                }
                case EVENT_REPORT:
                {
                    if (!_pendingReport)
                        break;

                    if (_pendingReport == ACTION_VOLJIN_AT_2)
                    {
                        me->InterruptNonMeleeSpells(false);
                        me->AttackStop();
                        if (Creature* zuni = me->FindNearestCreature(NPC_ZUNI_ANCIENT_ENEMY, 60.0f))
                            me->SetFacingToObject(zuni);
                        Talk(SAY_ZARJIRA_NOT_SO_FAST);
                    }
                    else
                    {
                        me->InterruptNonMeleeSpells(false);
                        DoCast(me, SPELL_FROST_NOVA_COSMETIC, true);
                    }

                    int32 action = _pendingReport;
                    _pendingReport = 0;
                    TellVoljin(action);
                    break;
                }
                default:
                    break;
            }
        }

        if (_phase == ZARJIRA_IDLE || _phase == ZARJIRA_KILLING_ZUNI || _phase == ZARJIRA_MAY_DIE)
            return;

        // a player who walks up and hits her gets her swings back; the helpers stand at range or are frozen
        if (Unit* victim = me->getVictim())
            if (victim->IsPlayer() && me->IsWithinMeleeRange(victim))
                DoMeleeAttackIfReady();
    }

private:
    EventMap _events;
    SummonList _summons;
    ObjectGuid _voljinGuid;
    ObjectGuid _bunnyGuid;
    ZarjiraPhase _phase = ZARJIRA_IDLE;
    int32 _pendingReport = 0;
    bool _spiritsSummoned = false;
};

// 38302 Manifestation of the Sea Witch: Zar'jira's summon goes for the closest player. Without a script a creature's
// summon runs AnyPetAI (follows Zar'jira, attacks her victim). Soul Scar 73432 (TARGET_UNIT_NEARBY_ENTRY without
// conditions: it would land on the nearest unit, Zar'jira included) is left out.
struct npc_echo_isles_manifestation_of_the_sea_witch : public ScriptedAI
{
    npc_echo_isles_manifestation_of_the_sea_witch(Creature* creature) : ScriptedAI(creature) { }

    void IsSummonedBy(Unit* /*summoner*/) override
    {
        me->SetReactState(REACT_AGGRESSIVE);
        if (Player* player = me->SelectNearestPlayer(50.0f))
            AttackStart(player);
    }

    // nobody on the quest left alive near it (its player died or left): the spirit goes instead of standing where it rose
    // until the event resets (ours)
    void EnterEvadeMode() override
    {
        if (!IsAncientEnemyPlayerPresent(me, 80.0f))
        {
            me->DespawnOrUnsummon();
            return;
        }

        ScriptedAI::EnterEvadeMode();
    }

    void JustDied(Unit* /*killer*/) override
    {
        me->DespawnOrUnsummon(1000);
    }

    void UpdateAI(uint32 /*diff*/) override
    {
        if (!UpdateVictim())
            return;

        DoMeleeAttackIfReady();
    }
};

// 38452 Sea Witch Channel Bunny: the target of Vol'jin's and Zar'jira's beams; stays where it is summoned
struct npc_echo_isles_sea_witch_channel_bunny : public ScriptedAI
{
    npc_echo_isles_sea_witch_channel_bunny(Creature* creature) : ScriptedAI(creature) { }

    void Reset() override
    {
        me->SetReactState(REACT_PASSIVE);
    }

    void UpdateAI(uint32 /*diff*/) override { }
};

// 38542 Fire of the Seas: summoned by Vol'jin for the drain; a click (Stamp Out, 73296) puts it out
struct npc_echo_isles_fire_of_the_seas : public ScriptedAI
{
    npc_echo_isles_fire_of_the_seas(Creature* creature) : ScriptedAI(creature) { }

    void IsSummonedBy(Unit* /*summoner*/) override
    {
        _stamped = false;
        me->SetReactState(REACT_PASSIVE);
        DoCast(me, SPELL_FIRE_OF_THE_SEAS_VISUAL, true);
        _beamTimer = 500;
    }

    void OnSpellClick(Unit* /*clicker*/) override
    {
        if (_stamped)
            return;

        _stamped = true;
        me->InterruptNonMeleeSpells(false);
        me->RemoveFlag(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_SPELLCLICK);

        if (TempSummon* summon = me->ToTempSummon())
            if (Unit* summoner = summon->GetSummoner())
                if (Creature* voljin = summoner->ToCreature())
                    if (voljin->IsAIEnabled)
                        voljin->AI()->DoAction(ACTION_VOLJIN_FIRE_OUT);

        me->DespawnOrUnsummon(500);
    }

    void UpdateAI(uint32 diff) override
    {
        if (!_beamTimer || _stamped)
            return;

        if (_beamTimer <= diff)
        {
            _beamTimer = 0;
            if (Creature* zarjira = me->FindNearestCreature(NPC_ZARJIRA, 40.0f))
                DoCast(zarjira, SPELL_FIRE_ENERGY_BEAM, true);
        }
        else
            _beamTimer -= diff;
    }

private:
    uint32 _beamTimer = 0;
    bool _stamped = false;
};

// 38225 Vol'jin on the hill above Spitescale Cove: conducts An Ancient Enemy
struct npc_echo_isles_voljin_ancient_enemy : public ScriptedAI
{
    npc_echo_isles_voljin_ancient_enemy(Creature* creature) : ScriptedAI(creature) { }

    enum VoljinPhase
    {
        VOLJIN_IDLE,
        VOLJIN_OPENING,
        VOLJIN_FIGHT,
        VOLJIN_DRAIN,
        VOLJIN_FINAL,
        VOLJIN_OUTRO,
    };

    enum VoljinEvents
    {
        EVENT_RESPAWN_OTHERS = 1,
        EVENT_WALK_TIMEOUT,
        EVENT_OPENING_YELL,
        EVENT_ZARJIRA_REPLY,
        EVENT_ZUNI_STEPS_IN,
        EVENT_ENGAGE,
        EVENT_SHOOT,
        EVENT_SHADOW_SHOCK,
        EVENT_PRESENCE_CHECK,
        EVENT_DRAIN_CHANNEL,
        EVENT_DRAIN_FIRES,
        EVENT_FINAL_CHANNEL,
        EVENT_KILL_ZUNI,
        EVENT_OUTRO_DONE,
        EVENT_OUTRO_FATHER,
        EVENT_OUTRO_RETURN,
        EVENT_OUTRO_LEAVE,
        EVENT_EXIT_TIMEOUT,
    };

    void Reset() override
    {
        _events.Reset();
        _phase = VOLJIN_IDLE;
        _missedChecks = 0;
        _firesLeft = 0;
        _exitStep = 0;
        _bunnyGuid.Clear();
        _fireGuids.clear();

        // respawn does not reset runtime flags: gossip ("I am ready, Vol'jin.") and quest marker back
        me->SetFlag(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_GOSSIP | UNIT_NPC_FLAG_QUESTGIVER);
        me->SetUInt32Value(UNIT_FIELD_EMOTE_STATE, 0);
        me->SetReactState(REACT_PASSIVE);
        me->SetWalk(true);
        SetCombatMovement(false);

        // Vol'jin back on the hill means no run is on: nothing a run summoned stays
        DespawnEventSummons();

        // MoP 3822502: whoever is missing on the hill comes back with Vol'jin
        _events.ScheduleEvent(EVENT_RESPAWN_OTHERS, 2000);
    }

    void EnterEvadeMode() override
    {
        if (_phase != VOLJIN_IDLE)
        {
            me->CombatStop(true);
            me->DeleteThreatList();
            return;
        }

        ScriptedAI::EnterEvadeMode();
    }

    Creature* GetZarjira() const { return ObjectAccessor::GetCreature(*me, _zarjiraGuid); }
    Creature* GetVanira() const { return ObjectAccessor::GetCreature(*me, _vaniraGuid); }
    Creature* GetZuni() const { return ObjectAccessor::GetCreature(*me, _zuniGuid); }

    static void Command(Creature* creature, int32 action)
    {
        if (creature && creature->IsAIEnabled)
            creature->AI()->DoAction(action);
    }

    void RespawnOthers()
    {
        for (uint32 entry : { uint32(NPC_ZARJIRA), uint32(NPC_VANIRA_ANCIENT_ENEMY), uint32(NPC_ZUNI_ANCIENT_ENEMY) })
            if (!me->FindNearestCreature(entry, 80.0f, true))
                if (Creature* dead = me->FindNearestCreature(entry, 80.0f, false))
                    dead->Respawn();

        // a Zuni still lying as Zar'jira's victim comes back fresh as well
        if (Creature* zuni = me->FindNearestCreature(NPC_ZUNI_ANCIENT_ENEMY, 80.0f, true))
            if (zuni->HasAura(SPELL_PERMANENT_FEIGN_DEATH))
                zuni->Respawn(true);
    }

    void sGossipSelect(Player* player, uint32 menuId, uint32 /*gossipListId*/) override
    {
        if (menuId != GOSSIP_MENU_VOLJIN_READY)
            return;

        player->PlayerTalkClass->SendCloseGossip();

        if (_phase != VOLJIN_IDLE || player->GetQuestStatus(QUEST_AN_ANCIENT_ENEMY) != QUEST_STATUS_INCOMPLETE)
            return;

        Creature* zarjira = me->FindNearestCreature(NPC_ZARJIRA, 80.0f);
        Creature* vanira = me->FindNearestCreature(NPC_VANIRA_ANCIENT_ENEMY, 80.0f);
        Creature* zuni = me->FindNearestCreature(NPC_ZUNI_ANCIENT_ENEMY, 80.0f);
        if (!zarjira || !vanira || !zuni || !zarjira->IsAIEnabled)
        {
            RespawnOthers();
            return;
        }

        // "Speak with Vol'jin" (optional objective 265488; KilledMonsterCredit also fills talk-to objectives)
        player->KilledMonsterCredit(NPC_VOLJIN_ANCIENT_ENEMY);

        _phase = VOLJIN_OPENING;
        _zarjiraGuid = zarjira->GetGUID();
        _vaniraGuid = vanira->GetGUID();
        _zuniGuid = zuni->GetGUID();
        _missedChecks = 0;

        // nobody restarts the event while it runs: no gossip, no quest marker until Vol'jin is back (MoP f338746d)
        me->RemoveFlag(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_GOSSIP | UNIT_NPC_FLAG_QUESTGIVER);

        zarjira->AI()->SetGUID(me->GetGUID(), DATA_VOLJIN_GUID);
        Command(zarjira, ACTION_ZARJIRA_EVENT_START);
        Command(vanira, ACTION_HELPER_WALK_IN);

        _arrived = false;
        me->GetMotionMaster()->MovePoint(POINT_FIGHT, VoljinFightPos);
        _events.ScheduleEvent(EVENT_PRESENCE_CHECK, 10000);
        _events.ScheduleEvent(EVENT_WALK_TIMEOUT, 15000); // a walk that never reports must not stall the event
    }

    void ArrivedAtFightSpot()
    {
        if (_arrived)
            return;

        _arrived = true;
        me->SetHomePosition(me->GetPosition());
        if (Creature* zarjira = GetZarjira())
            me->SetFacingToObject(zarjira);
        _events.ScheduleEvent(EVENT_OPENING_YELL, 1000);
    }

    void MovementInform(uint32 type, uint32 pointId) override
    {
        if (type != POINT_MOTION_TYPE)
            return;

        switch (pointId)
        {
            case POINT_FIGHT:
                if (_phase == VOLJIN_OPENING)
                    ArrivedAtFightSpot();
                break;
            case POINT_EXIT_1:
                _exitStep = 1;
                break;
            case POINT_EXIT_2:
                _exitStep = 2;
                break;
            default:
                break;
        }
    }

    void DoAction(int32 const action) override
    {
        switch (action)
        {
            case ACTION_VOLJIN_FIRST_SPIRITS:
                if (Creature* vanira = GetVanira())
                    if (vanira->IsAIEnabled)
                        vanira->AI()->Talk(SAY_VANIRA_SPIRITS);
                break;
            case ACTION_VOLJIN_AT_50:
                if (_phase == VOLJIN_FIGHT)
                    StartDrain();
                break;
            case ACTION_VOLJIN_FIRE_OUT:
                if (_phase != VOLJIN_DRAIN || !_firesLeft)
                    break;
                if (--_firesLeft == 0)
                    EndDrain();
                break;
            case ACTION_VOLJIN_AT_10:
                if (_phase == VOLJIN_FIGHT)
                    StartFinal();
                break;
            case ACTION_VOLJIN_AT_2:
                DespawnBunny();
                me->InterruptNonMeleeSpells(false);
                _events.ScheduleEvent(EVENT_KILL_ZUNI, 2000);
                break;
            case ACTION_VOLJIN_ZARJIRA_DIED:
                if (_phase != VOLJIN_IDLE && _phase != VOLJIN_OUTRO)
                    StartOutro();
                break;
            default:
                break;
        }
    }

    void StopFightEvents()
    {
        _events.CancelEvent(EVENT_SHOOT);
        _events.CancelEvent(EVENT_SHADOW_SHOCK);
        me->InterruptNonMeleeSpells(false);
    }

    void ScheduleFightEvents()
    {
        _events.RescheduleEvent(EVENT_SHOOT, 4000);
        _events.RescheduleEvent(EVENT_SHADOW_SHOCK, urand(20000, 30000));
    }

    void SummonBunny()
    {
        DespawnBunny();
        if (Creature* bunny = me->SummonCreature(NPC_SEA_WITCH_CHANNEL_BUNNY, ChannelBunnyPos, TEMPSUMMON_MANUAL_DESPAWN))
        {
            _bunnyGuid = bunny->GetGUID();
            if (Creature* zarjira = GetZarjira())
                if (zarjira->IsAIEnabled)
                    zarjira->AI()->SetGUID(_bunnyGuid, DATA_BUNNY_GUID);
        }
    }

    void DespawnBunny()
    {
        if (Creature* bunny = ObjectAccessor::GetCreature(*me, _bunnyGuid))
            bunny->DespawnOrUnsummon();
        _bunnyGuid.Clear();
    }

    void DespawnFires()
    {
        for (ObjectGuid const& guid : _fireGuids)
            if (Creature* fire = ObjectAccessor::GetCreature(*me, guid))
                fire->DespawnOrUnsummon();
        _fireGuids.clear();
        _firesLeft = 0;
    }

    // whatever a run summoned, by entry: also what Zar'jira's or Vol'jin's own lists no longer hold
    void DespawnEventSummons()
    {
        DespawnAncientEnemySummons(me, NPC_MANIFESTATION_OF_SEA_WITCH);
        DespawnAncientEnemySummons(me, NPC_FIRE_OF_THE_SEAS);
        DespawnAncientEnemySummons(me, NPC_SEA_WITCH_CHANNEL_BUNNY);
    }

    // 50 %: Vanira and Zuni frozen, Vol'jin drained into the bunny, three fires feed her
    void StartDrain()
    {
        _phase = VOLJIN_DRAIN;
        StopFightEvents();
        Command(GetVanira(), ACTION_HELPER_FREEZE_KNOCKBACK);
        Command(GetZuni(), ACTION_HELPER_FREEZE);
        Command(GetZarjira(), ACTION_ZARJIRA_DRAIN);
        SummonBunny();
        _events.ScheduleEvent(EVENT_DRAIN_CHANNEL, 500);
        _events.ScheduleEvent(EVENT_DRAIN_FIRES, 1000);
    }

    void EndDrain()
    {
        _phase = VOLJIN_FIGHT;
        _fireGuids.clear();
        _firesLeft = 0;
        DespawnBunny();
        me->InterruptNonMeleeSpells(false);
        Command(GetZarjira(), ACTION_ZARJIRA_FIRES_OUT);
        Command(GetVanira(), ACTION_HELPER_UNFREEZE);
        Command(GetZuni(), ACTION_HELPER_UNFREEZE);
        ScheduleFightEvents();
    }

    // 10 %: Vol'jin drained again, Vanira frozen for a moment, Zuni runs for the fires
    void StartFinal()
    {
        _phase = VOLJIN_FINAL;
        StopFightEvents();
        Command(GetVanira(), ACTION_VANIRA_FREEZE_BRIEFLY);
        Command(GetZuni(), ACTION_ZUNI_RUN_FOR_THE_FIRES);
        SummonBunny();
        _events.ScheduleEvent(EVENT_FINAL_CHANNEL, 500);
    }

    void StartOutro()
    {
        _phase = VOLJIN_OUTRO;
        _events.Reset();
        DespawnFires();
        DespawnBunny();
        me->InterruptNonMeleeSpells(false);
        me->CombatStop(true);
        me->DeleteThreatList();
        me->SetUInt32Value(UNIT_FIELD_EMOTE_STATE, 0);
        Command(GetVanira(), ACTION_HELPER_STOP);
        // Vanira mourns, kneels, speaks and offers the way back on her own AI: it outlives Vol'jin's exit
        Command(GetVanira(), ACTION_VANIRA_OUTRO);

        // Vol'jin's lines inside Vanira's outro (MoP 3843702 / 3843703 timings), then he leaves
        _events.ScheduleEvent(EVENT_OUTRO_DONE, 4800);
    }

    // every way the event can fail ends here: the cast despawns and comes back fresh (each Reset sets the idle state)
    void ResetEvent()
    {
        _events.Reset();
        DespawnFires();
        DespawnBunny();
        Command(GetZarjira(), ACTION_ZARJIRA_DESPAWN_SPIRITS);
        DespawnEventSummons();

        for (Creature* creature : { GetZarjira(), GetVanira(), GetZuni() })
            if (creature && creature->IsAlive())
                creature->ForcedDespawn(0, Seconds(5));

        me->ForcedDespawn(0, Seconds(10));
    }

    void WhisperFirePrompt()
    {
        std::list<Player*> players;
        me->GetPlayerListInGrid(players, 80.0f);
        for (Player* player : players)
        {
            QuestStatus status = player->GetQuestStatus(QUEST_AN_ANCIENT_ENEMY);
            if (status == QUEST_STATUS_INCOMPLETE || status == QUEST_STATUS_COMPLETE)
                Talk(SAY_VOLJIN_FIRES, player->GetGUID());
        }
    }

    void UpdateAI(uint32 diff) override
    {
        if (_exitStep == 1)
        {
            _exitStep = 0;
            me->GetMotionMaster()->MovePoint(POINT_EXIT_2, VoljinExitPos2);
        }
        else if (_exitStep == 2)
        {
            _exitStep = 0;
            _events.Reset();
            // back after Vanira's gossip minute; his Reset brings the others back (MoP: Vol'jin respawns last)
            me->ForcedDespawn(1000, Seconds(120));
            return;
        }

        _events.Update(diff);

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_RESPAWN_OTHERS:
                    if (_phase == VOLJIN_IDLE)
                        RespawnOthers();
                    break;
                case EVENT_WALK_TIMEOUT:
                    if (_phase == VOLJIN_OPENING && !_arrived)
                    {
                        me->GetMotionMaster()->Clear();
                        me->NearTeleportTo(VoljinFightPos.GetPositionX(), VoljinFightPos.GetPositionY(),
                            VoljinFightPos.GetPositionZ(), me->GetOrientation());
                        ArrivedAtFightSpot();
                    }
                    break;
                case EVENT_OPENING_YELL:
                    Talk(SAY_VOLJIN_OPENING);
                    _events.ScheduleEvent(EVENT_ZARJIRA_REPLY, 12000);
                    break;
                case EVENT_ZARJIRA_REPLY:
                    if (Creature* zarjira = GetZarjira())
                        if (zarjira->IsAIEnabled)
                            zarjira->AI()->Talk(SAY_ZARJIRA_OPENING);
                    me->SetUInt32Value(UNIT_FIELD_EMOTE_STATE, EMOTE_STATE_READY1H);
                    _events.ScheduleEvent(EVENT_ZUNI_STEPS_IN, 1000);
                    _events.ScheduleEvent(EVENT_ENGAGE, 16000);
                    break;
                case EVENT_ZUNI_STEPS_IN:
                    Command(GetZuni(), ACTION_HELPER_WALK_IN);
                    break;
                case EVENT_ENGAGE:
                {
                    Creature* zarjira = GetZarjira();
                    if (!zarjira || !zarjira->IsAlive())
                    {
                        ResetEvent();
                        return;
                    }
                    _phase = VOLJIN_FIGHT;
                    Command(zarjira, ACTION_ZARJIRA_ENGAGE);
                    Command(GetVanira(), ACTION_HELPER_ATTACK);
                    Command(GetZuni(), ACTION_HELPER_ATTACK);
                    AttackStartNoMove(zarjira);
                    ScheduleFightEvents();
                    break;
                }
                case EVENT_SHOOT:
                    if (Creature* zarjira = GetZarjira())
                        if (!me->HasUnitState(UNIT_STATE_CASTING))
                            DoCast(zarjira, SPELL_SHOOT);
                    _events.ScheduleEvent(EVENT_SHOOT, urand(3000, 4000));
                    break;
                case EVENT_SHADOW_SHOCK:
                    if (Creature* zarjira = GetZarjira())
                        DoCast(zarjira, SPELL_SHADOW_SHOCK);
                    _events.ScheduleEvent(EVENT_SHADOW_SHOCK, urand(20000, 30000));
                    break;
                case EVENT_PRESENCE_CHECK:
                {
                    if (_phase == VOLJIN_IDLE || _phase == VOLJIN_OUTRO)
                        break;
                    Creature* zarjira = GetZarjira();
                    if (zarjira && zarjira->IsAlive() && IsAncientEnemyPlayerPresent(zarjira, 80.0f))
                        _missedChecks = 0;
                    else if (++_missedChecks >= 3)
                    {
                        // nobody on the quest near her for ~30 s: dead, gone, logged out or abandoned (MoP 7474e4b0)
                        ResetEvent();
                        return;
                    }
                    else
                        Command(zarjira, ACTION_ZARJIRA_DESPAWN_SPIRITS); // her spirits do not wait for the reset (ours)
                    _events.ScheduleEvent(EVENT_PRESENCE_CHECK, 10000);
                    break;
                }
                case EVENT_DRAIN_CHANNEL:
                    if (Creature* bunny = ObjectAccessor::GetCreature(*me, _bunnyGuid))
                        DoCast(bunny, SPELL_DELUGE_OF_SHADOW, true);
                    break;
                case EVENT_DRAIN_FIRES:
                    Command(GetZarjira(), ACTION_ZARJIRA_IMMUNE);
                    DespawnFires();
                    for (Position const& pos : FireOfTheSeasPos)
                        if (Creature* fire = me->SummonCreature(NPC_FIRE_OF_THE_SEAS, pos, TEMPSUMMON_MANUAL_DESPAWN))
                            _fireGuids.push_back(fire->GetGUID());
                    _firesLeft = uint8(_fireGuids.size());
                    WhisperFirePrompt();
                    if (!_firesLeft)
                        EndDrain();
                    break;
                case EVENT_FINAL_CHANNEL:
                    if (Creature* bunny = ObjectAccessor::GetCreature(*me, _bunnyGuid))
                        DoCast(bunny, SPELL_DELUGE_OF_SHADOW, true);
                    Command(GetZarjira(), ACTION_ZARJIRA_FREEZE_FINAL);
                    break;
                case EVENT_KILL_ZUNI:
                    Command(GetZarjira(), ACTION_ZARJIRA_KILL_ZUNI);
                    Command(GetZuni(), ACTION_ZUNI_KILLED);
                    // free again: Vanira and Vol'jin finish her
                    if (Creature* zarjira = GetZarjira())
                        DoCast(zarjira, SPELL_SHADOW_SHOCK, true);
                    ScheduleFightEvents();
                    break;
                case EVENT_OUTRO_DONE:
                    Talk(SAY_VOLJIN_DONE);
                    _events.ScheduleEvent(EVENT_OUTRO_FATHER, 7000);
                    break;
                case EVENT_OUTRO_FATHER:
                    Talk(SAY_VOLJIN_FATHER);
                    _events.ScheduleEvent(EVENT_OUTRO_RETURN, 8000);
                    break;
                case EVENT_OUTRO_RETURN:
                    Talk(SAY_VOLJIN_RETURN);
                    _events.ScheduleEvent(EVENT_OUTRO_LEAVE, 9400);
                    break;
                case EVENT_OUTRO_LEAVE:
                    me->GetMotionMaster()->MovePoint(POINT_EXIT_1, VoljinExitPos1);
                    // the walk takes ~25 s; one that never reports must not leave him on the hill for good
                    _events.ScheduleEvent(EVENT_EXIT_TIMEOUT, 40000);
                    break;
                case EVENT_EXIT_TIMEOUT:
                    _exitStep = 0;
                    me->ForcedDespawn(0, Seconds(120));
                    return;
                default:
                    break;
            }
        }
    }

private:
    EventMap _events;
    VoljinPhase _phase = VOLJIN_IDLE;
    ObjectGuid _zarjiraGuid;
    ObjectGuid _vaniraGuid;
    ObjectGuid _zuniGuid;
    ObjectGuid _bunnyGuid;
    GuidVector _fireGuids;
    uint8 _firesLeft = 0;
    uint8 _missedChecks = 0;
    uint8 _exitStep = 0;
    bool _arrived = false;
};

/*######
## Vol'jin's visions in his hut at Darkspear Hold (TrinityCore master zone_durotar.cpp npc_voljin_garrosh_vision /
## npc_voljin_thrall_vision, the retail scripts, on Legion's API)
##
## Two Vol'jins 38966 on one spot, layered as the TDB (12.1.0) has them: the copy with Generic Quest Invisibility 1 (49414)
## is seen through See Quest Invis 1 (73147: Darkspear Hold areas while 24814 is not taken), the copy with 49415 through
## 73148 (from 24814 complete). The first shows the Garrosh vision when a More Than Expected is handed in to him and on his
## gossip (menu 11112); the second the Thrall vision when An Ancient Enemy is handed in and on his gossip (menu 11127).
## While a vision plays his menu is 11126 (no option). The figures stand hidden (78718, nothing detects it) and are shown
## for the scene with 49414 / 49415, so only players in that copy's layer see them.
######*/

enum VoljinVisionData
{
    NPC_VISION_OF_GARROSH               = 38938,
    NPC_VISION_OF_VOLJIN                = 38953,
    NPC_VISION_OF_THRALL                = 38939,
    NPC_ECHO_ISLES_QUEST_BUNNY          = 38003,

    GO_VISION_BRAZIER_GARROSH           = 202434,
    GO_VISION_BRAZIER_THRALL            = 202444,

    GOSSIP_MENU_GARROSH_VISION          = 11112,
    GOSSIP_MENU_THRALL_VISION           = 11127,
    GOSSIP_MENU_VISION_IN_PROGRESS      = 11126,

    QUEST_MORE_THAN_EXPECTED_WARRIOR    = 24643,
    QUEST_MORE_THAN_EXPECTED_MAGE       = 24755,
    QUEST_MORE_THAN_EXPECTED_SHAMAN     = 24763,
    QUEST_MORE_THAN_EXPECTED_ROGUE      = 24775,
    QUEST_MORE_THAN_EXPECTED_HUNTER     = 24781,
    QUEST_MORE_THAN_EXPECTED_PRIEST     = 24787,
    QUEST_MORE_THAN_EXPECTED_DRUID      = 24769,
    QUEST_MORE_THAN_EXPECTED_WARLOCK    = 26277,
    QUEST_MORE_THAN_EXPECTED_MONK       = 31163,

    SPELL_RITES_OF_VISION               = 73169,
    SPELL_VOLJINS_VISION_SMOKE          = 73158,
    SPELL_GENERIC_QUEST_INVISIBILITY_1  = 49414,
    SPELL_GENERIC_QUEST_INVISIBILITY_2  = 49415,
    SPELL_GENERIC_QUEST_INVISIBILITY_8  = 78718,

    // TrinityCore's Vol'jin groups 0-14 are Legion's 4-18 (Legion keeps its own group 3 timer row on 38966)
    VOLJIN_VISION_TEXT_OFFSET           = 4,

    DATA_VISION_MENU                    = 1,
};

float const VoljinVisionFacing = 3.97935f;

class npc_echo_isles_voljin_vision : public CreatureScript
{
public:
    npc_echo_isles_voljin_vision() : CreatureScript("npc_echo_isles_voljin_vision") { }

    struct npc_echo_isles_voljin_visionAI : public ScriptedAI
    {
        npc_echo_isles_voljin_visionAI(Creature* creature) : ScriptedAI(creature) { }

        enum VisionSpeaker
        {
            SPEAKER_VOLJIN,
            SPEAKER_GARROSH,
            SPEAKER_VISION_OF_VOLJIN,
            SPEAKER_THRALL,
        };

        void Reset() override
        {
            // an evade or respawn in the middle of a scene: hide the figures again
            if (_running)
                EndScene();

            _events.Reset();
            _running = false;
            _step = 0;
        }

        // the copy's layer comes from its spawn aura (creature_addon): 49415 = the post-24814 copy
        bool IsThrallCopy() const { return me->HasAura(SPELL_GENERIC_QUEST_INVISIBILITY_2); }

        uint32 GetData(uint32 type) const override
        {
            if (type != DATA_VISION_MENU)
                return 0;
            if (_running)
                return GOSSIP_MENU_VISION_IN_PROGRESS;
            return IsThrallCopy() ? GOSSIP_MENU_THRALL_VISION : GOSSIP_MENU_GARROSH_VISION;
        }

        Creature* FindBunny() const
        {
            uint32 const layerAura = IsThrallCopy() ? SPELL_GENERIC_QUEST_INVISIBILITY_2 : SPELL_GENERIC_QUEST_INVISIBILITY_1;
            std::list<Creature*> bunnies;
            me->GetCreatureListWithEntryInGrid(bunnies, NPC_ECHO_ISLES_QUEST_BUNNY, 10.0f);
            for (Creature* bunny : bunnies)
                if (bunny->HasAura(layerAura))
                    return bunny;
            return bunnies.empty() ? nullptr : bunnies.front();
        }

        void StartScene()
        {
            _running = true;
            _step = 0;
            _thrall = IsThrallCopy();

            _figure1Guid.Clear();
            _figure2Guid.Clear();
            _bunnyGuid.Clear();
            _brazierGuid.Clear();

            if (_thrall)
            {
                if (Creature* thrall = me->FindNearestCreature(NPC_VISION_OF_THRALL, 10.0f))
                    _figure1Guid = thrall->GetGUID();
                if (GameObject* brazier = me->FindNearestGameObject(GO_VISION_BRAZIER_THRALL, 10.0f))
                    _brazierGuid = brazier->GetGUID();
            }
            else
            {
                if (Creature* garrosh = me->FindNearestCreature(NPC_VISION_OF_GARROSH, 10.0f))
                    _figure1Guid = garrosh->GetGUID();
                if (Creature* voljin = me->FindNearestCreature(NPC_VISION_OF_VOLJIN, 10.0f))
                    _figure2Guid = voljin->GetGUID();
                if (GameObject* brazier = me->FindNearestGameObject(GO_VISION_BRAZIER_GARROSH, 10.0f))
                    _brazierGuid = brazier->GetGUID();
            }
            if (Creature* bunny = FindBunny())
                _bunnyGuid = bunny->GetGUID();

            _events.Reset();
            _events.ScheduleEvent(1, 0);
        }

        void OnQuestReward(Player* /*player*/, Quest const* quest) override
        {
            if (_running)
                return;

            switch (quest->GetQuestId())
            {
                case QUEST_MORE_THAN_EXPECTED_WARRIOR:
                case QUEST_MORE_THAN_EXPECTED_MAGE:
                case QUEST_MORE_THAN_EXPECTED_SHAMAN:
                case QUEST_MORE_THAN_EXPECTED_ROGUE:
                case QUEST_MORE_THAN_EXPECTED_HUNTER:
                case QUEST_MORE_THAN_EXPECTED_PRIEST:
                case QUEST_MORE_THAN_EXPECTED_DRUID:
                case QUEST_MORE_THAN_EXPECTED_WARLOCK:
                case QUEST_MORE_THAN_EXPECTED_MONK:
                    if (!IsThrallCopy())
                        StartScene();
                    break;
                case QUEST_AN_ANCIENT_ENEMY:
                    if (IsThrallCopy())
                        StartScene();
                    break;
                default:
                    break;
            }
        }

        void sGossipSelect(Player* player, uint32 menuId, uint32 /*gossipListId*/) override
        {
            if (menuId != GOSSIP_MENU_GARROSH_VISION && menuId != GOSSIP_MENU_THRALL_VISION)
                return;

            player->PlayerTalkClass->SendCloseGossip();
            // sGossipSelect runs before the menu's conditions are checked: repeat the TDB gate (conditions 15 11112 / 11127)
            if (_running || menuId != GetData(DATA_VISION_MENU) || !CanReplay(player, menuId))
                return;
            StartScene();
        }

        static bool CanReplay(Player* player, uint32 menuId)
        {
            if (menuId == GOSSIP_MENU_THRALL_VISION)
                return player->GetQuestRewardStatus(QUEST_AN_ANCIENT_ENEMY);

            for (uint32 questId : { uint32(QUEST_MORE_THAN_EXPECTED_WARRIOR), uint32(QUEST_MORE_THAN_EXPECTED_MAGE),
                uint32(QUEST_MORE_THAN_EXPECTED_SHAMAN), uint32(QUEST_MORE_THAN_EXPECTED_ROGUE), uint32(QUEST_MORE_THAN_EXPECTED_HUNTER),
                uint32(QUEST_MORE_THAN_EXPECTED_PRIEST), uint32(QUEST_MORE_THAN_EXPECTED_DRUID),
                uint32(QUEST_MORE_THAN_EXPECTED_WARLOCK), uint32(QUEST_MORE_THAN_EXPECTED_MONK) })
                if (player->GetQuestRewardStatus(questId))
                    return true;
            return false;
        }

        Creature* Speaker(VisionSpeaker speaker) const
        {
            switch (speaker)
            {
                case SPEAKER_VOLJIN:
                    return me;
                case SPEAKER_GARROSH:
                case SPEAKER_THRALL:
                    return ObjectAccessor::GetCreature(*me, _figure1Guid);
                case SPEAKER_VISION_OF_VOLJIN:
                    return ObjectAccessor::GetCreature(*me, _figure2Guid);
                default:
                    return nullptr;
            }
        }

        void Say(VisionSpeaker speaker, uint8 group)
        {
            if (speaker == SPEAKER_VOLJIN)
            {
                Talk(group + VOLJIN_VISION_TEXT_OFFSET);
                return;
            }

            if (Creature* figure = Speaker(speaker))
                if (figure->IsAIEnabled)
                    figure->AI()->Talk(group);
        }

        void ShowFigure(ObjectGuid const& guid, bool show)
        {
            Creature* figure = ObjectAccessor::GetCreature(*me, guid);
            if (!figure)
                return;

            uint32 const layerAura = _thrall ? SPELL_GENERIC_QUEST_INVISIBILITY_2 : SPELL_GENERIC_QUEST_INVISIBILITY_1;
            if (show)
            {
                figure->CastSpell(figure, layerAura, true);
                figure->RemoveAurasDueToSpell(SPELL_GENERIC_QUEST_INVISIBILITY_8);
            }
            else
            {
                figure->CastSpell(figure, SPELL_GENERIC_QUEST_INVISIBILITY_8, true);
                figure->RemoveAurasDueToSpell(layerAura);
            }
        }

        void SetSmoke(bool on)
        {
            me->RemoveAurasDueToSpell(SPELL_RITES_OF_VISION);
            if (on)
                me->CastSpell(me, SPELL_RITES_OF_VISION, true);

            if (Creature* bunny = ObjectAccessor::GetCreature(*me, _bunnyGuid))
            {
                if (on)
                    bunny->CastSpell(bunny, SPELL_VOLJINS_VISION_SMOKE, true);
                else
                    bunny->RemoveAurasDueToSpell(SPELL_VOLJINS_VISION_SMOKE);
            }

            if (GameObject* brazier = ObjectAccessor::GetGameObject(*me, _brazierGuid))
                brazier->SetGoState(on ? GO_STATE_ACTIVE : GO_STATE_READY);
        }

        void EndScene()
        {
            SetSmoke(false);
            ShowFigure(_figure1Guid, false);
            ShowFigure(_figure2Guid, false);
        }

        // TrinityCore's steps: what happens, then the wait before the next step (ms)
        uint32 RunGarroshStep(uint32 step)
        {
            switch (step)
            {
                case 1:  me->SetFacingTo(VoljinVisionFacing); Say(SPEAKER_VOLJIN, 0);  return 3000;
                case 2:  SetSmoke(true);                                                return 4000;
                case 3:  ShowFigure(_figure1Guid, true);                                return 1000;
                case 4:  Say(SPEAKER_GARROSH, 0);                                       return 7000;
                case 5:  ShowFigure(_figure2Guid, true);                                return 4000;
                case 6:  Say(SPEAKER_VISION_OF_VOLJIN, 0);                              return 11000;
                case 7:  Say(SPEAKER_VISION_OF_VOLJIN, 1);                              return 6000;
                case 8:  Say(SPEAKER_GARROSH, 1);                                       return 11000;
                case 9:  Say(SPEAKER_VISION_OF_VOLJIN, 2);                              return 11000;
                case 10: Say(SPEAKER_GARROSH, 2);                                       return 16000;
                case 11: Say(SPEAKER_VISION_OF_VOLJIN, 3);                              return 16000;
                case 12: Say(SPEAKER_VISION_OF_VOLJIN, 4);                              return 15000;
                case 13: Say(SPEAKER_VISION_OF_VOLJIN, 5);                              return 17000;
                case 14: Say(SPEAKER_GARROSH, 3);                                       return 3000;
                case 15: Say(SPEAKER_GARROSH, 4);                                       return 3000;
                case 16: Say(SPEAKER_VISION_OF_VOLJIN, 6);                              return 9000;
                case 17: EndScene();                                                    return 2000;
                case 18: me->SetFacingTo(me->GetHomePosition().GetOrientation()); Say(SPEAKER_VOLJIN, 1); return 9000;
                case 19: Say(SPEAKER_VOLJIN, 2);                                        return 16000;
                case 20: Say(SPEAKER_VOLJIN, 3);                                        return 8000;
                default:                                                                return 0;
            }
        }

        uint32 RunThrallStep(uint32 step)
        {
            switch (step)
            {
                case 1:  Say(SPEAKER_VOLJIN, 4);                                        return 9000;
                case 2:  Say(SPEAKER_VOLJIN, 5);                                        return 8000;
                case 3:  Say(SPEAKER_VOLJIN, 6);                                        return 7000;
                case 4:  me->SetFacingTo(VoljinVisionFacing); SetSmoke(true); ShowFigure(_figure1Guid, true); return 5000;
                case 5:  Say(SPEAKER_THRALL, 0);                                        return 4000;
                case 6:  Say(SPEAKER_VOLJIN, 7);                                        return 6000;
                case 7:  Say(SPEAKER_THRALL, 1);                                        return 11000;
                case 8:  Say(SPEAKER_VOLJIN, 8);                                        return 18000;
                case 9:  Say(SPEAKER_THRALL, 2);                                        return 6000;
                case 10: Say(SPEAKER_THRALL, 3);                                        return 12000;
                case 11: Say(SPEAKER_THRALL, 4);                                        return 18000;
                case 12: Say(SPEAKER_THRALL, 5);                                        return 17000;
                case 13: Say(SPEAKER_THRALL, 6);                                        return 9000;
                case 14: Say(SPEAKER_VOLJIN, 9);                                        return 11000;
                case 15: Say(SPEAKER_THRALL, 7);                                        return 6000;
                case 16: EndScene(); me->SetFacingTo(me->GetHomePosition().GetOrientation()); Say(SPEAKER_VOLJIN, 10); return 8000;
                case 17: Say(SPEAKER_VOLJIN, 11);                                       return 9000;
                case 18: Say(SPEAKER_VOLJIN, 12);                                       return 17000;
                case 19: Say(SPEAKER_VOLJIN, 13);                                       return 11000;
                case 20: Say(SPEAKER_VOLJIN, 14);                                       return 11000;
                default:                                                                return 0;
            }
        }

        void UpdateAI(uint32 diff) override
        {
            if (!_running)
                return;

            _events.Update(diff);

            while (_events.ExecuteEvent())
            {
                ++_step;
                uint32 wait = _thrall ? RunThrallStep(_step) : RunGarroshStep(_step);
                if (!wait)
                {
                    // the scene is over: the copy's own menu (with its replay option) is back
                    _running = false;
                    _step = 0;
                    return;
                }
                _events.ScheduleEvent(1, wait);
            }
        }

    private:
        EventMap _events;
        ObjectGuid _figure1Guid;   // Garrosh or Thrall
        ObjectGuid _figure2Guid;   // the vision of Vol'jin (Garrosh scene)
        ObjectGuid _bunnyGuid;
        ObjectGuid _brazierGuid;
        uint32 _step = 0;
        bool _running = false;
        bool _thrall = false;
    };

    // the menu follows the copy and the scene (TrinityCore sets it with SetGossipMenuId; Legion's menu is per template)
    bool OnGossipHello(Player* player, Creature* creature) override
    {
        uint32 menuId = creature->IsAIEnabled ? creature->AI()->GetData(DATA_VISION_MENU) : GOSSIP_MENU_VISION_IN_PROGRESS;
        player->PrepareGossipMenu(creature, menuId, true);
        player->SendPreparedGossip(creature);
        return true;
    }

    CreatureAI* GetAI(Creature* creature) const override
    {
        return new npc_echo_isles_voljin_visionAI(creature);
    }
};

void AddSC_echo_isles()
{
    new npc_echo_isles_voljin_vision();
    RegisterCreatureAI(npc_echo_isles_voljin_ancient_enemy);
    RegisterCreatureAI(npc_echo_isles_zarjira);
    RegisterCreatureAI(npc_echo_isles_vanira_ancient_enemy);
    RegisterCreatureAI(npc_echo_isles_ancient_enemy_helper);
    RegisterCreatureAI(npc_echo_isles_manifestation_of_the_sea_witch);
    RegisterCreatureAI(npc_echo_isles_sea_witch_channel_bunny);
    RegisterCreatureAI(npc_echo_isles_fire_of_the_seas);
}
