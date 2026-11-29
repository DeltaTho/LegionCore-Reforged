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
#include "SpellScript.h"
#include "SpellAuras.h"
#include "SpellAuraEffects.h"
#include "SpellMgr.h"
#include "Group.h"
#include "Pet.h"
#include "Item.h"
#include "LootMgr.h"
#include "Mail.h"
#include "ObjectMgr.h"
#include "DatabaseEnv.h"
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
// "What in hell's name is going on out here?" and circles the dig counter-clockwise (waypoint_data_script 4727100, on his Wowhead pins;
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

/*######
## Lunk's Adventure: Spider Rider 27959, Cranky Little Dwarfs 27983 and Rendan's Weakness 28034 (the following Lunks)
######*/

enum SearingGorgeLunk
{
    NPC_LUNK_SPIDER_RIDER           = 47281,
    NPC_LUNK_CRANKY_DWARFS          = 47333,
    NPC_LUNK_RENDANS_WEAKNESS       = 47430,

    SPELL_SUMMON_LUNK_SPIDER_RIDER  = 88166,
    SPELL_SUMMON_LUNK_CRANKY_DWARFS = 88292,
    SPELL_SUMMON_LUNK_RENDAN        = 88450,
    SPELL_LUNKS_INFECTIOUS_DANCE    = 88451,
    SPELL_SUMMON_DANCER_1           = 88457,
    SPELL_SUMMON_DANCER_2           = 88459,
    SPELL_SUMMON_DANCER_3           = 88460,

    QUEST_LUNK_SPIDER_RIDER         = 27959,
    QUEST_LUNK_CRANKY_DWARFS        = 27983,
    QUEST_LUNK_RENDANS_WEAKNESS     = 28034,

    SAY_LUNK_NO_KILL                = 10,   // 47281 / 47333 / 47430: BT 47698-47703 (new group 10; Legion's mix the lines)

    ACTION_LUNK_SCOLD               = 1,
    ACTION_LUNK_DISMISS             = 2,

    EVENT_LUNK_CHECK                = 1,

    LUNK_SCOLD_COOLDOWN             = 20 * IN_MILLISECONDS,  // the summon auras' proc cooldown (SpellAuraOptions 20000)
    LUNK_ENSURE_INTERVAL            = 5 * IN_MILLISECONDS,
    LUNK_GIVER_DURATION             = 2 * MINUTE * IN_MILLISECONDS,  // 88152's duration (DB2)
};

struct LunkFollowerInfo
{
    uint32 Entry;
    uint32 Spell;
    uint32 Quest;
};

LunkFollowerInfo const LunkFollowers[] =
{
    { NPC_LUNK_SPIDER_RIDER,     SPELL_SUMMON_LUNK_SPIDER_RIDER,  QUEST_LUNK_SPIDER_RIDER     },
    { NPC_LUNK_CRANKY_DWARFS,    SPELL_SUMMON_LUNK_CRANKY_DWARFS, QUEST_LUNK_CRANKY_DWARFS    },
    { NPC_LUNK_RENDANS_WEAKNESS, SPELL_SUMMON_LUNK_RENDAN,        QUEST_LUNK_RENDANS_WEAKNESS },
};

static LunkFollowerInfo const* GetLunkInfoByEntry(uint32 entry)
{
    for (LunkFollowerInfo const& info : LunkFollowers)
        if (info.Entry == entry)
            return &info;
    return nullptr;
}

static LunkFollowerInfo const* GetLunkInfoBySpell(uint32 spellId)
{
    for (LunkFollowerInfo const& info : LunkFollowers)
        if (info.Spell == spellId)
            return &info;
    return nullptr;
}

// Whose Lunk this is: the player who summoned him (TempSummon's summoner). Other players' personal Lunks are found by a grid
// search too (they are only hidden from the client), so every search filters on this.
static bool IsLunkOf(Creature* lunk, Player* player)
{
    TempSummon* summon = lunk->ToTempSummon();
    return summon && summon->GetSummonerGUID() == player->GetGUID();
}

// The player's own living Lunk of this entry
static Creature* FindLunkFollower(Player* player, uint32 entry, float range = 150.0f)
{
    std::list<Creature*> lunks;
    player->GetCreatureListWithEntryInGrid(lunks, entry, range);
    for (Creature* lunk : lunks)
        if (lunk->IsAlive() && lunk->IsInWorld() && IsLunkOf(lunk, player))
            return lunk;
    return nullptr;
}

static void DismissLunkFollowers(Player* player, uint32 entry)
{
    std::list<Creature*> lunks;
    player->GetCreatureListWithEntryInGrid(lunks, entry, 250.0f);
    for (Creature* lunk : lunks)
        if (IsLunkOf(lunk, player) && lunk->IsAIEnabled)
            lunk->AI()->DoAction(ACTION_LUNK_DISMISS);
}

// A kill while Lunk is out: one scold per kill however many Lunks follow (the first of the player's Lunks in table order speaks,
// his 20 s cooldown applying; the summon auras' kill proc and the player's own kill hook both come here)
static void ScoldForKill(Player* player)
{
    for (LunkFollowerInfo const& info : LunkFollowers)
        if (player->HasAura(info.Spell))
            if (Creature* lunk = FindLunkFollower(player, info.Entry))
            {
                if (lunk->IsAIEnabled)
                    lunk->AI()->DoAction(ACTION_LUNK_SCOLD);
                return;
            }
}

// Summoned for the player, not by the spell's effect (spell_sg_lunk_summon prevents it): personal to him (viewer), his summon
// (DEMON_CREATOR, TempSummon's summoner) and his faction, with a manual despawn: the follower goes with the aura. A summon made by
// the spell would never leave (a -1 duration) and would take the spell's RequiredAreas (none here, but EPL's lesson stands).
static ObjectGuid SummonLunkFollower(Player* player, LunkFollowerInfo const& info)
{
    if (Creature* lunk = FindLunkFollower(player, info.Entry))
        return lunk->GetGUID();
    if (!player->IsAlive())
        return ObjectGuid::Empty;

    Position pos = player->GetNearPosition(3.0f, float(M_PI) * 0.75f);
    TempSummon* lunk = player->SummonCreature(info.Entry, pos, TEMPSUMMON_MANUAL_DESPAWN, 0, 0, player->GetGUID());
    if (!lunk)
        return ObjectGuid::Empty;

    lunk->setFaction(player->getFaction());
    return lunk->GetGUID();
}

// 47281, 47333, 47430 - Lunk, following the player on Spider Rider, Cranky Little Dwarfs and Rendan's Weakness
// What the player sees (sourced: Wowhead 27959 / 27983 / 28034 / 47269 comments and the wiki): Lunk follows the player while the
// quest is in his log; killing anything while he is out makes him scold ("You stop killing now! Lunk doesn't like!" and five more,
// broadcast texts 47698-47703); he is gone when the quest is handed in from the log or abandoned; a relog brings him back
// (2010-12-02 [+23]). On Rendan's Weakness he dances (screenshot 202159).
// Ours (MoP 91dbc4d1): he keeps 4 yd behind (each quest's Lunk on his own side), cannot be attacked and fights nothing (retail let
// him die, which stalled the quest), leaves when the player leaves Searing Gorge and comes back on return, is brought along when
// left more than 50 yd behind, and comes back within 5 s after a death, a resurrection or anything else that lost him
// (spell_sg_lunk_summon's aura). The kill scold is one line at most every 20 s, to the owner only (TalkToPlayer).
struct npc_sg_lunk_follower : public ScriptedAI
{
    npc_sg_lunk_follower(Creature* creature) : ScriptedAI(creature) { }

    void IsSummonedBy(Unit* summoner) override
    {
        _info = GetLunkInfoByEntry(me->GetEntry());
        if (!_info || !summoner || !summoner->IsPlayer())
            return;

        _ownerGUID = summoner->GetGUID();
        me->SetReactState(REACT_PASSIVE);
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);
        // Left behind out of sight his grid would stop and he would stand there while the aura blocks a new summon
        me->setActive(true);

        if (me->GetEntry() == NPC_LUNK_RENDANS_WEAKNESS)
        {
            me->SetUInt32Value(UNIT_FIELD_EMOTE_STATE, EMOTE_STATE_DANCE);
            DoCast(me, SPELL_LUNKS_INFECTIOUS_DANCE, true);
        }

        FollowOwner(summoner);
        _events.Reset();
        _events.ScheduleEvent(EVENT_LUNK_CHECK, 500);
    }

    void Reset() override { }
    void MoveInLineOfSight(Unit* /*who*/) override { }
    void AttackStart(Unit* /*who*/) override { }
    void EnterEvadeMode() override { }

    void JustDied(Unit* /*killer*/) override
    {
        _events.Reset();
        me->DespawnOrUnsummon(2000);
    }

    void DoAction(int32 action) override
    {
        switch (action)
        {
            case ACTION_LUNK_SCOLD:
                Scold(false);
                break;
            case ACTION_LUNK_DISMISS:
                Dismiss();
                break;
            default:
                break;
        }
    }

    void UpdateAI(uint32 diff) override
    {
        _scoldCooldown = _scoldCooldown > diff ? _scoldCooldown - diff : 0;
        _events.Update(diff);

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_LUNK_CHECK:
                    _events.ScheduleEvent(EVENT_LUNK_CHECK, 500);
                    Check();
                    break;
                default:
                    break;
            }
        }
    }

protected:
    Player* GetOwner() const
    {
        return ObjectAccessor::GetPlayer(*me, _ownerGUID);
    }

    // Each quest's Lunk has his own spot, so the Spider Rider and Cranky Little Dwarfs Lunks (several Lunks did follow at once,
    // 2010-11-25 [+6]) and the dancing one do not stand in each other: behind-left, behind-right, straight behind (ours)
    float GetFollowAngle() const
    {
        switch (me->GetEntry())
        {
            case NPC_LUNK_CRANKY_DWARFS:    return 2.0f * float(M_PI) - 2.0f;
            case NPC_LUNK_RENDANS_WEAKNESS: return float(M_PI);
            default:                        return 2.0f;
        }
    }

    void FollowOwner(Unit* owner)
    {
        me->SetWalk(false);
        me->GetMotionMaster()->Clear();
        me->GetMotionMaster()->MoveFollow(owner, 4.0f, GetFollowAngle());
    }

    void Scold(bool always)
    {
        if (!always && _scoldCooldown)
            return;
        if (Player* owner = GetOwner())
        {
            TalkToPlayer(me, SAY_LUNK_NO_KILL, owner);
            _scoldCooldown = LUNK_SCOLD_COOLDOWN;
        }
    }

    virtual void Dismiss()
    {
        _events.Reset();
        me->DespawnOrUnsummon();
    }

    // Every 0.5 s. The owner holds the summon aura and is on this map, or Lunk goes (twice in a row: a teleport inside the map
    // passes). Then: catching up.
    virtual void Check()
    {
        Player* owner = GetOwner();
        if (!owner || !owner->IsInWorld() || !_info || !owner->HasAura(_info->Spell))
        {
            if (++_ownerMissing >= 2)
                Dismiss();
            return;
        }
        _ownerMissing = 0;

        CatchUp(owner);
    }

    // Left behind (the player rode on): brought along
    void CatchUp(Player* owner)
    {
        if (owner->isInFlight() || me->IsWithinDistInMap(owner, 50.0f))
            return;

        Position pos = owner->GetNearPosition(3.0f, float(M_PI) * 0.75f);
        me->NearTeleportTo(pos.GetPositionX(), pos.GetPositionY(), pos.GetPositionZ(), owner->GetOrientation());
        FollowOwner(owner);
    }

    LunkFollowerInfo const* _info = nullptr;
    ObjectGuid _ownerGUID;
    EventMap _events;
    uint32 _scoldCooldown = 0;
    uint8 _ownerMissing = 0;
};

enum SearingGorgeLunkRide
{
    EVENT_LUNK_TARGET_TIMEOUT       = 2,
    EVENT_LUNK_RIDE_END,
    EVENT_LUNK_SIT_CREDIT,
    EVENT_LUNK_SIT_END,
    EVENT_LUNK_RELEASE_TARGET,
    EVENT_LUNK_RESUME,

    NPC_GLASSWEB_SPIDER             = 5856,
    NPC_DARK_IRON_STEAMSMITH        = 5840,
    NPC_SPIDER_RIDER_CREDIT         = 47279,    // 27959's objective (7)
    NPC_CRANKY_DWARFS_CREDIT        = 47381,    // 27983's objective (7)

    SPELL_TUMMY_VENOM               = 88154,    // 30 s dummy aura (the green blob); its KILL_CREDIT effect targets 92 = Legion's
    SPELL_HOLDING_LOOT              = 88320,    // TARGET_UNIT_SELECTED (TC: summoner), so the script credits the player itself
    SPELL_CRANKY_DWARFS_SUFFOCATING = 88305,    // hidden dummy aura on the dwarf ("server-side script")
    SPELL_SLEEP_VISUAL_FLAVOR       = 34664,

    QUEST_A_PROPER_ANTIVENOM        = 27958,
    QUEST_RECON_ESSENTIALS          = 27977,
    ITEM_GLASSWEB_VENOM             = 62809,
    GLASSWEB_VENOM_NEEDED           = 14,       // quest_objectives of 27958
    ITEM_SMITHING_TUYERE            = 18959,

    SAY_LUNK_RIDE                   = 11,       // 47281: BT 47405-47409 (yells)
    SAY_LUNK_VENOM                  = 12,       // 47281: BT 47411-47416
    SAY_LUNK_LAUGH                  = 13,       // 47281: BT 47410 "Ha ha ha!"
    SAY_LUNK_STOLE                  = 11,       // 47333: BT 47525-47530
    SAY_STEAMSMITH_SLEEP            = 10,       // 5840: BT 47498-47514

    ANIMKIT_SWIM_LOOP               = 1505,     // 7.3.5 AnimKit 1505: one segment, anim 42 Swim, looping
    POINT_LUNK_TARGET               = 1,
    POINT_LUNK_RIDE                 = 2,
};

// A spider or steamsmith Lunk has taken: it stops fighting everyone (its evade drops every fight and every aura others put on it,
// so no DoT kills it), stands still, cannot be attacked and attacks nobody. Its own delayed event lets it go after `releaseAfter`
// should Lunk not (he was dismissed, his owner logged out): the safety and, for the dwarf, the end of his sleep. It then despawns
// and respawns as usual (runtime unit flags survive a respawn in Legion, so they are cleared first).
static void ReleaseLunkVictim(Creature* victim)
{
    if (!victim->IsInWorld() || !victim->IsAlive() || !victim->HasFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC))
        return;

    victim->RemoveAurasDueToSpell(SPELL_SLEEP_VISUAL_FLAVOR);
    victim->RemoveAurasDueToSpell(SPELL_CRANKY_DWARFS_SUFFOCATING);
    victim->SetStandState(UNIT_STAND_STATE_STAND);
    victim->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);
    victim->SetReactState(REACT_AGGRESSIVE);
    victim->ClearUnitState(UNIT_STATE_EVADE);
    victim->DespawnOrUnsummon(100);
}

static void NeutralizeLunkVictim(Creature* victim, uint32 releaseAfter)
{
    victim->SetHomePosition(victim->GetPositionX(), victim->GetPositionY(), victim->GetPositionZ(), victim->GetOrientation());
    if (victim->IsAIEnabled)
        victim->AI()->EnterEvadeMode();
    victim->CombatStop(true);
    victim->SetReactState(REACT_PASSIVE);
    victim->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);
    victim->RemoveAurasByType(SPELL_AURA_PERIODIC_DAMAGE);
    victim->RemoveAurasByType(SPELL_AURA_PERIODIC_DAMAGE_PERCENT);
    victim->RemoveAurasByType(SPELL_AURA_PERIODIC_LEECH);
    victim->GetMotionMaster()->Clear();
    victim->GetMotionMaster()->MoveIdle();
    victim->StopMoving();
    victim->AddDelayedEvent(releaseAfter, [victim]() -> void { ReleaseLunkVictim(victim); });
}

// Into the bags, or by mail when they are full (retail's Lunk froze with full bags, comments 2011-02-19 [+13], 2012-03-19 [+5]: ours)
static void GiveOrMailItem(Player* player, uint32 itemId, uint32 count, uint32 senderEntry)
{
    if (!count)
        return;

    ItemPosCountVec dest;
    if (player->CanStoreNewItem(NULL_BAG, NULL_SLOT, dest, itemId, count) == EQUIP_ERR_OK)
    {
        if (Item* item = player->StoreNewItem(dest, itemId, true, Item::GenerateItemRandomPropertyId(itemId)))
            player->SendNewItem(item, count, true, false);
        return;
    }

    Item* item = Item::CreateItem(itemId, count, player);
    if (!item)
        return;

    CharacterDatabaseTransaction trans = CharacterDatabase.BeginTransaction();
    item->SaveToDB(trans);
    MailDraft("Lunk", "Lunk keep this for you. Your bags too full.").AddItem(item)
        .SendMailTo(trans, MailReceiver(player, player->GetGUIDLow()), MailSender(MAIL_CREATURE, senderEntry));
    CharacterDatabase.CommitTransaction(trans);
    player->SendEquipError(EQUIP_ERR_INV_FULL, nullptr, nullptr, itemId);
}

// 47281 / 47333: the follower of Spider Rider / Cranky Little Dwarfs, who also takes the weakened spider or steamsmith (MoP
// 619dcff3). What the player sees (sourced, below each part); the dancing Lunk 47430 uses the plain follower.
struct npc_sg_lunk_adventurer : public npc_sg_lunk_follower
{
    npc_sg_lunk_adventurer(Creature* creature) : npc_sg_lunk_follower(creature) { }

    void MovementInform(uint32 type, uint32 id) override
    {
        if (type != POINT_MOTION_TYPE)
            return;

        if (id == POINT_LUNK_TARGET && _state == LUNK_STATE_TO_TARGET)
            OnReachTarget();
        else if (id == POINT_LUNK_RIDE && _state == LUNK_STATE_RIDING)
            EndRide();
    }

    // Spider Rider venom (sourced: comments 2010-12-23 [+43], 2010-11-29 [+8]: after a ride Lunk has a green blob on his tummy,
    // click him with the gear cursor for 2 Glassweb Venom; players kept "exactly 14" from the rides before they took A Proper
    // Antivenom, 27958 2011-03-23 [+12], 27959 2010-11-29 reply): given whenever A Proper Antivenom is not yet rewarded. Ours:
    // clicking while mounted works too (retail lost the venom then, 2011-02-05), and never more than the 14 the quest needs.
    // Legion calls the AI's OnSpellClick for every click, with or without an npc_spellclick_spells row (Unit::HandleSpellClick).
    void OnSpellClick(Unit* clicker) override
    {
        Player* player = clicker->ToPlayer();
        if (!player || player->GetGUID() != _ownerGUID || !me->HasAura(SPELL_TUMMY_VENOM) || !me->IsWithinDistInMap(player, 10.0f))
            return;

        me->RemoveFlag(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_SPELLCLICK);
        me->RemoveAurasDueToSpell(SPELL_TUMMY_VENOM);
        if (!WantsVenom(player))
            return;

        uint32 have = player->GetItemCount(ITEM_GLASSWEB_VENOM);
        uint32 count = have >= GLASSWEB_VENOM_NEEDED ? 0 : std::min<uint32>(2, GLASSWEB_VENOM_NEEDED - have);
        GiveOrMailItem(player, ITEM_GLASSWEB_VENOM, count, me->GetEntry());
    }

    void UpdateAI(uint32 diff) override
    {
        _scoldCooldown = _scoldCooldown > diff ? _scoldCooldown - diff : 0;
        _events.Update(diff);

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_LUNK_CHECK:
                    _events.ScheduleEvent(EVENT_LUNK_CHECK, 500);
                    Check();
                    break;
                case EVENT_LUNK_TARGET_TIMEOUT:
                    // Could not get there (a ledge, a pillar): he gets there anyway
                    if (_state == LUNK_STATE_TO_TARGET)
                        if (Creature* target = GetTarget())
                        {
                            me->NearTeleportTo(target->GetPositionX(), target->GetPositionY(), target->GetPositionZ(), target->GetOrientation());
                            OnReachTarget();
                        }
                    break;
                case EVENT_LUNK_RIDE_END:
                    if (_state == LUNK_STATE_RIDING)
                        EndRide();
                    break;
                case EVENT_LUNK_SIT_CREDIT:
                    SitCredit();
                    break;
                case EVENT_LUNK_SIT_END:
                    me->SetStandState(UNIT_STAND_STATE_STAND);
                    _targetGUID.Clear();    // the dwarf sleeps on; his own event wakes him and sends him off
                    Resume();
                    break;
                case EVENT_LUNK_RELEASE_TARGET:
                    ReleaseTarget();
                    break;
                case EVENT_LUNK_RESUME:
                    Resume();
                    break;
                default:
                    break;
            }
        }
    }

private:
    enum LunkState
    {
        LUNK_STATE_FOLLOW,
        LUNK_STATE_TO_TARGET,
        LUNK_STATE_RIDING,
        LUNK_STATE_AFTER_RIDE,
        LUNK_STATE_SITTING,
    };

    static bool WantsVenom(Player* player)
    {
        return !player->GetQuestRewardStatus(QUEST_A_PROPER_ANTIVENOM) && player->GetItemCount(ITEM_GLASSWEB_VENOM) < GLASSWEB_VENOM_NEEDED;
    }

    // Spider Rider: he rides while the quest is in the log, also after the 7th ride ("rode the 8th spider but had no venom",
    // 27959 2011-04-01 [+4]); Cranky Little Dwarfs: until the 7th dwarf
    bool WantsTarget(Player* owner) const
    {
        QuestStatus status = owner->GetQuestStatus(_info->Quest);
        if (me->GetEntry() == NPC_LUNK_SPIDER_RIDER)
            return status == QUEST_STATUS_INCOMPLETE || status == QUEST_STATUS_COMPLETE;
        return me->GetEntry() == NPC_LUNK_CRANKY_DWARFS && status == QUEST_STATUS_INCOMPLETE;
    }

    Creature* GetTarget() const
    {
        return _targetGUID ? ObjectAccessor::GetCreature(*me, _targetGUID) : nullptr;
    }

    void ReleaseTarget()
    {
        if (Creature* target = GetTarget())
            ReleaseLunkVictim(target);
        _targetGUID.Clear();
    }

    void Dismiss() override
    {
        ReleaseTarget();
        npc_sg_lunk_follower::Dismiss();
    }

    void Resume()
    {
        me->SetAnimKitId(0);
        me->SetMovementAnimKitId(0);
        me->SetStandState(UNIT_STAND_STATE_STAND);
        _state = LUNK_STATE_FOLLOW;
        if (Player* owner = GetOwner())
            FollowOwner(owner);
    }

    void Check() override
    {
        Player* owner = GetOwner();
        if (!owner || !owner->IsInWorld() || !_info || !owner->HasAura(_info->Spell))
        {
            if (++_ownerMissing >= 2)
                Dismiss();
            return;
        }
        _ownerMissing = 0;

        if (me->HasFlag(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_SPELLCLICK) && !me->HasAura(SPELL_TUMMY_VENOM))
            me->RemoveFlag(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_SPELLCLICK);

        switch (_state)
        {
            case LUNK_STATE_FOLLOW:
                CatchUp(owner);
                if (WantsTarget(owner))
                    if (Creature* target = FindWeakenedTarget(owner))
                        Take(target, owner);
                break;
            case LUNK_STATE_TO_TARGET:
            {
                // Killed before he got on: no credit, and he is not pleased (sourced)
                Creature* target = GetTarget();
                if (!target || !target->IsAlive())
                {
                    _targetGUID.Clear();
                    _events.CancelEvent(EVENT_LUNK_TARGET_TIMEOUT);
                    Scold(true);
                    Resume();
                }
                break;
            }
            default:
                break;
        }
    }

    // "Knock the spider down to half health" / weaken the dwarf (sourced). Only the owner's own fight: his melee target, or one
    // within 30 yd that fights him or his pet; alive, at half health or less, not already taken by another Lunk.
    Creature* FindWeakenedTarget(Player* owner) const
    {
        uint32 entry = me->GetEntry() == NPC_LUNK_SPIDER_RIDER ? NPC_GLASSWEB_SPIDER : NPC_DARK_IRON_STEAMSMITH;
        Pet* pet = owner->GetPet();

        auto fits = [&](Creature* c)
        {
            return c && c->GetEntry() == entry && c->IsAlive() && c->IsInWorld() && c->GetHealthPct() <= 50.0f
                && !c->HasFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC) && owner->IsWithinDistInMap(c, 30.0f);
        };

        if (Unit* victim = owner->getVictim())
            if (fits(victim->ToCreature()))
                return victim->ToCreature();

        std::list<Creature*> candidates;
        owner->GetCreatureListWithEntryInGrid(candidates, entry, 30.0f);
        for (Creature* c : candidates)
            if (fits(c) && c->isInCombat() && (c->getVictim() == owner || (pet && c->getVictim() == pet)))
                return c;

        return nullptr;
    }

    void Take(Creature* target, Player* owner)
    {
        bool spider = target->GetEntry() == NPC_GLASSWEB_SPIDER;
        _targetGUID = target->GetGUID();
        _state = LUNK_STATE_TO_TARGET;

        // The spider is let go 2 s after the ride; the dwarf sleeps about 30 s (ours). The offsets are the safety.
        NeutralizeLunkVictim(target, spider ? 15 * IN_MILLISECONDS : 32 * IN_MILLISECONDS);

        if (spider)
            TalkToPlayer(me, SAY_LUNK_RIDE, owner);     // "Look out spider! Here come Lunk!" ...

        // "at break-neck speed" (2011-03-23 [+12], said of his arrival with the quest; his rush to the spider is ours)
        me->SetWalk(false);
        me->GetMotionMaster()->Clear();
        me->GetMotionMaster()->MovePoint(POINT_LUNK_TARGET, target->GetPositionX(), target->GetPositionY(), target->GetPositionZ());
        _events.ScheduleEvent(EVENT_LUNK_TARGET_TIMEOUT, 8000);
    }

    void OnReachTarget()
    {
        _events.CancelEvent(EVENT_LUNK_TARGET_TIMEOUT);
        Creature* target = GetTarget();
        if (!target || !target->IsAlive())
            return;    // Check() scolds and resumes

        if (target->GetEntry() == NPC_GLASSWEB_SPIDER)
            StartRide(target);
        else
            StartSit(target);
    }

    // Spider Rider (screenshot 202121, 2010-12-20: Lunk belly-down on top of the spider, arms spread; comments: "rides it",
    // "swimming"): Lunk lies on the spider in the swim pose while it walks about 9 yd (3-4 s), then gets off with the venom on his
    // tummy and the credit. The pose (7.3.5 AnimKit 1505, swim, as his AI and movement kits) and the walk are ours: vehicle 584
    // has no seat to board. MoP lifted him 1 yd with gravity off; Legion's Creature::UpdateMovementFlags turns scripted gravity-off
    // back on for a creature without a flight row, so he lies at the spider's own height here.
    void StartRide(Creature* spider)
    {
        _state = LUNK_STATE_RIDING;
        me->SetFacingTo(spider->GetOrientation());
        me->SetAnimKitId(ANIMKIT_SWIM_LOOP);
        me->SetMovementAnimKitId(ANIMKIT_SWIM_LOOP);
        if (Player* owner = GetOwner())
            TalkToPlayer(me, SAY_LUNK_LAUGH, owner);

        Position dest = spider->GetNearPosition(9.0f, frand(-0.7f, 0.7f));
        spider->SetWalk(true);
        spider->GetMotionMaster()->MovePoint(1, dest);
        me->NearTeleportTo(spider->GetPositionX(), spider->GetPositionY(), spider->GetPositionZ(), spider->GetOrientation());
        me->SetWalk(true);
        me->GetMotionMaster()->Clear();
        me->GetMotionMaster()->MovePoint(POINT_LUNK_RIDE, dest);
        _events.ScheduleEvent(EVENT_LUNK_RIDE_END, 5000);
    }

    void EndRide()
    {
        _state = LUNK_STATE_AFTER_RIDE;
        _events.CancelEvent(EVENT_LUNK_RIDE_END);
        me->StopMoving();
        me->SetAnimKitId(0);
        me->SetMovementAnimKitId(0);
        if (Creature* spider = GetTarget())
        {
            spider->StopMoving();
            spider->GetMotionMaster()->MoveIdle();
        }

        // The 30 s blob and the credit. After the 7th ride: a ride without venom (sourced, above).
        Player* owner = GetOwner();
        if (owner && owner->GetQuestStatus(QUEST_LUNK_SPIDER_RIDER) == QUEST_STATUS_INCOMPLETE)
        {
            DoCast(me, SPELL_TUMMY_VENOM, true);
            owner->KilledMonsterCredit(NPC_SPIDER_RIDER_CREDIT);
            TalkToPlayer(me, SAY_LUNK_VENOM, owner);
            if (WantsVenom(owner))
                me->SetFlag(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_SPELLCLICK);
        }

        // "the spider despawns 2 s later" (MoP's old SmartAI timing) and respawns as usual
        _events.ScheduleEvent(EVENT_LUNK_RELEASE_TARGET, 2000);
        _events.ScheduleEvent(EVENT_LUNK_RESUME, 2500);
    }

    // Cranky Little Dwarfs (screenshots 202129 / 267266: Lunk sitting, a small dwarf lying under him saying "This is... worse...
    // than death..."; comments 2010-11-28 [+40], 2011-03-31 [+11]): Lunk sits on the dwarf, who falls asleep with one of his lines
    // and 88305 Suffocating (DB2 name, the quest's own spell); Lunk takes the credit and hands over the dwarf's things.
    // Ours: the Zzz of 34664 for the look (88305 has no visual), the dwarf lying down, the timings, a 30 s sleep before he goes.
    void StartSit(Creature* dwarf)
    {
        _state = LUNK_STATE_SITTING;
        dwarf->SetStandState(UNIT_STAND_STATE_SLEEP);
        dwarf->CastSpell(dwarf, SPELL_CRANKY_DWARFS_SUFFOCATING, true);
        dwarf->CastSpell(dwarf, SPELL_SLEEP_VISUAL_FLAVOR, true);
        // To Lunk's owner only: nobody else sees Lunk sitting on him
        if (Player* owner = GetOwner())
            TalkToPlayer(dwarf, SAY_STEAMSMITH_SLEEP, owner);

        me->StopMoving();
        me->GetMotionMaster()->Clear();
        me->GetMotionMaster()->MoveIdle();
        me->SetFacingTo(dwarf->GetOrientation());
        me->SetStandState(UNIT_STAND_STATE_SIT);
        _events.ScheduleEvent(EVENT_LUNK_SIT_CREDIT, 2000);
        _events.ScheduleEvent(EVENT_LUNK_SIT_END, 8000);
    }

    // "Here, I stealed this from little dwarf." and the dwarf's things: his pickpocket loot (the items the comments name are
    // exactly pickpocketing_loot_template 5840) to the owner; Recon Essentials' Smithing Tuyere to the owner and, ours, to every
    // group member within 30 yd who is on Recon Essentials without one. Ours: at least one pickpocket item (re-rolled up to ten
    // times), since Lunk always says he hands something over.
    void SitCredit()
    {
        Player* owner = GetOwner();
        Creature* dwarf = GetTarget();
        DoCast(me, SPELL_HOLDING_LOOT, true);    // the 30 s aura
        if (!owner)
            return;

        if (owner->GetQuestStatus(QUEST_LUNK_CRANKY_DWARFS) == QUEST_STATUS_INCOMPLETE)
            owner->KilledMonsterCredit(NPC_CRANKY_DWARFS_CREDIT);
        TalkToPlayer(me, SAY_LUNK_STOLE, owner);

        CreatureTemplate const* steamsmith = sObjectMgr->GetCreatureTemplate(NPC_DARK_IRON_STEAMSMITH);
        if (uint32 lootId = steamsmith ? steamsmith->pickpocketLootId : 0)
        {
            std::vector<std::pair<uint32, uint32>> items;
            for (uint8 tries = 0; tries < 10 && items.empty(); ++tries)
            {
                Loot loot;
                loot.FillLoot(lootId, LootTemplates_Pickpocketing, owner, true, true);
                uint32 slots = loot.GetMaxSlotInLootFor(owner);
                for (uint32 i = 0; i < slots; ++i)
                    if (LootItem* item = loot.LootItemInSlot(i, owner))
                        if (!item->currency && item->item.ItemID)
                            items.emplace_back(item->item.ItemID, item->count);
            }
            for (auto const& item : items)
                GiveOrMailItem(owner, item.first, item.second, me->GetEntry());
        }

        WorldObject const* spot = dwarf ? static_cast<WorldObject const*>(dwarf) : me;
        auto giveTuyere = [&](Player* player)
        {
            if (player && player->IsInWorld() && player->IsAlive() && player->IsInMap(spot) && player->IsWithinDistInMap(spot, 30.0f)
                && player->GetQuestStatus(QUEST_RECON_ESSENTIALS) == QUEST_STATUS_INCOMPLETE && !player->HasItemCount(ITEM_SMITHING_TUYERE, 1, true))
                GiveOrMailItem(player, ITEM_SMITHING_TUYERE, 1, me->GetEntry());
        };

        if (Group* group = owner->GetGroup())
        {
            for (GroupReference* ref = group->GetFirstMember(); ref; ref = ref->next())
                giveTuyere(ref->getSource());
        }
        else
            giveTuyere(owner);
    }

    ObjectGuid _targetGUID;
    LunkState _state = LUNK_STATE_FOLLOW;
};

// 88166, 88292, 88450 - Summon Lunk, cast by spell_area while the quest is in the log in Searing Gorge
// Effect 0 (SUMMON, SummonProperties 2924): prevented; the aura (effect 1) summons him for the player and keeps track of him.
class spell_sg_lunk_summon : public SpellScript
{
    PrepareSpellScript(spell_sg_lunk_summon);

    void HandleSummon(SpellEffIndex effIndex)
    {
        PreventHitDefaultEffect(effIndex);
    }

    void Register() override
    {
        OnEffectHit += SpellEffectFn(spell_sg_lunk_summon::HandleSummon, EFFECT_0, SPELL_EFFECT_SUMMON);
    }
};

// The same spells, effect 1 (the aura on the player). An aura of a spell with spell_area rows is never saved in Legion
// (Aura::CanBeSaved), so a relog starts without it and spell_area brings it, and him, back.
// - Applied: Lunk is summoned (not for a ghost) and this aura remembers him, so there is never a second one: after a flight or a
//   hearth inside the gorge the old Lunk is still this aura's, wherever he is on the map, and he catches up by himself.
// - Every 5 s: a living player whose Lunk is gone (never summoned because he was a ghost when the aura came, or lost in some other
//   way) gets a new one.
// - Removed (log hand-in, abandon, leaving the zone, death, logout): Lunk goes; for Rendan's Weakness the dancers go with him.
// - The kill proc (PROC_FLAG_KILL, 20 s cooldown) would trigger 88584, which 7.3.5 does not have: it is refused here, and a kill
//   makes Lunk scold (this covers the kills of the player's pet; the player's own kills, critters and grey mobs too, come through
//   player_sg_lunk_kill).
class spell_sg_lunk_summon_aura : public AuraScript
{
    PrepareAuraScript(spell_sg_lunk_summon_aura);

    // Called from AfterApply and from OnAuraUpdate. GetTarget() is null in the update hook (SpellScript.cpp lists the hooks
    // it works in), so the owner is used: this aura is always a unit aura on the player.
    void EnsureLunk()
    {
        Unit* owner = GetUnitOwner();
        Player* player = owner ? owner->ToPlayer() : nullptr;
        LunkFollowerInfo const* info = GetLunkInfoBySpell(GetId());
        if (!player || !info || !player->IsInWorld() || !player->IsAlive() || player->isInFlight())
            return;

        if (Creature* lunk = ObjectAccessor::GetCreature(*player, _lunkGUID))
            if (lunk->IsAlive() && lunk->IsInWorld())
                return;

        _lunkGUID = SummonLunkFollower(player, *info);
    }

    void AfterApply(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        EnsureLunk();
    }

    void OnUpdate(uint32 diff)
    {
        if (_ensureTimer > diff)
        {
            _ensureTimer -= diff;
            return;
        }
        _ensureTimer = LUNK_ENSURE_INTERVAL;
        EnsureLunk();
    }

    void AfterRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        Player* player = GetTarget()->ToPlayer();
        LunkFollowerInfo const* info = GetLunkInfoBySpell(GetId());
        if (!player || !info)
            return;

        if (player->IsInWorld())
        {
            if (Creature* lunk = ObjectAccessor::GetCreature(*player, _lunkGUID))
                if (lunk->IsAIEnabled)
                    lunk->AI()->DoAction(ACTION_LUNK_DISMISS);
            DismissLunkFollowers(player, info->Entry);
        }
        _lunkGUID.Clear();

        if (info->Spell == SPELL_SUMMON_LUNK_RENDAN)
            for (uint32 spellId : { SPELL_SUMMON_DANCER_1, SPELL_SUMMON_DANCER_2, SPELL_SUMMON_DANCER_3 })
                player->RemoveAurasDueToSpell(spellId);
    }

    bool CheckProc(ProcEventInfo& eventInfo)
    {
        if (eventInfo.GetTypeMask() & PROC_FLAG_KILL)
            if (Player* player = GetTarget()->ToPlayer())
                ScoldForKill(player);
        return false;
    }

    void Register() override
    {
        AfterEffectApply += AuraEffectApplyFn(spell_sg_lunk_summon_aura::AfterApply, EFFECT_1, SPELL_AURA_PROC_TRIGGER_SPELL, AURA_EFFECT_HANDLE_REAL);
        OnAuraUpdate += AuraUpdateFn(spell_sg_lunk_summon_aura::OnUpdate);
        AfterEffectRemove += AuraEffectRemoveFn(spell_sg_lunk_summon_aura::AfterRemove, EFFECT_1, SPELL_AURA_PROC_TRIGGER_SPELL, AURA_EFFECT_HANDLE_REAL);
        DoCheckProc += AuraCheckProcFn(spell_sg_lunk_summon_aura::CheckProc);
    }

    ObjectGuid _lunkGUID;
    uint32 _ensureTimer = LUNK_ENSURE_INTERVAL;
};

// 88152, 88291 - Summon Lunk (effect 0): the Spider Rider giver 47280, cast by a Glassweb Spider's killer (5856 SmartAI id 0), and
// the Cranky Little Dwarfs giver 47332, cast by a Dark Iron Steamsmith's killer (5840 SmartAI id 0)
// 88152's SummonProperties 2983 (0x500) make him public and leave him standing where he appears: anyone could take the quest
// from him (and his accept row despawned him for his killer), and spiders could kill him; 88291's (3319) make him personal but
// standing, attackable among the hostile Dark Irons, and a new one for every steamsmith killed. Sourced: he runs up and "follows
// you around for a minute or two" (2010-11-25 [+6], 2011-03-23 [+12]). Now each is the killer's own (personal), follows him for
// the spells' 2 minutes, one at a time, and is passive and unattackable (ours, MoP's for 47280; the same for 47332 is ours).
class spell_sg_summon_lunk_giver : public SpellScript
{
    PrepareSpellScript(spell_sg_summon_lunk_giver);

    void HandleSummon(SpellEffIndex effIndex)
    {
        PreventHitDefaultEffect(effIndex);

        Player* player = GetCaster() ? GetCaster()->ToPlayer() : nullptr;
        if (!player || !player->IsAlive())
            return;

        // One at a time: a second kill while he follows brings no second Lunk (ours)
        uint32 entry = uint32(GetSpellInfo()->Effects[effIndex]->MiscValue);
        std::list<Creature*> givers;
        player->GetCreatureListWithEntryInGrid(givers, entry, 100.0f);
        for (Creature* giver : givers)
            if (giver->IsAlive() && IsLunkOf(giver, player))
                return;

        Position pos = player->GetNearPosition(4.0f, frand(0.0f, 2.0f * float(M_PI)));
        TempSummon* lunk = player->SummonCreature(entry, pos, TEMPSUMMON_TIMED_DESPAWN,
            LUNK_GIVER_DURATION, 0, player->GetGUID());
        if (!lunk)
            return;

        lunk->SetReactState(REACT_PASSIVE);
        lunk->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);
        lunk->SetWalk(false);
        lunk->GetMotionMaster()->Clear();
        lunk->GetMotionMaster()->MoveFollow(player, 4.0f, 2.0f);
    }

    void Register() override
    {
        OnEffectHit += SpellEffectFn(spell_sg_summon_lunk_giver::HandleSummon, EFFECT_0, SPELL_EFFECT_SUMMON);
    }
};

// A player with a Lunk out kills a creature: Lunk scolds (the kill proc misses critters and mobs that give no experience; the
// comments have him scold for critters too, 2012-06-15 [+4])
class player_sg_lunk_kill : public PlayerScript
{
public:
    player_sg_lunk_kill() : PlayerScript("player_sg_lunk_kill") { }

    void OnCreatureKill(Player* killer, Creature* killed) override
    {
        if (!killed || !killer->IsInWorld())
            return;

        ScoldForKill(killer);
    }
};

/*######
## Rendan's Weakness (28034): the Iron Summit Guards' dancing line and the dancing player
######*/

enum SearingGorgeDancers
{
    NPC_IRON_SUMMIT_DANCER_1        = 47435,
    NPC_IRON_SUMMIT_DANCER_2        = 47436,
    NPC_IRON_SUMMIT_DANCER_3        = 47437,

    EVENT_DANCER_CHECK              = 1,
};

// The line starts behind the dancing Lunk, who follows 4 yd straight behind the player: dancer 1 at 6 yd, then 2 yd apart (ours)
float const DancerFirstDistance     = 6.0f;
float const DancerSpacing           = 2.0f;

static uint32 GetDancerSpell(uint32 entry)
{
    switch (entry)
    {
        case NPC_IRON_SUMMIT_DANCER_1: return SPELL_SUMMON_DANCER_1;
        case NPC_IRON_SUMMIT_DANCER_2: return SPELL_SUMMON_DANCER_2;
        case NPC_IRON_SUMMIT_DANCER_3: return SPELL_SUMMON_DANCER_3;
        default:                       return 0;
    }
}

static uint32 GetDancerEntry(uint32 spellId)
{
    switch (spellId)
    {
        case SPELL_SUMMON_DANCER_1: return NPC_IRON_SUMMIT_DANCER_1;
        case SPELL_SUMMON_DANCER_2: return NPC_IRON_SUMMIT_DANCER_2;
        case SPELL_SUMMON_DANCER_3: return NPC_IRON_SUMMIT_DANCER_3;
        default:                    return 0;
    }
}

// 47435, 47436, 47437 - Iron Summit Guard, dancing behind the player on Rendan's Weakness (Summon Dancer 1-3, cast by the player
// at a guard's "Care to join our dance?", Legion's own gossip menu 47434 and guard SmartAI, kept)
// What the player sees (sourced: comments 2011-01-19 [+22], 2011-02-20 [+9] "every character you approach joins in", screenshot
// 202161 of a guard dancing): each guard he talks to leaves his post (Legion: the guard despawns and respawns 300 s later) and
// joins a dancing line behind him; the third completes the quest; they go at the turn-in at Rendan.
// The summons are guardians (SummonProperties 830: Spell::SummonGuardian), which in Legion started aggressive (Guardian::
// InitStats) and ran AnyPetAI without an AIName: they joined the player's fights and did not dance. Ours (MoP 5e927a28): the line
// (dancer 1 follows the player 6 yd behind, behind the dancing Lunk; dancer 2 dancer 1, dancer 3 dancer 2, 2 yd apart), unattackable and passive, dancing by emote
// state 10 (they run when they move, dance when they stand), brought along when left 50 yd behind, gone with their aura (handed
// in, abandoned, leaving the zone, death: the dancing Lunk's aura takes the three with it; logout: player_sg_lunk_dancers_login).
struct npc_sg_iron_summit_dancer : public ScriptedAI
{
    npc_sg_iron_summit_dancer(Creature* creature) : ScriptedAI(creature) { }

    void IsSummonedBy(Unit* summoner) override
    {
        if (!summoner || !summoner->IsPlayer())
            return;

        _ownerGUID = summoner->GetGUID();
        Setup();
        _events.Reset();
        // Spell::SummonGuardian sets level, faction and the guardian's react state around this hook: set up again then
        _events.ScheduleEvent(EVENT_DANCER_CHECK, 500);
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
            if (eventId != EVENT_DANCER_CHECK)
                continue;

            _events.ScheduleEvent(EVENT_DANCER_CHECK, 1000);
            Check();
        }
    }

private:
    void Setup()
    {
        me->SetReactState(REACT_PASSIVE);
        me->AttackStop();
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);
        me->SetUInt32Value(UNIT_FIELD_EMOTE_STATE, EMOTE_STATE_DANCE);
        me->setActive(true);
    }

    Creature* GetDancer(Player* owner, uint32 entry) const
    {
        std::list<Creature*> dancers;
        owner->GetAllMinionsByEntry(dancers, entry);
        for (Creature* dancer : dancers)
            if (dancer->IsAlive() && dancer->IsInWorld())
                return dancer;
        return nullptr;
    }

    void Check()
    {
        Player* owner = ObjectAccessor::GetPlayer(*me, _ownerGUID);
        if (!owner || !owner->IsInWorld() || !owner->HasAura(GetDancerSpell(me->GetEntry())))
        {
            _events.Reset();
            me->DespawnOrUnsummon();
            return;
        }

        if (!_setupDone)
        {
            Setup();
            _setupDone = true;
        }

        if (!owner->isInFlight() && !me->IsWithinDistInMap(owner, 50.0f))
        {
            Position pos = owner->GetNearPosition(3.0f, float(M_PI));
            me->NearTeleportTo(pos.GetPositionX(), pos.GetPositionY(), pos.GetPositionZ(), owner->GetOrientation());
            _leaderGUID.Clear();
        }

        Unit* leader = owner;
        if (me->GetEntry() == NPC_IRON_SUMMIT_DANCER_2)
        {
            if (Creature* first = GetDancer(owner, NPC_IRON_SUMMIT_DANCER_1))
                leader = first;
        }
        else if (me->GetEntry() == NPC_IRON_SUMMIT_DANCER_3)
        {
            if (Creature* second = GetDancer(owner, NPC_IRON_SUMMIT_DANCER_2))
                leader = second;
            else if (Creature* first = GetDancer(owner, NPC_IRON_SUMMIT_DANCER_1))
                leader = first;
        }

        if (leader->GetGUID() != _leaderGUID || me->GetMotionMaster()->GetCurrentMovementGeneratorType() != FOLLOW_MOTION_TYPE)
        {
            _leaderGUID = leader->GetGUID();
            me->SetWalk(false);
            me->GetMotionMaster()->Clear();
            me->GetMotionMaster()->MoveFollow(leader, leader == owner ? DancerFirstDistance : DancerSpacing, float(M_PI));
        }
    }

    ObjectGuid _ownerGUID;
    ObjectGuid _leaderGUID;
    EventMap _events;
    bool _setupDone = false;
};

// 88457, 88459, 88460 - Summon Dancer 1-3 (effect 1, the dummy aura on the player). Removed, its dancer goes.
class spell_sg_summon_dancer : public AuraScript
{
    PrepareAuraScript(spell_sg_summon_dancer);

    void AfterRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        if (uint32 entry = GetDancerEntry(GetId()))
        {
            std::list<Creature*> dancers;
            GetTarget()->GetAllMinionsByEntry(dancers, entry);
            for (Creature* dancer : dancers)
                dancer->DespawnOrUnsummon();
        }
    }

    void Register() override
    {
        AfterEffectRemove += AuraEffectRemoveFn(spell_sg_summon_dancer::AfterRemove, EFFECT_1, SPELL_AURA_DUMMY, AURA_EFFECT_HANDLE_REAL);
    }
};

// The dancer auras are cast by the player at the guard's gossip and, unlike the dancing Lunk's spell_area aura, are saved; the
// guardians are not. After a relog the player would keep 88457 / 88459 with no dancer, and Legion's gossip conditions (aura
// present / absent) would offer only the next guard. They go at login: the line starts again (MoP's spell_custom_attribute
// DONT_SAVE has no Legion table). Only the player is touched here.
class player_sg_lunk_dancers_login : public PlayerScript
{
public:
    player_sg_lunk_dancers_login() : PlayerScript("player_sg_lunk_dancers_login") { }

    void OnLogin(Player* player, bool /*firstLogin*/) override
    {
        for (uint32 spellId : { SPELL_SUMMON_DANCER_1, SPELL_SUMMON_DANCER_2, SPELL_SUMMON_DANCER_3 })
            player->RemoveAurasDueToSpell(spellId);
    }
};

// 88451 - Lunk's Infectious Dance, cast by the dancing Lunk 47430 on himself (APPLY_AREA_AURA_FRIEND, dummy, 30 yd)
// Sourced: the player danced too while Lunk was with him, walking, fighting, mounted and flying, and stopped once far from Lunk
// (27959 / 28034 comments 2011-02-20 [+9], 2011-02-27 [+15], 2011-08-23 [+5], 2011-11-03 [+5], 2013-03-12, 2013-12-21 [+3]);
// Wowhead: "Only Target If Same Creator". Here the aura reaches only Lunk himself, Lunk's player and that player's dancers (it
// would otherwise land on every friendly unit within 30 yd, strangers who cannot see Lunk included). The dance itself is the
// aura's own client visual (7.3.5: SpellXSpellVisual -> visual 18736 -> kit 17910 -> AnimKit 1048, anim 69 EmoteDance, from aura
// start to aura end): whoever holds the aura dances, and stops when it ends (Lunk gone, or the player more than 30 yd from him).
class spell_sg_lunks_infectious_dance : public AuraScript
{
    PrepareAuraScript(spell_sg_lunks_infectious_dance);

    bool CheckAreaTarget(Unit* target)
    {
        Unit* caster = GetCaster();
        if (!caster || target == caster)
            return true;

        TempSummon* lunk = caster->ToTempSummon();
        ObjectGuid owner = lunk ? lunk->GetSummonerGUID() : ObjectGuid::Empty;
        if (!owner)
            return false;
        if (target->GetGUID() == owner)
            return true;

        switch (target->GetEntry())
        {
            case NPC_IRON_SUMMIT_DANCER_1:
            case NPC_IRON_SUMMIT_DANCER_2:
            case NPC_IRON_SUMMIT_DANCER_3:
                return target->GetOwnerGUID() == owner;
            default:
                return false;
        }
    }

    void Register() override
    {
        DoCheckAreaTarget += AuraCheckAreaTargetFn(spell_sg_lunks_infectious_dance::CheckAreaTarget);
    }
};

void AddSC_searing_gorge_grimesilt()
{
    RegisterCreatureAI(npc_sg_runaway_lunk);
    RegisterCreatureAI(npc_sg_calcinder_image);
    RegisterCreatureAI(npc_sg_dig_boss_dinwhisker);
    RegisterCreatureAI(npc_sg_dig_site_dwarf);
    RegisterCreatureAI(npc_sg_lunk_follower);
    RegisterCreatureAI(npc_sg_lunk_adventurer);
    RegisterSpellAndAuraScriptPair(spell_sg_lunk_summon, spell_sg_lunk_summon_aura);
    RegisterSpellScript(spell_sg_summon_lunk_giver);
    new player_sg_lunk_kill();
    RegisterCreatureAI(npc_sg_iron_summit_dancer);
    RegisterAuraScript(spell_sg_summon_dancer);
    new player_sg_lunk_dancers_login();
    RegisterAuraScript(spell_sg_lunks_infectious_dance);
}
