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

// Badlands: the Deathwing stories (Theldurin, Lucien and Martek at the Scar of the Worldbreaker).
//
// Quest support: 27713 The Day that Deathwing Came, 27714 ... The Real Story, 27715 ... What Really Happened.
// Research: internal notes D-deathwing-stories-mop-scope-deathwing-st.md (event briefs E0-E3). The behaviour,
// texts, timings and positions are MoP's (MoP 5.4.8 zone_badlands_stories.cpp, user-tested there), translated to Legion's
// phasing, vehicle, quest and spell code. What is sourced and what is ours is said at each script.
//
// Common to the three stories:
//  - accepting the quest from its teller starts the story (the wiki: "On accept"; "the quests take place during the
//    cinematics"); "Tell me that story again, <name>." (sourced texts 46593 / 47169 / 47242, shown while the quest is in
//    progress) starts it again: after a death, an early exit, or for a quest received by sharing (which reaches no creature
//    hook in Legion);
//  - the start spell (86557 / 87737 / 86675) gives the story's phase id, the sky or the blood rain, and summons the teller's
//    vehicle at the camp (spell_target_position) with the player in its first camera seat (Sky); the vehicle moves him to the
//    second (Ground) and then to the control seat, narrating between;
//  - phasing (ruling R1 of the Badlands port): while the story runs the player carries his story's server phase bit alone
//    (PhaseMgr::SetCustomPhase: 0x10000000 Theldurin, 0x20000000 Lucien, 0x40000000 Martek), and so do his vehicle and every
//    actor summoned for the story (summons copy their summoner's mask). The story's static actors carry that bit alone too
//    (2026_11_30_49). So the story player sees only his story and the camp's props, nobody outside the story sees him or his
//    vehicle, and the open world's mobs never meet the vehicle. SetCustomPhase overrides every phase definition, is kept in
//    memory only (a relog starts without it) and is skipped for game masters: test with .gm off;
//  - the seats allow exit: the vehicle bar's Leave button is the story's Eject: getting off ends the story early with the
//    credits earned so far;
//  - every end (the story's end, Leave, the vehicle's death, the player's death, abandoning the quest, leaving the Badlands,
//    a teleport) takes the custom phase off, takes the story's auras off and, if alive, sets him down at the camp in front of
//    the teller; a logout takes the vehicle (the player's Minion) and the actors; player_badlands_stories strips the saved auras
//    and sets down a player saved in the air by Martek's flying hog at the next login.

#include "ScriptMgr.h"
#include "ScriptedCreature.h"
#include "CreatureTextMgr.h"
#include "GameObject.h"
#include "GameObjectAI.h"
#include "GossipDef.h"
#include "Map.h"
#include "MotionMaster.h"
#include "ObjectAccessor.h"
#include "ObjectMgr.h"
#include "QuestData.h"
#include "PhaseMgr.h"
#include "Player.h"
#include "QuestDef.h"
#include "SpellAuras.h"
#include "SpellInfo.h"
#include "SpellScript.h"
#include "TemporarySummon.h"
#include "Vehicle.h"
#include "WorldSession.h"
#include <algorithm>
#include <cmath>
#include <mutex>
#include <unordered_map>
#include <vector>

// ---------------------------------------------------------------------------------------------------------------------------
// The frame shared by the three stories
// ---------------------------------------------------------------------------------------------------------------------------

enum BadlandsStories
{
    QUEST_TDDC_THELDURIN                = 27713,
    QUEST_TDDC_LUCIEN                   = 27714,
    QUEST_TDDC_MARTEK                   = 27715,

    NPC_THELDURIN_THE_LOST              = 2785,
    NPC_LUCIEN_TOSSELWRENCH             = 2920,
    NPC_MARTEK_THE_EXILED               = 4618,

    NPC_THELDURIN_VEHICLE               = 46466,    // vehicle 1187
    NPC_LUCIEN_VEHICLE                  = 47080,    // vehicle 1239
    NPC_MARTEKS_HOG                     = 46501,    // vehicle 1191

    MENU_THELDURIN                      = 12131,
    MENU_LUCIEN                         = 12202,
    MENU_MARTEK                         = 12209,

    // Start spells: PHASE (misc B 293 / 295 / 310: the player's phase id, Legion applies it natively), SUMMON of the vehicle
    // (SummonProperties 161, category vehicle) at the camp, and the sky (SCREEN_EFFECT 774 / 775) or the blood rain
    SPELL_TDDC1_SUMMON_THELDURIN        = 86557,
    SPELL_TDDC2_SUMMON_LUCIEN           = 87737,
    SPELL_TDDC3_SUMMON_MARTEKS_HOG      = 86675,

    // Other auras a story puts on the player (86723 / 87790 / 87788 would be saved: stripped at every end and at login)
    SPELL_TDDC2_WEATHER                 = 86723,
    SPELL_TDDC2_SUMMON_THE_SUN          = 87790,
    SPELL_TDDC2_SUNNY_WEATHER           = 87788,

    // Seats of the three vehicles (Vehicle 1187 / 1239 / 1191 in the 7.3.5 DB2)
    SEAT_CAMERA_SKY                     = 0,        // a fixed shot from the camp, north-east and up
    SEAT_CAMERA_GROUND                  = 1,        // from the camp, looking at the teller (the vehicle)
    SEAT_CONTROL                        = 2,        // CAN_CONTROL | CAN_CAST

    ZONE_BADLANDS                       = 3,
    MAP_TDDC_EASTERN_KINGDOMS                = 0,

    // Turn-in lines (sourced: wiki, broadcast texts). Lucien's is Legion's own sniffed group 3; Theldurin's two lines are both in
    // his sniffed group 3 (one at random), so 2026_11_30_50 gives each its own group
    SAY_LUCIEN_TELLING_IT_WRONG         = 3,        // 2920: No, no, no, Theldurin.  You're telling the story wrong! (46594)
    SAY_THELDURIN_STOP_DRINKING         = 0,        // 2785: Wow, Lucien.  You need to stop drinking RIGHT NOW. (47178)
    SAY_THELDURIN_SORRY_MARTEK          = 1,        // 2785: Sorry about the interruption, Martek. ... (47255)

    EVENT_STORY_WAIT_FOR_RIDER          = 1,
    EVENT_STORY_CHECK                   = 2,
    EVENT_STORY_END                     = 3,
    EVENT_STORY_BEGIN                   = 4,
    EVENT_STORY_FIRST_SCENE_EVENT       = 10,

    ACTION_TDDC_FIST                    = 1,        // 86561 cast from Theldurin's bar
    ACTION_TDDC_GROW                    = 2,        // 87743 cast from Lucien's bar
    ACTION_TDDC_CLOUD_SEARCHED          = 3,        // 87777 cast from Lucien's bar with a cloud in reach
    ACTION_TDDC_SUN_CLICKED             = 4,        // the player clicked The Sun 206550

    DATA_TDDC_ADMIRER                   = 1         // SetGUID: the admirer the player picked
};

// The story's server phase bits (ruling R1; the actors of 2026_11_30_49 carry the same bits)
uint32 const PHASEMASK_TDDC1 = 0x10000000;
uint32 const PHASEMASK_TDDC2 = 0x20000000;
uint32 const PHASEMASK_TDDC3 = 0x40000000;

struct StoryInfo
{
    uint32 Quest;
    uint32 Teller;
    uint32 Menu;
    uint32 StartSpell;
    uint32 Vehicle;
    uint32 PhaseMask;
    Position TellerPos;             // the teller at the camp
    Position ReturnPos;             // where the story leaves the player: the vehicle's summon point (spell_target_position)
};

StoryInfo const Stories[] =
{
    { QUEST_TDDC_THELDURIN, NPC_THELDURIN_THE_LOST, MENU_THELDURIN, SPELL_TDDC1_SUMMON_THELDURIN, NPC_THELDURIN_VEHICLE, PHASEMASK_TDDC1,
        { -7128.51f, -2706.85f, 250.221f, 4.06662f }, { -7126.47f, -2713.70f, 249.459f } },
    { QUEST_TDDC_LUCIEN, NPC_LUCIEN_TOSSELWRENCH, MENU_LUCIEN, SPELL_TDDC2_SUMMON_LUCIEN, NPC_LUCIEN_VEHICLE, PHASEMASK_TDDC2,
        { -7133.60f, -2709.05f, 250.160f, 5.75959f }, { -7126.47f, -2713.70f, 249.459f } },
    { QUEST_TDDC_MARTEK, NPC_MARTEK_THE_EXILED, MENU_MARTEK, SPELL_TDDC3_SUMMON_MARTEKS_HOG, NPC_MARTEKS_HOG, PHASEMASK_TDDC3,
        { -7131.81f, -2706.22f, 250.221f, 5.39307f }, { -7130.30f, -2710.17f, 250.099f } },
};

// Everything a story may have put on the player
uint32 const StoryPlayerAuras[] =
{
    SPELL_TDDC1_SUMMON_THELDURIN, SPELL_TDDC2_SUMMON_LUCIEN, SPELL_TDDC3_SUMMON_MARTEKS_HOG,
    SPELL_TDDC2_WEATHER, SPELL_TDDC2_SUMMON_THE_SUN, SPELL_TDDC2_SUNNY_WEATHER
};

// Moved farther than this from where the vehicle let him go, by the set-down: he was teleported or summoned, and stays there
float const StoryTeleportedAway = 30.0f;
// The login set-down only looks this far from Martek's camp
float const StoryLoginReach = 800.0f;
// Martek's pillar top with Deathwing (MoP's 161582; radius and height ours), also used by the login set-down
Position const MartekPillarTop = { -6647.12f, -3108.92f, 340.91f };

static StoryInfo const* GetStoryByQuest(uint32 questId)
{
    for (StoryInfo const& story : Stories)
        if (story.Quest == questId)
            return &story;
    return nullptr;
}

static StoryInfo const* GetStoryByMenu(uint32 menuId)
{
    for (StoryInfo const& story : Stories)
        if (story.Menu == menuId)
            return &story;
    return nullptr;
}

static bool IsStoryVehicle(uint32 entry)
{
    for (StoryInfo const& story : Stories)
        if (story.Vehicle == entry)
            return true;
    return false;
}

static void StripStoryAuras(Player* player)
{
    for (uint32 spell : StoryPlayerAuras)
        player->RemoveAurasDueToSpell(spell);
}

static bool IsPlayerGone(Player* player)
{
    return !player->IsInWorld() || player->GetSession()->PlayerLogout();
}

// A story vehicle of this player's still in the world (the one he rides, or one that has not seated him yet)
static Creature* FindStoryVehicleOf(Player* player)
{
    if (Unit* base = player->GetVehicleBase())
        if (base->IsCreature() && IsStoryVehicle(base->GetEntry()))
            return base->ToCreature();

    std::list<Creature*> vehicles;
    for (StoryInfo const& story : Stories)
        player->GetCreatureListWithEntryInGridAppend(vehicles, story.Vehicle, 50.0f);
    for (Creature* vehicle : vehicles)
        if (vehicle->IsAlive() && vehicle->IsInWorld() && vehicle->isSummon()
            && vehicle->ToTempSummon()->GetSummonerGUID() == player->GetGUID())
            return vehicle;
    return nullptr;
}

// The player's own summon of an entry near him (the story's actors share his phase bit, so the search finds them)
static Creature* FindOwnSummon(Player* player, uint32 entry, float range = 60.0f)
{
    std::list<Creature*> creatures;
    player->GetCreatureListWithEntryInGrid(creatures, entry, range);
    for (Creature* creature : creatures)
        if (creature->IsAlive() && creature->IsInWorld() && creature->isSummon()
            && creature->ToTempSummon()->GetSummonerGUID() == player->GetGUID())
            return creature;
    return nullptr;
}

// Gives the player their gravity back after a set-down that held them in the air: the enable is sent even when the server's
// flag is already gone (the player's own movement packets replace the server's flags), 100 ms and 1.5 s later (as the
// Hillsbrad set-down, zone_hillsbrad_scene.cpp RestoreGravity / ScheduleGravityRestore)
static void ScheduleStoryGravityRestore(Player* player)
{
    for (uint32 delay : { 100, 1500 })
        player->AddDelayedEvent(delay, [player]()
        {
            if (!player->IsInWorld() || player->GetVehicle() || player->isInFlight() || player->HasAuraType(SPELL_AURA_FLY)
                || player->HasAuraType(SPELL_AURA_MOD_INCREASE_MOUNTED_FLIGHT_SPEED))
                return;

            if (!player->IsLevitating())
                player->AddUnitMovementFlag(MOVEMENTFLAG_DISABLE_GRAVITY);
            player->SetDisableGravity(false);
        });
}

// Players inside a story: from the first seat until the end's set-down has run. A player still listed at his next login logged out
// inside the story (or in the 300 ms before its set-down) and was saved where the vehicle stood (in Theldurin's trench among the
// open world's Rock Elementals, anywhere Lucien walked, in the air on Martek's hog): player_badlands_stories sets him down at the
// campfire. Written on map threads (the vehicle's AI, the player's delayed events); a server stop or crash forgets it. Ours.
static std::mutex StoryRidersLock;
static std::unordered_map<ObjectGuid, uint32> StoryRiders;    // player -> the story's quest

static void RememberStoryRider(Player* player, uint32 questId)
{
    std::lock_guard<std::mutex> guard(StoryRidersLock);
    StoryRiders[player->GetGUID()] = questId;
}

// The story's quest he was in, or 0; forgotten either way
static uint32 ForgetStoryRider(ObjectGuid const& guid)
{
    std::lock_guard<std::mutex> guard(StoryRidersLock);
    auto itr = StoryRiders.find(guid);
    if (itr == StoryRiders.end())
        return 0;
    uint32 const questId = itr->second;
    StoryRiders.erase(itr);
    return questId;
}

static void SetDownAtCampNow(Player* player, StoryInfo const* story)
{
    Position const& dest = story->ReturnPos;
    float const facing = dest.GetAngle(story->TellerPos.GetPositionX(), story->TellerPos.GetPositionY());
    player->SetFallInformation(0, dest.GetPositionZ());
    player->NearTeleportTo(dest.GetPositionX(), dest.GetPositionY(), dest.GetPositionZ(), facing);
}

// The player is off the vehicle (he left it, or the story let him out). 300 ms later the story's auras go and, alive, he is set
// down at the camp in front of the teller. The client plays the exit's jump only if no teleport comes in the same tick, so the
// teleport waits; until then a living player hovers where the vehicle let him go (no root: a root sends a stop spline that cuts
// the exit off) - Martek's hog may be in the air. A player who is being teleported elsewhere (a far teleport takes him off the
// vehicle first) or is no longer on this map is only stripped. A player who left by himself (the Leave button, called from
// Vehicle::RemovePassenger while his exit is under way and the vehicle is still what he moves) is not held: as on MoP he falls
// or jumps off, and is set down 300 ms later.
static void SetDownAtCamp(Player* player, StoryInfo const* story, bool mayHover)
{
    bool const hover = mayHover && player->IsAlive() && !player->IsBeingTeleported() && player->GetMapId() == MAP_TDDC_EASTERN_KINGDOMS;
    if (hover)
    {
        if (player->IsLevitating())
            player->RemoveUnitMovementFlag(MOVEMENTFLAG_DISABLE_GRAVITY);
        player->SetDisableGravity(true);
    }

    Position const leftAt = player->GetPosition();

    player->AddDelayedEvent(300, [player, story, hover, leftAt]()
    {
        if (!player->IsInWorld())
            return;

        ForgetStoryRider(player->GetGUID());
        StripStoryAuras(player);

        if (player->IsAlive() && !player->GetVehicle() && !player->IsBeingTeleported() && player->GetMapId() == MAP_TDDC_EASTERN_KINGDOMS
            && player->GetExactDist(&leftAt) <= StoryTeleportedAway)
            SetDownAtCampNow(player, story);

        if (hover)
            ScheduleStoryGravityRestore(player);
    });
}

// Sends a flying actor along a smooth path and lets it go once out of sight. The Fly animation tier makes the client pick
// FlyRun / FlyStand (the Ground tier would walk him through the air); his creature_template_movement Flight row (2026_11_30_49)
// keeps Creature::UpdateMovementFlags from taking the flight off again (MoP befd8a23).
static void FlyAway(Creature* actor, std::vector<Position> const& points, uint32 despawnMs = 30 * IN_MILLISECONDS)
{
    actor->SetFlightMovement(CreatureFlightMovementType::DisableGravity);
    actor->SetCanFly(true);
    actor->SetDisableGravity(true);
    actor->SetAnimTier(AnimTier::Fly);
    actor->SetSpeed(MOVE_FLIGHT, 3.0f);
    actor->SetSpeed(MOVE_RUN, 3.0f);

    std::vector<G3D::Vector3> path;
    path.emplace_back(actor->GetPositionX(), actor->GetPositionY(), actor->GetPositionZ());
    for (Position const& point : points)
        path.emplace_back(point.GetPositionX(), point.GetPositionY(), point.GetPositionZ());

    actor->GetMotionMaster()->Clear();
    actor->GetMotionMaster()->MoveSmoothFlyPath(1, path.data(), path.size());
    actor->DespawnOrUnsummon(despawnMs);
}

/*######
## The story vehicles (common part)
## Theldurin 46466, Lucien 47080, Martek's Hog 46501: summoned by the start spell at the camp; the summon effect casts the ride
## spell (SpellEffects.cpp, SUMMON_CATEGORY_VEHICLE) and Vehicle::AddPassenger seats the player on the player's next update
## (VehicleJoinEvent), so the story waits for PassengerBoarded. Seat 2 has CAN_CONTROL: VehicleJoinEvent::Execute charms the
## vehicle (Unit::SetCharmedBy -> AI()->OnCharmed(true)), and CreatureAI::OnCharmed would switch the AI off for PossessedAI:
## OnCharmed is overridden empty, so the story runs on while the player drives. The vehicle is the player's Minion (Map::
## SummonCreature, SummonProperties 161): it goes when he gets off (Unit::_ExitVehicle) and with his logout.
######*/

class npc_badlands_story_vehicle : public ScriptedAI
{
public:
    npc_badlands_story_vehicle(Creature* creature, uint32 questId) : ScriptedAI(creature), _story(GetStoryByQuest(questId)) { }

    void IsSummonedBy(Unit* summoner) override
    {
        Player* player = summoner->ToPlayer();
        if (!_story || !player)
        {
            me->DespawnOrUnsummon();
            return;
        }

        _playerGUID = player->GetGUID();

        // "Theldurin's health depends on the player's level (1999 hp at 47, 6141 at 85)" (comment 2012-03-02): the player's level
        // with the template's own health modifier. Creature::SelectLevel takes the level from the template it is given, so it is
        // given a copy with the player's level (MoP's way; the templates' default is 47, MoP 78e0f76c)
        CreatureTemplate scaled = *me->GetCreatureTemplate();
        scaled.minlevel = player->getLevel();
        scaled.maxlevel = player->getLevel();
        me->SelectLevel(&scaled);

        me->SetReactState(REACT_PASSIVE);

        _events.ScheduleEvent(EVENT_STORY_WAIT_FOR_RIDER, 3s);
        OnSummoned(player);
    }

    // The control seat charms the vehicle: keep this AI (see above)
    void OnCharmed(bool /*apply*/) override { }

    void PassengerBoarded(Unit* passenger, int8 /*seatId*/, bool apply) override
    {
        if (passenger->GetGUID() != _playerGUID)
            return;

        if (apply)
        {
            // The second half of ChangeRiderSeat: seated again
            if (_changingSeat)
            {
                _changingSeat = false;
                passenger->RemoveAurasDueToSpell(VEHICLE_SPELL_PARACHUTE);
                return;
            }

            if (!_started && !_done)
            {
                _started = true;
                // Into the story's bit as soon as he is seated (the join event, on the map thread), so that bystanders at the camp
                // see the vehicle for at most the tick between the summon and the seat
                if (Player* player = passenger->ToPlayer())
                    EnterStoryPhase(player);
                _events.ScheduleEvent(EVENT_STORY_BEGIN, 500ms);
            }
            return;
        }

        if (_changingSeat)
            return;

        // Leave button (the story's Eject), the player's death, a teleport, a logout. Called from Vehicle::RemovePassenger while
        // the rider's vehicle is still set: End must not exit him again
        End(true);
    }

    void JustDied(Unit* /*killer*/) override
    {
        End();
    }

    void AttackStart(Unit* /*who*/) override { }
    void MoveInLineOfSight(Unit* /*who*/) override { }
    void EnterEvadeMode() override { }

    void UpdateAI(uint32 diff) override
    {
        if (_done)
            return;

        Player* player = ObjectAccessor::GetPlayer(*me, _playerGUID);
        if (!player || IsPlayerGone(player))
        {
            // Logged out or gone from the map without the exit reaching this AI: the actors go, and the vehicle
            _done = true;
            _events.Reset();
            DespawnActors();
            me->DespawnOrUnsummon();
            return;
        }

        if (_changingSeat)
        {
            if (_seatChangeTimer <= diff)
            {
                // The new seat never took the rider (the join event was cancelled): judge by where the rider is now
                _changingSeat = false;
            }
            else
                _seatChangeTimer -= diff;
        }

        _events.Update(diff);
        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_STORY_WAIT_FOR_RIDER:
                    if (!_started)
                    {
                        // The start spell seats the player on his next update; should that not have held, the story is called off
                        TC_LOG_ERROR("scripts", "npc_badlands_story_vehicle: %s was not seated in story vehicle %u; the story is called off",
                            player->GetName(), me->GetEntry());
                        End();
                        return;
                    }
                    break;
                case EVENT_STORY_BEGIN:
                    _events.ScheduleEvent(EVENT_STORY_CHECK, 500ms);
                    StartScene(player);
                    break;
                case EVENT_STORY_CHECK:
                    if (!CheckStory(player))
                        return;
                    _events.ScheduleEvent(EVENT_STORY_CHECK, 500ms);
                    break;
                case EVENT_STORY_END:
                    End();
                    return;
                default:
                    SceneEvent(eventId, player);
                    break;
            }

            if (_done)
                return;
        }
    }

protected:
    virtual void OnSummoned(Player* /*player*/) { }
    virtual void StartScene(Player* player) = 0;
    virtual void SceneEvent(uint32 /*eventId*/, Player* /*player*/) { }
    virtual void OnCheck(Player* /*player*/) { }
    // At every end of the story, for a player still in the world: what the story left that is not a tracked actor
    virtual void OnEnd(Player* /*player*/) { }
    // The creature that narrates (the vehicle itself; Martek the Awesome on the hog)
    virtual Creature* Narrator() { return me; }
    // Its text group of "Hmm... I didn't go this direction.  I think I'm telling the story wrong." (46595)
    virtual uint8 WrongWayGroup() const = 0;

    Player* GetPlayer() const { return ObjectAccessor::GetPlayer(*me, _playerGUID); }

    // The narration is RAID_BOSS_WHISPER to the player; the yells and says reach the players in range who share the story's
    // bit (two players telling the same story at the same moment hear each other's: accepted)
    void Narrate(uint8 group, Player* player)
    {
        if (Creature* narrator = Narrator())
            sCreatureTextMgr->SendChat(narrator, group, player->GetGUID());
    }

    void Say(uint8 group, Player* player)
    {
        sCreatureTextMgr->SendChat(me, group, player->GetGUID());
    }

    // Moves the player to another seat, whose camera the client then uses. Unit::ChangeSeat takes the passenger off
    // (PassengerBoarded with apply false) and seats him again on his next update (VehicleJoinEvent): that is no exit
    void ChangeRiderSeat(Player* player, int8 seatId)
    {
        if (player->GetVehicleBase() != me)
            return;

        _changingSeat = true;
        _seatChangeTimer = 3000;
        player->ChangeSeat(seatId);

        // Unit::ChangeSeat returned without taking the rider off (same seat, no such seat, seat taken): nothing to wait for
        if (player->GetVehicle())
            _changingSeat = false;

        // Vehicle::RemovePassenger casts Parachute on a rider with MOVEMENTFLAG_FLYING; nobody got out
        player->RemoveAurasDueToSpell(VEHICLE_SPELL_PARACHUTE);
    }

    bool IsControlling(Player* player) const
    {
        return player->GetVehicleBase() == me && player->GetTransSeat() == SEAT_CONTROL;
    }

    // The objective's counter, read from the quest's own objectives (MoP 1eab2204). Player::GetQuestObjectiveData(questId, x)
    // matches x against the objective's ObjectID, so the (Quest const*, storageIndex) overload is used
    uint32 CreditCount(Player* player, uint32 entry) const
    {
        if (Quest const* quest = sQuestDataStore->GetQuestTemplate(_story->Quest))
            for (QuestObjective const& objective : quest->GetObjectives())
                if (objective.Type == QUEST_OBJECTIVE_MONSTER && objective.ObjectID == int32(entry))
                    return uint32(std::max<int32>(0, player->GetQuestObjectiveData(quest, objective.StorageIndex)));
        return 0;
    }

    void Credit(Player* player, uint32 entry)
    {
        if (player->GetQuestStatus(_story->Quest) == QUEST_STATUS_INCOMPLETE)
            player->KilledMonsterCredit(entry);
    }

    void Track(Creature* actor)
    {
        if (actor)
            _actorGUIDs.push_back(actor->GetGUID());
    }

    Creature* GetActor(ObjectGuid const& guid) const
    {
        return guid.IsEmpty() ? nullptr : ObjectAccessor::GetCreature(*me, guid);
    }

    void DespawnActors()
    {
        for (ObjectGuid const& guid : _actorGUIDs)
            if (Creature* actor = ObjectAccessor::GetCreature(*me, guid))
                actor->DespawnOrUnsummon(100);
        _actorGUIDs.clear();
    }

    // Ends the story once, whatever ended it. Credits already earned stay. riderLeft: called from the rider's exit
    void End(bool riderLeft = false)
    {
        if (_done)
            return;

        _done = true;
        _events.Reset();
        DespawnActors();

        Player* player = GetPlayer();
        if (player && !IsPlayerGone(player))
        {
            OnEnd(player);

            if (!riderLeft && player->GetVehicleBase() == me)
                player->ExitVehicle();

            LeaveStoryPhase(player);
            SetDownAtCamp(player, _story, !riderLeft);
        }
        else if (player)
            LeaveStoryPhase(player);

        // The vehicle is still one of his controlled units until it despawns, so his mask change took it out of the story's bit:
        // back into it, so that bystanders do not see it (giant Lucien included) for the time left
        me->SetPhaseMask(_story->PhaseMask, true);

        me->DespawnOrUnsummon(500);
    }

    void EndIn(Milliseconds delay)
    {
        _events.ScheduleEvent(EVENT_STORY_END, delay);
    }

    StoryInfo const* _story;
    ObjectGuid _playerGUID;
    EventMap _events;

private:
    // The player, his vehicle (and his pet, his summon slots: Unit::SetPhaseMask passes the mask on) take the story's bit alone.
    // The vehicle is set first and both are sent in the same call, so that the rider never stops seeing his own vehicle.
    // PhaseMgr::Update applies the custom mask at once (otherwise on the player's next update), so the actors the scene
    // summons later take the bit from their summoner. Called from PassengerBoarded at the first seat. A game master keeps PHASEMASK_ANYWHERE (PhaseData::GetCurrentPhasemask)
    void EnterStoryPhase(Player* player)
    {
        _phased = true;
        RememberStoryRider(player, _story->Quest);
        me->SetPhaseMask(_story->PhaseMask, false);
        player->GetPhaseMgr().SetCustomPhase(_story->PhaseMask);
        player->GetPhaseMgr().Update();
        me->UpdateObjectVisibility();
    }

    // Back to what his phase definitions give him. Applied at once unless he is being teleported away or logging out (then on
    // his next update: the custom mask is memory only and a logout drops it anyway)
    void LeaveStoryPhase(Player* player)
    {
        if (!_phased)
            return;

        _phased = false;
        player->GetPhaseMgr().SetCustomPhase(0);
        if (!IsPlayerGone(player) && !player->IsBeingTeleportedFar())
            player->GetPhaseMgr().Update();
    }

    // Every half second while the story runs: off the vehicle, dead, quest abandoned, out of the Badlands
    bool CheckStory(Player* player)
    {
        if (_changingSeat)
            return true;

        if (!player->IsAlive() || player->GetVehicleBase() != me || player->GetQuestStatus(_story->Quest) == QUEST_STATUS_NONE)
        {
            End();
            return false;
        }

        // "Hmm... I didn't go this direction.  I think I'm telling the story wrong." then out (comments on 27714; retail let the
        // player fall from the sky in Searing Gorge half a minute later: here he is set down at the camp at once)
        if (player->GetMapId() != MAP_TDDC_EASTERN_KINGDOMS || me->GetZoneId() != ZONE_BADLANDS)
        {
            Narrate(WrongWayGroup(), player);
            End();
            return false;
        }

        OnCheck(player);
        return !_done;
    }

    std::vector<ObjectGuid> _actorGUIDs;
    uint32 _seatChangeTimer = 0;
    bool _started = false;
    bool _done = false;
    bool _changingSeat = false;
    bool _phased = false;
};

// Starts a story for a player holding its quest in progress: the start spell summons the teller's vehicle, which seats him on
// his next update. Ride spells refuse a mounted or shapeshifted player (Spell::CheckCast): he is dismounted and unshifted first
static void StartStory(Player* player, StoryInfo const& story)
{
    if (!player->IsAlive() || player->GetVehicle() || player->isInFlight() || player->IsBeingTeleported()
        || player->GetQuestStatus(story.Quest) != QUEST_STATUS_INCOMPLETE)
        return;

    if (FindStoryVehicleOf(player))
        return;

    if (player->IsMounted())
    {
        player->Dismount();
        player->RemoveAurasByType(SPELL_AURA_MOUNTED);
    }
    if (player->GetShapeshiftForm() != FORM_NONE)
        player->RemoveAurasByType(SPELL_AURA_MOD_SHAPESHIFT);

    StripStoryAuras(player);
    player->CastSpell(player, story.StartSpell, true);
}

/*######
## 2785 Theldurin the Lost, 2920 Lucien Tosselwrench, 4618 Martek the Exiled (the tellers at the campfire)
## Accepting a story from its teller starts it; "Tell me that story again, <name>." (gossip 12131 / 12202 / 12209 option 0,
## shown while the quest is in progress: 2026_11_30_50) starts it again. At each turn-in the next teller speaks up (sourced
## lines and order: the wiki). Legion's AI hooks: sQuestAccept (AddQuestAndCheckCompletion), sGossipSelect (before the menu
## check: the option is checked on the open menu here), sQuestReward (HandleQuestGiverChooseReward).
######*/

struct npc_badlands_storyteller : public ScriptedAI
{
    npc_badlands_storyteller(Creature* creature) : ScriptedAI(creature) { }

    void sQuestAccept(Player* player, Quest const* quest) override
    {
        StoryInfo const* story = GetStoryByQuest(quest->GetQuestId());
        if (story && story->Teller == me->GetEntry())
            StartStory(player, *story);
    }

    void sGossipSelect(Player* player, uint32 menuId, uint32 gossipListId) override
    {
        StoryInfo const* story = GetStoryByMenu(menuId);
        if (!story || story->Teller != me->GetEntry())
            return;

        GossipMenu const& menu = player->PlayerTalkClass->GetGossipMenu();
        if (menu.GetMenuId() != menuId || !menu.GetItem(gossipListId))
            return;

        player->PlayerTalkClass->SendCloseGossip();
        StartStory(player, *story);
    }

    void sQuestReward(Player* player, Quest const* quest, uint32 /*opt*/) override
    {
        switch (quest->GetQuestId())
        {
            case QUEST_TDDC_THELDURIN:
                if (Creature* lucien = me->FindNearestCreature(NPC_LUCIEN_TOSSELWRENCH, 30.0f, true))
                    sCreatureTextMgr->SendChat(lucien, SAY_LUCIEN_TELLING_IT_WRONG, player->GetGUID());
                break;
            case QUEST_TDDC_LUCIEN:
                if (Creature* theldurin = me->FindNearestCreature(NPC_THELDURIN_THE_LOST, 30.0f, true))
                    sCreatureTextMgr->SendChat(theldurin, SAY_THELDURIN_STOP_DRINKING, player->GetGUID());
                break;
            case QUEST_TDDC_MARTEK:
                if (Creature* theldurin = me->FindNearestCreature(NPC_THELDURIN_THE_LOST, 30.0f, true))
                    sCreatureTextMgr->SendChat(theldurin, SAY_THELDURIN_SORRY_MARTEK, player->GetGUID());
                break;
            default:
                break;
        }
    }
};

/*######
## 46484 / 46502 the flying Deathwings, 46497 Martek the Awesome, 47103 Cowardly Deathwing, 47157 Theldurin and 47163 the giant
## Lucien (Martek's interrupters): actors of a story. The story moves and voices them; they never fight (faction 14 and 103 would
## otherwise make AggressorAI of the dragons). They leave with their story (the vehicle tracks them).
######*/

struct npc_badlands_tddc_actor : public ScriptedAI
{
    npc_badlands_tddc_actor(Creature* creature) : ScriptedAI(creature) { }

    void IsSummonedBy(Unit* /*summoner*/) override
    {
        me->SetReactState(REACT_PASSIVE);
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);
    }

    void AttackStart(Unit* /*who*/) override { }
    void MoveInLineOfSight(Unit* /*who*/) override { }
    void EnterEvadeMode() override { }
    void UpdateAI(uint32 /*diff*/) override { }
};

// ==== SECTION THELDURIN ====
/*######
## The Day that Deathwing Came (27713), Theldurin's story (TDDC 1)
######*/

enum TheldurinStory
{
    NPC_DANG_BLASTED_ROCK_ELEMENTAL     = 46467,
    NPC_TDDC_DEATHWING                  = 46471,    // in human form: at the end of the trench (TDDC 1), on the pillar (TDDC 3)
    NPC_TDDC1_FLYING_DEATHWING          = 46484,
    GO_GOL_DURNED_ROCK_HEAP             = 206108,   // 77 rock walls down the trench (TDDC 1), doors

    SPELL_TDDC1_THELDURIN_TRANSFORM     = 86621,
    SPELL_TDDC1_SUMMON_DEATHWING        = 86628,    // the flying Deathwing, 71 yd above the camp (spell_target_position)
    SPELL_TDDC1_KNOCKBACK_ELEMENTAL     = 86563,    // 7.3.5: 450 % of the target's max health, the cone too, knock back

    // 46466 text groups (broadcast texts, order from the wiki's transcript). Group 4 is Legion's own sniffed punch lines
    TALK_TDDC1_BRIGHT_SHINY_DAY         = 0,        // 46563
    TALK_TDDC1_DEATHWING_APPEARED       = 1,        // 46564
    TALK_TDDC1_I_SAID_TO_MYSELF         = 2,        // 46565
    TALK_TDDC1_YELL_PUNCH_THAT_DRAGON   = 3,        // 46566 (yell)
    TALK_TDDC1_PUNCH                    = 4,        // 46575-46582 and 51086, random, about one punch in three
    TALK_TDDC1_I_SAID                   = 5,        // 46568
    TALK_TDDC1_YELL_ROCK_ELEMENTALS     = 6,        // 46569 (yell)
    TALK_TDDC1_YELL_PUNCH_YOU_TOO       = 7,        // 46570 (yell)
    TALK_TDDC1_WRONG_WAY                = 9,        // 46595
    TALK_TDDC1_ANGRY_ELEMENTALS         = 10,       // 46567

    EVENT_TDDC1_LINE_SHINY_DAY          = EVENT_STORY_FIRST_SCENE_EVENT,
    EVENT_TDDC1_DEATHWING_FLIES,
    EVENT_TDDC1_LINE_APPEARED,
    EVENT_TDDC1_GROUND_CAMERA,
    EVENT_TDDC1_YELL_PUNCH_DRAGON,
    EVENT_TDDC1_LINE_ELEMENTALS,
    EVENT_TDDC1_LINE_I_SAID,
    EVENT_TDDC1_YELL_ROCK_ELEMENTALS,
    EVENT_TDDC1_YELL_PUNCH_YOU_TOO,
    EVENT_TDDC1_CONTROL,
    EVENT_TDDC1_PUNCH
};

// Theldurin's Fist reaches 10 yd (86563's cone and 86564's object search)
float const TheldurinPunchRange = 10.0f;

// The flying Deathwing's flight (MoP's: "Deathwing flies into frame and down the scar to the north-east", the wiki): from his
// summon point 71 yd above the camp he crosses the Sky camera's frame down the line of the trench and leaves it towards its end
std::vector<Position> const TheldurinDeathwingFlight =
{
    { -7085.0f, -2752.0f, 300.0f },
    { -7020.0f, -2830.0f, 285.0f },
    { -6930.0f, -2930.0f, 275.0f },
    { -6820.0f, -3060.0f, 270.0f }
};

// 46466 - Theldurin the Lost (the player's Theldurin)
// What the player sees (wiki transcript, broadcast texts 46563-46570, DB2; timings MoP's): Theldurin's shape at the camp (86621),
// a bright sunny sky; the Sky camera: "I remember it well.  It was a bright, shiny day...", Deathwing flies over and down the
// Scar, "...Deathwing appeared!"; the Ground camera on Theldurin: the narration and his three yells; then the player drives
// Theldurin with one button, Theldurin's Fist (86561): a leap and a punch that knocks elementals back (one punch kills: 7.3.5's
// 86563 deals 450 % of the target's maximum health) and breaks the rock walls. Kills of the Dang-Blasted Rock Elementals credit
// the player (the vehicle is his charm). Punching Deathwing, who stands in his ring of flames at the end of the trench, is the
// last objective: the story ends right there (wiki) and the player is back at the camp.
struct npc_badlands_theldurin_story : public npc_badlands_story_vehicle
{
    npc_badlands_theldurin_story(Creature* creature) : npc_badlands_story_vehicle(creature, QUEST_TDDC_THELDURIN) { }

    void DoAction(int32 const action) override
    {
        // The leap lands 0.2 s after the cast (5 yd at the jump's speed); the punch comes then. Where the Fist was pressed is kept:
        // the spell's jump has only been launched, the vehicle still stands at the take-off
        if (action == ACTION_TDDC_FIST && !_punched && !_punchPending)
        {
            _punchPending = true;
            _fistFrom = me->GetPosition();
            _events.ScheduleEvent(EVENT_TDDC1_PUNCH, 300ms);
        }
    }

protected:
    uint8 WrongWayGroup() const override { return TALK_TDDC1_WRONG_WAY; }

    void StartScene(Player* /*player*/) override
    {
        me->CastSpell(me, SPELL_TDDC1_THELDURIN_TRANSFORM, true);

        _events.ScheduleEvent(EVENT_TDDC1_LINE_SHINY_DAY, 1s);
        _events.ScheduleEvent(EVENT_TDDC1_DEATHWING_FLIES, 2s);
        _events.ScheduleEvent(EVENT_TDDC1_LINE_APPEARED, 5s);
        _events.ScheduleEvent(EVENT_TDDC1_GROUND_CAMERA, 9s);
        _events.ScheduleEvent(EVENT_TDDC1_YELL_PUNCH_DRAGON, 13s);
        _events.ScheduleEvent(EVENT_TDDC1_LINE_ELEMENTALS, 16s);
        _events.ScheduleEvent(EVENT_TDDC1_LINE_I_SAID, 20s);
        _events.ScheduleEvent(EVENT_TDDC1_YELL_ROCK_ELEMENTALS, 24s);
        _events.ScheduleEvent(EVENT_TDDC1_YELL_PUNCH_YOU_TOO, 26s);
        _events.ScheduleEvent(EVENT_TDDC1_CONTROL, 28s);
    }

    void SceneEvent(uint32 eventId, Player* player) override
    {
        switch (eventId)
        {
            case EVENT_TDDC1_LINE_SHINY_DAY:
                Narrate(TALK_TDDC1_BRIGHT_SHINY_DAY, player);
                break;
            case EVENT_TDDC1_DEATHWING_FLIES:
                player->CastSpell(player, SPELL_TDDC1_SUMMON_DEATHWING, true);
                if (Creature* deathwing = FindOwnSummon(player, NPC_TDDC1_FLYING_DEATHWING, 120.0f))
                {
                    Track(deathwing);
                    FlyAway(deathwing, TheldurinDeathwingFlight);
                }
                break;
            case EVENT_TDDC1_LINE_APPEARED:
                Narrate(TALK_TDDC1_DEATHWING_APPEARED, player);
                break;
            case EVENT_TDDC1_GROUND_CAMERA:
                ChangeRiderSeat(player, SEAT_CAMERA_GROUND);
                Narrate(TALK_TDDC1_I_SAID_TO_MYSELF, player);
                break;
            case EVENT_TDDC1_YELL_PUNCH_DRAGON:
                Say(TALK_TDDC1_YELL_PUNCH_THAT_DRAGON, player);
                break;
            case EVENT_TDDC1_LINE_ELEMENTALS:
                Narrate(TALK_TDDC1_ANGRY_ELEMENTALS, player);
                break;
            case EVENT_TDDC1_LINE_I_SAID:
                Narrate(TALK_TDDC1_I_SAID, player);
                break;
            case EVENT_TDDC1_YELL_ROCK_ELEMENTALS:
                Say(TALK_TDDC1_YELL_ROCK_ELEMENTALS, player);
                break;
            case EVENT_TDDC1_YELL_PUNCH_YOU_TOO:
                Say(TALK_TDDC1_YELL_PUNCH_YOU_TOO, player);
                break;
            case EVENT_TDDC1_CONTROL:
                ChangeRiderSeat(player, SEAT_CONTROL);
                break;
            case EVENT_TDDC1_PUNCH:
                Punch(player);
                break;
            default:
                break;
        }
    }

private:
    // Theldurin's Fist after the leap (86561's two triggered spells are done here, at the landing point: as triggers they would
    // run at the take-off, 86563 with the vehicle itself as its enemy target): 86563 on the nearest elemental within 10 yd in
    // front, which knocks back; every closed rock wall within 10 yd in front opens (86564: ACTIVATE_OBJECT, "open"; the walls
    // close again by their template's autoClose, 60 s). Deathwing within 10 yd in front of the landing point gives the last credit
    // (he takes no damage, npc_badlands_tddc_deathwing) and ends the story 3 s later. In reach is what is within 10 yd in front of
    // the landing point or in front of the take-off: the leap carries Theldurin 5 yd on, past an elemental that stood at his fists
    // when the button was pressed (MoP 82e68621). Only a creature the punch can land on is chosen (one that is evading, or behind a
    // closed wall, would take the punch and nothing would happen)
    void Punch(Player* player)
    {
        _punchPending = false;
        if (_punched || !IsControlling(player))
            return;

        Unit* target = nullptr;
        float best = 0.0f;
        Creature* deathwing = nullptr;

        std::list<Creature*> creatures;
        me->GetCreatureListWithEntryInGrid(creatures, NPC_DANG_BLASTED_ROCK_ELEMENTAL, TheldurinPunchRange + 15.0f);
        me->GetCreatureListWithEntryInGridAppend(creatures, NPC_TDDC_DEATHWING, TheldurinPunchRange + 25.0f);
        for (Creature* creature : creatures)
        {
            if (!creature->IsAlive() || !me->InSamePhase(creature))
                continue;

            float const size = me->GetObjectSize() + creature->GetObjectSize();
            bool const fromLanding = me->isInFront(creature, float(M_PI)) && me->GetDistance(creature) <= TheldurinPunchRange;
            bool const fromTakeOff = _fistFrom.HasInArc(float(M_PI), creature) && _fistFrom.GetExactDist(creature) - size <= TheldurinPunchRange;
            if (!fromLanding && !fromTakeOff)
                continue;

            if (creature->GetEntry() == NPC_TDDC_DEATHWING)
            {
                // Deathwing's credit keeps its own rule: within 10 yd in front of the landing point. He is never the punch's target
                if (fromLanding)
                    deathwing = creature;
                continue;
            }

            // The spell's own range check is made from where the vehicle is now: a creature at the side of the take-off at full
            // reach can be beyond it from the landing point
            if (creature->IsInEvadeMode() || !me->IsValidAttackTarget(creature) || !me->IsWithinCombatRange(creature, TheldurinPunchRange)
                || !me->IsWithinLOSInMap(creature))
                continue;

            float const dist = me->GetExactDist(creature) - size;
            if (!target || dist < best)
            {
                best = dist;
                target = creature;
            }
        }

        if (deathwing)
            _punched = true;

        if (target)
            me->CastSpell(target, SPELL_TDDC1_KNOCKBACK_ELEMENTAL, true);

        std::list<GameObject*> walls;
        me->GetGameObjectListWithEntryInGrid(walls, GO_GOL_DURNED_ROCK_HEAP, TheldurinPunchRange + 10.0f);
        for (GameObject* wall : walls)
            if (wall->GetGoState() == GO_STATE_READY && me->InSamePhase(wall) && me->GetDistance(wall) <= TheldurinPunchRange
                && (me->isInFront(wall, float(M_PI)) || me->GetExactDist2d(wall) < 4.0f))
                wall->UseDoorOrButton(0, false, me);

        if (urand(0, 2) == 0)
            Say(TALK_TDDC1_PUNCH, player);

        if (deathwing)
        {
            deathwing->HandleEmoteCommand(EMOTE_ONESHOT_WOUND);
            Credit(player, NPC_TDDC_DEATHWING);
            EndIn(3s);
        }
    }

    bool _punched = false;
    bool _punchPending = false;
    Position _fistFrom;
};

// 86561 - Theldurin's Fist (46466's only button: "Plant an angry fist in any obstacle that gets in your way.")
// The leap (JUMP_DEST 5 yd in front) stays the spell's; its two triggers are left to the vehicle, which punches at the landing
// point (npc_badlands_theldurin_story::Punch)
class spell_badlands_theldurins_fist : public SpellScript
{
    PrepareSpellScript(spell_badlands_theldurins_fist);

    void PreventTrigger(SpellEffIndex effIndex)
    {
        PreventHitDefaultEffect(effIndex);
    }

    void HandleAfterCast()
    {
        if (Creature* vehicle = GetCaster()->ToCreature())
            if (vehicle->GetEntry() == NPC_THELDURIN_VEHICLE && vehicle->IsAIEnabled)
                vehicle->AI()->DoAction(ACTION_TDDC_FIST);
    }

    void Register() override
    {
        OnEffectLaunch += SpellEffectFn(spell_badlands_theldurins_fist::PreventTrigger, EFFECT_1, SPELL_EFFECT_TRIGGER_SPELL);
        OnEffectLaunch += SpellEffectFn(spell_badlands_theldurins_fist::PreventTrigger, EFFECT_2, SPELL_EFFECT_TRIGGER_SPELL);
        OnEffectLaunchTarget += SpellEffectFn(spell_badlands_theldurins_fist::PreventTrigger, EFFECT_1, SPELL_EFFECT_TRIGGER_SPELL);
        OnEffectLaunchTarget += SpellEffectFn(spell_badlands_theldurins_fist::PreventTrigger, EFFECT_2, SPELL_EFFECT_TRIGGER_SPELL);
        AfterCast += SpellCastFn(spell_badlands_theldurins_fist::HandleAfterCast);
    }
};

// 46471 - Deathwing (in human form: at the end of Theldurin's trench, TDDC 1; on Martek's pillar, TDDC 3)
// "He just stands there" (comments 2011-01-24, 2010-11-25): never moves, never attacks, takes no damage. Immune to players and
// NPCs, so the elementals sharing his bit (faction 91 against his 14) never fight him, and no punch or rock lands on him; the
// story gives his credit by where the punch lands (Theldurin) or at the end of the scene (Martek). Ours, as MoP's passive Deathwing.
struct npc_badlands_tddc_deathwing : public ScriptedAI
{
    npc_badlands_tddc_deathwing(Creature* creature) : ScriptedAI(creature) { }

    void Reset() override
    {
        me->SetReactState(REACT_PASSIVE);
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);
    }

    void AttackStart(Unit* /*who*/) override { }
    void MoveInLineOfSight(Unit* /*who*/) override { }
    void EnterEvadeMode() override
    {
        me->CombatStop(true);
    }

    void DamageTaken(Unit* /*attacker*/, uint32& damage, DamageEffectType /*dmgType*/) override
    {
        damage = 0;
    }

    void UpdateAI(uint32 /*diff*/) override { }
};
// ==== END THELDURIN ====

// ==== SECTION LUCIEN ====
/*######
## The Day that Deathwing Came: The Real Story (27714), Lucien's story (TDDC 2)
######*/

enum LucienStory
{
    NPC_TDDC2_FLYING_DEATHWING          = 46502,
    NPC_TDDC2_CLOUD                     = 47097,    // nine across the zone (TDDC 2)
    NPC_COWARDLY_DEATHWING              = 47103,
    NPC_TDDC2_GROW_CREDIT               = 47080,    // "Grow large enough to reach the clouds" (the vehicle's own entry)

    SPELL_TDDC2_LUCIEN_TRANSFORM        = 87741,
    SPELL_TDDC2_LUCIEN_TRANSFORM_2      = 87748,    // "Lucien Tosselwrench (5x Size)" 47084's display, once grown
    SPELL_TDDC2_SUMMON_DEATHWING        = 86681,
    SPELL_SHRINK_THE_WORLD              = 87743,    // +200% size and +80% speed a stack, 5 stacks
    SPELL_TDDC2_WALK_ANIM               = 87745,    // "Walk (Anim Replacement)": the giant walks fast with a slow walk
    SPELL_TDDC2_SUMMON_COWARDLY_DW      = 87802,    // Deathwing 15 yd in front, and the "Find Deathwing" credit

    SEAT_TDDC2_HELD_DEATHWING           = 7,        // the seat 87783 names ("Ride Vehicle - Seat 8")
    SHRINK_STACKS_TO_GROW               = 5,
    CLOUDS_TO_SEARCH                    = 5,

    // 47080 text groups (broadcast texts, order from the wiki's transcript)
    TALK_TDDC2_IT_WAS_CLOUDY            = 0,        // 47121
    TALK_TDDC2_FLEW_INTO_CLOUDS         = 1,        // 47122
    TALK_TDDC2_I_YELLED                 = 2,        // 47124
    TALK_TDDC2_YELL_FIND_YOU            = 3,        // 47125 (yell)
    TALK_TDDC2_YELL_KALIMDOR            = 4,        // 47126 (yell)
    TALK_TDDC2_TINKERING                = 5,        // 47123
    TALK_TDDC2_KEEP_SHRINKING           = 6,        // 47127 (with the Shrink the World icon)
    TALK_TDDC2_SMALL_ENOUGH             = 7,        // 47154 (with the Search Cloud icon)
    TALK_TDDC2_SEARCH                   = 8,        // 47170-47177, random, about one search in two
    TALK_TDDC2_SEARCHED_EVERY_CLOUD     = 9,        // 47163
    TALK_TDDC2_HIDING_IN_THE_SUN        = 10,       // 47164
    TALK_TDDC2_SLIMY_NECK               = 11,       // 47166
    TALK_TDDC2_THREW_HIM                = 12,       // 47167
    TALK_TDDC2_WRONG_WAY                = 13,       // 46595

    EVENT_TDDC2_LINE_CLOUDY             = EVENT_STORY_FIRST_SCENE_EVENT,
    EVENT_TDDC2_DEATHWING_FLIES,
    EVENT_TDDC2_LINE_INTO_CLOUDS,
    EVENT_TDDC2_GROUND_CAMERA,
    EVENT_TDDC2_YELL_FIND_YOU,
    EVENT_TDDC2_YELL_KALIMDOR,
    EVENT_TDDC2_LINE_TINKERING,
    EVENT_TDDC2_CONTROL,
    EVENT_TDDC2_SUMMON_SUN,
    EVENT_TDDC2_THROW
};

// Search Cloud's reach (SpellRange 15 yd). The clouds float 43-72 yd above the ground under them, "at the giant's eye height",
// "walk into them, it gets foggy around your head, press 2" (comments): the reach is measured from the giant's body, not his feet
// (MoP's measure). Across: 15 yd plus both bodies. Up: 15 yd plus the cloud's body plus the giant's height (his scale, and five
// times that once he has the 5x display)
float const SearchCloudRange = 15.0f;
float const LucienModelHeight = 1.0f;
float const LucienGrownModelFactor = 5.0f;
// The sun comes 8 yd ahead of the giant and 18 yd above the rider: about 20 yd from him. Legion's server takes the click only through
// CMSG_GAME_OBJ_REPORT_USE (WorldSession::HandleGameObjectUse refuses a player who moves a vehicle, SpellHandler.cpp:149), whose
// reach is GameObject::GetInteractionDistance, 25 yd for The Sun (display 7967 at scale 3), measured from the rider's own position
// (the vehicle's plus the seat offset). MoP put it 70 yd above his feet, "over your head" for the grown giant ("a big ball over your
// head", comments); here it hangs lower, still in front of the giant's camera (ours, for the reach)
float const SunAhead = 8.0f;
float const SunAbove = 18.0f;

// The flying Deathwing turns away and flies up into the clouds (MoP's: the wiki's "flew into the clouds"), through the Sky camera
std::vector<Position> const LucienDeathwingFlight =
{
    { -7090.0f, -2750.0f, 345.0f },
    { -7030.0f, -2820.0f, 380.0f },
    { -6960.0f, -2900.0f, 420.0f }
};

// Thrown to Kalimdor: from the giant's hands far to the west (+y) and up (MoP's)
float const ThrowDistance = 250.0f;

// 47080 - Lucien Tosselwrench (the player's Lucien)
// What the player sees (wiki transcript, broadcast texts 47121-47177, comments, DB2; timings MoP's): a cloudy sky (87737, 86723);
// the Sky camera: "First of all, it wasn't sunny out...", Deathwing flies off into the clouds; the Ground camera on Lucien with
// the narration and his two yells; then the player is Lucien with two buttons. Shrink the World (87743) five times makes him a
// giant ("Grow large enough", 47154); Search Cloud (87777) near the grey clouds all over the zone (five searched; a random line
// about one search in two). After the fifth cloud: "I had searched every cloud...", "...he was hiding in the sun.  I looked up.",
// a sunny sky and The Sun over him (87790, two minutes; growing or searching again once it is gone brings it back: four
// comments). Clicking it: Deathwing is in his hand ("Find Deathwing"), Lucien is burnt to a tenth of his health, "I summoned all
// my strength, faced west, and threw him to Kalimdor.", Deathwing flies off west and the story ends at the camp. No mob meets the
// giant (he walks the Badlands in his story's bit alone).
struct npc_badlands_lucien_story : public npc_badlands_story_vehicle
{
    npc_badlands_lucien_story(Creature* creature) : npc_badlands_story_vehicle(creature, QUEST_TDDC_LUCIEN) { }

    void DoAction(int32 const action) override
    {
        Player* player = GetPlayer();
        if (!player || !IsControlling(player))
            return;

        switch (action)
        {
            case ACTION_TDDC_GROW:
            {
                Aura const* shrink = me->GetAura(SPELL_SHRINK_THE_WORLD);
                // Grown: the 5x Lucien's display (the clouds at his eye height, "so big I could hardly see where I was going")
                if (shrink && shrink->GetStackAmount() >= SHRINK_STACKS_TO_GROW && !me->HasAura(SPELL_TDDC2_LUCIEN_TRANSFORM_2))
                    me->CastSpell(me, SPELL_TDDC2_LUCIEN_TRANSFORM_2, true);
                if (shrink && shrink->GetStackAmount() >= SHRINK_STACKS_TO_GROW && !CreditCount(player, NPC_TDDC2_GROW_CREDIT))
                {
                    Credit(player, NPC_TDDC2_GROW_CREDIT);
                    Narrate(TALK_TDDC2_SMALL_ENOUGH, player);
                }
                if (!EndIfComplete(player))
                    TrySun(player);
                break;
            }
            case ACTION_TDDC_CLOUD_SEARCHED:
                // One credit a search, as 87777's KILL_CREDIT gives (the same cloud may be searched again)
                Credit(player, NPC_TDDC2_CLOUD);
                if (urand(0, 1))
                    Say(TALK_TDDC2_SEARCH, player);
                if (!EndIfComplete(player))
                    TrySun(player);
                break;
            case ACTION_TDDC_SUN_CLICKED:
                CatchDeathwing(player);
                break;
            default:
                break;
        }
    }

protected:
    uint8 WrongWayGroup() const override { return TALK_TDDC2_WRONG_WAY; }

    // An unclicked sun (the player's own, two minutes) goes with the story
    void OnEnd(Player* player) override
    {
        player->RemoveGameObject(SPELL_TDDC2_SUMMON_THE_SUN, true);
    }

    void StartScene(Player* player) override
    {
        me->CastSpell(me, SPELL_TDDC2_LUCIEN_TRANSFORM, true);
        player->CastSpell(player, SPELL_TDDC2_WEATHER, true);

        _events.ScheduleEvent(EVENT_TDDC2_LINE_CLOUDY, 1s);
        _events.ScheduleEvent(EVENT_TDDC2_DEATHWING_FLIES, 2s);
        _events.ScheduleEvent(EVENT_TDDC2_LINE_INTO_CLOUDS, 6s);
        _events.ScheduleEvent(EVENT_TDDC2_GROUND_CAMERA, 10s);
        _events.ScheduleEvent(EVENT_TDDC2_YELL_FIND_YOU, 14s);
        _events.ScheduleEvent(EVENT_TDDC2_YELL_KALIMDOR, 16s);
        _events.ScheduleEvent(EVENT_TDDC2_LINE_TINKERING, 19s);
        _events.ScheduleEvent(EVENT_TDDC2_CONTROL, 23s);
    }

    void SceneEvent(uint32 eventId, Player* player) override
    {
        switch (eventId)
        {
            case EVENT_TDDC2_LINE_CLOUDY:
                Narrate(TALK_TDDC2_IT_WAS_CLOUDY, player);
                break;
            case EVENT_TDDC2_DEATHWING_FLIES:
                player->CastSpell(player, SPELL_TDDC2_SUMMON_DEATHWING, true);
                if (Creature* deathwing = FindOwnSummon(player, NPC_TDDC2_FLYING_DEATHWING, 120.0f))
                {
                    Track(deathwing);
                    FlyAway(deathwing, LucienDeathwingFlight);
                }
                break;
            case EVENT_TDDC2_LINE_INTO_CLOUDS:
                Narrate(TALK_TDDC2_FLEW_INTO_CLOUDS, player);
                break;
            case EVENT_TDDC2_GROUND_CAMERA:
                ChangeRiderSeat(player, SEAT_CAMERA_GROUND);
                Narrate(TALK_TDDC2_I_YELLED, player);
                break;
            case EVENT_TDDC2_YELL_FIND_YOU:
                Say(TALK_TDDC2_YELL_FIND_YOU, player);
                break;
            case EVENT_TDDC2_YELL_KALIMDOR:
                Say(TALK_TDDC2_YELL_KALIMDOR, player);
                break;
            case EVENT_TDDC2_LINE_TINKERING:
                Narrate(TALK_TDDC2_TINKERING, player);
                break;
            case EVENT_TDDC2_CONTROL:
                Narrate(TALK_TDDC2_KEEP_SHRINKING, player);
                ChangeRiderSeat(player, SEAT_CONTROL);
                me->CastSpell(me, SPELL_TDDC2_WALK_ANIM, true);
                break;
            case EVENT_TDDC2_SUMMON_SUN:
                _sunComing = false;
                if (!_caught && !me->HasAura(SPELL_TDDC2_SUMMON_THE_SUN) && IsControlling(player))
                {
                    if (!_sunToldOnce)
                        Narrate(TALK_TDDC2_HIDING_IN_THE_SUN, player);
                    _sunToldOnce = true;
                    player->CastSpell(player, SPELL_TDDC2_SUMMON_THE_SUN, true);
                }
                break;
            case EVENT_TDDC2_THROW:
                Throw(player);
                break;
            default:
                break;
        }
    }

private:
    // A retold story whose last missing objective was the growth or a cloud (Deathwing already found in an earlier telling):
    // that credit completes the quest and the story ends there, as it does after the throw
    bool EndIfComplete(Player* player)
    {
        if (_caught || _ending || player->GetQuestStatus(QUEST_TDDC_LUCIEN) != QUEST_STATUS_COMPLETE)
            return false;

        _ending = true;
        EndIn(3s);
        return true;
    }

    // Grown large enough (the wiki's order: grow, then search) and five clouds searched, Deathwing not found yet, and no sun up:
    // the sun comes (again). Without the growth a player who searched first would find Deathwing and be sent back to the camp with
    // "Grow large enough" open
    void TrySun(Player* player)
    {
        if (_caught || _sunComing || !CreditCount(player, NPC_TDDC2_GROW_CREDIT) || CreditCount(player, NPC_TDDC2_CLOUD) < CLOUDS_TO_SEARCH
            || CreditCount(player, NPC_COWARDLY_DEATHWING)
            || me->HasAura(SPELL_TDDC2_SUMMON_THE_SUN) || player->HasAura(SPELL_TDDC2_SUMMON_THE_SUN))
            return;

        _sunComing = true;
        if (!_sunToldOnce)
        {
            Narrate(TALK_TDDC2_SEARCHED_EVERY_CLOUD, player);
            _events.ScheduleEvent(EVENT_TDDC2_SUMMON_SUN, 4s);
        }
        else
            _events.ScheduleEvent(EVENT_TDDC2_SUMMON_SUN, 500ms);
    }

    // The Sun clicked: 87802 summons the Cowardly Deathwing in front of Lucien and gives "Find Deathwing"; he is put in Lucien's
    // hand (seat 7, the seat 87783 names), and the sun burns Lucien to a tenth of his health (wiki). The summon takes the player's
    // bit (Map::SummonCreature copies the summoner's mask): nobody outside the story sees a dragon in an invisible hand
    void CatchDeathwing(Player* player)
    {
        if (_caught)
            return;
        _caught = true;

        player->CastSpell(player, SPELL_TDDC2_SUMMON_COWARDLY_DW, true);
        if (!CreditCount(player, NPC_COWARDLY_DEATHWING))
            Credit(player, NPC_COWARDLY_DEATHWING);

        if (Creature* deathwing = FindOwnSummon(player, NPC_COWARDLY_DEATHWING, 60.0f))
        {
            _heldGUID = deathwing->GetGUID();
            Track(deathwing);
            deathwing->EnterVehicle(me, SEAT_TDDC2_HELD_DEATHWING, true);
        }

        me->SetHealth(std::max<uint32>(1, me->CountPctFromMaxHealth(10)));
        Narrate(TALK_TDDC2_SLIMY_NECK, player);
        _events.ScheduleEvent(EVENT_TDDC2_THROW, 5s);
    }

    void Throw(Player* player)
    {
        Narrate(TALK_TDDC2_THREW_HIM, player);

        if (Creature* deathwing = GetActor(_heldGUID))
        {
            // 87811 "Eject Passenger 8" (a script effect) is this
            deathwing->ExitVehicle();
            deathwing->SetFacingTo(float(M_PI) / 2.0f);   // west
            FlyAway(deathwing, { { me->GetPositionX(), me->GetPositionY() + ThrowDistance, me->GetPositionZ() + 80.0f } }, 6 * IN_MILLISECONDS);
        }

        EndIn(3s);
    }

    ObjectGuid _heldGUID;
    bool _ending = false;
    bool _caught = false;
    bool _sunComing = false;
    bool _sunToldOnce = false;
};

// 87743 - Shrink the World (Lucien's first button): the size and speed are the aura's; at five stacks the vehicle credits "Grow
// large enough" (its SCRIPT_EFFECT has no handler in Legion), and a grow after the sun has gone brings it back
class spell_badlands_shrink_the_world : public SpellScript
{
    PrepareSpellScript(spell_badlands_shrink_the_world);

    void HandleAfterHit()
    {
        if (Creature* vehicle = GetCaster()->ToCreature())
            if (vehicle->GetEntry() == NPC_LUCIEN_VEHICLE && vehicle->IsAIEnabled)
                vehicle->AI()->DoAction(ACTION_TDDC_GROW);
    }

    void Register() override
    {
        AfterHit += SpellHitFn(spell_badlands_shrink_the_world::HandleAfterHit);
    }
};

// 87777 - Search Cloud (Lucien's second button): a cloud within the giant's reach (InReach). The cast is refused with no cloud in
// reach. Effect 0's nearby-entry search (15 yd body to body in 3D) finds none of the clouds from the ground, and in Legion a
// nearby-entry search that finds nothing fails the whole cast (Spell::SelectImplicitNearbyTargets): its conditions
// (2026_11_30_52) also take the vehicle's own passenger, so the cast goes on and the search counts here. Effect 1 (KILL_CREDIT on
// TARGET_UNIT_TARGET_PASSENGER) is caster-referenced in Legion and takes the vehicle's passenger in seat 0, empty while the
// player drives from seat 2; its credit is prevented anyway: the vehicle gives the search's credit to its driver. Not while the sun is up (the DB2's excludeCasterAura 87790)
class spell_badlands_search_cloud : public SpellScript
{
    PrepareSpellScript(spell_badlands_search_cloud);

    static bool InReach(Unit* giant, Creature* cloud)
    {
        float const height = giant->GetObjectScale() * LucienModelHeight
            * (giant->HasAura(SPELL_TDDC2_LUCIEN_TRANSFORM_2) ? LucienGrownModelFactor : 1.0f);
        return cloud->IsAlive() && giant->InSamePhase(cloud)
            && giant->GetExactDist2d(cloud) <= SearchCloudRange + giant->GetObjectSize() + cloud->GetObjectSize()
            && std::fabs(cloud->GetPositionZ() - giant->GetPositionZ()) <= SearchCloudRange + cloud->GetObjectSize() + height;
    }

    SpellCastResult CheckCloud()
    {
        Unit* caster = GetCaster();
        std::list<Creature*> clouds;
        caster->GetCreatureListWithEntryInGrid(clouds, NPC_TDDC2_CLOUD, 150.0f);
        for (Creature* cloud : clouds)
            if (InReach(caster, cloud))
                return SPELL_CAST_OK;
        return SPELL_FAILED_NO_VALID_TARGETS;
    }

    void HandleSearch()
    {
        if (Creature* vehicle = GetCaster()->ToCreature())
            if (vehicle->GetEntry() == NPC_LUCIEN_VEHICLE && vehicle->IsAIEnabled)
                vehicle->AI()->DoAction(ACTION_TDDC_CLOUD_SEARCHED);
    }

    void PreventCredit(SpellEffIndex effIndex)
    {
        PreventHitDefaultEffect(effIndex);
    }

    void Register() override
    {
        OnCheckCast += SpellCheckCastFn(spell_badlands_search_cloud::CheckCloud);
        AfterCast += SpellCastFn(spell_badlands_search_cloud::HandleSearch);
        OnEffectHitTarget += SpellEffectFn(spell_badlands_search_cloud::PreventCredit, EFFECT_1, SPELL_EFFECT_KILL_CREDIT);
    }
};

// 87790 - TDDC 2: Summon the Sun: The Sun comes down 8 yd ahead of the giant and 18 yd above the rider instead of 45 yd in front of
// the player (within the server's reach for the click, see SunAbove). Legion's SpellScript has no destination hook:
// the destination is moved in the summon effect's own hook, before Spell::EffectSummonObject reads it
class spell_badlands_summon_the_sun : public SpellScript
{
    PrepareSpellScript(spell_badlands_summon_the_sun);

    void SetSunSpot(SpellEffIndex /*effIndex*/)
    {
        WorldLocation* dest = GetHitDest();
        if (!dest)
            return;

        Unit* caster = GetCaster();
        Unit* giant = caster->GetVehicleBase() ? caster->GetVehicleBase() : caster;
        Position spot = giant->GetNearPosition(SunAhead, 0.0f);
        dest->Relocate(spot.GetPositionX(), spot.GetPositionY(), caster->GetPositionZ() + SunAbove);
    }

    void Register() override
    {
        OnEffectHit += SpellEffectFn(spell_badlands_summon_the_sun::SetSunSpot, EFFECT_0, SPELL_EFFECT_OBJECT_WITH_PERSONAL_VISIBILITY);
    }
};

// 206550 - The Sun (the player's own, personal, two minutes): "click on the sun" (the wiki; comments 2013-04-06, 2012-04-15). Its
// spell (87814 forcing 87802) is cast by the giant's story instead, which also puts Deathwing in his hand; the sun goes.
// The rider moves the giant (seat 2, CAN_CONTROL: Player::SetClientControl -> SetMovedUnit), so Legion's HandleGameObjectUse drops
// his CMSG_GAME_OBJ_USE at once (SpellHandler.cpp:149; TrinityCore lets a rider through there). His click reaches the server
// through CMSG_GAME_OBJ_REPORT_USE, which Legion lets a rider through (HandleGameobjectReportUse, SpellHandler.cpp:173-177) and
// answers with GameObjectAI::GossipHello within GetInteractionDistance (25 yd: the sun's spot is set for it). GossipUse covers a
// player who is not moving a vehicle (never the case here; kept so that GameObject::Use never casts 87814 by itself). Unverified
// until played: that the 7.3.5 client sends REPORT_USE for this click.
struct go_badlands_tddc_sun : public GameObjectAI
{
    go_badlands_tddc_sun(GameObject* go) : GameObjectAI(go) { }

    bool GossipHello(Player* player, bool /*isUse*/) override
    {
        return GossipUse(player);
    }

    bool GossipUse(Player* player) override
    {
        Unit* base = player->GetVehicleBase();
        if (!base || base->GetEntry() != NPC_LUCIEN_VEHICLE || !base->IsCreature() || !base->IsAIEnabled
            || go->GetOwnerGUID() != player->GetGUID())
            return true;

        base->ToCreature()->AI()->DoAction(ACTION_TDDC_SUN_CLICKED);
        player->RemoveGameObject(go, true);
        return true;
    }
};
// ==== END LUCIEN ====

// ==== SECTION MARTEK ====
/*######
## The Day that Deathwing Came: What Really Happened (27715), Martek's story (TDDC 3)
######*/

enum MartekStory
{
    NPC_MARTEK_THE_AWESOME              = 46497,
    NPC_NIGHT_ELF_ADMIRER               = 47123,
    NPC_HUMAN_ADMIRER                   = 47124,
    NPC_ORC_ADMIRER                     = 47125,
    NPC_BLOOD_ELF_ADMIRER               = 47126,
    NPC_TDDC3_THELDURIN                 = 47157,
    NPC_TDDC3_GIANT_LUCIEN              = 47163,
    NPC_TDDC3_DEATHWING                 = 46471,
    NPC_TDDC3_CANYON_CREDIT             = 47178,
    NPC_TDDC3_MOUNTAIN_CREDIT           = 47179,
    NPC_TDDC3_ADMIRER_CREDIT            = 47123,    // "Choose an admirer to save" (the objective's ObjectID)

    MENU_TDDC3_ADMIRER                  = 12204,

    SPELL_TDDC3_HOG_TRANSFORM           = 86680,
    SPELL_TDDC3_SUMMON_NIGHT_ELF        = 87823,
    SPELL_TDDC3_SUMMON_HUMAN            = 87824,
    SPELL_TDDC3_SUMMON_ORC              = 87825,
    SPELL_TDDC3_SUMMON_BLOOD_ELF        = 87826,
    SPELL_CAVE_IN                       = 87831,    // the trigger: a Cave In Stalker where its target stands, 15 s
    SPELL_CAVE_IN_PERIODIC              = 87842,    // the stalker: rocks every few seconds (87843 -> 87841, 190 in 6 yd in 7.3.5)
    SPELL_TDDC3_FLY                     = 87853,
    SPELL_TDDC3_SUMMON_THELDURIN        = 87857,
    SPELL_TDDC3_SUMMON_LUCIEN           = 87858,
    SPELL_TDDC3_PUNCH_DEATHWING         = 87912,

    SEAT_HOG_MARTEK                     = 3,        // the visible rider
    SEAT_HOG_ADMIRER                    = 4,        // the seat 87830 / 87847-87849 name ("Ride Vehicle - Seat 5")

    // 46497 text groups (the narration: broadcast texts 47198-47216 and 46595)
    TALK_TDDC3_BLOOD_RAINED             = 0,        // 47198
    TALK_TDDC3_HOT_BABES                = 1,        // 47199
    TALK_TDDC3_ROOM_FOR_ONE             = 2,        // 47200
    TALK_TDDC3_PICKED_ORC               = 3,        // 47201
    TALK_TDDC3_PICKED_HUMAN             = 4,        // 47202
    TALK_TDDC3_PICKED_NIGHT_ELF         = 5,        // 47203
    TALK_TDDC3_PICKED_BLOOD_ELF         = 6,        // 47204
    TALK_TDDC3_RODE_OFF                 = 7,        // 47205
    TALK_TDDC3_CANYON_END               = 8,        // 47206
    TALK_TDDC3_HELPFUL_EARLIER          = 9,        // 47207
    TALK_TDDC3_FLEW_TO_PILLAR           = 10,       // 47208
    TALK_TDDC3_MOMENT_ORC               = 11,       // 47213
    TALK_TDDC3_MOMENT_HUMAN             = 12,       // 47214
    TALK_TDDC3_MOMENT_NIGHT_ELF         = 13,       // 47215
    TALK_TDDC3_MOMENT_BLOOD_ELF         = 14,       // 47216
    TALK_TDDC3_ATOP_THE_PILLAR          = 15,       // 47209
    TALK_TDDC3_STOP_IT_THELDURIN        = 16,       // 47210
    TALK_TDDC3_QUIT_INTERRUPTING        = 17,       // 47211
    TALK_TDDC3_KNIFE_FIGHT              = 18,       // 47212
    TALK_TDDC3_WRONG_WAY                = 19,       // 46595

    // The admirers (47123-47126)
    TALK_ADMIRER_PICKED                 = 0,        // Woo hoo!  Martek picked me! (47230)
    TALK_ADMIRER_GOODBYE                = 1,        // 47222-47229
    // 47157 Theldurin: Legion's own sniffed group 3
    TALK_TDDC3_THELDURIN_PUNCH          = 3,        // I'm gonna punch that dragon in the face! (47192, yell)

    EVENT_TDDC3_LINE_BLOOD              = EVENT_STORY_FIRST_SCENE_EVENT,
    EVENT_TDDC3_GROUND_CAMERA,
    EVENT_TDDC3_LINE_ROOM_FOR_ONE,
    EVENT_TDDC3_CONTROL,
    EVENT_TDDC3_GOODBYES,
    EVENT_TDDC3_LINE_RODE_OFF,
    EVENT_TDDC3_FLY,
    EVENT_TDDC3_LINE_FLEW,
    EVENT_TDDC3_LINE_MOMENT,
    EVENT_TDDC3_THELDURIN_COMES,
    EVENT_TDDC3_THELDURIN_PUNCHES,
    EVENT_TDDC3_LINE_STOP_IT,
    EVENT_TDDC3_LUCIEN_COMES,
    EVENT_TDDC3_LINE_INTERRUPTING,
    EVENT_TDDC3_LINE_KNIFE_FIGHT
};

struct AdmirerInfo
{
    uint32 Entry;
    uint32 SummonSpell;
    uint8 PickedLine;
    uint8 MomentLine;
};

AdmirerInfo const Admirers[] =
{
    // The whisper spells' letters (04a-d, 09a-d) carry no race; the texts do: MoP's mapping by race
    { NPC_NIGHT_ELF_ADMIRER, SPELL_TDDC3_SUMMON_NIGHT_ELF, TALK_TDDC3_PICKED_NIGHT_ELF, TALK_TDDC3_MOMENT_NIGHT_ELF },
    { NPC_HUMAN_ADMIRER,     SPELL_TDDC3_SUMMON_HUMAN,     TALK_TDDC3_PICKED_HUMAN,     TALK_TDDC3_MOMENT_HUMAN },
    { NPC_ORC_ADMIRER,       SPELL_TDDC3_SUMMON_ORC,       TALK_TDDC3_PICKED_ORC,       TALK_TDDC3_MOMENT_ORC },
    { NPC_BLOOD_ELF_ADMIRER, SPELL_TDDC3_SUMMON_BLOOD_ELF, TALK_TDDC3_PICKED_BLOOD_ELF, TALK_TDDC3_MOMENT_BLOOD_ELF }
};

static AdmirerInfo const* GetAdmirerInfo(uint32 entry)
{
    for (AdmirerInfo const& info : Admirers)
        if (info.Entry == entry)
            return &info;
    return nullptr;
}

// The end of the canyon (TDB 12.1's map area of "Ride to the end of the canyon"; radius MoP's) and the pillar top (MartekPillarTop)
Position const MartekCanyonEnd = { -6764.0f, -3179.0f, 223.0f };
float const MartekCanyonRadius = 15.0f;
float const MartekPillarRadius = 25.0f;
float const MartekPillarMinZ = 325.0f;
// Unpicked admirer: Martek reminds the player once this far from the camp (MoP's)
float const MartekReminderDistance = 40.0f;
// Theldurin runs to Deathwing; the giant Lucien walks round the pillar from the east (MoP's: "walks around the side of the pillar")
Position const MartekTheldurinPunchSpot = { -6651.5f, -3109.2f, 341.0f };
std::vector<Position> const MartekLucienWalk =
{
    { -6676.7f, -3215.8f, 258.1f },
    { -6700.0f, -3222.0f, 224.2f },
    { -6721.0f, -3201.0f, 225.0f },
    { -6742.0f, -3180.0f, 223.2f },
    { -6744.0f, -3156.7f, 226.6f },
    { -6746.0f, -3133.3f, 230.8f },
    { -6748.0f, -3110.0f, 238.4f },
    { -6744.7f, -3088.3f, 255.2f },
    { -6741.3f, -3066.7f, 266.4f },
    { -6738.0f, -3045.0f, 259.9f },
    { -6714.0f, -3031.5f, 256.9f },
    { -6690.0f, -3018.0f, 262.9f }
};

// 46501 - Martek's Hog (the player rides it with Martek the Awesome)
// What the player sees (wiki transcript, broadcast texts 47198-47216 and 47222-47230, comments, DB2; timings MoP's): blood rain
// (86675); the hog looks like the Mechano-Hog (86680) with Martek the Awesome on it; four admirers beside it (87823-87826). The Sky
// camera: "The day that Deathwing came, blood rained from the skies.", the Ground camera: "...showing my motorcycle to some hot
// babes...", "...I only had room to rescue one of them." Then the player drives, with Speed Boost (87851): talking to one admirer
// ("Hop in, baby.") puts her (him) on the back ("Woo hoo!  Martek picked me!"), "Obviously, I picked the <race>." (credit) and the
// others say goodbye and go; "We rode off down the canyon, careful to avoid falling rocks." (the Cave In Triggers along the
// trench). At the end of the canyon (credit) "...my motorcycle could fly.", "That would have been helpful to know earlier." and
// the hog flies (87853); "I flew to the top of the pillar...", "...a tender moment with the <admirer>." On the pillar top, close to
// Deathwing (credit) "Atop the pillar, I saw him: Deathwing."; Theldurin appears, yells and punches Deathwing; "Hey, stop it
// Theldurin!  This is my story!"; a giant Lucien walks round the pillar; "Cut it out guys!  Quit interrupting!"; "Fine.  You don't
// get to hear about how I beat Deathwing in a knife fight.  Your loss." (the last credit), and the story ends at the camp.
// Legion's sniff (creature_text 46501 group 4) has the hog itself whisper four of these lines; the narration stays with Martek
// the Awesome as on MoP (same texts, same whisper type).
struct npc_badlands_martek_story : public npc_badlands_story_vehicle
{
    npc_badlands_martek_story(Creature* creature) : npc_badlands_story_vehicle(creature, QUEST_TDDC_MARTEK) { }

    // An admirer the player talked to ("Hop in, baby."): the first one rides along
    void SetGUID(ObjectGuid const& guid, int32 id) override
    {
        if (id != DATA_TDDC_ADMIRER || !_pickedGUID.IsEmpty())
            return;

        // Only one of this story's own admirers (they are the player's personal guardians, SummonProperties 492)
        if (std::find(_admirerGUIDs.begin(), _admirerGUIDs.end(), guid) == _admirerGUIDs.end())
            return;

        Player* player = GetPlayer();
        Creature* admirer = GetActor(guid);
        AdmirerInfo const* info = admirer ? GetAdmirerInfo(admirer->GetEntry()) : nullptr;
        if (!player || !info || !IsControlling(player))
            return;

        _pickedGUID = guid;
        _picked = info;
        admirer->EnterVehicle(me, SEAT_HOG_ADMIRER, true);
        sCreatureTextMgr->SendChat(admirer, TALK_ADMIRER_PICKED, player->GetGUID());
        Narrate(info->PickedLine, player);
        Credit(player, NPC_TDDC3_ADMIRER_CREDIT);
        _events.ScheduleEvent(EVENT_TDDC3_GOODBYES, 2s);
        _events.ScheduleEvent(EVENT_TDDC3_LINE_RODE_OFF, 6s);
    }

protected:
    uint8 WrongWayGroup() const override { return TALK_TDDC3_WRONG_WAY; }

    Creature* Narrator() override
    {
        return GetActor(_martekGUID);
    }

    void StartScene(Player* player) override
    {
        me->CastSpell(me, SPELL_TDDC3_HOG_TRANSFORM, true);

        // Martek the Awesome on the hog's visible seat ("Martek the Awesome" on the bike, with Doomhammer: comments)
        if (Creature* martek = me->SummonCreature(NPC_MARTEK_THE_AWESOME, me->GetPosition(), TEMPSUMMON_MANUAL_DESPAWN))
        {
            _martekGUID = martek->GetGUID();
            Track(martek);
            martek->EnterVehicle(me, SEAT_HOG_MARTEK, true);
        }

        for (AdmirerInfo const& info : Admirers)
        {
            player->CastSpell(player, info.SummonSpell, true);
            if (Creature* admirer = FindOwnSummon(player, info.Entry, 40.0f))
            {
                Track(admirer);
                _admirerGUIDs.push_back(admirer->GetGUID());
            }
        }

        _events.ScheduleEvent(EVENT_TDDC3_LINE_BLOOD, 1s);
        _events.ScheduleEvent(EVENT_TDDC3_GROUND_CAMERA, 6s);
        _events.ScheduleEvent(EVENT_TDDC3_LINE_ROOM_FOR_ONE, 10s);
        _events.ScheduleEvent(EVENT_TDDC3_CONTROL, 14s);
    }

    void OnCheck(Player* player) override
    {
        if (!IsControlling(player))
            return;

        // The choice comes first (the wiki and the comments: "Choose to either save...", then "We rode off down the canyon"): a
        // player who rides off without picking hears Martek's "...I only had room to rescue one of them." again once he is away
        // from the camp and once more at the end of the canyon, which gives nothing until an admirer rides along (or was picked
        // in an earlier telling). The admirers wait at the camp. MoP's: no source says what Martek did then
        bool const admirerDone = _picked || CreditCount(player, NPC_TDDC3_ADMIRER_CREDIT);
        if (!admirerDone && !_remindedAway && me->GetExactDist2d(&_story->ReturnPos) > MartekReminderDistance)
        {
            _remindedAway = true;
            Narrate(TALK_TDDC3_ROOM_FOR_ONE, player);
        }

        if (!_canyon && me->GetExactDist2d(&MartekCanyonEnd) <= MartekCanyonRadius
            && std::fabs(me->GetPositionZ() - MartekCanyonEnd.GetPositionZ()) <= 15.0f)
        {
            if (!admirerDone)
            {
                if (!_remindedCanyon)
                    Narrate(TALK_TDDC3_ROOM_FOR_ONE, player);
                _remindedCanyon = true;
                return;
            }

            _canyon = true;
            Narrate(TALK_TDDC3_CANYON_END, player);
            Credit(player, NPC_TDDC3_CANYON_CREDIT);
            _events.ScheduleEvent(EVENT_TDDC3_FLY, 4s);
            return;
        }

        if (_flying && !_pillar && me->GetExactDist2d(&MartekPillarTop) <= MartekPillarRadius && me->GetPositionZ() >= MartekPillarMinZ)
        {
            _pillar = true;
            Narrate(TALK_TDDC3_ATOP_THE_PILLAR, player);
            Credit(player, NPC_TDDC3_MOUNTAIN_CREDIT);
            _events.ScheduleEvent(EVENT_TDDC3_THELDURIN_COMES, 3s);
            _events.ScheduleEvent(EVENT_TDDC3_LINE_STOP_IT, 9s);
            _events.ScheduleEvent(EVENT_TDDC3_LUCIEN_COMES, 12s);
            _events.ScheduleEvent(EVENT_TDDC3_LINE_INTERRUPTING, 17s);
            _events.ScheduleEvent(EVENT_TDDC3_LINE_KNIFE_FIGHT, 22s);
        }
    }

    void SceneEvent(uint32 eventId, Player* player) override
    {
        switch (eventId)
        {
            case EVENT_TDDC3_LINE_BLOOD:
                Narrate(TALK_TDDC3_BLOOD_RAINED, player);
                break;
            case EVENT_TDDC3_GROUND_CAMERA:
                ChangeRiderSeat(player, SEAT_CAMERA_GROUND);
                Narrate(TALK_TDDC3_HOT_BABES, player);
                break;
            case EVENT_TDDC3_LINE_ROOM_FOR_ONE:
                Narrate(TALK_TDDC3_ROOM_FOR_ONE, player);
                break;
            case EVENT_TDDC3_CONTROL:
                ChangeRiderSeat(player, SEAT_CONTROL);
                break;
            case EVENT_TDDC3_GOODBYES:
                // The ones left behind say goodbye and go (comments: three of the lines; who says which is MoP's)
                for (ObjectGuid const& guid : _admirerGUIDs)
                    if (guid != _pickedGUID)
                        if (Creature* admirer = GetActor(guid))
                        {
                            sCreatureTextMgr->SendChat(admirer, TALK_ADMIRER_GOODBYE, player->GetGUID());
                            admirer->DespawnOrUnsummon(4 * IN_MILLISECONDS);
                        }
                break;
            case EVENT_TDDC3_LINE_RODE_OFF:
                Narrate(TALK_TDDC3_RODE_OFF, player);
                break;
            case EVENT_TDDC3_FLY:
                Narrate(TALK_TDDC3_HELPFUL_EARLIER, player);
                me->CastSpell(me, SPELL_TDDC3_FLY, true);
                _flying = true;
                _events.ScheduleEvent(EVENT_TDDC3_LINE_FLEW, 4s);
                break;
            case EVENT_TDDC3_LINE_FLEW:
                Narrate(TALK_TDDC3_FLEW_TO_PILLAR, player);
                if (_picked)
                    _events.ScheduleEvent(EVENT_TDDC3_LINE_MOMENT, 5s);
                break;
            case EVENT_TDDC3_LINE_MOMENT:
                if (_picked && !_pillar)
                    Narrate(_picked->MomentLine, player);
                break;
            case EVENT_TDDC3_THELDURIN_COMES:
                player->CastSpell(player, SPELL_TDDC3_SUMMON_THELDURIN, true);
                if (Creature* theldurin = FindOwnSummon(player, NPC_TDDC3_THELDURIN, 120.0f))
                {
                    // The summon copied the player's phase id (310) and with it would not see the unphased Deathwing he punches
                    // (WorldObject::InSamePhaseId, creature rules): he keeps the story's bit, without the id
                    theldurin->SetPhaseId({}, true);
                    _theldurinGUID = theldurin->GetGUID();
                    Track(theldurin);
                    sCreatureTextMgr->SendChat(theldurin, TALK_TDDC3_THELDURIN_PUNCH, player->GetGUID());
                    theldurin->SetWalk(false);
                    theldurin->GetMotionMaster()->MovePoint(1, MartekTheldurinPunchSpot);
                }
                _events.ScheduleEvent(EVENT_TDDC3_THELDURIN_PUNCHES, 3s);
                break;
            case EVENT_TDDC3_THELDURIN_PUNCHES:
                if (Creature* theldurin = GetActor(_theldurinGUID))
                {
                    if (Creature* deathwing = theldurin->FindNearestCreature(NPC_TDDC3_DEATHWING, 20.0f, true))
                    {
                        theldurin->SetFacingToObject(deathwing);
                        theldurin->CastSpell(deathwing, SPELL_TDDC3_PUNCH_DEATHWING, true);
                    }
                    theldurin->HandleEmoteCommand(EMOTE_ONESHOT_ATTACK_UNARMED);
                }
                break;
            case EVENT_TDDC3_LINE_STOP_IT:
                Narrate(TALK_TDDC3_STOP_IT_THELDURIN, player);
                break;
            case EVENT_TDDC3_LUCIEN_COMES:
                player->CastSpell(player, SPELL_TDDC3_SUMMON_LUCIEN, true);
                if (Creature* lucien = FindOwnSummon(player, NPC_TDDC3_GIANT_LUCIEN, 150.0f))
                {
                    Track(lucien);
                    std::vector<G3D::Vector3> path;
                    path.emplace_back(lucien->GetPositionX(), lucien->GetPositionY(), lucien->GetPositionZ());
                    for (Position const& point : MartekLucienWalk)
                        path.emplace_back(point.GetPositionX(), point.GetPositionY(), point.GetPositionZ());
                    lucien->SetWalk(false);
                    lucien->GetMotionMaster()->Clear();
                    lucien->GetMotionMaster()->MoveSmoothPath(1, path.data(), path.size(), false);
                }
                break;
            case EVENT_TDDC3_LINE_INTERRUPTING:
                Narrate(TALK_TDDC3_QUIT_INTERRUPTING, player);
                break;
            case EVENT_TDDC3_LINE_KNIFE_FIGHT:
                Narrate(TALK_TDDC3_KNIFE_FIGHT, player);
                Credit(player, NPC_TDDC3_DEATHWING);
                EndIn(4s);
                break;
            default:
                break;
        }
    }

private:
    std::vector<ObjectGuid> _admirerGUIDs;
    ObjectGuid _pickedGUID;
    ObjectGuid _theldurinGUID;
    ObjectGuid _martekGUID;
    AdmirerInfo const* _picked = nullptr;
    bool _canyon = false;
    bool _remindedAway = false;
    bool _remindedCanyon = false;
    bool _flying = false;
    bool _pillar = false;
};

// 47123-47126 - the admirers (summoned beside the hog by the player's spells: his bit)
// "You pick one by talking to them" (gossip 12204 "Hop in, baby.", both TDBs): the player talks to one from the hog's seat
// (Player::GetNPCIfCanInteractWith has no vehicle test); the first one picked rides along, a later pick does nothing
struct npc_badlands_tddc_admirer : public ScriptedAI
{
    npc_badlands_tddc_admirer(Creature* creature) : ScriptedAI(creature) { }

    void IsSummonedBy(Unit* /*summoner*/) override
    {
        me->SetReactState(REACT_PASSIVE);
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);
    }

    void sGossipSelect(Player* player, uint32 menuId, uint32 gossipListId) override
    {
        if (menuId != MENU_TDDC3_ADMIRER)
            return;

        GossipMenu const& menu = player->PlayerTalkClass->GetGossipMenu();
        if (menu.GetMenuId() != menuId || !menu.GetItem(gossipListId))
            return;

        player->PlayerTalkClass->SendCloseGossip();
        if (Unit* hog = player->GetVehicleBase())
            if (hog->GetEntry() == NPC_MARTEKS_HOG && hog->IsCreature() && hog->IsAIEnabled && !me->GetVehicle())
                hog->ToCreature()->AI()->SetGUID(me->GetGUID(), DATA_TDDC_ADMIRER);
    }

    void AttackStart(Unit* /*who*/) override { }
    void MoveInLineOfSight(Unit* /*who*/) override { }
    void EnterEvadeMode() override { }
    void UpdateAI(uint32 /*diff*/) override { }
};

// 47128 - Cave In Trigger (23 along the trench, TDDC 3): rocks fall where Martek's hog passes ("careful to avoid falling rocks",
// the wiki; "falling rocks hit you", comments). Each trigger casts Cave In (87831) at a hog it sees within 40 yd, then waits 10 s
// (range and pace MoP's)
struct npc_badlands_tddc_cave_in_trigger : public ScriptedAI
{
    npc_badlands_tddc_cave_in_trigger(Creature* creature) : ScriptedAI(creature) { }

    void Reset() override
    {
        me->SetReactState(REACT_PASSIVE);
        _timer = 1 * IN_MILLISECONDS;
    }

    void AttackStart(Unit* /*who*/) override { }
    void MoveInLineOfSight(Unit* /*who*/) override { }
    void EnterEvadeMode() override { }

    void UpdateAI(uint32 diff) override
    {
        if (_timer > diff)
        {
            _timer -= diff;
            return;
        }
        _timer = 1 * IN_MILLISECONDS;

        std::list<Creature*> hogs;
        me->GetCreatureListWithEntryInGrid(hogs, NPC_MARTEKS_HOG, 40.0f);
        for (Creature* hog : hogs)
        {
            if (!hog->IsAlive() || !me->InSamePhase(hog) || !me->IsWithinLOSInMap(hog) || !me->IsValidAttackTarget(hog))
                continue;

            me->CastSpell(hog, SPELL_CAVE_IN, true);
            _timer = 10 * IN_MILLISECONDS;
            break;
        }
    }

private:
    uint32 _timer = 1 * IN_MILLISECONDS;
};

// 47129 - Cave In Stalker (summoned by Cave In for 15 s): the falling rocks (87842 -> 87843 -> 87841). It takes its trigger's
// faction, so that the rocks hit the hog (its own faction 35 is friendly to everyone)
struct npc_badlands_tddc_cave_in_stalker : public ScriptedAI
{
    npc_badlands_tddc_cave_in_stalker(Creature* creature) : ScriptedAI(creature) { }

    void IsSummonedBy(Unit* summoner) override
    {
        me->setFaction(summoner->getFaction());
        me->SetReactState(REACT_PASSIVE);
        me->CastSpell(me, SPELL_CAVE_IN_PERIODIC, true);
    }

    void AttackStart(Unit* /*who*/) override { }
    void MoveInLineOfSight(Unit* /*who*/) override { }
    void EnterEvadeMode() override { }
    void UpdateAI(uint32 /*diff*/) override { }
};
// ==== END MARTEK ====

/*######
## A player who logged out inside a story was saved where the vehicle stood (the start spells summon, so they are never saved:
## SpellMgr gives SPELL_EFFECT_SUMMON spells CANT_BE_SAVED_IN_DB; the weather and sun auras would be). At login whatever a story
## put on him is taken off, and one who logged out inside a story (StoryRiders) is set down at the campfire in front of its teller,
## his quest left as it was so that he can ask for the story again (ours: else he logs in in Theldurin's trench among the open
## world's elementals, or wherever Lucien walked). Without that record (a server stop or crash), one saved in the air on Martek's
## story is still set down at the camp rather than dropped: MoP's.
## OnLogin runs on the world thread (CMSG_PLAYER_LOGIN is PROCESS_THREADUNSAFE) while his map may already update him: the work
## is queued on the player (Unit::AddDelayedEvent), which runs it on the map thread. The custom phase is memory only (a relog
## starts without it).
######*/

class player_badlands_stories : public PlayerScript
{
public:
    player_badlands_stories() : PlayerScript("player_badlands_stories") { }

    void OnLogin(Player* player) override
    {
        player->AddDelayedEvent(500, [player]()
        {
            if (!player->IsInWorld() || player->GetVehicle())
                return;

            StripStoryAuras(player);

            if (uint32 questId = ForgetStoryRider(player->GetGUID()))
            {
                StoryInfo const* story = GetStoryByQuest(questId);
                if (story && player->IsAlive() && player->GetMapId() == MAP_TDDC_EASTERN_KINGDOMS && !player->IsBeingTeleported())
                {
                    TC_LOG_DEBUG("scripts", "player_badlands_stories: %s logged out inside the story of quest %u, set down at the camp",
                        player->GetName(), questId);
                    SetDownAtCampNow(player, story);
                    return;
                }
            }

            if (player->GetMapId() != MAP_TDDC_EASTERN_KINGDOMS || player->GetZoneId() != ZONE_BADLANDS || !player->IsAlive())
                return;

            // Only Martek's hog flies: only a player holding his story, not on a mount of his own (a flying mount is saved with
            // him), and within the ride's reach of the camp (the trench and the pillar lie 600-650 yd from it)
            StoryInfo const* open = GetStoryByQuest(QUEST_TDDC_MARTEK);
            if (player->GetQuestStatus(open->Quest) != QUEST_STATUS_INCOMPLETE || player->IsMounted() || player->HasAuraType(SPELL_AURA_FLY)
                || player->HasAuraType(SPELL_AURA_MOD_INCREASE_MOUNTED_FLIGHT_SPEED) || player->GetExactDist2d(&open->ReturnPos) > StoryLoginReach)
                return;

            // Saved on the pillar top during Martek's last scene (115 yd above the canyon, on "ground"), or more than 10 yd above
            // the ground or water under him
            bool const onPillarTop = player->GetExactDist2d(&MartekPillarTop) <= 40.0f && player->GetPositionZ() > 300.0f;
            if (!onPillarTop)
            {
                float const below = player->GetWaterOrGroundLevel(player->GetPositionX(), player->GetPositionY(), player->GetPositionZ());
                if (below > INVALID_HEIGHT && player->GetPositionZ() - below <= 10.0f)
                    return;
            }

            TC_LOG_DEBUG("scripts", "player_badlands_stories: %s logged in at %.1f %.1f %.1f in Martek's story, set down at the camp",
                player->GetName(), player->GetPositionX(), player->GetPositionY(), player->GetPositionZ());
            SetDownAtCampNow(player, open);
        });
    }
};

void AddSC_badlands_stories()
{
    RegisterCreatureAI(npc_badlands_storyteller);
    RegisterCreatureAI(npc_badlands_tddc_actor);
    new player_badlands_stories();
    RegisterCreatureAI(npc_badlands_theldurin_story);                // THELDURIN
    RegisterSpellScript(spell_badlands_theldurins_fist);             // THELDURIN
    RegisterCreatureAI(npc_badlands_tddc_deathwing);                 // THELDURIN
    RegisterCreatureAI(npc_badlands_lucien_story);                   // LUCIEN
    RegisterSpellScript(spell_badlands_shrink_the_world);            // LUCIEN
    RegisterSpellScript(spell_badlands_search_cloud);                // LUCIEN
    RegisterSpellScript(spell_badlands_summon_the_sun);              // LUCIEN
    RegisterGameObjectAI(go_badlands_tddc_sun);                      // LUCIEN
    RegisterCreatureAI(npc_badlands_martek_story);                   // MARTEK
    RegisterCreatureAI(npc_badlands_tddc_admirer);                   // MARTEK
    RegisterCreatureAI(npc_badlands_tddc_cave_in_trigger);           // MARTEK
    RegisterCreatureAI(npc_badlands_tddc_cave_in_stalker);           // MARTEK
}
