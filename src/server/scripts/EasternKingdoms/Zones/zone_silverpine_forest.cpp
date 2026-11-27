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

/* Silverpine Forest: Forsaken High Command, the Forsaken Rear Guard, Fenris Isle and Lordaeron.
   Ported from MoP 5.4.8's zone_silverpine_forest.cpp (b179e298), itself after TrinityCore, into Legion's API.
   The Sepulcher, Forward Command and the Battlefront have their own files. */

#include "ScriptMgr.h"
#include "ScriptedCreature.h"
#include "SmartAI.h"
#include "CombatAI.h"
#include "MoveSpline.h"
#include "Player.h"
#include "QuestData.h"
#include "SpellScript.h"
#include "SpellAuraEffects.h"
#include "TemporarySummon.h"
#include "Vehicle.h"
#include "MoveSplineInit.h"
#include <limits>

// The player's own summon of an entry around them. A nearest-creature search also finds group members' personal summons,
// which play the same scene at the same spot.
static Creature* FindOwnSummon(Player* player, uint32 entry, float range)
{
    std::list<Creature*> creatures;
    player->GetCreatureListWithEntryInGrid(creatures, entry, range);
    for (Creature* creature : creatures)
        if (creature->IsAlive() && creature->isSummon() && creature->ToTempSummon()->GetSummonerGUID() == player->GetGUID())
            return creature;
    return nullptr;
}

// The creatures a spell summoned for the player (their owner) around them
static std::list<Creature*> GetOwnedCreatures(Unit* owner, uint32 entry, float range)
{
    std::list<Creature*> creatures;
    owner->GetCreatureListWithEntryInGrid(creatures, entry, range);
    creatures.remove_if([owner](Creature* creature) { return creature->GetOwnerGUID() != owner->GetGUID(); });
    return creatures;
}

/*######
## Forsaken High Command: The Warchief Cometh (26965)
######*/

enum TheWarchiefCometh
{
    QUEST_THE_WARCHIEF_COMETH                   = 26965,

    NPC_SYLVANAS_COMETH                         = 44365,
    NPC_AGATHA_COMETH                           = 44608,
    NPC_FALLEN_HUMAN_MALE_COMETH                = 44592,
    NPC_FALLEN_HUMAN_FEMALE_COMETH              = 44593,
    NPC_PORTAL_FROM_ORGRIMMAR                   = 44630,
    NPC_GARROSH_HELLSCREAM_COMETH               = 44629,
    NPC_HIGH_WARLORD_CROMUSH_COMETH             = 44640,
    NPC_HELLSCREAMS_ELITE_COMETH                = 44636,

    SPELL_AIR_REVENANT_ENTRANCE                 = 55761,
    SPELL_SIMPLE_TELEPORT                       = 12980,

    // Legion's own SmartAI rows on Agatha (data 2 2 -> action list 4460800: she flies over the fallen humans, casts Raise
    // Forsaken and they get up as Forsaken troopers via data 3 3) and on the fallen humans (data 4 4: despawn, to respawn
    // lying dead again)
    DATA_AGATHA_RAISE_FORSAKEN                  = 2,
    DATA_FALLEN_HUMAN_DESPAWN                   = 4,

    EVENT_COMETH_SUMMON_PORTALS                 = 1,
    EVENT_COMETH_SUMMON_GARROSH                 = 2,
    EVENT_COMETH_AGATHA_RAISE                   = 3,
    // The scene steps follow each other from EVENT_COMETH_STEP up to EVENT_COMETH_STEP + 27
    EVENT_COMETH_STEP                           = 10,

    TALK_SYLVANAS_COMETH_0                      = 0,
    TALK_SYLVANAS_COMETH_1                      = 1,
    TALK_SYLVANAS_COMETH_2                      = 2,
    TALK_SYLVANAS_COMETH_3                      = 3,
    TALK_SYLVANAS_COMETH_4                      = 4,
    TALK_SYLVANAS_COMETH_5                      = 5,
    TALK_SYLVANAS_COMETH_6                      = 6,
    TALK_SYLVANAS_COMETH_7                      = 7,
    TALK_SYLVANAS_COMETH_8                      = 8,
    TALK_SYLVANAS_COMETH_9                      = 9,
    TALK_SYLVANAS_COMETH_10                     = 10,
    TALK_GARROSH_COMETH_0                       = 0,
    TALK_GARROSH_COMETH_1                       = 1,
    TALK_GARROSH_COMETH_2                       = 2,
    TALK_GARROSH_COMETH_3                       = 3,
    TALK_GARROSH_COMETH_4                       = 4,
    TALK_GARROSH_COMETH_5                       = 5,
    TALK_GARROSH_COMETH_6                       = 6,
    TALK_GARROSH_COMETH_7                       = 7,
    TALK_GARROSH_COMETH_8                       = 8,
    TALK_CROMUSH_COMETH_0                       = 0,
    TALK_CROMUSH_COMETH_1                       = 1,

    POINT_GARROSH_JUMP                          = 1,
    POINT_GARROSH_LEAVE                         = 2,

    ANIMKIT_COMETH_GENERAL                      = 609,
    ANIMKIT_SYLVANAS_COMETH_1                   = 595,
    ANIMKIT_SYLVANAS_COMETH_2                   = 606,
    ANIMKIT_GARROSH_COMETH_1                    = 662,
    ANIMKIT_GARROSH_COMETH_2                    = 595
};

uint32 const WarchiefComethSummonDuration       = 5 * MINUTE * IN_MILLISECONDS;
float const WarchiefComethCreditRange           = 40.0f;

Position const OrgrimmarPortalPos[3] =
{
    { 1358.62f, 1054.72f, 53.1200f, 0.0f },
    { 1393.27f, 1021.20f, 53.2225f, 0.0f },
    { 1404.71f, 1063.73f, 60.5617f, 0.0f }
};

Position const HellscreamElitePos[16] =
{
    { 1387.90f, 1029.71f, 53.21853f, 2.827433f },
    { 1389.79f, 1024.51f, 53.20833f, 2.827433f },
    { 1388.05f, 1026.91f, 53.20833f, 2.827433f },
    { 1388.16f, 1020.88f, 53.25523f, 2.827433f },
    { 1385.79f, 1025.99f, 53.22593f, 2.827433f },
    { 1386.69f, 1023.26f, 53.24393f, 2.827433f },
    { 1384.33f, 1022.04f, 53.28123f, 2.827433f },
    { 1391.10f, 1027.73f, 53.20483f, 2.827433f },

    { 1359.10f, 1046.55f, 52.97053f, 5.253441f },
    { 1360.89f, 1051.81f, 53.19793f, 5.253441f },
    { 1360.75f, 1048.84f, 53.12893f, 5.253441f },
    { 1364.43f, 1053.62f, 53.29343f, 5.253441f },
    { 1363.08f, 1048.15f, 53.22223f, 5.253441f },
    { 1364.08f, 1050.84f, 53.29163f, 5.253441f },
    { 1366.69f, 1050.31f, 53.34203f, 5.253441f },
    { 1357.85f, 1050.12f, 52.99823f, 5.253441f }
};

Position const GarroshComethPos                 = { 1402.45f, 1061.62f, 60.56173f, 3.926991f };
Position const GarroshComethJumpPos             = { 1378.65f, 1044.23f, 53.8389f, 5.51524f };
// The end of his sniffed walk out (MoP waypoint_data 446290), beside the western portal
Position const GarroshComethLeavePos            = { 1365.23f, 1058.61f, 53.0524f };
Position const CromushComethPos                 = { 1404.71f, 1063.73f, 60.5617f, 2.827433f };

// 44615 - Grand Executor Mortuus
// Accepting The Warchief Cometh plays the scene: portals from Orgrimmar open, Garrosh and his elites come through, he argues with
// Sylvanas while Agatha raises the fallen humans, and at his last line everyone nearby on the quest gets its credit. Talking to him
// again while the quest is incomplete plays it again (for a player who accepted it while it ran, or walked away). Ported from MoP
// (npc_silverpine_grand_executor_mortuus, after TrinityCore); Agatha's raise stays Legion's own SmartAI (data 2 2 on her). Unlike
// MoP every step goes on when one of its actors is gone, so the credit always comes.
struct npc_silverpine_grand_executor_mortuus : public ScriptedAI
{
    npc_silverpine_grand_executor_mortuus(Creature* creature) : ScriptedAI(creature), _summons(me), _eventInProgress(false) { }

    void sQuestAccept(Player* /*player*/, Quest const* quest) override
    {
        if (quest->GetQuestId() == QUEST_THE_WARCHIEF_COMETH)
            StartScene();
    }

    // Also fires when the player opens his quest window (QuestHandler calls sGossipHello there too)
    void sGossipHello(Player* player) override
    {
        if (player->GetQuestStatus(QUEST_THE_WARCHIEF_COMETH) == QUEST_STATUS_INCOMPLETE)
            StartScene();
    }

    void Reset() override
    {
        EndScene();
    }

    void JustSummoned(Creature* summon) override
    {
        _summons.Summon(summon);
        summon->SetReactState(REACT_PASSIVE);

        switch (summon->GetEntry())
        {
            case NPC_PORTAL_FROM_ORGRIMMAR:
                summon->CastSpell(summon, SPELL_AIR_REVENANT_ENTRANCE, false);
                break;
            case NPC_GARROSH_HELLSCREAM_COMETH:
                _garroshGUID = summon->GetGUID();
                summon->CastSpell(summon, SPELL_SIMPLE_TELEPORT, false);
                break;
            case NPC_HELLSCREAMS_ELITE_COMETH:
                summon->CastSpell(summon, SPELL_SIMPLE_TELEPORT, false);
                break;
            case NPC_HIGH_WARLORD_CROMUSH_COMETH:
                // The scene's Cromush offers nothing (44640 is also the camp's Cromush, quest giver of 28089); his own SmartAI
                // (just summoned) walks him down to his post (waypoints 45612)
                _cromushGUID = summon->GetGUID();
                summon->RemoveFlag(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_QUESTGIVER | UNIT_NPC_FLAG_GOSSIP);
                break;
            default:
                break;
        }
    }

    void JustDied(Unit* /*killer*/) override
    {
        // A dead creature's AI does not update: end the scene so the summons don't stand frozen
        EndScene();
    }

    void UpdateAI(uint32 diff) override
    {
        if (_eventInProgress)
            UpdateScene(diff);

        // Mortuus still fights back (and evades) if something attacks him, as he did under SmartAI
        if (UpdateVictim())
            DoMeleeAttackIfReady();
    }

private:
    void UpdateScene(uint32 diff)
    {
        _events.Update(diff);

        while (uint32 eventId = _events.ExecuteEvent())
        {
            Creature* sylvanas = ObjectAccessor::GetCreature(*me, _sylvanasGUID);
            Creature* agatha = ObjectAccessor::GetCreature(*me, _agathaGUID);
            Creature* garrosh = ObjectAccessor::GetCreature(*me, _garroshGUID);
            Creature* cromush = ObjectAccessor::GetCreature(*me, _cromushGUID);

            switch (eventId)
            {
                case EVENT_COMETH_SUMMON_PORTALS:
                    for (Position const& pos : OrgrimmarPortalPos)
                        me->SummonCreature(NPC_PORTAL_FROM_ORGRIMMAR, pos, TEMPSUMMON_TIMED_DESPAWN, WarchiefComethSummonDuration);
                    break;
                case EVENT_COMETH_SUMMON_GARROSH:
                    for (Position const& pos : HellscreamElitePos)
                        me->SummonCreature(NPC_HELLSCREAMS_ELITE_COMETH, pos, TEMPSUMMON_TIMED_DESPAWN, WarchiefComethSummonDuration);
                    me->SummonCreature(NPC_GARROSH_HELLSCREAM_COMETH, GarroshComethPos, TEMPSUMMON_TIMED_DESPAWN, WarchiefComethSummonDuration);
                    me->SummonCreature(NPC_HIGH_WARLORD_CROMUSH_COMETH, CromushComethPos, TEMPSUMMON_TIMED_DESPAWN, WarchiefComethSummonDuration);
                    break;
                case EVENT_COMETH_STEP:
                    Say(sylvanas, TALK_SYLVANAS_COMETH_0);
                    NextStep(eventId, 4500);
                    break;
                case EVENT_COMETH_STEP + 1:
                    if (sylvanas)
                        sylvanas->SetFacingTo(0.808979f);
                    Say(sylvanas, TALK_SYLVANAS_COMETH_1);
                    NextStep(eventId, 3500);
                    break;
                case EVENT_COMETH_STEP + 2:
                    if (garrosh)
                        garrosh->GetMotionMaster()->MoveJump(GarroshComethJumpPos, 15.595897f, 15.595897f, POINT_GARROSH_JUMP);
                    NextStep(eventId, 2500);
                    break;
                case EVENT_COMETH_STEP + 3:
                    if (sylvanas)
                        sylvanas->SetFacingTo(3.924652f);
                    NextStep(eventId, 1000);
                    break;
                case EVENT_COMETH_STEP + 4:
                    if (garrosh)
                    {
                        if (sylvanas)
                            garrosh->SetFacingToObject(sylvanas);
                        garrosh->PlayOneShotAnimKit(ANIMKIT_GARROSH_COMETH_1);
                    }
                    Say(garrosh, TALK_GARROSH_COMETH_0);
                    NextStep(eventId, 12000);
                    break;
                case EVENT_COMETH_STEP + 5:
                    if (garrosh)
                        garrosh->SetFacingTo(3.9444442f);
                    Say(garrosh, TALK_GARROSH_COMETH_1);
                    NextStep(eventId, 7000);
                    break;
                case EVENT_COMETH_STEP + 6:
                    if (sylvanas)
                        sylvanas->SetFacingTo(2.4260077f);
                    Say(sylvanas, TALK_SYLVANAS_COMETH_2);
                    NextStep(eventId, 5000);
                    break;
                case EVENT_COMETH_STEP + 7:
                    if (sylvanas)
                    {
                        sylvanas->SetFacingTo(3.7350047f);
                        sylvanas->PlayOneShotAnimKit(ANIMKIT_SYLVANAS_COMETH_1);
                    }
                    Say(sylvanas, TALK_SYLVANAS_COMETH_3);
                    NextStep(eventId, 16000);
                    break;
                case EVENT_COMETH_STEP + 8:
                    Say(sylvanas, TALK_SYLVANAS_COMETH_4);
                    NextStep(eventId, 4000);
                    break;
                case EVENT_COMETH_STEP + 9:
                    Say(garrosh, TALK_GARROSH_COMETH_2);
                    NextStep(eventId, 3000);
                    break;
                case EVENT_COMETH_STEP + 10:
                    Say(sylvanas, TALK_SYLVANAS_COMETH_5);
                    NextStep(eventId, 6000);
                    break;
                case EVENT_COMETH_STEP + 11:
                    Say(sylvanas, TALK_SYLVANAS_COMETH_6);
                    NextStep(eventId, 6000);
                    break;
                case EVENT_COMETH_STEP + 12:
                    if (sylvanas)
                        sylvanas->PlayOneShotAnimKit(ANIMKIT_SYLVANAS_COMETH_2);
                    Say(sylvanas, TALK_SYLVANAS_COMETH_7);
                    NextStep(eventId, 9000);
                    break;
                case EVENT_COMETH_STEP + 13:
                    // "Agatha, show the Warchief!"
                    Say(sylvanas, TALK_SYLVANAS_COMETH_8);
                    _events.ScheduleEvent(EVENT_COMETH_AGATHA_RAISE, 3000);
                    break;
                case EVENT_COMETH_AGATHA_RAISE:
                    if (agatha && agatha->IsAIEnabled)
                        agatha->AI()->SetData(DATA_AGATHA_RAISE_FORSAKEN, DATA_AGATHA_RAISE_FORSAKEN);
                    // Her action list takes about 15 s until the raised humans have turned into Forsaken
                    _events.ScheduleEvent(EVENT_COMETH_STEP + 14, 17000);
                    break;
                case EVENT_COMETH_STEP + 14:
                    // "ABBERATION!"
                    Say(cromush, TALK_CROMUSH_COMETH_0);
                    NextStep(eventId, 3500);
                    break;
                case EVENT_COMETH_STEP + 15:
                    if (garrosh)
                        garrosh->PlayOneShotAnimKit(ANIMKIT_COMETH_GENERAL);
                    Say(garrosh, TALK_GARROSH_COMETH_3);
                    NextStep(eventId, 13000);
                    break;
                case EVENT_COMETH_STEP + 16:
                    if (sylvanas)
                        sylvanas->PlayOneShotAnimKit(ANIMKIT_COMETH_GENERAL);
                    Say(sylvanas, TALK_SYLVANAS_COMETH_9);
                    NextStep(eventId, 10000);
                    break;
                case EVENT_COMETH_STEP + 17:
                    Say(garrosh, TALK_GARROSH_COMETH_4);
                    NextStep(eventId, 6000);
                    break;
                case EVENT_COMETH_STEP + 18:
                    Say(garrosh, TALK_GARROSH_COMETH_5);
                    NextStep(eventId, 6000);
                    break;
                case EVENT_COMETH_STEP + 19:
                    Say(sylvanas, TALK_SYLVANAS_COMETH_10);
                    NextStep(eventId, 5000);
                    break;
                case EVENT_COMETH_STEP + 20:
                    if (garrosh)
                        garrosh->SetFacingTo(5.51524f);
                    Say(garrosh, TALK_GARROSH_COMETH_6);
                    NextStep(eventId, 4500);
                    break;
                case EVENT_COMETH_STEP + 21:
                    if (garrosh && cromush)
                        garrosh->SetFacingToObject(cromush);
                    NextStep(eventId, 500);
                    break;
                case EVENT_COMETH_STEP + 22:
                    if (garrosh)
                        garrosh->PlayOneShotAnimKit(ANIMKIT_GARROSH_COMETH_2);
                    Say(garrosh, TALK_GARROSH_COMETH_7);
                    NextStep(eventId, 14000);
                    break;
                case EVENT_COMETH_STEP + 23:
                    Say(cromush, TALK_CROMUSH_COMETH_1);
                    if (cromush && garrosh)
                        cromush->SetFacingToObject(garrosh);
                    NextStep(eventId, 2500);
                    break;
                case EVENT_COMETH_STEP + 24:
                    if (garrosh)
                    {
                        garrosh->SetFacingTo(5.6199603f);
                        garrosh->PlayOneShotAnimKit(ANIMKIT_GARROSH_COMETH_2);
                    }
                    Say(garrosh, TALK_GARROSH_COMETH_8);
                    NextStep(eventId, 8500);
                    break;
                case EVENT_COMETH_STEP + 25:
                    // MoP: Garrosh casts Welcome to Silverpine Credit (83384, kill credit 44629 to the area); given directly here
                    CreditPlayersNearby();
                    if (garrosh)
                    {
                        garrosh->SetWalk(true);
                        garrosh->GetMotionMaster()->MovePoint(POINT_GARROSH_LEAVE, GarroshComethLeavePos);
                    }
                    // The raised Forsaken go; the fallen humans come back lying dead (their own SmartAI, data 4 4)
                    if (sylvanas)
                    {
                        for (uint32 entry : { NPC_FALLEN_HUMAN_MALE_COMETH, NPC_FALLEN_HUMAN_FEMALE_COMETH })
                        {
                            std::list<Creature*> fallenHumans;
                            sylvanas->GetCreatureListWithEntryInGrid(fallenHumans, entry, 30.0f);
                            for (Creature* fallenHuman : fallenHumans)
                                if (fallenHuman->IsAIEnabled)
                                    fallenHuman->AI()->SetData(DATA_FALLEN_HUMAN_DESPAWN, DATA_FALLEN_HUMAN_DESPAWN);
                        }
                    }
                    NextStep(eventId, 9000);
                    break;
                case EVENT_COMETH_STEP + 26:
                    for (ObjectGuid const& summonGUID : _summons)
                        if (Creature* summon = ObjectAccessor::GetCreature(*me, summonGUID))
                            if (summon->GetEntry() != NPC_PORTAL_FROM_ORGRIMMAR)
                                summon->CastSpell(summon, SPELL_SIMPLE_TELEPORT, false);
                    NextStep(eventId, 500);
                    break;
                case EVENT_COMETH_STEP + 27:
                    EndScene();
                    return;
                default:
                    break;
            }
        }
    }

    void StartScene()
    {
        if (_eventInProgress)
            return;

        // Sylvanas and Agatha are in phase mask 0x3, Mortuus in 0x1: they share 0x1, so he finds them
        Creature* sylvanas = me->FindNearestCreature(NPC_SYLVANAS_COMETH, 30.0f);
        Creature* agatha = me->FindNearestCreature(NPC_AGATHA_COMETH, 50.0f);
        if (!sylvanas)
            return;

        _eventInProgress = true;
        _sylvanasGUID = sylvanas->GetGUID();
        _agathaGUID = agatha ? agatha->GetGUID() : ObjectGuid::Empty;

        _events.Reset();
        _events.ScheduleEvent(EVENT_COMETH_STEP, 1000);
        _events.ScheduleEvent(EVENT_COMETH_SUMMON_PORTALS, 4000);
        _events.ScheduleEvent(EVENT_COMETH_SUMMON_GARROSH, 7500);
    }

    void EndScene()
    {
        _events.Reset();
        _summons.DespawnAll();
        _garroshGUID.Clear();
        _cromushGUID.Clear();
        _sylvanasGUID.Clear();
        _agathaGUID.Clear();
        _eventInProgress = false;
    }

    void NextStep(uint32 eventId, uint32 delay)
    {
        _events.ScheduleEvent(eventId + 1, delay);
    }

    static void Say(Creature* speaker, uint8 group)
    {
        if (speaker && speaker->IsAIEnabled)
            speaker->AI()->Talk(group);
    }

    void CreditPlayersNearby()
    {
        std::list<Player*> players;
        me->GetPlayerListInGrid(players, WarchiefComethCreditRange);
        for (Player* player : players)
            if (player->IsAlive() && player->GetQuestStatus(QUEST_THE_WARCHIEF_COMETH) == QUEST_STATUS_INCOMPLETE)
                player->KilledMonsterCredit(NPC_GARROSH_HELLSCREAM_COMETH);
    }

    EventMap _events;
    SummonList _summons;
    ObjectGuid _sylvanasGUID;
    ObjectGuid _agathaGUID;
    ObjectGuid _garroshGUID;
    ObjectGuid _cromushGUID;
    bool _eventInProgress;
};

/*######
## Forsaken High Command: Iterating Upon Success (26998)
######*/

enum IteratingUponSuccess
{
    QUEST_ITERATING_UPON_SUCCESS                = 26998,

    NPC_BAT_HANDLER_MAGGOTBREATH                = 44825,
    NPC_FORSAKEN_BAT                            = 44821,

    SPELL_BLIGHT_CONCOCTION                     = 83573,
    SPELL_GO_HOME                               = 83594,

    EVENT_CHECK_FINISH_ITERATING                = 1,
    EVENT_CIRCLE_THE_LAKE                       = 2,
    EVENT_LAND_AT_HIGH_COMMAND                  = 3,

    ACTION_GO_HOME                              = 1,

    TALK_BAT_ARRIVED_TO_ISLE                    = 0,
    TALK_BAT_GOING_HOME                         = 1,

    PATH_BAT_TO_LAKE                            = 448210,
    PATH_BAT_AROUND_LAKE                        = 448211,
    PATH_BAT_TO_HOME                            = 448212,

    // Waypoint indexes as MovementInform passes them (0-based, WaypointMovementGenerator::MovementInform)
    WAYPOINT_LAST_POINT_TO_LAKE                 = 7,
    WAYPOINT_LAST_POINT_TO_HOME                 = 6
};

// TrinityCore's absolute speeds (17.79, 17.98 and 35.79 yards per second) as rates of the 7.0 base speed
float const BatSpeedToLake = 2.542f;
float const BatSpeedAtLake = 2.569f;
float const BatSpeedToHome = 5.113f;

// 44821 - Forsaken Bat
// Flies its rider to Lordamere Lake, circles it while the Blight Concoction kills the Vile Fin murlocs, and brings the rider back to
// Forsaken High Command when the 50 murlocs are slain or the rider uses Go Home. A VehicleAI: its seat can control (0x800), and a
// plain creature AI is switched off when the rider takes control (CreatureAI::OnCharmed), VehicleAI's is not.
struct npc_silverpine_forsaken_bat : public VehicleAI
{
    npc_silverpine_forsaken_bat(Creature* creature) : VehicleAI(creature), _currentPath(0), _goingHome(false), _started(false)
    {
        // The rider's action bar is sent when it boards (Player::VehicleSpellInitialize reads m_templateSpells)
        SetActionBar(SPELL_BLIGHT_CONCOCTION, 0);
    }

    void IsSummonedBy(Unit* summoner) override
    {
        if (Player* player = summoner->ToPlayer())
            _playerGUID = player->GetGUID();

        me->SetCanFly(true);
        me->SetDisableGravity(true);
    }

    void PassengerBoarded(Unit* passenger, int8 /*seatId*/, bool apply) override
    {
        Player* player = passenger->ToPlayer();
        if (!player)
            return;

        // No riderless bat circles the lake
        if (!apply)
        {
            _events.Reset();
            me->DespawnOrUnsummon(500);
            return;
        }

        if (_started || player->GetQuestStatus(QUEST_ITERATING_UPON_SUCCESS) != QUEST_STATUS_INCOMPLETE)
            return;

        _started = true;
        _playerGUID = player->GetGUID();
        player->KilledMonsterCredit(NPC_BAT_HANDLER_MAGGOTBREATH);

        StartPath(PATH_BAT_TO_LAKE, BatSpeedToLake, false);
        _events.ScheduleEvent(EVENT_CHECK_FINISH_ITERATING, 500);
    }

    void MovementInform(uint32 type, uint32 pointId) override
    {
        if (type != WAYPOINT_MOTION_TYPE)
            return;

        // The next path is started from UpdateAI, not from inside the waypoint generator
        if (_currentPath == PATH_BAT_TO_LAKE && pointId == WAYPOINT_LAST_POINT_TO_LAKE)
            _events.ScheduleEvent(EVENT_CIRCLE_THE_LAKE, 1);
        else if (_currentPath == PATH_BAT_TO_HOME && pointId == WAYPOINT_LAST_POINT_TO_HOME)
            _events.ScheduleEvent(EVENT_LAND_AT_HIGH_COMMAND, 1);
    }

    void DoAction(int32 const action) override
    {
        if (action != ACTION_GO_HOME || _goingHome || !_started)
            return;

        _goingHome = true;
        _events.CancelEvent(EVENT_CHECK_FINISH_ITERATING);
        _events.CancelEvent(EVENT_CIRCLE_THE_LAKE);

        me->GetMotionMaster()->Clear();
        StartPath(PATH_BAT_TO_HOME, BatSpeedToHome, false);

        SetActionBar(0, 0);

        if (Player* player = ObjectAccessor::GetPlayer(*me, _playerGUID))
        {
            if (player->GetVehicleBase() == me)
                player->VehicleSpellInitialize();
            Talk(TALK_BAT_GOING_HOME, player->GetGUID());
        }
    }

    void UpdateAI(uint32 diff) override
    {
        VehicleAI::UpdateAI(diff);

        _events.Update(diff);

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_CHECK_FINISH_ITERATING:
                {
                    // The bat's credit is given on boarding, so the quest is complete once the 50 murlocs are slain
                    Player* player = ObjectAccessor::GetPlayer(*me, _playerGUID);
                    if (player && player->GetQuestStatus(QUEST_ITERATING_UPON_SUCCESS) == QUEST_STATUS_INCOMPLETE)
                        _events.ScheduleEvent(EVENT_CHECK_FINISH_ITERATING, 500);
                    else
                        DoAction(ACTION_GO_HOME);
                    break;
                }
                case EVENT_CIRCLE_THE_LAKE:
                    me->GetMotionMaster()->Clear();
                    StartPath(PATH_BAT_AROUND_LAKE, BatSpeedAtLake, true);
                    SetActionBar(SPELL_BLIGHT_CONCOCTION, SPELL_GO_HOME);

                    if (Player* player = ObjectAccessor::GetPlayer(*me, _playerGUID))
                    {
                        Talk(TALK_BAT_ARRIVED_TO_ISLE, player->GetGUID());
                        if (player->GetVehicleBase() == me)
                            player->VehicleSpellInitialize();
                    }
                    break;
                case EVENT_LAND_AT_HIGH_COMMAND:
                    if (Vehicle* vehicle = me->GetVehicleKit())
                        vehicle->RemoveAllPassengers();
                    me->DespawnOrUnsummon(500);
                    break;
                default:
                    break;
            }
        }
    }

private:
    void StartPath(uint32 pathId, float speedRate, bool repeatable)
    {
        _currentPath = pathId;
        me->SetSpeed(MOVE_RUN, speedRate);
        me->SetSpeed(MOVE_FLIGHT, speedRate);
        me->GetMotionMaster()->MovePath(pathId, repeatable);
    }

    void SetActionBar(uint32 first, uint32 second)
    {
        me->m_templateSpells[0] = first;
        me->m_templateSpells[1] = second;
    }

    EventMap _events;
    ObjectGuid _playerGUID;
    uint32 _currentPath;
    bool _goingHome;
    bool _started;
};

// 83594 - Go Home
// Cast from the bat's action bar: the caster is the bat itself, which has no vehicle for the TARGET_UNIT_VEHICLE effect to hit, so
// the bat is sent home from the cast check (it runs first in Spell::CheckCast), for the bat or for a rider casting it
class spell_silverpine_go_home : public SpellScript
{
    PrepareSpellScript(spell_silverpine_go_home);

    SpellCastResult CheckCast()
    {
        Unit* caster = GetCaster();
        Unit* bat = caster->GetVehicleBase() ? caster->GetVehicleBase() : caster;
        if (Creature* creature = bat->ToCreature())
            if (creature->GetEntry() == NPC_FORSAKEN_BAT && creature->IsAIEnabled)
                creature->AI()->DoAction(ACTION_GO_HOME);
        return SPELL_CAST_OK;
    }

    void Register() override
    {
        OnCheckCast += SpellCheckCastFn(spell_silverpine_go_home::CheckCast);
    }
};

/*######
## Forsaken Rear Guard: Steel Thunder (27069), It's Only Poisonous if You Ingest It (27088), Lost in the Darkness (27093)
######*/

enum ForsakenRearGuard
{
    QUEST_STEEL_THUNDER                         = 27069,
    QUEST_ITS_ONLY_POISONOUS_IF_YOU_INGEST_IT   = 27088,
    QUEST_LOST_IN_THE_DARKNESS                  = 27093,
    QUEST_DEEPER_INTO_DARKNESS                  = 27094,

    NPC_APOTHECARY_WORMCRUD                     = 44912,
    NPC_DRUNKEN_ORC_SEA_DOG                     = 44913,
    NPC_ORC_SEA_PUP                             = 44914,
    NPC_ORC_CRATE                               = 44915,
    NPC_ADMIRAL_HATCHET                         = 44916,
    NPC_WARLORD_TOROK                           = 44917,
    NPC_RESCUED_ORC_SEA_DOG                     = 44942,
    NPC_SALTY_GORGAR                            = 45497,

    SPELL_ORC_SEA_PUP                           = 83839,
    SPELL_SUMMON_ORC_CRATE                      = 83835,

    GOSSIP_MENU_ADMIRAL_HATCHET                 = 11901,
    GOSSIP_OPTION_MISPLACED_SEA_PUP             = 0,

    ACTION_HATCHET_START_CONVERSATION           = 1,
    ACTION_WORMCRUD_START_CONVERSATION          = 2,
    ACTION_SEA_PUP_DELIVER_CRATES               = 3,

    // "Salty" Rocka
    EVENT_ROCKA_FIRST_LINE                      = 1,
    EVENT_ROCKA_GORGAR_LINE                     = 2,
    EVENT_ROCKA_SECOND_LINE                     = 3,
    EVENT_ROCKA_CONVERSATION_COOLDOWN           = 4,

    // Apothecary Wormcrud
    EVENT_WORMCRUD_SEA_DOG_LINE                 = 1,
    EVENT_WORMCRUD_LINE                         = 2,
    EVENT_WORMCRUD_CONVERSATION_COOLDOWN        = 3,

    // Admiral Hatchet
    EVENT_HATCHET_LINE_0                        = 1,
    EVENT_TOROK_LINE_0                          = 2,
    EVENT_HATCHET_LINE_1                        = 3,
    EVENT_TOROK_LINE_1                          = 4,
    EVENT_HATCHET_CONVERSATION_COOLDOWN         = 5,

    // Orc Sea Pup
    EVENT_SEA_PUP_GREET                         = 1,
    EVENT_SEA_PUP_RELOAD_CRATES                 = 2,
    EVENT_SEA_PUP_REMOVE_PROTECTION             = 3,
    EVENT_SEA_PUP_COMPLAIN                      = 4,
    EVENT_SEA_PUP_DROP_CRATES                   = 5,

    TALK_HATCHET_0                              = 0,
    TALK_HATCHET_1                              = 1,
    TALK_TOROK_0                                = 0,
    TALK_TOROK_1                                = 1,
    TALK_WORMCRUD_0                             = 0,
    TALK_SEA_PUP_SUMMONED                       = 0,    // 1 to 5: a crate is loaded on seat 0 to 4
    TALK_SEA_PUP_DELIVER_CRATES                 = 6,
    TALK_SEA_PUP_WORN_OFF                       = 7,

    ANIMKIT_TOROK                               = 594,

    AREA_FORSAKEN_REAR_GUARD                    = 5386
};

// 45498 - "Salty" Rocka
// When a player comes by, picks one of five drunken arguments with "Salty" Gorgar across the camp
struct npc_silverpine_salty_rocka : public ScriptedAI
{
    npc_silverpine_salty_rocka(Creature* creature) : ScriptedAI(creature), _conversation(0), _onCooldown(false) { }

    void Reset() override
    {
        _events.Reset();
        _onCooldown = false;
    }

    void MoveInLineOfSight(Unit* who) override
    {
        if (_onCooldown || who->GetTypeId() != TYPEID_PLAYER || who->GetDistance2d(me) >= 20.0f)
            return;

        _onCooldown = true;
        _conversation = urand(0, 4);
        _events.ScheduleEvent(EVENT_ROCKA_FIRST_LINE, 1000);
        _events.ScheduleEvent(EVENT_ROCKA_CONVERSATION_COOLDOWN, 180000);
    }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_ROCKA_FIRST_LINE:
                    Talk(_conversation * 2);
                    _events.ScheduleEvent(EVENT_ROCKA_GORGAR_LINE, 20000);
                    break;
                case EVENT_ROCKA_GORGAR_LINE:
                    if (Creature* gorgar = me->FindNearestCreature(NPC_SALTY_GORGAR, 60.0f))
                        if (gorgar->IsAIEnabled)
                            gorgar->AI()->Talk(_conversation);
                    _events.ScheduleEvent(EVENT_ROCKA_SECOND_LINE, 20000);
                    break;
                case EVENT_ROCKA_SECOND_LINE:
                    Talk(_conversation * 2 + 1);
                    break;
                case EVENT_ROCKA_CONVERSATION_COOLDOWN:
                    _onCooldown = false;
                    break;
                default:
                    break;
            }
        }
    }

private:
    EventMap _events;
    uint32 _conversation;
    bool _onCooldown;
};

static bool IsQuestDone(Player* player, uint32 questId)
{
    QuestStatus status = player->GetQuestStatus(questId);
    return status == QUEST_STATUS_COMPLETE || status == QUEST_STATUS_REWARDED;
}

// 6222 - Forsaken Rear Guard
// Arriving at the camp starts Admiral Hatchet's talk with Warlord Torok until the spiders are dealt with, then Apothecary
// Wormcrud's with the drunken sea dogs until the ettin is
class at_silverpine_forsaken_rear_guard : public AreaTriggerScript
{
public:
    at_silverpine_forsaken_rear_guard() : AreaTriggerScript("at_silverpine_forsaken_rear_guard") { }

    bool OnTrigger(Player* player, AreaTriggerEntry const* /*trigger*/, bool enter) override
    {
        if (!enter || !player->IsAlive())
            return true;

        if (!IsQuestDone(player, QUEST_LOST_IN_THE_DARKNESS) && !IsQuestDone(player, QUEST_DEEPER_INTO_DARKNESS))
        {
            if (Creature* hatchet = player->FindNearestCreature(NPC_ADMIRAL_HATCHET, 50.0f))
                if (hatchet->IsAIEnabled)
                    hatchet->AI()->DoAction(ACTION_HATCHET_START_CONVERSATION);
        }
        else if (!IsQuestDone(player, QUEST_ITS_ONLY_POISONOUS_IF_YOU_INGEST_IT))
        {
            if (Creature* wormcrud = player->FindNearestCreature(NPC_APOTHECARY_WORMCRUD, 50.0f))
                if (wormcrud->IsAIEnabled)
                    wormcrud->AI()->DoAction(ACTION_WORMCRUD_START_CONVERSATION);
        }

        return true;
    }
};

// 44912 - Apothecary Wormcrud
// Three of the drunken sea dogs next to him wonder about his huge chicken
struct npc_silverpine_apothecary_wormcrud : public ScriptedAI
{
    npc_silverpine_apothecary_wormcrud(Creature* creature) : ScriptedAI(creature), _seaDogLine(0), _onCooldown(false) { }

    void Reset() override
    {
        _events.Reset();
        _onCooldown = false;
    }

    void DoAction(int32 const action) override
    {
        if (action != ACTION_WORMCRUD_START_CONVERSATION || _onCooldown)
            return;

        std::list<Creature*> seaDogs;
        me->GetCreatureListWithEntryInGrid(seaDogs, NPC_DRUNKEN_ORC_SEA_DOG, 10.0f);
        if (seaDogs.size() < _seaDogGUIDs.size())
            return;

        seaDogs.sort([this](Creature* a, Creature* b) { return me->GetDistance(a) < me->GetDistance(b); });
        auto seaDog = seaDogs.begin();
        for (ObjectGuid& guid : _seaDogGUIDs)
            guid = (*seaDog++)->GetGUID();

        _onCooldown = true;
        _seaDogLine = 0;
        _events.ScheduleEvent(EVENT_WORMCRUD_SEA_DOG_LINE, 15000);
        _events.ScheduleEvent(EVENT_WORMCRUD_CONVERSATION_COOLDOWN, 215000);
    }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_WORMCRUD_SEA_DOG_LINE:
                    if (Creature* seaDog = ObjectAccessor::GetCreature(*me, _seaDogGUIDs[_seaDogLine]))
                        if (seaDog->IsAIEnabled)
                            seaDog->AI()->Talk(_seaDogLine);

                    if (++_seaDogLine < _seaDogGUIDs.size())
                        _events.ScheduleEvent(EVENT_WORMCRUD_SEA_DOG_LINE, 12000);
                    else
                        _events.ScheduleEvent(EVENT_WORMCRUD_LINE, 12000);
                    break;
                case EVENT_WORMCRUD_LINE:
                    Talk(TALK_WORMCRUD_0);
                    break;
                case EVENT_WORMCRUD_CONVERSATION_COOLDOWN:
                    _onCooldown = false;
                    break;
                default:
                    break;
            }
        }
    }

private:
    EventMap _events;
    std::array<ObjectGuid, 3> _seaDogGUIDs;
    uint32 _seaDogLine;
    bool _onCooldown;
};

// 44916 - Admiral Hatchet
// Lends an Orc Sea Pup to carry the Sea Dog Crates for Steel Thunder (on accepting it, or again through the gossip option while
// it is in progress), takes the crates from the pup when it is turned in, and sends the rescued sea dogs off after Lost in the
// Darkness. Talks with Warlord Torok when players arrive at the camp. The Sepulcher's Hatchet is the same entry: its hooks only
// act on these quests and on the Rear Guard's area trigger.
struct npc_silverpine_admiral_hatchet : public ScriptedAI
{
    npc_silverpine_admiral_hatchet(Creature* creature) : ScriptedAI(creature), _onCooldown(false) { }

    void Reset() override
    {
        _events.Reset();
        _onCooldown = false;
    }

    void sQuestAccept(Player* player, Quest const* quest) override
    {
        if (quest->GetQuestId() == QUEST_STEEL_THUNDER)
            SummonSeaPup(player);
    }

    void sQuestReward(Player* player, Quest const* quest, uint32 /*opt*/) override
    {
        if (quest->GetQuestId() == QUEST_STEEL_THUNDER)
        {
            for (Creature* seaPup : GetOwnedCreatures(player, NPC_ORC_SEA_PUP, 100.0f))
                if (seaPup->IsAIEnabled)
                    seaPup->AI()->DoAction(ACTION_SEA_PUP_DELIVER_CRATES);
        }
        else if (quest->GetQuestId() == QUEST_LOST_IN_THE_DARKNESS)
        {
            for (Creature* seaDog : GetOwnedCreatures(player, NPC_RESCUED_ORC_SEA_DOG, 100.0f))
                seaDog->DespawnOrUnsummon();
        }
    }

    void sGossipSelect(Player* player, uint32 menuId, uint32 gossipListId) override
    {
        if (menuId != GOSSIP_MENU_ADMIRAL_HATCHET || gossipListId != GOSSIP_OPTION_MISPLACED_SEA_PUP)
            return;

        player->PlayerTalkClass->SendCloseGossip();
        SummonSeaPup(player);
    }

    void DoAction(int32 const action) override
    {
        // Only the Rear Guard's Hatchet talks with Torok: the Sepulcher's copy (same entry) stays quiet
        if (action != ACTION_HATCHET_START_CONVERSATION || _onCooldown || me->GetAreaId() != AREA_FORSAKEN_REAR_GUARD)
            return;

        _onCooldown = true;
        _events.ScheduleEvent(EVENT_HATCHET_LINE_0, 1000);
        _events.ScheduleEvent(EVENT_HATCHET_CONVERSATION_COOLDOWN, 230000);
    }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_HATCHET_LINE_0:
                    Talk(TALK_HATCHET_0);
                    _events.ScheduleEvent(EVENT_TOROK_LINE_0, 8000);
                    break;
                case EVENT_TOROK_LINE_0:
                    if (Creature* torok = me->FindNearestCreature(NPC_WARLORD_TOROK, 30.0f))
                        if (torok->IsAIEnabled)
                            torok->AI()->Talk(TALK_TOROK_0);
                    _events.ScheduleEvent(EVENT_HATCHET_LINE_1, 6000);
                    break;
                case EVENT_HATCHET_LINE_1:
                    Talk(TALK_HATCHET_1);
                    _events.ScheduleEvent(EVENT_TOROK_LINE_1, 6000);
                    break;
                case EVENT_TOROK_LINE_1:
                    if (Creature* torok = me->FindNearestCreature(NPC_WARLORD_TOROK, 30.0f))
                    {
                        torok->PlayOneShotAnimKit(ANIMKIT_TOROK);
                        if (torok->IsAIEnabled)
                            torok->AI()->Talk(TALK_TOROK_1);
                    }
                    break;
                case EVENT_HATCHET_CONVERSATION_COOLDOWN:
                    _onCooldown = false;
                    break;
                default:
                    break;
            }
        }

        if (!UpdateVictim())
            return;

        DoMeleeAttackIfReady();
    }

private:
    // A lost pup (it stays behind when the player leaves the map, while its Orc Sea Pup aura lasts) is replaced
    static void SummonSeaPup(Player* player)
    {
        if (player->GetQuestStatus(QUEST_STEEL_THUNDER) != QUEST_STATUS_INCOMPLETE)
            return;

        for (Creature* seaPup : GetOwnedCreatures(player, NPC_ORC_SEA_PUP, 500.0f))
            seaPup->DespawnOrUnsummon();

        player->RemoveAurasDueToSpell(SPELL_ORC_SEA_PUP);
        player->CastSpell(player, SPELL_ORC_SEA_PUP, true);
    }

    EventMap _events;
    bool _onCooldown;
};

// 44914 - Orc Sea Pup
// Follows the player and carries the Sea Dog Crates they pick up (each one an Orc Crate on one of its five seats), complaining
// about the load. A replacement pup is given the crates already collected. Drops them at Admiral Hatchet's feet when the quest
// is turned in.
struct npc_silverpine_orc_sea_pup : public ScriptedAI
{
    npc_silverpine_orc_sea_pup(Creature* creature) : ScriptedAI(creature), _isJustSummoned(true), _delivering(false) { }

    void Reset() override
    {
        me->SetReactState(REACT_PASSIVE);
    }

    void IsSummonedBy(Unit* summoner) override
    {
        Player* player = summoner->ToPlayer();
        if (!player)
            return;

        _playerGUID = player->GetGUID();
        me->SetReactState(REACT_PASSIVE);
        me->GetMotionMaster()->MoveFollow(player, 2.0f, float(M_PI / 2.0f));

        if (player->GetQuestStatus(QUEST_STEEL_THUNDER) != QUEST_STATUS_INCOMPLETE)
            return;

        _events.ScheduleEvent(EVENT_SEA_PUP_GREET, 1000);
        _events.ScheduleEvent(EVENT_SEA_PUP_RELOAD_CRATES, 500);
        _events.ScheduleEvent(EVENT_SEA_PUP_REMOVE_PROTECTION, 1500);
        _events.ScheduleEvent(EVENT_SEA_PUP_COMPLAIN, 5000);
    }

    void PassengerBoarded(Unit* passenger, int8 seatId, bool apply) override
    {
        Creature* crate = passenger->ToCreature();
        if (!crate || crate->GetEntry() != NPC_ORC_CRATE)
            return;

        if (!apply)
        {
            crate->DespawnOrUnsummon(3000);
            return;
        }

        if (!_isJustSummoned && seatId >= 0)
            if (Player* player = ObjectAccessor::GetPlayer(*me, _playerGUID))
                Talk(TALK_SEA_PUP_SUMMONED + 1 + seatId, player->GetGUID());
    }

    void DoAction(int32 const action) override
    {
        if (action != ACTION_SEA_PUP_DELIVER_CRATES || _delivering)
            return;

        _delivering = true;
        _events.Reset();

        if (Player* player = ObjectAccessor::GetPlayer(*me, _playerGUID))
        {
            Talk(TALK_SEA_PUP_DELIVER_CRATES, player->GetGUID());
            player->RemoveAurasDueToSpell(SPELL_ORC_SEA_PUP);
        }

        _events.ScheduleEvent(EVENT_SEA_PUP_DROP_CRATES, 1250);
        me->DespawnOrUnsummon(3000);
    }

    void UpdateAI(uint32 diff) override
    {
        Player* player = ObjectAccessor::GetPlayer(*me, _playerGUID);
        if (!_delivering && (!player || !player->IsInWorld() || player->GetQuestStatus(QUEST_STEEL_THUNDER) == QUEST_STATUS_NONE))
        {
            if (player)
                player->RemoveAurasDueToSpell(SPELL_ORC_SEA_PUP);
            me->DespawnOrUnsummon();
            return;
        }

        _events.Update(diff);

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_SEA_PUP_GREET:
                    if (player)
                        Talk(TALK_SEA_PUP_SUMMONED, player->GetGUID());
                    break;
                case EVENT_SEA_PUP_RELOAD_CRATES:
                    if (player)
                    {
                        int32 collected = std::min(player->GetQuestObjectiveData(QUEST_STEEL_THUNDER, NPC_ORC_CRATE), 5);
                        for (int32 i = 0; i < collected; ++i)
                            DoCast(me, SPELL_SUMMON_ORC_CRATE, true);
                    }
                    break;
                case EVENT_SEA_PUP_REMOVE_PROTECTION:
                    _isJustSummoned = false;
                    break;
                case EVENT_SEA_PUP_COMPLAIN:
                    if (Vehicle* vehicle = me->GetVehicleKit())
                        if (vehicle->IsVehicleInUse() && player)
                            Talk(TALK_SEA_PUP_WORN_OFF, player->GetGUID());
                    _events.ScheduleEvent(EVENT_SEA_PUP_COMPLAIN, urand(30000, 75000));
                    break;
                case EVENT_SEA_PUP_DROP_CRATES:
                    if (Vehicle* vehicle = me->GetVehicleKit())
                        vehicle->RemoveAllPassengers();
                    me->SetStandState(UNIT_STAND_STATE_DEAD);
                    break;
                default:
                    break;
            }
        }
    }

private:
    EventMap _events;
    ObjectGuid _playerGUID;
    bool _isJustSummoned;
    bool _delivering;
};

// 44915 - Orc Crate
// Summoned by an Orc Sea Pup, it climbs onto the pup's next free seat
struct npc_silverpine_orc_crate : public ScriptedAI
{
    npc_silverpine_orc_crate(Creature* creature) : ScriptedAI(creature) { }

    void IsSummonedBy(Unit* summoner) override
    {
        if (summoner->GetEntry() != NPC_ORC_SEA_PUP)
            return;

        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE);
        me->EnterVehicle(summoner);
    }

    void UpdateAI(uint32 /*diff*/) override { }
};

// 83838 - Pick Up Orc Crate
// Forced on the player by a Sea Dog Crate: the player's own pup takes an Orc Crate on board and the crate is counted
class spell_silverpine_pick_up_orc_crate : public SpellScript
{
    PrepareSpellScript(spell_silverpine_pick_up_orc_crate);

    void FilterTargets(std::list<WorldObject*>& targets)
    {
        Unit* caster = GetCaster();
        targets.remove_if([caster](WorldObject* target)
        {
            Unit* unit = target->ToUnit();
            return !unit || unit->GetEntry() != NPC_ORC_SEA_PUP || unit->GetOwnerGUID() != caster->GetGUID();
        });
    }

    void HandleScript(SpellEffIndex /*effIndex*/)
    {
        Player* player = GetCaster()->ToPlayer();
        Unit* seaPup = GetHitUnit();
        if (!player || !seaPup || player->GetQuestStatus(QUEST_STEEL_THUNDER) != QUEST_STATUS_INCOMPLETE)
            return;

        seaPup->CastSpell(seaPup, SPELL_SUMMON_ORC_CRATE, true);
        player->KilledMonsterCredit(NPC_ORC_CRATE);
    }

    void Register() override
    {
        OnObjectAreaTargetSelect += SpellObjectAreaTargetSelectFn(spell_silverpine_pick_up_orc_crate::FilterTargets, EFFECT_0, TARGET_UNIT_SRC_AREA_ENTRY);
        OnEffectHitTarget += SpellEffectFn(spell_silverpine_pick_up_orc_crate::HandleScript, EFFECT_0, SPELL_EFFECT_SCRIPT_EFFECT);
    }
};

enum ItsOnlyPoisonous
{
    NPC_FOREST_ETTIN                            = 44367,
    NPC_MUTANT_BUSH_CHICKEN                     = 44935,

    SPELL_BONK                                  = 80146,
    SPELL_LOG_SMASH                             = 88421,
    SPELL_RELEASE_BUSH_CHICKEN                  = 83902,
    SPELL_BUSH_EXPLOSION                        = 83903,
    SPELL_RIDE_VEHICLE_HARDCODED_CHICKEN        = 46598,

    // Forest Ettin
    EVENT_ETTIN_BONK                            = 1,
    EVENT_ETTIN_LOG_SMASH                       = 2,
    EVENT_ETTIN_GRAB_CHICKEN                    = 3,
    EVENT_ETTIN_WALK_ON                         = 4,
    EVENT_ETTIN_CHICKEN_TO_MOUTH                = 5,
    EVENT_ETTIN_CHICKEN_BLASTS                  = 6,
    EVENT_ETTIN_FORGET_CHICKEN                  = 7,

    // Mutant Bush Chicken
    EVENT_CHICKEN_MOVE_TO_ETTIN                 = 1,

    ACTION_ETTIN_NOTICE_CHICKEN                 = 1,

    POINT_CHICKEN_NEAR_ETTIN                    = 1,

    SEAT_ETTIN_ARM                              = 0,
    SEAT_ETTIN_MOUTH                            = 1,

    SOUND_CHICKEN_MOUNT_WOUND                   = 15936
};

// 44367 - Forest Ettin
// Hauls its log around; a Mutant Bush Chicken released at it is picked up and eaten, and blows up in its mouth, which leaves the
// ettin badly weakened (Bush Chicken Explosion!) and angry at whoever released it
struct npc_silverpine_forest_ettin : public ScriptedAI
{
    npc_silverpine_forest_ettin(Creature* creature) : ScriptedAI(creature), _grabbingChicken(false) { }

    void Reset() override
    {
        _events.Reset();
        ForgetChicken();
    }

    void SpellHit(Unit* caster, SpellInfo const* spell) override
    {
        if (spell->Id == SPELL_RELEASE_BUSH_CHICKEN && caster->GetTypeId() == TYPEID_PLAYER)
            _playerGUID = caster->GetGUID();
    }

    // The released chicken runs up to the ettin, which waits for it (when not fighting)
    void SetGUID(ObjectGuid const& guid, int32 id) override
    {
        if (id != NPC_MUTANT_BUSH_CHICKEN || _grabbingChicken)
            return;

        _chickenGUID = guid;

        if (!me->isInCombat())
        {
            me->StopMoving();
            me->GetMotionMaster()->MoveIdle();
        }

        _events.RescheduleEvent(EVENT_ETTIN_FORGET_CHICKEN, 30000);
    }

    void DoAction(int32 const action) override
    {
        if (action != ACTION_ETTIN_NOTICE_CHICKEN || _grabbingChicken)
            return;

        if (Creature* chicken = ObjectAccessor::GetCreature(*me, _chickenGUID))
        {
            me->SetFacingToObject(chicken);
            _events.ScheduleEvent(EVENT_ETTIN_GRAB_CHICKEN, 1250);
        }
    }

    void PassengerBoarded(Unit* passenger, int8 seatId, bool apply) override
    {
        if (!apply || !_grabbingChicken || passenger->GetGUID() != _chickenGUID)
            return;

        if (seatId == SEAT_ETTIN_ARM)
            _events.ScheduleEvent(EVENT_ETTIN_WALK_ON, 2000);
        else if (seatId == SEAT_ETTIN_MOUTH)
            _events.ScheduleEvent(EVENT_ETTIN_CHICKEN_BLASTS, 2000);
    }

    void EnterCombat(Unit* /*who*/) override
    {
        _events.ScheduleEvent(EVENT_ETTIN_BONK, 2000);
        _events.ScheduleEvent(EVENT_ETTIN_LOG_SMASH, 8000);
    }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_ETTIN_BONK:
                    if (me->getVictim())
                        DoCastVictim(SPELL_BONK);
                    _events.ScheduleEvent(EVENT_ETTIN_BONK, urand(9000, 11000));
                    break;
                case EVENT_ETTIN_LOG_SMASH:
                    if (me->getVictim())
                        DoCastVictim(SPELL_LOG_SMASH);
                    _events.ScheduleEvent(EVENT_ETTIN_LOG_SMASH, urand(15000, 16000));
                    break;
                case EVENT_ETTIN_GRAB_CHICKEN:
                    // TrinityCore's Reverse Cast Ride Vehicle (83904): the chicken is made to ride the ettin's arm
                    if (Creature* chicken = ObjectAccessor::GetCreature(*me, _chickenGUID))
                    {
                        _grabbingChicken = true;
                        chicken->CastSpell(me, SPELL_RIDE_VEHICLE_HARDCODED_CHICKEN, true);
                    }
                    break;
                case EVENT_ETTIN_WALK_ON:
                    if (!me->isInCombat())
                        me->GetMotionMaster()->InitDefault();
                    _events.ScheduleEvent(EVENT_ETTIN_CHICKEN_TO_MOUTH, 2000);
                    break;
                case EVENT_ETTIN_CHICKEN_TO_MOUTH:
                    // Ettin's Mouth (83907) moves the chicken to the second seat
                    if (Creature* chicken = ObjectAccessor::GetCreature(*me, _chickenGUID))
                    {
                        chicken->ChangeSeat(SEAT_ETTIN_MOUTH, false);
                        if (Player* player = ObjectAccessor::GetPlayer(*me, _playerGUID))
                            if (player->GetQuestStatus(QUEST_ITS_ONLY_POISONOUS_IF_YOU_INGEST_IT) == QUEST_STATUS_INCOMPLETE)
                                chicken->PlayDirectSound(SOUND_CHICKEN_MOUNT_WOUND, player);
                    }
                    break;
                case EVENT_ETTIN_CHICKEN_BLASTS:
                    if (Creature* chicken = ObjectAccessor::GetCreature(*me, _chickenGUID))
                    {
                        chicken->CastSpell(chicken, SPELL_BUSH_EXPLOSION, true);
                        if (Player* player = ObjectAccessor::GetPlayer(*me, _playerGUID))
                            if (player->IsAlive() && !me->isInCombat())
                                AttackStart(player);
                    }
                    break;
                case EVENT_ETTIN_FORGET_CHICKEN:
                    ForgetChicken();
                    break;
                default:
                    break;
            }
        }

        if (!UpdateVictim())
            return;

        DoMeleeAttackIfReady();
    }

private:
    void ForgetChicken()
    {
        bool waiting = !_chickenGUID.IsEmpty() && !_grabbingChicken;

        _events.CancelEvent(EVENT_ETTIN_GRAB_CHICKEN);
        _events.CancelEvent(EVENT_ETTIN_WALK_ON);
        _events.CancelEvent(EVENT_ETTIN_CHICKEN_TO_MOUTH);
        _events.CancelEvent(EVENT_ETTIN_CHICKEN_BLASTS);
        _events.CancelEvent(EVENT_ETTIN_FORGET_CHICKEN);

        _grabbingChicken = false;
        _chickenGUID.Clear();
        _playerGUID.Clear();

        // It stopped for a chicken that never came
        if (waiting && !me->isInCombat())
            me->GetMotionMaster()->InitDefault();
    }

    EventMap _events;
    ObjectGuid _chickenGUID;
    ObjectGuid _playerGUID;
    bool _grabbingChicken;
};

// 44935 - Mutant Bush Chicken
// Released from its cage at a Forest Ettin, it runs up to the ettin to be eaten. Nothing attacks it on the way.
struct npc_silverpine_mutant_bush_chicken : public ScriptedAI
{
    npc_silverpine_mutant_bush_chicken(Creature* creature) : ScriptedAI(creature) { }

    void Reset() override
    {
        me->SetReactState(REACT_PASSIVE);
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);
    }

    void IsSummonedBy(Unit* summoner) override
    {
        _summonerGUID = summoner->GetGUID();
        if (Player* player = summoner->ToPlayer())
            if (player->GetQuestStatus(QUEST_ITS_ONLY_POISONOUS_IF_YOU_INGEST_IT) == QUEST_STATUS_INCOMPLETE)
                me->PlayDirectSound(SOUND_CHICKEN_MOUNT_WOUND, player);
    }

    void SetGUID(ObjectGuid const& guid, int32 id) override
    {
        if (id != NPC_FOREST_ETTIN || !_ettinGUID.IsEmpty())
            return;

        _ettinGUID = guid;

        if (Creature* ettin = ObjectAccessor::GetCreature(*me, _ettinGUID))
            me->SetFacingToObject(ettin);

        _events.ScheduleEvent(EVENT_CHICKEN_MOVE_TO_ETTIN, 1000);
    }

    void MovementInform(uint32 type, uint32 pointId) override
    {
        if (type != POINT_MOTION_TYPE || pointId != POINT_CHICKEN_NEAR_ETTIN)
            return;

        Creature* ettin = ObjectAccessor::GetCreature(*me, _ettinGUID);
        if (!ettin)
            return;

        // The ettin may have walked on, or still be fighting
        if (me->GetDistance(ettin) > 5.0f)
            _events.ScheduleEvent(EVENT_CHICKEN_MOVE_TO_ETTIN, 500);
        else if (ettin->IsAIEnabled)
            ettin->AI()->DoAction(ACTION_ETTIN_NOTICE_CHICKEN);
    }

    void UpdateAI(uint32 diff) override
    {
        Unit* summoner = ObjectAccessor::GetUnit(*me, _summonerGUID);
        if (!summoner || !summoner->IsInWorld())
        {
            me->DespawnOrUnsummon();
            return;
        }

        _events.Update(diff);

        if (_events.ExecuteEvent() == EVENT_CHICKEN_MOVE_TO_ETTIN && !me->GetVehicle())
            if (Creature* ettin = ObjectAccessor::GetCreature(*me, _ettinGUID))
                me->GetMotionMaster()->MovePoint(POINT_CHICKEN_NEAR_ETTIN, ettin->GetPositionX(), ettin->GetPositionY(), ettin->GetPositionZ(), false);
    }

    bool IsBoundToEttin() const { return !_ettinGUID.IsEmpty(); }

private:
    EventMap _events;
    ObjectGuid _summonerGUID;
    ObjectGuid _ettinGUID;
};

// 83902 - Release Diseased Mutant Bush Chicken
// The chicken just released by the player is sent at the targeted Forest Ettin
class spell_silverpine_release_diseased_mutant_bush_chicken : public SpellScript
{
    PrepareSpellScript(spell_silverpine_release_diseased_mutant_bush_chicken);

    void HandleDummy(SpellEffIndex /*effIndex*/)
    {
        Unit* caster = GetCaster();
        Creature* ettin = GetHitCreature();
        if (!ettin || ettin->GetEntry() != NPC_FOREST_ETTIN || !ettin->IsAIEnabled)
            return;

        for (Creature* chicken : GetOwnedCreatures(caster, NPC_MUTANT_BUSH_CHICKEN, 10.0f))
        {
            if (!chicken->IsAIEnabled)
                continue;

            npc_silverpine_mutant_bush_chicken* chickenAI = dynamic_cast<npc_silverpine_mutant_bush_chicken*>(chicken->AI());
            if (!chickenAI || chickenAI->IsBoundToEttin())
                continue;

            ettin->AI()->SetGUID(chicken->GetGUID(), NPC_MUTANT_BUSH_CHICKEN);
            chicken->AI()->SetGUID(ettin->GetGUID(), NPC_FOREST_ETTIN);
            break;
        }
    }

    void Register() override
    {
        OnEffectHitTarget += SpellEffectFn(spell_silverpine_release_diseased_mutant_bush_chicken::HandleDummy, EFFECT_1, SPELL_EFFECT_DUMMY);
    }
};

enum LostInTheDarkness
{
    NPC_BLOODFANG_SCAVENGER                     = 44547,
    NPC_RABID_WORG                              = 1766,
    NPC_GIANT_RABID_BEAR                        = 1797,

    SPELL_FREE_WEBBED_VICTIM_RANDOM             = 83919,
    SPELL_FREE_WEBBED_VICTIM                    = 83927,
    SPELL_SINISTER_STRIKE                       = 60195,

    EVENT_SEA_DOG_FREED_TALK                    = 1,
    EVENT_SEA_DOG_SINISTER_STRIKE               = 2,

    TALK_SEA_DOG_FREED                          = 0
};

// 44941 - Webbed Victim
// Cutting a victim free during Lost in the Darkness frees an Orc Sea Dog half of the time; otherwise there is a foe in the web, or
// nothing. The roll is made just before the killing blow. The Sea Dog spell (83927) is instant and summons at the web, so the
// player casts it then. The empty-web spell (83919) has a missile speed, so it always hits on a later tick; aimed at a web that was
// alive when cast, its hit was dropped once the web had died. The web casts it on itself from JustDied instead (it is castable while
// dead and can target the dead), with the player as the original caster. Cast by the web, its 7.3.5 web-burst visual, which plays
// at the caster's destination (effect 1), also lands on the web rather than where the player stands.
struct npc_silverpine_webbed_victim : public ScriptedAI
{
    npc_silverpine_webbed_victim(Creature* creature) : ScriptedAI(creature), _freed(false) { }

    void Reset() override
    {
        _freed = false;
        _playerGUID.Clear();
        me->SetReactState(REACT_PASSIVE);
    }

    void DamageTaken(Unit* attacker, uint32& damage, DamageEffectType /*dmgType*/) override
    {
        if (_freed || damage < me->GetHealth() || !attacker)
            return;

        _freed = true;

        Player* player = attacker->GetCharmerOrOwnerPlayerOrPlayerItself();
        if (player && player->GetQuestStatus(QUEST_LOST_IN_THE_DARKNESS) == QUEST_STATUS_INCOMPLETE)
        {
            if (roll_chance_i(50))
                player->CastSpell(me, SPELL_FREE_WEBBED_VICTIM, true);
            else
                _playerGUID = player->GetGUID();
        }
    }

    void JustDied(Unit* /*killer*/) override
    {
        if (!_playerGUID.IsEmpty())
            me->CastSpell(me, SPELL_FREE_WEBBED_VICTIM_RANDOM, true, nullptr, nullptr, _playerGUID);
    }

    void UpdateAI(uint32 /*diff*/) override { }

private:
    bool _freed;
    ObjectGuid _playerGUID;
};

// 83919 - Free Webbed Victim
// A Bloodfang Scavenger, a Rabid Worg or a Giant Rabid Bear comes out of the web and attacks, or nothing does. 7.3.5 added a
// second dummy effect on the caster's destination: only effect 0 is handled. The dead web casts it on itself for the player (the
// original caster), who summons the foe at the web and is attacked by it.
class spell_silverpine_free_webbed_victim_random : public SpellScript
{
    PrepareSpellScript(spell_silverpine_free_webbed_victim_random);

    void HandleDummy(SpellEffIndex /*effIndex*/)
    {
        Unit* caster = GetOriginalCaster();
        Unit* web = GetHitUnit();
        if (!caster || !web)
            return;

        static uint32 const foes[] = { NPC_BLOODFANG_SCAVENGER, NPC_RABID_WORG, NPC_GIANT_RABID_BEAR, 0 };
        uint32 entry = foes[urand(0, 3)];
        if (!entry)
            return;

        if (Creature* foe = caster->SummonCreature(entry, web->GetPosition(), TEMPSUMMON_TIMED_DESPAWN_OUT_OF_COMBAT, 30000))
            if (foe->IsAIEnabled)
                foe->AI()->AttackStart(caster);
    }

    void Register() override
    {
        OnEffectHitTarget += SpellEffectFn(spell_silverpine_free_webbed_victim_random::HandleDummy, EFFECT_0, SPELL_EFFECT_DUMMY);
    }
};

// 44942 - Orc Sea Dog
// Freed from a web: counts for Lost in the Darkness, follows the player and joins their fights. Leaves when the player dies or
// is gone, or when Admiral Hatchet takes the quest.
struct npc_silverpine_orc_sea_dog : public ScriptedAI
{
    npc_silverpine_orc_sea_dog(Creature* creature) : ScriptedAI(creature) { }

    void Reset() override
    {
        me->SetPowerType(POWER_ENERGY);
        me->SetMaxPower(POWER_ENERGY, 100);
        me->SetPower(POWER_ENERGY, 100);
        me->SetReactState(REACT_DEFENSIVE);
        _events.CancelEvent(EVENT_SEA_DOG_SINISTER_STRIKE);
        if (Player* player = ObjectAccessor::GetPlayer(*me, _playerGUID))
            me->GetMotionMaster()->MoveFollow(player, 5.0f, _followAngle);
    }

    void IsSummonedBy(Unit* summoner) override
    {
        Player* player = summoner->ToPlayer();
        if (!player)
            return;

        _playerGUID = player->GetGUID();
        player->KilledMonsterCredit(NPC_RESCUED_ORC_SEA_DOG);

        _followAngle = frand(1.57f, 4.71f);
        me->GetMotionMaster()->MoveFollow(player, 5.0f, _followAngle);
        _events.ScheduleEvent(EVENT_SEA_DOG_FREED_TALK, 1500);
    }

    void EnterCombat(Unit* /*who*/) override
    {
        _events.ScheduleEvent(EVENT_SEA_DOG_SINISTER_STRIKE, urand(2000, 4000));
    }

    void UpdateAI(uint32 diff) override
    {
        Player* player = ObjectAccessor::GetPlayer(*me, _playerGUID);
        if (!player || !player->IsInWorld() || !player->IsAlive())
        {
            me->DespawnOrUnsummon();
            return;
        }

        // Help the player
        if (!me->isInCombat())
            if (Unit* victim = player->getVictim())
                if (me->IsValidAttackTarget(victim))
                    AttackStart(victim);

        _events.Update(diff);

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_SEA_DOG_FREED_TALK:
                    Talk(TALK_SEA_DOG_FREED, player->GetGUID());
                    break;
                case EVENT_SEA_DOG_SINISTER_STRIKE:
                    if (me->getVictim())
                        DoCastVictim(SPELL_SINISTER_STRIKE);
                    _events.ScheduleEvent(EVENT_SEA_DOG_SINISTER_STRIKE, urand(6000, 8000));
                    break;
                default:
                    break;
            }
        }

        if (!UpdateVictim())
            return;

        DoMeleeAttackIfReady();
    }

private:
    EventMap _events;
    ObjectGuid _playerGUID;
    float _followAngle = float(M_PI);
};

/*######
## The Skittering Dark: Deeper into Darkness (27094)
######*/

enum SkitterwebMatriarch
{
    SPELL_SUMMON_SPIDERLINGS                    = 87084,
    SPELL_VENOM_SPLASH                          = 79607,

    EVENT_MATRIARCH_DROP                        = 1,
    EVENT_MATRIARCH_LAND                        = 2,
    EVENT_MATRIARCH_FIGHT                       = 3,
    EVENT_MATRIARCH_BACK_ON_CEILING             = 4,
    EVENT_MATRIARCH_SUMMON_SPIDERLINGS          = 5,
    EVENT_MATRIARCH_VENOM_SPLASH                = 6,

    ANIMKIT_MATRIARCH_RESET                     = 0,
    ANIMKIT_MATRIARCH_INTERACT                  = 1,
    ANIMKIT_MATRIARCH_LURKING_ON_CEILING        = 865,
    ANIMKIT_MATRIARCH_HANGING_BY_WEB            = 866,

    // Lost in the Darkness (27093) and Deeper into Darkness (27094) are in ForsakenRearGuard above
    QUEST_SKITTERWEB_MENACE                     = 27095
};

float const MatriarchQuestPushRange = 30.0f;

// 44906 - Skitterweb Matriarch
// Lurks on the ceiling of the Skittering Dark and drops down on whoever comes near; climbs back up when she gets home.
// Legion keeps her gravity off on the ceiling through creature_template_movement Flight 1 (Creature::UpdateMovementFlags runs on
// every update and would undo a scripted SetDisableGravity otherwise; while she falls it leaves her alone). Her web strands
// (Skitterweb Web) come from her template aura 83826, as in Legion's data: the script does not cast them again.
struct npc_silverpine_skitterweb_matriarch : public ScriptedAI
{
    npc_silverpine_skitterweb_matriarch(Creature* creature) : ScriptedAI(creature), _onCeiling(true) { }

    void InitializeAI() override
    {
        _ceilingPos = me->GetHomePosition();
        SetOnCeiling();
        ScriptedAI::InitializeAI();
    }

    void JustRespawned() override
    {
        me->SetHomePosition(_ceilingPos);
        SetOnCeiling();
        ScriptedAI::JustRespawned();
    }

    void Reset() override
    {
        _events.Reset();
    }

    void JustReachedHome() override
    {
        // Home is the spot she dropped onto: up the web again
        if (_onCeiling)
            return;

        me->SetAnimKitId(ANIMKIT_MATRIARCH_HANGING_BY_WEB);
        me->GetMotionMaster()->MoveJump(_ceilingPos, 8.0f, 8.0f);
        _events.ScheduleEvent(EVENT_MATRIARCH_BACK_ON_CEILING, 1500);
    }

    // On the ceiling she must not chase anyone through the air
    void AttackStart(Unit* who) override
    {
        if (_onCeiling)
            AttackStartNoMove(who);
        else
            ScriptedAI::AttackStart(who);
    }

    // Creature::CanStartAttack turns down anyone far below a creature that cannot fly, and the ceiling can block line of sight,
    // so she drops on whoever comes within her aggro radius by herself
    void MoveInLineOfSight(Unit* who) override
    {
        if (Player* player = who->ToPlayer())
            if (me->IsWithinDistInMap(player, MatriarchQuestPushRange))
                TryPushDeeperIntoDarkness(player);

        if (!_onCeiling || me->isInCombat())
        {
            ScriptedAI::MoveInLineOfSight(who);
            return;
        }

        if (who->IsControlledByPlayer() && me->IsHostileTo(who) && me->IsValidAttackTarget(who)
            && me->IsWithinDist2d(who, me->GetAttackDistance(who)))
            AttackStart(who);
    }

    void EnterCombat(Unit* /*who*/) override
    {
        if (!_onCeiling)
        {
            ScheduleCombatEvents();
            return;
        }

        me->SetAnimKitId(ANIMKIT_MATRIARCH_RESET);
        me->PlayOneShotAnimKit(ANIMKIT_MATRIARCH_HANGING_BY_WEB);
        _events.ScheduleEvent(EVENT_MATRIARCH_DROP, 3500);
    }

    void JustSummoned(Creature* summon) override
    {
        if (Unit* victim = me->getVictim())
            if (summon->IsAIEnabled)
                summon->AI()->AttackStart(victim);
    }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_MATRIARCH_DROP:
                    me->SetDisableGravity(false);
                    me->SetHover(false);
                    me->GetMotionMaster()->MoveFall();
                    _events.ScheduleEvent(EVENT_MATRIARCH_LAND, 1000);
                    break;
                case EVENT_MATRIARCH_LAND:
                    me->PlayOneShotAnimKit(ANIMKIT_MATRIARCH_INTERACT);
                    me->SetHomePosition(me->GetPosition());
                    _onCeiling = false;
                    _events.ScheduleEvent(EVENT_MATRIARCH_FIGHT, 1500);
                    break;
                case EVENT_MATRIARCH_FIGHT:
                    if (Unit* victim = me->getVictim())
                        ScriptedAI::AttackStart(victim);
                    ScheduleCombatEvents();
                    break;
                case EVENT_MATRIARCH_BACK_ON_CEILING:
                    me->SetHomePosition(_ceilingPos);
                    SetOnCeiling();
                    break;
                case EVENT_MATRIARCH_SUMMON_SPIDERLINGS:
                    DoCastSelf(SPELL_SUMMON_SPIDERLINGS);
                    break;
                case EVENT_MATRIARCH_VENOM_SPLASH:
                    DoCastVictim(SPELL_VENOM_SPLASH);
                    _events.ScheduleEvent(EVENT_MATRIARCH_VENOM_SPLASH, urand(15000, 18000));
                    break;
                default:
                    break;
            }
        }

        if (!UpdateVictim())
            return;

        if (!_onCeiling)
            DoMeleeAttackIfReady();
    }

private:
    // Retail pushes Deeper into Darkness (AUTO_ACCEPT) to whoever reaches the back of the cave while on Skitterweb Menace or
    // Lost in the Darkness, without handing either in first (Wowhead comments 2010-11-24 and 2016-11-08: "As I got closer to the
    // back of the cave where the Matriarch is, it popped up automatically ... without completing the other quests"). Its
    // PrevQuestID 27095 (rewarded) only gates Warlord Torok's offer, so CanTakeQuest is not asked here. Added silently, as the
    // radio quests in zone_burning_steppes_vigil.cpp: a quest-details window would be answered with the Matriarch as giver, and
    // she does not start the quest. MoveInLineOfSight runs whether she is on the ceiling, fighting, or ignores the player for his
    // level.
    void TryPushDeeperIntoDarkness(Player* player)
    {
        if (player->GetQuestStatus(QUEST_DEEPER_INTO_DARKNESS) != QUEST_STATUS_NONE)
            return;

        if (player->GetQuestStatus(QUEST_SKITTERWEB_MENACE) == QUEST_STATUS_NONE
            && player->GetQuestStatus(QUEST_LOST_IN_THE_DARKNESS) == QUEST_STATUS_NONE)
            return;

        Quest const* quest = sQuestDataStore->GetQuestTemplate(QUEST_DEEPER_INTO_DARKNESS);
        if (!quest || !player->CanAddQuest(quest, false)) // no "log full" message: this runs on every step he takes
            return;

        player->AddQuestAndCheckCompletion(quest, nullptr);
    }

    void SetOnCeiling()
    {
        _onCeiling = true;
        me->SetDisableGravity(true);
        me->SetFacingTo(_ceilingPos.GetOrientation());
        me->SetAnimKitId(ANIMKIT_MATRIARCH_LURKING_ON_CEILING);
    }

    void ScheduleCombatEvents()
    {
        _events.ScheduleEvent(EVENT_MATRIARCH_SUMMON_SPIDERLINGS, 5000);
        _events.ScheduleEvent(EVENT_MATRIARCH_VENOM_SPLASH, urand(9000, 14000));
    }

    EventMap _events;
    Position _ceilingPos;
    bool _onCeiling;
};

/*######
## Fenris Isle: Rise, Forsaken (27097) and No Escape (27099)
######*/

enum FenrisIsle
{
    QUEST_RISE_FORSAKEN                         = 27097,
    QUEST_NO_ESCAPE                             = 27099,

    NPC_AGATHA_FENRIS                           = 44951,
    NPC_FORSAKEN_RAISED_CREDIT                  = 44953,
    NPC_FENRIS_KEEP_STALKER                     = 45032,

    SPELL_AGATHA_BROADCAST                      = 83978,
    SPELL_SUMMON_AGATHA_FENRIS                  = 83982,
    SPELL_RAISE_FORSAKEN_FENRIS                 = 83993,
    SPELL_DOOMHOWL                              = 84012,
    SPELL_UNHOLY_DARKNESS                       = 84013,
    SPELL_UNHOLY_SMITE                          = 84014,
    SPELL_RIDE_VEHICLE_HARDCODED_AGATHA         = 46598,

    TALK_AGATHA_BROADCAST                       = 0,
    TALK_AGATHA_RISE_FORSAKEN                   = 1,
    TALK_AGATHA_PRE_EVENT                       = 2,
    TALK_AGATHA_POST_EVENT1                     = 3,
    TALK_AGATHA_POST_EVENT2                     = 4
};

// Agatha is the player's guardian (Summon Agatha), so she is found through her summoner
static Creature* FindAgathaOf(Player* player, float range)
{
    return FindOwnSummon(player, NPC_AGATHA_FENRIS, range);
}

// Every Agatha the player has summoned on this map (the player's summon list by entry). Legion's TempSummon does not evict an
// older summon of the same slot, so an Agatha left behind (after a flight, out of reach) must go before a new one comes.
static void DespawnAgathasOf(Player* player)
{
    GuidList guids = *player->GetSummonList(NPC_AGATHA_FENRIS);
    for (ObjectGuid const& guid : guids)
        if (Creature* agatha = ObjectAccessor::GetCreature(*player, guid))
            agatha->DespawnOrUnsummon();
}

// 83979 - Bond of the Val'kyr
// Keeps Agatha with the player from Rise, Forsaken until No Escape is turned in. Applied and removed by spell_area (Legion does
// not save auras of spells with spell_area rows and applies them again on entering the area).
class spell_silverpine_bond_of_the_valkyr : public AuraScript
{
    PrepareAuraScript(spell_silverpine_bond_of_the_valkyr);

    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_SUMMON_AGATHA_FENRIS, SPELL_AGATHA_BROADCAST });
    }

    void OnApply(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        Player* player = GetTarget()->ToPlayer();
        if (player && player->IsInWorld() && !FindAgathaOf(player, 50.0f))
        {
            DespawnAgathasOf(player);
            player->CastSpell(player, SPELL_SUMMON_AGATHA_FENRIS, true);
        }
    }

    void OnRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        GetTarget()->RemoveAurasDueToSpell(SPELL_SUMMON_AGATHA_FENRIS);
    }

    // The bond ticks every minute with Agatha Broadcast; check for Agatha every few seconds and broadcast on every 12th tick
    void CalcPeriodic(AuraEffect const* /*aurEff*/, bool& isPeriodic, int32& amplitude)
    {
        isPeriodic = true;
        amplitude = 5 * IN_MILLISECONDS;
    }

    // Agatha is not saved with the player and is left behind by a flight or a teleport: bring her back after a login, her death,
    // the player's death or when the player is out of her reach
    void OnPeriodic(AuraEffect const* aurEff)
    {
        PreventDefaultAction();

        Player* player = GetTarget()->ToPlayer();
        if (!player || !player->IsInWorld())
            return;

        if (aurEff->GetTickNumber() % 12 == 0)
            player->CastSpell(player, SPELL_AGATHA_BROADCAST, true, nullptr, aurEff);

        if (!player->IsAlive() || player->isInFlight() || player->GetVehicle())
            return;

        if (!FindAgathaOf(player, 50.0f))
        {
            // Only ever one Agatha: the one left behind goes before the new one is summoned
            DespawnAgathasOf(player);
            player->RemoveAurasDueToSpell(SPELL_SUMMON_AGATHA_FENRIS);
            player->CastSpell(player, SPELL_SUMMON_AGATHA_FENRIS, true);
        }
    }

    void Register() override
    {
        OnEffectApply += AuraEffectApplyFn(spell_silverpine_bond_of_the_valkyr::OnApply, EFFECT_0, SPELL_AURA_DUMMY, AURA_EFFECT_HANDLE_REAL);
        OnEffectRemove += AuraEffectRemoveFn(spell_silverpine_bond_of_the_valkyr::OnRemove, EFFECT_0, SPELL_AURA_DUMMY, AURA_EFFECT_HANDLE_REAL);
        DoEffectCalcPeriodic += AuraEffectCalcPeriodicFn(spell_silverpine_bond_of_the_valkyr::CalcPeriodic, EFFECT_1, SPELL_AURA_PERIODIC_TRIGGER_SPELL);
        OnEffectPeriodic += AuraEffectPeriodicFn(spell_silverpine_bond_of_the_valkyr::OnPeriodic, EFFECT_1, SPELL_AURA_PERIODIC_TRIGGER_SPELL);
    }
};

Position const AgathaBackFrontyardPos = { 982.57f, 671.04f, 77.298f };

enum AgathaFenrisIsle
{
    SPELL_SUMMON_FENRIS_CAMERA                  = 84068,

    EVENT_AGATHA_CHECK_PLAYER_HEALTH            = 1,
    EVENT_UNHOLY_SMITE                          = 2,
    EVENT_DOOMHOWL                              = 3,
    EVENT_AGATHA_SUMMON_CAMERA                  = 4,
    EVENT_AGATHA_RUN_TALK                       = 5,
    EVENT_AGATHA_FLEE                           = 6,
    EVENT_AGATHA_ARRIVED                        = 7,
    EVENT_AGATHA_CHECK_CAMERA                   = 8,

    ACTION_AGATHA_NO_ESCAPE_START               = 1,
    ACTION_AGATHA_RUN_TALK                      = 2,
    ACTION_AGATHA_FLEE                          = 3,
    ACTION_AGATHA_RESET                         = 4,

    DATA_AGATHA_SCENE_STARTED                   = 1,

    PATH_AGATHA_TO_FORSAKEN                     = 449510,

    // Indexes in the path as MovementInform passes them (0-based)
    WAYPOINT_SPEED_UP                           = 13,
    WAYPOINT_ARRIVED_TO_FORSAKEN                = 18,

    POINT_AGATHA_BACK_FRONTYARD                 = 1
};

float const AgathaFleeSpeedRate     = 7.7937083f / 7.0f;
float const AgathaFastFleeSpeedRate = 15.880999f / 7.0f;
float const AgathaNormalSpeedRate   = 1.14286f;
float const AgathaChaseDistance     = 1.5f;

// 44951 - Agatha
// The player's guardian while Bond of the Val'kyr lasts: follows and helps the player, heals them, raises the Hillsbrad Refugees they
// kill (Rise, Forsaken), and in Fenris Keep leads the player into the meeting of the human leaders, then flies them back to
// Forsaken High Command (No Escape). Her flight keeps its gravity off through her creature_template_movement row (Flight 1).
struct npc_silverpine_agatha_fenris_isle : public ScriptedAI
{
    npc_silverpine_agatha_fenris_isle(Creature* creature) : ScriptedAI(creature), _sceneStarted(false), _fleeing(false) { }

    void IsSummonedBy(Unit* summoner) override
    {
        _summonerGUID = summoner->GetGUID();
        me->SetReactState(REACT_DEFENSIVE);
        FollowSummoner();
        _events.ScheduleEvent(EVENT_AGATHA_CHECK_PLAYER_HEALTH, 1000);
    }

    void Reset() override
    {
        _events.CancelEvent(EVENT_UNHOLY_SMITE);
        _events.CancelEvent(EVENT_DOOMHOWL);
    }

    void EnterEvadeMode() override
    {
        if (_sceneStarted)
            return;

        // Her auras stay: Death Walk lets her owner cross Lordamere Lake
        me->DeleteThreatList();
        me->CombatStop(true);
        Reset();
        FollowSummoner();
    }

    void SpellHit(Unit* /*caster*/, SpellInfo const* spellInfo) override
    {
        if (spellInfo->Id != SPELL_AGATHA_BROADCAST || _sceneStarted)
            return;

        if (Player* player = GetSummoner())
            Talk(TALK_AGATHA_BROADCAST, player->GetGUID());
    }

    uint32 GetData(uint32 type) const override
    {
        return type == DATA_AGATHA_SCENE_STARTED && _sceneStarted ? 1 : 0;
    }

    void DoAction(int32 const action) override
    {
        switch (action)
        {
            case ACTION_AGATHA_NO_ESCAPE_START:
                StartNoEscape();
                break;
            case ACTION_AGATHA_RUN_TALK:
                _events.ScheduleEvent(EVENT_AGATHA_RUN_TALK, 1000);
                break;
            case ACTION_AGATHA_FLEE:
                _events.ScheduleEvent(EVENT_AGATHA_FLEE, 1000);
                break;
            case ACTION_AGATHA_RESET:
                if (!_fleeing)
                    EndScene();
                break;
            default:
                break;
        }
    }

    // Her combat reach is far smaller than her model, so a melee chase put her inside her target: keep to its back
    void AttackStart(Unit* who) override
    {
        if (who && me->Attack(who, true))
            me->GetMotionMaster()->MoveChase(who, AgathaChaseDistance, float(M_PI));
    }

    void OwnerAttacked(Unit* target) override
    {
        HelpOwner(target);
    }

    void OwnerDamagedBy(Unit* attacker) override
    {
        HelpOwner(attacker);
    }

    void EnterCombat(Unit* /*who*/) override
    {
        _events.ScheduleEvent(EVENT_UNHOLY_SMITE, 500);
        _events.ScheduleEvent(EVENT_DOOMHOWL, urand(2000, 3000));
    }

    void MovementInform(uint32 type, uint32 pointId) override
    {
        if (type != WAYPOINT_MOTION_TYPE || !_fleeing)
            return;

        if (pointId == WAYPOINT_SPEED_UP)
            SetFlightSpeedRate(AgathaFastFleeSpeedRate);
        else if (pointId == WAYPOINT_ARRIVED_TO_FORSAKEN)
            _events.ScheduleEvent(EVENT_AGATHA_ARRIVED, 100);
    }

    void UpdateAI(uint32 diff) override
    {
        Player* player = GetSummoner();
        if (!player || !player->IsInWorld() || !player->IsAlive() || !player->HasAura(SPELL_SUMMON_AGATHA_FENRIS))
        {
            if (player && player->GetVehicleBase() == me)
                player->ExitVehicle();
            me->DespawnOrUnsummon();
            return;
        }

        _events.Update(diff);

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_AGATHA_CHECK_PLAYER_HEALTH:
                    if (!_sceneStarted && !me->HasUnitState(UNIT_STATE_CASTING) && player->GetHealthPct() < 75.0f)
                        me->CastSpell(player, SPELL_UNHOLY_DARKNESS, false);
                    _events.ScheduleEvent(EVENT_AGATHA_CHECK_PLAYER_HEALTH, 1000);
                    break;
                case EVENT_DOOMHOWL:
                    DoCastVictim(SPELL_DOOMHOWL);
                    _events.ScheduleEvent(EVENT_DOOMHOWL, urand(14000, 18000));
                    break;
                case EVENT_UNHOLY_SMITE:
                    DoCastVictim(SPELL_UNHOLY_SMITE);
                    _events.ScheduleEvent(EVENT_UNHOLY_SMITE, urand(4000, 6000));
                    break;
                case EVENT_AGATHA_SUMMON_CAMERA:
                    // Force Cast Fenris Camera, done directly: the player sits in the camera, which plays the meeting
                    player->CastSpell(player, SPELL_SUMMON_FENRIS_CAMERA, true);
                    _events.ScheduleEvent(EVENT_AGATHA_CHECK_CAMERA, 3000);
                    break;
                case EVENT_AGATHA_CHECK_CAMERA:
                    // The player did not get into the camera: wait for the next try
                    if (!player->GetVehicle())
                        EndScene();
                    break;
                case EVENT_AGATHA_RUN_TALK:
                    me->SetFacingTo(3.159046f);
                    Talk(TALK_AGATHA_POST_EVENT1, player->GetGUID());
                    break;
                case EVENT_AGATHA_FLEE:
                    // Reverse Cast Ride Vehicle, done directly
                    _fleeing = true;
                    player->ExitVehicle();
                    player->CastSpell(me, SPELL_RIDE_VEHICLE_HARDCODED_AGATHA, true);
                    Talk(TALK_AGATHA_POST_EVENT2, player->GetGUID());
                    player->KilledMonsterCredit(NPC_AGATHA_FENRIS);
                    me->SetCanFly(true);
                    me->SetDisableGravity(true);
                    SetFlightSpeedRate(AgathaFleeSpeedRate);
                    me->GetMotionMaster()->Clear();
                    me->GetMotionMaster()->MovePath(PATH_AGATHA_TO_FORSAKEN, false);
                    break;
                case EVENT_AGATHA_ARRIVED:
                    if (player->GetVehicleBase() == me)
                        player->ExitVehicle();
                    _fleeing = false;
                    me->SetCanFly(false);
                    SetFlightSpeedRate(AgathaNormalSpeedRate);
                    EndScene();
                    break;
                default:
                    break;
            }
        }

        // OwnerAttacked/OwnerDamagedBy may not cover every fight of the player: join it from here too
        if (!me->getVictim())
        {
            if (Unit* target = player->getVictim())
                HelpOwner(target);
            else if (!player->getAttackers()->empty())
                HelpOwner(*player->getAttackers()->begin());
        }

        if (!UpdateVictim())
            return;

        DoMeleeAttackIfReady();
    }

private:
    Player* GetSummoner() const
    {
        return ObjectAccessor::GetPlayer(*me, _summonerGUID);
    }

    void FollowSummoner()
    {
        if (Player* player = GetSummoner())
        {
            me->GetMotionMaster()->Clear();
            me->GetMotionMaster()->MoveFollow(player, 3.0f, float(M_PI / 2.0f));
        }
    }

    void HelpOwner(Unit* target)
    {
        if (!_sceneStarted && target && !me->getVictim() && me->IsValidAttackTarget(target))
            AttackStart(target);
    }

    void SetFlightSpeedRate(float rate)
    {
        me->SetSpeed(MOVE_RUN, rate);
        me->SetSpeed(MOVE_FLIGHT, rate);
    }

    void StartNoEscape()
    {
        if (_sceneStarted)
            return;

        _sceneStarted = true;

        me->CombatStop(true);
        me->SetReactState(REACT_PASSIVE);
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);
        me->GetMotionMaster()->Clear();
        me->GetMotionMaster()->MovePoint(POINT_AGATHA_BACK_FRONTYARD, AgathaBackFrontyardPos, false);

        if (Player* player = GetSummoner())
            Talk(TALK_AGATHA_PRE_EVENT, player->GetGUID());

        // The player has just been moved to the back of the frontyard
        _events.ScheduleEvent(EVENT_AGATHA_SUMMON_CAMERA, 1000);
    }

    void EndScene()
    {
        _sceneStarted = false;
        _events.CancelEvent(EVENT_AGATHA_SUMMON_CAMERA);
        _events.CancelEvent(EVENT_AGATHA_CHECK_CAMERA);
        _events.CancelEvent(EVENT_AGATHA_RUN_TALK);
        _events.CancelEvent(EVENT_AGATHA_FLEE);
        me->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);
        me->SetReactState(REACT_DEFENSIVE);
        FollowSummoner();
    }

    EventMap _events;
    ObjectGuid _summonerGUID;
    bool _sceneStarted;
    bool _fleeing;
};

// 83993 - Raise Forsaken (Agatha on a Hillsbrad Refugee)
// Its second effect triggers Kill Credit (83996, TARGET_UNIT_MASTER) through Agatha's master; whether Legion's trigger chain ends on
// the player is not certain, so the credit is given here when the raise lands on the refugee (effect 0), to Agatha's owner, and the
// trigger is not run: each raise counts exactly once.
class spell_silverpine_raise_forsaken_fenris_isle : public SpellScript
{
    PrepareSpellScript(spell_silverpine_raise_forsaken_fenris_isle);

    void HandleCredit(SpellEffIndex /*effIndex*/)
    {
        Unit* caster = GetCaster();
        Player* player = caster ? caster->GetCharmerOrOwnerPlayerOrPlayerItself() : nullptr;
        if (player && player->GetQuestStatus(QUEST_RISE_FORSAKEN) == QUEST_STATUS_INCOMPLETE)
            player->KilledMonsterCredit(NPC_FORSAKEN_RAISED_CREDIT);
    }

    void PreventTrigger(SpellEffIndex effIndex)
    {
        PreventHitDefaultEffect(effIndex);
    }

    void Register() override
    {
        OnEffectHitTarget += SpellEffectFn(spell_silverpine_raise_forsaken_fenris_isle::HandleCredit, EFFECT_0, SPELL_EFFECT_APPLY_AURA);
        OnEffectHitTarget += SpellEffectFn(spell_silverpine_raise_forsaken_fenris_isle::PreventTrigger, EFFECT_1, SPELL_EFFECT_TRIGGER_SPELL);
    }
};

enum SpellForsakenTrooperMasterScriptFenrisIsle
{
    SPELL_FORSAKEN_TROOPER_MALE_01_F            = 83998,
    SPELL_FORSAKEN_TROOPER_MALE_02_F            = 83999,
    SPELL_FORSAKEN_TROOPER_MALE_03_F            = 84000,
    SPELL_FORSAKEN_TROOPER_MALE_04_F            = 84001,
    SPELL_FORSAKEN_TROOPER_FEMALE_01_F          = 84002,
    SPELL_FORSAKEN_TROOPER_FEMALE_02_F          = 84003,
    SPELL_FORSAKEN_TROOPER_FEMALE_03_F          = 84004,
    SPELL_FORSAKEN_TROOPER_FEMALE_04_F          = 84005,

    DISPLAY_MALE_01_F                           = 33978,
    DISPLAY_MALE_02_F                           = 33979,
    DISPLAY_MALE_03_F                           = 33980,
    DISPLAY_MALE_04_F                           = 33981,
    DISPLAY_FEMALE_01_F                         = 33982,
    DISPLAY_FEMALE_02_F                         = 33983,
    DISPLAY_FEMALE_03_F                         = 33984,
    DISPLAY_FEMALE_04_F                         = 33985,

    DISPLAY_MALE_01_D_F                         = 33986,
    DISPLAY_MALE_02_D_F                         = 33987,
    DISPLAY_MALE_03_D_F                         = 33988,
    DISPLAY_MALE_04_D_F                         = 33989,
    DISPLAY_FEMALE_01_D_F                       = 33991,
    DISPLAY_FEMALE_02_D_F                       = 33992,
    DISPLAY_FEMALE_03_D_F                       = 33993,
    DISPLAY_FEMALE_04_D_F                       = 33994
};

// 83997 - Forsaken Trooper Master Script (Fenris Isle)
// Raises a Hillsbrad Refugee as the Forsaken Trooper that matches its human model
class spell_silverpine_forsaken_trooper_masterscript_fenris_isle : public SpellScript
{
    PrepareSpellScript(spell_silverpine_forsaken_trooper_masterscript_fenris_isle);

    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo
        ({
            SPELL_FORSAKEN_TROOPER_MALE_01_F, SPELL_FORSAKEN_TROOPER_MALE_02_F, SPELL_FORSAKEN_TROOPER_MALE_03_F, SPELL_FORSAKEN_TROOPER_MALE_04_F,
            SPELL_FORSAKEN_TROOPER_FEMALE_01_F, SPELL_FORSAKEN_TROOPER_FEMALE_02_F, SPELL_FORSAKEN_TROOPER_FEMALE_03_F, SPELL_FORSAKEN_TROOPER_FEMALE_04_F
        });
    }

    void HandleScriptEffect(SpellEffIndex /*effIndex*/)
    {
        Unit* caster = GetCaster();

        uint32 spellId = caster->getGender() == GENDER_MALE ? SPELL_FORSAKEN_TROOPER_MALE_01_F : SPELL_FORSAKEN_TROOPER_FEMALE_01_F;
        switch (caster->GetDisplayId())
        {
            case DISPLAY_MALE_01_F:   spellId = SPELL_FORSAKEN_TROOPER_MALE_01_F;   break;
            case DISPLAY_MALE_02_F:   spellId = SPELL_FORSAKEN_TROOPER_MALE_02_F;   break;
            case DISPLAY_MALE_03_F:   spellId = SPELL_FORSAKEN_TROOPER_MALE_03_F;   break;
            case DISPLAY_MALE_04_F:   spellId = SPELL_FORSAKEN_TROOPER_MALE_04_F;   break;
            case DISPLAY_FEMALE_01_F: spellId = SPELL_FORSAKEN_TROOPER_FEMALE_01_F; break;
            case DISPLAY_FEMALE_02_F: spellId = SPELL_FORSAKEN_TROOPER_FEMALE_02_F; break;
            case DISPLAY_FEMALE_03_F: spellId = SPELL_FORSAKEN_TROOPER_FEMALE_03_F; break;
            case DISPLAY_FEMALE_04_F: spellId = SPELL_FORSAKEN_TROOPER_FEMALE_04_F; break;
            default: break;
        }

        caster->CastSpell(caster, spellId, true);
    }

    void Register() override
    {
        OnEffectHitTarget += SpellEffectFn(spell_silverpine_forsaken_trooper_masterscript_fenris_isle::HandleScriptEffect, EFFECT_0, SPELL_EFFECT_SCRIPT_EFFECT);
    }
};

enum HillsbradRefugee
{
    SPELL_TROOPER_MASTERSCRIPT_FENRIS           = 83997,
    SPELL_MIGHT_OF_LORDAERON                    = 87104,

    EVENT_MIGHT_OF_LORDAERON                    = 1
};

// 44954, 44966 - Hillsbrad Refugee
// Killed by a player on Rise, Forsaken, it is raised by the player's Agatha (Notify Agatha, done directly), whose Raise Forsaken
// gives the player the Forsaken raised credit
struct npc_silverpine_hillsbrad_refugee : public ScriptedAI
{
    npc_silverpine_hillsbrad_refugee(Creature* creature) : ScriptedAI(creature), _raised(false) { }

    void Reset() override
    {
        _events.Reset();
        _raised = false;
    }

    void SpellHit(Unit* /*caster*/, SpellInfo const* spellInfo) override
    {
        if (spellInfo->Id != SPELL_RAISE_FORSAKEN_FENRIS || _raised)
            return;

        _raised = true;
        DoCast(me, SPELL_TROOPER_MASTERSCRIPT_FENRIS, true);
        me->DespawnOrUnsummon(2 * IN_MILLISECONDS);
    }

    void JustDied(Unit* killer) override
    {
        Player* player = killer ? killer->GetCharmerOrOwnerPlayerOrPlayerItself() : nullptr;
        if (!player || player->GetQuestStatus(QUEST_RISE_FORSAKEN) != QUEST_STATUS_INCOMPLETE)
            return;

        Creature* agatha = FindAgathaOf(player, 50.0f);
        if (!agatha || !agatha->IsAIEnabled || agatha->AI()->GetData(DATA_AGATHA_SCENE_STARTED))
            return;

        agatha->CastSpell(me, SPELL_RAISE_FORSAKEN_FENRIS, true);

        if (roll_chance_i(50))
            agatha->AI()->Talk(TALK_AGATHA_RISE_FORSAKEN, player->GetGUID());
    }

    void EnterCombat(Unit* /*who*/) override
    {
        _events.ScheduleEvent(EVENT_MIGHT_OF_LORDAERON, urand(3000, 8000));
    }

    void UpdateAI(uint32 diff) override
    {
        if (!UpdateVictim())
            return;

        _events.Update(diff);

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_MIGHT_OF_LORDAERON:
                    DoCast(me, SPELL_MIGHT_OF_LORDAERON);
                    _events.ScheduleEvent(EVENT_MIGHT_OF_LORDAERON, urand(15000, 18000));
                    break;
                default:
                    break;
            }
        }

        DoMeleeAttackIfReady();
    }

private:
    EventMap _events;
    bool _raised;
};

enum ForsakenTrooperFenrisIsle
{
    EVENT_REFUGEE_JUST_RISEN                    = 1,

    TALK_REFUGEE_JUST_RISEN                     = 0
};

// 44958, 44959, 44960, 44961 - Forsaken Trooper (Male)
// 44962, 44963, 44964, 44965 - Forsaken Trooper (Female)
// A raised Hillsbrad Refugee takes its model, speaks and leaves
struct npc_silverpine_forsaken_trooper_fenris_isle : public ScriptedAI
{
    npc_silverpine_forsaken_trooper_fenris_isle(Creature* creature) : ScriptedAI(creature) { }

    void IsSummonedBy(Unit* summoner) override
    {
        Creature* refugee = summoner->ToCreature();
        if (!refugee)
            return;

        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);
        me->SetReactState(REACT_PASSIVE);

        uint32 displayId = me->getGender() == GENDER_MALE ? DISPLAY_MALE_01_D_F : DISPLAY_FEMALE_01_D_F;
        switch (refugee->GetDisplayId())
        {
            case DISPLAY_MALE_01_F:   displayId = DISPLAY_MALE_01_D_F;   break;
            case DISPLAY_MALE_02_F:   displayId = DISPLAY_MALE_02_D_F;   break;
            case DISPLAY_MALE_03_F:   displayId = DISPLAY_MALE_03_D_F;   break;
            case DISPLAY_MALE_04_F:   displayId = DISPLAY_MALE_04_D_F;   break;
            case DISPLAY_FEMALE_01_F: displayId = DISPLAY_FEMALE_01_D_F; break;
            case DISPLAY_FEMALE_02_F: displayId = DISPLAY_FEMALE_02_D_F; break;
            case DISPLAY_FEMALE_03_F: displayId = DISPLAY_FEMALE_03_D_F; break;
            case DISPLAY_FEMALE_04_F: displayId = DISPLAY_FEMALE_04_D_F; break;
            default: break;
        }

        me->SetDisplayId(displayId);

        _events.ScheduleEvent(EVENT_REFUGEE_JUST_RISEN, 1000);

        me->DespawnOrUnsummon(4 * IN_MILLISECONDS);
    }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);

        while (uint32 eventId = _events.ExecuteEvent())
            if (eventId == EVENT_REFUGEE_JUST_RISEN)
                Talk(TALK_REFUGEE_JUST_RISEN);
    }

private:
    EventMap _events;
};

enum WorgenSentry
{
    SPELL_BATTLE_ROAR                           = 6507,
    SPELL_UNDYING_FRENZY                        = 80515,

    EVENT_UNDYING_FRENZY                        = 1,

    TALK_SENTRY_WARNING                         = 0
};

// 44987 - Worgen Sentry
struct npc_silverpine_worgen_sentry : public ScriptedAI
{
    npc_silverpine_worgen_sentry(Creature* creature) : ScriptedAI(creature) { }

    void Reset() override
    {
        _events.Reset();
    }

    void JustDied(Unit* /*killer*/) override
    {
        Talk(TALK_SENTRY_WARNING);
    }

    void EnterCombat(Unit* /*who*/) override
    {
        DoCast(me, SPELL_BATTLE_ROAR);
        _events.ScheduleEvent(EVENT_UNDYING_FRENZY, 3000);
    }

    void UpdateAI(uint32 diff) override
    {
        if (!UpdateVictim())
            return;

        _events.Update(diff);

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_UNDYING_FRENZY:
                    DoCastVictim(SPELL_UNDYING_FRENZY);
                    _events.ScheduleEvent(EVENT_UNDYING_FRENZY, urand(10000, 12000));
                    break;
                default:
                    break;
            }
        }

        DoMeleeAttackIfReady();
    }

private:
    EventMap _events;
};

Position const NoEscapeStartPos = { 981.782f, 670.953f, 74.898f, 3.1887f };

// 6230 - No Escape
// Entering Fenris Keep with Agatha on No Escape starts the meeting: the player is moved to the back of the frontyard and Agatha
// leads on. The Fenris Keep Stalker's Force Cast Fenris Camera is done by Agatha, for each player. The trigger belongs to phase 266
// (AreaTrigger.db2), which the zone's phase definition gives once Rise, Forsaken is rewarded.
class at_silverpine_no_escape : public AreaTriggerScript
{
public:
    at_silverpine_no_escape() : AreaTriggerScript("at_silverpine_no_escape") { }

    bool OnTrigger(Player* player, AreaTriggerEntry const* /*trigger*/, bool enter) override
    {
        if (!enter || !player->IsAlive() || player->GetVehicle() || player->GetQuestStatus(QUEST_NO_ESCAPE) != QUEST_STATUS_INCOMPLETE)
            return true;

        Creature* agatha = FindAgathaOf(player, 10.0f);
        if (!agatha || !agatha->IsAIEnabled || agatha->AI()->GetData(DATA_AGATHA_SCENE_STARTED))
            return true;

        player->NearTeleportTo(NoEscapeStartPos.GetPositionX(), NoEscapeStartPos.GetPositionY(), NoEscapeStartPos.GetPositionZ(),
            NoEscapeStartPos.GetOrientation(), true);
        agatha->AI()->DoAction(ACTION_AGATHA_NO_ESCAPE_START);
        return true;
    }
};

Position const CameraFrontyardPos = { 980.7f, 689.14f, 76.9f };
// The camera's facing in the frontyard. The scene's seat (CameraModeID 41) looks at a fixed angle from the vehicle's facing, so this
// sets the view. Arriving from No Escape's start the camera faced along its path, 1.6302 (NoEscapeStartPos -> CameraFrontyardPos,
// varying if the player had moved); playtested a little too far left, so 5 degrees less (lower = view turns right).
float const CameraFrontyardOrientation = 1.5430f;

enum FenrisKeepCamera
{
    NPC_CROWLEY_FENRIS                          = 44989,
    NPC_BLOODFANG_FENRIS                        = 44990,
    NPC_PHIN_ODELIC                             = 44993,
    NPC_BARTOLO_GINSETTI                        = 44994,
    NPC_LOREMASTER_DIBBS                        = 44995,
    NPC_MAGISTRATE_HENRY_MALEB                  = 44996,
    NPC_CARETAKER_SMITHERS                      = 44997,
    NPC_SOPHIA_ZWOSKI                           = 45002,

    SPELL_SUMMON_BLOODFANG_FENRIS               = 84054,
    SPELL_SUMMON_CROWLEY_FENRIS                 = 84055,
    SPELL_SUMMON_PHIN_ODELIC                    = 84056,
    SPELL_SUMMON_BARTOLO_GINSETTI               = 84057,
    SPELL_SUMMON_LOREMASTER_DIBBS               = 84058,
    SPELL_SUMMON_MAGISTRATE_HENRY               = 84059,
    SPELL_SUMMON_CARETAKER_SMITHERS             = 84060,
    SPELL_SUMMON_SOPHIA                         = 84061,
    SPELL_BLOOD_ODELIC                          = 84094,
    SPELL_BLOOD_BARTOLO                         = 84095,
    SPELL_BLOOD_DIBBS                           = 84096,
    SPELL_BLOOD_HENRY                           = 84097,
    SPELL_BLOOD_SMITHERS                        = 84098,
    SPELL_BLOOD_ZWOSKI                          = 84099,

    SOUND_HOWLING                               = 17671,

    // The scene steps follow each other from 1 up to EVENT_SCENE_FENRIS_FINISH
    EVENT_SCENE_FENRIS_START                    = 1,
    EVENT_SCENE_FENRIS_CHANGE_SEAT              = 2,
    EVENT_SCENE_FENRIS_MORPH                    = 14,
    EVENT_SCENE_FENRIS_AGATHA_TALK              = 16,
    EVENT_SCENE_FENRIS_FINISH                   = 18,

    TALK_CROWLEY_NO_ESCAPE_0                    = 0,
    TALK_CROWLEY_NO_ESCAPE_1                    = 1,
    TALK_CROWLEY_NO_ESCAPE_2                    = 2,
    TALK_CROWLEY_NO_ESCAPE_3                    = 3,
    TALK_CROWLEY_NO_ESCAPE_4                    = 4,
    TALK_CROWLEY_NO_ESCAPE_5                    = 5,
    TALK_HENRY_NO_ESCAPE_0                      = 0,
    TALK_HENRY_NO_ESCAPE_1                      = 1,

    POINT_CAMERA_FRONTYARD                      = 1,

    SEAT_FENRIS_CAMERA                          = 0,
    SEAT_FENRIS_CAMERA_FORCE                    = 1,

    FENRIS_ACTOR_COUNT                          = 8
};

uint32 const FenrisActorSummonSpells[FENRIS_ACTOR_COUNT] =
{
    SPELL_SUMMON_CROWLEY_FENRIS, SPELL_SUMMON_BLOODFANG_FENRIS, SPELL_SUMMON_PHIN_ODELIC, SPELL_SUMMON_BARTOLO_GINSETTI,
    SPELL_SUMMON_LOREMASTER_DIBBS, SPELL_SUMMON_MAGISTRATE_HENRY, SPELL_SUMMON_CARETAKER_SMITHERS, SPELL_SUMMON_SOPHIA
};

uint32 const FenrisActorEntries[FENRIS_ACTOR_COUNT] =
{
    NPC_CROWLEY_FENRIS, NPC_BLOODFANG_FENRIS, NPC_PHIN_ODELIC, NPC_BARTOLO_GINSETTI,
    NPC_LOREMASTER_DIBBS, NPC_MAGISTRATE_HENRY_MALEB, NPC_CARETAKER_SMITHERS, NPC_SOPHIA_ZWOSKI
};

// Blood of the Worgen of the six humans, in the order above (none for Crowley and Bloodfang)
uint32 const FenrisActorBloodSpells[FENRIS_ACTOR_COUNT] =
{
    0, 0, SPELL_BLOOD_ODELIC, SPELL_BLOOD_BARTOLO, SPELL_BLOOD_DIBBS, SPELL_BLOOD_HENRY, SPELL_BLOOD_SMITHERS, SPELL_BLOOD_ZWOSKI
};

enum FenrisActorIndex
{
    ACTOR_CROWLEY                               = 0,
    ACTOR_HENRY                                 = 5,
    ACTOR_SOPHIA                                = 7
};

// 45003 - Fenris Keep Camera
// Summoned with the player in it (Summon Fenris Camera). Summons the human leaders, Crowley and Bloodfang (Summon Fenris Actors, done
// directly), moves to the frontyard and plays the meeting: Crowley offers the humans his blood, they choose to become worgen, and
// Agatha flies the player out, which completes No Escape. All of the actors are the player's personal summons.
struct npc_silverpine_fenris_keep_camera : public VehicleAI
{
    npc_silverpine_fenris_keep_camera(Creature* creature) : VehicleAI(creature), _sceneStarted(false), _agathaTookOver(false) { }

    void IsSummonedBy(Unit* summoner) override
    {
        _playerGUID = summoner->GetGUID();
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);
        me->SetReactState(REACT_PASSIVE);
    }

    void PassengerBoarded(Unit* passenger, int8 seatId, bool apply) override
    {
        if (!apply || _sceneStarted || seatId != SEAT_FENRIS_CAMERA || passenger->GetGUID() != _playerGUID)
            return;

        _sceneStarted = true;
        _events.ScheduleEvent(EVENT_SCENE_FENRIS_START, 10);
    }

    void MovementInform(uint32 type, uint32 pointId) override
    {
        if (type == POINT_MOTION_TYPE && pointId == POINT_CAMERA_FRONTYARD)
            _events.ScheduleEvent(EVENT_SCENE_FENRIS_CHANGE_SEAT, 500);
    }

    void UpdateAI(uint32 diff) override
    {
        VehicleAI::UpdateAI(diff);

        if (!_sceneStarted)
            return;

        Player* player = ObjectAccessor::GetPlayer(*me, _playerGUID);
        if (!player || (!_agathaTookOver && player->GetVehicleBase() != me))
        {
            // The player left before the end: Agatha waits for the next try
            if (player)
                if (Creature* agatha = FindAgathaOf(player, 100.0f))
                    if (agatha->IsAIEnabled)
                        agatha->AI()->DoAction(ACTION_AGATHA_RESET);
            EndScene();
            return;
        }

        _events.Update(diff);

        while (uint32 eventId = _events.ExecuteEvent())
        {
            if (eventId == EVENT_SCENE_FENRIS_START)
            {
                // The eight spells of Summon Fenris Actors, cast directly; only the player's own actors are kept
                for (uint8 i = 0; i < FENRIS_ACTOR_COUNT; ++i)
                {
                    player->CastSpell(player, FenrisActorSummonSpells[i], true);
                    Creature* actor = FindOwnSummon(player, FenrisActorEntries[i], 50.0f);
                    _actorGUIDs[i] = actor ? actor->GetGUID() : ObjectGuid::Empty;
                }

                me->GetMotionMaster()->MovePoint(POINT_CAMERA_FRONTYARD, CameraFrontyardPos, false);
                continue;
            }

            Creature* actors[FENRIS_ACTOR_COUNT];
            bool actorMissing = false;
            for (uint8 i = 0; i < FENRIS_ACTOR_COUNT; ++i)
            {
                actors[i] = ObjectAccessor::GetCreature(*me, _actorGUIDs[i]);
                if (!actors[i] || !actors[i]->IsAIEnabled)
                    actorMissing = true;
            }

            Creature* agatha = FindAgathaOf(player, 100.0f);
            if (actorMissing || !agatha || !agatha->IsAIEnabled)
            {
                // An actor is missing: let the player out, which ends the scene
                _events.Reset();
                if (!_agathaTookOver)
                    player->ExitVehicle();
                return;
            }

            Creature* crowley = actors[ACTOR_CROWLEY];
            Creature* henry = actors[ACTOR_HENRY];

            uint32 next = 0;

            switch (eventId)
            {
                case EVENT_SCENE_FENRIS_CHANGE_SEAT:
                    // Turned before the scene's seat takes the view, so the turn is not seen
                    me->SetFacingTo(CameraFrontyardOrientation);
                    player->ChangeSeat(SEAT_FENRIS_CAMERA_FORCE, false);
                    next = 2000;
                    break;
                case 3:
                    next = 2500;
                    break;
                case 4:
                    crowley->AI()->Talk(TALK_CROWLEY_NO_ESCAPE_0, player->GetGUID());
                    next = 4700;
                    break;
                case 5:
                    crowley->AI()->Talk(TALK_CROWLEY_NO_ESCAPE_1, player->GetGUID());
                    next = 4700;
                    break;
                case 6:
                    crowley->AI()->Talk(TALK_CROWLEY_NO_ESCAPE_2, player->GetGUID());
                    next = 4700;
                    break;
                case 7:
                    crowley->AI()->Talk(TALK_CROWLEY_NO_ESCAPE_3, player->GetGUID());
                    next = 4700;
                    break;
                case 8:
                    crowley->AI()->Talk(TALK_CROWLEY_NO_ESCAPE_4, player->GetGUID());
                    next = 6100;
                    break;
                case 9:
                    crowley->AI()->Talk(TALK_CROWLEY_NO_ESCAPE_5, player->GetGUID());
                    next = 9500;
                    break;
                case 10:
                    next = 1300;
                    break;
                case 11:
                    henry->AI()->Talk(TALK_HENRY_NO_ESCAPE_0, player->GetGUID());
                    next = 10800;
                    break;
                case 12:
                    henry->AI()->Talk(TALK_HENRY_NO_ESCAPE_1, player->GetGUID());
                    next = 2000;
                    break;
                case 13:
                    // The humans drink Crowley's blood
                    next = 2500;
                    break;
                case EVENT_SCENE_FENRIS_MORPH:
                    for (uint8 i = 0; i < FENRIS_ACTOR_COUNT; ++i)
                        if (FenrisActorBloodSpells[i])
                            actors[i]->CastSpell(actors[i], FenrisActorBloodSpells[i], false);
                    actors[ACTOR_SOPHIA]->PlayDirectSound(SOUND_HOWLING, player);
                    next = 1000;
                    break;
                case 15:
                    for (uint8 i = 0; i < FENRIS_ACTOR_COUNT; ++i)
                        if (FenrisActorBloodSpells[i])
                            actors[i]->SetUInt32Value(UNIT_FIELD_EMOTE_STATE, EMOTE_STATE_READY_UNARMED);
                    next = 2000;
                    break;
                case EVENT_SCENE_FENRIS_AGATHA_TALK:
                    agatha->AI()->DoAction(ACTION_AGATHA_RUN_TALK);
                    next = 2500;
                    break;
                case 17:
                    // Agatha takes the player away a second later
                    _agathaTookOver = true;
                    agatha->AI()->DoAction(ACTION_AGATHA_FLEE);
                    me->SetFacingTo(0.08278348f);
                    next = 4000;
                    break;
                case EVENT_SCENE_FENRIS_FINISH:
                    EndScene();
                    return;
                default:
                    break;
            }

            if (next > 0)
                _events.ScheduleEvent(eventId + 1, next);
        }
    }

private:
    // Despawn All Summons, done directly
    void EndScene()
    {
        _events.Reset();
        _sceneStarted = false;
        for (uint8 i = 0; i < FENRIS_ACTOR_COUNT; ++i)
            if (Creature* actor = ObjectAccessor::GetCreature(*me, _actorGUIDs[i]))
                actor->DespawnOrUnsummon();
        me->DespawnOrUnsummon();
    }

    EventMap _events;
    ObjectGuid _playerGUID;
    ObjectGuid _actorGUIDs[FENRIS_ACTOR_COUNT];
    bool _sceneStarted;
    bool _agathaTookOver;
};

// 44989 - Lord Darius Crowley, 44990 - Packleader Ivar Bloodfang, 44993 - Phin Odelic, 44994 - Bartolo Ginsetti,
// 44995 - Loremaster Dibbs, 44996 - Magistrate Henry Maleb, 44997 - Caretaker Smithers, 45002 - Sophia Zwoski
// The actors of the Fenris Keep meeting, played by the camera
struct npc_silverpine_fenris_keep_actor : public ScriptedAI
{
    npc_silverpine_fenris_keep_actor(Creature* creature) : ScriptedAI(creature) { }

    void IsSummonedBy(Unit* /*summoner*/) override
    {
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);
        me->SetReactState(REACT_PASSIVE);

        // The humans face the keep's hall, where Crowley and Bloodfang stand
        if (me->GetEntry() != NPC_CROWLEY_FENRIS && me->GetEntry() != NPC_BLOODFANG_FENRIS)
            if (Creature* fenrisStalker = me->FindNearestCreature(NPC_FENRIS_KEEP_STALKER, 50.0f))
                me->SetFacingToObject(fenrisStalker);
    }

    void EnterEvadeMode() override { }

    void UpdateAI(uint32 /*diff*/) override { }
};

/*######
## Lordaeron (27098); Lady Sylvanas Windrunner 44365 (High Command and the Sepulcher)
######*/

enum Lordaeron
{
    QUEST_LORDAERON                             = 27098,

    NPC_SYLVANAS_LORDAERON                      = 45051,
    NPC_FORSAKEN_WARHORSE_LORDAERON             = 45057,

    SPELL_SUMMON_SYLVANAS_AND_HORSE             = 84128,
    SPELL_RIDE_VEHICLE_HARDCODED_LORDAERON      = 46598,

    EVENT_LORDAERON_WAIT_FOR_RIDER              = 1,
    EVENT_LORDAERON_TALK                        = 3,
    EVENT_LORDAERON_TALK_DONE                   = 4,
    EVENT_LORDAERON_FINISH                      = 5,
    EVENT_LORDAERON_BOARD                       = 6
};

// Where Summon Sylvanas + Horse brings them (spell_target_position): beside Sylvanas at Forsaken High Command
Position const LordaeronStartPos = { 1381.35f, 1040.73f, 54.4004f };

// The ride to the Sepulcher, ridden as one smooth spline through these points with no pathfinding, so the navmesh has no say in it.
// Nothing of the ride was sniffed. From the road below Forsaken High Command to the turn for the Sepulcher the points follow the
// road and its bridge over the ravine as a sniffed road patrol walks it (TDB 4.4.2 path 3578480); the way out of High Command and
// the way up the hill are the nodes of the flight path between them (TaxiPath 2436), which runs along the Sepulcher guards. The
// points are every 8 yards with the terrain height under them (ClientData maps), except on the bridge deck, which is not terrain:
// there they rise evenly from one end of the bridge to the other, as the patrol's heights do (the deck is at z 55-57, the ravine
// floor 30 yards below).
// Before: steps every 30 yards along the straight flight line, each a pathed MovePoint to the ground height under it. The steps
// were off the road, so the horse wandered from one side to the other and every step was a new up and down path; at the bridge
// the flight line runs 10 yards north of the deck, so its step there was on the ravine floor and the horse went down and back up.
G3D::Vector3 const LordaeronRoute[] =
{
    { 1364.59f, 1018.76f,  52.59f }, { 1358.24f, 1017.73f,  52.24f }, { 1351.89f, 1016.70f,  52.60f }, { 1345.55f, 1015.67f,  53.85f },
    { 1339.20f, 1014.64f,  54.61f }, { 1332.72f, 1015.43f,  54.60f }, { 1326.23f, 1016.23f,  54.60f }, { 1322.52f, 1022.49f,  54.60f },
    { 1318.81f, 1028.74f,  54.60f }, { 1315.10f, 1035.00f,  54.60f }, { 1311.38f, 1041.26f,  54.60f }, { 1307.67f, 1047.52f,  54.60f },
    { 1303.96f, 1053.78f,  54.47f }, { 1300.25f, 1060.03f,  54.26f }, { 1296.54f, 1066.29f,  54.07f }, { 1291.53f, 1072.23f,  53.66f },
    { 1286.52f, 1078.18f,  53.29f }, { 1281.51f, 1084.12f,  52.94f }, { 1276.50f, 1090.07f,  52.39f }, { 1271.49f, 1096.01f,  51.89f },
    { 1265.76f, 1100.97f,  51.44f }, { 1260.03f, 1105.93f,  51.42f }, { 1254.29f, 1110.89f,  51.42f }, { 1248.56f, 1115.85f,  51.08f },
    { 1242.83f, 1120.81f,  50.48f }, { 1237.31f, 1124.86f,  50.48f }, { 1231.78f, 1128.90f,  50.48f }, { 1226.26f, 1132.95f,  50.48f },
    { 1220.73f, 1136.99f,  50.48f }, { 1215.21f, 1141.04f,  50.48f }, { 1209.18f, 1145.35f,  49.81f }, { 1203.15f, 1149.67f,  49.56f },
    { 1197.12f, 1153.98f,  49.40f }, { 1191.10f, 1158.29f,  49.21f }, { 1185.07f, 1162.61f,  49.05f }, { 1179.04f, 1166.92f,  48.89f },
    { 1173.04f, 1170.61f,  48.69f }, { 1167.05f, 1174.29f,  48.56f }, { 1161.05f, 1177.98f,  48.40f }, { 1155.05f, 1181.67f,  48.37f },
    { 1149.06f, 1185.35f,  48.19f }, { 1143.06f, 1189.04f,  47.94f }, { 1136.65f, 1193.29f,  47.68f }, { 1130.25f, 1197.53f,  47.38f },
    { 1123.84f, 1201.78f,  47.12f }, { 1117.43f, 1206.03f,  46.82f }, { 1111.03f, 1210.27f,  46.55f }, { 1104.62f, 1214.52f,  46.39f },
    { 1099.55f, 1219.35f,  46.36f }, { 1094.48f, 1224.18f,  46.33f }, { 1089.40f, 1229.02f,  46.31f }, { 1084.33f, 1233.85f,  46.28f },
    { 1079.26f, 1238.68f,  46.25f }, { 1074.01f, 1244.08f,  46.21f }, { 1068.75f, 1249.49f,  46.18f }, { 1063.49f, 1254.89f,  46.14f },
    { 1058.24f, 1260.29f,  46.11f }, { 1052.83f, 1264.87f,  46.08f }, { 1047.42f, 1269.45f,  46.05f }, { 1042.02f, 1274.03f,  46.03f },
    { 1036.61f, 1278.61f,  46.01f }, { 1031.20f, 1283.19f,  45.99f }, { 1025.71f, 1286.72f,  45.97f }, { 1020.21f, 1290.24f,  45.95f },
    { 1014.72f, 1293.77f,  45.93f }, { 1009.22f, 1297.29f,  45.90f }, { 1003.73f, 1300.82f,  45.88f }, {  997.72f, 1304.61f,  45.85f },
    {  991.70f, 1308.40f,  45.80f }, {  985.68f, 1312.19f,  45.74f }, {  979.67f, 1315.98f,  45.70f }, {  973.65f, 1319.77f,  45.75f },
    {  967.91f, 1323.30f,  45.87f }, {  962.16f, 1326.84f,  46.03f }, {  956.42f, 1330.37f,  46.19f }, {  950.67f, 1333.91f,  46.28f },
    {  944.92f, 1337.44f,  46.46f }, {  938.89f, 1340.10f,  46.78f }, {  932.85f, 1342.76f,  47.18f }, {  926.81f, 1345.41f,  47.40f },
    {  920.77f, 1348.07f,  47.86f }, {  914.74f, 1350.73f,  48.23f }, {  907.12f, 1352.91f,  48.62f }, {  899.50f, 1355.10f,  49.22f },
    {  891.88f, 1357.29f,  50.26f }, {  884.26f, 1359.47f,  51.58f }, {  876.91f, 1359.80f,  52.74f }, {  869.56f, 1360.14f,  53.98f },
    {  862.21f, 1360.47f,  55.06f }, {  854.71f, 1360.46f,  55.35f }, {  847.21f, 1360.45f,  55.65f }, {  839.72f, 1360.45f,  55.94f },
    {  832.22f, 1360.44f,  56.24f }, {  824.72f, 1360.43f,  56.53f }, {  817.23f, 1360.42f,  56.83f }, {  810.12f, 1360.65f,  58.31f },
    {  803.02f, 1360.88f,  59.63f }, {  795.91f, 1361.10f,  60.80f }, {  788.81f, 1361.33f,  62.12f }, {  781.71f, 1361.56f,  63.36f },
    {  775.39f, 1361.95f,  64.52f }, {  769.06f, 1362.34f,  65.79f }, {  762.74f, 1362.73f,  67.08f }, {  756.42f, 1363.12f,  68.19f },
    {  748.91f, 1361.28f,  69.35f }, {  741.40f, 1359.44f,  70.44f }, {  733.88f, 1357.60f,  71.51f }, {  726.37f, 1355.76f,  72.64f },
    {  718.73f, 1356.16f,  73.85f }, {  711.09f, 1356.57f,  74.87f }, {  703.44f, 1356.97f,  75.21f }, {  695.80f, 1357.37f,  74.80f },
    {  688.16f, 1357.78f,  75.63f }, {  680.51f, 1358.18f,  77.70f }, {  672.87f, 1358.58f,  78.89f }, {  665.23f, 1358.98f,  79.66f },
    {  657.58f, 1359.39f,  81.65f }, {  649.94f, 1359.79f,  83.48f }, {  643.06f, 1363.80f,  85.29f }, {  636.18f, 1367.80f,  86.16f },
    {  629.30f, 1371.81f,  86.84f }, {  622.41f, 1375.82f,  87.99f }, {  615.53f, 1379.83f,  89.03f }, {  608.65f, 1383.84f,  89.85f },
    {  601.77f, 1387.84f,  90.48f }, {  594.89f, 1391.85f,  91.25f }, {  590.60f, 1398.30f,  92.44f }, {  586.31f, 1404.75f,  93.76f },
    {  582.03f, 1411.21f,  95.17f }, {  577.74f, 1417.66f,  96.56f }, {  573.45f, 1424.11f,  97.89f }, {  569.16f, 1430.56f,  99.20f },
    {  564.88f, 1437.02f, 100.68f }, {  560.59f, 1443.47f, 102.31f }, {  556.30f, 1449.92f, 104.15f }, {  551.43f, 1455.71f, 106.04f },
    {  546.57f, 1461.51f, 108.17f }, {  541.70f, 1467.30f, 110.51f }, {  536.84f, 1473.10f, 113.00f }, {  531.98f, 1478.89f, 115.57f },
    {  527.11f, 1484.68f, 118.15f }, {  522.25f, 1490.48f, 120.63f }, {  517.38f, 1496.27f, 122.94f }, {  512.68f, 1501.41f, 124.76f },
    {  507.97f, 1506.55f, 126.26f }, {  503.27f, 1511.69f, 127.43f }, {  498.56f, 1516.83f, 128.69f }, {  493.86f, 1521.97f, 130.50f },
    {  496.09f, 1529.18f, 129.73f }, {  498.32f, 1536.38f, 129.37f }, {  500.54f, 1543.59f, 129.37f },
    // the end, 7 yards short of the Sylvanas who stands at the Sepulcher (the flight path's last node, 505 1558, is past her)
    {  501.50f, 1547.00f, 129.35f }
};
size_t const LordaeronRouteSize = sizeof(LordaeronRoute) / sizeof(LordaeronRoute[0]);

// How long each of Sylvanas' 22 lines lasts before the next one
uint32 const LordaeronTextDelays[] =
{
    6000, 6000, 9000, 5000, 7000, 8000, 10000, 11000, 11000, 7000, 6000, 11000, 6000, 12000, 14000, 10000, 12000, 6000, 8000, 14000, 5000, 6000
};
uint32 const LordaeronTextCount = sizeof(LordaeronTextDelays) / sizeof(LordaeronTextDelays[0]);

// Sylvanas rides this far to the left of the horse, on a route of her own beside its route (the bridge deck is 10 yards wide)
float const LordaeronSideOffset         = 2.5f;
// About 1150 yards at 6.3 yards a second: the horse arrives a little before Sylvanas has told the whole story (193 seconds)
float const WarhorseLordaeronSpeedRate  = 0.9f;

enum ToForsakenForwardCommand
{
    QUEST_TO_FORSAKEN_FORWARD_COMMAND           = 27290,

    SPELL_FLIGHT_OF_THE_VALKYR_FORWARD_COMMAND  = 84695,

    GOSSIP_MENU_SYLVANAS                        = 11823,
    GOSSIP_OPTION_FORWARD_COMMAND               = 1
};

// Where Flight of the Val'kyr (84695) summons Arthura (spell_target_position): beside Sylvanas at the Sepulcher
Position const ForwardCommandSepulcherPos = { 505.193f, 1574.03f, 132.098f };

// 44365 - Lady Sylvanas Windrunner (Forsaken High Command and the Sepulcher)
// The Warchief Cometh is played by Grand Executor Mortuus' script, which only makes her talk and turn. This AI derives from SmartAI
// and passes every hook on to her SmartAI rows first (the template keeps AIName SmartAI, which SmartScript::IsSmart checks).
// At Forsaken High Command she takes the player to the Sepulcher on accepting Lordaeron, and again when spoken to while the ride
// is unfinished (the player left the horse, died or logged out). At the Sepulcher her option (menu 11823, shown while To Forsaken
// Forward Command is in the log) calls Arthura, Flight of the Val'kyr. Rise, Forsaken's Agatha comes from Bond of the Val'kyr's
// spell_area rows, not from her.
struct npc_silverpine_sylvanas_windrunner_high_command : public SmartAI
{
    npc_silverpine_sylvanas_windrunner_high_command(Creature* creature) : SmartAI(creature) { }

    void sQuestAccept(Player* player, Quest const* quest) override
    {
        SmartAI::sQuestAccept(player, quest);

        if (quest->GetQuestId() == QUEST_LORDAERON)
            StartLordaeron(player);
    }

    // Also fires when the player opens her quest window (QuestHandler calls sGossipHello there too)
    void sGossipHello(Player* player) override
    {
        SmartAI::sGossipHello(player);

        if (player->GetQuestStatus(QUEST_LORDAERON) == QUEST_STATUS_INCOMPLETE)
            StartLordaeron(player);
    }

    // To Forsaken Forward Command: "Arthura will escort you to Forward Command. Tell me when you are ready and I will send you on
    // your way." The quest has no objectives, so it is complete as soon as it is accepted.
    void sGossipSelect(Player* player, uint32 menuId, uint32 gossipListId) override
    {
        SmartAI::sGossipSelect(player, menuId, gossipListId);

        if (menuId != GOSSIP_MENU_SYLVANAS || gossipListId != GOSSIP_OPTION_FORWARD_COMMAND)
            return;

        player->PlayerTalkClass->SendCloseGossip();

        QuestStatus status = player->GetQuestStatus(QUEST_TO_FORSAKEN_FORWARD_COMMAND);
        if ((status == QUEST_STATUS_COMPLETE || status == QUEST_STATUS_INCOMPLETE) && player->IsAlive() && !player->GetVehicle()
            && !player->isInFlight() && me->GetExactDist2d(ForwardCommandSepulcherPos.GetPositionX(), ForwardCommandSepulcherPos.GetPositionY()) < 40.0f)
            player->CastSpell(player, SPELL_FLIGHT_OF_THE_VALKYR_FORWARD_COMMAND, true);
    }

private:
    void StartLordaeron(Player* player)
    {
        // Only the Sylvanas at Forsaken High Command leads the ride; the one at the Sepulcher is where it ends
        if (me->GetExactDist2d(LordaeronStartPos.GetPositionX(), LordaeronStartPos.GetPositionY()) > 30.0f)
            return;

        if (!player->IsAlive() || player->GetVehicle() || FindOwnSummon(player, NPC_SYLVANAS_LORDAERON, 100.0f))
            return;

        player->CastSpell(player, SPELL_SUMMON_SYLVANAS_AND_HORSE, true);
    }
};

// 45051 - Lady Sylvanas Windrunner (Lordaeron)
// Summoned with the warhorse by Summon Sylvanas + Horse on accepting Lordaeron: once the player sits on the horse, it carries them to
// the Sepulcher with Sylvanas riding at its side, telling the story of the Forsaken, and when they have arrived and she has finished,
// the player is credited and set down. The horse leads, as the player's camera is on it.
struct npc_silverpine_sylvanas_windrunner_lordaeron : public ScriptedAI
{
    npc_silverpine_sylvanas_windrunner_lordaeron(Creature* creature) : ScriptedAI(creature), _textId(0), _boardTries(0), _restarts(0),
        _restartTimer(0), _restartPoint(0), _started(false), _arrived(false), _talkDone(false), _finished(false) { }

    void IsSummonedBy(Unit* summoner) override
    {
        if (Player* player = summoner->ToPlayer())
            _playerGUID = player->GetGUID();

        me->SetReactState(REACT_PASSIVE);
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);
        me->SetWalk(false);

        _events.ScheduleEvent(EVENT_LORDAERON_WAIT_FOR_RIDER, 1000);
    }

    void EnterEvadeMode() override { }

    void UpdateAI(uint32 diff) override
    {
        if (_finished)
            return;

        Player* player = ObjectAccessor::GetPlayer(*me, _playerGUID);
        Creature* horse = ObjectAccessor::GetCreature(*me, _horseGUID);
        if (!player || !player->IsInWorld() || !player->IsAlive() || (_started && (!horse || player->GetVehicleBase() != horse)))
        {
            EndRide(player, horse, false);
            return;
        }

        _events.Update(diff);

        if (_started && !_arrived)
        {
            UpdateRoute(horse, diff);
            if (_finished)
                return;
        }

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_LORDAERON_WAIT_FOR_RIDER:
                    horse = FindOwnSummon(player, NPC_FORSAKEN_WARHORSE_LORDAERON, 100.0f);
                    if (horse && player->GetVehicleBase() == horse)
                        StartRide(horse);
                    else if (++_boardTries < 10)
                        _events.ScheduleEvent(EVENT_LORDAERON_WAIT_FOR_RIDER, 500);
                    else
                    {
                        EndRide(player, horse, false);
                        return;
                    }
                    break;
                case EVENT_LORDAERON_TALK:
                    Talk(_textId, player->GetGUID());
                    if (_textId + 1 < LordaeronTextCount)
                        _events.ScheduleEvent(EVENT_LORDAERON_TALK, LordaeronTextDelays[_textId]);
                    else
                        _events.ScheduleEvent(EVENT_LORDAERON_TALK_DONE, LordaeronTextDelays[_textId]);
                    ++_textId;
                    break;
                case EVENT_LORDAERON_TALK_DONE:
                    _talkDone = true;
                    TryFinish();
                    break;
                case EVENT_LORDAERON_FINISH:
                    EndRide(player, horse, true);
                    return;
                default:
                    break;
            }
        }
    }

private:
    // Sylvanas' own route beside the horse's: each point LordaeronSideOffset to the left of the horse's one, at the ground height
    // there, which is taken only when it is close to the horse's height (never the ravine floor under the bridge or its roof)
    void BuildSideRoute()
    {
        _sideRoute.clear();
        _sideRoute.reserve(LordaeronRouteSize);
        for (size_t i = 0; i < LordaeronRouteSize; ++i)
        {
            G3D::Vector3 const& prev = LordaeronRoute[i > 0 ? i - 1 : i];
            G3D::Vector3 const& next = LordaeronRoute[i + 1 < LordaeronRouteSize ? i + 1 : i];
            float const dx = next.x - prev.x;
            float const dy = next.y - prev.y;
            float const length = std::sqrt(dx * dx + dy * dy);

            G3D::Vector3 point = LordaeronRoute[i];
            if (length > 0.1f)
            {
                point.x -= dy / length * LordaeronSideOffset;
                point.y += dx / length * LordaeronSideOffset;
            }

            float const ground = me->GetMap()->GetHeight(me->GetPhases(), point.x, point.y, point.z + 2.0f, true, 6.0f);
            if (ground > INVALID_HEIGHT && std::fabs(ground - point.z) < 2.0f)
                point.z = ground;

            _sideRoute.push_back(point);
        }
    }

    // Sends the unit from where it is along the route from the given point on, as one smooth spline with no pathfinding. The path is
    // sent uncompressed: a compressed one gives the client each middle point as a packed offset from the middle of the path (at most
    // 256 yards across, 128 up or down), and this route is 870 yards long, so the rider would see the horse on a scrambled path.
    static bool RideOn(Unit* unit, G3D::Vector3 const* route, size_t from)
    {
        std::vector<G3D::Vector3> path;
        path.reserve(LordaeronRouteSize - from + 1);
        path.emplace_back(unit->GetPositionX(), unit->GetPositionY(), unit->GetPositionZ());     // the spline puts the current position here
        for (size_t i = from; i < LordaeronRouteSize; ++i)
            if ((route[i] - path.back()).length() >= 1.0f)      // a spline with a segment under 0.1 yards is refused
                path.push_back(route[i]);

        if (path.size() < 2)
            return false;

        Movement::MoveSplineInit init(*unit);
        init.MovebyPath(path);
        init.SetSmooth();
        init.SetUncompressed();
        init.SetWalk(false);
        return init.Launch() > 0;
    }

    // The point after the one of the route nearest to the unit
    static size_t NextRoutePoint(Unit const* unit, G3D::Vector3 const* route)
    {
        size_t nearest = 0;
        float nearestDist = std::numeric_limits<float>::max();
        for (size_t i = 0; i < LordaeronRouteSize; ++i)
        {
            float const dist = unit->GetExactDist2d(route[i].x, route[i].y);
            if (dist < nearestDist)
            {
                nearest = i;
                nearestDist = dist;
            }
        }
        return std::min(nearest + 1, LordaeronRouteSize - 1);
    }

    static float RouteLength(Unit const* unit, G3D::Vector3 const* route)
    {
        G3D::Vector3 last(unit->GetPositionX(), unit->GetPositionY(), unit->GetPositionZ());
        float length = 0.0f;
        for (size_t i = 0; i < LordaeronRouteSize; ++i)
        {
            length += (route[i] - last).length();
            last = route[i];
        }
        return length;
    }

    void StartRide(Creature* horse)
    {
        _started = true;
        _horseGUID = horse->GetGUID();

        // The ride is a story: nothing on the way picks a fight with the rider
        if (Player* player = ObjectAccessor::GetPlayer(*me, _playerGUID))
            player->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_NPC);

        BuildSideRoute();

        horse->SetWalk(false);
        horse->SetSpeed(MOVE_RUN, WarhorseLordaeronSpeedRate);
        horse->GetMotionMaster()->Clear();
        RideOn(horse, LordaeronRoute, 0);

        // She keeps level with the horse: her route is longer or shorter than its route by the turns, so her speed is scaled to match
        float const horseLength = RouteLength(horse, LordaeronRoute);
        float const sideLength = RouteLength(me, _sideRoute.data());
        me->SetSpeed(MOVE_RUN, WarhorseLordaeronSpeedRate * (horseLength > 1.0f ? sideLength / horseLength : 1.0f));
        me->GetMotionMaster()->Clear();
        RideOn(me, _sideRoute.data(), 0);

        _restartTimer = 1000;
        _events.ScheduleEvent(EVENT_LORDAERON_TALK, 3000);
    }

    // Checked once a second. A spline that stopped short of the end (anything that stops a creature) is started again from the next
    // point on; when the horse's spline is over at the end of the route, they have arrived. If it was started again ten times without
    // getting any further, the ride ends without the credit, as when the player gets off: Sylvanas at High Command starts it again.
    void UpdateRoute(Creature* horse, uint32 diff)
    {
        if (_restartTimer > diff)
        {
            _restartTimer -= diff;
            return;
        }
        _restartTimer = 1000;

        if (horse->movespline->Finalized())
        {
            G3D::Vector3 const& end = LordaeronRoute[LordaeronRouteSize - 1];
            if (horse->GetExactDist2d(end.x, end.y) < 3.0f)
            {
                _arrived = true;
                TryFinish();
                return;
            }

            size_t const next = NextRoutePoint(horse, LordaeronRoute);
            if (next > _restartPoint)
            {
                _restartPoint = next;
                _restarts = 0;
            }

            if (++_restarts > 10 || !RideOn(horse, LordaeronRoute, next))
            {
                EndRide(ObjectAccessor::GetPlayer(*me, _playerGUID), horse, false);
                return;
            }
        }

        G3D::Vector3 const& sideEnd = _sideRoute.back();
        if (me->movespline->Finalized() && me->GetExactDist2d(sideEnd.x, sideEnd.y) >= 3.0f)
            RideOn(me, _sideRoute.data(), NextRoutePoint(me, _sideRoute.data()));
    }

    void TryFinish()
    {
        if (_arrived && _talkDone && !_events.HasEvent(EVENT_LORDAERON_FINISH))
            _events.ScheduleEvent(EVENT_LORDAERON_FINISH, 1000);
    }

    // Lordaeron Complete, done directly: the credit, then the player is set down and the ride leaves
    void EndRide(Player* player, Creature* horse, bool completed)
    {
        _finished = true;
        _events.Reset();

        if (player)
        {
            player->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_NPC);
            if (completed)
                player->KilledMonsterCredit(NPC_SYLVANAS_LORDAERON);
        }

        // The horse leaves as soon as the player gets off
        if (player && horse && player->GetVehicleBase() == horse)
            player->ExitVehicle();
        else if (horse)
            horse->DespawnOrUnsummon();

        me->DespawnOrUnsummon(completed ? 3000 : 0);
    }

    EventMap _events;
    ObjectGuid _playerGUID;
    ObjectGuid _horseGUID;
    std::vector<G3D::Vector3> _sideRoute;
    uint32 _textId;
    uint32 _boardTries;
    uint32 _restarts;
    uint32 _restartTimer;
    size_t _restartPoint;
    bool _started;
    bool _arrived;
    bool _talkDone;
    bool _finished;
};

// 45057 - Forsaken Warhorse
// Summoned with Sylvanas for Lordaeron: seats the player and carries them along her route; leaves when the player gets off
struct npc_silverpine_forsaken_warhorse_lordaeron : public ScriptedAI
{
    npc_silverpine_forsaken_warhorse_lordaeron(Creature* creature) : ScriptedAI(creature) { }

    void IsSummonedBy(Unit* summoner) override
    {
        if (Player* player = summoner->ToPlayer())
            _playerGUID = player->GetGUID();

        me->SetReactState(REACT_PASSIVE);
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);
        _events.ScheduleEvent(EVENT_LORDAERON_BOARD, 500);
    }

    void EnterEvadeMode() override { }

    void PassengerBoarded(Unit* passenger, int8 /*seatId*/, bool apply) override
    {
        if (apply)
            return;

        // Sylvanas clears the rider's immunity when the ride ends, but only while she still finds the player on her map: a
        // rider leaving the map seated (a teleport) is cleared here, as the passenger gets off
        if (passenger->IsPlayer())
            passenger->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_NPC);
        me->DespawnOrUnsummon(500);
    }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);

        if (_events.ExecuteEvent() == EVENT_LORDAERON_BOARD)
        {
            // Ride Sylvanas Horse picks any warhorse nearby; the player's own one is boarded directly
            Player* player = ObjectAccessor::GetPlayer(*me, _playerGUID);
            if (player && player->IsAlive() && !player->GetVehicle())
                player->CastSpell(me, SPELL_RIDE_VEHICLE_HARDCODED_LORDAERON, true);
            else
                me->DespawnOrUnsummon();
        }
    }

private:
    EventMap _events;
    ObjectGuid _playerGUID;
};

void AddSC_silverpine_forest()
{
    // Forsaken High Command
    RegisterCreatureAI(npc_silverpine_grand_executor_mortuus);
    RegisterCreatureAI(npc_silverpine_forsaken_bat);
    RegisterSpellScript(spell_silverpine_go_home);

    // Forsaken Rear Guard
    RegisterCreatureAI(npc_silverpine_salty_rocka);
    new at_silverpine_forsaken_rear_guard();
    RegisterCreatureAI(npc_silverpine_apothecary_wormcrud);
    RegisterCreatureAI(npc_silverpine_admiral_hatchet);
    RegisterCreatureAI(npc_silverpine_orc_sea_pup);
    RegisterCreatureAI(npc_silverpine_orc_crate);
    RegisterSpellScript(spell_silverpine_pick_up_orc_crate);
    RegisterCreatureAI(npc_silverpine_forest_ettin);
    RegisterCreatureAI(npc_silverpine_mutant_bush_chicken);
    RegisterSpellScript(spell_silverpine_release_diseased_mutant_bush_chicken);
    RegisterCreatureAI(npc_silverpine_webbed_victim);
    RegisterSpellScript(spell_silverpine_free_webbed_victim_random);
    RegisterCreatureAI(npc_silverpine_orc_sea_dog);

    // The Skittering Dark
    RegisterCreatureAI(npc_silverpine_skitterweb_matriarch);

    // Fenris Isle
    RegisterAuraScript(spell_silverpine_bond_of_the_valkyr);
    RegisterCreatureAI(npc_silverpine_agatha_fenris_isle);
    RegisterSpellScript(spell_silverpine_raise_forsaken_fenris_isle);
    RegisterSpellScript(spell_silverpine_forsaken_trooper_masterscript_fenris_isle);
    RegisterCreatureAI(npc_silverpine_hillsbrad_refugee);
    RegisterCreatureAI(npc_silverpine_forsaken_trooper_fenris_isle);
    RegisterCreatureAI(npc_silverpine_worgen_sentry);
    new at_silverpine_no_escape();
    RegisterCreatureAI(npc_silverpine_fenris_keep_camera);
    RegisterCreatureAI(npc_silverpine_fenris_keep_actor);

    // Lordaeron; Lady Sylvanas Windrunner
    RegisterCreatureAI(npc_silverpine_sylvanas_windrunner_high_command);
    RegisterCreatureAI(npc_silverpine_sylvanas_windrunner_lordaeron);
    RegisterCreatureAI(npc_silverpine_forsaken_warhorse_lordaeron);
}
