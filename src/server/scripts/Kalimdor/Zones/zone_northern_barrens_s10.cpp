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

/* Northern Barrens, Ratchet: the river ride, the Blackpool and the mutiny (port section S10)
 *
 *   26769 Raging River Ride   npc_nb_riverboat: the stop of Legion's own riverboat ride (44055).
 *   14063 Mutiny, Mon!        npc_nb_tony_two_tusk, npc_nb_alicia_cuthbert, npc_nb_southsea_mutineer: the mutiny on the Maiden's
 *                             Dagger after Legion's horn and summon.
 *
 * Research: internal notes plan.md "S10", dossiers\D-F.md rows 26769 / 14063 / 24934 / 887 and F-5..F-7, the
 * coder report coders\S10-ratchet-river-ride-blackpool-mutiny-free.md. MoP's zone_ratchet.cpp (MoP 5.4.8 baea91a8) is
 * evidence of how the ride plays; Legion keeps its own vehicle, boarding and route.
 */

#include "ScriptMgr.h"
#include "ScriptedCreature.h"
#include "SmartAI.h"
#include "SmartScript.h"
#include "Player.h"
#include "MotionMaster.h"
#include "TemporarySummon.h"
#include "Vehicle.h"
#include "ObjectAccessor.h"
#include <list>
#include <iterator>
#include <vector>

// ---------------------------------------------------------------------------------------------------------------------------
// 44055 Riverboat (Raging River Ride 26769; vehicle 1011: seat 0 8330 and seat 1 8331, both CAN_ENTER_OR_EXIT, neither controls)
//
// Legion's ride (kept): clicking the parked boat 44057 casts 82457 from the parked boat at the clicker (spellclick cast flags 2),
// which summons this boat at the parked boat's spot as the parked boat's minion (SummonProperties 161, Map::SummonCreature
// UNIT_MASK_MINION) and has the clicker cast the ride spell on it (Spell::EffectSummonType, SUMMON_CATEGORY_VEHICLE). Horton's
// copy 44058 is the boat's accessory in seat 1 (vehicle_template_accessory), the player takes seat 0. The boat's SmartAI starts
// smart waypoints 44055 (17 points, every leg over water) on spawn and has Horton speak at points 7, 9, 11, 14 and 16; 44057's
// SmartAI gives the board credit 44054 on the click.
//
// What the player sees at the stop (sourced: video DQKchWmk8v4, 5.4.8, "put off on a wooden pier on the west bank, the boat sails
// off"; Horton's last line BT 44390 "We're pulling up near your stop. Head due west along the road..."): at the last waypoint,
// which lies at the west bank's pier, he is set down on the pier's deck, and the boat sails off with Horton aboard and is gone.
// Ours: the spot on the deck (the pier's planks at 18.6, 3 yd from the last waypoint, read in the vmaps), the three sail-off legs
// (over water, from MoP's route), the 2 s before the boat leaves.
//
// Legion's code: the player is the boat's passenger, not its owner (the owner is the parked boat), so Unit::_ExitVehicle does
// not despawn the boat when he leaves; _ExitVehicle asks CalcExitVehiclePos for the spot, otherwise the boat's own position
// (at the water's surface, in the pier's planks). Before this script the boat's SmartAI made it invisible 3 s after arriving
// with the player still seated and dropped him there 5 s later (Legion's row 44055/1, replaced by this).
// An early exit (the seat's leave button, logout) keeps Legion's behaviour: the player is let off where the boat is, the
// credit stays, the boat sails on alone to the pier and off; the parked boat can be clicked again until the quest is handed in.
// ---------------------------------------------------------------------------------------------------------------------------
enum RiverboatData
{
    PATH_RIVERBOAT              = 44055,
    POINT_RIVERBOAT_LAST        = 17,
    POINT_RIVERBOAT_SAIL_OFF    = 101,      // 101..103, MovePoint ids past the smart path's
    EVENT_RIVERBOAT_SAIL_OFF    = 1,
    EVENT_RIVERBOAT_FAILSAFE    = 2,
};

static Position const RiverboatPierDrop = { 1006.0f, -3803.5f, 18.7f, 1.2f };   // the pier's deck; 1.2 faces Nozzlepot's
static float const RiverboatPierRange   = 25.0f;                                // an exit this near the pier lands on it
static Position const RiverboatSailOff[] =
{
    { 1040.0f, -3862.0f, 17.88f },
    { 1080.0f, -3884.0f, 17.88f },
    { 1120.0f, -3895.0f, 17.88f },
};

struct npc_nb_riverboat : public SmartAI
{
    explicit npc_nb_riverboat(Creature* creature) : SmartAI(creature) { }

    void MovementInform(uint32 type, uint32 id) override
    {
        // read before the base: the path id is cleared when the path ends (SmartAI::EndPath, on the next update)
        bool const arrived = type == POINT_MOTION_TYPE && id == POINT_RIVERBOAT_LAST && !_arrived
            && GetScript()->GetPathId() == PATH_RIVERBOAT;

        SmartAI::MovementInform(type, id);

        if (type != POINT_MOTION_TYPE)
            return;

        if (arrived)
        {
            _arrived = true;
            SetDownPlayers();
            _events.ScheduleEvent(EVENT_RIVERBOAT_SAIL_OFF, 2000);
            _events.ScheduleEvent(EVENT_RIVERBOAT_FAILSAFE, 30000);
            return;
        }

        if (id >= POINT_RIVERBOAT_SAIL_OFF && id < POINT_RIVERBOAT_SAIL_OFF + std::size(RiverboatSailOff))
        {
            uint32 const next = id - POINT_RIVERBOAT_SAIL_OFF + 1;
            if (next < std::size(RiverboatSailOff))
                me->GetMotionMaster()->MovePoint(POINT_RIVERBOAT_SAIL_OFF + next, RiverboatSailOff[next], false);
            else
                Leave();
        }
    }

    void CalcExitVehiclePos(Position& pos) override
    {
        if (me->GetExactDist2d(RiverboatPierDrop.GetPositionX(), RiverboatPierDrop.GetPositionY()) <= RiverboatPierRange)
            pos.Relocate(RiverboatPierDrop);
    }

    void UpdateAI(uint32 diff) override
    {
        SmartAI::UpdateAI(diff);

        if (!_arrived)
            return;

        _events.Update(diff);
        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_RIVERBOAT_SAIL_OFF:
                    SetDownPlayers();   // anyone who boarded the last 2 s (none can: the moving boat has no click)
                    me->GetMotionMaster()->MovePoint(POINT_RIVERBOAT_SAIL_OFF, RiverboatSailOff[0], false);
                    break;
                case EVENT_RIVERBOAT_FAILSAFE:  // the sail-off legs take ~20 s; never leave the boat on the river
                    Leave();
                    break;
                default:
                    break;
            }
        }
    }

private:
    std::vector<Unit*> Passengers() const
    {
        std::vector<Unit*> passengers;
        if (Vehicle* kit = me->GetVehicleKit())
            for (auto const& seat : kit->Seats)
                if (Unit* passenger = kit->GetPassenger(seat.first))
                    passengers.push_back(passenger);
        return passengers;
    }

    // every player aboard leaves his seat; CalcExitVehiclePos puts him on the pier
    void SetDownPlayers()
    {
        for (Unit* passenger : Passengers())
            if (passenger->IsPlayer())
                passenger->ExitVehicle();
    }

    // Horton's copy goes with the boat, at once (an accessory left by its vehicle would stand 2 s on the water)
    void Leave()
    {
        if (_left)
            return;
        _left = true;

        SetDownPlayers();
        for (Unit* passenger : Passengers())
            if (TempSummon* summon = passenger->ToTempSummon())
                summon->UnSummon();

        me->DespawnOrUnsummon(100);     // not from inside its own movement callback
    }

    EventMap _events;
    bool _arrived = false;
    bool _left = false;
};

// ---------------------------------------------------------------------------------------------------------------------------
// Mutiny, Mon! (14063): Tony Two-Tusk takes the Maiden's Dagger from Alicia Cuthbert
//
// Legion's start is kept: the Pirate Signal Horn 46838 casts 66204 near the ship (spell focus 1617, the Maiden's Dagger
// 301018), refused while a Tony 34749 stands within 50 yd (conditions 17/66204: the lock, one mutiny at a time on the ship);
// its event 21888 has the horn blower summon Tony's copy on the main deck for 240 s (event_scripts, TIMED_OR_DEAD_DESPAWN).
// The credit spell is Legion's too: 66226 Mutiny Complete, KILL_CREDIT2 34782 to every unit within 25 yd of the caster
// (TARGET_UNIT_SRC_AREA_ENTRY with no condition: Spell.cpp WorldObjectSpellTargetCheck takes any unit; a player without the
// quest in progress gets nothing from it), plus the plain kill credit of Alicia for whoever kills her.
//
// What the player sees (sourced: beta comment [+24], comments 2011-03-29 [+4] and reply [+2], 2012-01-14 [+4], the wiki, BT
// 35072-35085): Alicia is not on the ship until the horn sounds. On the horn a boss emote "Mutiny!"; Tony and his men fall on
// the pirates on deck, Tony yelling "C'mon mates! Take the ship and give no quarter!"; then "Right, Cuthbert should be below
// decks. Come with me, mon!" and he goes below; at her cabin "There she is, mon! Let's finish this business.", Alicia "I
// should've known you were behind this, Two-Tusk. Have at it, traitor!" and they fight; he may call "Help me out here, mon!";
// she dies with "Cap'n Garvey will hear of this!"; Tony "I'm countin' on it!", "We did it! The Maiden's Dagger is mine, all
// mine!" with the credit to everyone near ("follow him into the cabin to get the quest complete"), "You tell Dizzywig that I'm
// open to negotiations....". If Tony dies the quest fails; Alicia "Another mutiny put to rest. Now get this blood off my decks!".
// Ours: the four mutineers' spots on deck (the ends of MoP's sniff copies of their paths), the deck fight's 8-20 s, Tony's way
// below decks = Legion's smart waypoints 34749 (points 1-9) and its two lines at points 1 and 8 (Legion's rows), the 2 s before
// the duel, Tony's damage x2 to Alicia and x1/3 from creatures (MoP's balance: alone he wins in about a minute), "Help me" under
// 70 %, who fails (players with the quest in progress within 60 yd of Tony), 60 s with no player within 60 yd ends the event,
// the crew and Tony leave 30 s after the credit, a 25 s failsafe puts Tony at the cabin should his walk be interrupted.
// Factions (7.3.5 FactionTemplate): Tony's copy and his crew 106 (friendly to the Horde, hostile to the Alliance, to 230 and to
// 14), Alicia 7 until the fight, then 14 (Legion's own rows set 14). The deck's Cutthroats and Privateers (230) fight the crew;
// the Cannoneers fight them too since their template has the TDBs' 230 (S12; MoP turned them to 230 for the event alone).
// The static giver on Fray Island (guid 87440) runs the same script and keeps the plain behaviour: only a summoned copy
// (IsSummon) plays the event.
// ---------------------------------------------------------------------------------------------------------------------------
enum MutinyMon
{
    QUEST_MUTINY_MON                = 14063,
    NPC_ALICIA_CUTHBERT             = 34782,
    NPC_SOUTHSEA_MUTINEER           = 34790,
    SPELL_MUTINY_COMPLETE           = 66226,

    FACTION_MUTINEERS               = 106,
    FACTION_ALICIA_FIGHTING         = 14,

    // creature_text 34749 (0-3 Legion's)
    SAY_TONY_TAKE_THE_SHIP          = 0,        // BT 35072 (yell)
    SAY_TONY_BELOW_DECKS            = 1,        // BT 35073
    SAY_TONY_THERE_SHE_IS           = 2,        // BT 35076
    SAY_TONY_WE_DID_IT              = 3,        // BT 35084
    EMOTE_TONY_MUTINY               = 4,        // BT 35074 (boss emote)
    SAY_TONY_HELP_ME                = 5,        // BT 35082
    SAY_TONY_COUNTING_ON_IT         = 6,        // BT 35083
    SAY_TONY_TELL_DIZZYWIG          = 7,        // BT 35085
    // creature_text 34782 (0-1 Legion's)
    SAY_ALICIA_TRAITOR              = 0,        // BT 35078
    SAY_ALICIA_GARVEY_WILL_HEAR     = 1,        // BT 35080
    SAY_ALICIA_ANOTHER_MUTINY       = 2,        // BT 35079

    ACTION_ALICIA_FIGHT             = 1,
    ACTION_ALICIA_GLOAT             = 2,

    POINT_TONY_WALK                 = 1,        // 1..9 = Legion's waypoints 34749
    POINT_TONY_BELOW_DECKS_SAY      = 1,
    POINT_TONY_THERE_SHE_IS         = 8,

    EVENT_TONY_SHOUT                = 1,
    EVENT_TONY_DECK_CHECK,
    EVENT_TONY_GO_BELOW,
    EVENT_TONY_WALK_TIMEOUT,
    EVENT_TONY_DUEL,
    EVENT_TONY_COUNTING_ON_IT,
    EVENT_TONY_WE_DID_IT,
    EVENT_TONY_TELL_DIZZYWIG,
    EVENT_TONY_LEAVE,
    EVENT_TONY_PLAYER_CHECK,
    EVENT_TONY_CLEANUP,

    EVENT_ALICIA_TONY_CHECK         = 1,
};

static Position const TonyWalkPath[] =             // Legion's smart waypoints 34749, main deck -> stair -> lower deck -> cabin
{
    { -1666.56f, -4376.40f, 10.5638f },
    { -1657.32f, -4377.66f, 10.3605f },
    { -1657.96f, -4383.52f,  7.7353f },
    { -1658.74f, -4389.40f,  5.3069f },
    { -1663.05f, -4388.67f,  5.3076f },
    { -1669.99f, -4381.35f,  5.3076f },
    { -1669.16f, -4376.82f,  5.3076f },
    { -1663.23f, -4377.04f,  5.3076f },
    { -1649.79f, -4380.91f,  5.3072f },
};
static Position const AliciaCabinPos      = { -1642.11f, -4383.71f, 5.38813f, 2.33874f };   // Legion's static Alicia (201141)
static Position const MutineerDeckPos[]   =
{
    { -1670.9f, -4375.8f, 10.59f, 4.71f },
    { -1650.4f, -4385.7f, 16.43f, 3.14f },
    { -1672.4f, -4387.4f, 10.61f, 1.57f },
    { -1690.5f, -4385.7f, 10.79f, 0.00f },
};
// Alicia's and the crew's hard life time: longer than Tony's copy's 240 s (event 21888), whose timer pauses in combat; they
// leave with him anyway (their 2 s check), this only bounds a lost copy
static uint32 const MutinyEventLifetime     = 600 * IN_MILLISECONDS;
static float const  MutinyPlayerRange       = 60.0f;
static uint32 const MutinyNoPlayerAbortTicks = 12;                      // x 5 s

// 34782 Alicia Cuthbert (only the event's summon exists; Legion's static copy 201141 is removed)
struct npc_nb_alicia_cuthbert : public ScriptedAI
{
    explicit npc_nb_alicia_cuthbert(Creature* creature) : ScriptedAI(creature) { }

    void IsSummonedBy(Unit* summoner) override
    {
        if (summoner)
            _tonyGUID = summoner->GetGUID();
        // out of reach until Tony comes for her (she duels him: "Alicia (only now) duels him"); otherwise a player first in
        // the cabin would beat a passive, silent Alicia for the credit. Until then a click shows her template's gossip
        // (menu 34782, npc_text 14631 "Do not trifle with me, $r.")
        me->SetReactState(REACT_PASSIVE);
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);
        me->setActive(true);
        _events.ScheduleEvent(EVENT_ALICIA_TONY_CHECK, 2000);
    }

    void DoAction(int32 action) override
    {
        switch (action)
        {
            case ACTION_ALICIA_FIGHT:
                if (_fighting || !me->IsAlive())
                    return;
                _fighting = true;
                Talk(SAY_ALICIA_TRAITOR);
                me->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);
                me->RemoveFlag(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_GOSSIP);
                me->setFaction(FACTION_ALICIA_FIGHTING);
                me->SetReactState(REACT_AGGRESSIVE);
                if (Creature* tony = ObjectAccessor::GetCreature(*me, _tonyGUID))
                    AttackStart(tony);
                break;
            case ACTION_ALICIA_GLOAT:
                if (me->IsAlive())
                    Talk(SAY_ALICIA_ANOTHER_MUTINY);
                break;
            default:
                break;
        }
    }

    void DamageTaken(Unit* attacker, uint32& damage, DamageEffectType /*dmgType*/) override
    {
        if (attacker && attacker->GetGUID() == _tonyGUID)
            damage *= 2;
    }

    void JustDied(Unit* /*killer*/) override
    {
        Talk(SAY_ALICIA_GARVEY_WILL_HEAR);
    }

    // she stays in her cabin; an evade reloads the addon, not the faction
    void EnterEvadeMode() override
    {
        if (!_fighting)
            return;
        ScriptedAI::EnterEvadeMode();
        me->setFaction(FACTION_ALICIA_FIGHTING);
    }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);
        if (_events.ExecuteEvent() == EVENT_ALICIA_TONY_CHECK)
        {
            // the event is Tony's: when his copy is gone (despawned, unsummoned at the end of its time), so is she
            Creature* tony = ObjectAccessor::GetCreature(*me, _tonyGUID);
            if (!tony || !tony->IsInWorld())
            {
                me->DespawnOrUnsummon();
                return;
            }
            _events.ScheduleEvent(EVENT_ALICIA_TONY_CHECK, 2000);
        }

        if (!UpdateVictim())
            return;
        DoMeleeAttackIfReady();
    }

private:
    EventMap _events;
    ObjectGuid _tonyGUID;
    bool _fighting = false;
};

// 34790 Southsea Mutineer: Tony's crew on deck; leaves when his copy is gone
struct npc_nb_southsea_mutineer : public ScriptedAI
{
    explicit npc_nb_southsea_mutineer(Creature* creature) : ScriptedAI(creature) { }

    void IsSummonedBy(Unit* summoner) override
    {
        if (summoner)
            _tonyGUID = summoner->GetGUID();
        me->SetHomePosition(me->GetPosition());
        me->setActive(true);
        _checkTimer = 2000;
    }

    void UpdateAI(uint32 diff) override
    {
        if (_checkTimer <= diff)
        {
            Creature* tony = ObjectAccessor::GetCreature(*me, _tonyGUID);
            if (!tony || !tony->IsInWorld())
            {
                me->DespawnOrUnsummon();
                return;
            }
            _checkTimer = 2000;
        }
        else
            _checkTimer -= diff;

        if (!UpdateVictim())
            return;
        DoMeleeAttackIfReady();
    }

private:
    ObjectGuid _tonyGUID;
    uint32 _checkTimer = 2000;
};

// 34749 Tony Two-Tusk
struct npc_nb_tony_two_tusk : public ScriptedAI
{
    enum State { STATE_NONE, STATE_DECK, STATE_WALK, STATE_CABIN, STATE_DUEL, STATE_OUTRO, STATE_DONE };

    explicit npc_nb_tony_two_tusk(Creature* creature) : ScriptedAI(creature) { }

    bool IsEventCopy() const { return me->isSummon(); }

    void IsSummonedBy(Unit* /*summoner*/) override
    {
        if (_state != STATE_NONE)
            return;

        _state = STATE_DECK;
        me->SetUInt32Value(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_NONE);
        me->setFaction(FACTION_MUTINEERS);
        me->setActive(true);
        me->SetHomePosition(me->GetPosition());
        me->SetReactState(REACT_AGGRESSIVE);
        Talk(EMOTE_TONY_MUTINY);

        // Alicia appears in her cabin with the horn
        if (TempSummon* alicia = me->SummonCreature(NPC_ALICIA_CUTHBERT, AliciaCabinPos, TEMPSUMMON_TIMED_DESPAWN, MutinyEventLifetime))
            _aliciaGUID = alicia->GetGUID();

        // his crew on deck, at the pirates
        for (Position const& pos : MutineerDeckPos)
            if (TempSummon* mutineer = me->SummonCreature(NPC_SOUTHSEA_MUTINEER, pos, TEMPSUMMON_TIMED_DESPAWN, MutinyEventLifetime))
                _crew.push_back(mutineer->GetGUID());

        _events.ScheduleEvent(EVENT_TONY_SHOUT, 1000);
        _events.ScheduleEvent(EVENT_TONY_DECK_CHECK, 8000);
        _events.ScheduleEvent(EVENT_TONY_GO_BELOW, 20000);
        _events.ScheduleEvent(EVENT_TONY_PLAYER_CHECK, 5000);
    }

    void SummonedCreatureDies(Creature* summon, Unit* /*killer*/) override
    {
        if (summon->GetGUID() != _aliciaGUID)
            return;

        if (_state == STATE_CABIN || _state == STATE_DUEL)
            Victory();
        else if (_state == STATE_DECK || _state == STATE_WALK)
            _aliciaDead = true;     // Tony finishes his walk to the cabin first, so the 25 yd credit reaches the players there
    }

    void MovementInform(uint32 type, uint32 id) override
    {
        if (!IsEventCopy() || type != POINT_MOTION_TYPE || _state != STATE_WALK)
            return;
        if (id < POINT_TONY_WALK || id >= POINT_TONY_WALK + std::size(TonyWalkPath))
            return;

        if (id == POINT_TONY_BELOW_DECKS_SAY)
            Talk(SAY_TONY_BELOW_DECKS);
        else if (id == POINT_TONY_THERE_SHE_IS && !_aliciaDead)
            Talk(SAY_TONY_THERE_SHE_IS);

        uint32 const next = id - POINT_TONY_WALK + 1;
        if (next < std::size(TonyWalkPath))
        {
            me->GetMotionMaster()->MovePoint(POINT_TONY_WALK + next, TonyWalkPath[next], false);
            return;
        }

        ArriveAtCabin();
    }

    void AttackStart(Unit* who) override
    {
        if (!IsEventCopy() || _state == STATE_DECK || _state == STATE_DUEL)
            ScriptedAI::AttackStart(who);
    }

    void MoveInLineOfSight(Unit* who) override
    {
        if (!IsEventCopy() || _state == STATE_DECK || _state == STATE_DUEL)
            ScriptedAI::MoveInLineOfSight(who);
    }

    // the copy never walks home or reloads the giver's addon: it only drops the fight
    void EnterEvadeMode() override
    {
        if (!IsEventCopy())
        {
            ScriptedAI::EnterEvadeMode();
            return;
        }
        me->CombatStop(true);
        me->DeleteThreatList();
        if (_state == STATE_DUEL)    // Alicia still stands: back at her
            if (Creature* alicia = ObjectAccessor::GetCreature(*me, _aliciaGUID))
                if (alicia->IsAlive())
                    ScriptedAI::AttackStart(alicia);
    }

    void DamageTaken(Unit* attacker, uint32& damage, DamageEffectType /*dmgType*/) override
    {
        if (!IsEventCopy() || !attacker || !attacker->IsCreature() || attacker->IsControlledByPlayer())
            return;

        damage /= 3;
        if (_state == STATE_DUEL && !_askedForHelp && me->HealthBelowPctDamaged(70, damage))
        {
            _askedForHelp = true;
            Talk(SAY_TONY_HELP_ME);
        }
    }

    void JustDied(Unit* /*killer*/) override
    {
        if (!IsEventCopy())
            return;

        // sourced: "It's possible to fail the quest if an Alliance player ... kills Tony Two-Tusk" (2011-03-29 [+4]).
        // Ours: who took part = players with the quest in progress within 60 yd of Tony (the ship and its pier).
        if (_state != STATE_OUTRO)
        {
            std::list<Player*> players;
            me->GetPlayerListInGrid(players, MutinyPlayerRange);
            for (Player* player : players)
                if (player->GetQuestStatus(QUEST_MUTINY_MON) == QUEST_STATUS_INCOMPLETE)
                    player->FailQuest(QUEST_MUTINY_MON);

            if (Creature* alicia = ObjectAccessor::GetCreature(*me, _aliciaGUID))
                alicia->AI()->DoAction(ACTION_ALICIA_GLOAT);
        }

        _state = STATE_DONE;
        _events.Reset();
        DespawnSummons(5000);
    }

    void UpdateAI(uint32 diff) override
    {
        if (!IsEventCopy())
        {
            if (!UpdateVictim())
                return;
            DoMeleeAttackIfReady();
            return;
        }

        if (_state == STATE_NONE || _state == STATE_DONE)
            return;

        _events.Update(diff);
        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_TONY_SHOUT:
                    Talk(SAY_TONY_TAKE_THE_SHIP);
                    if (Unit* target = me->SelectNearestTarget(30.0f))
                        AttackStart(target);
                    break;
                case EVENT_TONY_DECK_CHECK:     // the deck is clear when no hostile is within 30 yd of him
                    if (me->isInCombat() || me->SelectNearestTarget(30.0f))
                        _events.ScheduleEvent(EVENT_TONY_DECK_CHECK, 2000);
                    else
                        GoBelowDecks();
                    break;
                case EVENT_TONY_GO_BELOW:
                    GoBelowDecks();
                    break;
                case EVENT_TONY_WALK_TIMEOUT:   // a stun, knock-back or fight replaced his walk: he is put at the cabin
                    if (_state == STATE_WALK)
                    {
                        me->StopMoving();
                        Position pos = TonyWalkPath[std::size(TonyWalkPath) - 1];
                        pos.SetOrientation(pos.GetAngle(&AliciaCabinPos));
                        me->NearTeleportTo(pos);
                        ArriveAtCabin();
                    }
                    break;
                case EVENT_TONY_DUEL:
                    StartDuel();
                    break;
                case EVENT_TONY_COUNTING_ON_IT:
                    Talk(SAY_TONY_COUNTING_ON_IT);
                    break;
                case EVENT_TONY_WE_DID_IT:
                    Talk(SAY_TONY_WE_DID_IT);
                    DoCast(me, SPELL_MUTINY_COMPLETE, true);
                    break;
                case EVENT_TONY_TELL_DIZZYWIG:
                    Talk(SAY_TONY_TELL_DIZZYWIG);
                    break;
                case EVENT_TONY_LEAVE:
                    Leave();
                    return;
                case EVENT_TONY_PLAYER_CHECK:   // nobody near for 60 s: the event ends (no fail)
                {
                    std::list<Player*> players;
                    me->GetPlayerListInGrid(players, MutinyPlayerRange);
                    _noPlayerTicks = players.empty() ? _noPlayerTicks + 1 : 0;
                    if (_noPlayerTicks >= MutinyNoPlayerAbortTicks && _state != STATE_OUTRO)
                    {
                        Leave();
                        return;
                    }
                    _events.ScheduleEvent(EVENT_TONY_PLAYER_CHECK, 5000);
                    break;
                }
                default:
                    break;
            }
        }

        if (_state != STATE_DECK && _state != STATE_DUEL)
            return;
        if (!UpdateVictim())
            return;
        DoMeleeAttackIfReady();
    }

private:
    void GoBelowDecks()
    {
        if (_state != STATE_DECK)
            return;
        _state = STATE_WALK;
        _events.CancelEvent(EVENT_TONY_DECK_CHECK);
        _events.CancelEvent(EVENT_TONY_GO_BELOW);
        me->SetReactState(REACT_PASSIVE);
        me->CombatStop(true);
        me->DeleteThreatList();
        me->getHostileRefManager().deleteReferences();     // the deck pirates drop him too, so they don't follow him below
        me->SetFullHealth();
        me->SetWalk(false);
        me->GetMotionMaster()->MovePoint(POINT_TONY_WALK, TonyWalkPath[0], false);
        _events.ScheduleEvent(EVENT_TONY_WALK_TIMEOUT, 25000);
    }

    void ArriveAtCabin()
    {
        if (_state != STATE_WALK)
            return;
        _state = STATE_CABIN;
        _events.CancelEvent(EVENT_TONY_WALK_TIMEOUT);
        me->SetHomePosition(me->GetPosition());

        Creature* alicia = ObjectAccessor::GetCreature(*me, _aliciaGUID);
        if (_aliciaDead || !alicia || !alicia->IsAlive())
        {
            Victory();
            return;
        }
        me->SetFacingToObject(alicia);
        _events.ScheduleEvent(EVENT_TONY_DUEL, 2000);
    }

    void StartDuel()
    {
        Creature* alicia = ObjectAccessor::GetCreature(*me, _aliciaGUID);
        if (!alicia || !alicia->IsAlive())
        {
            Victory();
            return;
        }
        _state = STATE_DUEL;
        alicia->AI()->DoAction(ACTION_ALICIA_FIGHT);
        me->SetReactState(REACT_AGGRESSIVE);
        ScriptedAI::AttackStart(alicia);
    }

    void Victory()
    {
        if (_state == STATE_OUTRO || _state == STATE_DONE)
            return;
        _state = STATE_OUTRO;
        _events.CancelEvent(EVENT_TONY_WALK_TIMEOUT);
        _events.CancelEvent(EVENT_TONY_DUEL);
        me->SetReactState(REACT_PASSIVE);
        me->CombatStop(true);
        me->DeleteThreatList();
        _events.ScheduleEvent(EVENT_TONY_COUNTING_ON_IT, 2000);
        _events.ScheduleEvent(EVENT_TONY_WE_DID_IT, 5000);
        _events.ScheduleEvent(EVENT_TONY_TELL_DIZZYWIG, 9000);
        _events.ScheduleEvent(EVENT_TONY_LEAVE, 39000);
    }

    void DespawnSummons(uint32 delay)
    {
        if (Creature* alicia = ObjectAccessor::GetCreature(*me, _aliciaGUID))
            alicia->DespawnOrUnsummon(delay);
        for (ObjectGuid const& guid : _crew)
            if (Creature* mutineer = ObjectAccessor::GetCreature(*me, guid))
                mutineer->DespawnOrUnsummon(delay);
        _crew.clear();
    }

    void Leave()
    {
        _state = STATE_DONE;
        _events.Reset();
        DespawnSummons(0);
        me->DespawnOrUnsummon(100);
    }

    EventMap _events;
    State _state = STATE_NONE;
    ObjectGuid _aliciaGUID;
    std::vector<ObjectGuid> _crew;
    uint32 _noPlayerTicks = 0;
    bool _aliciaDead = false;
    bool _askedForHelp = false;
};

void AddSC_northern_barrens_s10()
{
    RegisterCreatureAI(npc_nb_riverboat);
    RegisterCreatureAI(npc_nb_tony_two_tusk);
    RegisterCreatureAI(npc_nb_alicia_cuthbert);
    RegisterCreatureAI(npc_nb_southsea_mutineer);
}
