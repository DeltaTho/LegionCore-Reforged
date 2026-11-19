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

// Western Plaguelands: the second battle of Andorhal and The Reckoning (both factions).
// The val'kyr, her risen troopers and Call to Arms (Ace in the Hole) live in wpl_valkyr.h (scope C's base, registered by
// zone_wpl_felstone_hearthglen.cpp); the soldiers' 85 % sparring cap in wpl_sparring.h (scope A, registered by
// zone_wpl_andorhal_first.cpp).

#include "ScriptMgr.h"
#include "ScriptedCreature.h"
#include "Player.h"
#include "SpellScript.h"
#include "SpellAuraEffects.h"
#include "TemporarySummon.h"
#include "Vehicle.h"
#include "MoveSpline.h"
#include "QuestDef.h"
#include "PhaseMgr.h"
#include "ConditionMgr.h"
#include "ScriptedGossip.h"
#include "SpellMgr.h"
#include "SpellInfo.h"
#include "zone_hillsbrad_scene.h"   // TalkToPlayer: a line to one player only (Legion's creature_text has no personal range)

/*######
## Ace in the Hole (27089)
######*/

enum AceInTheHole
{
    QUEST_ACE_IN_THE_HOLE_LURID                 = 27089,
    NPC_THASSARIAN_HUNT_CREDIT                  = 44453     // the objective "Hunt Thassarian" is a kill of Thassarian's entry
};

// 6235 - by Lurid's body, at the Alliance camp in western Andorhal (radius 25 around Lurid's corpse 45129, the quest's ender; its
// AreaTrigger DB2 row carries PhaseID 268, which the player has from Lindsay Ravensun, Revealed until Ace in the Hole is handed in).
// "Then take a group of them into Alliance-held western Andorhal and hunt down this death knight, Thassarian." The hunt ends at
// Lurid's body (Wowhead: "Once you get to the end you will see the mob on the ground dead", "Thassarian is gone"): stepping in gives
// the Hunt Thassarian credit. Legion's only way to it was Thassarian's gossip menu 11895, which has no option, on an Alliance NPC.
class at_wpl_lurids_body : public AreaTriggerScript
{
public:
    at_wpl_lurids_body() : AreaTriggerScript("at_wpl_lurids_body") { }

    bool OnTrigger(Player* player, AreaTriggerEntry const* /*trigger*/, bool enter) override
    {
        if (enter && player->IsAlive() && player->GetQuestStatus(QUEST_ACE_IN_THE_HOLE_LURID) == QUEST_STATUS_INCOMPLETE)
            player->KilledMonsterCredit(NPC_THASSARIAN_HUNT_CREDIT);
        return true;
    }
};

/*######
## The Farmers' Militia (27084): Ebon Gargoyles
######*/

enum EbonGargoyle
{
    NPC_GARGOYLE_PROVINCIAL_MINUTEMAN           = 44944,
    NPC_EBON_GARGOYLE                           = 44955,

    SPELL_FORCECAST_RIDE_GARGOYLE               = 84007,    // FORCE_CAST Ride Gargoyle 84006 on the target (the minuteman)

    EVENT_GARGOYLE_PICK_UP                      = 1,
    EVENT_GARGOYLE_BOARD_FALLBACK               = 2,
    EVENT_GARGOYLE_TAKE_OFF                     = 3,
    EVENT_GARGOYLE_DROP                         = 4,
    EVENT_GARGOYLE_CHECK_LANDED                 = 5,
    EVENT_GARGOYLE_DROP_CORPSE                  = 6,
    EVENT_GARGOYLE_DESPAWN                      = 7,
    EVENT_GARGOYLE_HARD_DESPAWN                 = 8,

    POINT_GARGOYLE_LIFT                         = 1,
    POINT_GARGOYLE_AWAY                         = 2
};

// The gargoyle's single seat (Vehicle 1068, VehicleSeat 8436, flags 0x100007) has neither CAN_ENTER_OR_EXIT nor a usable-by-override
// flag, so a ride that names no seat (Ride Gargoyle's base points are 0) finds none in Vehicle::AddPassenger: it has to name seat 0.
static int8 const EbonGargoyleSeat = 0;

// The free Ebon Gargoyle that this minuteman summoned, if any (two collar uses at once can summon two for him)
static Creature* FindOwnEbonGargoyle(Unit* minuteman)
{
    std::list<Creature*> gargoyles;
    minuteman->GetCreatureListWithEntryInGrid(gargoyles, NPC_EBON_GARGOYLE, 50.0f);

    Creature* found = nullptr;
    for (Creature* gargoyle : gargoyles)
    {
        if (!gargoyle->IsAlive() || !gargoyle->isSummon() || gargoyle->ToTempSummon()->GetSummonerGUID() != minuteman->GetGUID())
            continue;

        Vehicle* kit = gargoyle->GetVehicleKit();
        if (!kit || !kit->HasEmptySeat(EbonGargoyleSeat))
            continue;

        if (!found || minuteman->GetExactDist2dSq(gargoyle) < minuteman->GetExactDist2dSq(found))
            found = gargoyle;
    }
    return found;
}

static void KeepGargoyleAloft(Creature* creature)
{
    // Without a flight movement Creature::UpdateMovementFlags turns the scripted flight off again on its next update
    creature->SetFlightMovement(CreatureFlightMovementType::DisableGravity);
    creature->SetCanFly(true);
    creature->SetDisableGravity(true);
}

// 44955 - Ebon Gargoyle
// The collar (Release Ebon Gargoyle 84009, item 60815) makes every Provincial Minuteman near the clicked point summon a gargoyle in
// front of himself (Summon Ebon Gargoyle 83994; the quest credit is the collar's own second effect, 84289 on the player, on every
// use). The gargoyle makes its minuteman board (Forcecast Ride Gargoyle 84007 -> Ride Gargoyle 84006), climbs, lets go and flies off:
// "the sight of their fellow men falling from the skies" (reward text). Creatures take no fall damage, so the gargoyle kills the
// minuteman once he has landed; a creature killed in the air stays hanging (Unit::setDeathState clears its motion), so its body is
// let down. The flight, the drop and the kill are ours (as MoP b32b316a); the spells are 7.3.5's. The summon's duration is the
// spell's (none: about 49 days), so the gargoyle despawns itself on every path, with a hard cap of 25 s.
struct npc_wpl_ebon_gargoyle : public ScriptedAI
{
    explicit npc_wpl_ebon_gargoyle(Creature* creature) : ScriptedAI(creature) { }

    void IsSummonedBy(Unit* summoner) override
    {
        _summonerGUID = summoner->GetGUID();
        me->SetReactState(REACT_PASSIVE);
        // Template faction 68, hostile to the Alliance soldiers around it and to Alliance players: nobody may fight it
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);

        _events.ScheduleEvent(EVENT_GARGOYLE_PICK_UP, 500);
        _events.ScheduleEvent(EVENT_GARGOYLE_HARD_DESPAWN, 25 * IN_MILLISECONDS);
    }

    void AttackStart(Unit* /*who*/) override { }
    void MoveInLineOfSight(Unit* /*who*/) override { }
    void EnterEvadeMode() override { }

    void PassengerBoarded(Unit* passenger, int8 /*seatId*/, bool apply) override
    {
        if (apply)
        {
            if (_passengerGUID || _flyingAway)
                return;

            _passengerGUID = passenger->GetGUID();
            // He may have been taken out of his fight by another gargoyle (two collar hits at once); this one restores him then
            if (passenger->IsCreature())
                _neutralizedGUID = passenger->GetGUID();
            _events.CancelEvent(EVENT_GARGOYLE_BOARD_FALLBACK);
            _events.ScheduleEvent(EVENT_GARGOYLE_TAKE_OFF, 1000);
            return;
        }

        if (passenger->GetGUID() != _passengerGUID || _dropping)
            return;

        // Killed aboard (by a player or a soldier), or taken off by something else: let a body fall, then leave
        if (!passenger->IsAlive() && passenger->IsCreature())
        {
            _corpseGUID = passenger->GetGUID();
            _events.ScheduleEvent(EVENT_GARGOYLE_DROP_CORPSE, 300);
        }
        _passengerGUID.Clear();
        FlyAway();
    }

    void MovementInform(uint32 type, uint32 id) override
    {
        if (type != POINT_MOTION_TYPE)
            return;

        if (id == POINT_GARGOYLE_LIFT)
            _events.RescheduleEvent(EVENT_GARGOYLE_DROP, 300);
        else if (id == POINT_GARGOYLE_AWAY)
        {
            _awayReached = true;
            TryDespawn();
        }
    }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_GARGOYLE_PICK_UP:
                {
                    if (_passengerGUID)
                        break;
                    Creature* minuteman = GetFreeSummoner();
                    if (!minuteman)
                    {
                        FlyAway();
                        break;
                    }
                    // The collar's area effect put him in combat with the player and he chases: while seated the chase would fight
                    // the seat, after the drop it would replace his fall. Take him out of the fight; he dies on landing, and
                    // Creature::Respawn gives him his react state and movement back.
                    minuteman->CombatStop(true);
                    minuteman->SetReactState(REACT_PASSIVE);
                    minuteman->GetMotionMaster()->Clear();
                    minuteman->GetMotionMaster()->MoveIdle();
                    _neutralizedGUID = minuteman->GetGUID();
                    DoCast(minuteman, SPELL_FORCECAST_RIDE_GARGOYLE, true);
                    _events.ScheduleEvent(EVENT_GARGOYLE_BOARD_FALLBACK, 1500);
                    break;
                }
                case EVENT_GARGOYLE_BOARD_FALLBACK:
                {
                    // The ride did not seat him (boarding is asynchronous; the spell may have failed): name the seat once
                    if (_passengerGUID)
                        break;
                    Creature* minuteman = GetFreeSummoner();
                    if (_fallbackTried || !minuteman || !me->IsWithinDistInMap(minuteman, 30.0f))
                    {
                        FlyAway();
                        break;
                    }
                    _fallbackTried = true;
                    minuteman->EnterVehicle(me, EbonGargoyleSeat);
                    _events.ScheduleEvent(EVENT_GARGOYLE_BOARD_FALLBACK, 1500);
                    break;
                }
                case EVENT_GARGOYLE_TAKE_OFF:
                {
                    KeepGargoyleAloft(me);
                    float o = me->GetOrientation();
                    float x = me->GetPositionX() + 12.0f * std::cos(o);
                    float y = me->GetPositionY() + 12.0f * std::sin(o);
                    float z = me->GetPositionZ() + 5.0f;
                    me->UpdateGroundPositionZ(x, y, z);
                    me->GetMotionMaster()->MovePoint(POINT_GARGOYLE_LIFT, x, y, z + 22.0f, false);
                    // In case the point is never reached
                    _events.ScheduleEvent(EVENT_GARGOYLE_DROP, 8 * IN_MILLISECONDS);
                    break;
                }
                case EVENT_GARGOYLE_DROP:
                    DropPassenger();
                    FlyAway();
                    break;
                case EVENT_GARGOYLE_CHECK_LANDED:
                {
                    Creature* minuteman = ObjectAccessor::GetCreature(*me, _passengerGUID);
                    if (!minuteman || !minuteman->IsAlive() || minuteman->GetVehicle())
                    {
                        _passengerGUID.Clear();
                        TryDespawn();
                        break;
                    }

                    float ground = minuteman->GetMap()->GetHeight(minuteman->GetPhases(), minuteman->GetPositionX(), minuteman->GetPositionY(), minuteman->GetPositionZ());
                    bool landed = minuteman->movespline->Finalized() || (ground > INVALID_HEIGHT && minuteman->GetPositionZ() - ground < 1.0f);
                    // About 1.5 s of fall from the drop height; kill him after 4 s whatever the spline says
                    if (landed || ++_landingChecks >= 16)
                    {
                        me->Kill(minuteman, false);
                        _passengerGUID.Clear();
                        if (!landed)
                        {
                            _corpseGUID = minuteman->GetGUID();
                            _events.ScheduleEvent(EVENT_GARGOYLE_DROP_CORPSE, 300);
                        }
                        TryDespawn();
                        break;
                    }
                    _events.ScheduleEvent(EVENT_GARGOYLE_CHECK_LANDED, 250);
                    break;
                }
                case EVENT_GARGOYLE_DROP_CORPSE:
                    if (Creature* corpse = ObjectAccessor::GetCreature(*me, _corpseGUID))
                        if (!corpse->IsAlive() && !corpse->GetVehicle())
                            corpse->GetMotionMaster()->MoveFall();
                    _corpseGUID.Clear();
                    TryDespawn();
                    break;
                case EVENT_GARGOYLE_DESPAWN:
                    // The away point was not reached in time
                    _awayReached = true;
                    TryDespawn();
                    break;
                case EVENT_GARGOYLE_HARD_DESPAWN:
                    // Whatever happened: a minuteman still aboard or never carried is left alive with his own behaviour back (a
                    // passenger is set down by the vehicle's uninstall; let him fall first so nothing replaces the fall)
                    if (Creature* minuteman = ObjectAccessor::GetCreature(*me, _neutralizedGUID))
                        if (minuteman->IsAlive())
                        {
                            if (minuteman->GetVehicleBase() == me)
                                minuteman->ExitVehicle();
                            if (!minuteman->GetVehicle())
                                RestoreMinuteman(minuteman);
                        }
                    me->DespawnOrUnsummon();
                    return;
                default:
                    break;
            }
        }
    }

private:
    // The minuteman who summoned this gargoyle, if he can still be picked up (not dead, not carried off by another gargoyle)
    Creature* GetFreeSummoner() const
    {
        Creature* minuteman = ObjectAccessor::GetCreature(*me, _summonerGUID);
        if (!minuteman || !minuteman->IsAlive() || !minuteman->IsInWorld() || minuteman->GetEntry() != NPC_GARGOYLE_PROVINCIAL_MINUTEMAN
            || minuteman->GetVehicle())
            return nullptr;
        return minuteman;
    }

    static void RestoreMinuteman(Creature* minuteman)
    {
        minuteman->InitializeReactState();
        minuteman->GetMotionMaster()->InitDefault();
        minuteman->GetMotionMaster()->MoveFall();   // in case he was let go in the air; nothing if he stands
    }

    // Let the passenger go and watch for his landing
    void DropPassenger()
    {
        Unit* passenger = ObjectAccessor::GetUnit(*me, _passengerGUID);
        if (!passenger || passenger->GetVehicleBase() != me)
        {
            _passengerGUID.Clear();
            return;
        }

        _dropping = true;
        passenger->ExitVehicle();
        // Unit::_ExitVehicle launches a fall but leaves the movement generators alone: a fall in the motion master keeps anything
        // else from replacing it until he is down
        passenger->GetMotionMaster()->MoveFall();
        _landingChecks = 0;
        _events.ScheduleEvent(EVENT_GARGOYLE_CHECK_LANDED, 500);
    }

    // Climb away; despawn once there and once a dropped minuteman has been dealt with
    void FlyAway()
    {
        _events.CancelEvent(EVENT_GARGOYLE_PICK_UP);
        _events.CancelEvent(EVENT_GARGOYLE_BOARD_FALLBACK);
        _events.CancelEvent(EVENT_GARGOYLE_TAKE_OFF);
        _events.CancelEvent(EVENT_GARGOYLE_DROP);

        // Never leave with someone aboard
        if (_passengerGUID && !_dropping)
            DropPassenger();

        // Taken out of the fight but never carried: his own behaviour back
        if (!_passengerGUID)
        {
            if (Creature* minuteman = ObjectAccessor::GetCreature(*me, _neutralizedGUID))
                if (minuteman->IsAlive() && !minuteman->GetVehicle())
                    RestoreMinuteman(minuteman);
            _neutralizedGUID.Clear();
        }

        if (_flyingAway)
            return;
        _flyingAway = true;

        KeepGargoyleAloft(me);
        float o = me->GetOrientation();
        me->GetMotionMaster()->Clear();
        me->GetMotionMaster()->MovePoint(POINT_GARGOYLE_AWAY, me->GetPositionX() + 30.0f * std::cos(o), me->GetPositionY() + 30.0f * std::sin(o),
            me->GetPositionZ() + 30.0f, false);
        _events.RescheduleEvent(EVENT_GARGOYLE_DESPAWN, 8 * IN_MILLISECONDS);
    }

    void TryDespawn()
    {
        if (!_awayReached || _passengerGUID || _corpseGUID)
            return;
        me->DespawnOrUnsummon(100);
    }

    EventMap _events;
    ObjectGuid _summonerGUID;
    ObjectGuid _passengerGUID;      // aboard, or dropped and not yet landed
    ObjectGuid _corpseGUID;         // killed aboard or before landing, to be let down
    ObjectGuid _neutralizedGUID;    // the minuteman taken out of his fight for the pick-up
    uint32 _landingChecks = 0;
    bool _fallbackTried = false;
    bool _dropping = false;
    bool _flyingAway = false;
    bool _awayReached = false;
};

// 84006 - Ride Gargoyle (aura 236 on TARGET_UNIT_NEARBY_ENTRY, cast by a minuteman through Forcecast Ride Gargoyle 84007)
// The nearest Ebon Gargoyle (conditions) may be another minuteman's when several are summoned at once: take the caster's own. Without
// a free one of his own the ride is dropped: boarding seat 0 of another gargoyle would push its minuteman off, and a ride aura left
// on a gargoyle he never boarded would take him off his own one when it is removed.
class spell_wpl_ride_gargoyle : public SpellScript
{
    PrepareSpellScript(spell_wpl_ride_gargoyle);

    void SelectGargoyle(WorldObject*& target)
    {
        if (Unit* caster = GetCaster())
            if (Creature* gargoyle = FindOwnEbonGargoyle(caster))
                target = gargoyle;
    }

    void CheckGargoyle(SpellEffIndex effIndex)
    {
        Unit* caster = GetCaster();
        Unit* gargoyle = GetHitUnit();
        if (caster && gargoyle && gargoyle->GetEntry() == NPC_EBON_GARGOYLE && gargoyle->isSummon()
            && gargoyle->ToTempSummon()->GetSummonerGUID() == caster->GetGUID() && !caster->GetVehicle()
            && gargoyle->GetVehicleKit() && gargoyle->GetVehicleKit()->HasEmptySeat(EbonGargoyleSeat))
            return;

        PreventHitDefaultEffect(effIndex);
        PreventHitAura();
    }

    void Register() override
    {
        OnObjectTargetSelect += SpellObjectTargetSelectFn(spell_wpl_ride_gargoyle::SelectGargoyle, EFFECT_0, TARGET_UNIT_NEARBY_ENTRY);
        OnEffectHitTarget += SpellEffectFn(spell_wpl_ride_gargoyle::CheckGargoyle, EFFECT_0, SPELL_EFFECT_APPLY_AURA);
    }
};

// 84006 - Ride Gargoyle: names seat 0 (HandleAuraControlVehicle seats on amount - 1); spell_wpl_ride_gargoyle lets the ride reach
// only a free seat of the caster's own gargoyle
class spell_wpl_ride_gargoyle_seat : public AuraScript
{
    PrepareAuraScript(spell_wpl_ride_gargoyle_seat);

    void CalcSeat(AuraEffect const* /*aurEff*/, float& amount, bool& /*canBeRecalculated*/)
    {
        if (Unit* gargoyle = GetUnitOwner())
            if (gargoyle->GetEntry() == NPC_EBON_GARGOYLE)
                amount = float(EbonGargoyleSeat + 1);
    }

    void Register() override
    {
        DoEffectCalcAmount += AuraEffectCalcAmountFn(spell_wpl_ride_gargoyle_seat::CalcSeat, EFFECT_0, SPELL_AURA_CONTROL_VEHICLE);
    }
};

/*######
## Scene helpers (The Reckoning, The Depravity of the Forsaken)
######*/

// The player's own living summon of an entry nearby. The scenes' actors are personal summons; a grid search finds other players'
// actors too (grid searchers ignore phases), so only those whose summoner is this player count.
static Creature* FindOwnActor(Player* player, uint32 entry, float range = 100.0f)
{
    std::list<Creature*> creatures;
    player->GetCreatureListWithEntryInGrid(creatures, entry, range);
    for (Creature* creature : creatures)
        if (creature->IsAlive() && creature->isSummon() && creature->ToTempSummon()->GetSummonerGUID() == player->GetGUID())
            return creature;
    return nullptr;
}

// A phase definition with an aura condition is evaluated again only when told (PhaseMgr::NotifyConditionChanged): the scenes'
// phase auras hide or show the camp Sylvanas / Koltira (definitions 23 and 26 test 84252)
static void RefreshAuraPhases(Player* player)
{
    if (!player->IsInWorld() || !player->GetSession() || player->GetSession()->PlayerLogout())
        return;

    PhaseUpdateData updateData;
    updateData.AddConditionType(CONDITION_AURA);
    player->GetPhaseMgr().NotifyConditionChanged(updateData);
}

/*######
## The Reckoning (27144, Horde)
######*/

enum TheReckoning
{
    QUEST_THE_RECKONING                         = 27144,

    NPC_RECKONING_SYLVANAS                      = 45111,
    NPC_RECKONING_KOLTIRA                       = 45112,
    NPC_RECKONING_CAMERA                        = 45113,
    NPC_RECKONING_PORTAL                        = 45114,
    NPC_RECKONING_DOPPELGANGER                  = 45127,

    SPELL_RECKONING_SUMMON_SYLVANAS             = 84208,
    SPELL_RECKONING_SUMMON_KOLTIRA              = 84209,
    SPELL_RECKONING_SUMMON_CAMERA               = 84211,    // SummonProperties 161 (vehicle): the caster rides it (46598, first free seat)
    SPELL_RECKONING_CHANNEL_SYLVANAS            = 84214,
    SPELL_RECKONING_SUMMON_PORTAL               = 84218,
    SPELL_RECKONING_CHANNEL_KOLTIRA             = 84219,
    SPELL_RECKONING_CHANNEL_PORTAL              = 84221,
    SPELL_RECKONING_CHAIN                       = 84239,
    SPELL_RECKONING_FORCE_PHASE                 = 84252,    // phase 269 "Andorhal 05 - Andorhal Event"
    SPELL_RECKONING_CANCEL_PHASE_AND_TELEPORT   = 84257,    // removes 84252, teleports (effect 252, spell_target_position)
    SPELL_RECKONING_SUMMON_DOPPELGANGER         = 84258,
    SPELL_RECKONING_MIRROR_IMAGE                = 84259,

    // Reckoning Event Camera 45113, Vehicle 1079: seat 0 (VehicleSeat 8465, CameraMode 42, attachment + (8.5, 1, 1.2)), seats 1 and
    // 2 (8466 / 8467, CameraMode 43, + (-1, 2, 3) / (0, 4, 4)); all three CAN_ENTER_OR_EXIT, no CAN_CONTROL. On MoP (5.4.8 client) the
    // view of these modes was aimed by the passenger's channel object; for 7.3.5 that is not known (CameraMode DB2 not cached): the
    // player channels on the actor of each shot all the same (test sheet).
    RECKONING_SEAT_WIDE                         = 0,
    RECKONING_SEAT_CLOSE                        = 1,
    RECKONING_SEAT_HIGH                         = 2,

    // Lady Sylvanas Windrunner 45111 (creature_text, BroadcastText 45245 ...)
    TALK_RECKONING_SUMMONS                      = 0,
    TALK_RECKONING_INSOLENCE                    = 1,
    TALK_RECKONING_NO_THANKS                    = 2,
    TALK_RECKONING_SECRET                       = 3,
    TALK_RECKONING_WEAK                         = 4,
    TALK_RECKONING_BENEATH                      = 5,
    TALK_RECKONING_QUIET                        = 6,
    TALK_RECKONING_THANK_ME                     = 7,

    // Koltira Deathweaver 45112
    TALK_RECKONING_DELIVER                      = 0,
    TALK_RECKONING_VICTORIOUS                   = 1,
    TALK_RECKONING_STAMMER                      = 2,
    TALK_RECKONING_NO                           = 3,

    EVENT_RECKONING_START                       = 1,    // 1-14: the scene, in order
    EVENT_RECKONING_CHECK_PLAYER                = 20,

    POINT_RECKONING_BEFORE_QUEEN                = 1,
    POINT_RECKONING_INTO_PORTAL                 = 2
};

// Where Koltira kneels before his queen (ours, as MoP: 1.6 yd north-west of the doppelganger's spot, 5 yd from Sylvanas)
Position const ReckoningKoltiraStop = { 1541.50f, -1687.30f, 57.42f, 0.0f };

static uint32 ReckoningChannelSpellFor(uint32 targetEntry)
{
    switch (targetEntry)
    {
        case NPC_RECKONING_KOLTIRA:
            return SPELL_RECKONING_CHANNEL_KOLTIRA;
        case NPC_RECKONING_PORTAL:
            return SPELL_RECKONING_CHANNEL_PORTAL;
        default:
            return SPELL_RECKONING_CHANNEL_SYLVANAS;
    }
}

static bool IsReckoningChannel(uint32 spellId)
{
    return spellId == SPELL_RECKONING_CHANNEL_SYLVANAS || spellId == SPELL_RECKONING_CHANNEL_KOLTIRA || spellId == SPELL_RECKONING_CHANNEL_PORTAL;
}

// Aims the seated player's view at one of the player's actors: the player channels on it (the conditions and
// spell_wpl_reckoning_channel_target pick the player's own actor). Only when seated: boarding and seat changes interrupt it.
static void AimReckoningCamera(Player* player, uint32 targetEntry)
{
    if (!player->GetVehicle() || !FindOwnActor(player, targetEntry))
        return;

    uint32 const spellId = ReckoningChannelSpellFor(targetEntry);
    if (Spell const* channel = player->GetCurrentSpell(CURRENT_CHANNELED_SPELL))
    {
        if (channel->GetSpellInfo()->Id == spellId)
            return;
        player->InterruptSpell(CURRENT_CHANNELED_SPELL);
    }
    player->CastSpell(player, spellId, true);
}

static void StopReckoningAim(Player* player)
{
    if (Spell const* channel = player->GetCurrentSpell(CURRENT_CHANNELED_SPELL))
        if (IsReckoningChannel(channel->GetSpellInfo()->Id))
            player->InterruptSpell(CURRENT_CHANNELED_SPELL);
}

// 44451 - Lady Sylvanas Windrunner (the Forsaken camp in Andorhal, phase 181)
// Starts The Reckoning for the player who accepts it, and again from her menu while the quest is open and the scene was cut short
// (logout, death, walking away, Leave Vehicle): the scene is the quest's only credit. Legion's own version (her SmartAI and timed
// list 4445100) played it in public with half-garbled lines and credited everyone within 20 yd.
struct npc_wpl_sylvanas_andorhal : public ScriptedAI
{
    explicit npc_wpl_sylvanas_andorhal(Creature* creature) : ScriptedAI(creature) { }

    void sQuestAccept(Player* player, Quest const* quest) override
    {
        if (quest->GetQuestId() == QUEST_THE_RECKONING)
            StartReckoning(player);
    }

    // After the menu went out (NPCHandler): close it when the scene starts
    void sGossipHello(Player* player) override
    {
        if (player->GetQuestStatus(QUEST_THE_RECKONING) == QUEST_STATUS_INCOMPLETE && StartReckoning(player))
            player->PlayerTalkClass->SendCloseGossip();
    }

    // Force Phase (phase 269; the camp Sylvanas and Koltira drop out: definitions 23 / 26), the scene's personal Sylvanas and Koltira
    // at their sniffed spots, the player's doppelganger in the player's place before her (Mirror Image Aura: looks and weapons), and
    // the camera, which seats the player. A player already on a vehicle or a taxi watches in person.
    static bool StartReckoning(Player* player)
    {
        if (!player->IsAlive() || player->HasAura(SPELL_RECKONING_FORCE_PHASE) || FindOwnActor(player, NPC_RECKONING_SYLVANAS)
            || FindOwnActor(player, NPC_RECKONING_CAMERA))
            return false;

        player->CastSpell(player, SPELL_RECKONING_FORCE_PHASE, true);
        player->CastSpell(player, SPELL_RECKONING_SUMMON_SYLVANAS, true);
        player->CastSpell(player, SPELL_RECKONING_SUMMON_KOLTIRA, true);
        player->CastSpell(player, SPELL_RECKONING_SUMMON_DOPPELGANGER, true);
        player->CastSpell(player, SPELL_RECKONING_MIRROR_IMAGE, true);
        if (!player->GetVehicle() && !player->isInFlight())
            player->CastSpell(player, SPELL_RECKONING_SUMMON_CAMERA, true);
        return true;
    }
};

// 45111 - Lady Sylvanas Windrunner (The Reckoning, the player's personal summon)
// Runs the scene: calls Koltira down, condemns him, opens the portal, the chain drags him in, credits the player and ends the phase.
// Every way out (logout, death, walking 60 yd away, Leave Vehicle, the quest abandoned, the phase aura gone) ends the scene once;
// only the full scene credits. She also moves the player between the camera's seats (ours: which seat shows what, as MoP).
struct npc_wpl_reckoning_sylvanas : public ScriptedAI
{
    explicit npc_wpl_reckoning_sylvanas(Creature* creature) : ScriptedAI(creature) { }

    void IsSummonedBy(Unit* summoner) override
    {
        _playerGUID = summoner->GetGUID();
        me->SetReactState(REACT_PASSIVE);
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);
        _events.ScheduleEvent(EVENT_RECKONING_START, 2000);
        _events.ScheduleEvent(EVENT_RECKONING_CHECK_PLAYER, 1000);
    }

    void AttackStart(Unit* /*who*/) override { }
    void MoveInLineOfSight(Unit* /*who*/) override { }
    void EnterEvadeMode() override { }

    void UpdateAI(uint32 diff) override
    {
        if (_finished)
            return;

        if (_seatChangeTimer)
            _seatChangeTimer = _seatChangeTimer > diff ? _seatChangeTimer - diff : 0;

        _events.Update(diff);

        while (uint32 eventId = _events.ExecuteEvent())
        {
            Player* player = ObjectAccessor::GetPlayer(*me, _playerGUID);
            if (eventId == EVENT_RECKONING_CHECK_PLAYER)
            {
                if (!player || !player->IsInWorld() || !player->IsAlive() || !player->IsWithinDistInMap(me, 60.0f)
                    || !player->HasAura(SPELL_RECKONING_FORCE_PHASE) || player->GetQuestStatus(QUEST_THE_RECKONING) != QUEST_STATUS_INCOMPLETE)
                {
                    End(player, false);
                    return;
                }

                // Getting out of the camera ends the scene like walking away. Legion's seat change is asynchronous (the rider has no
                // vehicle until his next update): that gap is no exit. Not seated after 3 s: seat 0 is named once; without a camera
                // the player watches in person. A camera seen once and gone (Leave Vehicle before the first check: the camera, the
                // player's minion, goes with the exit, Unit::_ExitVehicle) is an exit too.
                Creature* camera = FindOwnActor(player, NPC_RECKONING_CAMERA);
                if (camera)
                    _cameraSeen = true;
                if (_cameraSeen && !camera && !_seatChangeTimer)
                {
                    End(player, false);
                    return;
                }

                if (camera && player->GetVehicleBase() == camera)
                {
                    _seated = true;
                    _seatChangeTimer = 0;
                    if (player->GetTransSeat() != _shotSeat)
                        SetCameraSeat(player, _shotSeat);
                    else
                        AimReckoningCamera(player, _shotEntry);
                }
                else if (_seated && !_seatChangeTimer)
                {
                    End(player, false);
                    return;
                }
                else if (!_seated && camera && !player->GetVehicle() && ++_boardTries == 3)
                    player->EnterVehicle(camera, RECKONING_SEAT_WIDE);

                _events.ScheduleEvent(EVENT_RECKONING_CHECK_PLAYER, 1000);
                continue;
            }

            if (!player)
                continue;

            Creature* koltira = FindOwnActor(player, NPC_RECKONING_KOLTIRA);
            switch (eventId)
            {
                case EVENT_RECKONING_START:
                    TalkToPlayer(me, TALK_RECKONING_SUMMONS, player);
                    if (koltira)
                    {
                        koltira->SetWalk(true);
                        koltira->GetMotionMaster()->MovePoint(POINT_RECKONING_BEFORE_QUEEN, ReckoningKoltiraStop);
                    }
                    _events.ScheduleEvent(EVENT_RECKONING_START + 1, 9000);
                    break;
                case EVENT_RECKONING_START + 1:
                    SetShot(player, RECKONING_SEAT_WIDE, NPC_RECKONING_KOLTIRA);
                    if (koltira)
                    {
                        koltira->SetFacingToObject(me);
                        koltira->HandleEmoteCommand(EMOTE_ONESHOT_KNEEL);
                        TalkToPlayer(koltira, TALK_RECKONING_DELIVER, player);
                    }
                    _events.ScheduleEvent(EVENT_RECKONING_START + 2, 5000);
                    break;
                case EVENT_RECKONING_START + 2:
                    TalkToPlayer(me, TALK_RECKONING_INSOLENCE, player);
                    _events.ScheduleEvent(EVENT_RECKONING_START + 3, 7000);
                    break;
                case EVENT_RECKONING_START + 3:
                    TalkToPlayer(koltira, TALK_RECKONING_VICTORIOUS, player);
                    _events.ScheduleEvent(EVENT_RECKONING_START + 4, 5000);
                    break;
                case EVENT_RECKONING_START + 4:
                    TalkToPlayer(me, TALK_RECKONING_NO_THANKS, player);
                    _events.ScheduleEvent(EVENT_RECKONING_START + 5, 7000);
                    break;
                case EVENT_RECKONING_START + 5:
                    SetShot(player, RECKONING_SEAT_HIGH, NPC_RECKONING_SYLVANAS);
                    TalkToPlayer(me, TALK_RECKONING_SECRET, player);
                    _events.ScheduleEvent(EVENT_RECKONING_START + 6, 7000);
                    break;
                case EVENT_RECKONING_START + 6:
                    TalkToPlayer(koltira, TALK_RECKONING_STAMMER, player);
                    _events.ScheduleEvent(EVENT_RECKONING_START + 7, 4000);
                    break;
                case EVENT_RECKONING_START + 7:
                    TalkToPlayer(me, TALK_RECKONING_WEAK, player);
                    _events.ScheduleEvent(EVENT_RECKONING_START + 8, 6000);
                    break;
                case EVENT_RECKONING_START + 8:
                    TalkToPlayer(me, TALK_RECKONING_BENEATH, player);
                    player->CastSpell(player, SPELL_RECKONING_SUMMON_PORTAL, true);
                    SetShot(player, RECKONING_SEAT_CLOSE, NPC_RECKONING_PORTAL);
                    _events.ScheduleEvent(EVENT_RECKONING_START + 9, 6000);
                    break;
                case EVENT_RECKONING_START + 9:
                    TalkToPlayer(koltira, TALK_RECKONING_NO, player);
                    _events.ScheduleEvent(EVENT_RECKONING_START + 10, 3000);
                    break;
                case EVENT_RECKONING_START + 10:
                    TalkToPlayer(me, TALK_RECKONING_QUIET, player);
                    if (koltira)
                        if (Creature* portal = FindOwnActor(player, NPC_RECKONING_PORTAL))
                        {
                            // The Reckoning: Chain 01 (channelled; Koltira by condition, the player's own by spell_wpl_reckoning_chain)
                            portal->CastSpell(koltira, SPELL_RECKONING_CHAIN, true);
                            koltira->SetWalk(true);
                            koltira->GetMotionMaster()->MovePoint(POINT_RECKONING_INTO_PORTAL, portal->GetPosition());
                        }
                    _events.ScheduleEvent(EVENT_RECKONING_START + 11, 5000);
                    break;
                case EVENT_RECKONING_START + 11:
                    // Back behind Sylvanas before Koltira and the portal go, so the aim never loses its target
                    SetShot(player, RECKONING_SEAT_WIDE, NPC_RECKONING_SYLVANAS);
                    if (koltira)
                        koltira->DespawnOrUnsummon();
                    if (Creature* portal = FindOwnActor(player, NPC_RECKONING_PORTAL))
                        portal->DespawnOrUnsummon(2 * IN_MILLISECONDS);
                    _events.ScheduleEvent(EVENT_RECKONING_START + 12, 2000);
                    break;
                case EVENT_RECKONING_START + 12:
                    me->SetFacingToObject(player);
                    TalkToPlayer(me, TALK_RECKONING_THANK_ME, player);
                    _events.ScheduleEvent(EVENT_RECKONING_START + 13, 4000);
                    break;
                case EVENT_RECKONING_START + 13:
                    End(player, true);
                    return;
                default:
                    break;
            }
        }
    }

private:
    // One shot of the scene: the seat (its CameraMode) and the actor the player channels on
    void SetShot(Player* player, int8 seatId, uint32 targetEntry)
    {
        _shotSeat = seatId;
        _shotEntry = targetEntry;
        if (!SetCameraSeat(player, seatId))
            AimReckoningCamera(player, targetEntry);
    }

    // Moves the seated player to another seat of the camera; the check above aims again once seated. Returns whether a change began.
    bool SetCameraSeat(Player* player, int8 seatId)
    {
        Creature* camera = FindOwnActor(player, NPC_RECKONING_CAMERA);
        if (!camera || player->GetVehicleBase() != camera || player->GetTransSeat() == seatId)
            return false;

        _seatChangeTimer = 3 * IN_MILLISECONDS;
        player->ChangeSeat(seatId);
        // Vehicle::RemovePassenger's Parachute for a rider with MOVEMENTFLAG_FLYING: nobody got out
        player->RemoveAurasDueToSpell(VEHICLE_SPELL_PARACHUTE);
        return true;
    }

    void End(Player* player, bool credit)
    {
        if (_finished)
            return;
        _finished = true;
        _events.Reset();

        if (player)
        {
            StopReckoningAim(player);
            if (credit && player->GetQuestStatus(QUEST_THE_RECKONING) == QUEST_STATUS_INCOMPLETE)
                player->KilledMonsterCredit(NPC_RECKONING_SYLVANAS);

            for (uint32 entry : { uint32(NPC_RECKONING_KOLTIRA), uint32(NPC_RECKONING_PORTAL), uint32(NPC_RECKONING_DOPPELGANGER) })
                if (Creature* actor = FindOwnActor(player, entry))
                    actor->DespawnOrUnsummon();

            // Out of the camera (set down on the ground under it: npc_wpl_reckoning_actor::CalcExitVehiclePos). Between the two halves
            // of a seat change the rider has no vehicle but a join pending on the camera: taking the ride aura off the camera
            // cancels it (HandleAuraControlVehicle -> RemovePendingEventsForPassenger).
            if (Creature* camera = FindOwnActor(player, NPC_RECKONING_CAMERA))
            {
                if (player->GetVehicleBase() == camera)
                    player->ExitVehicle();
                else
                    camera->RemoveAurasByType(SPELL_AURA_CONTROL_VEHICLE, player->GetGUID());
                camera->DespawnOrUnsummon(500);
            }

            // Cancel Phase and Teleport once getting off is over: a teleport sent in the exit's tick leaves the client's view in the
            // camera (MoP, Hillsbrad). A dead player only loses the phase.
            player->AddDelayedEvent(300, [player]()
            {
                if (!player->IsInWorld())
                    return;

                if (player->IsAlive() && !player->GetVehicle())
                {
                    player->SetFallInformation(0, player->GetPositionZ());
                    player->CastSpell(player, SPELL_RECKONING_CANCEL_PHASE_AND_TELEPORT, true);
                }
                player->RemoveAurasDueToSpell(SPELL_RECKONING_FORCE_PHASE);
            });
        }

        me->DespawnOrUnsummon(credit ? 1 * IN_MILLISECONDS : 0);
    }

    EventMap _events;
    ObjectGuid _playerGUID;
    uint32 _seatChangeTimer = 0;
    uint32 _shotEntry = NPC_RECKONING_SYLVANAS;
    uint8 _boardTries = 0;
    int8 _shotSeat = RECKONING_SEAT_WIDE;
    bool _finished = false;
    bool _seated = false;
    bool _cameraSeen = false;
};

// 45112 - Koltira Deathweaver, 45113 - Reckoning Event Camera, 45114 - Portal to Undercity, 45127 - Your Doppelganger (The Reckoning)
// Actors only: passive, immune, never in combat; Sylvanas moves and voices them. Each goes once its player is gone or out of the scene.
struct npc_wpl_reckoning_actor : public ScriptedAI
{
    explicit npc_wpl_reckoning_actor(Creature* creature) : ScriptedAI(creature) { }

    void IsSummonedBy(Unit* summoner) override
    {
        _playerGUID = summoner->GetGUID();
        me->SetReactState(REACT_PASSIVE);
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);
        me->SetUInt32Value(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_NONE);
        if (me->GetEntry() == NPC_RECKONING_CAMERA)
            me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE);
    }

    void AttackStart(Unit* /*who*/) override { }
    void MoveInLineOfSight(Unit* /*who*/) override { }
    void EnterEvadeMode() override { }

    // The camera's seats are up to 4 yd above the floor (attachment offsets): the rider gets out on the ground beneath it
    void CalcExitVehiclePos(Position& pos) override
    {
        float x = me->GetPositionX(), y = me->GetPositionY(), z = me->GetPositionZ();
        me->UpdateGroundPositionZ(x, y, z);
        pos.Relocate(x, y, z, me->GetOrientation());
    }

    void UpdateAI(uint32 diff) override
    {
        if (_checkTimer > diff)
        {
            _checkTimer -= diff;
            return;
        }
        _checkTimer = 2 * IN_MILLISECONDS;

        Player* player = ObjectAccessor::GetPlayer(*me, _playerGUID);
        if (!player || !player->HasAura(SPELL_RECKONING_FORCE_PHASE) || !FindOwnActor(player, NPC_RECKONING_SYLVANAS))
            me->DespawnOrUnsummon();
    }

private:
    ObjectGuid _playerGUID;
    uint32 _checkTimer = 2 * IN_MILLISECONDS;
};

// 84259 - Mirror Image Aura (The Reckoning)
// The player's doppelganger takes the player's looks (effect 0, CLONE_CASTER) and weapons: effects 1 and 2 are script effects whose
// values are Copy Weapon 41055 and Copy Off-hand Weapon 45206, cast by the player on the double (spell_generic_clone_weapon). The
// condition only names the entry; another player's double can stand on the same spot, so the target is the caster's own.
class spell_wpl_reckoning_mirror_image : public SpellScript
{
    PrepareSpellScript(spell_wpl_reckoning_mirror_image);

    void SelectOwnDouble(WorldObject*& target)
    {
        if (Player* player = GetCaster()->ToPlayer())
            if (Creature* own = FindOwnActor(player, NPC_RECKONING_DOPPELGANGER, 40.0f))
                target = own;
    }

    void HandleCopyWeapon(SpellEffIndex effIndex)
    {
        PreventHitDefaultEffect(effIndex);
        if (Unit* target = GetHitUnit())
            GetCaster()->CastSpell(target, uint32(GetEffectValue()), true);
    }

    void Register() override
    {
        OnObjectTargetSelect += SpellObjectTargetSelectFn(spell_wpl_reckoning_mirror_image::SelectOwnDouble, EFFECT_0, TARGET_UNIT_NEARBY_ENTRY);
        OnObjectTargetSelect += SpellObjectTargetSelectFn(spell_wpl_reckoning_mirror_image::SelectOwnDouble, EFFECT_1, TARGET_UNIT_NEARBY_ENTRY);
        OnObjectTargetSelect += SpellObjectTargetSelectFn(spell_wpl_reckoning_mirror_image::SelectOwnDouble, EFFECT_2, TARGET_UNIT_NEARBY_ENTRY);
        OnEffectHitTarget += SpellEffectFn(spell_wpl_reckoning_mirror_image::HandleCopyWeapon, EFFECT_1, SPELL_EFFECT_SCRIPT_EFFECT);
        OnEffectHitTarget += SpellEffectFn(spell_wpl_reckoning_mirror_image::HandleCopyWeapon, EFFECT_2, SPELL_EFFECT_SCRIPT_EFFECT);
    }
};

// 84239 - The Reckoning: Chain 01, cast by the scene's portal: the Koltira of the same player's scene
class spell_wpl_reckoning_chain : public SpellScript
{
    PrepareSpellScript(spell_wpl_reckoning_chain);

    void SelectOwnKoltira(WorldObject*& target)
    {
        TempSummon* portal = GetCaster()->ToTempSummon();
        Player* player = portal ? ObjectAccessor::GetPlayer(*portal, portal->GetSummonerGUID()) : nullptr;
        if (Creature* own = player ? FindOwnActor(player, NPC_RECKONING_KOLTIRA) : nullptr)
            target = own;
    }

    void Register() override
    {
        OnObjectTargetSelect += SpellObjectTargetSelectFn(spell_wpl_reckoning_chain::SelectOwnKoltira, EFFECT_0, TARGET_UNIT_NEARBY_ENTRY);
    }
};

// 84214 - Channel Target Sylvanas, 84219 - Channel Target Koltira, 84221 - Channel Target Portal (The Reckoning)
// The seated player's aiming channel: the caster's own actor of the entry the condition names
class spell_wpl_reckoning_channel_target : public SpellScript
{
    PrepareSpellScript(spell_wpl_reckoning_channel_target);

    void SelectOwnActor(WorldObject*& target)
    {
        Player* player = GetCaster()->ToPlayer();
        if (!player)
            return;

        uint32 entry = NPC_RECKONING_SYLVANAS;
        if (GetSpellInfo()->Id == SPELL_RECKONING_CHANNEL_KOLTIRA)
            entry = NPC_RECKONING_KOLTIRA;
        else if (GetSpellInfo()->Id == SPELL_RECKONING_CHANNEL_PORTAL)
            entry = NPC_RECKONING_PORTAL;

        if (Creature* own = FindOwnActor(player, entry))
            target = own;
    }

    void Register() override
    {
        OnObjectTargetSelect += SpellObjectTargetSelectFn(spell_wpl_reckoning_channel_target::SelectOwnActor, EFFECT_0, TARGET_UNIT_NEARBY_ENTRY);
    }
};

// 84252 - The Reckoning: Force Phase
// Kept only while the player's scene Sylvanas is there: the aura is saved at logout, and without this a player who logged out
// mid-scene would come back alone in phase 269, without the camp Sylvanas (the quest's ender) and Koltira. Its coming and going
// re-evaluates the definitions that test it (23 Koltira, 26 Sylvanas).
class spell_wpl_reckoning_force_phase : public AuraScript
{
    PrepareAuraScript(spell_wpl_reckoning_force_phase);

    void CalcPeriodic(AuraEffect const* /*aurEff*/, bool& isPeriodic, int32& amplitude)
    {
        isPeriodic = true;
        amplitude = 3 * IN_MILLISECONDS;
    }

    void OnPeriodic(AuraEffect const* /*aurEff*/)
    {
        PreventDefaultAction();
        Player* player = GetTarget()->ToPlayer();
        if (player && player->IsInWorld() && !FindOwnActor(player, NPC_RECKONING_SYLVANAS))
            Remove();
    }

    void AfterApply(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        if (Player* player = GetTarget()->ToPlayer())
            RefreshAuraPhases(player);
    }

    void AfterRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        if (Player* player = GetTarget()->ToPlayer())
            RefreshAuraPhases(player);
    }

    void Register() override
    {
        DoEffectCalcPeriodic += AuraEffectCalcPeriodicFn(spell_wpl_reckoning_force_phase::CalcPeriodic, EFFECT_0, SPELL_AURA_PHASE);
        OnEffectPeriodic += AuraEffectPeriodicFn(spell_wpl_reckoning_force_phase::OnPeriodic, EFFECT_0, SPELL_AURA_PHASE);
        AfterEffectApply += AuraEffectApplyFn(spell_wpl_reckoning_force_phase::AfterApply, EFFECT_0, SPELL_AURA_PHASE, AURA_EFFECT_HANDLE_REAL);
        AfterEffectRemove += AuraEffectRemoveFn(spell_wpl_reckoning_force_phase::AfterRemove, EFFECT_0, SPELL_AURA_PHASE, AURA_EFFECT_HANDLE_REAL);
    }
};

/*######
## The Depravity of the Forsaken (27205, Alliance)
######*/

enum DepravityOfTheForsaken
{
    NPC_DEPRAVITY_THASSARIAN                    = 44453,
    NPC_DEPRAVITY_CAMERA                        = 45245,
    NPC_DEPRAVITY_ARADNE                        = 45246,
    NPC_DEPRAVITY_VALKYR                        = 45252,

    SPELL_DEPRAVITY_SUMMON_ARADNE               = 84484,    // SummonProperties 2993: personal
    SPELL_DEPRAVITY_SUMMON_VALKYR               = 84503,
    SPELL_DEPRAVITY_FORCE_PHASE                 = 84525,    // phase 272 on the camera's seat-0 passenger (TARGET_UNIT_PASSENGER_0)
    SPELL_DEPRAVITY_ARADNE_LIGHTNING            = 84532,

    // Depravity Event Camera 45245, Vehicle 1092: seat 0 (VehicleSeat 8486, CameraMode 51 "Western Plaguelands 4.x - Depravity 1"),
    // seat 1 (8493, CameraMode 52 "Depravity 2", the zoom); both usable by override (FlagsB 0x2000000), so the ride takes seat 0
    DEPRAVITY_SEAT_WIDE                         = 0,
    DEPRAVITY_SEAT_ZOOM                         = 1,

    TALK_THASSARIAN_VALKYR                      = 11,   // creature_text 44453 group 11, BroadcastText 45495, whispered

    EVENT_DEPRAVITY_WAIT_FOR_RIDER              = 1,
    EVENT_DEPRAVITY_LIGHTNING                   = 2,
    EVENT_DEPRAVITY_ZOOM                        = 3,
    EVENT_DEPRAVITY_VALKYR_LINE                 = 4,
    EVENT_DEPRAVITY_END                         = 5
};

// 45245 - Depravity Event Camera
// "We nearly have this battle won ... The Forsaken never stood a... What the hell is that!?" - "Find out what Thassarian is looking
// at." The quest has no objective and is complete on accept: the scene only shows what he saw, and the quest is handed in whether it
// played or not. Thassarian's accept (smart_scripts 44453 row 3) has the player summon the camera just north of him (84483, sniffed
// spot), which seats him. Seated, the camera gives him the battle's val'kyr layer (Force Phase 272, as the DB2 has it: on its seat-0
// passenger) and he summons Aradne and a val'kyr, his personal actors, 211 yd away over the town (sniffed spot; seen that far:
// creature_template.VisibilityDistance); Aradne's lightning, the zoom seat, Thassarian whispers "Is that a.. a val'kyr?", and the
// player is let out where the camera stands (13 s; timing ours, as MoP 9d69883b). The seats (8486 / 8493) lack CAN_ENTER_OR_EXIT, so
// the client offers no Leave Vehicle: the player is held for the scene's 13 s. Every other way out (logout, death, a lost ride, the
// camera gone) ends it once; Legion's seat change is asynchronous, so the gap after the zoom is no exit.
struct npc_wpl_depravity_camera : public ScriptedAI
{
    explicit npc_wpl_depravity_camera(Creature* creature) : ScriptedAI(creature) { }

    void IsSummonedBy(Unit* summoner) override
    {
        if (Player* player = summoner->ToPlayer())
            _playerGUID = player->GetGUID();

        me->SetReactState(REACT_PASSIVE);
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC | UNIT_FLAG_NOT_SELECTABLE);
        // The view starts at the camera: it stays where it was summoned (a flight movement, or Creature::UpdateMovementFlags would
        // put gravity back on its next update)
        me->SetFlightMovement(CreatureFlightMovementType::DisableGravity);
        me->SetCanFly(true);
        me->SetDisableGravity(true);

        _events.ScheduleEvent(EVENT_DEPRAVITY_WAIT_FOR_RIDER, 500);
    }

    void AttackStart(Unit* /*who*/) override { }
    void MoveInLineOfSight(Unit* /*who*/) override { }
    void EnterEvadeMode() override { }

    // Out on the ground beneath the camera
    void CalcExitVehiclePos(Position& pos) override
    {
        float x = me->GetPositionX(), y = me->GetPositionY(), z = me->GetPositionZ();
        me->UpdateGroundPositionZ(x, y, z);
        pos.Relocate(x, y, z, me->GetOrientation());
    }

    void UpdateAI(uint32 diff) override
    {
        if (_done)
            return;

        Player* player = ObjectAccessor::GetPlayer(*me, _playerGUID);
        if (!player || !player->IsInWorld())
        {
            // Logged out: the actors go on their own (npc_wpl_depravity_actor), the saved phase aura at the next login
            Finish(nullptr);
            return;
        }

        if (_seatChangeTimer)
            _seatChangeTimer = _seatChangeTimer > diff ? _seatChangeTimer - diff : 0;

        if (_started && player->GetVehicleBase() != me && !_seatChangeTimer)
        {
            Finish(player);
            return;
        }

        if (_started && player->GetVehicleBase() == me)
            _seatChangeTimer = 0;

        _events.Update(diff);
        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_DEPRAVITY_WAIT_FOR_RIDER:
                    if (player->GetVehicleBase() == me)
                        Start(player);
                    else if (++_boardTries < 10)
                    {
                        // The ride (asynchronous) takes the first seat usable by override; if it did not, seat 0 is named once
                        if (_boardTries == 4 && !player->GetVehicle() && player->IsAlive())
                            player->EnterVehicle(me, DEPRAVITY_SEAT_WIDE);
                        _events.ScheduleEvent(EVENT_DEPRAVITY_WAIT_FOR_RIDER, 500);
                    }
                    else
                        Finish(player);
                    break;
                case EVENT_DEPRAVITY_LIGHTNING:
                    if (Creature* aradne = ObjectAccessor::GetCreature(*me, _aradneGUID))
                        aradne->CastSpell(aradne, SPELL_DEPRAVITY_ARADNE_LIGHTNING, true);
                    _events.ScheduleEvent(EVENT_DEPRAVITY_LIGHTNING, 3000);
                    break;
                case EVENT_DEPRAVITY_ZOOM:
                    if (player->GetVehicleBase() == me && player->GetTransSeat() != DEPRAVITY_SEAT_ZOOM)
                    {
                        _seatChangeTimer = 3 * IN_MILLISECONDS;
                        player->ChangeSeat(DEPRAVITY_SEAT_ZOOM);
                        player->RemoveAurasDueToSpell(VEHICLE_SPELL_PARACHUTE);
                    }
                    _events.ScheduleEvent(EVENT_DEPRAVITY_VALKYR_LINE, 1000);
                    break;
                case EVENT_DEPRAVITY_VALKYR_LINE:
                {
                    // The camp Thassarian, not a summoned copy (scope A's Gandling scene summons some)
                    std::list<Creature*> thassarians;
                    me->GetCreatureListWithEntryInGrid(thassarians, NPC_DEPRAVITY_THASSARIAN, 30.0f);
                    for (Creature* thassarian : thassarians)
                        if (!thassarian->isSummon() && thassarian->IsAlive())
                        {
                            TalkToPlayer(thassarian, TALK_THASSARIAN_VALKYR, player);
                            break;
                        }
                    _events.ScheduleEvent(EVENT_DEPRAVITY_END, 7000);
                    break;
                }
                case EVENT_DEPRAVITY_END:
                    Finish(player);
                    return;
                default:
                    break;
            }

            if (_done)
                return;
        }
    }

private:
    void Start(Player* player)
    {
        _started = true;

        me->CastSpell(player, SPELL_DEPRAVITY_FORCE_PHASE, true);
        if (!player->HasAura(SPELL_DEPRAVITY_FORCE_PHASE))
            me->AddAura(SPELL_DEPRAVITY_FORCE_PHASE, player);
        player->CastSpell(player, SPELL_DEPRAVITY_SUMMON_ARADNE, true);
        player->CastSpell(player, SPELL_DEPRAVITY_SUMMON_VALKYR, true);
        if (Creature* aradne = FindOwnActor(player, NPC_DEPRAVITY_ARADNE, 250.0f))
            _aradneGUID = aradne->GetGUID();
        if (Creature* valkyr = FindOwnActor(player, NPC_DEPRAVITY_VALKYR, 250.0f))
            _valkyrGUID = valkyr->GetGUID();

        _events.ScheduleEvent(EVENT_DEPRAVITY_LIGHTNING, 1000);
        _events.ScheduleEvent(EVENT_DEPRAVITY_ZOOM, 5000);
    }

    // Lets the player out on the ground beneath the camera (no teleport follows: nothing cuts the exit's jump) and takes the phase
    // off; then the camera goes
    void Finish(Player* player)
    {
        if (_done)
            return;
        _done = true;
        _events.Reset();

        for (ObjectGuid const& guid : { _aradneGUID, _valkyrGUID })
            if (Creature* actor = ObjectAccessor::GetCreature(*me, guid))
                actor->DespawnOrUnsummon();

        if (player)
        {
            if (player->GetVehicleBase() == me)
                player->ExitVehicle();
            else if (_seatChangeTimer)
                me->RemoveAurasByType(SPELL_AURA_CONTROL_VEHICLE, player->GetGUID());
            player->RemoveAurasDueToSpell(SPELL_DEPRAVITY_FORCE_PHASE);
        }

        me->DespawnOrUnsummon(500);
    }

    EventMap _events;
    ObjectGuid _playerGUID;
    ObjectGuid _aradneGUID;
    ObjectGuid _valkyrGUID;
    uint32 _seatChangeTimer = 0;
    uint8 _boardTries = 0;
    bool _started = false;
    bool _done = false;
};

// 45246 - Aradne, 45252 - Val'kyr (The Depravity of the Forsaken): actors in the air, passive, never in combat, gone with the camera
struct npc_wpl_depravity_actor : public ScriptedAI
{
    explicit npc_wpl_depravity_actor(Creature* creature) : ScriptedAI(creature) { }

    void IsSummonedBy(Unit* summoner) override
    {
        _playerGUID = summoner->GetGUID();
        me->SetReactState(REACT_PASSIVE);
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);
        me->SetFlightMovement(CreatureFlightMovementType::DisableGravity);
        me->SetCanFly(true);
        me->SetDisableGravity(true);
    }

    void AttackStart(Unit* /*who*/) override { }
    void MoveInLineOfSight(Unit* /*who*/) override { }
    void EnterEvadeMode() override { }

    void UpdateAI(uint32 diff) override
    {
        if (_checkTimer > diff)
        {
            _checkTimer -= diff;
            return;
        }
        _checkTimer = 2 * IN_MILLISECONDS;

        Player* player = ObjectAccessor::GetPlayer(*me, _playerGUID);
        if (!player || !player->HasAura(SPELL_DEPRAVITY_FORCE_PHASE) || !FindOwnActor(player, NPC_DEPRAVITY_CAMERA, 50.0f))
            me->DespawnOrUnsummon();
    }

private:
    ObjectGuid _playerGUID;
    uint32 _checkTimer = 2 * IN_MILLISECONDS;
};

// 84525 - The Depravity of the Forsaken: Force Phase
// Kept only while the player's scene camera is there: a player who logged out mid-scene gets the saved aura back at login and would
// stay in the val'kyr layer (272) before the quest's turn-in gives it to him
class spell_wpl_depravity_force_phase : public AuraScript
{
    PrepareAuraScript(spell_wpl_depravity_force_phase);

    void CalcPeriodic(AuraEffect const* /*aurEff*/, bool& isPeriodic, int32& amplitude)
    {
        isPeriodic = true;
        amplitude = 3 * IN_MILLISECONDS;
    }

    void OnPeriodic(AuraEffect const* /*aurEff*/)
    {
        PreventDefaultAction();
        Player* player = GetTarget()->ToPlayer();
        if (player && player->IsInWorld() && !FindOwnActor(player, NPC_DEPRAVITY_CAMERA, 50.0f))
            Remove();
    }

    void Register() override
    {
        DoEffectCalcPeriodic += AuraEffectCalcPeriodicFn(spell_wpl_depravity_force_phase::CalcPeriodic, EFFECT_0, SPELL_AURA_PHASE);
        OnEffectPeriodic += AuraEffectPeriodicFn(spell_wpl_depravity_force_phase::OnPeriodic, EFFECT_0, SPELL_AURA_PHASE);
    }
};

void AddSC_wpl_andorhal_second()
{
    new at_wpl_lurids_body();
    RegisterCreatureAI(npc_wpl_ebon_gargoyle);
    RegisterSpellScript(spell_wpl_ride_gargoyle);
    RegisterAuraScript(spell_wpl_ride_gargoyle_seat);
    RegisterCreatureAI(npc_wpl_sylvanas_andorhal);
    RegisterCreatureAI(npc_wpl_reckoning_sylvanas);
    RegisterCreatureAI(npc_wpl_reckoning_actor);
    RegisterSpellScript(spell_wpl_reckoning_mirror_image);
    RegisterSpellScript(spell_wpl_reckoning_chain);
    RegisterSpellScript(spell_wpl_reckoning_channel_target);
    RegisterAuraScript(spell_wpl_reckoning_force_phase);
    RegisterCreatureAI(npc_wpl_depravity_camera);
    RegisterCreatureAI(npc_wpl_depravity_actor);
    RegisterAuraScript(spell_wpl_depravity_force_phase);
}
