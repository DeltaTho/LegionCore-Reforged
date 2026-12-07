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
## - She dies (ours; no source describes it): her corpse lies for 5 s and no longer counts as the player's Zuni, so the aura's next
##   10 s tick brings her back, without the greeting. Left alone, a dead summon stays for the corpse decay time (60 s) first.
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
uint32 const ZUNI_CORPSE_TIME       = 5 * IN_MILLISECONDS;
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

    // Marked as despawning at once: FindCaveZuni passes her over and the aura's next tick summons her again
    void JustDied(Unit* /*killer*/) override
    {
        _events.Reset();
        me->DespawnOrUnsummon(EchoIslesZuniCave::ZUNI_CORPSE_TIME);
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
## Breaking the Line 25035: Jornun's raptor carries the player from Darkspear Hold to Spitescale Cove
## Sourced: Jornun's gossip option "Yes. Do you have a raptor that can take me there?" (menu 11131, broadcast 38979) and his line
## "Just let me know when ya ready, mon." (broadcast 39243, Legion's sniffed creature_text 38989 group 3) when the quest is taken
## from Tortunga beside him; warcraft.wiki.gg 25035 ("secure a ride"); Wowhead 24814 2011-09-10 ("instead of taking the ride to
## spitescale cove, I walked"). 7.3.5 DB2: 73209 Forcecast Summon Bloodtalon Thrasher -> 73208 Summon Possessed Bloodtalon Thrasher
## (38991, SummonProperties 161 = vehicle, 300 s); vehicle 664, seat 7577 (CAN_CONTROL).
## What the player sees: taking 25035 from Tortunga at the Hold, Jornun tells him to say when he is ready; choosing the option, the
## player is seated on a Bloodtalon Thrasher, which runs from the Hold down to the coast, leaps the two drops, wades through the
## shallows and sets him down beside Morakki at Spitescale Cove (about -810, -5553); the raptor is gone at once. (MoP's raptor ran
## back into the water first: in Legion the vehicle summon is a Minion owned by the rider, and Unit::_ExitVehicle unsummons such a
## vehicle 200 ms after its owner leaves it. Keeping it for the run home would need a core change; the run home was ours anyway.)
## 25035 has no objectives (complete on accept): walking there still works.
## Ours (MoP's): the route (LoA's own path 38991, points 1-23; neither TDB scripts 38991) and that the rider does not steer (inferred from the
## spell's name "Possessed" being server-driven in MoP's precedents). Legion's way (no core change, as warden_prison.cpp npc_q39682
## and legion_invasion_stormheim.cpp): the raptor keeps its own AI under the charm (empty OnCharmed), takes the client's control
## away half a second after boarding (SetClientControl) and drives the path itself, point by point with path finding; at the end, or whenever the rider leaves early
## (death, logout, leave vehicle), he gets his control back and the raptor is gone.
######*/

namespace EchoIslesThrasherRide
{
enum
{
    NPC_JORNUN                      = 38989,
    QUEST_BREAKING_THE_LINE         = 25035,
    GOSSIP_MENU_JORNUN              = 11131,
    GOSSIP_OPTION_RIDE              = 0,
    SPELL_SUMMON_POSSESSED_THRASHER = 73208,

    SAY_JORNUN_READY                = 3,    // Legion's sniffed row (broadcast 39243)

    POINT_RIDE_LAST                 = 23,   // beside Morakki: the rider is set down
    POINT_RIDE_JUMP_OFFSET          = 100,  // a leap to point n is movement id 100 + n

    EVENT_RIDE_START                = 1,
};

float const JORNUN_LINE_RANGE   = 30.0f;
float const RIDE_JUMP_SPEED_XY  = 20.0f;    // MoP's JUMP_TO_POS 20 / 20
float const RIDE_JUMP_SPEED_Z   = 20.0f;

// LoA's path 38991 (point n at index n - 1). The raptor leaps from 5 to 6 and from 18 to 19 (MoP's JUMP_TO_POS rows) and runs the rest
// with path finding.
Position const RidePath[] =
{
    { -1312.83f, -5559.70f, 21.18f, 0.0f }, { -1291.58f, -5562.20f, 21.43f, 0.0f }, { -1277.58f, -5571.95f, 21.18f, 0.0f },
    { -1266.83f, -5583.70f, 20.93f, 0.0f }, { -1251.08f, -5587.70f, 20.93f, 0.0f }, { -1217.77f, -5601.54f, 14.38f, 0.0f },
    { -1198.44f, -5610.40f, 13.87f, 0.0f }, { -1172.69f, -5617.15f, 14.62f, 0.0f }, { -1136.19f, -5617.65f, 14.87f, 0.0f },
    { -1105.19f, -5619.90f, 14.62f, 0.0f }, { -1081.19f, -5627.65f, 14.62f, 0.0f }, { -1058.44f, -5646.40f, 15.37f, 0.0f },
    { -1040.19f, -5645.15f, 14.37f, 0.0f }, { -1024.19f, -5631.40f, 14.87f, 0.0f }, { -1017.44f, -5605.15f, 15.12f, 0.0f },
    { -1004.94f, -5587.40f, 14.62f, 0.0f }, { -988.69f, -5578.40f, 15.12f, 0.0f },  { -967.44f, -5571.40f, 14.37f, 0.0f },
    { -935.61f, -5556.77f, -0.13f, 0.0f },  { -917.27f, -5524.73f, -1.13f, 0.0f },  { -879.75f, -5520.85f, -1.11f, 0.0f },
    { -842.45f, -5532.73f, -1.13f, 0.0f },  { -810.53f, -5553.52f, 4.05f, 0.0f },
};

bool IsRideLeap(uint32 point)
{
    return point == 6 || point == 19;
}

uint32 const RIDE_START_DELAY   = 500;

// The nearest Jornun the player can see. Darkspear Hold has two on one spot, each behind its own quest invisibility (S5's Darkspear Hold
// layers): a plain nearest search could pick the copy hidden from him, and his line would come from nobody he sees.
Creature* FindVisibleJornun(Player* player)
{
    std::list<Creature*> jornuns;
    player->GetCreatureListWithEntryInGrid(jornuns, NPC_JORNUN, JORNUN_LINE_RANGE);

    Creature* nearest = nullptr;
    for (Creature* jornun : jornuns)
    {
        if (!jornun->IsAlive() || !player->canSeeOrDetect(jornun))
            continue;
        if (!nearest || player->GetDistance(jornun) < player->GetDistance(nearest))
            nearest = jornun;
    }
    return nearest;
}
}

// 38989 - Jornun: the ride option of menu 11131 while Breaking the Line is in the log (conditions source 15 hide it otherwise;
// sGossipSelect runs before the menu check, so the script checks the quest again)
struct npc_echo_isles_jornun : public ScriptedAI
{
    npc_echo_isles_jornun(Creature* creature) : ScriptedAI(creature) { }

    void sGossipSelect(Player* player, uint32 menuId, uint32 gossipListId) override
    {
        using namespace EchoIslesThrasherRide;

        if (menuId != GOSSIP_MENU_JORNUN || gossipListId != GOSSIP_OPTION_RIDE || !player)
            return;

        player->PlayerTalkClass->SendCloseGossip();

        QuestStatus const status = player->GetQuestStatus(QUEST_BREAKING_THE_LINE);
        if (status != QUEST_STATUS_INCOMPLETE && status != QUEST_STATUS_COMPLETE)
            return;
        if (!player->IsAlive() || player->GetVehicle() || player->isInFlight())
            return;

        // A mounted player could not be seated (Spell::CheckCast)
        if (player->IsMounted())
            player->RemoveAurasByType(SPELL_AURA_MOUNTED);

        // As 73209 would make him do: the summon seats him on the raptor (Spell::EffectSummonType, SUMMON_CATEGORY_VEHICLE)
        player->CastSpell(player, SPELL_SUMMON_POSSESSED_THRASHER, true);
    }

    void UpdateAI(uint32 /*diff*/) override { }
};

// 38991 - Bloodtalon Thrasher: carries its rider along the path (see above)
struct npc_echo_isles_bloodtalon_thrasher : public ScriptedAI
{
    npc_echo_isles_bloodtalon_thrasher(Creature* creature) : ScriptedAI(creature) { }

    void Reset() override
    {
        me->SetReactState(REACT_PASSIVE);
    }

    // Keeps this AI under the rider's charm (CreatureAI::OnCharmed would swap in PossessedAI and the client would steer)
    void OnCharmed(bool /*apply*/) override { }
    void AttackStart(Unit* /*who*/) override { }
    void MoveInLineOfSight(Unit* /*who*/) override { }
    void EnterEvadeMode() override { }

    void PassengerBoarded(Unit* who, int8 /*seatId*/, bool apply) override
    {
        using namespace EchoIslesThrasherRide;

        if (!who || who->GetTypeId() != TYPEID_PLAYER)
            return;

        if (apply)
        {
            if (!_riderGUID.IsEmpty())
                return;

            _riderGUID = who->GetGUID();
            me->setActive(true);
            _events.ScheduleEvent(EVENT_RIDE_START, RIDE_START_DELAY);
            return;
        }

        if (who->GetGUID() != _riderGUID)
            return;

        // Off the raptor: at the end of the ride or early (death, logout, leave vehicle)
        who->ToPlayer()->SetClientControl(who, true);
        _riderGUID.Clear();
        if (!_arrived)
        {
            TC_LOG_DEBUG("scripts", "npc_echo_isles_bloodtalon_thrasher: rider %u left before Spitescale Cove", who->GetGUIDLow());
            _events.Reset();
            me->DespawnOrUnsummon(1000);
        }
    }

    void MovementInform(uint32 type, uint32 id) override
    {
        using namespace EchoIslesThrasherRide;

        if (type != POINT_MOTION_TYPE && type != EFFECT_MOTION_TYPE)
            return;

        uint32 const point = id > POINT_RIDE_JUMP_OFFSET ? id - POINT_RIDE_JUMP_OFFSET : id;
        if (point == 0 || point > POINT_RIDE_LAST)
            return;

        if (point == POINT_RIDE_LAST)
        {
            Arrive();
            return;
        }

        MoveToPoint(point + 1);
    }

    void UpdateAI(uint32 diff) override
    {
        using namespace EchoIslesThrasherRide;

        _events.Update(diff);
        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_RIDE_START:
                {
                    Player* rider = ObjectAccessor::GetPlayer(*me, _riderGUID);
                    if (!rider || rider->GetVehicleBase() != me)
                    {
                        me->DespawnOrUnsummon();
                        return;
                    }
                    // The player rides, he does not steer
                    rider->SetClientControl(me, false);
                    MoveToPoint(1);
                    break;
                }
                default:
                    break;
            }
        }
    }

private:
    // Beside Morakki: the rider is set down and the raptor is gone (the core unsummons it 200 ms after its owner leaves; the despawn
    // here only covers a rider who is already gone)
    void Arrive()
    {
        using namespace EchoIslesThrasherRide;

        _arrived = true;
        if (Player* rider = ObjectAccessor::GetPlayer(*me, _riderGUID))
        {
            rider->ExitVehicle();
            rider->SetClientControl(rider, true);
        }

        me->DespawnOrUnsummon(1000);
    }

    void MoveToPoint(uint32 point)
    {
        using namespace EchoIslesThrasherRide;

        Position const& pos = RidePath[point - 1];
        if (IsRideLeap(point))
            me->GetMotionMaster()->MoveJump(pos, RIDE_JUMP_SPEED_XY, RIDE_JUMP_SPEED_Z, POINT_RIDE_JUMP_OFFSET + point);
        else
            me->GetMotionMaster()->MovePoint(point, pos);
    }

    ObjectGuid _riderGUID;
    EventMap _events;
    bool _arrived = false;
};

/*######
## Young and Vicious 24626: Swiftclaw
## Sourced: Swiftclaw "runs around the small island that the quest giver is on" (Wowhead 24626 2010-11-23), "around the south island
## in a circle" (Wowhead npc 38002 2010-11-23); the Raptor Rope (70927) seats you on him; his emote "Swiftclaw isn't stopping! Steer
## him back to the raptor pens near Darkspear Hold." (broadcast 37757, Legion's sniffed creature_text 38002 group 3); the player
## steers ("press '/' ... it will slow him to walking speed", 2010-11-23 reply; "run him across the bridge, slightly to the right",
## 2010-12-02 reply); in the pen "you automatically dismount, quest done" (2010-12-02 reply, 2011-05-22, 2011-07-11); "a bit up on the
## coast of Darkspear Strand (about the fishing trainers) you will be dismounted and Swiftclaw will disappear" (2012-12-30). 7.3.5 DB2:
## 70898 Summon Named Raptor summons 38002 with SummonProperties 492 (personal); vehicle 617, seat 7347 (CAN_CONTROL), entered by
## 48678 Mount Ducal's Horse (base points 2 = seat 1); quest objectives 266030 Capture Swiftclaw (credit 37989) and 266031 Return
## Swiftclaw to the Raptor Pens (credit 38002).
## What the player sees: taking 24626 from Kijara, his own Swiftclaw (nobody else sees it) runs laps round Kijara's island; the static
## Swiftclaw 37989 is hidden from him while the quest is in his log (49415 / 49417, see the SQL). Using the Raptor Rope near his
## Swiftclaw seats him on it ("Capture Swiftclaw" done) and he steers it; inside either raptor corral (15 yd from its centre, or 10 yd
## from Notera or Kortin) he is set down and "Return Swiftclaw" is done; abandoning the quest on his back sets him down; riding onto the Durotar coast (Darkspear Strand, Sen'jin Village, Durotar) throws him off.
## Any dismount: Swiftclaw runs about and is gone 5 s later.
## Ours (MoP's design, user-tested there): the lap (LoA's 35-point path 38002 and its start spot), the pen check by Swiftclaw himself
## within 10 yd of the two trainers, the boundary areas. Ours (Legion): summoned by the script (70898's summon would take its AreaGroup
## 2628 = 368 / 6453 and be unsummoned on the Durotar coast before the boundary check could throw the rider off); he leaves when his
## player has abandoned the quest, is gone, dead, or more than 200 yd from him while he is free; Kijara gives a new one when her
## quest-giver window is opened by a player with 24626 in progress who has none (after a throw-off or a lost raptor: MoP needed an
## abandon). The rider keeps steering: Swiftclaw keeps this AI under the charm (empty OnCharmed) and the charm hands the client the
## control (Unit::SetCharmedBy, CHARM_TYPE_VEHICLE).
######*/

namespace EchoIslesSwiftclaw
{
enum
{
    NPC_SWIFTCLAW                   = 38002,
    NPC_SWIFTCLAW_STATIC            = 37989,    // Capture Swiftclaw credit
    NPC_NOTERA                      = 38988,
    NPC_KORTIN                      = 38990,
    QUEST_YOUNG_AND_VICIOUS         = 24626,
    SPELL_RAPTOR_ROPE               = 70927,
    SPELL_MOUNT_DUCALS_HORSE        = 48678,
    SUMMON_PROPERTIES_NAMED_RAPTOR  = 492,
    SEAT_STEERING                   = 1,        // vehicle 617 seat 7347 (CAN_CONTROL); 48678's base points 2

    SAY_SWIFTCLAW_NOT_STOPPING      = 3,        // Legion's sniffed row (broadcast 37757, raid boss whisper)

    AREA_DARKSPEAR_STRAND           = 393,
    AREA_SENJIN_VILLAGE             = 367,
    AREA_DUROTAR                    = 14,
    AREA_DUROTAR_6748               = 6748,

    EVENT_SWIFTCLAW_CHECK           = 1,

    LAP_POINT_COUNT                 = 35,
};

Position const SwiftclawStartPos = { -1565.1f, -5319.76f, 8.37f, 0.0f };   // MoP's teleport on summon, then the lap from point 1

// LoA's path 38002 (point n at index n - 1), run in a loop
Position const SwiftclawLap[LAP_POINT_COUNT] =
{
    { -1599.41f, -5349.48f, 6.15f, 0.0f }, { -1576.45f, -5351.05f, 6.14f, 0.0f }, { -1562.01f, -5336.09f, 7.91f, 0.0f }, { -1549.80f, -5324.86f, 7.54f, 0.0f },
    { -1532.80f, -5335.10f, 6.87f, 0.0f }, { -1542.22f, -5354.58f, 5.66f, 0.0f }, { -1531.81f, -5367.34f, 4.46f, 0.0f }, { -1516.96f, -5356.29f, 6.37f, 0.0f },
    { -1509.05f, -5333.04f, 5.52f, 0.0f }, { -1531.29f, -5315.33f, 7.24f, 0.0f }, { -1552.43f, -5298.37f, 9.10f, 0.0f }, { -1576.74f, -5285.85f, 8.21f, 0.0f },
    { -1585.99f, -5272.23f, 7.85f, 0.0f }, { -1561.39f, -5265.12f, 7.28f, 0.0f }, { -1526.95f, -5293.34f, 7.04f, 0.0f }, { -1513.42f, -5261.77f, 6.02f, 0.0f },
    { -1529.59f, -5251.99f, 5.54f, 0.0f }, { -1546.02f, -5244.10f, 5.90f, 0.0f }, { -1571.21f, -5227.31f, 2.97f, 0.0f }, { -1588.76f, -5226.84f, 2.73f, 0.0f },
    { -1592.73f, -5240.25f, 4.78f, 0.0f }, { -1587.37f, -5256.42f, 6.22f, 0.0f }, { -1558.64f, -5270.48f, 7.75f, 0.0f }, { -1550.73f, -5285.78f, 8.73f, 0.0f },
    { -1562.50f, -5319.79f, 8.16f, 0.0f }, { -1584.17f, -5326.92f, 7.52f, 0.0f }, { -1589.43f, -5312.10f, 7.56f, 0.0f }, { -1588.48f, -5282.40f, 7.87f, 0.0f },
    { -1631.59f, -5272.90f, 3.32f, 0.0f }, { -1633.12f, -5292.29f, 3.24f, 0.0f }, { -1606.47f, -5307.90f, 6.65f, 0.0f }, { -1603.61f, -5325.47f, 6.40f, 0.0f },
    { -1647.53f, -5337.80f, 0.97f, 0.0f }, { -1646.44f, -5353.68f, 1.36f, 0.0f }, { -1613.68f, -5353.11f, 4.67f, 0.0f },
};

float const SWIFTCLAW_PEN_RANGE     = 10.0f;     // from Notera / Kortin (MoP's)
float const SWIFTCLAW_CORRAL_RANGE  = 15.0f;     // from a corral's centre (ours: the ring of spikes round the fire)

// The two raptor corrals: the Bonfire 203031 in Notera's (guid 20313) and the pen marker Echo Isles Quest Bunny 240750 in Kortin's
Position const CorralCentres[] =
{
    { -1310.64f, -5451.78f, 14.68f, 0.0f },
    { -1260.58f, -5347.77f, 14.37f, 0.0f },
};
float const SWIFTCLAW_LEASH         = 200.0f;
float const SWIFTCLAW_RUN_OFF_DIST  = 10.0f;
uint32 const SWIFTCLAW_GONE_DELAY   = 5 * IN_MILLISECONDS;

bool HasOwnSwiftclaw(Player* player)
{
    GuidList* summons = player->GetSummonList(NPC_SWIFTCLAW);
    if (!summons)
        return false;

    for (ObjectGuid const& guid : *summons)
        if (Creature* swiftclaw = ObjectAccessor::GetCreature(*player, guid))
            if (swiftclaw->IsInWorld() && swiftclaw->IsAlive() && !swiftclaw->IsDespawn())
                return true;
    return false;
}

// His own Swiftclaw for a player with the quest in progress who has none
void SummonSwiftclaw(Player* player)
{
    if (!player || !player->IsInWorld() || !player->IsAlive())
        return;
    if (player->GetQuestStatus(QUEST_YOUNG_AND_VICIOUS) != QUEST_STATUS_INCOMPLETE || HasOwnSwiftclaw(player))
        return;

    SummonPropertiesEntry const* properties = sSummonPropertiesStore.LookupEntry(SUMMON_PROPERTIES_NAMED_RAPTOR);
    if (TempSummon* swiftclaw = player->GetMap()->SummonCreature(NPC_SWIFTCLAW, SwiftclawStartPos, properties, 0, player))
    {
        swiftclaw->SetCreatorGUID(player->GetGUID());
        TC_LOG_DEBUG("scripts", "Echo Isles: Swiftclaw 38002 summoned for player %u", player->GetGUIDLow());
    }
    else
        TC_LOG_ERROR("scripts", "Echo Isles: Swiftclaw 38002 could not be summoned for player %u", player->GetGUIDLow());
}
}

// 37969 - Kijara: a new Swiftclaw for a player on Young and Vicious who has lost his (ours, see above)
struct npc_echo_isles_kijara : public ScriptedAI
{
    npc_echo_isles_kijara(Creature* creature) : ScriptedAI(creature) { }

    void sGossipHello(Player* player) override
    {
        EchoIslesSwiftclaw::SummonSwiftclaw(player);
    }
};

// 38002 - Swiftclaw, the player's own raptor (see above)
struct npc_echo_isles_swiftclaw : public ScriptedAI
{
    npc_echo_isles_swiftclaw(Creature* creature) : ScriptedAI(creature) { }

    void IsSummonedBy(Unit* summoner) override
    {
        using namespace EchoIslesSwiftclaw;

        if (!summoner || summoner->GetTypeId() != TYPEID_PLAYER)
        {
            me->DespawnOrUnsummon();
            return;
        }

        _ownerGUID = summoner->GetGUID();
        me->SetReactState(REACT_PASSIVE);
        me->SetWalk(false);
        // His owner may watch from across the water: keep him lapping out of every player's grid too
        me->setActive(true);
        MoveToLapPoint(0);

        _events.Reset();
        _events.ScheduleEvent(EVENT_SWIFTCLAW_CHECK, 1000);
    }

    // Keeps this AI under the rider's charm: the charm itself hands the rider the steering
    void OnCharmed(bool /*apply*/) override { }
    void AttackStart(Unit* /*who*/) override { }
    void MoveInLineOfSight(Unit* /*who*/) override { }
    void EnterEvadeMode() override { }

    void SpellHit(Unit* caster, SpellInfo const* spell) override
    {
        using namespace EchoIslesSwiftclaw;

        if (!caster || !spell || spell->Id != SPELL_RAPTOR_ROPE || _ridden || _leaving)
            return;

        // Another player's rope (his own raptor is near): not this one
        Player* player = caster->ToPlayer();
        if (!player || player->GetGUID() != _ownerGUID || player->GetVehicle())
            return;

        if (player->IsMounted())
            player->RemoveAurasByType(SPELL_AURA_MOUNTED);

        player->CastSpell(me, SPELL_MOUNT_DUCALS_HORSE, true);
    }

    void PassengerBoarded(Unit* who, int8 seatId, bool apply) override
    {
        using namespace EchoIslesSwiftclaw;

        if (!who || who->GetTypeId() != TYPEID_PLAYER)
            return;

        Player* player = who->ToPlayer();
        if (apply)
        {
            // Only his player, and only in the steering seat (seat 1, 7347, where 48678 puts him): seat 0 (7346) neither steers nor
            // lets him leave. A server-side exit ignores the seat's exit flags.
            if (player->GetGUID() != _ownerGUID || seatId != SEAT_STEERING || _ridden)
            {
                player->AddDelayedEvent(100, [player]() -> void { player->ExitVehicle(); });
                return;
            }

            _ridden = true;
            player->KilledMonsterCredit(NPC_SWIFTCLAW_STATIC);
            TalkToPlayer(me, SAY_SWIFTCLAW_NOT_STOPPING, player);
            return;
        }

        if (player->GetGUID() != _ownerGUID || !_ridden || seatId != SEAT_STEERING)
            return;

        // Any dismount (the pen, the coast, death, logout, leave vehicle): he runs about and is gone
        _ridden = false;
        player->SetClientControl(player, true);
        RunOff();
    }

    void MovementInform(uint32 type, uint32 id) override
    {
        if (type != POINT_MOTION_TYPE || _ridden || _leaving)
            return;

        if (id >= 1 && id <= EchoIslesSwiftclaw::LAP_POINT_COUNT)
            MoveToLapPoint(id % EchoIslesSwiftclaw::LAP_POINT_COUNT);
    }

    void UpdateAI(uint32 diff) override
    {
        using namespace EchoIslesSwiftclaw;

        _events.Update(diff);
        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_SWIFTCLAW_CHECK:
                    if (!Check())
                        return;
                    _events.ScheduleEvent(EVENT_SWIFTCLAW_CHECK, 1000);
                    break;
                default:
                    break;
            }
        }
    }

private:
    Player* GetOwnerPlayer() const { return _ownerGUID.IsEmpty() ? nullptr : ObjectAccessor::GetPlayer(*me, _ownerGUID); }

    // Inside a corral ("ride inside the corral, you automatically dismount": Wowhead 24626 2010-12-02): within 15 yd of its centre,
    // or within 10 yd of its trainer as MoP had it (Legion's trainers stand about 20 yd from the centres)
    bool InPen() const
    {
        using namespace EchoIslesSwiftclaw;

        for (Position const& centre : CorralCentres)
            if (me->GetExactDist2d(centre.GetPositionX(), centre.GetPositionY()) <= SWIFTCLAW_CORRAL_RANGE)
                return true;

        return me->FindNearestCreature(NPC_NOTERA, SWIFTCLAW_PEN_RANGE) || me->FindNearestCreature(NPC_KORTIN, SWIFTCLAW_PEN_RANGE);
    }

    // index 0..34 = path point 1..35 (movement id = point)
    void MoveToLapPoint(uint32 index)
    {
        using namespace EchoIslesSwiftclaw;

        me->GetMotionMaster()->MovePoint(index + 1, SwiftclawLap[index]);
    }

    bool Check()
    {
        using namespace EchoIslesSwiftclaw;

        if (_leaving)
            return true;

        Player* owner = GetOwnerPlayer();
        if (!owner || !owner->IsInWorld() || owner->GetMapId() != me->GetMapId())
        {
            me->DespawnOrUnsummon();
            return false;
        }

        if (_ridden)
        {
            if (owner->GetVehicleBase() != me)
                return true;    // PassengerBoarded(false) follows

            // Quest abandoned on his back: set down, he runs off
            if (owner->GetQuestStatus(QUEST_YOUNG_AND_VICIOUS) != QUEST_STATUS_INCOMPLETE)
            {
                owner->ExitVehicle();
                return true;
            }

            uint32 const area = me->GetAreaId();
            if (InPen())
            {
                TC_LOG_DEBUG("scripts", "npc_echo_isles_swiftclaw: player %u rode Swiftclaw into the pen", owner->GetGUIDLow());
                owner->KilledMonsterCredit(NPC_SWIFTCLAW);
                owner->ExitVehicle();
            }
            else if (area == AREA_DARKSPEAR_STRAND || area == AREA_SENJIN_VILLAGE || area == AREA_DUROTAR || area == AREA_DUROTAR_6748)
            {
                TC_LOG_DEBUG("scripts", "npc_echo_isles_swiftclaw: player %u rode Swiftclaw onto the Durotar coast (area %u), thrown off", owner->GetGUIDLow(), area);
                owner->ExitVehicle();
            }
            return true;
        }

        // Free: gone once his player has no use for him
        if (!owner->IsAlive() || owner->GetQuestStatus(QUEST_YOUNG_AND_VICIOUS) != QUEST_STATUS_INCOMPLETE
            || !me->IsWithinDistInMap(owner, SWIFTCLAW_LEASH))
        {
            me->DespawnOrUnsummon();
            return false;
        }
        return true;
    }

    void RunOff()
    {
        using namespace EchoIslesSwiftclaw;

        if (_leaving)
            return;

        _leaving = true;
        _events.Reset();
        me->SetWalk(false);
        me->GetMotionMaster()->Clear(false);
        me->GetMotionMaster()->MoveRandom(SWIFTCLAW_RUN_OFF_DIST);
        me->DespawnOrUnsummon(SWIFTCLAW_GONE_DELAY);
    }

    ObjectGuid _ownerGUID;
    EventMap _events;
    bool _ridden = false;
    bool _leaving = false;
};

/*######
## player_echo_isles_rides: quest hooks of this file that no creature hook catches (party-shared accepts reach no creature hook)
## - Zuni's cave greeting is forgotten when a cave quest is abandoned away from the cave and neither is in progress any more, where
##   the aura's removal does not run. (Handing one in needs no hook: a handed-in quest is never in progress again.)
## - Breaking the Line taken beside Jornun (from the Hold's Tortunga): Jornun tells the player to say when he is ready (MoP: Tortunga's
##   SmartAI sent Jornun a data; here one hook for both quest-giver spawns: the Spitescale Tortunga has no Jornun near).
## - Young and Vicious taken: the player's own Swiftclaw (MoP: Kijara's SmartAI on quest accept).
######*/
class player_echo_isles_rides : public PlayerScript
{
public:
    player_echo_isles_rides() : PlayerScript("player_echo_isles_rides") { }

    void OnQuestAccept(Player* player, Quest const* quest) override
    {
        if (!player || !quest || !player->IsInWorld())
            return;

        if (quest->GetQuestId() == EchoIslesThrasherRide::QUEST_BREAKING_THE_LINE)
            if (Creature* jornun = EchoIslesThrasherRide::FindVisibleJornun(player))
                TalkToPlayer(jornun, EchoIslesThrasherRide::SAY_JORNUN_READY, player);

        if (quest->GetQuestId() == EchoIslesSwiftclaw::QUEST_YOUNG_AND_VICIOUS)
            EchoIslesSwiftclaw::SummonSwiftclaw(player);
    }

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
    RegisterCreatureAI(npc_echo_isles_jornun);
    RegisterCreatureAI(npc_echo_isles_bloodtalon_thrasher);
    RegisterCreatureAI(npc_echo_isles_kijara);
    RegisterCreatureAI(npc_echo_isles_swiftclaw);
    new player_echo_isles_rides();
}
