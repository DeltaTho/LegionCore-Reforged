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

void AddSC_wpl_andorhal_second()
{
    new at_wpl_lurids_body();
    RegisterCreatureAI(npc_wpl_ebon_gargoyle);
    RegisterSpellScript(spell_wpl_ride_gargoyle);
    RegisterAuraScript(spell_wpl_ride_gargoyle_seat);
}
