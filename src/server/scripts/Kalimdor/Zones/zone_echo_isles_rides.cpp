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

/* Echo Isles: Swiftclaw, Bloodtalon Thrasher ride, Zuni, trainer praise */

#include "ScriptMgr.h"
#include "ScriptedCreature.h"
#include "SpellScript.h"
#include "Player.h"
#include "QuestDef.h"
#include "CreatureTextMgr.h"
#include "ObjectAccessor.h"
#include "TemporarySummon.h"
#include "MotionMaster.h"
#include "SpellAuras.h"
#include "SpellAuraEffects.h"
#include "EasternKingdoms/Zones/zone_hillsbrad_scene.h"   // TalkToPlayer: a line to one player only
#include <algorithm>
#include <deque>
#include <mutex>
#include <set>

/*######
## Trainer praise: The Basics: Hitting Things and Proving Pit of the nine troll-area class sets
## When one of them becomes complete, its class trainer says to the player "Not bad, $n. Not bad." (The Basics, group 0, broadcast
## 37928) or "Well done, $n!" (Proving Pit, group 1, broadcast 37898).
## Sourced: TrinityCore master zone_durotar.cpp quest_the_basics_hitting_things / quest_proving_pit (on QUEST_STATUS_COMPLETE the
## quest's trainer within 50 yd talks to the player, a normal say); warcraft.wiki.gg The Basics: Hitting Things (hunter), Notes
## ("After destroying the tiki targets: Ortezza says: Not bad, <name>. Not bad."); the texts are both TDBs' creature_text.
## Legion has no QuestScript: Player::CompleteQuest calls PlayerScript::OnQuestComplete once, when the last objective is met (not at
## login, not at turn-in).
######*/

namespace EchoIslesTrainers
{
enum
{
    SAY_TRAINER_BASICS_COMPLETE     = 0,
    SAY_TRAINER_PROVING_PIT_DONE    = 1,
};

struct TrainerLine
{
    uint32 Quest;
    uint32 Trainer;
    uint8 Group;
};

TrainerLine const TrainerLines[] =
{
    { 24639, 38037, SAY_TRAINER_BASICS_COMPLETE },  // warrior - Nortet
    { 24751, 38246, SAY_TRAINER_BASICS_COMPLETE },  // mage - Soratha
    { 24759, 38242, SAY_TRAINER_BASICS_COMPLETE },  // shaman - Nekali
    { 24765, 38243, SAY_TRAINER_BASICS_COMPLETE },  // druid - Zen'tabra
    { 24771, 38244, SAY_TRAINER_BASICS_COMPLETE },  // rogue - Legati
    { 24777, 38247, SAY_TRAINER_BASICS_COMPLETE },  // hunter - Ortezza
    { 24783, 38245, SAY_TRAINER_BASICS_COMPLETE },  // priest - Tunari
    { 26273, 42618, SAY_TRAINER_BASICS_COMPLETE },  // warlock - Voldreka
    { 31158, 63310, SAY_TRAINER_BASICS_COMPLETE },  // monk - Zabrax
    { 24642, 38037, SAY_TRAINER_PROVING_PIT_DONE }, // warrior
    { 24754, 38246, SAY_TRAINER_PROVING_PIT_DONE }, // mage
    { 24762, 38242, SAY_TRAINER_PROVING_PIT_DONE }, // shaman
    { 24768, 38243, SAY_TRAINER_PROVING_PIT_DONE }, // druid
    { 24774, 38244, SAY_TRAINER_PROVING_PIT_DONE }, // rogue
    { 24780, 38247, SAY_TRAINER_PROVING_PIT_DONE }, // hunter
    { 24786, 38245, SAY_TRAINER_PROVING_PIT_DONE }, // priest
    { 26276, 42618, SAY_TRAINER_PROVING_PIT_DONE }, // warlock
    { 31161, 63310, SAY_TRAINER_PROVING_PIT_DONE }, // monk
};

float const TRAINER_SEARCH_RANGE = 50.0f;   // TrinityCore's
}

class player_echo_isles_trainer_praise : public PlayerScript
{
public:
    player_echo_isles_trainer_praise() : PlayerScript("player_echo_isles_trainer_praise") { }

    void OnQuestComplete(Player* player, Quest const* quest) override
    {
        using namespace EchoIslesTrainers;

        if (!player || !quest || !player->IsInWorld())
            return;

        for (TrainerLine const& line : TrainerLines)
        {
            if (line.Quest != quest->GetQuestId())
                continue;

            // A normal say with the player as $n, as TrinityCore's Talk(group, player)
            if (Creature* trainer = player->FindNearestCreature(line.Trainer, TRAINER_SEARCH_RANGE))
                sCreatureTextMgr->SendChat(trainer, line.Group, player->GetGUID());
            return;
        }
    }
};

/*######
## Zuni at the bridge: A Troll's Truest Companion 24622 -> Saving the Young 24623
## Sourced: warcraft.wiki.gg A Troll's Truest Companion, Notes: "When approaching the bridge to the island, Zuni appears" and says
## "Wait up, mon!" / "You finished with ya trainin' too? Glad you make it through, mon!" / "I know dis is prolly busy work, but I
## don't mind. Dese baby raptors are cute lil devils." (broadcast 39066-39068); Saving the Young, Notes: "On accepting, Zuni runs
## off to complete the quest too: Try not ta make me look too bad, eh?" (broadcast 39069). 7.3.5 DB2: 73302 Summon Zuni (Lvl 2)
## summons Zuni 38930 with SummonProperties 2995 (wild, slot 6, personal: only her player sees her), 4 yd behind the caster.
## Nothing in either TDB casts 73302 or its forcecast 73303.
## Ours (MoP's, user-tested there): the trigger is AreaTrigger 5677, the box over the first bridge from the training grounds towards
## Kijara's island, entered while 24622 is in the log and 24623 not yet taken; she follows the player (at his speed: she is his
## summon, FollowMovementGenerator's GetVelocity) and says the three lines 0.9, 7.6 and 18.1 s after she appears
## (the offsets of Legion's sniffed rows; MoP had 1, 5 and 11 s); she stays with him until
## he takes 24623, says her line and runs off north-west towards the hatchlings' island, gone 10 s later. She leaves without a word
## when he abandons 24622 without taking 24623, dies, logs out, leaves the map, is more than 100 yd from her, walks into Darkspear
## Hold (area 4866, where the Hold's own Zuni 38931 stands) or after 10 minutes. Her lines go to her player only (TalkToPlayer:
## Legion's creature_text has no personal range and a say reaches every player around).
## Summoned by the script rather than by casting 73302: the spell's -1 duration makes a never-ending summon, and the script needs
## her as its own creature anyway.
######*/

namespace EchoIslesZuniBridge
{
enum
{
    NPC_ZUNI_BRIDGE                 = 38930,
    QUEST_A_TROLLS_TRUEST_COMPANION = 24622,
    QUEST_SAVING_THE_YOUNG          = 24623,
    SUMMON_PROPERTIES_ZUNI_LVL_2    = 2995,

    SAY_BRIDGE_WAIT_UP              = 0,    // 39066
    SAY_BRIDGE_TRAINING             = 1,    // 39067
    SAY_BRIDGE_RAPTORS              = 2,    // 39068
    SAY_BRIDGE_RUN_OFF              = 3,    // 39069

    POINT_BRIDGE_RUN_OFF            = 1,

    AREA_DARKSPEAR_HOLD             = 4866,

    EVENT_BRIDGE_SAY_WAIT_UP        = 1,
    EVENT_BRIDGE_SAY_TRAINING,
    EVENT_BRIDGE_SAY_RAPTORS,
    EVENT_BRIDGE_CHECK,
};

Position const HatchlingIslePos = { -1365.0f, -5162.0f, 5.0f, 0.0f };   // centre of the Lost Bloodtalon Hatchling spawns (4864)

float const ZUNI_BRIDGE_SUMMON_DIST  = 4.0f;    // 73302's radius
float const ZUNI_BRIDGE_FOLLOW_ANGLE = float(M_PI / 2);
float const ZUNI_BRIDGE_LEASH        = 100.0f;
float const ZUNI_BRIDGE_RUN_OFF_DIST = 30.0f;
uint32 const ZUNI_BRIDGE_LIFETIME    = 10 * MINUTE * IN_MILLISECONDS;
uint32 const ZUNI_BRIDGE_GONE_DELAY  = 10 * IN_MILLISECONDS;

bool HasLivingBridgeZuni(Player* player)
{
    GuidList* summons = player->GetSummonList(NPC_ZUNI_BRIDGE);
    if (!summons)
        return false;

    for (ObjectGuid const& guid : *summons)
        if (Creature* zuni = ObjectAccessor::GetCreature(*player, guid))
            if (zuni->IsInWorld() && zuni->IsAlive() && !zuni->IsDespawn())
                return true;
    return false;
}
}

class at_echo_isles_zuni_bridge : public AreaTriggerScript
{
public:
    at_echo_isles_zuni_bridge() : AreaTriggerScript("at_echo_isles_zuni_bridge") { }

    bool OnTrigger(Player* player, AreaTriggerEntry const* /*trigger*/, bool enter) override
    {
        using namespace EchoIslesZuniBridge;

        if (!enter || !player)
            return false;

        QuestStatus const companion = player->GetQuestStatus(QUEST_A_TROLLS_TRUEST_COMPANION);
        if (companion != QUEST_STATUS_COMPLETE && companion != QUEST_STATUS_INCOMPLETE)
            return false;
        if (player->GetQuestStatus(QUEST_SAVING_THE_YOUNG) != QUEST_STATUS_NONE)
            return false;
        if (!player->IsAlive() || player->GetVehicle() || player->isInFlight() || HasLivingBridgeZuni(player))
            return false;

        SummonPropertiesEntry const* properties = sSummonPropertiesStore.LookupEntry(SUMMON_PROPERTIES_ZUNI_LVL_2);
        Position pos = player->GetNearPosition(ZUNI_BRIDGE_SUMMON_DIST, float(M_PI));
        pos.SetOrientation(player->GetOrientation());
        if (TempSummon* zuni = player->GetMap()->SummonCreature(NPC_ZUNI_BRIDGE, pos, properties, 0, player))
        {
            // As the spell's summon would be: his creation (FollowMovementGenerator then follows at his speed)
            zuni->SetCreatorGUID(player->GetGUID());
            TC_LOG_DEBUG("scripts", "at_echo_isles_zuni_bridge: Zuni 38930 summoned for player %u", player->GetGUIDLow());
        }
        return false;
    }
};

// 38930 - Zuni (Lvl 2). Template faction 35, a wild personal summon of the player; she never fights.
struct npc_echo_isles_zuni_bridge : public ScriptedAI
{
    npc_echo_isles_zuni_bridge(Creature* creature) : ScriptedAI(creature) { }

    void IsSummonedBy(Unit* summoner) override
    {
        using namespace EchoIslesZuniBridge;

        if (!summoner || summoner->GetTypeId() != TYPEID_PLAYER)
        {
            me->DespawnOrUnsummon();
            return;
        }

        _ownerGUID = summoner->GetGUID();
        me->SetReactState(REACT_PASSIVE);
        me->SetWalk(false);
        // Out of every player's sight her grid would stop updating and she would stay where she was: active, the check moves on
        me->setActive(true);
        me->GetMotionMaster()->Clear(false);
        me->GetMotionMaster()->MoveFollow(summoner, PET_FOLLOW_DIST, ZUNI_BRIDGE_FOLLOW_ANGLE);

        _events.Reset();
        // Legion's sniffed offsets of the three lines (UWOW's creature_text MinTimer of 39066 / 39067 / 39068)
        _events.ScheduleEvent(EVENT_BRIDGE_SAY_WAIT_UP, 922);
        _events.ScheduleEvent(EVENT_BRIDGE_SAY_TRAINING, 7610);
        _events.ScheduleEvent(EVENT_BRIDGE_SAY_RAPTORS, 18141);
        _events.ScheduleEvent(EVENT_BRIDGE_CHECK, 1000);
        _lifetime = ZUNI_BRIDGE_LIFETIME;
    }

    void AttackStart(Unit* /*who*/) override { }
    void MoveInLineOfSight(Unit* /*who*/) override { }
    void EnterEvadeMode() override { }

    void MovementInform(uint32 type, uint32 id) override
    {
        if (type == POINT_MOTION_TYPE && id == EchoIslesZuniBridge::POINT_BRIDGE_RUN_OFF)
            me->DespawnOrUnsummon();
    }

    void UpdateAI(uint32 diff) override
    {
        using namespace EchoIslesZuniBridge;

        if (_ownerGUID.IsEmpty())
            return;

        if (!_leaving)
        {
            if (_lifetime <= diff)
            {
                TC_LOG_DEBUG("scripts", "npc_echo_isles_zuni_bridge: 10 minutes up, Zuni leaves");
                Leave();
                return;
            }
            _lifetime -= diff;
        }

        _events.Update(diff);
        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_BRIDGE_SAY_WAIT_UP:
                    Say(SAY_BRIDGE_WAIT_UP);
                    break;
                case EVENT_BRIDGE_SAY_TRAINING:
                    Say(SAY_BRIDGE_TRAINING);
                    break;
                case EVENT_BRIDGE_SAY_RAPTORS:
                    Say(SAY_BRIDGE_RAPTORS);
                    break;
                case EVENT_BRIDGE_CHECK:
                    if (!Check())
                        return;
                    _events.ScheduleEvent(EVENT_BRIDGE_CHECK, 1000);
                    break;
                default:
                    break;
            }
        }
    }

private:
    Player* GetOwnerPlayer() const { return _ownerGUID.IsEmpty() ? nullptr : ObjectAccessor::GetPlayer(*me, _ownerGUID); }

    void Say(uint8 group)
    {
        if (Player* owner = GetOwnerPlayer())
            TalkToPlayer(me, group, owner);
    }

    bool Check()
    {
        using namespace EchoIslesZuniBridge;

        Player* owner = GetOwnerPlayer();
        if (!owner || !owner->IsInWorld() || owner->GetMapId() != me->GetMapId() || !owner->IsAlive()
            || !me->IsWithinDistInMap(owner, ZUNI_BRIDGE_LEASH))
        {
            TC_LOG_DEBUG("scripts", "npc_echo_isles_zuni_bridge: owner gone, dead or more than 100 yd away, Zuni leaves");
            Leave();
            return false;
        }

        // Back at the Hold (24622 handed in, 24623 not taken, walked away): the Hold has its own Zuni
        if (owner->GetAreaId() == AREA_DARKSPEAR_HOLD || me->GetAreaId() == AREA_DARKSPEAR_HOLD)
        {
            TC_LOG_DEBUG("scripts", "npc_echo_isles_zuni_bridge: Darkspear Hold reached, Zuni leaves");
            Leave();
            return false;
        }

        if (_leaving)
            return true;

        if (owner->GetQuestStatus(QUEST_SAVING_THE_YOUNG) != QUEST_STATUS_NONE)
        {
            RunOff(owner);
            return true;
        }

        if (owner->GetQuestStatus(QUEST_A_TROLLS_TRUEST_COMPANION) == QUEST_STATUS_NONE)
        {
            TC_LOG_DEBUG("scripts", "npc_echo_isles_zuni_bridge: 24622 abandoned, Zuni leaves");
            Leave();
            return false;
        }
        return true;
    }

    void Leave()
    {
        _events.Reset();
        _ownerGUID.Clear();
        me->DespawnOrUnsummon();
    }

    // Saving the Young taken: her line, then off towards the hatchlings' island
    void RunOff(Player* owner)
    {
        using namespace EchoIslesZuniBridge;

        _leaving = true;
        _events.CancelEvent(EVENT_BRIDGE_SAY_WAIT_UP);
        _events.CancelEvent(EVENT_BRIDGE_SAY_TRAINING);
        _events.CancelEvent(EVENT_BRIDGE_SAY_RAPTORS);
        TalkToPlayer(me, SAY_BRIDGE_RUN_OFF, owner);

        float const angle = me->GetAngle(HatchlingIslePos.GetPositionX(), HatchlingIslePos.GetPositionY());
        Position dest = me->GetNearPosition(ZUNI_BRIDGE_RUN_OFF_DIST, angle - me->GetOrientation());
        me->GetMotionMaster()->Clear(false);
        me->GetMotionMaster()->MovePoint(POINT_BRIDGE_RUN_OFF, dest);
        me->DespawnOrUnsummon(ZUNI_BRIDGE_GONE_DELAY);
    }

    ObjectGuid _ownerGUID;
    EventMap _events;
    uint32 _lifetime = 0;
    bool _leaving = false;
};

/*######
## Zuni in Spitescale Cavern: No More Mercy 24812 and Territorial Fetish 24813, then up the hill for An Ancient Enemy 24814
## Sourced: warcraft.wiki.gg No More Mercy, Notes: on accepting, Zuni says "Ha! I caught up with ya! Let's stick together in 'ere,
## okay?" (broadcast 39070) and, killing naga, one of eight lines (broadcast 38255-38262; Wowhead 24813 2011-08-25 heard five of
## them); Wowhead 24813 2011-11-06 "A cool troll pet runs with you"; Wowhead 24814 2011-04-29 "After completing the quest that
## pre-empt's this one Zuni exits the cave and runs to your left ... atop the hill to the giant naga queen statue", where the event
## Zuni 38423 stands. 7.3.5 DB2: 73130 Summon Zuni (Lvl 4) Aura (castable only in Spitescale Cavern 4913, periodic every 10 s)
## triggers 73131 Summon Zuni (Lvl 4): Zuni 38932 10 yd behind the player, SummonProperties 2996 (ally guardian, slot 6, personal).
## How it is built here (MoP's design, user-tested there; the Legion translation is ours):
## - spell_area gives 73130 in area 4913 while either quest is in progress (four rows: Player::SetQuestUpdate re-checks only the
##   rows keyed on the quest that changed, so each quest's rows also carry "the other one is in progress"). Morakki gives both
##   quests at the cave mouth, inside 4913, so she catches up on accept.
## - 73131 is not cast: a spell summon takes the spell's AreaGroup (2363 = Durotar 14, not the isles' zone 6453) and would be
##   unsummoned at once (TempSummon::CheckLocation). This script summons her as 73131 would: an ally guardian at the player's level
##   with his faction, owned by him, personal, 10 yd behind him; every 10 s (the aura's period) a player alive and not on a taxi who
##   has no Zuni gets her again.
## - Her greeting once per quest run (ours): the first time the aura brings her for a player; not again on re-entering the cave,
##   after a death and release or after a relog, until neither quest is in progress any more (the aura's removal and
##   player_echo_isles_rides' abandon hook both check). The memory is the script's, per player guid: a server restart forgets it.
## - She follows the player and fights what he fights: his attackers and the target he is fighting (his melee victim, or the unit
##   he has selected that has him on its threat list - casters), within 50 yd (ours); between fights she follows him again. Her kills
##   are his (an owned guardian). A Legion guardian starts aggressive: she is defensive, with no line-of-sight aggro.
## - A naga she or the player was fighting dies: one roll per dead naga (by guid), a line at 40 %, never twice within 8 s (ours).
##   Lines go to her player only (TalkToPlayer).
## - The aura goes when neither quest is in progress or the player leaves the area. If one of the two quests is then complete or
##   handed in, she runs out to the hill at the statue and is gone on arrival (within 10 yd) or after 40 s: after both quests as
##   the sources say, and (ours) also when the player leaves the cave or abandons with only one done. Otherwise (nothing done:
##   abandoned, area left; logout; death) she is gone at once (ours).
## Not used: 73132 Zuni Guardian Aura (a dummy area aura nothing reads; two spell_area rows name it as an aura nobody has, to keep
## spell_area's primary key unique).
######*/

namespace EchoIslesZuniCave
{
enum
{
    NPC_ZUNI_CAVE                   = 38932,
    SPELL_SUMMON_ZUNI_LVL_4_AURA    = 73130,
    SUMMON_PROPERTIES_ZUNI_LVL_4    = 2996,
    QUEST_NO_MORE_MERCY             = 24812,
    QUEST_TERRITORIAL_FETISH        = 24813,

    NPC_SPITESCALE_WAVETHRASHER     = 38300,
    NPC_SPITESCALE_SIREN            = 38301,
    NPC_MANIFESTATION_OF_SEA_WITCH  = 38302,

    SAY_CAVE_CAUGHT_UP              = 0,    // 39070
    SAY_CAVE_NAGA_KILLED            = 1,    // 38255-38262

    DATA_ZUNI_GREET                 = 1,
    DATA_ZUNI_RUN_OFF               = 2,
    DATA_ZUNI_LEAVING               = 3,

    POINT_CAVE_RUN_OFF              = 1,

    EVENT_ZUNI_SETUP                = 1,
    EVENT_ZUNI_ASSIST,
    EVENT_ZUNI_CHECK,
    EVENT_ZUNI_RUN_OFF_TIMEOUT,
    EVENT_ZUNI_GREET,
};

Position const ZuniHillPos = { -748.0f, -5612.5f, 25.3f, 0.0f };   // beside the event Zuni 38423 (guid 81143) by Vol'jin on the hill

float const ZUNI_CAVE_SUMMON_DIST   = 10.0f;    // 73131's radius (DEST_CASTER_BACK)
float const ZUNI_CAVE_LEASH         = 100.0f;
float const ZUNI_CAVE_ASSIST_RANGE  = 50.0f;
float const ZUNI_CAVE_FOLLOW_ANGLE  = float(M_PI / 2);
uint32 const ZUNI_QUIP_CHANCE       = 40;
uint32 const ZUNI_QUIP_COOLDOWN     = 8 * IN_MILLISECONDS;
uint32 const ZUNI_GREET_DELAY       = 1343;
uint32 const ZUNI_RUN_OFF_TIMEOUT   = 40 * IN_MILLISECONDS;
float const ZUNI_HILL_ARRIVAL       = 10.0f;
size_t const ZUNI_ROLLED_KILLS      = 8;

// Players Zuni has greeted in this quest run (see above); map threads share it
std::mutex GreetedLock;
std::set<ObjectGuid> GreetedPlayers;

bool TakeGreeting(ObjectGuid player)
{
    std::lock_guard<std::mutex> guard(GreetedLock);
    return GreetedPlayers.insert(player).second;
}

void ForgetGreeting(ObjectGuid player)
{
    std::lock_guard<std::mutex> guard(GreetedLock);
    GreetedPlayers.erase(player);
}

bool IsSpitescaleNaga(Unit const* unit)
{
    if (!unit || unit->GetTypeId() != TYPEID_UNIT)
        return false;

    switch (unit->GetEntry())
    {
        case NPC_SPITESCALE_WAVETHRASHER:
        case NPC_SPITESCALE_SIREN:
        case NPC_MANIFESTATION_OF_SEA_WITCH:
            return true;
        default:
            return false;
    }
}

bool QuestDone(Player* player, uint32 questId)
{
    QuestStatus const status = player->GetQuestStatus(questId);
    return status == QUEST_STATUS_COMPLETE || status == QUEST_STATUS_REWARDED;
}

bool QuestInProgress(Player* player, uint32 questId)
{
    return player->GetQuestStatus(questId) == QUEST_STATUS_INCOMPLETE;
}

// Her living copy among the player's minions (not one already running off to the hill); a dying one is reported through hasCorpse
Creature* FindCaveZuni(Unit* owner, bool* hasCorpse = nullptr)
{
    Creature* living = nullptr;
    std::list<Creature*> minions;
    owner->GetAllMinionsByEntry(minions, NPC_ZUNI_CAVE);
    for (Creature* minion : minions)
    {
        if (!minion->IsInWorld() || minion->IsDespawn())
            continue;
        if (minion->IsAIEnabled && minion->AI()->GetData(DATA_ZUNI_LEAVING))
            continue;
        if (minion->IsAlive())
            living = minion;
        else if (hasCorpse)
            *hasCorpse = true;
    }
    return living;
}

void DismissCaveZuni(Unit* owner)
{
    std::list<Creature*> minions;
    owner->GetAllMinionsByEntry(minions, NPC_ZUNI_CAVE);
    for (Creature* minion : minions)
        if (!minion->IsDespawn())
            minion->DespawnOrUnsummon();
}

Creature* SummonCaveZuni(Player* player, bool greet)
{
    SummonPropertiesEntry const* properties = sSummonPropertiesStore.LookupEntry(SUMMON_PROPERTIES_ZUNI_LVL_4);
    if (!properties || !player->IsInWorld())
        return nullptr;

    Position pos = player->GetNearPosition(ZUNI_CAVE_SUMMON_DIST, float(M_PI));
    pos.SetOrientation(player->GetOrientation());
    TempSummon* summon = player->GetMap()->SummonCreature(NPC_ZUNI_CAVE, pos, properties, 0, player);
    if (!summon)
    {
        TC_LOG_ERROR("scripts", "Echo Isles: Zuni 38932 could not be summoned for player %u", player->GetGUIDLow());
        return nullptr;
    }

    summon->SetCreatorGUID(player->GetGUID());
    summon->setFaction(player->getFaction());

    if (greet && summon->IsAIEnabled)
        summon->AI()->SetData(DATA_ZUNI_GREET, 1);

    TC_LOG_DEBUG("scripts", "Echo Isles: Zuni 38932 summoned for player %u (greeting %u)", player->GetGUIDLow(), uint32(greet));
    return summon;
}
}

// 73130 - Summon Zuni (Lvl 4) Aura, given by spell_area in Spitescale Cavern while No More Mercy or Territorial Fetish is in progress
class spell_echo_isles_zuni_cave_aura : public AuraScript
{
    PrepareAuraScript(spell_echo_isles_zuni_cave_aura);

    void AfterApply(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        using namespace EchoIslesZuniCave;

        Player* player = GetTarget()->ToPlayer();
        if (!player || !player->IsInWorld() || !player->IsAlive() || player->isInFlight() || FindCaveZuni(player))
            return;

        SummonCaveZuni(player, TakeGreeting(player->GetGUID()));
    }

    // Instead of triggering 73131 (see above): bring her back when she is missing
    void OnPeriodic(AuraEffect const* /*aurEff*/)
    {
        using namespace EchoIslesZuniCave;

        PreventDefaultAction();

        Player* player = GetTarget()->ToPlayer();
        if (!player || !player->IsInWorld() || !player->IsAlive() || player->isInFlight())
            return;

        bool hasCorpse = false;
        if (FindCaveZuni(player, &hasCorpse) || hasCorpse)
            return;

        SummonCaveZuni(player, false);
    }

    void AfterRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        using namespace EchoIslesZuniCave;

        Player* player = GetTarget()->ToPlayer();
        if (!player)
            return;

        // The quest run is over (both done, or abandoned): the next run greets again
        if (!QuestInProgress(player, QUEST_NO_MORE_MERCY) && !QuestInProgress(player, QUEST_TERRITORIAL_FETISH))
            ForgetGreeting(player->GetGUID());

        // Up the hill once something is done; gone at once otherwise
        bool const runOff = player->IsInWorld() && player->IsAlive()
            && (QuestDone(player, QUEST_NO_MORE_MERCY) || QuestDone(player, QUEST_TERRITORIAL_FETISH));
        if (runOff)
            if (Creature* zuni = FindCaveZuni(player))
                if (zuni->IsAIEnabled)
                {
                    zuni->AI()->SetData(DATA_ZUNI_RUN_OFF, 1);
                    return;
                }

        DismissCaveZuni(player);
    }

    void Register() override
    {
        AfterEffectApply += AuraEffectApplyFn(spell_echo_isles_zuni_cave_aura::AfterApply, EFFECT_0, SPELL_AURA_PERIODIC_TRIGGER_SPELL, AURA_EFFECT_HANDLE_REAL);
        OnEffectPeriodic += AuraEffectPeriodicFn(spell_echo_isles_zuni_cave_aura::OnPeriodic, EFFECT_0, SPELL_AURA_PERIODIC_TRIGGER_SPELL);
        AfterEffectRemove += AuraEffectRemoveFn(spell_echo_isles_zuni_cave_aura::AfterRemove, EFFECT_0, SPELL_AURA_PERIODIC_TRIGGER_SPELL, AURA_EFFECT_HANDLE_REAL);
    }
};

// 38932 - Zuni (Lvl 4), the player's companion in Spitescale Cavern (see above)
struct npc_echo_isles_zuni_cave : public ScriptedAI
{
    npc_echo_isles_zuni_cave(Creature* creature) : ScriptedAI(creature) { }

    void IsSummonedBy(Unit* summoner) override
    {
        using namespace EchoIslesZuniCave;

        if (!summoner || summoner->GetTypeId() != TYPEID_PLAYER)
        {
            me->DespawnOrUnsummon();
            return;
        }

        _ownerGUID = summoner->GetGUID();
        // A Legion guardian starts aggressive (Guardian::InitStats) and would pull every naga she passes
        me->SetReactState(REACT_DEFENSIVE);
        // Left out of every player's sight her grid would stop updating: active, Check() brings her along
        me->setActive(true);

        _events.Reset();
        // After the summon's own InitStats (level and base health of the owner)
        _events.ScheduleEvent(EVENT_ZUNI_SETUP, 500);
        _events.ScheduleEvent(EVENT_ZUNI_ASSIST, 1000);
        _events.ScheduleEvent(EVENT_ZUNI_CHECK, 1000);
    }

    void MoveInLineOfSight(Unit* /*who*/) override { }

    void SetData(uint32 id, uint32 /*value*/) override
    {
        using namespace EchoIslesZuniCave;

        switch (id)
        {
            case DATA_ZUNI_GREET:
                // 1.3 s after she appears: the offset of Legion's sniffed row of 39070
                _events.ScheduleEvent(EVENT_ZUNI_GREET, ZUNI_GREET_DELAY);
                _quipCooldown = ZUNI_QUIP_COOLDOWN + ZUNI_GREET_DELAY;
                break;
            case DATA_ZUNI_RUN_OFF:
                RunOff();
                break;
            default:
                break;
        }
    }

    uint32 GetData(uint32 id) const override
    {
        return id == EchoIslesZuniCave::DATA_ZUNI_LEAVING && _leaving ? 1 : 0;
    }

    void AttackStart(Unit* who) override
    {
        if (!who || _leaving)
            return;

        ScriptedAI::AttackStart(who);
    }

    void KilledUnit(Unit* victim) override
    {
        if (EchoIslesZuniCave::IsSpitescaleNaga(victim))
            TryQuip(victim->GetGUID());
    }

    void MovementInform(uint32 type, uint32 id) override
    {
        if (_leaving && type == POINT_MOTION_TYPE && id == EchoIslesZuniCave::POINT_CAVE_RUN_OFF)
            me->DespawnOrUnsummon();
    }

    void EnterEvadeMode() override
    {
        if (_leaving)
            return;

        ScriptedAI::EnterEvadeMode();
        Follow();
    }

    void UpdateAI(uint32 diff) override
    {
        using namespace EchoIslesZuniCave;

        if (_ownerGUID.IsEmpty())
            return;

        if (_quipCooldown)
            _quipCooldown = _quipCooldown > diff ? _quipCooldown - diff : 0;

        _events.Update(diff);
        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_ZUNI_SETUP:
                    Setup();
                    break;
                case EVENT_ZUNI_ASSIST:
                    Assist();
                    _events.ScheduleEvent(EVENT_ZUNI_ASSIST, 1000);
                    break;
                case EVENT_ZUNI_CHECK:
                    if (!Check())
                        return;
                    _events.ScheduleEvent(EVENT_ZUNI_CHECK, 1000);
                    break;
                case EVENT_ZUNI_RUN_OFF_TIMEOUT:
                    Leave();
                    return;
                case EVENT_ZUNI_GREET:
                    if (Player* owner = GetOwnerPlayer())
                        if (!_leaving)
                            TalkToPlayer(me, SAY_CAVE_CAUGHT_UP, owner);
                    break;
                default:
                    break;
            }
        }

        if (_leaving)
            return;

        // Not UpdateVictim: a guardian's victim fallback (Creature::SelectVictim) would take the attackers of the owner's pet too
        if (!me->isInCombat() && !me->getVictim())
        {
            // A fight ended by the kill leaves no evade behind: back to following
            if (me->GetMotionMaster()->GetCurrentMovementGeneratorType() != FOLLOW_MOTION_TYPE)
                Follow();
            return;
        }

        Unit* target = SelectAllowedVictim();
        if (!target)
        {
            EnterEvadeMode();
            return;
        }

        if (target != me->getVictim())
            AttackStart(target);

        DoMeleeAttackIfReady();
    }

private:
    Player* GetOwnerPlayer() const { return _ownerGUID.IsEmpty() ? nullptr : ObjectAccessor::GetPlayer(*me, _ownerGUID); }

    void Follow()
    {
        Player* owner = GetOwnerPlayer();
        if (!owner || _leaving || me->isInCombat() || me->getVictim())
            return;

        me->GetMotionMaster()->Clear(false);
        // The angle is passed here: the minion setup overwrites the creature's own follow angle on every summon
        me->GetMotionMaster()->MoveFollow(owner, PET_FOLLOW_DIST, EchoIslesZuniCave::ZUNI_CAVE_FOLLOW_ANGLE);
    }

    // Once: the guardian summon took its base health from the player's level and left out the template's health multiplier
    // (Guardian::InitStatsForLevel; HpMulti 1.5 in creature_template_wdb), as the Burning Steppes followers do
    void Setup()
    {
        if (CreatureTemplate const* cinfo = me->GetCreatureTemplate())
            if (cinfo->HpMulti > 0.0f && cinfo->HpMulti != 1.0f)
            {
                me->SetCreateHealth(uint32(me->GetCreateHealth() * cinfo->HpMulti));
                me->UpdateMaxHealth();
                me->SetFullHealth();
            }

        Follow();
    }

    bool CanFight(Unit* target) const
    {
        return target && target->IsAlive() && me->IsWithinDistInMap(target, EchoIslesZuniCave::ZUNI_CAVE_ASSIST_RANGE) && me->IsValidAttackTarget(target);
    }

    // The target the player is fighting: his melee victim, else (spells set no victim) the unit he has selected, while it has him
    // on its threat list
    Unit* GetOwnerTarget(Player* owner) const
    {
        if (!owner->isInCombat())
            return nullptr;

        if (Unit* victim = owner->getVictim())
            return victim;

        Unit* selected = owner->GetSelectedUnit();
        if (selected && selected != me && selected->GetTypeId() == TYPEID_UNIT && selected->getThreatManager().getThreat(owner) > 0.0f)
            return selected;
        return nullptr;
    }

    // Her victim until it dies; a new one among the player's attackers, the player's own target, then her own attackers
    Unit* SelectAllowedVictim() const
    {
        Unit* victim = me->getVictim();
        if (CanFight(victim))
            return victim;

        if (Player* owner = GetOwnerPlayer())
        {
            for (Unit* attacker : *owner->getAttackers())
                if (CanFight(attacker))
                    return attacker;

            Unit* ownerTarget = GetOwnerTarget(owner);
            if (CanFight(ownerTarget))
                return ownerTarget;
        }

        for (Unit* attacker : *me->getAttackers())
            if (CanFight(attacker))
                return attacker;

        return nullptr;
    }

    void Assist()
    {
        using namespace EchoIslesZuniCave;

        Player* owner = GetOwnerPlayer();
        if (!owner || _leaving)
            return;

        // A naga the player was fighting has died: maybe a line
        if (!_ownerTargetGUID.IsEmpty())
        {
            Creature* last = ObjectAccessor::GetCreature(*me, _ownerTargetGUID);
            if (!last || !last->IsAlive())
            {
                ObjectGuid const dead = _ownerTargetGUID;
                _ownerTargetGUID.Clear();
                if (last)
                    TryQuip(dead);
            }
        }

        Unit* ownerTarget = owner->IsAlive() ? GetOwnerTarget(owner) : nullptr;
        if (IsSpitescaleNaga(ownerTarget))
            _ownerTargetGUID = ownerTarget->GetGUID();

        if (!owner->IsAlive() || me->getVictim())
            return;

        if (Unit* target = SelectAllowedVictim())
            AttackStart(target);
    }

    // One roll per dead naga: her killing blow (KilledUnit) and the player's target found dead (Assist) can name the same one
    void TryQuip(ObjectGuid victim)
    {
        using namespace EchoIslesZuniCave;

        if (std::find(_rolledKills.begin(), _rolledKills.end(), victim) != _rolledKills.end())
            return;
        _rolledKills.push_back(victim);
        if (_rolledKills.size() > ZUNI_ROLLED_KILLS)
            _rolledKills.pop_front();

        if (_quipCooldown || _leaving || !roll_chance_i(ZUNI_QUIP_CHANCE))
            return;

        if (Player* owner = GetOwnerPlayer())
        {
            TalkToPlayer(me, SAY_CAVE_NAGA_KILLED, owner);
            _quipCooldown = ZUNI_QUIP_COOLDOWN;
        }
    }

    bool Check()
    {
        using namespace EchoIslesZuniCave;

        Player* owner = GetOwnerPlayer();
        if (!owner || !owner->IsInWorld() || owner->GetMapId() != me->GetMapId() || !owner->IsAlive() || owner->isInFlight())
        {
            TC_LOG_DEBUG("scripts", "npc_echo_isles_zuni_cave: owner gone, dead or on a taxi, Zuni leaves");
            Leave();
            return false;
        }

        if (_leaving)
        {
            // On the hill: gone before she stands beside the event Zuni, even if her path ends short of the spot
            if (me->GetExactDist2d(ZuniHillPos.GetPositionX(), ZuniHillPos.GetPositionY()) <= ZUNI_HILL_ARRIVAL)
            {
                Leave();
                return false;
            }
            return true;
        }

        if (!owner->HasAura(SPELL_SUMMON_ZUNI_LVL_4_AURA))
        {
            TC_LOG_DEBUG("scripts", "npc_echo_isles_zuni_cave: player %u lost aura 73130, Zuni leaves", owner->GetGUIDLow());
            Leave();
            return false;
        }

        if (!me->IsWithinDistInMap(owner, ZUNI_CAVE_LEASH) && !owner->GetVehicle())
        {
            if (me->isInCombat() || me->getVictim())
                ScriptedAI::EnterEvadeMode();

            Position pos = owner->GetNearPosition(2.0f, ZUNI_CAVE_FOLLOW_ANGLE);
            me->NearTeleportTo(pos.GetPositionX(), pos.GetPositionY(), pos.GetPositionZ(), owner->GetOrientation());
            me->GetMotionMaster()->Clear(false);
            me->GetMotionMaster()->MoveFollow(owner, PET_FOLLOW_DIST, ZUNI_CAVE_FOLLOW_ANGLE);
        }

        // Legion leashes a creature from its home (Creature::canCreatureAttack): keep it at the player
        me->SetHomePosition(owner->GetPosition());
        return true;
    }

    void Leave()
    {
        _events.Reset();
        _ownerGUID.Clear();
        me->DespawnOrUnsummon();
    }

    // Out of the cave and up the hill to the statue, where the event Zuni stands
    void RunOff()
    {
        using namespace EchoIslesZuniCave;

        if (_leaving)
            return;

        _leaving = true;
        TC_LOG_DEBUG("scripts", "npc_echo_isles_zuni_cave: cave quests done, Zuni runs up the hill");
        me->AttackStop();
        me->CombatStop(true);
        me->SetReactState(REACT_PASSIVE);
        me->SetWalk(false);
        me->GetMotionMaster()->Clear(false);
        me->GetMotionMaster()->MovePoint(POINT_CAVE_RUN_OFF, ZuniHillPos);
        _events.CancelEvent(EVENT_ZUNI_ASSIST);
        _events.ScheduleEvent(EVENT_ZUNI_RUN_OFF_TIMEOUT, ZUNI_RUN_OFF_TIMEOUT);
    }

    ObjectGuid _ownerGUID;
    ObjectGuid _ownerTargetGUID;
    std::deque<ObjectGuid> _rolledKills;
    EventMap _events;
    uint32 _quipCooldown = 0;
    bool _leaving = false;
};

/*######
## player_echo_isles_rides: quest hooks of this file that no creature hook catches (party-shared accepts reach no creature hook)
## - Zuni's cave greeting is forgotten when a cave quest is abandoned away from the cave and neither is in progress any more, where
##   the aura's removal does not run. (Handing one in needs no hook: a handed-in quest is never in progress again.)
######*/
class player_echo_isles_rides : public PlayerScript
{
public:
    player_echo_isles_rides() : PlayerScript("player_echo_isles_rides") { }

    void OnQuestAbandon(Player* player, Quest const* quest) override
    {
        using namespace EchoIslesZuniCave;

        if (!player || !quest)
            return;

        // Called before the quest leaves the log (HandleQuestLogRemoveQuest): the abandoned one still reads as in progress, so only
        // the other one decides whether the run is over
        uint32 const questId = quest->GetQuestId();
        if (questId != QUEST_NO_MORE_MERCY && questId != QUEST_TERRITORIAL_FETISH)
            return;

        uint32 const other = questId == QUEST_NO_MORE_MERCY ? QUEST_TERRITORIAL_FETISH : QUEST_NO_MORE_MERCY;
        if (!QuestInProgress(player, other))
            ForgetGreeting(player->GetGUID());
    }
};

void AddSC_echo_isles_rides()
{
    new player_echo_isles_trainer_praise();
    new at_echo_isles_zuni_bridge();
    RegisterCreatureAI(npc_echo_isles_zuni_bridge);
    RegisterAuraScript(spell_echo_isles_zuni_cave_aura);
    RegisterCreatureAI(npc_echo_isles_zuni_cave);
    new player_echo_isles_rides();
}
