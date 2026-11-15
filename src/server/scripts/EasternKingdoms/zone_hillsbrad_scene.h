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

// Hillsbrad Foothills: the shared scene camera, declared for the Sludge Fields, Southshore and Alterac scene scripts.
//
// A scene is a quest whose accept seats the player in a flying camera vehicle that tours a place while summoned actors play
// a short story, then sets the player down at the quest giver with the quest complete. Five quests use it: No One Here Gets
// Out Alive 28192 (Sludge Fields Camera 47928), Stormpike Rendezvous 28348 (Orkus Camera 48395), Matters of Loyalty 28600
// (Aid of the Frostwolf Camera 48986), March of the Stormpike 28506 (Tarren Mill Camera 48696) and Stormpike Apocalypse 28616
// (Stormpike Apocalypse Camera 49152). Each section derives its camera from npc_hillsbrad_scene_camera.
//
// What each camera needs besides its C++ class (the section coder's SQL):
// - creature_template: VehicleId (a vehicle summon with VehicleId 0 seats nobody), ScriptName.
// - no creature_template_movement row is needed: Creature::UpdateMovementFlags turns a creature's flight off again on every
//   update unless its movement data allows flight (Creature.cpp:919-934; it only leaves units moved by a player alone, and a
//   camera seat does not move the vehicle), so the base's IsSummonedBy gives the camera a flight movement of its own
//   (KeepAloft: Creature::SetFlightMovement, Creature.cpp:3697). That keeps the template's Ground type: standing on the ground
//   the camera has gravity back (a Flight row with Ground 0 would keep it off there too), which makes no difference to a
//   camera that lifts off at once; while it moves, the fly spline carries it.
// - spell_target_position (no effIndex in Legion) of the scene's end spell: the base sets the player down there. Without it
//   the end spell's DEST_DB teleport lands on the player where the camera let go, and the player drops from the sky.
//   Also of the summon spell where it is DEST_DB (89144 and 89971: ImplicitTarget 17; without a row the camera is summoned
//   on the player). The other three summon spells are DEST_CASTER (ImplicitTarget 18). MoP's rows (map 0), none in Legion:
//     28192 summon 89144 (-500.871, 84.7197, 56.0459, 0)      end 89148 (-500.871, 84.7197, 56.0459, 1.50011)
//     28348 summon 89971 (-920, -575, 10, 0.37)               end 89987 (-925.6, -581.6, 1.8, 3.467)
//     28600 summon 91356 (caster)                             end 91358 (371.14, -1000.64, 109.35, 4.7298)
//     28506 summon 90713 (caster)                             end 90711 (-17.96, -922.06, 54.88, 4.7822)
//     28616 summon 91608 (caster)                             end 91607 (-17.96, -922.06, 54.88, 4.7822)
// - the ride aura is already bound to spell_hillsbrad_scene_camera_ride for all five cameras (zone_hillsbrad_scene.cpp).
// - lines: creature_text rows of the speaker (any type: say, yell, emote, whisper) with their BroadcastTextID, sent with
//   TalkToPlayer below so only the scene's player gets them.

#ifndef ZONE_HILLSBRAD_SCENE_H
#define ZONE_HILLSBRAD_SCENE_H

#include "CombatAI.h"
#include "ScriptedCreature.h"
#include <initializer_list>
#include <vector>

enum HillsbradScenes
{
    // The camera's own steps; the scenes number theirs from EVENT_SCENE_FIRST on
    EVENT_CAMERA_WAIT_FOR_RIDER                 = 1,
    EVENT_SCENE_FIRST                           = 10,

    // The camera's lift off the ground; the scenes number their own points from 1
    POINT_CAMERA_LIFT                           = 100
};

// The player's own summon of an entry near the player, or an empty guid. Personal summons of other players (a group member
// playing the same scene at the same spot) are skipped: a nearest-creature search would find theirs too.
ObjectGuid FindOwnSummon(Player* player, uint32 entry, float range = 100.0f);

// Starts a scene from the quest giver's quest accept: the player casts the summon spell, whose ride aura seats the player in
// the camera. If no camera came (the spell failed), the quest is completed at once, so that the chain never stops here (ours).
void StartScene(Player* player, uint32 questId, uint32 cameraEntry, uint32 summonSpellId);

// Plays a scene again for a player whose scene quest is still open and who is not in its camera (logged out, crashed or left
// it), when the player talks to the quest giver: call it from the giver's gossip hello and return its result (true = the
// gossip menu was closed and the scene started). Ours: retail had no replay, its scenes could not be interrupted.
bool ReplayScene(Player* player, uint32 questId, uint32 cameraEntry, uint32 summonSpellId);

// Credits an event quest (SpecialFlags 2, no objectives: the five scene quests) the way a quest completion has to run in
// Legion: AreaExploredOrEventHappens, then what it leaves out. For such a quest Legion's AreaExploredOrEventHappens writes
// QUEST_STATUS_COMPLETE into the status itself (Player.cpp:20768-20773) and then calls CompleteQuest only if CanCompleteQuest
// agrees, which for a non-auto-complete quest whose status is already COMPLETE it never does (Player.cpp:18954-18975: only an
// INCOMPLETE status is checked further). So Player::SetQuestStatus never runs: no SetQuestUpdate (spell_area auras keyed on the
// quest), no phase refresh, no PlayerScript::OnQuestComplete; they only catch up at the next area change. Does nothing unless
// the quest is open.
void CreditSceneQuest(Player* player, uint32 questId);

// The second half of CreditSceneQuest, for a credit something else made: call it right after a spell's QUEST_COMPLETE effect
// (Spell::EffectQuestComplete calls AreaExploredOrEventHappens, SpellEffects.cpp:6748-6750) or any AreaExploredOrEventHappens
// on a quest that was open just before. Runs CompleteQuest when the quest is COMPLETE and AreaExploredOrEventHappens did not
// (CanCompleteQuest false), so it never completes twice; rewards are untouched (CompleteQuest rewards only tracking and task
// quests, which these are not).
void FinishSceneQuestCredit(Player* player, uint32 questId);

// The login set-down's memory, for any vehicle a player can be saved in the air on (the scene cameras use it themselves): a
// player remembered here who logs out and logs back in with the quest still open is put at `spot` (same map only) before
// entering the map. Call RememberSetDown on the player's map thread when the player boards (or is held in the air), and
// ForgetSetDown once the player is safely down; a stale entry is harmless while the quest is closed. In memory only: a server
// shutdown or crash forgets it.
void RememberSetDown(Player* player, uint32 questId, WorldLocation const& spot);
void ForgetSetDown(Player* player);

// Sends one line of the speaker's creature_text group to this player only: the say, yell, emote or whisper as its row says
// (BroadcastText in the player's locale when the row has one), its sound to this player only, its emotes played. Use it for
// every line of a scene instead of Talk: Legion's creature_text has no personal range, and a normal-range line goes to every
// player in range and in phase (CreatureTextMgr -> Trinity::PlayerDistWorker, GridNotifiers.h:589-594, which does not ask
// whether the listener sees the speaker), so a personal actor's say would be heard by everyone around.
void TalkToPlayer(Creature* speaker, uint8 group, Player* player);

// Keeps a creature aloft while a script flies it (a camera, an actor flown through the air): gives it a flight movement of its
// own (Creature::SetFlightMovement: gravity off whenever it is off the ground) and turns flight on now. Without it, or a Flight
// row in creature_template_movement, Creature::UpdateMovementFlags turns the scripted flight off on its next update
// (Creature.cpp:931-934) and the creature falls after each fly spline. The camera calls it for itself in IsSummonedBy.
void KeepAloft(Creature* creature);

// Holds the player in the air (gravity off, sent to the client even if the server already has the flag).
void HoldInAir(Player* player);

// Gives the player their gravity back: the enable is sent to the client even when the server's MOVEMENTFLAG_DISABLE_GRAVITY
// is already gone. Unit::SetDisableGravity(false) returns early without the flag, and the player's own movement packets
// replace the server's flags (MovementHandler.cpp: mover->m_movementInfo = movementInfo), so a packet sent before the client
// took the hold clears the flag and a plain restore sent nothing: the player kept the hold (no jumping, walking down a slope
// keeps the height). Does nothing for a player on a vehicle, on a taxi or flying.
void RestoreGravity(Player* player);

// RestoreGravity 100 ms from now and again 1.5 s from now (after a teleport cast in the player's own update, which only goes
// out at the end of it, and once more for a late movement packet). For any scripted set-down that held the player in the air.
void ScheduleGravityRestore(Player* player);

// The scene cameras. Summoned on the player by the scene's summon spell, whose ride aura seats the player (hidden by
// spell_hillsbrad_scene_camera_ride; with the scene's phase id). The camera waits for its rider, plays the scene, then lets
// the player out and casts the end spell on the player: it puts the player back at the quest giver and completes the quest.
// Getting out early ends the scene the same way (the end spells are named Cancel Cinematic), so the quest is never left open
// by a scene that went wrong.
//
// Derive from it, pass the quest, the end spell and the speed rate to the constructor, and override:
// - Start(player): the rider is seated, the scene begins (schedule your first event in _events, from EVENT_SCENE_FIRST on).
// - SceneEvent(eventId, player): one of your events is due. Call Finish() at the end of the scene.
// - Arrived(pointId, player): a FlyPath/FlyCurve (or the lift, POINT_CAMERA_LIFT) arrived.
// - IsSummonedBy(summoner): call the base first. Set _liftHeight (and _returnHook) in your constructor.
// Don't override UpdateAI, PassengerBoarded or MovementInform without calling the base.
class npc_hillsbrad_scene_camera : public VehicleAI
{
public:
    npc_hillsbrad_scene_camera(Creature* creature, uint32 questId, uint32 endSpellId, float speedRate);

    // Keeps the summoner as the rider, makes the camera passive, unselectable and flying at the given speed rate (KeepAloft),
    // starts waiting for the rider and lifts the camera _liftHeight yd straight up.
    void IsSummonedBy(Unit* summoner) override;

    // The rider got out (apply false), also before the scene started: Finish. A seat change (ChangeRiderSeat) is no exit.
    void PassengerBoarded(Unit* passenger, int8 seatId, bool apply) override;

    // Hands each arrival of the camera's own movement to Arrived.
    void MovementInform(uint32 type, uint32 pointId) override;

    // Waits for the rider (5 s: the boarding is asynchronous in Legion), then runs the scene's events. A rider no longer on
    // the camera ends it with Finish; a rider never seated has the quest completed anyway (Finish), the ride aura's hiding and
    // phase taken off; a rider no longer on the map (far teleport) only despawns the camera and its actors. A rider who logs out
    // leaves the vehicle in Unit::RemoveFromWorld (Unit.cpp:17535): PassengerBoarded -> Finish, whose end-spell lambda lives on
    // the departing player and never runs (the save came before), so the quest stays open and the giver replays the scene.
    void UpdateAI(uint32 diff) override;

    // The scene's quest and end spell (for the login set-down)
    uint32 GetSceneQuestId() const { return _questId; }
    uint32 GetSceneEndSpellId() const { return _endSpellId; }

protected:
    typedef void (*ReturnHook)(Player*);

    virtual void Start(Player* player) = 0;
    virtual void SceneEvent(uint32 /*eventId*/, Player* /*player*/) { }
    virtual void Arrived(uint32 /*pointId*/, Player* /*player*/) { }

    // Flies the camera from where it is through the given points (MoveSmoothFlyPath: the client runs one smooth spline at
    // the camera's flight speed); Arrived(pointId) at the last one.
    void FlyPath(uint32 pointId, std::initializer_list<Position> points);

    // Flies the camera from where it is along one curve that rounds off the corners of the given points (a clamped uniform
    // cubic B-spline: it starts here, ends on the last point and passes inside the others), sent as points `step` yards
    // apart. The client runs a smooth spline at an even pace per segment and turns the vehicle along it, so a spline through
    // a few far-apart, unevenly spaced points speeds up and slows down at every point where the spacing changes and swings
    // round each corner; evenly spaced points on a curve without corners fly at one speed and turn steadily. Where the view
    // looks is up to the seat's CameraMode: a mode locked on a world point stays on that point whichever way the vehicle
    // turns. Arrived(pointId) at the last corner.
    void FlyCurve(uint32 pointId, std::initializer_list<Position> corners, float step);

    // Turns the camera to face a point.
    void FaceTo(float x, float y);

    // Moves the rider to another seat of the camera, whose CameraMode the client then uses. In Legion the change is
    // asynchronous: Unit::ChangeSeat takes the rider off the seat at once (PassengerBoarded apply false) and seats them
    // again on the next update of the player (VehicleJoinEvent, PassengerBoarded apply true); in between the rider has no
    // vehicle at all. The camera treats that gap as no exit, for up to 3 s.
    void ChangeRiderSeat(Player* player, int8 seatId);

    // An actor of the scene: a personal summon of the rider (only the rider sees it), passive, immune, without npc flags,
    // despawned at the end of the scene. Give the actor's template ScriptName npc_hillsbrad_scene_actor (or an AI of yours
    // that stays out of fights). An actor you fly through the air needs KeepAloft(actor) first, or it falls back down.
    Creature* SummonActor(uint32 entry, Position const& pos);

    // An actor (or any creature on the camera's map) by guid, or nullptr.
    Creature* GetActor(ObjectGuid const& guid) const;

    // Takes the ride aura (the summon spell's effect value) off the player: the hiding and the scene's phase id.
    void RemoveRideAura(Player* player);

    // Despawns every actor SummonActor made.
    void DespawnActors();

    // One line of a speaker's creature_text group to the rider only (TalkToPlayer).
    void SceneTalk(Creature* speaker, uint8 group);

    // Ends the scene: lets the player out, then 300 ms later casts the end spell (the teleport to the quest giver and the
    // quest credit) once getting off is over. The client only gives the player back their own view once it has played the
    // exit's jump: a teleport sent in the same tick (the end spell cast on the player still in the seat: Player::TeleportTo
    // exits the vehicle and teleports at once) cut the jump off and left the view stuck at the camera's last spot (MoP). Until
    // the teleport the player hovers where the camera let go (HoldInAir; getting off gives gravity back, and the player fell
    // until the teleport came). Not rooted: rooting stops the exit's jump with a stop spline in the same tick. If the end
    // spell fails, the player is sent to its spot directly rather than dropped; if it could not complete the quest, the
    // quest is credited directly. Then the return hook, then the gravity back (ScheduleGravityRestore). A player who got out
    // early is not held. Despawns the actors now and the camera 500 ms later.
    void Finish();

    // Runs the hook once the end spell's teleport is over and the player is at its spot (within 10 yd). The teleport cast in
    // Finish is only stored then (delayed to the end of the player's update) and done when the client acknowledges it, so the
    // check repeats every 250 ms, `tries` times at most. A player who never arrives misses the hook.
    static void RunReturnHook(Player* player, ReturnHook hook, uint32 endSpellId, uint32 tries);

    EventMap _events;
    ObjectGuid _playerGUID;
    ReturnHook _returnHook = nullptr;   // run after the set-down (e.g. a line of the quest giver), or nullptr
    float _liftHeight = 0.0f;           // how far the camera rises straight up when summoned (its spot is on the ground)

private:
    std::vector<ObjectGuid> _actorGUIDs;
    uint32 _questId;
    uint32 _endSpellId;
    float _speedRate;
    uint32 _boardTries;
    uint32 _seatChangeTimer;
    bool _started;
    bool _done;
    bool _changingSeat;
    bool _riderLeft;
};

// A passive actor of a scene: the camera moves and speaks for it. It never attacks and never notices anyone.
// Drek'thar's Wheelchair 48971 (Matters of Loyalty) wants its two wheel passengers turned a quarter outwards (MoP's
// GetPassengerEnterPosition); Legion has no such hook yet (core coder K's passenger facing change would add one). Until then
// the wheels board facing forward (cosmetic); the override belongs in the Stormpike section's wheelchair class once the hook
// exists.
struct npc_hillsbrad_scene_actor : public ScriptedAI
{
    explicit npc_hillsbrad_scene_actor(Creature* creature) : ScriptedAI(creature) { }

    void AttackStart(Unit* /*who*/) override { }
    void MoveInLineOfSight(Unit* /*who*/) override { }
    void UpdateAI(uint32 /*diff*/) override { }
};

#endif // ZONE_HILLSBRAD_SCENE_H
