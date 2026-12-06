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

/* Durotar: Felblood demon form, Thonk's telescopes, the Thunder Ridge lizard haul (the Lazy Peons are in zone_durotar.cpp) */

#include "ScriptMgr.h"
#include "ScriptedCreature.h"
#include "SpellScript.h"
#include "SpellAuras.h"
#include "SpellAuraEffects.h"
#include "CombatAI.h"
#include "Player.h"
#include "QuestData.h"
#include "TemporarySummon.h"
#include "Vehicle.h"
#include <mutex>
#include <set>
#include <vector>

/*######
## The Burning Blade (25232): Felblood demon form
######*/

enum Felblood
{
    SPELL_FELBLOOD                  = 80174,
    SPELL_FEL_INFUSED               = 77647,
    FELBLOOD_STACKS_FOR_DEMON_FORM  = 5
};

// Five Felblood stacks (from any Burning Blade, whichever entry cast them, alive or dying; summed over casters:
// Unit::GetAuraCount) turn the target, player or pet, into a demon: the stacks go and Fel-Infused takes them (transform to
// 41787 Metamorphosis, 5 % health every 3 s, +25 % critical strike, 60 s: DB2). Run from the target's own delayed-event queue
// (Unit::Update), outside the aura code that added the stack.
static void CheckFelInfused(Unit* target)
{
    // Players and what they control (pets) only: the sources speak of the player and his pet
    if (target->GetTypeId() != TYPEID_PLAYER && !target->IsControlledByPlayer())
        return;

    if (!target->IsInWorld() || !target->IsAlive() || target->HasAura(SPELL_FEL_INFUSED))
        return;

    if (target->GetAuraCount(SPELL_FELBLOOD) < FELBLOOD_STACKS_FOR_DEMON_FORM)
        return;

    target->RemoveAurasDueToSpell(SPELL_FELBLOOD);
    target->CastSpell(target, SPELL_FEL_INFUSED, true);
}

// 80174 - Felblood
// Sourced: at five stacks you (and your pet) turn into a demon, gaining critical strike and health regeneration for "a minute"
// (Wowhead 25232 2010-11-24 [+15], 2010-11-25 [+6], 2011-07-10 [+5] and replies on pets; wiki The Burning Blade Notes); "you
// lost all stacks of Felblood" (2011-07-10). The spell is 77647 Fel-Infused, the only spell with that transform, heal and crit;
// no TDB row casts or links it. Ours (as MoP): the check runs whenever a stack is added (a new stack reaches the hook as
// REAPPLY: AuraEffect::ChangeAmount) and on Felblood's own 3 s periodic dummy (effect 2), summing the stacks of every caster.
class spell_durotar_felblood_aura : public AuraScript
{
    PrepareAuraScript(spell_durotar_felblood_aura);

    void ScheduleCheck()
    {
        // The lambda runs from the target's own Unit::Update, so the pointer is valid whenever it runs
        Unit* target = GetTarget();
        target->AddDelayedEvent(1, [target]() -> void { CheckFelInfused(target); });
    }

    void AfterApply(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        ScheduleCheck();
    }

    void HandlePeriodic(AuraEffect const* /*aurEff*/)
    {
        ScheduleCheck();
    }

    void Register() override
    {
        AfterEffectApply += AuraEffectApplyFn(spell_durotar_felblood_aura::AfterApply, EFFECT_2, SPELL_AURA_PERIODIC_DUMMY, AURA_EFFECT_HANDLE_REAL_OR_REAPPLY_MASK);
        OnEffectPeriodic += AuraEffectPeriodicFn(spell_durotar_felblood_aura::HandlePeriodic, EFFECT_2, SPELL_AURA_PERIODIC_DUMMY);
    }
};

// 80174 - Felblood: no Felblood while Fel-Infused ("along with immunity to Felblood", wiki Notes): neither the stack nor its
// fire damage reaches a demon-form target
class spell_durotar_felblood : public SpellScript
{
    PrepareSpellScript(spell_durotar_felblood);

    void FilterTargets(std::list<WorldObject*>& targets)
    {
        targets.remove_if([](WorldObject* target) -> bool
        {
            Unit* unit = target->ToUnit();
            return unit && unit->HasAura(SPELL_FEL_INFUSED);
        });
    }

    void Register() override
    {
        OnObjectAreaTargetSelect += SpellObjectAreaTargetSelectFn(spell_durotar_felblood::FilterTargets, EFFECT_ALL, TARGET_UNIT_SRC_AREA_ENEMY);
    }
};

/*######
## Lost in the Floods (25187): Thonk's telescope views
######*/

enum WatershedTelescope
{
    QUEST_LOST_IN_THE_FLOODS    = 25187,

    SPELL_TELESCOPE_1           = 73741,   // Summon Telescope 01 -> 39320 (Raggaran)
    SPELL_TELESCOPE_2           = 73763,   // Summon Telescope 02 -> 39345 (the flooded hut)
    SPELL_TELESCOPE_3           = 73764,   // Summon Telescope 03 -> 39346 (Misha)
    SPELL_TELESCOPE_4           = 73765,   // Summon Telescope 04 -> 39347 (Zen'Taji)

    POINT_TELESCOPE_VIEW        = 1,

    EVENT_TELESCOPE_BOARDED     = 1,
    EVENT_TELESCOPE_VIEW_END,
    EVENT_TELESCOPE_EXPIRE
};

struct WatershedTelescopeView
{
    uint32 Entry;           // the camera
    uint32 SummonSpell;     // the spell that summons it with the player in its seat
    uint32 Credit;          // the objective's kill credit (Durotar Telescope Quest KC 1-4), storage index = array index
    Position End;           // where the camera stops and holds
    Position Subject;       // what the view looks at
};

// Ours (as MoP 11b2eed9; no source has the flight): the end points are the last points of the four telescope paths MoP had
// (Misha's raised 2.4 yd), the subjects the spawns they frame: Raggaran, Tekla at the flooded hut (309907 in both TDBs), Misha,
// Zen'Taji. The order is quest 25187's objective order (storage index 0-3: 39357 39358 39359 39360).
WatershedTelescopeView const WatershedTelescopeViews[] =
{
    { 39320, SPELL_TELESCOPE_1, 39357, {  60.7847f, -4232.33f, 38.4023f }, {  49.1719f, -4220.28f, 35.3841f } },
    { 39345, SPELL_TELESCOPE_2, 39358, { 555.582f,  -4146.90f, 28.3467f }, { 562.012f,  -4103.38f, 16.8399f } },
    { 39346, SPELL_TELESCOPE_3, 39359, { 721.934f,  -4260.48f, 25.5000f }, { 728.602f,  -4256.38f, 20.0780f } },
    { 39347, SPELL_TELESCOPE_4, 39360, { 349.146f,  -3869.01f, 25.0690f }, { 349.856f,  -3857.87f, 21.1875f } },
};

// Beside Thonk on the tower top, facing him (the point MoP's old SmartAI teleported to)
Position const WatershedTelescopeReturn = { 393.527f, -4581.75f, 76.592f, 4.29f };

// Players inside a view: from the camera's summon until the set-down on the tower has run. A player still listed when he logs
// out was saved where the camera was (WorldSession::LogoutPlayer saves before PlayerScript::OnLogout and before the vehicle
// exit); player_durotar_watershed_telescope then sets him down on the tower at his next login. Written on the map thread (the
// camera's AI, the player's delayed events, OnLogout); a server stop or crash forgets it (the login fallback covers that).
static std::mutex WatershedTelescopeLock;
static std::set<ObjectGuid> WatershedTelescopeRiders;     // in a view or waiting for the set-down
static std::set<ObjectGuid> WatershedTelescopeSetDowns;   // logged out while listed above: set down at the next login

static void RememberTelescopeRider(ObjectGuid const& guid)
{
    std::lock_guard<std::mutex> guard(WatershedTelescopeLock);
    WatershedTelescopeRiders.insert(guid);
}

static bool ForgetTelescopeRider(ObjectGuid const& guid)
{
    std::lock_guard<std::mutex> guard(WatershedTelescopeLock);
    return WatershedTelescopeRiders.erase(guid) != 0;
}

static bool IsWatershedTelescope(uint32 entry)
{
    for (WatershedTelescopeView const& view : WatershedTelescopeViews)
        if (view.Entry == entry)
            return true;
    return false;
}

// Gives the player his gravity back after a set-down that held him in the air: the enable is sent even when the server's flag
// is already gone (the player's own movement packets replace the server's flags), 100 ms and 1.5 s later (as Badlands' and
// Hillsbrad's set-downs)
static void ScheduleTelescopeGravityRestore(Player* player)
{
    for (uint32 delay : { 100, 1500 })
        player->AddDelayedEvent(delay, [player]() -> void
        {
            if (!player->IsInWorld() || player->GetVehicle() || player->isInFlight() || player->HasAuraType(SPELL_AURA_FLY)
                || player->HasAuraType(SPELL_AURA_MOD_INCREASE_MOUNTED_FLIGHT_SPEED))
                return;

            if (!player->IsLevitating())
                player->AddUnitMovementFlag(MOVEMENTFLAG_DISABLE_GRAVITY);
            player->SetDisableGravity(false);
        });
}

static void TeleportToTelescopeReturn(Player* player)
{
    player->SetFallInformation(0, WatershedTelescopeReturn.GetPositionZ());
    player->NearTeleportTo(WatershedTelescopeReturn);
}

// 73817 - Thonk's Spyglass
// Legion's hotfixes_legion spell_effect 73821 (UWOW) makes the spell's only effect (index 1) a summon of "VO Bunny" 734360,
// whose SmartAI credits all four survivors at once with no view. That summon is prevented; each use instead shows the next
// survivor not yet found (73741 / 73763 / 73764 / 73765 summon that view's camera, which seats the player). Nothing while the
// player is on a vehicle: a second view never starts from inside the first. The spell focus (Thonk Spell Focus 203084 on the
// tower top, focus 1657) keeps the item usable only there, as before.
class spell_durotar_thonks_spyglass : public SpellScript
{
    PrepareSpellScript(spell_durotar_thonks_spyglass);

    void PreventBunny(SpellEffIndex effIndex)
    {
        PreventHitDefaultEffect(effIndex);
    }

    void HandleAfterCast()
    {
        Player* player = GetCaster() ? GetCaster()->ToPlayer() : nullptr;
        if (!player || player->GetVehicle() || player->GetQuestStatus(QUEST_LOST_IN_THE_FLOODS) != QUEST_STATUS_INCOMPLETE)
            return;

        Quest const* quest = sQuestDataStore->GetQuestTemplate(QUEST_LOST_IN_THE_FLOODS);
        if (!quest)
            return;

        for (uint8 i = 0; i < 4; ++i)
            if (player->GetQuestObjectiveData(quest, i) < 1)
            {
                player->CastSpell(player, WatershedTelescopeViews[i].SummonSpell, true);
                return;
            }
    }

    void Register() override
    {
        OnEffectHit += SpellEffectFn(spell_durotar_thonks_spyglass::PreventBunny, EFFECT_1, SPELL_EFFECT_SUMMON);
        AfterCast += SpellCastFn(spell_durotar_thonks_spyglass::HandleAfterCast);
    }
};

// 39320, 39345, 39346, 39347 - Durotar Watershed Telescope 01-04
// Sourced: each use of the spyglass on the tower top plays a short camera view, letterboxed, without the character, of one
// survivor; nothing is said; credit only for a view watched to the end ("It wont count if you skip the cinematic!", Wowhead
// 2010-11-06 [+91]; wiki Notes); summon spell, vehicle 686 and seat 7622 (hidden passenger, no control, can leave) from the
// DB2; after the view the player is back on the tower ("sit tight ... while still up by Thonk", 2011-11-12).
// Ours (as MoP 11b2eed9): one smooth curve from the summon spot (the TDBs' spell_target_position at the tower top, _34)
// towards the survivor, a few yards up at first and down to the end point, at flight rate 6 (about 42 yd/s), then a 10 s hold
// facing the survivor, then back on the tower beside Thonk. The end of the view credits (only then, only while seated); leaving
// early, death, the camera going away or the 60 s safety end set the player down on the tower without credit. Getting off and
// the teleport are never in the same tick: the seated player is let out and held with gravity off, the teleport follows 300 ms
// later, gravity comes back after it. The camera is the summoner's own: a second player gets one of his own.
struct npc_durotar_watershed_telescope : public VehicleAI
{
    npc_durotar_watershed_telescope(Creature* creature) : VehicleAI(creature), _view(nullptr), _boardTries(0), _started(false), _done(false) { }

    void IsSummonedBy(Unit* summoner) override
    {
        for (WatershedTelescopeView const& view : WatershedTelescopeViews)
            if (view.Entry == me->GetEntry())
                _view = &view;

        Player* player = summoner ? summoner->ToPlayer() : nullptr;
        if (!player || !_view)
        {
            _done = true;
            me->DespawnOrUnsummon();
            return;
        }

        _playerGUID = player->GetGUID();
        RememberTelescopeRider(_playerGUID);

        me->SetReactState(REACT_PASSIVE);
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC | UNIT_FLAG_NOT_SELECTABLE);
        me->SetCanFly(true);
        me->SetDisableGravity(true);
        me->SetSpeed(MOVE_RUN, 6.0f);
        me->SetSpeed(MOVE_FLIGHT, 6.0f);

        _events.ScheduleEvent(EVENT_TELESCOPE_BOARDED, 250);
        _events.ScheduleEvent(EVENT_TELESCOPE_EXPIRE, 60000);
    }

    void EnterEvadeMode() override { }

    void PassengerBoarded(Unit* passenger, int8 /*seatId*/, bool apply) override
    {
        if (apply || _done || passenger->GetGUID() != _playerGUID)
            return;

        Player* player = passenger->ToPlayer();
        if (!player)
            return;

        // Logging out (CleanupsBeforeDelete empties the seat after OnLogout recorded the set-down): nothing to do here
        if (player->GetSession()->PlayerLogout())
        {
            _done = true;
            _events.Reset();
            me->DespawnOrUnsummon();
            return;
        }

        // Left the seat early (the leave button), died, or was taken off by anything else: no credit. Called from inside the exit
        // (Vehicle::RemovePassenger runs before Unit::_ExitVehicle clears the player's vehicle): Finish must not exit again
        Finish(player, false, true);
    }

    void MovementInform(uint32 type, uint32 pointId) override
    {
        if (_done || pointId != POINT_TELESCOPE_VIEW || (type != EFFECT_MOTION_TYPE && type != POINT_MOTION_TYPE))
            return;

        me->SetFacingTo(me->GetAngle(_view->Subject.GetPositionX(), _view->Subject.GetPositionY()));
        _events.ScheduleEvent(EVENT_TELESCOPE_VIEW_END, 10000);
    }

    void UpdateAI(uint32 diff) override
    {
        VehicleAI::UpdateAI(diff);

        if (_done)
            return;

        Player* player = ObjectAccessor::GetPlayer(*me, _playerGUID);
        if (!player || !player->IsInWorld())
        {
            // Gone without passing through PassengerBoarded (far teleport, map change): nothing to set down here
            _done = true;
            ForgetTelescopeRider(_playerGUID);
            me->DespawnOrUnsummon();
            return;
        }

        if (_started && player->GetVehicleBase() != me)
        {
            Finish(player, false);
            return;
        }

        _events.Update(diff);
        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_TELESCOPE_BOARDED:
                    if (player->GetVehicleBase() == me)
                    {
                        _started = true;
                        FlyToView();
                    }
                    else if (++_boardTries < 8)
                        _events.ScheduleEvent(EVENT_TELESCOPE_BOARDED, 250);
                    else
                    {
                        // Never seated (the ride failed): the player never left the tower; nothing to undo
                        _done = true;
                        ForgetTelescopeRider(_playerGUID);
                        me->DespawnOrUnsummon();
                        return;
                    }
                    break;
                case EVENT_TELESCOPE_VIEW_END:
                    Finish(player, true);
                    return;
                case EVENT_TELESCOPE_EXPIRE:
                    Finish(player, false);
                    return;
                default:
                    break;
            }
        }
    }

private:
    // One curve from the summon spot towards the survivor: lifted a little over the first third, down to 6 yd above the end
    // point near the end, sampled as evenly spaced points so the speed does not jump (cubic B-spline through the controls)
    void FlyToView()
    {
        Position const here = me->GetPosition();
        Position const& end = _view->End;
        float const dx = end.GetPositionX() - here.GetPositionX();
        float const dy = end.GetPositionY() - here.GetPositionY();

        std::vector<Position> controls(3, here);
        controls.emplace_back(here.GetPositionX() + dx * 0.30f, here.GetPositionY() + dy * 0.30f, here.GetPositionZ() + 4.0f);
        controls.emplace_back(here.GetPositionX() + dx * 0.85f, here.GetPositionY() + dy * 0.85f, end.GetPositionZ() + 6.0f);
        controls.push_back(end);
        controls.push_back(end);
        controls.push_back(end);

        uint32 const subSteps = 16;
        std::vector<Position> dense(1, here);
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
            length += dense[i].GetExactDist(&dense[i + 1]);

        float const step = 6.0f;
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
            float segment = a.GetExactDist(&b);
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
        path.emplace_back(end.GetPositionX(), end.GetPositionY(), end.GetPositionZ());

        me->GetMotionMaster()->Clear();
        me->GetMotionMaster()->MoveSmoothFlyPath(POINT_TELESCOPE_VIEW, path.data(), path.size());
    }

    // Credit (only at the end of the view, only while seated), let the player out, set him down on the tower. leaving: the
    // player is already getting off (PassengerBoarded); he is held, not let out a second time
    void Finish(Player* player, bool credit, bool leaving = false)
    {
        if (_done)
            return;

        _done = true;
        _events.Reset();

        bool const seated = !leaving && player->GetVehicleBase() == me;
        if (credit && seated)
            player->KilledMonsterCredit(_view->Credit);

        // Held where the camera lets go (gravity off; no root: a root or a teleport in the exit's own tick cuts the exit off and
        // leaves the view stuck). A player taken off some other way (seen later in UpdateAI) is not held: the teleport catches him
        bool const held = seated || leaving;
        if (seated)
            player->ExitVehicle();
        if (held)
            player->SetDisableGravity(true);

        // A player held in the air (also one who left before the boarded check set _started) is always set down, which also
        // gives his gravity back
        if (_started || held)
            SetDownOnTower(player, held, player->GetPosition());
        else
            ForgetTelescopeRider(_playerGUID);

        me->DespawnOrUnsummon(500);
    }

    // Runs from the player's own delayed-event queue, so it outlives the camera. Only a player still where the camera let him go
    // is moved (one teleported or summoned away is left there); a dead player is moved too (his corpse then lies on the tower)
    static void SetDownOnTower(Player* player, bool held, Position released)
    {
        ObjectGuid const guid = player->GetGUID();
        uint32 const mapId = player->GetMapId();
        player->AddDelayedEvent(300, [player, guid, held, released, mapId]() -> void
        {
            ForgetTelescopeRider(guid);

            if (!player->IsInWorld())
                return;

            if (!player->GetVehicle() && !player->IsBeingTeleported() && player->GetMapId() == mapId
                && player->GetExactDist(&released) < 20.0f)
                TeleportToTelescopeReturn(player);

            if (held)
                ScheduleTelescopeGravityRestore(player);
        });
    }

    EventMap _events;
    ObjectGuid _playerGUID;
    WatershedTelescopeView const* _view;
    uint8 _boardTries;
    bool _started;
    bool _done;
};

// A logout (also a shutdown's) in a telescope or in the 300 ms before the set-down: the player was saved in the air over the
// flood. Decided at logout on the map thread, where the vehicle is known; applied with Relocate in OnLoadFromDB, before the
// client is told where he is (world thread: only the player and the set are touched), as Badlands' Uncrashable.
// A view cut by a server stop or crash leaves no record: at login, a player on map 1 within the cameras' area (x 30..760,
// y -4600..-3840), on foot (no vehicle, flight, mount, flying, fly or hover aura), with 25187 in the log, more than 4 yd above
// the ground or water under him, is set down on the tower. OnLogin runs on the world thread: the check is queued on the player
// (Unit::AddDelayedEvent) and runs in Player::Update on the map thread.
class player_durotar_watershed_telescope : public PlayerScript
{
public:
    player_durotar_watershed_telescope() : PlayerScript("player_durotar_watershed_telescope") { }

    void OnLogout(Player* player) override
    {
        bool const listed = ForgetTelescopeRider(player->GetGUID());
        Unit* base = player->GetVehicleBase();
        bool const seated = base && base->GetTypeId() == TYPEID_UNIT && IsWatershedTelescope(base->GetEntry());
        if (!listed && !seated)
            return;

        // A player teleported away inside the 300 ms (a far teleport is completed before the logout) is left there
        if (player->GetMapId() != 1 || (!seated && player->GetExactDist2d(WatershedTelescopeReturn.GetPositionX(), WatershedTelescopeReturn.GetPositionY()) > 1000.0f))
            return;

        std::lock_guard<std::mutex> guard(WatershedTelescopeLock);
        WatershedTelescopeSetDowns.insert(player->GetGUID());
    }

    void OnLoadFromDB(Player* player) override
    {
        bool recorded;
        {
            std::lock_guard<std::mutex> guard(WatershedTelescopeLock);
            recorded = WatershedTelescopeSetDowns.erase(player->GetGUID()) != 0;
        }

        if (!recorded || player->GetMapId() != 1)
            return;

        TC_LOG_DEBUG("scripts", "player_durotar_watershed_telescope: %s logged out in a telescope view at %.1f %.1f %.1f, setting them down on Thonk's tower",
            player->GetName(), player->GetPositionX(), player->GetPositionY(), player->GetPositionZ());
        player->Relocate(WatershedTelescopeReturn.GetPositionX(), WatershedTelescopeReturn.GetPositionY(), WatershedTelescopeReturn.GetPositionZ(),
            WatershedTelescopeReturn.GetOrientation());
        player->SetFallInformation(0, WatershedTelescopeReturn.GetPositionZ());
        // LoadFromDB stored the recall position at the saved spot
        player->SaveRecallPosition();
    }

    void OnLogin(Player* player) override
    {
        if (player->GetMapId() != 1)
            return;

        // A second later, once the player is in the world for the client too (a teleport during the loading screen is lost)
        player->AddDelayedEvent(1000, [player]() -> void
        {
            if (!player->IsInWorld() || player->IsBeingTeleported() || !MayBeCameraLeftover(player))
                return;

            float const below = player->GetMap()->GetWaterOrGroundLevel(player->GetPhases(), player->GetPositionX(), player->GetPositionY(),
                player->GetPositionZ());
            if (player->GetPositionZ() - below <= 4.0f)
                return;

            TC_LOG_DEBUG("scripts", "player_durotar_watershed_telescope: %s logged in over the flood at %.1f %.1f %.1f (ground %.1f), setting them down on Thonk's tower",
                player->GetName(), player->GetPositionX(), player->GetPositionY(), player->GetPositionZ(), below);
            TeleportToTelescopeReturn(player);
        });
    }

private:
    static bool MayBeCameraLeftover(Player* player)
    {
        QuestStatus const status = player->GetQuestStatus(QUEST_LOST_IN_THE_FLOODS);
        if (status != QUEST_STATUS_INCOMPLETE && status != QUEST_STATUS_COMPLETE)
            return false;

        return player->GetMapId() == 1 && player->GetPositionX() > 30.0f && player->GetPositionX() < 760.0f
            && player->GetPositionY() > -4600.0f && player->GetPositionY() < -3840.0f
            && !player->GetVehicle() && !player->isInFlight() && !player->IsMounted() && !player->IsFlying()
            && !player->HasAuraType(SPELL_AURA_FLY) && !player->HasAuraType(SPELL_AURA_MOD_INCREASE_MOUNTED_FLIGHT_SPEED)
            && !player->HasAuraType(SPELL_AURA_HOVER);
    }
};

/*######
## Thunder Down Under (25236): a laborer on the shore hauls the tethered Drowned Thunder Lizard out
######*/

enum ThunderDownUnder
{
    NPC_DROWNED_THUNDER_LIZARD          = 39464,
    NPC_HULKING_ORCISH_LABORER          = 39465,
    SPELL_LIFT_DROWNED_LIZARD_EFFECT    = 73951,   // channelled dummy aura (25 s, 70 yd, tracks the target): the rope
    DATA_LIZARD_HAULED                  = 1        // SmartAI 39464: data 1 = 1 -> phase 2 (no more discharges)
};

// Ours (as MoP 5.4.8 6e442691): the nearest dry ground to each of the 19 lizard spawns of the Thunder Ridge lake (ground.py over
// the 5.4.8 maps: the first point at least 3 yd onto land at the water's level, 17.9; the lizards lie 11-31 yd under it, 12-40 yd
// from these points). Legion's 19 spawns are the same positions as MoP's.
Position const ThunderRidgeShore[] =
{
    { 713.0f, -4018.0f, 19.20f }, { 829.1f, -4008.2f, 22.29f }, { 758.0f, -4045.2f, 23.11f }, { 902.9f, -4140.2f, 19.05f },
    { 988.2f, -4177.1f, 19.48f }, { 916.3f, -4256.7f, 20.63f }, { 948.9f, -3999.6f, 21.02f }, { 985.3f, -4105.6f, 19.22f },
    { 918.5f, -4117.9f, 22.51f }, { 913.6f, -4201.4f, 19.75f }, { 997.9f, -4046.0f, 22.59f }, { 983.5f, -4281.3f, 21.14f },
    { 886.0f, -3993.8f, 21.73f }, { 768.9f, -4085.6f, 21.90f }, { 842.9f, -4084.0f, 22.54f }, { 816.9f, -4011.9f, 22.63f },
    { 840.0f, -4077.2f, 21.13f }, { 865.0f, -4063.5f, 21.88f }, { 918.3f, -4071.6f, 22.19f }
};

// 73945 - Attach Tether (the player's click on a Drowned Thunder Lizard: npc_spellclick_spells, caster = clicker)
// Sourced: a 1 s cast attaches the rope (Wowhead 25236 2011-08-09 [+8]), a Hulking Orcish Laborer hauls the carcass out and it is
// gone (npc 39465 [+11]; quest text "I've got grunts that can lift them out"; 2011-11-30 "tether them up to surface"); the
// rope 73951 reaches 70 yd and lasts 25 s (DB2 7.3.5), so it is thrown from a distance. The spell's summon (effect 0,
// DEST_NEARBY_ENTRY: the lizard itself, by its source-13 condition) would put the laborer inside the carcass on the lake floor;
// it is replaced: the laborer stands on the nearest shore point facing the lizard and casts the rope on it, the carcass floats up
// towards him and is gone 7 s after the hit (back after its 120 s respawn, with its click). The lizard stops discharging (SmartAI
// data 1 -> phase 2). The credit is effect 1 (KILL_CREDIT2 on the caster, unchanged), so it depends on none of this.
// Ours (as MoP): the shore points, the haul's line (straight, to 5 yd short of the laborer, at the lizard's flight speed), the 7 s
// and the laborer's 9 s.
class spell_durotar_attach_tether : public SpellScript
{
    PrepareSpellScript(spell_durotar_attach_tether);

    void HandleSummon(SpellEffIndex effIndex)
    {
        PreventHitDefaultEffect(effIndex);

        Player* caster = GetCaster()->ToPlayer();
        if (!caster)
            return;

        // The clicked lizard: Unit::HandleSpellClick casts at it, and Spell::InitExplicitTargets keeps it as the original target
        // (refreshed by GUID in Spell::UpdatePointers) although the spell has no unit target. One another player hauled in the
        // same second has lost its click flag: both are credited, one laborer. Without it, the nearest clickable lizard in 8 yd
        Creature* lizard = nullptr;
        if (Unit* clicked = GetOriginalTarget())
            if (clicked->GetEntry() == NPC_DROWNED_THUNDER_LIZARD && clicked->ToCreature())
            {
                if (!clicked->HasFlag(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_SPELLCLICK))
                    return;
                lizard = clicked->ToCreature();
            }
        if (!lizard)
        {
            std::list<Creature*> lizards;
            caster->GetCreatureListWithEntryInGrid(lizards, NPC_DROWNED_THUNDER_LIZARD, 8.0f);
            for (Creature* candidate : lizards)
                if (candidate->IsAlive() && candidate->HasFlag(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_SPELLCLICK)
                    && (!lizard || caster->GetExactDist(candidate) < caster->GetExactDist(lizard)))
                    lizard = candidate;
        }
        if (!lizard || !lizard->IsAlive())
            return;

        Position const* shore = &ThunderRidgeShore[0];
        for (Position const& pos : ThunderRidgeShore)
            if (lizard->GetExactDist(&pos) < lizard->GetExactDist(shore))
                shore = &pos;

        // No second click while it is hauled; the npcflags come back from the template at its respawn (Creature::setDeathState)
        lizard->RemoveFlag(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_SPELLCLICK);
        lizard->InterruptNonMeleeSpells(false);
        if (lizard->IsAIEnabled)
            lizard->AI()->SetData(DATA_LIZARD_HAULED, 1);

        // The rope is cast triggered (no cast bar to break; TRIGGERED_FULL_MASK carries TRIGGERED_IGNORE_LOS, so a bank between
        // the shore and a lizard deep under the water does not leave a man standing on the beach). Passive, so a passing beast
        // does not draw him into a fight that would cut the channel
        Position laborerPos = *shore;
        laborerPos.SetOrientation(shore->GetAngle(lizard));
        if (Creature* laborer = caster->SummonCreature(NPC_HULKING_ORCISH_LABORER, laborerPos, TEMPSUMMON_TIMED_DESPAWN, 9000))
        {
            laborer->SetReactState(REACT_PASSIVE);
            laborer->SetFacingToObject(lizard);
            laborer->CastSpell(lizard, SPELL_LIFT_DROWNED_LIZARD_EFFECT, true);
        }

        // Up the rope: to 5 yd short of the laborer, in a straight line. Gravity off (it is a carcass) with a flight movement of
        // its own, or Creature::UpdateMovementFlags (every update) would put gravity back on; the spline takes the flying flag
        // at launch (MoveSplineInit: MOVEMENTFLAG_DISABLE_GRAVITY). Back on the lake floor at its respawn, the same update
        // finds it on the ground and gives gravity back
        float dist = lizard->GetExactDist(shore);
        float f = dist > 5.0f ? (dist - 5.0f) / dist : 0.0f;
        lizard->SetFlightMovement(CreatureFlightMovementType::DisableGravity);
        lizard->SetCanFly(true);
        lizard->SetDisableGravity(true);
        lizard->GetMotionMaster()->Clear();
        lizard->GetMotionMaster()->MovePoint(0, lizard->GetPositionX() + (shore->GetPositionX() - lizard->GetPositionX()) * f,
            lizard->GetPositionY() + (shore->GetPositionY() - lizard->GetPositionY()) * f,
            lizard->GetPositionZ() + (shore->GetPositionZ() - lizard->GetPositionZ()) * f, false);
        lizard->DespawnOrUnsummon(7000);
    }

    void Register() override
    {
        OnEffectHit += SpellEffectFn(spell_durotar_attach_tether::HandleSummon, EFFECT_0, SPELL_EFFECT_SUMMON);
    }
};

/*######
## Watershed Patrol (25188): credit for people already helped
######*/

enum WatershedPatrol
{
    QUEST_WATERSHED_PATROL      = 25188
};

// The patrol's objectives are given only at the hand-in of each person's quest, by the SmartAI REWARD_QUEST rows of Raggaran
// 39326 (25189 -> 39331, 25192 -> 39332), Misha Tor'kren 3193 (25193 -> 39333) and Zen'Taji 39324 (25195 -> 39334). Those quests
// can't be done twice, so a patrol abandoned after one hand-in, and taken again, could never be finished.
// Ours (no source either way; MoP had the same fix, EB-3): taking the patrol credits every person already helped.
struct WatershedPatrolCredit
{
    uint32 Quest;
    uint32 Credit;
};

WatershedPatrolCredit const WatershedPatrolCredits[] =
{
    { 25189, 39331 },   // Spirits Be Praised (Grandmatron Tekla)
    { 25192, 39332 },   // Raggaran's Fury
    { 25193, 39333 },   // Lost But Not Forgotten (Misha)
    { 25195, 39334 },   // That's the End of That Raptor (Zen'Taji)
};

class player_durotar_watershed_patrol : public PlayerScript
{
public:
    player_durotar_watershed_patrol() : PlayerScript("player_durotar_watershed_patrol") { }

    // After AddQuest (Player::AddQuestAndCheckCompletion), on the map thread; also for a quest shared by a party member
    void OnQuestAccept(Player* player, Quest const* quest) override
    {
        if (!quest || quest->GetQuestId() != QUEST_WATERSHED_PATROL)
            return;

        for (WatershedPatrolCredit const& entry : WatershedPatrolCredits)
            if (player->GetQuestRewardStatus(entry.Quest))
                player->KilledMonsterCredit(entry.Credit);
    }
};

void AddSC_durotar_events()
{
    RegisterAuraScript(spell_durotar_felblood_aura);
    RegisterSpellScript(spell_durotar_felblood);
    RegisterSpellScript(spell_durotar_thonks_spyglass);
    RegisterSpellScript(spell_durotar_attach_tether);
    RegisterCreatureAI(npc_durotar_watershed_telescope);
    new player_durotar_watershed_telescope();
    new player_durotar_watershed_patrol();
}
