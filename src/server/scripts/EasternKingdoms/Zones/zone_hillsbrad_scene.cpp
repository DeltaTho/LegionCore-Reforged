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

// Hillsbrad Foothills: the shared scene camera (camera vehicle base, ride aura, set-down after a logout mid-scene).
//
// Sourced (MoP's research, 5.4.8 data and 7.3.5 DB2): the summon spells seat the player through their ride auras, which
// carry quest invisibility 4 and the scene's phase id; the end spells (Cancel Cinematic) teleport the player and complete the
// quest. Ours (as on MoP, where the user played every scene): every timing, the hover until the set-down, the replay, the
// fallbacks when a camera or a spell fails, and the server-side hiding of the rider. None of it was sniffed.

#include "ScriptMgr.h"
#include "ScriptedCreature.h"
#include "ScriptedGossip.h"
#include "CombatAI.h"
#include "Player.h"
#include "Vehicle.h"
#include "TemporarySummon.h"
#include "SpellMgr.h"
#include "SpellInfo.h"
#include "SpellScript.h"
#include "ObjectAccessor.h"
#include "CreatureTextMgr.h"
#include "ChatPackets.h"
#include "DB2Stores.h"
#include "WorldSession.h"
#include "Containers.h"
#include <algorithm>
#include "zone_hillsbrad_scene.h"
#include <mutex>
#include <unordered_map>

// The login set-down's memory (see player_hillsbrad_scene_logout below)
static void RememberSceneSetDown(Player* player, uint32 questId, uint32 endSpellId);
static void ForgetSceneSetDown(Player* player);

ObjectGuid FindOwnSummon(Player* player, uint32 entry, float range /*= 100.0f*/)
{
    std::list<Creature*> creatures;
    player->GetCreatureListWithEntryInGrid(creatures, entry, range);
    for (Creature* creature : creatures)
        if (creature->IsAlive() && creature->isSummon() && creature->ToTempSummon()->GetSummonerGUID() == player->GetGUID())
            return creature->GetGUID();
    return ObjectGuid::Empty;
}

void CreditSceneQuest(Player* player, uint32 questId)
{
    if (player->GetQuestStatus(questId) != QUEST_STATUS_INCOMPLETE)
        return;

    player->AreaExploredOrEventHappens(questId);
}

void StartScene(Player* player, uint32 questId, uint32 cameraEntry, uint32 summonSpellId)
{
    player->CastSpell(player, summonSpellId, true);
    if (FindOwnSummon(player, cameraEntry, 50.0f).IsEmpty() && player->GetQuestStatus(questId) == QUEST_STATUS_INCOMPLETE)
    {
        TC_LOG_ERROR("scripts", "StartScene: %s got no camera %u from spell %u, quest %u completed without its scene",
            player->GetName(), cameraEntry, summonSpellId, questId);
        CreditSceneQuest(player, questId);
    }
}

bool ReplayScene(Player* player, uint32 questId, uint32 cameraEntry, uint32 summonSpellId)
{
    if (player->GetQuestStatus(questId) != QUEST_STATUS_INCOMPLETE || player->GetVehicle())
        return false;

    if (!FindOwnSummon(player, cameraEntry, 200.0f).IsEmpty())
        return false;

    player->PlayerTalkClass->SendCloseGossip();
    StartScene(player, questId, cameraEntry, summonSpellId);
    return true;
}

// Delivered as CreatureTextMgr::SendText would (CreatureTextMgr.cpp:378-447), to one player: the line picked by probability; the
// text from the BroadcastText in the player's locale (speaker's gender), else creature_text_locale, else the row's text; the
// BroadcastText's sound for the display's gender, else the row's sound; the BroadcastText's emotes (with their delays), else the
// row's emote. Unlike SendText it does not avoid repeating a line of the group (that state is CreatureTextMgr's own).
void TalkToPlayer(Creature* speaker, uint8 group, Player* player)
{
    if (!speaker || !player || !player->IsInWorld() || !player->GetSession())
        return;

    // FindTextGroup, not GetTextGroup: that one serves the timer chatter and returns a group only if a row has a MinTimer
    CreatureTextGroup const* texts = sCreatureTextMgr->FindTextGroup(speaker->GetEntry(), group);
    if (!texts || texts->empty())
    {
        TC_LOG_ERROR("scripts", "TalkToPlayer: creature %u has no creature_text group %u", speaker->GetEntry(), uint32(group));
        return;
    }

    CreatureTextEntry const& text = *Trinity::Containers::SelectRandomWeightedContainerElement(*texts, [](CreatureTextEntry const& t) -> double
    {
        return t.probability;
    });
    BroadcastTextEntry const* broadcastText = text.BroadcastTextID ? sBroadcastTextStore.LookupEntry(text.BroadcastTextID) : nullptr;
    LocaleConstant locale = player->GetSession()->GetSessionDbLocaleIndex();

    std::string message = text.text;
    if (broadcastText)
        message = DB2Manager::GetBroadcastTextValue(broadcastText, locale, speaker->getGender());
    else if (std::vector<std::string> const* localeTexts = sCreatureTextMgr->GetLocaleTexts(text.creatureId, text.group, text.dbId))
        if (size_t(locale) < localeTexts->size() && !(*localeTexts)[locale].empty())
            message = (*localeTexts)[locale];

    Language language = broadcastText ? Language(broadcastText->LanguageID) : text.lang;

    WorldPackets::Chat::Chat chat;
    chat.Initialize(text.type, language, speaker, player, message, 0, "", locale);
    player->SendDirectMessage(chat.Write());

    uint32 sound = text.sound;
    if (broadcastText)
    {
        uint8 voice = GENDER_NONE;
        if (CreatureDisplayInfoEntry const* display = sCreatureDisplayInfoStore.LookupEntry(speaker->GetDisplayId()))
            voice = display->Gender;
        if (voice == GENDER_NONE)
            voice = speaker->getGender();

        if (uint32 broadcastSound = uint32(broadcastText->SoundEntriesID[voice == GENDER_FEMALE ? 1 : 0]))
            sound = broadcastSound;
    }
    if (sound)
        speaker->PlayDirectSound(sound, player);

    // The gesture is seen by whoever sees the speaker: for a personal actor, the rider alone
    bool emoted = false;
    if (broadcastText)
    {
        if (broadcastText->EmotesID)
            speaker->HandleEmoteCommand(broadcastText->EmotesID);

        for (uint8 i = 0; i < 3; ++i)
        {
            uint32 emote = broadcastText->EmoteID[i];
            if (!emote)
                continue;

            emoted = true;
            if (!broadcastText->EmoteDelay[i])
                speaker->HandleEmoteCommand(emote);
            else
                speaker->AddDelayedEvent(broadcastText->EmoteDelay[i], [speaker, emote]()
                {
                    speaker->HandleEmoteCommand(emote);
                });
        }
    }

    if (!emoted && text.emote)
        speaker->HandleEmoteCommand(text.emote);
}

void KeepAloft(Creature* creature)
{
    creature->SetFlightMovement(CreatureFlightMovementType::DisableGravity);
    creature->SetCanFly(true);
    creature->SetDisableGravity(true);
}

void HoldInAir(Player* player)
{
    if (player->IsLevitating())
        player->RemoveUnitMovementFlag(MOVEMENTFLAG_DISABLE_GRAVITY);
    player->SetDisableGravity(true);
}

void RestoreGravity(Player* player)
{
    if (!player->IsInWorld() || player->GetVehicle() || player->isInFlight() || player->HasAuraType(SPELL_AURA_FLY)
        || player->HasAuraType(SPELL_AURA_MOD_INCREASE_MOUNTED_FLIGHT_SPEED))
        return;

    if (!player->IsLevitating())
    {
        TC_LOG_DEBUG("scripts", "RestoreGravity: %s had no MOVEMENTFLAG_DISABLE_GRAVITY left on the server, sending the gravity enable anyway",
            player->GetName());
        player->AddUnitMovementFlag(MOVEMENTFLAG_DISABLE_GRAVITY);
    }

    player->SetDisableGravity(false);
}

void ScheduleGravityRestore(Player* player)
{
    for (uint32 delay : { 100, 1500 })
        player->AddDelayedEvent(delay, [player]()
        {
            RestoreGravity(player);
        });
}

npc_hillsbrad_scene_camera::npc_hillsbrad_scene_camera(Creature* creature, uint32 questId, uint32 endSpellId, float speedRate) :
    VehicleAI(creature), _questId(questId), _endSpellId(endSpellId), _speedRate(speedRate), _boardTries(0), _seatChangeTimer(0),
    _started(false), _done(false), _changingSeat(false), _riderLeft(false), _heldInAir(false) { }

void npc_hillsbrad_scene_camera::IsSummonedBy(Unit* summoner)
{
    if (Player* player = summoner->ToPlayer())
        _playerGUID = player->GetGUID();

    me->SetReactState(REACT_PASSIVE);
    me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC | UNIT_FLAG_NOT_SELECTABLE);
    KeepAloft(me);
    me->SetSpeed(MOVE_RUN, _speedRate);
    me->SetSpeed(MOVE_FLIGHT, _speedRate);

    _events.ScheduleEvent(EVENT_CAMERA_WAIT_FOR_RIDER, 500ms);

    // The summon spot is on the ground: the view would start under it where the ground rises
    if (_liftHeight > 0.0f)
        FlyPath(POINT_CAMERA_LIFT, { { me->GetPositionX(), me->GetPositionY(), me->GetPositionZ() + _liftHeight } });
}

void npc_hillsbrad_scene_camera::PassengerBoarded(Unit* passenger, int8 /*seatId*/, bool apply)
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
            if (Player* player = passenger->ToPlayer())
                ForgetSceneSetDown(player);
        }
        return;
    }

    if (_changingSeat)
        return;

    // The player got out early, also before the scene started: Finish sets the player down at the quest giver. Called from
    // Vehicle::RemovePassenger while the rider's vehicle is still set (Unit::_ExitVehicle clears it after): Finish must not
    // see a rider still seated and exit them again
    if (!_done)
    {
        _riderLeft = true;
        Finish();
    }
}

void npc_hillsbrad_scene_camera::MovementInform(uint32 type, uint32 pointId)
{
    if (type != EFFECT_MOTION_TYPE && type != POINT_MOTION_TYPE)
        return;

    if (_done)
        return;

    if (Player* player = ObjectAccessor::GetPlayer(*me, _playerGUID))
        Arrived(pointId, player);
}

void npc_hillsbrad_scene_camera::UpdateAI(uint32 diff)
{
    VehicleAI::UpdateAI(diff);

    if (_done)
        return;

    Player* player = ObjectAccessor::GetPlayer(*me, _playerGUID);
    if (!player || !player->IsInWorld())
    {
        // Logged out: the quest giver plays the scene again (ReplayScene). The camera is a plain personal summon, which
        // Legion does not unsummon with its owner (Unit::RemoveFromWorld only unsummons controlled units and totems)
        _done = true;
        DespawnActors();
        me->DespawnOrUnsummon();
        return;
    }

    if (_changingSeat)
    {
        if (_seatChangeTimer <= diff)
        {
            // The new seat never took the rider (the join event was cancelled): judge by where the rider is now
            TC_LOG_DEBUG("scripts", "npc_hillsbrad_scene_camera: %s was not seated again within 3 s of a seat change", player->GetName());
            _changingSeat = false;
        }
        else
            _seatChangeTimer -= diff;
    }

    if (_started && !_changingSeat && player->GetVehicleBase() != me)
    {
        Finish();
        return;
    }

    _events.Update(diff);
    while (uint32 eventId = _events.ExecuteEvent())
    {
        if (eventId == EVENT_CAMERA_WAIT_FOR_RIDER)
        {
            if (player->GetVehicleBase() == me)
            {
                _started = true;
                Start(player);
            }
            else if (++_boardTries < 10)
                _events.ScheduleEvent(EVENT_CAMERA_WAIT_FOR_RIDER, 500ms);
            else
            {
                // The player never got in: complete the quest anyway (ours), the chain must not stop here. The ride aura's
                // hiding and phase may still be on the player without the seat: take them off. Finish casts the end spell,
                // which sets the player down at the quest giver (where the quest was accepted) and credits the quest, or
                // credits it directly
                TC_LOG_DEBUG("scripts", "npc_hillsbrad_scene_camera: %s never got into camera %u, ending its scene", player->GetName(), me->GetEntry());
                RemoveRideAura(player);
                Finish();
            }
            return;
        }

        SceneEvent(eventId, player);
        if (_done)
            return;
    }
}

void npc_hillsbrad_scene_camera::FlyPath(uint32 pointId, std::initializer_list<Position> points)
{
    std::vector<G3D::Vector3> path;
    path.emplace_back(me->GetPositionX(), me->GetPositionY(), me->GetPositionZ());
    for (Position const& point : points)
        path.emplace_back(point.GetPositionX(), point.GetPositionY(), point.GetPositionZ());

    me->GetMotionMaster()->Clear();
    me->GetMotionMaster()->MoveSmoothFlyPath(pointId, path.data(), path.size());
}

void npc_hillsbrad_scene_camera::FlyCurve(uint32 pointId, std::initializer_list<Position> corners, float step)
{
    Position const here = me->GetPosition();
    std::vector<Position> controls(3, here);
    controls.insert(controls.end(), corners.begin(), corners.end());
    Position const last = controls.back();
    controls.push_back(last);
    controls.push_back(last);

    uint32 const subSteps = 16;
    std::vector<Position> dense;
    dense.push_back(here);
    for (size_t i = 0; i + 3 < controls.size(); ++i)
    {
        Position const& c0 = controls[i];
        Position const& c1 = controls[i + 1];
        Position const& c2 = controls[i + 2];
        Position const& c3 = controls[i + 3];
        for (uint32 k = 1; k <= subSteps; ++k)
        {
            float t = float(k) / subSteps;
            float b0 = (1.0f - t) * (1.0f - t) * (1.0f - t) / 6.0f;
            float b1 = (3.0f * t * t * t - 6.0f * t * t + 4.0f) / 6.0f;
            float b2 = (-3.0f * t * t * t + 3.0f * t * t + 3.0f * t + 1.0f) / 6.0f;
            float b3 = t * t * t / 6.0f;
            dense.emplace_back(
                b0 * c0.GetPositionX() + b1 * c1.GetPositionX() + b2 * c2.GetPositionX() + b3 * c3.GetPositionX(),
                b0 * c0.GetPositionY() + b1 * c1.GetPositionY() + b2 * c2.GetPositionY() + b3 * c3.GetPositionY(),
                b0 * c0.GetPositionZ() + b1 * c1.GetPositionZ() + b2 * c2.GetPositionZ() + b3 * c3.GetPositionZ());
        }
    }

    float length = 0.0f;
    for (size_t i = 0; i + 1 < dense.size(); ++i)
        length += dense[i].GetExactDist(dense[i + 1]);

    size_t const count = std::max<size_t>(1, size_t(std::lround(length / step)));
    float const spacing = length / count;

    std::vector<G3D::Vector3> path;
    path.emplace_back(here.GetPositionX(), here.GetPositionY(), here.GetPositionZ());
    float walked = 0.0f;
    float next = spacing;
    for (size_t i = 0; i + 1 < dense.size(); ++i)
    {
        Position const& a = dense[i];
        Position const& b = dense[i + 1];
        float segment = a.GetExactDist(b);
        while (segment > 0.0f && walked + segment >= next && path.size() < count)
        {
            float f = (next - walked) / segment;
            path.emplace_back(a.GetPositionX() + (b.GetPositionX() - a.GetPositionX()) * f,
                a.GetPositionY() + (b.GetPositionY() - a.GetPositionY()) * f,
                a.GetPositionZ() + (b.GetPositionZ() - a.GetPositionZ()) * f);
            next += spacing;
        }
        walked += segment;
    }
    path.emplace_back(last.GetPositionX(), last.GetPositionY(), last.GetPositionZ());

    me->GetMotionMaster()->Clear();
    me->GetMotionMaster()->MoveSmoothFlyPath(pointId, path.data(), path.size());
}

void npc_hillsbrad_scene_camera::FaceTo(float x, float y)
{
    me->SetFacingTo(me->GetAngle(x, y));
}

void npc_hillsbrad_scene_camera::ChangeRiderSeat(Player* player, int8 seatId)
{
    _changingSeat = true;
    _seatChangeTimer = 3000;

    // The new seat's boarding spline (VehicleJoinEvent) is a ground spline unless the rider has gravity off: the camera seats
    // have no VEHICLE_SEAT_FLAG_DISABLE_GRAVITY, and Legion does not turn it off for a rider otherwise (MoP's AddPassenger did,
    // for every player not in a control seat). From a camera high over the ground, the client then put the rider, and the view
    // that seat's CameraMode builds on the rider, down on the terrain under it (Stormpike Apocalypse, the three stops after a
    // seat change; the first seat is boarded on the ground and was fine). Held in the air for the rest of the ride, as on MoP:
    // Finish gives the gravity back once the player is set down.
    HoldInAir(player);
    _heldInAir = true;

    player->ChangeSeat(seatId);

    // Unit::ChangeSeat returned without taking the rider off (same seat, no such seat, seat taken): nothing to wait for
    if (player->GetVehicle())
        _changingSeat = false;
    else
    {
        // Until the join event seats the rider again (the player's next update) the rider has no vehicle, and a logout in
        // that gap (sessions are updated between map ticks) would find no camera in OnLogout and save them in the air:
        // remember them now, forgotten once seated again (PassengerBoarded)
        RememberSceneSetDown(player, _questId, _endSpellId);
    }

    // Vehicle::RemovePassenger casts Parachute on a rider with MOVEMENTFLAG_FLYING; nobody got out
    player->RemoveAurasDueToSpell(VEHICLE_SPELL_PARACHUTE);
}

Creature* npc_hillsbrad_scene_camera::SummonActor(uint32 entry, Position const& pos)
{
    Creature* actor = me->SummonCreature(entry, pos, TEMPSUMMON_MANUAL_DESPAWN, 0, 0, _playerGUID);
    if (!actor)
        return nullptr;

    actor->SetReactState(REACT_PASSIVE);
    actor->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);
    actor->SetUInt32Value(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_NONE);
    actor->SetUInt32Value(UNIT_FIELD_NPC_FLAGS2, 0);
    actor->SetHomePosition(pos);
    _actorGUIDs.push_back(actor->GetGUID());
    return actor;
}

Creature* npc_hillsbrad_scene_camera::GetActor(ObjectGuid const& guid) const
{
    return ObjectAccessor::GetCreature(*me, guid);
}

void npc_hillsbrad_scene_camera::RemoveRideAura(Player* player)
{
    if (SpellInfo const* summon = sSpellMgr->GetSpellInfo(me->GetUInt32Value(UNIT_FIELD_CREATED_BY_SPELL)))
        if (uint32 ride = uint32(summon->Effects[EFFECT_0]->CalcValue()))
            player->RemoveAurasDueToSpell(ride);
}

void npc_hillsbrad_scene_camera::DespawnActors()
{
    for (ObjectGuid const& guid : _actorGUIDs)
        if (Creature* actor = ObjectAccessor::GetCreature(*me, guid))
            actor->DespawnOrUnsummon();
    _actorGUIDs.clear();
}

void npc_hillsbrad_scene_camera::SceneTalk(Creature* speaker, uint8 group)
{
    if (Player* player = ObjectAccessor::GetPlayer(*me, _playerGUID))
        TalkToPlayer(speaker, group, player);
}

void npc_hillsbrad_scene_camera::Finish()
{
    if (_done)
        return;

    _done = true;
    _events.Reset();
    DespawnActors();

    if (Player* player = ObjectAccessor::GetPlayer(*me, _playerGUID))
    {
        bool const seated = !_riderLeft && player->GetVehicleBase() == me;

        // Between the two halves of a seat change the rider has no vehicle but a join event pending on this camera, which
        // would seat them again in a camera about to despawn (and drop them from it): take the ride aura off the camera, which
        // cancels the pending join (HandleAuraControlVehicle -> RemovePendingEventsForPassenger) and the rider's part of it
        bool const switching = !seated && _changingSeat;
        _changingSeat = false;

        // A rider who got out early after a seat change has gravity off too (ChangeRiderSeat): set down like a seated one
        bool const hover = seated || switching || _heldInAir;
        if (seated)
            player->ExitVehicle();
        else if (switching)
            me->RemoveAurasByType(SPELL_AURA_CONTROL_VEHICLE, _playerGUID);

        // Vehicle::RemovePassenger casts Parachute on a rider with gravity off: the set-down below is no fall
        if (_heldInAir)
            player->RemoveAurasDueToSpell(VEHICLE_SPELL_PARACHUTE);

        if (hover)
        {
            HoldInAir(player);

            // Until the end spell has set the player down, a logout leaves them saved in the air (the lambda below dies with
            // them): the login set-down takes them to the giver then
            RememberSceneSetDown(player, _questId, _endSpellId);
        }

        uint32 questId = _questId;
        uint32 endSpellId = _endSpellId;
        ReturnHook hook = _returnHook;
        player->AddDelayedEvent(300, [player, questId, endSpellId, hook, hover]()
        {
            if (!player->IsInWorld())
                return;

            bool const wasOpen = player->GetQuestStatus(questId) == QUEST_STATUS_INCOMPLETE;
            if (!player->GetVehicle())
                player->CastSpell(player, endSpellId, true);

            if (hover && !player->GetVehicle() && !player->IsBeingTeleported())
                if (SpellTargetPosition const* dest = sSpellMgr->GetSpellTargetPosition(endSpellId))
                    if (dest->target_mapId == player->GetMapId())
                        player->NearTeleportTo(dest->target_X, dest->target_Y, dest->target_Z, dest->target_Orientation);

            // The end spell's QUEST_COMPLETE, done directly if the spell could not hit (still on a vehicle, spell failed)
            if (wasOpen && player->GetQuestStatus(questId) == QUEST_STATUS_INCOMPLETE)
                player->AreaExploredOrEventHappens(questId);

            if (hook)
                RunReturnHook(player, hook, endSpellId, 20);

            // Once set down: the teleport cast in the player's own update only goes out at the end of it
            if (hover)
            {
                ForgetSceneSetDown(player);
                ScheduleGravityRestore(player);
            }
        });
    }

    me->DespawnOrUnsummon(500);
}

void npc_hillsbrad_scene_camera::RunReturnHook(Player* player, ReturnHook hook, uint32 endSpellId, uint32 tries)
{
    player->AddDelayedEvent(250, [player, hook, endSpellId, tries]()
    {
        if (!player->IsInWorld())
            return;

        SpellTargetPosition const* dest = sSpellMgr->GetSpellTargetPosition(endSpellId);
        if (!player->IsBeingTeleported() && (!dest || player->GetExactDist2d(dest->target_X, dest->target_Y) < 10.0f))
            hook(player);
        else if (tries > 1)
            RunReturnHook(player, hook, endSpellId, tries - 1);
    });
}

// 89149 Sludge Field Camera, 89970 Orkus Camera, 90714 Tarren Mill Camera, 91354 Aid of the Frostwolf Camera, 91609 Stormpike
// Apocalypse Camera: the ride auras of the five scene cameras. Besides seating the player (effect 0, on the camera) they make the
// rider invisible with quest invisibility 4 (effect 1) and give the scene's phase id (effect 2: 326, 343, 355, 357, 364).
// In Legion, as on MoP, an invisible unit only sees the units that detect its invisibility (WorldObject::CanDetectInvisibilityOf,
// Object.cpp ~2585: the viewer's own invisibility flags must be detected by the object), and nothing in the world detects type 4,
// so the rider would see no creature at all during the tour, the scene's own actors included. The invisibility is not applied;
// the rider is hidden from everyone else the server-side way instead (as a GM is, WorldObject::SetVisible), which leaves the
// rider's own sight alone. Ours: as with the invisibility, other players and creatures do not see the rider; unlike it, group
// members do not either.
// The phase id comes in through PhaseMgr, which applies it on the player's next update (Recalculate -> SetPhaseId) without
// refreshing what the player sees (SetPhaseId ignores its update argument; a phase mask change refreshes only a visible player,
// PhaseMgr.cpp:323): the script asks for a refresh after it, which Player::Update runs after the phase recalculation, so the
// scene phase's own spawns appear at once and not only once the camera has moved on.
// None of these auras is saved at logout: every spell with a CONTROL_VEHICLE effect gets SPELL_ATTR0_CU_CANT_BE_SAVED_IN_DB
// (SpellMgr.cpp:8378-8379), and the attribute is the spell's, so it covers the rider's part (effects 1 and 2) as well.
class spell_hillsbrad_scene_camera_ride : public AuraScript
{
    PrepareAuraScript(spell_hillsbrad_scene_camera_ride);

    void HandleApply(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        PreventDefaultAction();

        Player* player = GetTarget()->ToPlayer();
        if (!player || !player->IsVisible())
            return;

        _hidden = true;
        player->SetVisible(false);
    }

    void RefreshSight(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        if (Player* player = GetTarget()->ToPlayer())
            player->NeedUpdateVisibility = true;
    }

    void HandleRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        PreventDefaultAction();

        if (!_hidden)
            return;

        _hidden = false;
        GetTarget()->SetVisible(true);
    }

    void Register() override
    {
        OnEffectApply += AuraEffectApplyFn(spell_hillsbrad_scene_camera_ride::HandleApply, EFFECT_1, SPELL_AURA_MOD_INVISIBILITY, AURA_EFFECT_HANDLE_CHANGE_AMOUNT_SEND_FOR_CLIENT_MASK);
        AfterEffectApply += AuraEffectApplyFn(spell_hillsbrad_scene_camera_ride::RefreshSight, EFFECT_2, SPELL_AURA_PHASE, AURA_EFFECT_HANDLE_REAL);
        OnEffectRemove += AuraEffectRemoveFn(spell_hillsbrad_scene_camera_ride::HandleRemove, EFFECT_1, SPELL_AURA_MOD_INVISIBILITY, AURA_EFFECT_HANDLE_CHANGE_AMOUNT_SEND_FOR_CLIENT_MASK);
        AfterEffectRemove += AuraEffectRemoveFn(spell_hillsbrad_scene_camera_ride::RefreshSight, EFFECT_2, SPELL_AURA_PHASE, AURA_EFFECT_HANDLE_REAL);
    }

    bool _hidden = false;
};

// 89982, 90749, 91357, 91606 - Despawn All Summons
// Force-cast on the player by the end spells (Cancel Cinematic) of Stormpike Rendezvous 89987, March of the Stormpike 90711,
// Matters of Loyalty 91358 and Stormpike Apocalypse 91607 (effect 2, FORCE_CAST). Effect 0 is a SCRIPT_EFFECT on an area entry
// target (22/7) with no condition in any source (7.3.5 DB2 = 5.4.8; no conditions row in MoP or Legion) and no handler in either
// core, so it hits every unit in its radius and does nothing to them; the camera despawns the actors itself (Finish). The radius
// is 99 yd for 90749 / 91357, none for 89982 (Legion widens it to the caster's visibility range, Spell.cpp ~1049) and 50000 yd
// (index 28) for 91606: at the end of Stormpike Apocalypse that is every unit on the loaded part of the continent. Legion's
// SpellGo carries at most 255 hit targets (SpellCastData::MaxTargets); the 256th threw in the player's update and the player
// was disconnected (smoke 2026-11-28, internal notes smoke-fixes.md Z2; the core now caps the list instead, see
// Spell::UpdateSpellCastDataTargets, but the search would still name every unit on the continent). MoP's SpellGo counted the
// targets in 24 bits (Spell::SendSpellGo) and never overflowed. Ours: the effect hits only what the spell names, the summons of
// the player's own scene: the player's scene camera and the actors that camera summoned.
class spell_hillsbrad_scene_despawn_all_summons : public SpellScript
{
    PrepareSpellScript(spell_hillsbrad_scene_despawn_all_summons);

    // The player's own scene camera, or nullptr
    static Creature const* OwnSceneCamera(Unit const* unit, ObjectGuid const& player)
    {
        Creature const* creature = unit ? unit->ToCreature() : nullptr;
        TempSummon const* summon = creature ? creature->ToTempSummon() : nullptr;
        if (!summon || summon->GetSummonerGUID() != player)
            return nullptr;

        return dynamic_cast<npc_hillsbrad_scene_camera const*>(creature->AI()) ? creature : nullptr;
    }

    void FilterTargets(std::list<WorldObject*>& targets)
    {
        Unit* caster = GetCaster();
        if (!caster)
        {
            targets.clear();
            return;
        }

        ObjectGuid const player = caster->GetGUID();
        targets.remove_if([caster, player](WorldObject* target)
        {
            Creature const* creature = target->ToCreature();
            if (OwnSceneCamera(creature, player))
                return false;

            // An actor: summoned by the player's camera
            TempSummon const* actor = creature ? creature->ToTempSummon() : nullptr;
            if (!actor)
                return true;

            Unit* summoner = ObjectAccessor::GetUnit(*caster, actor->GetSummonerGUID());
            return !OwnSceneCamera(summoner, player);
        });
    }

    void Register() override
    {
        OnObjectAreaTargetSelect += SpellObjectAreaTargetSelectFn(spell_hillsbrad_scene_despawn_all_summons::FilterTargets, EFFECT_0, TARGET_UNIT_SRC_AREA_ENTRY);
    }
};

// A player who logs out (or whose client crashes) in a scene camera is saved at the camera's position: WorldSession::LogoutPlayer
// saves the player (WorldSession.cpp:739) before leaving the map (:784) and never takes them off the vehicle first. That is up
// to 125 yd above a hostile camp, and the player would fall to their death on logging in. Ours, as retail's scenes could not be
// left. Such a player is set down at the scene's end spot, in front of the quest giver who plays it again (ReplayScene).
//
// Who is moved is decided on the player's map thread, where the camera is known: at logout (PlayerScript::OnLogout runs after the
// save and before the vehicle exit, WorldSession.cpp:767) a rider seated in a scene camera, a rider between the two halves of a
// seat change (ChangeRiderSeat) and a rider the camera let out and holds in the air until the end spell (Finish) is remembered
// with the scene's quest and end spell. At login the remembered
// player, the quest still open, is moved to the end spell's spot (spell_target_position) with Relocate in PlayerScript::
// OnLoadFromDB, before the client is told where the player is, so no teleport is needed. That hook runs on the world thread
// while the map runs on its own, so it touches only the player and this list (no grid, no terrain). Nobody standing on the
// ground is ever moved: only a player who really was in a camera. On MoP the same set-down guessed it at login from the quest,
// the distance and the height above the ground and also moved someone who had logged out mid-jump.
//
// The memory lives in the worldserver: a scene interrupted by a server shutdown or crash is not remembered, and that player logs
// in where the camera was (the giver still replays the scene).
//
// To add a scene to the set-down: its quest in the list below (one line).
static uint32 const HillsbradSetDownQuests[] =
{
    28600,  // Matters of Loyalty
    28506,  // March of the Stormpike
    28616,  // Stormpike Apocalypse
    28192,  // No One Here Gets Out Alive (Sludge Fields Camera, end spell 89148)
    28348,  // Stormpike Rendezvous (Orkus Camera, end spell 89987)
};

struct HillsbradSceneSetDown
{
    uint32 QuestId;
    WorldLocation Spot;
};

static std::mutex HillsbradSetDownLock;
static std::unordered_map<ObjectGuid, HillsbradSceneSetDown> HillsbradSetDowns;

void RememberSetDown(Player* player, uint32 questId, WorldLocation const& spot)
{
    if (player->GetQuestStatus(questId) != QUEST_STATUS_INCOMPLETE)
        return;

    std::lock_guard<std::mutex> guard(HillsbradSetDownLock);
    HillsbradSetDowns[player->GetGUID()] = { questId, spot };
}

void ForgetSetDown(Player* player)
{
    std::lock_guard<std::mutex> guard(HillsbradSetDownLock);
    HillsbradSetDowns.erase(player->GetGUID());
}

// A scene camera's rider: listed quests only, set down at the end spell's spot
static void RememberSceneSetDown(Player* player, uint32 questId, uint32 endSpellId)
{
    if (std::find(std::begin(HillsbradSetDownQuests), std::end(HillsbradSetDownQuests), questId) == std::end(HillsbradSetDownQuests))
        return;

    SpellTargetPosition const* dest = sSpellMgr->GetSpellTargetPosition(endSpellId);
    if (!dest)
        return;

    RememberSetDown(player, questId, WorldLocation(dest->target_mapId, dest->target_X, dest->target_Y, dest->target_Z, dest->target_Orientation));
}

static void ForgetSceneSetDown(Player* player)
{
    ForgetSetDown(player);
}

class player_hillsbrad_scene_logout : public PlayerScript
{
public:
    player_hillsbrad_scene_logout() : PlayerScript("player_hillsbrad_scene_logout") { }

    // The player's map thread, after the save, still seated
    void OnLogout(Player* player) override
    {
        Unit* base = player->GetVehicleBase();
        Creature* camera = base ? base->ToCreature() : nullptr;
        if (!camera || !camera->IsAIEnabled)
            return;

        if (npc_hillsbrad_scene_camera const* scene = dynamic_cast<npc_hillsbrad_scene_camera const*>(camera->AI()))
        {
            TC_LOG_DEBUG("scripts", "player_hillsbrad_scene_logout: %s logged out in camera %u, quest %u",
                player->GetName(), camera->GetEntry(), scene->GetSceneQuestId());
            RememberSceneSetDown(player, scene->GetSceneQuestId(), scene->GetSceneEndSpellId());
        }
    }

    // The world thread, before the player is on any map: only the player and the list
    void OnLoadFromDB(Player* player) override
    {
        HillsbradSceneSetDown setDown;
        {
            std::lock_guard<std::mutex> guard(HillsbradSetDownLock);
            auto itr = HillsbradSetDowns.find(player->GetGUID());
            if (itr == HillsbradSetDowns.end())
                return;

            setDown = itr->second;
            HillsbradSetDowns.erase(itr);
        }

        if (!player->IsAlive() || player->GetQuestStatus(setDown.QuestId) != QUEST_STATUS_INCOMPLETE)
            return;

        if (setDown.Spot.GetMapId() != player->GetMapId())
            return;

        TC_LOG_DEBUG("scripts", "player_hillsbrad_scene_logout: %s logged out in the air during quest %u at %.1f %.1f %.1f, setting them down",
            player->GetName(), setDown.QuestId, player->GetPositionX(), player->GetPositionY(), player->GetPositionZ());
        player->Relocate(setDown.Spot.GetPositionX(), setDown.Spot.GetPositionY(), setDown.Spot.GetPositionZ(), setDown.Spot.GetOrientation());
        player->SetFallInformation(0, setDown.Spot.GetPositionZ());
        // LoadFromDB stored the recall position at the camera's spot (Player.cpp:22595)
        player->SaveRecallPosition();
    }
};

void AddSC_hillsbrad_scene()
{
    new player_hillsbrad_scene_logout();
    RegisterCreatureAI(npc_hillsbrad_scene_actor);
    RegisterAuraScript(spell_hillsbrad_scene_camera_ride);
    RegisterSpellScript(spell_hillsbrad_scene_despawn_all_summons);
}
