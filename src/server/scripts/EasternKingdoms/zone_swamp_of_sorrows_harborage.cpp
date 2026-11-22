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

// Swamp of Sorrows: the Harborage and Splinterspear (With Dying Breath, Remember the Light).

#include "ScriptMgr.h"
#include "ScriptedCreature.h"
#include "CreatureTextMgr.h"
#include "ObjectAccessor.h"
#include "Player.h"
#include "Group.h"
#include "TemporarySummon.h"
#include "SpellScript.h"
#include "Timer.h"
#include "zone_hillsbrad_scene.h"
#include <mutex>
#include <unordered_map>

/*######
## With Dying Breath (27911, Horde): Helgrum's last moments
######*/

enum WithDyingBreath
{
    QUEST_WITH_DYING_BREATH         = 27911,
    NPC_HELGRUM_THE_SWIFT           = 1442,

    TALK_HELGRUM_WATCH_OVER_YOU     = 0,    // 1442 group 0: bt 49703 "Be strong, Neeka. I will watch over you..." (say)
    TALK_NEEKA_CRIES                = 0,    // 47041 group 0: bt 6104 "%s cries." (text emote, row emote 18 EMOTE_ONESHOT_CRY)

    EVENT_WDB_HELGRUM_RISES         = 1,
    EVENT_WDB_HELGRUM_DIES,
    EVENT_WDB_NEEKA_CRIES,
    EVENT_WDB_RESTORE_DELAYS,

    // The Splinterspear tower top: a Stonard Grunt asks after Helgrum, Neeka sends him back to his post
    NPC_STONARD_GRUNT               = 866,
    TALK_GRUNT_ASKS                 = 0,    // 866 group 0: bt 47808-47811 (one of four)
    TALK_NEEKA_ANSWERS              = 1,    // 47041 group 1: bt 47812-47815 (one of four)
    EMOTE_GRUNT_SALUTE              = 66,   // EMOTE_ONESHOT_SALUTE

    EVENT_TOWER_GRUNT_ASKS,
    EVENT_TOWER_NEEKA_ANSWERS,
    EVENT_TOWER_GRUNT_SALUTES,
};

// ===== With Dying Breath: the scene's choices, in one place =====
// Sourced (wiki quest_27911 "On accept"; Wowhead 27911 2011-08-25 [+13], 2012-04-30 [+23], 2014-05-19 [+1]): it plays on accept;
// Helgrum gets up out of bed, says "Be strong, Neeka. I will watch over you..." and dies with the normal death animation; Neeka
// cries; afterwards he is there again "like nothing happened", and every abandon and retake plays it again. Ours: the times below,
// about 30 s until he is back in bed (less in practice: he has no loot, so Creature::AllLootRemovedFromCorpse shortens corpse and
// respawn time by Rate.Corpse.Decay.Looted, about 17-18 s with the default 0.5; harmless, the delay restore waits until he is
// alive), and that it is public (everyone on the tower sees and hears it).
// Guard: an accept plays the scene when Helgrum lies alive in his bed and no scene is under way; an accept while one is (he is
// standing, dead, or not yet back) watches that one.
static constexpr uint32 WdbHelgrumRisesMs       = 1000;   // he stands up and says his line
static constexpr uint32 WdbHelgrumDiesMs        = 3500;   // he dies
static constexpr uint32 WdbNeekaCriesMs         = 4500;   // she cries
static constexpr uint32 WdbCorpseSeconds        = 25;     // his body lies by the bed this long...
static constexpr uint32 WdbRespawnSeconds       = 5;      // ...and he is back in bed (template addon StandState 3) this much later
static constexpr float  WdbHelgrumRange         = 15.0f;  // Helgrum's bed is 1.4 yd from Neeka (spawns 88553 / 88551)

// ===== The tower grunt's question: the choices, in one place =====
// Sourced (Wowhead npc 47041 2010-11-26 [+13]): a grunt on the tower asks Neeka whether anything can be done, she tells him to stand
// his post (bt 47809-47811 / 47813-47815 quoted there; 47808 / 47812 are the fourth of each set, next to them by id). Ours: the
// times, any answer to any question, the salute. The grunt is the nearest alive, out-of-combat Stonard Grunt within 10 yd of Neeka
// on her floor (|dz| < 3): Legion's spawn 88552 on the tower top, 6.4 yd away (88557 wanders a floor below at z 33.9, 88554 stands
// at the foot). Entry 866 keeps its own generic AI and abilities (creature_template_spell 12169/12170); Neeka drives the talk.
static constexpr uint32 TowerFirstMinMs         = 120000; // the first question 2-3 min after Neeka's AI starts...
static constexpr uint32 TowerFirstMaxMs         = 180000;
static constexpr uint32 TowerNextMinMs          = 180000; // ...then every 3-5 min
static constexpr uint32 TowerNextMaxMs          = 300000;
static constexpr uint32 TowerRetryMs            = 10000;  // in combat, during Helgrum's scene, or no grunt there: try again soon
static constexpr uint32 TowerAnswerMs           = 4000;   // Neeka answers this long after the question
static constexpr uint32 TowerSaluteMs           = 2500;   // the grunt salutes this long after her answer
static constexpr float  TowerGruntRange         = 10.0f;
static constexpr float  TowerGruntMaxDz         = 3.0f;

// 47041 - Neeka Bloodscar
// With Dying Breath has no objective and completes on accept (Player::AddQuestAndCheckCompletion), so the scene carries no
// credit. The AI's sQuestAccept is called from AddQuestAndCheckCompletion for a creature quest giver (Player.cpp:19174); a
// share-accepted player fires no creature hook and plays nothing (nothing is lost). Helgrum's death and return use his own
// corpse and respawn delays (Creature::setDeathState: respawn = respawn delay + corpse delay), so he is back in bed even if Neeka
// dies meanwhile; the delays are put back once he is up (if Neeka's AI is gone by then they stay 25 / 5 s: harmless, nothing
// else kills him: faction 29, unit_flags 768). He kills himself: no loot recipient, so no loot, experience or reputation.
// If Neeka dies or evades after he stood up but before he died, he lies down in his bed again and the scene is over.
struct npc_neeka_bloodscar : public ScriptedAI
{
    explicit npc_neeka_bloodscar(Creature* creature) : ScriptedAI(creature)
    {
        _events.ScheduleEvent(EVENT_TOWER_GRUNT_ASKS, urand(TowerFirstMinMs, TowerFirstMaxMs));
    }

    void sQuestAccept(Player* /*player*/, Quest const* quest) override
    {
        if (quest->GetQuestId() != QUEST_WITH_DYING_BREATH || _sceneActive)
            return;     // he is up and about to die: this accept watches that

        Creature* helgrum = ObjectAccessor::GetCreature(*me, _helgrumGUID);
        if (!helgrum)
            helgrum = me->FindNearestCreature(NPC_HELGRUM_THE_SWIFT, WdbHelgrumRange, true);
        if (!helgrum || !helgrum->IsAlive() || !helgrum->IsInWorld())
            return;     // dead, or not yet back in his bed: the scene under way is the one to watch

        _helgrumGUID = helgrum->GetGUID();
        _sceneActive = true;
        _events.ScheduleEvent(EVENT_WDB_HELGRUM_RISES, WdbHelgrumRisesMs);
        _events.ScheduleEvent(EVENT_WDB_HELGRUM_DIES, WdbHelgrumDiesMs);
        _events.ScheduleEvent(EVENT_WDB_NEEKA_CRIES, WdbNeekaCriesMs);
    }

    void JustDied(Unit* /*killer*/) override
    {
        StopScene();
    }

    void EnterEvadeMode() override
    {
        StopScene();
        ScriptedAI::EnterEvadeMode();
    }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);
        while (uint32 eventId = _events.ExecuteEvent())
            RunEvent(eventId);

        if (!UpdateVictim())
            return;

        DoMeleeAttackIfReady();
    }

private:
    void RunEvent(uint32 eventId)
    {
        Creature* helgrum = ObjectAccessor::GetCreature(*me, _helgrumGUID);
        switch (eventId)
        {
            case EVENT_WDB_HELGRUM_RISES:
                if (helgrum && helgrum->IsAlive())
                {
                    helgrum->SetStandState(UNIT_STAND_STATE_STAND);
                    sCreatureTextMgr->SendChat(helgrum, TALK_HELGRUM_WATCH_OVER_YOU);
                }
                break;
            case EVENT_WDB_HELGRUM_DIES:
                _sceneActive = false;   // from now on "he is dead" guards the replay, until he is back in his bed
                if (helgrum && helgrum->IsAlive())
                {
                    if (!_delaysSaved)
                    {
                        _oldCorpseDelay = helgrum->GetCorpseDelay();
                        _oldRespawnDelay = helgrum->GetRespawnDelay();
                        _delaysSaved = true;
                    }
                    helgrum->SetCorpseDelay(WdbCorpseSeconds);
                    helgrum->SetRespawnDelay(WdbRespawnSeconds);
                    helgrum->Kill(helgrum);
                    _events.ScheduleEvent(EVENT_WDB_RESTORE_DELAYS, (WdbCorpseSeconds + WdbRespawnSeconds + 1) * IN_MILLISECONDS);
                }
                break;
            case EVENT_WDB_NEEKA_CRIES:
                Talk(TALK_NEEKA_CRIES);
                break;
            case EVENT_TOWER_GRUNT_ASKS:
            {
                Creature* grunt = me->IsAlive() && !me->isInCombat() && !SceneUnderWay() ? FindTowerGrunt() : nullptr;
                if (!grunt)
                {
                    _events.ScheduleEvent(EVENT_TOWER_GRUNT_ASKS, TowerRetryMs);
                    break;
                }
                _gruntGUID = grunt->GetGUID();
                sCreatureTextMgr->SendChat(grunt, TALK_GRUNT_ASKS);
                _events.ScheduleEvent(EVENT_TOWER_NEEKA_ANSWERS, TowerAnswerMs);
                _events.ScheduleEvent(EVENT_TOWER_GRUNT_ASKS, urand(TowerNextMinMs, TowerNextMaxMs));
                break;
            }
            case EVENT_TOWER_NEEKA_ANSWERS:
                if (me->IsAlive() && !me->isInCombat())
                {
                    Talk(TALK_NEEKA_ANSWERS);
                    _events.ScheduleEvent(EVENT_TOWER_GRUNT_SALUTES, TowerSaluteMs);
                }
                break;
            case EVENT_TOWER_GRUNT_SALUTES:
                if (Creature* grunt = ObjectAccessor::GetCreature(*me, _gruntGUID))
                    if (grunt->IsAlive() && !grunt->isInCombat())
                        grunt->HandleEmoteCommand(EMOTE_GRUNT_SALUTE);
                break;
            case EVENT_WDB_RESTORE_DELAYS:
                if (helgrum && helgrum->IsAlive())
                {
                    helgrum->SetCorpseDelay(_oldCorpseDelay);
                    helgrum->SetRespawnDelay(_oldRespawnDelay);
                }
                else if (helgrum)
                    _events.ScheduleEvent(EVENT_WDB_RESTORE_DELAYS, 1 * IN_MILLISECONDS);
                break;
            default:
                break;
        }
    }

    // Helgrum is up or dead (or not yet back in his bed): no small talk on the tower meanwhile
    bool SceneUnderWay() const
    {
        if (_sceneActive)
            return true;
        Creature* helgrum = ObjectAccessor::GetCreature(*me, _helgrumGUID);
        return helgrum && !helgrum->IsAlive();
    }

    Creature* FindTowerGrunt() const
    {
        std::list<Creature*> grunts;
        me->GetCreatureListWithEntryInGrid(grunts, NPC_STONARD_GRUNT, TowerGruntRange);
        Creature* nearest = nullptr;
        for (Creature* grunt : grunts)
        {
            if (!grunt->IsAlive() || grunt->isInCombat() || std::fabs(grunt->GetPositionZ() - me->GetPositionZ()) >= TowerGruntMaxDz)
                continue;
            if (!nearest || me->GetDistance(grunt) < me->GetDistance(nearest))
                nearest = grunt;
        }
        return nearest;
    }

    // Neeka died or evaded during the scene: a Helgrum still standing lies down in his bed again and the scene is over; a dead
    // one comes back by his own delays
    void StopScene()
    {
        if (!_sceneActive)
            return;
        _sceneActive = false;

        _events.CancelEvent(EVENT_WDB_HELGRUM_RISES);
        _events.CancelEvent(EVENT_WDB_HELGRUM_DIES);
        _events.CancelEvent(EVENT_WDB_NEEKA_CRIES);

        if (Creature* helgrum = ObjectAccessor::GetCreature(*me, _helgrumGUID))
            if (helgrum->IsAlive())
                helgrum->SetStandState(UNIT_STAND_STATE_SLEEP);
    }

    EventMap _events;
    ObjectGuid _helgrumGUID;
    ObjectGuid _gruntGUID;
    bool _sceneActive = false;
    bool _delaysSaved = false;
    uint32 _oldCorpseDelay = 0;
    uint32 _oldRespawnDelay = 0;
};

/*######
## Remember the Light (24913, Alliance): Velen comes for Magtoor
######*/

enum RememberTheLight
{
    QUEST_REMEMBER_THE_LIGHT            = 24913,

    NPC_RTL_PROPHET_VELEN               = 46986,
    NPC_RTL_EXODAR_PORTAL               = 46988,
    NPC_RTL_ANCHORITE_AVUUN             = 47001,
    NPC_RTL_MAGTOOR                     = 47004,
    NPC_RTL_PROXY_CREDIT                = 47541,    // "Magtoor passed on" (objective 266924)
    NPC_RTL_RESIDENT_AVUUN              = 17127,
    NPC_RTL_RESIDENT_MAGTOOR            = 1776,

    SPELL_RTL_MASTER_SUMMON_TRIGGER     = 87530,    // the quest's start spell (SourceSpellID): the portal, personal, 240 s
    SPELL_RTL_EXODAR_PORTAL_STATE       = 87488,    // the portal's look
    SPELL_RTL_EXTREME_UNCTION           = 87524,    // Velen's channel on Magtoor; ticks Rise to the Light 87525 (the light)
    SPELL_RTL_RISE_TO_THE_LIGHT         = 87525,

    TALK_RTL_AVUUN_NOTHING              = 0,        // 47001: bt 47047 "Even now, nothing..."
    TALK_RTL_AVUUN_PROPHET              = 1,        // 47001: bt 47048 "Prophet Velen!"
    TALK_RTL_AVUUN_THANK_YOU            = 2,        // 47001: bt 47049 "...thank you, Prophet..."
    TALK_RTL_VELEN_DECADES              = 0,        // 46986: bt 47041 "Some have spent decades..."
    TALK_RTL_VELEN_SUFFERING            = 1,        // 46986: bt 47042 "The Light wishes suffering on none..."
    TALK_RTL_VELEN_BATTLE               = 2,        // 46986: bt 47043 "Even now, the true battle..."
    TALK_RTL_VELEN_READY                = 3,        // 46986: bt 47044 "Magtoor, you have endured your plight bravely..."
    TALK_RTL_VELEN_RAISE_YOU            = 4,        // 46986: bt 47045 "Then may the Light save you and raise you up."
    TALK_RTL_VELEN_REMEMBER             = 5,        // 46986: bt 47046 "Remember, Avuun. Not all who wander are lost."
    TALK_RTL_MAGTOOR_YES                = 0,        // 47004: bt 47051 "Yes..."

    POINT_RTL_VELEN_ARRIVED             = 1,
    POINT_RTL_VELEN_LEFT                = 2,

    DATA_RTL_MAGTOOR                    = 1,        // portal GetGUID: this scene's Magtoor (for Extreme Unction's target)
};

enum RtlStep : uint32
{
    RTL_STEP_AVUUN_DESPAIRS             = 1,
    RTL_STEP_PORTAL_OPENS,
    RTL_STEP_VELEN_STEPS_THROUGH,
    RTL_STEP_VELEN_DECADES,
    RTL_STEP_AVUUN_PROPHET,
    RTL_STEP_VELEN_SUFFERING,
    RTL_STEP_VELEN_BATTLE,
    RTL_STEP_VELEN_ASKS_MAGTOOR,
    RTL_STEP_MAGTOOR_YES,
    RTL_STEP_VELEN_RAISE_YOU,
    RTL_STEP_EXTREME_UNCTION,
    RTL_STEP_MAGTOOR_GONE,
    RTL_STEP_VELEN_REMEMBER,
    RTL_STEP_AVUUN_THANKS,
    RTL_STEP_AVUUN_FACES_BED,
    RTL_STEP_CREDIT_VELEN_LEAVES,
    RTL_STEP_PORTAL_CLOSES,
    RTL_STEP_CHECK_VIEWERS,                         // not a cue: every RtlViewerCheckMs while the scene runs
};

struct RtlCue
{
    uint32 atMs;                                    // after the accept
    RtlStep step;
};

// ===== Remember the Light: the scene's choices, in one place =====
// Sourced (wiki quest_24913 "On accept"; Wowhead 24913 2011-08-11 [+14], 2010-12-18 [+20]; the DBC spells 87524-87538, whose
// summons are personal): it plays when the quest is accepted, as a personal scene; the order of what happens and of the lines
// (Avuun's despair first, then the portal opens and Velen steps through); Velen channels Extreme Unction on Magtoor, light fills
// the room and Magtoor is gone; Velen walks back into the portal; the quest completes at the end.
// Ours: the times below (about 53 s to the credit, MoP's); that the holders of the quest in the player's group watch the same
// scene and are credited by it (others in the house, a group member without the quest included, see and hear nothing of it);
// the portal's look (87488 on the invisible portal unit); Velen's walk to Legion's bed point (the removed SmartAI scene's).
static constexpr RtlCue RtlTimeline[] =
{
    {  1000, RTL_STEP_AVUUN_DESPAIRS        },      // Avuun: "Even now, nothing. Why?..."
    {  3000, RTL_STEP_PORTAL_OPENS          },      // the portal from the Exodar opens by the door
    {  4500, RTL_STEP_VELEN_STEPS_THROUGH   },      // Velen comes out of the portal and walks to the bed
    {  7500, RTL_STEP_VELEN_DECADES         },      // Velen: "Some have spent decades..."
    { 10500, RTL_STEP_AVUUN_PROPHET         },      // Avuun turns to him: "Prophet Velen!"
    { 13500, RTL_STEP_VELEN_SUFFERING       },      // Velen: "The Light wishes suffering on none..."
    { 19500, RTL_STEP_VELEN_BATTLE          },      // Velen: "Even now, the true battle..."
    { 27000, RTL_STEP_VELEN_ASKS_MAGTOOR    },      // Velen turns to the bed: "Magtoor, ... Are you ready...?"
    { 33000, RTL_STEP_MAGTOOR_YES           },      // Magtoor: "Yes..."
    { 36000, RTL_STEP_VELEN_RAISE_YOU       },      // Velen: "Then may the Light save you and raise you up."
    { 38000, RTL_STEP_EXTREME_UNCTION       },      // Velen channels Extreme Unction on Magtoor (5 s, the light)
    { 43000, RTL_STEP_MAGTOOR_GONE          },      // Magtoor is gone
    { 45000, RTL_STEP_VELEN_REMEMBER        },      // Velen turns to Avuun: "Remember, Avuun. Not all who wander are lost."
    { 50000, RTL_STEP_AVUUN_THANKS          },      // Avuun: "...thank you, Prophet..."
    { 52500, RTL_STEP_AVUUN_FACES_BED       },      // Avuun turns back to where the resident faces (no snap at the swap)
    { 53500, RTL_STEP_CREDIT_VELEN_LEAVES   },      // the credit; Avuun's copy goes, the resident is back; Velen walks out
    { 59500, RTL_STEP_PORTAL_CLOSES         },      // whatever is left goes, the portal closes
};

static constexpr uint32 RtlViewerCheckMs        = 500;
static constexpr uint32 RtlMaxDurationMs        = 240000;   // 87530's duration
static constexpr uint32 AREA_THE_HARBORAGE      = 657;
static constexpr float RtlStartRange            = 25.0f;    // a holder this close to Avuun with no scene gets one
static constexpr float RtlHearRange             = 60.0f;    // the lines reach the scene's viewers this close to the portal
static constexpr float RtlStayRange             = 100.0f;   // a holder keeps the scene going while in The Harborage or this close
static constexpr float RtlSearchRange           = 160.0f;   // covers The Harborage from the portal (its far edge is about 145 yd)
static constexpr float RtlDeadCreditRange       = 40.0f;    // a dead holder (corpse or ghost) belongs to it this close to Avuun
static constexpr uint32 RtlRestartThrottleMs    = 1000;     // the restart check runs at most this often per player

Position const RtlPortalSpot = { -10106.0f, -2755.07f, 25.3386f, 6.09001f };    // spell_target_position 87530 / 87536 (both TDBs)
Position const RtlVelenSpot  = { -10100.5f, -2756.62f, 25.36f, 6.19f };         // Legion's bed point (the removed SmartAI scene's)
Position const RtlAvuunSpot  = { -10096.9f, -2754.94f, 25.4567f, 4.55531f };    // resident Avuun's spawn = 87534's target
Position const RtlMagtoorSpot = { -10096.7f, -2756.99f, 26.3343f, 2.9147f };    // 87538's target (fallback; the resident's spot wins)

// A holder of the quest who belongs to a scene: still in The Harborage or near Avuun; a dead one only near Avuun
static bool IsRtlParticipant(Player* player)
{
    if (!player || !player->IsInWorld() || player->GetMapId() != 0 || player->GetSession()->PlayerLogout())
        return false;

    if (player->GetQuestStatus(QUEST_REMEMBER_THE_LIGHT) != QUEST_STATUS_INCOMPLETE)
        return false;

    float dist = player->GetExactDist(&RtlAvuunSpot);
    if (!player->IsAlive())
        return dist <= RtlDeadCreditRange;
    return player->GetCurrentAreaID() == AREA_THE_HARBORAGE || dist <= RtlStayRange;
}

static void CreditRtl(Player* player)
{
    if (player->GetQuestStatus(QUEST_REMEMBER_THE_LIGHT) == QUEST_STATUS_INCOMPLETE)
        player->KilledMonsterCredit(NPC_RTL_PROXY_CREDIT);
}

struct npc_rtl_exodar_portal;
static npc_rtl_exodar_portal* FindRtlScene(Player* player, Creature const* exclude);

// 46988 - Exodar Portal: the scene's controller.
// Summoned by the quest's start spell 87530 (quest_template_addon.SourceSpellID, cast by the core on every accept,
// QuestHandler.cpp:245 and :646): a TIMED_DESPAWN summon of the player at spell_target_position, personal to him (SummonProperties
// 492 flag 0x10: Map::SummonCreature puts his guid on its visibility list). One scene per group: a portal summoned for a player
// who already belongs to a scene (his own, or one of a group member) goes at once and he joins that one.
// Who sees what. Legion hides an object with a non-empty visibility list from every player whose guid (or whose group's guid)
// is not on it (WorldObject::canSeeOrDetect); creatures ignore the lists, so Velen walks to and channels at his own Magtoor. The
// viewers are the holders of the quest in progress who belong to the scene (IsRtlParticipant): the player, then every member of
// his group on the map who holds it (added at the start, on a late accept, on walking in); each one's player guid (not the
// group's: a member without the quest keeps seeing the residents and nothing of the scene) is put on the portal's and every
// actor's list. The actors are summoned with the list (SummonCreature's viewersList), not with the DBC spells 87534/87536/87538:
// their personal flag would put the portal's guid on the list and no player would see them. The residents Anchorite Avuun 17127
// and Magtoor 1776 carry quest invisibility (template auras 49414 / 49415, both TDBs); spell_area in The Harborage gives 49416
// (sees Avuun) unless 24913 is in progress and 49417 (sees Magtoor) only before it is taken, so a holder sees the copies in place
// of the residents. Every line goes to each viewer alone (TalkToPlayer: Legion's creature_text has no personal range).
// It ends early, without credit and with every actor gone, when no viewer belongs to it any more (walked out of The Harborage,
// logged out, released far away, abandoned: a viewer who stops belonging is taken off the lists at once, so an abandon in the
// house shows the residents and not the copies), or at the 240 s limit. Whoever still holds the quest gets a new scene by
// coming back to Avuun (player_rtl_scene_restart).
struct npc_rtl_exodar_portal : public ScriptedAI
{
    enum State
    {
        STATE_NONE,
        STATE_DISCARD,      // not a scene: goes at its first update
        STATE_RUNNING,
        STATE_ENDING,       // credited; Velen is leaving
        STATE_DONE,
    };

    explicit npc_rtl_exodar_portal(Creature* creature) : ScriptedAI(creature) { }

    void IsSummonedBy(Unit* summoner) override
    {
        me->SetReactState(REACT_PASSIVE);

        Player* player = summoner ? summoner->ToPlayer() : nullptr;
        if (!player || !IsRtlParticipant(player))
        {
            // A shared accept far from the house, or the quest no longer open: the restart starts a scene at Avuun
            _state = STATE_DISCARD;
            return;
        }

        if (npc_rtl_exodar_portal* scene = FindRtlScene(player, me))
        {
            scene->Join(player);
            _state = STATE_DISCARD;
            return;
        }

        _state = STATE_RUNNING;
        _viewers.insert(player->GetGUID());   // already on the portal's list (personal summon)
        AddGroupParticipants(player);

        // The copies come in the accept's tick, as the residents go for him, on the residents' own spots
        Position avuunSpot = RtlAvuunSpot;
        if (Creature* resident = me->FindNearestCreature(NPC_RTL_RESIDENT_AVUUN, 60.0f, true))
            avuunSpot = resident->GetPosition();
        Position magtoorSpot = RtlMagtoorSpot;
        if (Creature* resident = me->FindNearestCreature(NPC_RTL_RESIDENT_MAGTOOR, 60.0f, true))
            magtoorSpot = resident->GetPosition();

        _avuunFacing = avuunSpot.GetOrientation();
        _avuunGUID = SummonActor(NPC_RTL_ANCHORITE_AVUUN, avuunSpot);
        _magtoorGUID = SummonActor(NPC_RTL_MAGTOOR, magtoorSpot);

        for (RtlCue const& cue : RtlTimeline)
            _events.ScheduleEvent(cue.step, cue.atMs);
        _events.ScheduleEvent(RTL_STEP_CHECK_VIEWERS, RtlViewerCheckMs);
    }

    ObjectGuid GetGUID(int32 id) override
    {
        return id == DATA_RTL_MAGTOOR ? _magtoorGUID : ObjectGuid::Empty;
    }

    bool IsActive() const { return _state == STATE_RUNNING || _state == STATE_ENDING; }

    bool HasViewer(ObjectGuid const& guid) const { return _viewers.count(guid) != 0; }

    // The scene of this player's group: a viewer is in his group
    bool IsSceneOfGroup(Group const* group) const
    {
        if (!group)
            return false;
        for (ObjectGuid const& guid : _viewers)
            if (group->IsMember(guid))
                return true;
        return false;
    }

    // A holder of the quest who belongs to this scene (a late accept, a restart at Avuun, a group member walking in): he watches
    // the rest of it; once it has credited, he is credited at once
    void Join(Player* player)
    {
        if (!IsRtlParticipant(player))
            return;
        if (_state == STATE_ENDING)
        {
            CreditRtl(player);
            return;
        }
        if (_state == STATE_RUNNING)
            AddViewer(player->GetGUID());
    }

    // A viewer abandons the quest (called before the quest leaves his log, so in the same tick as spell_area brings the residents
    // back for him): he leaves the scene now, not at the next viewer check, so he never sees the copies beside the residents. The
    // last viewer ends it (lists untouched, see CheckViewers)
    void Leave(ObjectGuid const& guid)
    {
        if (_state != STATE_RUNNING || !HasViewer(guid))
            return;
        if (_viewers.size() == 1)
            Abort();
        else
            RemoveViewer(guid);
    }

    void UpdateAI(uint32 diff) override
    {
        switch (_state)
        {
            case STATE_DISCARD:
                _state = STATE_DONE;
                me->DespawnOrUnsummon();
                return;
            case STATE_NONE:
            case STATE_DONE:
                return;
            default:
                break;
        }

        _elapsed += diff;
        if (_elapsed >= RtlMaxDurationMs)
        {
            Abort();
            return;
        }

        _events.Update(diff);
        while (uint32 step = _events.ExecuteEvent())
        {
            RunStep(RtlStep(step));
            if (_state == STATE_DONE)
                return;
        }
    }

    void AttackStart(Unit* /*who*/) override { }
    void MoveInLineOfSight(Unit* /*who*/) override { }
    void EnterEvadeMode() override { }

private:
    ObjectGuid SummonActor(uint32 entry, Position const& pos)
    {
        GuidUnorderedSet viewers = _viewers;
        if (TempSummon* actor = me->SummonCreature(entry, pos, TEMPSUMMON_MANUAL_DESPAWN, 0, 0, ObjectGuid::Empty, &viewers))
            return actor->GetGUID();
        TC_LOG_ERROR("scripts", "npc_rtl_exodar_portal: could not summon actor %u", entry);
        return ObjectGuid::Empty;
    }

    void AddViewer(ObjectGuid const& guid)
    {
        if (!_viewers.insert(guid).second)
            return;
        for (WorldObject* object : SceneObjects())
        {
            object->AddPlayerInPersonnalVisibilityList(guid);
            object->UpdateObjectVisibility();
        }
    }

    void RemoveViewer(ObjectGuid const& guid)
    {
        if (!_viewers.erase(guid))
            return;
        for (WorldObject* object : SceneObjects())
        {
            object->RemovePlayerFromPersonnalVisibilityList(guid);
            object->UpdateObjectVisibility();
        }
    }

    // The members of this player's group on the map who hold the quest and belong to no other scene
    void AddGroupParticipants(Player* player)
    {
        Group* group = player->GetGroup();
        if (!group)
            return;
        for (GroupReference* ref = group->GetFirstMember(); ref != nullptr; ref = ref->next())
        {
            Player* member = ref->getSource();
            if (!member || member == player || !member->IsInMap(me) || HasViewer(member->GetGUID()) || !IsRtlParticipant(member))
                continue;
            if (FindRtlScene(member, me))
                continue;
            AddViewer(member->GetGUID());
        }
    }

    std::vector<WorldObject*> SceneObjects()
    {
        std::vector<WorldObject*> objects;
        objects.push_back(me);
        for (ObjectGuid const& guid : { _avuunGUID, _magtoorGUID, _velenGUID })
            if (Creature* actor = ObjectAccessor::GetCreature(*me, guid))
                objects.push_back(actor);
        return objects;
    }

    void CheckViewers()
    {
        std::vector<ObjectGuid> gone;
        std::vector<Player*> present;
        for (ObjectGuid const& guid : _viewers)
        {
            Player* viewer = ObjectAccessor::GetPlayer(*me, guid);
            if (!IsRtlParticipant(viewer))
                gone.push_back(guid);
            else
                present.push_back(viewer);
        }

        // Nobody left: end with the lists as they are. Emptying them first would make every object public (an empty list is no
        // restriction, WorldObject::MustBeVisibleOnlyForSomePlayers) until the despawn
        if (present.empty())
        {
            Abort();
            return;
        }

        for (ObjectGuid const& guid : gone)
            RemoveViewer(guid);

        for (Player* viewer : present)
            AddGroupParticipants(viewer);
    }

    void RunStep(RtlStep step)
    {
        Creature* avuun = Actor(_avuunGUID);
        Creature* magtoor = Actor(_magtoorGUID);
        Creature* velen = Actor(_velenGUID);

        switch (step)
        {
            case RTL_STEP_CHECK_VIEWERS:
                if (_state != STATE_RUNNING)
                    break;
                CheckViewers();
                if (_state == STATE_RUNNING)
                    _events.ScheduleEvent(RTL_STEP_CHECK_VIEWERS, RtlViewerCheckMs);
                break;
            case RTL_STEP_AVUUN_DESPAIRS:
                Say(avuun, TALK_RTL_AVUUN_NOTHING);
                break;
            case RTL_STEP_PORTAL_OPENS:
                me->CastSpell(me, SPELL_RTL_EXODAR_PORTAL_STATE, true);
                break;
            case RTL_STEP_VELEN_STEPS_THROUGH:
                _velenGUID = SummonActor(NPC_RTL_PROPHET_VELEN, RtlPortalSpot);
                if (Creature* walker = Actor(_velenGUID))
                {
                    walker->SetWalk(true);
                    walker->GetMotionMaster()->MovePoint(POINT_RTL_VELEN_ARRIVED, RtlVelenSpot);
                }
                break;
            case RTL_STEP_VELEN_DECADES:
                Say(velen, TALK_RTL_VELEN_DECADES);
                break;
            case RTL_STEP_AVUUN_PROPHET:
                if (avuun && velen)
                    avuun->SetFacingToObject(velen);
                Say(avuun, TALK_RTL_AVUUN_PROPHET);
                break;
            case RTL_STEP_VELEN_SUFFERING:
                Say(velen, TALK_RTL_VELEN_SUFFERING);
                break;
            case RTL_STEP_VELEN_BATTLE:
                Say(velen, TALK_RTL_VELEN_BATTLE);
                break;
            case RTL_STEP_VELEN_ASKS_MAGTOOR:
                if (velen && magtoor)
                    velen->SetFacingToObject(magtoor);
                Say(velen, TALK_RTL_VELEN_READY);
                break;
            case RTL_STEP_MAGTOOR_YES:
                Say(magtoor, TALK_RTL_MAGTOOR_YES);
                break;
            case RTL_STEP_VELEN_RAISE_YOU:
                Say(velen, TALK_RTL_VELEN_RAISE_YOU);
                break;
            case RTL_STEP_EXTREME_UNCTION:
                // TARGET_UNIT_NEARBY_ENTRY ignores the explicit target in Legion (Spell::SelectImplicitNearbyTargets); the
                // condition names 47004 and spell_rtl_extreme_unction picks this scene's Magtoor among overlapping scenes
                if (velen && magtoor)
                    velen->CastSpell(magtoor, SPELL_RTL_EXTREME_UNCTION, true);
                break;
            case RTL_STEP_MAGTOOR_GONE:
                if (magtoor)
                    magtoor->DespawnOrUnsummon();
                break;
            case RTL_STEP_VELEN_REMEMBER:
                if (velen && avuun)
                    velen->SetFacingToObject(avuun);
                Say(velen, TALK_RTL_VELEN_REMEMBER);
                break;
            case RTL_STEP_AVUUN_THANKS:
                Say(avuun, TALK_RTL_AVUUN_THANK_YOU);
                break;
            case RTL_STEP_AVUUN_FACES_BED:
                if (avuun)
                    avuun->SetFacingTo(_avuunFacing);
                break;
            case RTL_STEP_CREDIT_VELEN_LEAVES:
                Finish(avuun, magtoor, velen);
                break;
            case RTL_STEP_PORTAL_CLOSES:
                _state = STATE_DONE;
                DespawnActors();
                me->DespawnOrUnsummon();
                return;
            default:
                break;
        }
    }

    // The credit, to every viewer who still belongs to the scene. It turns the quest complete, and spell_area shows the resident
    // Avuun again (49416 allows COMPLETE), so his copy goes in the same tick (the quest ender is usable at once). The credited stay
    // on the lists of Velen and the portal and see him walk out; nobody else ever sees him
    void Finish(Creature* avuun, Creature* magtoor, Creature* velen)
    {
        _state = STATE_ENDING;

        for (ObjectGuid const& guid : _viewers)
        {
            Player* viewer = ObjectAccessor::GetPlayer(*me, guid);
            if (IsRtlParticipant(viewer))
                CreditRtl(viewer);
        }

        if (avuun)
            avuun->DespawnOrUnsummon();
        if (magtoor)
            magtoor->DespawnOrUnsummon();

        if (velen)
        {
            velen->SetWalk(true);
            velen->GetMotionMaster()->MovePoint(POINT_RTL_VELEN_LEFT, RtlPortalSpot);
        }
    }

    void Abort()
    {
        if (_state == STATE_DONE)
            return;
        _state = STATE_DONE;
        _events.Reset();
        DespawnActors();
        me->DespawnOrUnsummon();
    }

    void DespawnActors()
    {
        for (ObjectGuid const& guid : { _avuunGUID, _magtoorGUID, _velenGUID })
            if (Creature* actor = ObjectAccessor::GetCreature(*me, guid))
                actor->DespawnOrUnsummon();
    }

    Creature* Actor(ObjectGuid const& guid) const
    {
        Creature* actor = ObjectAccessor::GetCreature(*me, guid);
        return actor && actor->IsAlive() && actor->IsInWorld() ? actor : nullptr;
    }

    // Each line goes to each viewer near the portal, alone: others in the house hear nothing. TalkToPlayer plays the broadcast
    // text's emote (6, 5, 396, 273) with each send; the copies of one gesture in the same tick show as one
    void Say(Creature* actor, uint8 group)
    {
        if (!actor)
            return;

        for (ObjectGuid const& guid : _viewers)
            if (Player* viewer = ObjectAccessor::GetPlayer(*me, guid))
                if (viewer->GetExactDist(me) <= RtlHearRange && actor->IsInPersonnalVisibilityList(guid))
                    TalkToPlayer(actor, group, viewer);
    }

    State _state = STATE_NONE;
    uint32 _elapsed = 0;
    float _avuunFacing = RtlAvuunSpot.GetOrientation();
    EventMap _events;
    GuidUnorderedSet _viewers;
    ObjectGuid _avuunGUID;
    ObjectGuid _magtoorGUID;
    ObjectGuid _velenGUID;
};

// The scene this player belongs to (running or ending), other than `exclude`: one that has him as a viewer, or one of his group
static npc_rtl_exodar_portal* FindRtlScene(Player* player, Creature const* exclude)
{
    std::list<Creature*> portals;
    player->GetCreatureListWithEntryInGrid(portals, NPC_RTL_EXODAR_PORTAL, RtlSearchRange);

    npc_rtl_exodar_portal* groupScene = nullptr;
    for (Creature* portal : portals)
    {
        if (portal == exclude || !portal->IsAlive() || !portal->IsAIEnabled)
            continue;
        npc_rtl_exodar_portal* scene = dynamic_cast<npc_rtl_exodar_portal*>(portal->AI());
        if (!scene || !scene->IsActive())
            continue;
        if (scene->HasViewer(player->GetGUID()))
            return scene;
        if (!groupScene && scene->IsSceneOfGroup(player->GetGroup()))
            groupScene = scene;
    }
    return groupScene;
}

// 46986 Prophet Velen, 47001 Anchorite Avuun, 47004 Magtoor - the scene's actors, summoned by the portal with its viewers. They
// never fight (passive, immune to players and NPCs from the template, no reaction to anyone) and go once their portal is gone.
struct npc_rtl_scene_actor : public ScriptedAI
{
    explicit npc_rtl_scene_actor(Creature* creature) : ScriptedAI(creature) { }

    void IsSummonedBy(Unit* /*summoner*/) override
    {
        me->SetReactState(REACT_PASSIVE);
    }

    void AttackStart(Unit* /*who*/) override { }
    void MoveInLineOfSight(Unit* /*who*/) override { }
    void EnterEvadeMode() override { }

    void MovementInform(uint32 type, uint32 id) override
    {
        if (type != POINT_MOTION_TYPE)
            return;

        if (id == POINT_RTL_VELEN_ARRIVED)
            me->SetFacingTo(RtlVelenSpot.GetOrientation());
        else if (id == POINT_RTL_VELEN_LEFT)
            me->DespawnOrUnsummon();     // back through the portal to the Exodar
    }

    void UpdateAI(uint32 diff) override
    {
        if (_checkTimer > diff)
        {
            _checkTimer -= diff;
            return;
        }
        _checkTimer = 1000;

        TempSummon* summon = me->ToTempSummon();
        Unit* portal = summon ? summon->GetSummoner() : nullptr;
        if (!portal || !portal->IsAlive() || !portal->IsInWorld() || portal->GetEntry() != NPC_RTL_EXODAR_PORTAL)
            me->DespawnOrUnsummon();
    }

private:
    uint32 _checkTimer = 1000;
};

// 87524 Extreme Unction, 87525 Rise to the Light: TARGET_UNIT_NEARBY_ENTRY, conditions name Magtoor 47004. Two scenes in the house
// put two private Magtoors on one spot and creatures ignore visibility lists, so the nearest could be the other scene's: the
// target is this scene's (cast by Velen: his portal's Magtoor; cast by a Magtoor: himself).
class spell_rtl_extreme_unction : public SpellScript
{
    PrepareSpellScript(spell_rtl_extreme_unction);

    void SelectSceneMagtoor(WorldObject*& target)
    {
        Unit* caster = GetCaster();
        if (!caster)
            return;

        if (caster->GetEntry() == NPC_RTL_MAGTOOR)
        {
            target = caster;
            return;
        }

        TempSummon* summon = caster->ToTempSummon();
        Unit* portal = summon ? summon->GetSummoner() : nullptr;
        if (!portal || !portal->ToCreature() || !portal->ToCreature()->IsAIEnabled)
            return;
        if (Creature* magtoor = ObjectAccessor::GetCreature(*caster, portal->ToCreature()->AI()->GetGUID(DATA_RTL_MAGTOOR)))
            if (magtoor->IsAlive())
                target = magtoor;
    }

    void Register() override
    {
        OnObjectTargetSelect += SpellObjectTargetSelectFn(spell_rtl_extreme_unction::SelectSceneMagtoor, EFFECT_0, TARGET_UNIT_NEARBY_ENTRY);
    }
};

// A player holding Remember the Light in progress near Avuun, alive, out of combat and on his feet, with no scene to belong to,
// gets one: after a scene that ended early (walked off, logged out, released, abandoned and retaken elsewhere, a shared accept
// far away), and on logging in there. Without it he could not see Avuun, whom the quest's spell_area hides from him while it is
// in progress. A scene of his group that runs is joined instead (or credits him at once if it has credited). Checked at most
// once a second per player, and only past a position test.
class player_rtl_scene_restart : public PlayerScript
{
public:
    player_rtl_scene_restart() : PlayerScript("player_rtl_scene_restart") { }

    void OnUpdate(Player* player, uint32 /*diff*/) override
    {
        if (player->GetMapId() != 0
            || player->GetExactDist2dSq(RtlAvuunSpot.GetPositionX(), RtlAvuunSpot.GetPositionY()) > RtlStartRange * RtlStartRange
            || std::fabs(player->GetPositionZ() - RtlAvuunSpot.GetPositionZ()) > 15.0f)
            return;

        if (!player->IsInWorld() || !player->IsAlive() || player->isInCombat() || player->GetVehicle() || player->isInFlight()
            || player->IsBeingTeleported() || player->GetSession()->PlayerLoading())
            return;

        if (player->GetQuestStatus(QUEST_REMEMBER_THE_LIGHT) != QUEST_STATUS_INCOMPLETE)
            return;

        {
            uint32 now = getMSTime();
            std::lock_guard<std::mutex> guard(_lock);
            uint32& next = _nextCheck[player->GetGUID()];
            if (next && int32(next - now) > 0)
                return;
            next = now + RtlRestartThrottleMs;
        }

        if (npc_rtl_exodar_portal* scene = FindRtlScene(player, nullptr))
        {
            scene->Join(player);
            return;
        }

        player->CastSpell(player, SPELL_RTL_MASTER_SUMMON_TRIGGER, true);
    }

    // Abandoned mid-scene: out of the scene at once (Leave)
    void OnQuestAbandon(Player* player, Quest const* quest) override
    {
        if (quest->GetQuestId() != QUEST_REMEMBER_THE_LIGHT)
            return;
        if (npc_rtl_exodar_portal* scene = FindRtlScene(player, nullptr))
            scene->Leave(player->GetGUID());
    }

    void OnLogout(Player* player) override
    {
        std::lock_guard<std::mutex> guard(_lock);
        _nextCheck.erase(player->GetGUID());
    }

private:
    std::mutex _lock;
    std::unordered_map<ObjectGuid, uint32> _nextCheck;
};

void AddSC_swamp_of_sorrows_harborage()
{
    RegisterCreatureAI(npc_neeka_bloodscar);
    RegisterCreatureAI(npc_rtl_exodar_portal);
    RegisterCreatureAI(npc_rtl_scene_actor);
    RegisterSpellScript(spell_rtl_extreme_unction);
    new player_rtl_scene_restart();
}
