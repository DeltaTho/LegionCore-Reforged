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

// Hillsbrad Foothills: Ruins of Southshore and Purgation Isle.
//  - Studies in Lethality (28324): the Blight Slimes' anger meter.
//  - *Gurgle* HELP! *Gurgle* (28345): Kingslayer Orkus drowning in the shallows, talked ashore; Kasha collapses on the beach.

#include "ScriptMgr.h"
#include "ScriptedCreature.h"
#include "ScriptedGossip.h"
#include "SmartAI.h"
#include "Player.h"
#include "SpellScript.h"
#include "SpellAuras.h"
#include "SpellAuraEffects.h"
#include "SpellMgr.h"
#include "Vehicle.h"
#include "CombatAI.h"
#include "TemporarySummon.h"
#include "ObjectAccessor.h"
#include "MoveSpline.h"
#include "CreatureTextMgr.h"
#include "QuestData.h"
#include "WorldSession.h"
#include "zone_hillsbrad_scene.h"

enum PurgationIsle
{
    QUEST_GURGLE_HELP                           = 28345,
    QUEST_STORMPIKE_RENDEZVOUS                  = 28348,
    QUEST_THE_ROAD_TO_PURGATION                 = 28375,
    QUEST_THEY_WILL_NEVER_EXPECT_THIS           = 28397,
    QUEST_HEROES_OF_THE_HORDE                   = 28400,

    NPC_KASHA_SOUTHSHORE                        = 48217,
    NPC_KASHA_ROAD_TO_PURGATION                 = 48467,
    NPC_ORKUS_PURGATION_ISLE                    = 48470,
    NPC_ORKUS_HEROES                            = 48503,
    NPC_KASHA_HEROES                            = 48504,
    NPC_PACKLEADER_IVAR_BLOODFANG               = 48485,
    NPC_CAPTAIN_BALINDA_STONEHEARTH             = 48507,
    NPC_VANNDAR_STORMPIKE                       = 48508,
    NPC_STORMPIKE_BATTLE_MASTER                 = 48515,
    NPC_HIGH_WARLORD_CROMUSH                    = 48545,

    ITEM_ALLIANCE_BATTLE_PLANS                  = 64307,

    SPELL_DROWNING                              = 89662,
    SPELL_DETECT_QUEST_INVIS_ZONE_4             = 90115,    // shows the landed Kasha on Purgation Isle (spell_area)
    SPELL_DETECT_QUEST_INVIS_ZONE_5             = 90116,    // shows the perched Kasha at Tarren Mill (spell_area)
    SPELL_RIDE_TO_PURGATION                     = 90122,
    SPELL_SUMMON_KASHA_ROAD_TO_PURGATION        = 90123,
    SPELL_SUMMON_KASHA_HEROES                   = 90278,
    SPELL_SUMMON_ORKUS_PURGATION_ISLE           = 90132,
    SPELL_COMMANDING_SHOUT                      = 82061,    // +2500 health to allies in 20 yards, 2 min

    // Kasha 48467 (Vehicle 1329) and 48504 (Vehicle 1332): seat 0 (9109 / 9114) can control the vehicle, seat 1 (9110 / 9115) is a
    // plain passenger seat the player can leave (CAN_ENTER_OR_EXIT). Orkus takes seat 0, the player seat 1.
    SEAT_ORKUS                                  = 0,
    SEAT_PLAYER                                 = 1,

    GOSSIP_MENU_ORKUS_SOUTHSHORE                = 12430,
    GOSSIP_OPTION_ORKUS_SHALLOW_WATER           = 1,
    GOSSIP_MENU_ORKUS_HEROES                    = 12440,
    GOSSIP_OPTION_ORKUS_READY                   = 0,

    FACTION_ORGRIMMAR                           = 29,       // Orkus' faction at Southshore (48218), so the Stormpike fight him

    ACTION_ORKUS_CARRIED                        = 1,
    ACTION_HEROES_ABORT                         = 2,        // Orkus 48503 / Kasha 48504: end the player's event early
    ACTION_HEROES_DISMISS                       = 3,        // Orkus 48503: Controller II is gone (the player left the zone)
    ACTION_HEROES_DISCARD                       = 4,        // Orkus 48503: a stale second one of the player's, left behind
    ACTION_KASHA_STAND_DOWN                     = 5,        // Kasha 48467 / 48504: the player's watchdog sets the player down

    AREA_PURGATION_ISLE                         = 896,
};

enum PurgationTexts
{
    // Kingslayer Orkus 48218 (Ruins of Southshore)
    TALK_ORKUS_RESCUED                          = 0,        // 48601
    TALK_ORKUS_CALLS_KASHA                      = 1,        // 48602
    TALK_ORKUS_KASHA_NO                         = 2,        // 48603
    TALK_PLAYER_SHALLOW_WATER                   = 3,        // 48605, said by the player

    // Kingslayer Orkus 48470 (riding Kasha in The Road to Purgation)
    TALK_ORKUS_TO_PURGATION_ISLE                = 0,        // 48671
    TALK_ORKUS_FLEW_OFF                         = 1,        // 48675 (boss whisper)
    // Kingslayer Orkus 48470 (the player's companion on Purgation Isle)
    TALK_ORKUS_CHATTER                          = 2,        // 48698, 48702, 48705, 48706, 48708 .. 48719

    // Kingslayer Orkus 48503 (Heroes of the Horde!)
    TALK_ORKUS_GET_DOWN                         = 0,        // 48744
    TALK_ORKUS_MAP_TABLE                        = 1,        // 48747
    TALK_ORKUS_CAREFUL                          = 2,        // 48745
    TALK_ORKUS_PLAN_OF_MY_OWN                   = 3,        // 48752
    TALK_ORKUS_KILL_THE_GUARD                   = 4,        // 48753
    TALK_ORKUS_GET_THE_PLANS                    = 5,        // 48754
    TALK_ORKUS_DO_NOT_WORRY                     = 6,        // 48755
    TALK_ORKUS_LOKTAR                           = 7,        // 48764
    TALK_ORKUS_PLANS_AND_GO                     = 8,        // 48765
    TALK_ORKUS_KASHA_GET_OUT                    = 9,        // 48769
    TALK_ORKUS_FORGET_ABOUT_ME                  = 10,       // 48771
    TALK_ORKUS_CAME_BACK                        = 11,       // 48772
    TALK_ORKUS_ASK_OF_YOU                       = 12,       // 48773
    TALK_ORKUS_TAKE_CARE_OF_KASHA               = 13,       // 48779
    TALK_ORKUS_BEST_FRIEND                      = 14,       // 48778
    TALK_ORKUS_SOMEWHERE_SAFE                   = 15,       // 48774
    TALK_ORKUS_TELL_ME_WHEN_READY               = 16,       // 48757

    // Vanndar Stormpike 48508
    TALK_VANNDAR_LAST_LOKTAR                    = 0,        // 48788

    // High Warlord Cromush 48545 (groups from 20; 10 is his Stormpike Apocalypse yell)
    TALK_CROMUSH_WHAT_HAPPENED                  = 20,       // 48797 .. 48803
};

enum PurgationEvents
{
    // Kasha, The Road to Purgation
    EVENT_ROAD_WAIT_FOR_RIDER                   = 1,
    EVENT_ROAD_TAKE_OFF,
    EVENT_ROAD_LAND,
    EVENT_ROAD_ARRIVE,

    // Orkus, the player's companion on Purgation Isle
    EVENT_COMPANION_SHOUT                       = 5,

    // Kasha, The Road to Purgation: the flight did not end in time
    EVENT_ROAD_OVERDUE                          = 6,

    // Orkus, Heroes of the Horde!
    EVENT_HEROES_WALK                           = 10,
    EVENT_HEROES_WALK_TIMEOUT,
    EVENT_HEROES_WAIT_FOR_PLAYER,
    EVENT_HEROES_TALK,                          // .. EVENT_HEROES_TALK + 6
    EVENT_HEROES_CHARGE                         = 20,
    EVENT_HEROES_KILL_BATTLE_MASTER,
    EVENT_HEROES_CHECK_PLANS,
    EVENT_HEROES_CALL_KASHA,
    EVENT_HEROES_FOLLOW                         = 24,

    // Kasha, Heroes of the Horde!
    EVENT_KASHA_APPROACH                        = 30,
    EVENT_KASHA_LAND_BY_PLAYER,
    EVENT_KASHA_PICK_UP_PLAYER,
    EVENT_KASHA_WAIT_FOR_RIDER,
    EVENT_KASHA_FETCH_ORKUS,
    EVENT_KASHA_GRAB_ORKUS,
    EVENT_KASHA_TAKE_OFF,
    EVENT_KASHA_LAND,
    EVENT_KASHA_ARRIVE,
    EVENT_KASHA_PERCH,
    EVENT_KASHA_PERCH_LAND,
    EVENT_KASHA_ORKUS_TALK                      = 42,       // .. + 4
    EVENT_KASHA_ORKUS_DIES                      = 48,
    EVENT_KASHA_CROMUSH_TALK                    = 50,       // .. + 6
    EVENT_KASHA_FINISH                          = 60,
    EVENT_KASHA_OVERDUE                         = 61,       // the flight to Tarren Mill did not end in time
    EVENT_KASHA_GOT_OFF                         = 62,       // the player got off on the way: set down, or gone elsewhere

    // Orkus 48218, the rescue at Southshore
    EVENT_RESCUE_RESCUED                        = 70,
    EVENT_RESCUE_RUN_ASHORE,
    EVENT_RESCUE_CALL_KASHA,
    EVENT_RESCUE_SUMMON_KASHA,
    EVENT_RESCUE_KASHA_LANDING,
    EVENT_RESCUE_CREDIT,
    EVENT_RESCUE_STAND_UP,
    EVENT_RESCUE_BACK_INTO_WATER,
    EVENT_RESCUE_WATCHDOG,
};

enum PurgationPoints
{
    POINT_ROAD_FLIGHT                           = 1,
    POINT_ROAD_LANDING,
    POINT_HEROES_HIDING,
    POINT_KASHA_ABOVE_PLAYER,
    POINT_KASHA_BY_PLAYER,
    POINT_KASHA_ABOVE_ORKUS,
    POINT_KASHA_FLIGHT,
    POINT_KASHA_TARREN_MILL,
    POINT_KASHA_PERCH_APPROACH,
    POINT_KASHA_PERCH,
    POINT_ROAD_RISE,
    POINT_RESCUE_ASHORE,
    POINT_RESCUE_WATER,
    POINT_RESCUE_KASHA_LANDING,
};

/*######
## *Gurgle* HELP! *Gurgle* (28345): Kingslayer Orkus at the Ruins of Southshore
######*/

// The drowning Orkus (a spawn of his own, phase 186 while 28345 is not done) and his spots. Sourced: Wowhead's pin of 48218 in the
// water, the drowning visual 89662, the lines 48601-48606 and their order (warcraft.wiki.gg: the player explains he stands in
// shallow water, he regains his senses, runs ashore, calls Kasha, she flies in and collapses as she lands). Ours: every timing,
// Kasha's flight, his walk back into the water a minute later for the next player.
uint64 const SPAWN_DROWNING_ORKUS               = 146950200;
Position const OrkusWaterPos                    = { -924.1f, -571.5f, -0.86f, 4.32813f };
Position const OrkusAshorePos                   = { -930.003f, -584.923f, 2.13062f, 3.534f };   // the spot of the Orkus ashore (250828)
Position const RescueKashaSkyPos                = { -945.0f, -545.0f, 20.0f, 5.03f };
Position const RescueKashaLandingPos            = { -935.08f, -587.023f, 1.92238f, 0.780843f }; // the collapsed Kasha (250829)

// 48218 - Kingslayer Orkus (Ruins of Southshore)
// Both of his spawns run this AI, derived from SmartAI so that his entry's SmartAI rows keep running (the Road to Purgation option
// and his lines at the Kasha Will Fly Again turn-in, 2026_11_16_25/28).
// - The Orkus ashore (Legion's 250828, phase 187): his SmartAI rows only, for now.
// - The drowning Orkus (146950200, phase 186): the rescue. The player who picks "Explain to Orkus that he is standing in shallow
//   water." says the line, he regains his senses, runs ashore and calls Kasha, who flies in from the sea and collapses where the
//   collapsed Kasha (250829, phase 200) lies; the player is credited 12 s after the call, which swaps the phases: the kneeling Orkus
//   and the collapsed Kasha take over in the same spots. Other players nearby who still see the drowning Orkus watch the same (his
//   lines are his own, said to everyone around as any NPC's); the option only closes their gossip while he is on his way, and
//   credits them at once while he stands ashore. A minute after the call he walks back into the water for the next player.
struct npc_hillsbrad_kingslayer_orkus_southshoreAI : public SmartAI
{
    explicit npc_hillsbrad_kingslayer_orkus_southshoreAI(Creature* creature) : SmartAI(creature) { }

    enum RescueState
    {
        RESCUE_IN_WATER,
        RESCUE_BUSY,        // on his way ashore, or back into the water
        RESCUE_ASHORE,
    };

    bool IsDrowningOrkus() const { return me->GetDBTableGUIDLow() == SPAWN_DROWNING_ORKUS; }

    void Reset() override
    {
        SmartAI::Reset();
        if (IsDrowningOrkus() && _state != RESCUE_BUSY && _state != RESCUE_ASHORE)
            _state = RESCUE_IN_WATER;
    }

    void JustRespawned() override
    {
        SmartAI::JustRespawned();
        _state = RESCUE_IN_WATER;
        _rescueEvents.Reset();
        _rescuerGUID.Clear();
        _kashaGUID.Clear();
    }

    void sGossipSelect(Player* player, uint32 menuId, uint32 gossipListId) override
    {
        SmartAI::sGossipSelect(player, menuId, gossipListId);

        if (!IsDrowningOrkus() || menuId != GOSSIP_MENU_ORKUS_SOUTHSHORE || gossipListId != GOSSIP_OPTION_ORKUS_SHALLOW_WATER)
            return;

        player->PlayerTalkClass->SendCloseGossip();

        if (player->GetQuestStatus(QUEST_GURGLE_HELP) != QUEST_STATUS_INCOMPLETE)
            return;

        switch (_state)
        {
            case RESCUE_IN_WATER:
                StartRescue(player);
                break;
            case RESCUE_ASHORE:
                // Already on the beach, after another player's rescue: nothing left to show
                CreditSceneQuest(player, QUEST_GURGLE_HELP);
                break;
            default:
                break;
        }
    }

    void MovementInform(uint32 type, uint32 pointId) override
    {
        SmartAI::MovementInform(type, pointId);

        if (type != POINT_MOTION_TYPE || !IsDrowningOrkus())
            return;

        if (pointId == POINT_RESCUE_ASHORE && _state == RESCUE_BUSY)
        {
            _state = RESCUE_ASHORE;
            me->SetWalk(true);
            me->SetFacingTo(OrkusAshorePos.GetOrientation());
            _rescueEvents.ScheduleEvent(EVENT_RESCUE_CALL_KASHA, 1s);
        }
        else if (pointId == POINT_RESCUE_WATER)
        {
            me->SetFacingTo(OrkusWaterPos.GetOrientation());
            me->AddAura(SPELL_DROWNING, me);
            _state = RESCUE_IN_WATER;
            _rescueEvents.Reset();
        }
    }

    void UpdateAI(uint32 diff) override
    {
        SmartAI::UpdateAI(diff);

        if (!IsDrowningOrkus())
            return;

        _rescueEvents.Update(diff);
        while (uint32 eventId = _rescueEvents.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_RESCUE_RESCUED:
                    if (Player* player = ObjectAccessor::GetPlayer(*me, _rescuerGUID))
                        Talk(TALK_ORKUS_RESCUED, player->GetGUID());
                    else
                        Talk(TALK_ORKUS_RESCUED);
                    _rescueEvents.ScheduleEvent(EVENT_RESCUE_RUN_ASHORE, 2s);
                    break;
                case EVENT_RESCUE_RUN_ASHORE:
                    me->SetWalk(false);
                    me->GetMotionMaster()->Clear();
                    me->GetMotionMaster()->MovePoint(POINT_RESCUE_ASHORE, OrkusAshorePos);
                    break;
                case EVENT_RESCUE_CALL_KASHA:
                    Talk(TALK_ORKUS_CALLS_KASHA);
                    _rescueEvents.ScheduleEvent(EVENT_RESCUE_SUMMON_KASHA, 1s);
                    break;
                case EVENT_RESCUE_SUMMON_KASHA:
                    // Kasha comes out of the sky over the water. She inherits his phase (186), so only those who see him see her; her
                    // template's movement row (Ground 1, Flight 1) keeps her aloft while in the air and gives her gravity on the beach.
                    if (TempSummon* kasha = me->SummonCreature(NPC_KASHA_SOUTHSHORE, RescueKashaSkyPos, TEMPSUMMON_TIMED_DESPAWN, 75000))
                    {
                        _kashaGUID = kasha->GetGUID();
                        kasha->SetReactState(REACT_PASSIVE);
                        kasha->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);
                        kasha->SetDisableGravity(true);
                        kasha->SetWalk(false);
                        kasha->GetMotionMaster()->MovePoint(POINT_RESCUE_KASHA_LANDING, RescueKashaLandingPos, false);
                        _rescueEvents.ScheduleEvent(EVENT_RESCUE_KASHA_LANDING, 500ms);
                    }
                    _rescueEvents.ScheduleEvent(EVENT_RESCUE_CREDIT, 12s);
                    _rescueEvents.ScheduleEvent(EVENT_RESCUE_STAND_UP, 60s);
                    break;
                case EVENT_RESCUE_KASHA_LANDING:
                    if (Creature* kasha = ObjectAccessor::GetCreature(*me, _kashaGUID))
                    {
                        if (kasha->GetExactDist(&RescueKashaLandingPos) > 1.5f && !kasha->movespline->Finalized())
                        {
                            _rescueEvents.ScheduleEvent(EVENT_RESCUE_KASHA_LANDING, 500ms);
                            break;
                        }

                        // She lands and collapses (as the collapsed Kasha 250829 lies); he cries out and kneels by her
                        kasha->SetDisableGravity(false);
                        kasha->SetFacingTo(RescueKashaLandingPos.GetOrientation());
                        kasha->SetStandState(UNIT_STAND_STATE_DEAD);
                        Talk(TALK_ORKUS_KASHA_NO);
                        me->SetStandState(UNIT_STAND_STATE_KNEEL);
                    }
                    break;
                case EVENT_RESCUE_CREDIT:
                    if (Player* player = ObjectAccessor::GetPlayer(*me, _rescuerGUID))
                        if (player->IsInWorld() && player->IsAlive())
                            CreditSceneQuest(player, QUEST_GURGLE_HELP);
                    _rescuerGUID.Clear();
                    break;
                case EVENT_RESCUE_STAND_UP:
                    if (Creature* kasha = ObjectAccessor::GetCreature(*me, _kashaGUID))
                        kasha->DespawnOrUnsummon();
                    _kashaGUID.Clear();
                    me->SetStandState(UNIT_STAND_STATE_STAND);
                    _rescueEvents.ScheduleEvent(EVENT_RESCUE_BACK_INTO_WATER, 2s);
                    break;
                case EVENT_RESCUE_BACK_INTO_WATER:
                    _state = RESCUE_BUSY;
                    me->SetWalk(true);
                    me->GetMotionMaster()->Clear();
                    me->GetMotionMaster()->MovePoint(POINT_RESCUE_WATER, OrkusWaterPos);
                    break;
                case EVENT_RESCUE_WATCHDOG:
                    // The walk back never ended (a fight on the beach, a path that failed): he is in the water again all the same
                    if (_state != RESCUE_IN_WATER)
                    {
                        TC_LOG_DEBUG("scripts", "npc_hillsbrad_kingslayer_orkus_southshore: the rescue did not end, back into the water");
                        me->SetStandState(UNIT_STAND_STATE_STAND);
                        me->NearTeleportTo(OrkusWaterPos.GetPositionX(), OrkusWaterPos.GetPositionY(), OrkusWaterPos.GetPositionZ(),
                            OrkusWaterPos.GetOrientation());
                        me->AddAura(SPELL_DROWNING, me);
                        _state = RESCUE_IN_WATER;
                        _rescueEvents.Reset();
                    }
                    break;
                default:
                    break;
            }
        }
    }

private:
    void StartRescue(Player* player)
    {
        _state = RESCUE_BUSY;
        _rescuerGUID = player->GetGUID();
        _rescueEvents.Reset();

        // "Your feet are touching the ground, Orkus..." said by the player (as SmartAI's SIMPLE_TALK on a player does)
        sCreatureTextMgr->SendChat(me, TALK_PLAYER_SHALLOW_WATER, player->GetGUID(), CHAT_MSG_ADDON, LANG_ADDON, TEXT_RANGE_NORMAL, 0,
            TEAM_OTHER, false, player);

        me->RemoveAurasDueToSpell(SPELL_DROWNING);
        me->SetFacingToObject(player);
        _rescueEvents.ScheduleEvent(EVENT_RESCUE_RESCUED, 3s);
        _rescueEvents.ScheduleEvent(EVENT_RESCUE_WATCHDOG, 150s);
    }

    EventMap _rescueEvents;
    ObjectGuid _rescuerGUID;
    ObjectGuid _kashaGUID;
    RescueState _state = RESCUE_IN_WATER;
};

class npc_hillsbrad_kingslayer_orkus_southshore : public CreatureScript
{
public:
    npc_hillsbrad_kingslayer_orkus_southshore() : CreatureScript("npc_hillsbrad_kingslayer_orkus_southshore") { }

    CreatureAI* GetAI(Creature* creature) const override
    {
        return new npc_hillsbrad_kingslayer_orkus_southshoreAI(creature);
    }
};

/*######
## Studies in Lethality (28324): the anger meter
######*/

// Sourced: the bar is Lethality Analyzer 88375 (aura 346, UnitPowerBar 24 "Blight Sample": 0 to 250, starts at 0, no regeneration or
// decay) and fills by one per sample through Specimen Collected 88769 (energize alternate power +1, kill credit 48290); the three
// anger auras Slime Anger 89783/89784/89785 (force reaction of faction 1179 "Slime", the Blight Slimes' faction (template 2357), to
// Unfriendly, Unfriendly and Hostile; 20 minutes each) and their three warnings (broadcast_text 48491-48493). warcraft.wiki.gg: the
// meter comes with the quest, the slimes start neutral, turn unfriendly with those warnings as the player samples them and hostile
// "near completion". The only source for hostile at half the meter is one Wowhead comment (quest 28324, 2010-12-04). Later Wowhead
// comments say a logout resets the meter to 0 while the samples still count: in Legion the bar comes from spell_area
// (2026_11_16_23), whose auras are never saved, so a relog gives a fresh bar, as those comments say, and calm slimes.
// Ours: no source applies these spells (no sniffed spell_area, SmartAI or script). The bar comes with the quest and goes at its
// completion or abandonment (spell_area); the anger level follows the meter (Level I from a fifth, Level II from two fifths, Level
// III from half), each sample refreshes it, and when a level runs out it falls to the one below; abandoning the quest calms the
// slimes at once. Sampling does not start combat (Collect Specimen and Depleted carry SPELL_ATTR1_NO_THREAT, Spell.cpp:3010), so a
// slime only fights the player once Level III makes it hostile: then the sampled slime attacks at once, the others on sight.
// Groupmates get 88769's kill credit but not its energize, so a groupmate's quest count runs ahead of their own meter and anger.
enum StudiesInLethality
{
    QUEST_STUDIES_IN_LETHALITY                  = 28324,
    ZONE_HILLSBRAD_FOOTHILLS                    = 267,

    SPELL_LETHALITY_ANALYZER                    = 88375,
    SPELL_SLIME_ANGER_LEVEL_1                   = 89783,
    SPELL_SLIME_ANGER_LEVEL_2                   = 89784,
    SPELL_SLIME_ANGER_LEVEL_3                   = 89785,

    // Blight Slime 48136: creature_text groups 0-2, boss whispers 48491 "The Blight Slimes are beginning to react negatively towards
    // your prodding.", 48492 "The Blight Slimes are getting ANGRY!", 48493 "The Blight Slimes want your blood!"
    TALK_SLIMES_REACT_NEGATIVELY                = 0,
};

static uint32 const SlimeAngerSpells[3] = { SPELL_SLIME_ANGER_LEVEL_1, SPELL_SLIME_ANGER_LEVEL_2, SPELL_SLIME_ANGER_LEVEL_3 };

// The player's anger level, 0 (none) to 3
static uint8 GetSlimeAngerLevel(Player* player)
{
    for (uint8 level = 3; level > 0; --level)
        if (player->HasAura(SlimeAngerSpells[level - 1]))
            return level;
    return 0;
}

static void SetSlimeAngerLevel(Player* player, uint8 level)
{
    for (uint8 i = 0; i < 3; ++i)
        if (i + 1 != level)
            player->RemoveAurasDueToSpell(SlimeAngerSpells[i]);

    if (level)
        player->CastSpell(player, SlimeAngerSpells[level - 1], true);
}

// 88769 - Specimen Collected (cast by the Blight Slime on the player for every Depleted it takes, SmartAI 48136 id 1)
class spell_hillsbrad_specimen_collected : public SpellScript
{
    PrepareSpellScript(spell_hillsbrad_specimen_collected);

    void UpdateAnger()
    {
        Player* player = GetHitPlayer();
        if (!player || !player->HasAura(SPELL_LETHALITY_ANALYZER))
            return;

        int32 maxPower = player->GetMaxPower(POWER_ALTERNATE);
        if (maxPower <= 0)
            return;

        int32 power = player->GetPower(POWER_ALTERNATE);
        uint8 level = 0;
        if (power * 2 >= maxPower)
            level = 3;
        else if (power * 5 >= maxPower * 2)
            level = 2;
        else if (power * 5 >= maxPower)
            level = 1;

        uint8 oldLevel = GetSlimeAngerLevel(player);
        if (level == oldLevel)
        {
            if (level)
                if (Aura* aura = player->GetAura(SlimeAngerSpells[level - 1]))
                    aura->RefreshDuration();
        }
        else
        {
            // Rising comes with its warning, to the sampler only; lower (a fresh meter after a relog) without one
            SetSlimeAngerLevel(player, level);
            if (level > oldLevel)
                if (Creature* slime = GetCaster() ? GetCaster()->ToCreature() : nullptr)
                    TalkToPlayer(slime, uint8(TALK_SLIMES_REACT_NEGATIVELY + level - 1), player);
        }

        // Sampling itself never starts combat, so a slime that the anger made hostile turns on the player who is sampling it
        // ("hostile to you and attack you on sight"), who may be standing still and so never come into its sight again
        if (Creature* slime = GetCaster() ? GetCaster()->ToCreature() : nullptr)
            if (slime->IsAlive() && slime->IsAIEnabled && !slime->isInCombat() && slime->IsHostileTo(player))
                slime->AI()->AttackStart(player);
    }

    void Register() override
    {
        AfterHit += SpellHitFn(spell_hillsbrad_specimen_collected::UpdateAnger);
    }
};

// 89784, 89785 - Slime Anger (Levels II and III): when one runs out, the slimes calm down by a level
class spell_hillsbrad_slime_anger : public AuraScript
{
    PrepareAuraScript(spell_hillsbrad_slime_anger);

    void CalmDown(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        if (GetTargetApplication()->GetRemoveMode() != AURA_REMOVE_BY_EXPIRE)
            return;

        if (Player* player = GetTarget()->ToPlayer())
            player->CastSpell(player, GetId() == SPELL_SLIME_ANGER_LEVEL_3 ? SPELL_SLIME_ANGER_LEVEL_2 : SPELL_SLIME_ANGER_LEVEL_1, true);
    }

    void Register() override
    {
        AfterEffectRemove += AuraEffectRemoveFn(spell_hillsbrad_slime_anger::CalmDown, EFFECT_0, SPELL_AURA_FORCE_REACTION, AURA_EFFECT_HANDLE_REAL);
    }
};

// The anger follows the meter, and goes with it: abandoning Studies in Lethality calms the slimes at once (MoP's QuestScript did it
// on the status NONE; the meter itself goes with spell_area when the quest leaves the log, RemoveActiveQuest -> SetQuestUpdate), and
// so do a login and leaving Hillsbrad, which give the player a fresh, empty meter (spell_area auras are never saved and are cast
// anew in the zone) while the Slime Anger auras are saved and kept: the slimes would stay hostile over an empty bar (ours).
class player_hillsbrad_studies_in_lethality : public PlayerScript
{
public:
    player_hillsbrad_studies_in_lethality() : PlayerScript("player_hillsbrad_studies_in_lethality") { }

    void OnQuestAbandon(Player* player, Quest const* quest) override
    {
        if (quest->GetQuestId() == QUEST_STUDIES_IN_LETHALITY)
            SetSlimeAngerLevel(player, 0);
    }

    void OnLogin(Player* player) override
    {
        if (GetSlimeAngerLevel(player))
            SetSlimeAngerLevel(player, 0);
    }

    void OnUpdateZone(Player* player, uint32 newZone, uint32 /*newArea*/) override
    {
        if (newZone != ZONE_HILLSBRAD_FOOTHILLS && GetSlimeAngerLevel(player))
            SetSlimeAngerLevel(player, 0);
    }
};

void AddSC_hillsbrad_purgation()
{
    new npc_hillsbrad_kingslayer_orkus_southshore();
    RegisterSpellScript(spell_hillsbrad_specimen_collected);
    RegisterAuraScript(spell_hillsbrad_slime_anger);
    new player_hillsbrad_studies_in_lethality();
}
