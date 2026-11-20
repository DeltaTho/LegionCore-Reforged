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

// Searing Gorge: the Grimesilt Dig Site and Lunk (Dig-Boss Dinwhisker, Lunk's adventures, Rendan's Weakness).
// Research: internal notes A-grimesilt-lunk.md (sections 0, 1 and 3), coders\grimesilt-lunk.md.

#include "ScriptMgr.h"
#include "ScriptedCreature.h"
#include "ObjectAccessor.h"
#include "Player.h"
#include "TemporarySummon.h"
#include "MotionMaster.h"
#include "SmartAI.h"
#include "GameObject.h"
#include "Map.h"
#include "zone_hillsbrad_scene.h"   // TalkToPlayer: a line to one player only (Legion's creature_text has no personal range)

/*######
## Reward-spell summons: the runaway Lunk (Lunk No Kill 27957, 88212) and the Image of Archduke Calcinder (Dig-Boss
## Dinwhisker 27964, 88220)
######*/

// Both quests carry QUEST_FLAGS_PLAYER_CAST_ON_COMPLETE (0x200000). With that flag honoured (Player::RewardQuest, the port's
// core commit, ruling G2) the player casts the reward spell: he is the summoner, and the summon, personal through its
// SummonProperties 2841 (flag 0x10), is his alone. Without it the quest giver casts the spell, the summon is personal to the
// giver and nobody sees it; the spell's unit target (the player) is then the summon's target GUID (WorldObject::SummonCreature
// -> Map::SummonCreature -> SetTargetGUID), and he is made its viewer here, so the scene plays either way.
static Player* GetRewardSummonViewer(Creature* me, Unit* summoner)
{
    if (summoner && summoner->IsPlayer())
        return summoner->ToPlayer();

    Player* player = ObjectAccessor::GetPlayer(*me, me->GetTargetGUID());
    if (!player)
        return nullptr;

    me->AddPlayerInPersonnalVisibilityList(player->GetGUID());
    me->UpdateObjectVisibility();
    return player;
}

enum SearingGorgeRewardScenes
{
    SPELL_CALCINDER_FIRE_VISUAL     = 88221,

    // 47301 Image of Archduke Calcinder: BT 47690-47693 (yells)
    SAY_IMAGE_WORTHLESS             = 10,
    SAY_IMAGE_BACKS_AND_SHOVELS     = 11,
    SAY_IMAGE_DIG_WIDE              = 12,
    SAY_IMAGE_SUCCEED               = 13,

    EVENT_IMAGE_LINE_1              = 1,
    EVENT_IMAGE_LINE_2,
    EVENT_IMAGE_LINE_3,
    EVENT_IMAGE_LINE_4,
    EVENT_IMAGE_FADE,

    // 47299 Lunk, running off: BT 47424, 47425 (yells)
    SAY_RUNAWAY_QUITS               = 10,
    SAY_RUNAWAY_ADVENTURES          = 11,

    EVENT_RUNAWAY_QUITS             = 1,
    EVENT_RUNAWAY_START,
    EVENT_RUNAWAY_ADVENTURES,
    EVENT_RUNAWAY_LEAVE,

    POINT_RUNAWAY_CAMP_CORNER       = 1,
    POINT_RUNAWAY_WEST_SIDE,
    POINT_RUNAWAY_ROAD,
    POINT_RUNAWAY_GONE,
};

// The runaway's route (MoP b9dd8f5a, ours): round the camp's south-west corner, along its west side, down to the road, then off
// to the south-west. The camp's NPCs stand at MoP's coordinates in Legion.
Position const RunawayCampCorner    = { -6900.0f, -1863.0f, 252.4f, 0.0f };
Position const RunawayWestSide      = { -6904.0f, -1840.0f, 246.1f, 0.0f };
Position const RunawayRoad          = { -6900.0f, -1828.0f, 242.7f, 0.0f };
Position const RunawayGone          = { -6945.0f, -1783.0f, 241.8f, 0.0f };
float const RunawayFacingCamp       = 4.967f;

// 47301 - Image of Archduke Calcinder (88220, the reward spell of Dig-Boss Dinwhisker 27964)
// What the player sees (sourced: wiki 27964 "On complete", BT 47690-47693; the line offsets are Legion's own sniffed text rows,
// creature_text 47301 group 3: 2.0, 7.8, 13.0 and 19.1 s after the image appears): when he hands in the ember, Jack Rockleg
// says "Let's see what this ember does... whaaaa?" (Jack's SmartAI), the image of Archduke Calcinder appears over the campfire
// (spell_target_position 88220), burns (88221) and yells its four lines at him, then fades. Ours (MoP 56e7c0c0): the fire
// visual on appearing, the fade 5 s after the last line; the lines to this player only (bystanders cannot see the image).
struct npc_sg_calcinder_image : public ScriptedAI
{
    npc_sg_calcinder_image(Creature* creature) : ScriptedAI(creature) { }

    void IsSummonedBy(Unit* summoner) override
    {
        Player* player = GetRewardSummonViewer(me, summoner);
        if (!player)
        {
            me->DespawnOrUnsummon();
            return;
        }

        _playerGUID = player->GetGUID();
        me->SetReactState(REACT_PASSIVE);
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);
        DoCast(me, SPELL_CALCINDER_FIRE_VISUAL, true);

        _events.Reset();
        _events.ScheduleEvent(EVENT_IMAGE_LINE_1, 2000);
        _events.ScheduleEvent(EVENT_IMAGE_LINE_2, 7781);
        _events.ScheduleEvent(EVENT_IMAGE_LINE_3, 13000);
        _events.ScheduleEvent(EVENT_IMAGE_LINE_4, 19125);
        _events.ScheduleEvent(EVENT_IMAGE_FADE, 24125);
    }

    void Reset() override { }
    void MoveInLineOfSight(Unit* /*who*/) override { }
    void AttackStart(Unit* /*who*/) override { }
    void EnterEvadeMode() override { }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);
        while (uint32 eventId = _events.ExecuteEvent())
        {
            Player* player = ObjectAccessor::GetPlayer(*me, _playerGUID);
            switch (eventId)
            {
                case EVENT_IMAGE_LINE_1:
                    TalkToPlayer(me, SAY_IMAGE_WORTHLESS, player);
                    break;
                case EVENT_IMAGE_LINE_2:
                    TalkToPlayer(me, SAY_IMAGE_BACKS_AND_SHOVELS, player);
                    break;
                case EVENT_IMAGE_LINE_3:
                    TalkToPlayer(me, SAY_IMAGE_DIG_WIDE, player);
                    break;
                case EVENT_IMAGE_LINE_4:
                    TalkToPlayer(me, SAY_IMAGE_SUCCEED, player);
                    break;
                case EVENT_IMAGE_FADE:
                    me->DespawnOrUnsummon();
                    break;
                default:
                    break;
            }
        }
    }

private:
    EventMap _events;
    ObjectGuid _playerGUID;
};

// 47299 - Lunk, running off (88212, the reward spell of Lunk No Kill 27957)
// What the player sees (sourced: BT 47424 / 47425; the wiki's 27957 notes and Wowhead 47429 2011-11-27 [+25]: Lunk quits and
// runs off; Legion's own sniffed text row 47299 group 3 has the second line 8.6 s after he appears): the camp Lunk is gone for
// him (spell_area 88176 no longer fits), and a Lunk at the camp Lunk's spot (spell_target_position 88212, TDB) yells "Lunk tired
// of all this killing! Lunk quits!", runs round the camp down to the road, turns to the camp, yells "Lunk going to find some
// real adventures!" and runs off to the south-west. Ours: the route and its timings (MoP's), the lines to this player only
// (bystanders cannot see him), passive and unattackable. The spell's 2 minutes are the backstop.
struct npc_sg_runaway_lunk : public ScriptedAI
{
    npc_sg_runaway_lunk(Creature* creature) : ScriptedAI(creature) { }

    void IsSummonedBy(Unit* summoner) override
    {
        Player* player = GetRewardSummonViewer(me, summoner);
        if (!player)
        {
            me->DespawnOrUnsummon();
            return;
        }

        _playerGUID = player->GetGUID();
        me->SetReactState(REACT_PASSIVE);
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);
        _events.Reset();
        _events.ScheduleEvent(EVENT_RUNAWAY_QUITS, 500);
        _events.ScheduleEvent(EVENT_RUNAWAY_START, 1500);
    }

    void Reset() override { }
    void MoveInLineOfSight(Unit* /*who*/) override { }
    void AttackStart(Unit* /*who*/) override { }
    void EnterEvadeMode() override { }

    void MovementInform(uint32 type, uint32 id) override
    {
        if (type != POINT_MOTION_TYPE)
            return;

        switch (id)
        {
            case POINT_RUNAWAY_CAMP_CORNER:
                RunTo(POINT_RUNAWAY_WEST_SIDE, RunawayWestSide);
                break;
            case POINT_RUNAWAY_WEST_SIDE:
                RunTo(POINT_RUNAWAY_ROAD, RunawayRoad);
                break;
            case POINT_RUNAWAY_ROAD:
                me->SetFacingTo(RunawayFacingCamp);
                _events.ScheduleEvent(EVENT_RUNAWAY_ADVENTURES, 500);
                _events.ScheduleEvent(EVENT_RUNAWAY_LEAVE, 3000);
                break;
            case POINT_RUNAWAY_GONE:
                me->DespawnOrUnsummon();
                break;
            default:
                break;
        }
    }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);
        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_RUNAWAY_QUITS:
                    TalkToPlayer(me, SAY_RUNAWAY_QUITS, ObjectAccessor::GetPlayer(*me, _playerGUID));
                    break;
                case EVENT_RUNAWAY_START:
                    RunTo(POINT_RUNAWAY_CAMP_CORNER, RunawayCampCorner);
                    break;
                case EVENT_RUNAWAY_ADVENTURES:
                    TalkToPlayer(me, SAY_RUNAWAY_ADVENTURES, ObjectAccessor::GetPlayer(*me, _playerGUID));
                    break;
                case EVENT_RUNAWAY_LEAVE:
                    RunTo(POINT_RUNAWAY_GONE, RunawayGone);
                    break;
                default:
                    break;
            }
        }
    }

private:
    void RunTo(uint32 pointId, Position const& pos)
    {
        me->SetWalk(false);
        me->GetMotionMaster()->Clear();
        me->GetMotionMaster()->MovePoint(pointId, pos);
    }

    EventMap _events;
    ObjectGuid _playerGUID;
};

/*######
## Dig-Boss Dinwhisker (27964): he rides in after a dozen dig-site kills; each player there gets his own Dark Ember
######*/

enum SearingGorgeDinwhisker
{
    NPC_DIG_BOSS_DINWHISKER         = 47271,
    NPC_DARK_IRON_FOOTMAN           = 47275,
    NPC_DARK_IRON_EXCAVATOR         = 47276,

    GO_DARK_EMBER                   = 206573,
    ITEM_DARK_EMBER                 = 62806,
    QUEST_DIG_BOSS_DINWHISKER       = 27964,

    SPELL_DINWHISKER_CHARGE         = 22120,
    SPELL_DINWHISKER_BATTLE_SHOUT   = 32064,

    SAY_DINWHISKER_ARRIVE           = 0,    // BT 47398 "What in hell's name is going on out here?" (new group 0)
    SAY_DINWHISKER_AGGRO            = 1,    // BT 50365 "So you're the ones causing all that ruckus!" (Legion's group 1)

    PATH_DINWHISKER                 = 4727100,
    ACTION_DINWHISKER_ARRIVE        = 1,

    DINWHISKER_KILLS_NEEDED         = 12,
    DINWHISKER_LIFETIME_MS          = 5 * MINUTE * IN_MILLISECONDS,
    EMBER_WINDOW_MS                 = 2 * MINUTE * IN_MILLISECONDS,

    EVENT_DINWHISKER_BATTLE_SHOUT   = 1,

    ZONE_SG_SEARING_GORGE              = 51,
    MAP_SG_EASTERN_KINGDOMS            = 0,
};

// Where Dinwhisker rides in: the west end of the dig (Wowhead pin 52.4,45.2, the westmost of his pins; z from the terrain)
Position const DinwhiskerArrivalPos = { -6772.4f, -1492.1f, 180.7f, 5.0f };

// The dig site's count. Legion has no per-spawn ScriptName for MoP's controller bunny, so the count lives here. Legion splits the
// continents into per-zone maps with their own threads; only deaths in zone 51 count, so the count is touched by the Searing Gorge
// map's thread only (the dwarves' and the boss's JustDied run on their map). A restart loses it (ours, harmless).
struct DinwhiskerDigSite
{
    uint32 Kills = 0;
    ObjectGuid Boss;
};
static DinwhiskerDigSite DigSite;

static bool IsDinwhiskerOut(Map* map)
{
    if (!DigSite.Boss)
        return false;
    if (Creature* boss = map->GetCreature(DigSite.Boss))
        if (boss->IsAlive())
            return true;
    DigSite.Boss.Clear();
    return false;
}

// 47271 - Dig-Boss Dinwhisker (summoned by the dig site's count, npc_sg_dig_site_dwarf)
// What the player sees (sourced: Wowhead comments of 27964 / 47271, 2010-11-24 [+184] [+131], 2011-01-11 [+13], 2012-12-28, and
// the wiki's quest notes; Legion's own sniffed text row 47271 group 3 has the arrival yell 141 ms after he appears): after about
// a dozen Dark Iron Footmen and Excavators die he rides in on his black ram (mount 2784, both TDBs) from the west end yelling
// "What in hell's name is going on out here?" and circles the dig counter-clockwise (waypoint_data 4727100, on his Wowhead pins;
// Legion's waypoint movement keeps his home where he walks, so a pull anywhere on the loop does not leash him back to the west
// end, and after an evade the loop resumes from the idle slot); when attacked he yells "So you're the ones causing all that
// ruckus!" (once per arrival), charges and uses Battle Shout, his two spells (Legion's creature_template_spell, which the generic
// AI cast before). Out of combat for 5 minutes he leaves (TEMPSUMMON_TIMED_OR_DEAD, ours); his corpse stays the usual time.
struct npc_sg_dig_boss_dinwhisker : public ScriptedAI
{
    npc_sg_dig_boss_dinwhisker(Creature* creature) : ScriptedAI(creature) { }

    void DoAction(int32 action) override
    {
        if (action != ACTION_DINWHISKER_ARRIVE)
            return;

        // Active: the dwarves that bring him stand up to 200 yd from the west end, where nobody may be to keep his grid updating;
        // his loop and his 5 minutes run regardless
        me->setActive(true);
        Talk(SAY_DINWHISKER_ARRIVE);
        me->SetWalk(true);
        me->GetMotionMaster()->MovePath(PATH_DINWHISKER, true);
    }

    void Reset() override
    {
        _events.Reset();
    }

    void EnterCombat(Unit* who) override
    {
        if (!_aggroYelled)
        {
            Talk(SAY_DINWHISKER_AGGRO);
            _aggroYelled = true;
        }
        if (who)
            DoCast(who, SPELL_DINWHISKER_CHARGE);
        _events.ScheduleEvent(EVENT_DINWHISKER_BATTLE_SHOUT, urand(5000, 7000));
    }

    void JustDied(Unit* /*killer*/) override;

    void UpdateAI(uint32 diff) override
    {
        if (!UpdateVictim())
            return;

        _events.Update(diff);

        if (me->HasUnitState(UNIT_STATE_CASTING))
            return;

        while (uint32 eventId = _events.ExecuteEvent())
        {
            if (eventId == EVENT_DINWHISKER_BATTLE_SHOUT)
            {
                DoCast(me, SPELL_DINWHISKER_BATTLE_SHOUT);
                _events.ScheduleEvent(EVENT_DINWHISKER_BATTLE_SHOUT, urand(120000, 125000));
            }
        }

        DoMeleeAttackIfReady();
    }

private:
    EventMap _events;
    bool _aggroYelled = false;
};

// The Dark Ember (sourced: "you need to click the item that spawns on the ground after the mob is dead. You can do that even if
// someone else kills him first", 2013-04-11 [+11]): an invisible World Trigger left at his body for 2 minutes. Every 2 s each
// living player within 40 yd who has 27964 in progress and no ember gets one Dark Ember object near the body, seen by him alone
// (personal visibility list) and his to loot; unlooted it goes after 2 minutes (not spawned by default, no owner: GameObject::
// Update deletes it at its respawn time or after the loot). One shared object would go to the first looter only. The 40 yd, the
// 2 minutes and the private copies are ours (MoP 00b7efde).
struct npc_sg_dinwhisker_ember_trigger : public ScriptedAI
{
    npc_sg_dinwhisker_ember_trigger(Creature* creature) : ScriptedAI(creature)
    {
        me->SetReactState(REACT_PASSIVE);
        me->setFaction(35);
        me->setActive(true);
    }

    void Reset() override { }
    void MoveInLineOfSight(Unit* /*who*/) override { }
    void AttackStart(Unit* /*who*/) override { }
    void EnterEvadeMode() override { }

    void UpdateAI(uint32 diff) override
    {
        _windowMs = _windowMs > diff ? _windowMs - diff : 0;
        if (!_windowMs)
            return;

        if (_checkMs > diff)
        {
            _checkMs -= diff;
            return;
        }
        _checkMs = 2 * IN_MILLISECONDS;

        std::list<Player*> players;
        me->GetPlayerListInGrid(players, 40.0f);
        for (Player* player : players)
        {
            if (!player->IsInWorld() || !player->IsAlive() || !player->IsWithinDistInMap(me, 40.0f))
                continue;
            if (player->GetQuestStatus(QUEST_DIG_BOSS_DINWHISKER) != QUEST_STATUS_INCOMPLETE || player->HasItemCount(ITEM_DARK_EMBER, 1, true))
                continue;
            if (!_served.insert(player->GetGUID()).second)
                continue;

            float o = frand(0.0f, 2.0f * float(M_PI));
            Position pos = me->GetNearPosition(frand(0.5f, 1.5f), o);
            if (!me->SummonGameObject(GO_DARK_EMBER, pos, o, 0.0f, 0.0f, std::sin(o / 2.0f), std::cos(o / 2.0f),
                EMBER_WINDOW_MS / IN_MILLISECONDS, player->GetGUID(), nullptr, false))
                TC_LOG_ERROR("scripts", "Searing Gorge: no Dark Ember for player %u", player->GetGUIDLow());
        }
    }

private:
    uint32 _windowMs = EMBER_WINDOW_MS;
    uint32 _checkMs = 0;
    GuidSet _served;
};

static CreatureAI* GetDinwhiskerEmberAI(Creature* creature)
{
    return new npc_sg_dinwhisker_ember_trigger(creature);
}

void npc_sg_dig_boss_dinwhisker::JustDied(Unit* /*killer*/)
{
    _events.Reset();
    DigSite.Boss.Clear();
    me->setActive(false);
    me->SummonTrigger(me->GetPositionX(), me->GetPositionY(), me->GetPositionZ(), me->GetOrientation(), EMBER_WINDOW_MS + 5000,
        GetDinwhiskerEmberAI);
}

// The dig site's foreman: each Dark Iron Footman 47275 or Excavator 47276 that dies in Searing Gorge counts, whoever or whatever
// killed it (a player, his pet or guardian, as MoP's dwarves' "On Death" rows did); at 12 (comments: "about a dozen", 6-20
// reported; the value is ours) Dinwhisker is summoned at the west end, one at a time. Deaths while he is out do not count. He is
// the map's own summon (no summoner): he takes no phase of a killer and is seen by everyone.
static void CountDigSiteDeath(Creature* dwarf)
{
    Map* map = dwarf->GetMap();
    if (!map || map->GetId() != MAP_SG_EASTERN_KINGDOMS || dwarf->GetZoneId() != ZONE_SG_SEARING_GORGE)
        return;

    if (IsDinwhiskerOut(map))
        return;

    if (++DigSite.Kills < DINWHISKER_KILLS_NEEDED)
        return;

    DigSite.Kills = 0;
    TempSummon* boss = map->SummonCreature(NPC_DIG_BOSS_DINWHISKER, DinwhiskerArrivalPos, nullptr, DINWHISKER_LIFETIME_MS);
    if (!boss)
    {
        TC_LOG_ERROR("scripts", "Searing Gorge: Dig-Boss Dinwhisker could not be summoned");
        return;
    }

    boss->SetTempSummonType(TEMPSUMMON_TIMED_OR_DEAD_DESPAWN);
    DigSite.Boss = boss->GetGUID();
    if (boss->IsAIEnabled)
        boss->AI()->DoAction(ACTION_DINWHISKER_ARRIVE);
}

// 47275 Dark Iron Footman, 47276 Dark Iron Excavator: their own SmartAI rows (the zone's abilities, section D) keep running (this
// AI is SmartAI, ScriptName chosen first); their death counts for Dinwhisker. Legion's PlayerScript::OnCreatureKill sees only a
// player's own killing blow (Unit::Kill), so a hunter's or warlock's pet kills would not have counted there.
struct npc_sg_dig_site_dwarf : public SmartAI
{
    explicit npc_sg_dig_site_dwarf(Creature* creature) : SmartAI(creature) { }

    void JustDied(Unit* killer) override
    {
        SmartAI::JustDied(killer);
        CountDigSiteDeath(me);
    }
};

void AddSC_searing_gorge_grimesilt()
{
    RegisterCreatureAI(npc_sg_runaway_lunk);
    RegisterCreatureAI(npc_sg_calcinder_image);
    RegisterCreatureAI(npc_sg_dig_boss_dinwhisker);
    RegisterCreatureAI(npc_sg_dig_site_dwarf);
}
