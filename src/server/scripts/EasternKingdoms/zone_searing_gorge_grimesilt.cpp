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

void AddSC_searing_gorge_grimesilt()
{
    RegisterCreatureAI(npc_sg_runaway_lunk);
    RegisterCreatureAI(npc_sg_calcinder_image);
}
