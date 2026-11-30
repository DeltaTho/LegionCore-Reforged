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

#include "ScriptMgr.h"
#include "ScriptedCreature.h"
#include "ScriptedGossip.h"
// K1 (Mulgore port): Camp Narache events, War Dance, Rite of the Winds
#include "Player.h"
#include "SmartAI.h"
#include "TemporarySummon.h"
#include "ObjectAccessor.h"
#include "Group.h"
#include "SpellScript.h"
#include <mutex>
#include <set>

/*######
# npc_skorn_whitecloud
######*/

#define GOSSIP_SW "Tell me a story, Skorn."

class npc_skorn_whitecloud : public CreatureScript
{
public:
    npc_skorn_whitecloud() : CreatureScript("npc_skorn_whitecloud") {}

    bool OnGossipSelect(Player* player, Creature* creature, uint32 /*sender*/, uint32 action)
    {
        player->PlayerTalkClass->ClearMenus();
        if (action == GOSSIP_ACTION_INFO_DEF)
            player->SEND_GOSSIP_MENU(523, creature->GetGUID());

        return true;
    }

    bool OnGossipHello(Player* player, Creature* creature)
    {
        if (creature->isQuestGiver())
            player->PrepareQuestMenu(creature->GetGUID());

        if (!player->GetQuestRewardStatus(770))
            player->ADD_GOSSIP_ITEM(GossipOptionNpc::None, GOSSIP_SW, GOSSIP_SENDER_MAIN, GOSSIP_ACTION_INFO_DEF);

        player->SEND_GOSSIP_MENU(522, creature->GetGUID());

        return true;
    }

};

/*######
# K2 (Mulgore port, scope B/D events): Kyle the Frenzied, Agitated Earth Spirits, Krang Stonehoof's sparring show
######*/

#include "GameObject.h"
#include "MotionMaster.h"
#include "ObjectAccessor.h"
#include "Player.h"
#include "SpellInfo.h"
#include <set>

/*#####
# npc_kyle_frenzied
######*/

enum KyleFrenzied
{
    SAY_KYLE_SEE_LUNCH          = 0,    // creature_text 23616 group 0 (broadcast text 22068)
    SAY_KYLE_EAT_LUNCH          = 1,    // creature_text 23616 group 1 (22069)
    SAY_KYLE_DANCE              = 2,    // creature_text 23616 group 2 (22070): Talk reads the guid's entry, 23616, after
                                        // UpdateEntry too; the sender name is Kyle the Friendly's

    SPELL_LUNCH_FOR_KYLE        = 42222,
    NPC_KYLE_FRENZIED           = 23616,
    NPC_KYLE_FRIENDLY           = 23622,
    GO_KYLES_LUNCH              = 186265,

    POINT_KYLE_LUNCH            = 1,

    EVENT_KYLE_GO_TO_LUNCH      = 1,
    EVENT_KYLE_LUNCH_TIMEOUT,
    EVENT_KYLE_EAT,
    EVENT_KYLE_FRIENDLY,
    EVENT_KYLE_DANCE,
    EVENT_KYLE_FRENZIED_AGAIN
};

// Kyle's Gone Missing! (11129). Tender Strider Meat casts Lunch for Kyle (42222): effect 0 hits Kyle the Frenzied within 30 yd
// (condition 13 allows 23616 only; with none in range Spell::SelectImplicitNearbyTargets fails the cast and the meat is kept),
// effect 1 drops a Kyle's Lunch (186265) at the feeder's feet for 60 s, a wild object with no owner.
// What the player sees (TDB 4.4.2 = 12.1.0 smart_scripts 23616 / 2361600 / 2362200, broadcast texts 22068-22070; Wowhead
// 2007-06-21, 2007-10-11, 2008-07-24): Kyle stops, howls in delight (oneshot 393), 5 s later runs to the closest lunch within
// 50 yd, eats it (state 69), 4 s later is Kyle the Friendly, 5 s later thanks you with a special dance (state 400) and the
// quest completes; 30 s later he is Kyle the Frenzied again and runs his loop round Bloodhoof (waypoint path of spawn 94281).
// Ours (as MoP): he stops beside the meat, not on it; 15 s to reach it, then he eats where he
// is; the eaten lunch is taken away; the credit goes to every living player within 40 yd who fed him during the event or
// stands within 10 yd (TDB: within 10 yd); the way back is the same creature turning back into 23616 where he danced and
// running on to the node he was heading for (TDB despawns the Friendly and respawns the Frenzied at his spawn).
// Legion runtime: Unit::PauseMovement / ResumeMovement on the idle slot hold the waypoint generator without replacing it
// (MotionMaster::MoveIdle would replace it for good). A point move above it ends with MovementExpired(reset), which resets
// the waypoint generator (clearing the pause) after MovementInform: the pause is put back in the same tick's UpdateAI
// (Unit::Update moves, then Creature::Update runs the AI). Every UpdateEntry resets the default movement type to the
// template's (Creature::InitEntry): the spawn's is put back, so a respawn or InitDefault rebuilds the path.
struct npc_kyle_frenzied : public ScriptedAI
{
    explicit npc_kyle_frenzied(Creature* creature) : ScriptedAI(creature), _eventActive(false), _holdAfterMove(false), _atLunch(false) { }

    void Reset() override
    {
        bool const wasActive = _eventActive;
        _events.Reset();
        _feeders.clear();
        _lunchGUID.Clear();
        _eventActive = false;
        _holdAfterMove = false;
        _atLunch = false;

        me->SetUInt32Value(UNIT_FIELD_EMOTE_STATE, EMOTE_ONESHOT_NONE);
        if (me->GetEntry() == NPC_KYLE_FRIENDLY)
            me->UpdateEntry(NPC_KYLE_FRENZIED);

        // Creature::Respawn reverts the entry (InitEntry: the template's movement type, 0) and then calls InitDefault and this
        // Reset: put back the spawn's type (2, his path) and rebuild the default generator. Also after an event cut short.
        if (RestoreSpawnMovementType() || wasActive)
        {
            me->GetMotionMaster()->Clear(false);
            me->GetMotionMaster()->InitDefault();
        }
    }

    void SpellHit(Unit* caster, SpellInfo const* spell) override
    {
        if (spell->Id != SPELL_LUNCH_FOR_KYLE || !caster || !caster->IsPlayer() || me->GetEntry() != NPC_KYLE_FRENZIED)
            return;

        _feeders.insert(caster->GetGUID());

        if (_eventActive)
            return;

        _eventActive = true;
        Hold();
        me->SetFacingToObject(caster);
        Talk(SAY_KYLE_SEE_LUNCH);
        me->HandleEmoteCommand(EMOTE_ONESHOT_CREATURE_SPECIAL);
        _events.ScheduleEvent(EVENT_KYLE_GO_TO_LUNCH, 5000);
    }

    void MovementInform(uint32 type, uint32 pointId) override
    {
        if (type != POINT_MOTION_TYPE || pointId != POINT_KYLE_LUNCH || !_eventActive)
            return;

        // Called from the point generator's Finalize; the waypoint generator below is reset (and set off) right after
        _holdAfterMove = true;
        if (_atLunch)
            return;
        _atLunch = true;
        _events.CancelEvent(EVENT_KYLE_LUNCH_TIMEOUT);
        _events.ScheduleEvent(EVENT_KYLE_EAT, 1);
    }

    void UpdateAI(uint32 diff) override
    {
        if (!_eventActive)
            return;

        if (_holdAfterMove)
        {
            _holdAfterMove = false;
            Hold();
        }

        _events.Update(diff);

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_KYLE_GO_TO_LUNCH:
                {
                    GameObject* lunch = FindLunch();
                    if (!lunch)
                    {
                        ResumePath();
                        return;
                    }

                    _lunchGUID = lunch->GetGUID();
                    float x, y, z;
                    lunch->GetNearPoint(me, x, y, z, me->GetObjectSize(), 0.5f, lunch->GetAngle(me));
                    me->SetWalk(false);
                    me->GetMotionMaster()->MovePoint(POINT_KYLE_LUNCH, x, y, z);
                    _events.ScheduleEvent(EVENT_KYLE_LUNCH_TIMEOUT, 15000);
                    break;
                }
                case EVENT_KYLE_LUNCH_TIMEOUT:
                    // Stuck on the way: eat where he is. A non-reset expire leaves the paused waypoint generator paused
                    if (me->GetMotionMaster()->GetCurrentMovementGeneratorType() == POINT_MOTION_TYPE)
                        me->GetMotionMaster()->MovementExpired(false);
                    Hold();
                    if (!_atLunch)
                    {
                        _atLunch = true;
                        _events.ScheduleEvent(EVENT_KYLE_EAT, 1);
                    }
                    break;
                case EVENT_KYLE_EAT:
                    if (GameObject* lunch = ObjectAccessor::GetGameObject(*me, _lunchGUID))
                        me->SetFacingToObject(lunch);
                    Talk(SAY_KYLE_EAT_LUNCH);
                    me->SetUInt32Value(UNIT_FIELD_EMOTE_STATE, EMOTE_STATE_USE_STANDING);
                    _events.ScheduleEvent(EVENT_KYLE_FRIENDLY, 4000);
                    break;
                case EVENT_KYLE_FRIENDLY:
                    // The lunch is eaten: take it away, or a feeding in the next minute sends him back to it
                    if (GameObject* lunch = ObjectAccessor::GetGameObject(*me, _lunchGUID))
                        if (!lunch->GetDBTableGUIDLow())
                            lunch->Delete();
                    _lunchGUID.Clear();
                    me->SetUInt32Value(UNIT_FIELD_EMOTE_STATE, EMOTE_ONESHOT_NONE);
                    me->UpdateEntry(NPC_KYLE_FRIENDLY);
                    RestoreSpawnMovementType();
                    _events.ScheduleEvent(EVENT_KYLE_DANCE, 5000);
                    break;
                case EVENT_KYLE_DANCE:
                    Talk(SAY_KYLE_DANCE);
                    me->SetUInt32Value(UNIT_FIELD_EMOTE_STATE, EMOTE_STATE_DANCESPECIAL);
                    GiveCredit();
                    _events.ScheduleEvent(EVENT_KYLE_FRENZIED_AGAIN, 30000);
                    break;
                case EVENT_KYLE_FRENZIED_AGAIN:
                    me->SetUInt32Value(UNIT_FIELD_EMOTE_STATE, EMOTE_ONESHOT_NONE);
                    me->UpdateEntry(NPC_KYLE_FRENZIED);
                    RestoreSpawnMovementType();
                    ResumePath();
                    return;
                default:
                    break;
            }
        }
    }

private:
    // Holds the default (waypoint) generator where he stands; never MoveIdle, which would replace it
    void Hold()
    {
        me->PauseMovement(0, MOTION_SLOT_IDLE);
        me->StopMoving();
    }

    // The closest summoned lunch within 50 yd (TDB); a 186265 spawned from the DB would be nobody's meat (Legion spawns none)
    GameObject* FindLunch() const
    {
        std::list<GameObject*> lunches;
        me->GetGameObjectListWithEntryInGrid(lunches, GO_KYLES_LUNCH, 50.0f);

        GameObject* closest = nullptr;
        for (GameObject* lunch : lunches)
            if (!lunch->GetDBTableGUIDLow() && lunch->isSpawned()
                && (!closest || me->GetExactDist2dSq(lunch) < me->GetExactDist2dSq(closest)))
                closest = lunch;

        return closest;
    }

    // KilledMonsterCredit counts only for a player whose log holds the objective (11129: 1 x 23616)
    void GiveCredit()
    {
        std::list<Player*> players;
        me->GetPlayerListInGrid(players, 40.0f);
        for (Player* player : players)
        {
            if (!player->IsAlive())
                continue;

            if (_feeders.count(player->GetGUID()) || me->IsWithinDist(player, 10.0f))
                player->KilledMonsterCredit(NPC_KYLE_FRENZIED);
        }
    }

    // True when it had to be put back (an UpdateEntry left the template's)
    bool RestoreSpawnMovementType()
    {
        CreatureData const* data = me->GetCreatureData();
        if (!data || me->GetDefaultMovementType() == MovementGeneratorType(data->movementType))
            return false;

        me->SetDefaultMovementType(MovementGeneratorType(data->movementType));
        return true;
    }

    // After the dance, or with nothing to eat: on along his path, to the node he was heading for
    void ResumePath()
    {
        _events.Reset();
        _feeders.clear();
        _lunchGUID.Clear();
        _eventActive = false;
        _holdAfterMove = false;
        _atLunch = false;
        me->SetUInt32Value(UNIT_FIELD_EMOTE_STATE, EMOTE_ONESHOT_NONE);

        // A point move still running would sit above the path
        if (me->GetMotionMaster()->GetCurrentMovementGeneratorType() == POINT_MOTION_TYPE)
            me->GetMotionMaster()->MovementExpired(false);

        if (me->GetMotionMaster()->GetMotionSlotType(MOTION_SLOT_IDLE) == WAYPOINT_MOTION_TYPE)
            me->ResumeMovement(0, MOTION_SLOT_IDLE);
        else
        {
            // Not on his path (the spawn's movement type was changed): rebuild the default generator
            me->GetMotionMaster()->Clear(false);
            me->GetMotionMaster()->InitDefault();
        }
    }

    EventMap _events;
    std::set<ObjectGuid> _feeders;
    ObjectGuid _lunchGUID;
    bool _eventActive;
    bool _holdAfterMove;
    bool _atLunch;      // the eating is scheduled (arrival and the timeout can meet in one tick)
};

/*######
# K2 block end
######*/

/*######
## K1 (Mulgore port, 2026-11-30): Camp Narache and Mulgore events
######*/

enum LastRitesFirstRites
{
    QUEST_LAST_RITES_FIRST_RITES    = 24861,
    NPC_OFFERING_CREDIT_BUNNY       = 38438
};

// 71898 - Funeral Offering (the Water Pitcher 50465, Last Rites, First Rites)
// Sourced: the objective "Offering Placed" (quest_objectives 263191, Mulgore Offering Credit Bunny 38438) and the comments
// ("Simply use the pitcher near the funeral stand", Wowhead 2010-11-23 [+9]). The cast already needs the grave's spell focus
// (focus 1647: object 301041, 20 yd), so a cast that goes off is an offering placed at the grave: credit the caster.
// Effect 0 summons the offering jug 202138; effect 1 is a dummy on TARGET_UNIT_NEARBY_ENTRY with the 7.3.5 range of 10 yd and no
// conditions, which takes the nearest unit, the caster himself (Spell::SelectImplicitNearbyTargets, SearchNearbyTarget), so
// it never fails the cast and gives nothing. A condition on the credit bunny would fail every cast made 10-20 yd from the grave.
// Ours (MoP): the mechanism. Chief Hawkwind's eulogy still credits too (TDB 12.1 = 4.4.2 actionlist 298100), but a second
// player accepting within its 22 s restarts the list with himself as invoker, so the first player's only credit was lost.
class spell_mulgore_funeral_offering : public SpellScript
{
    PrepareSpellScript(spell_mulgore_funeral_offering);

    void HandleAfterCast()
    {
        Player* player = GetCaster() ? GetCaster()->ToPlayer() : nullptr;
        if (player && player->GetQuestStatus(QUEST_LAST_RITES_FIRST_RITES) == QUEST_STATUS_INCOMPLETE)
            player->KilledMonsterCredit(NPC_OFFERING_CREDIT_BUNNY);
    }

    void Register() override
    {
        AfterCast += SpellCastFn(spell_mulgore_funeral_offering::HandleAfterCast);
    }
};

// 36942 Fledgling Brave, 36943 Bristleback Invader (Rite of Strength 14452, Camp Narache)
// Sourced: TDB 12.1 creature_template_sparring 36942 85 / 36943 85: the braves and invaders brawl around Grull and never finish
// each other; NPC damage stops at 85 % health, players' damage does not (36943 is the quest's kill objective through KillCredit
// 2952). Both entries keep their SmartAI rows (Legion's 36942 ranged-fighter set + the TDB Shoot Gun row, 36943 = TDB): this AI
// is SmartAI with a cap in DamageTaken. Not SET_INVINCIBILITY_HP_LEVEL: SmartAI::DamageTaken applies it to players too.
// Damage arrives in the attacker's scale of the victim's health (Unit::DealDamage uses GetHealth(attacker)), so the cap is
// computed in that scale.
struct npc_camp_narache_sparring : public SmartAI
{
    explicit npc_camp_narache_sparring(Creature* creature) : SmartAI(creature) { }

    void DamageTaken(Unit* attacker, uint32& damage, DamageEffectType dmgType) override
    {
        SmartAI::DamageTaken(attacker, damage, dmgType);

        if (!damage || !attacker || attacker == me || attacker->GetCharmerOrOwnerPlayerOrPlayerItself())
            return;

        uint64 const health = me->GetHealth(attacker);
        uint64 const floor = me->CountPctFromMaxHealth(SparringHealthPct, attacker);
        if (health <= floor)
            damage = 0;
        else if (damage > health - floor)
            damage = uint32(health - floor);
    }

private:
    static int32 const SparringHealthPct = 85;
};

enum RiteOfTheWinds
{
    QUEST_RITE_OF_THE_WINDS     = 24215,
    NPC_EAGLE_SPIRIT            = 36790
};

// The Eagle Spirit's last waypoint (Legion's waypoints 36790 point 6), 4.5 yd from Ahmo Thunderhorn (spawn 93439) in Bloodhoof,
// facing him
Position const EagleSpiritLanding = { -2337.18f, -395.682f, -8.1339f, 0.62f };

static std::mutex EagleSpiritLock;
static std::set<ObjectGuid> EagleSpiritSetDowns;    // logged out on an Eagle Spirit: set down at the next login

// Rite of the Winds (24215): a logout (or a shutdown's) during the Eagle Spirit's flight from Fargaze Mesa to Bloodhoof.
// WorldSession::LogoutPlayer saves the player before the vehicle exit, so the saved position is the passenger's spot in the air
// (Legion's path runs at z 203-34 until its last point), and nothing at login puts a player who is not on a taxi back on the ground: he would
// log in up there on foot and fall to his death. Ours (MoP, in the form of player_durotar_watershed_telescope):
// decided at logout on the map thread, where the vehicle is known; applied with Relocate in OnLoadFromDB (world thread: only the
// player and the set are touched), before the client is told where he is. A flight cut by a server stop or crash leaves no
// record: at login, a player on map 1 within the flight's box (x -2960..-2320, y -560..-20: Dyami's mesa top to Bloodhoof and the
// swing out to y -451, with a margin), with Rite of the Winds in the log, on foot (no vehicle, flight, mount, flying, fly or hover
// aura), more than 4 yd above the ground or water under him, is set down at the landing. OnLogin runs on the world thread: the
// check is queued on the player (Unit::AddDelayedEvent) and runs in Player::Update on the map thread.
class player_mulgore_rite_of_the_winds : public PlayerScript
{
public:
    player_mulgore_rite_of_the_winds() : PlayerScript("player_mulgore_rite_of_the_winds") { }

    void OnLogout(Player* player) override
    {
        Unit* base = player->GetVehicleBase();
        if (!base || base->GetTypeId() != TYPEID_UNIT || base->GetEntry() != NPC_EAGLE_SPIRIT || player->GetMapId() != 1)
            return;

        std::lock_guard<std::mutex> guard(EagleSpiritLock);
        EagleSpiritSetDowns.insert(player->GetGUID());
    }

    void OnLoadFromDB(Player* player) override
    {
        bool recorded;
        {
            std::lock_guard<std::mutex> guard(EagleSpiritLock);
            recorded = EagleSpiritSetDowns.erase(player->GetGUID()) != 0;
        }

        if (!recorded || player->GetMapId() != 1)
            return;

        TC_LOG_DEBUG("scripts", "player_mulgore_rite_of_the_winds: %s logged out on an Eagle Spirit at %.1f %.1f %.1f, setting them down in Bloodhoof",
            player->GetName(), player->GetPositionX(), player->GetPositionY(), player->GetPositionZ());
        player->Relocate(EagleSpiritLanding.GetPositionX(), EagleSpiritLanding.GetPositionY(), EagleSpiritLanding.GetPositionZ(),
            EagleSpiritLanding.GetOrientation());
        player->SetFallInformation(0, EagleSpiritLanding.GetPositionZ());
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
            if (!player->IsInWorld() || player->IsBeingTeleported() || !MayBeEagleLeftover(player))
                return;

            float const below = player->GetMap()->GetWaterOrGroundLevel(player->GetPhases(), player->GetPositionX(), player->GetPositionY(),
                player->GetPositionZ());
            if (player->GetPositionZ() - below <= 4.0f)
                return;

            TC_LOG_DEBUG("scripts", "player_mulgore_rite_of_the_winds: %s logged in over Mulgore at %.1f %.1f %.1f (ground %.1f), setting them down in Bloodhoof",
                player->GetName(), player->GetPositionX(), player->GetPositionY(), player->GetPositionZ(), below);
            player->SetFallInformation(0, EagleSpiritLanding.GetPositionZ());
            player->NearTeleportTo(EagleSpiritLanding);
        });
    }

private:
    static bool MayBeEagleLeftover(Player* player)
    {
        QuestStatus const status = player->GetQuestStatus(QUEST_RITE_OF_THE_WINDS);
        if (status != QUEST_STATUS_INCOMPLETE && status != QUEST_STATUS_COMPLETE)
            return false;

        return player->GetMapId() == 1 && player->GetPositionX() > -2960.0f && player->GetPositionX() < -2320.0f
            && player->GetPositionY() > -560.0f && player->GetPositionY() < -20.0f
            && !player->GetVehicle() && !player->isInFlight() && !player->IsMounted() && !player->IsFlying()
            && !player->HasAuraType(SPELL_AURA_FLY) && !player->HasAuraType(SPELL_AURA_MOD_INCREASE_MOUNTED_FLIGHT_SPEED)
            && !player->HasAuraType(SPELL_AURA_HOVER);
    }
};

/*######
## War Dance (24540): Orno Grimtotem 36931, Baine Bloodhoof 37058, Grimtotem Ambusher 37062
######*/

// What the player should see (Wowhead 24540 comment 2010-11-24 [+40] with the full script, wiki "War Dance", Orno comments
// 2010-11-26 [+8] and 2011-02-11 [+16]): Orno, a level 10 elite, is fought down to below 800 of his 990 health; he says "I've had
// enough of this!", stops fighting and stands red but unattackable; Baine runs in: "So have I, Grimtotem."; Orno shouts "GET HIM!"
// and two Grimtotem Ambushers spring up behind Baine and swing at him (players may kill them, but need not); Orno taunts ("You will
// die in shame..."), Baine answers with his two voiced lines and war-stomps - the ambushers still standing are knocked back and
// die - then charges Orno, knocking him back to 1 health; "This isn't over, Baine..." / "It is for you." and one blow kills Orno;
// Baine's two closing lines, then he walks off and is gone. Alliance players see the same scene; Baine is red to them but cannot be
// attacked. Broadcast texts 36893-36917 / 42893-42894 (creature_text 36931 groups 0-3, 37058 groups 0-5).
// Sourced: the threshold (about 80 %), the line order and speakers, who fights whom, War Stomp killing the ambushers, the charge to
// 1 hp, the final blow, Baine leaving, red but unattackable. Spells: War Stomp 69847 (SRC_AREA_ENTRY knock back; condition 13/1 ->
// 37062 only), War Harness 69756; "Grimtotem Ambush!" 69827 / 69834 summon 37062 at Baine's back / back right (on Baine's template
// spell list with Difficulties, never cast in the open world: the summons are made here at those spots).
// Ours (MoP): every timing, Baine's entry point, where he stops (8 yd from Orno, wherever Orno gave up), the
// ambushers' swings being emotes (an NPC entering combat loses IMMUNE_TO_PC in Unit::SetInCombatState, Unit.cpp ~15017), the charge
// done as a charge move + knock back + 1 hp instead of Charge 69879 (it needs both units NPC-attackable and puts Baine in combat),
// the 120 s failsafe, the credit (when Orno gives up, to every player on his threat list and his tapper, and their groups), Orno back
// 60 s after his death.
// Legion: health and damage are compared in the attacker's scale (Orno scales 4-20; Unit::DealDamage subtracts from
// GetHealth(attacker)). The scene's actors are active objects while it plays (a cell beyond ~90 yd of every player stops updating).
// Baine's kill of Orno also gives his tapper the kill's XP and loot (Unit::Kill rewards the loot recipient; any player damage is
// enough in this core); the objective (count 1) was credited at the give-up.
enum WarDance
{
    NPC_ORNO_GRIMTOTEM          = 36931,
    NPC_WAR_DANCE_BAINE         = 37058,
    NPC_GRIMTOTEM_AMBUSHER      = 37062,

    SPELL_BLOODY_STRIKE         = 77558,
    SPELL_WAR_HARNESS           = 69756,
    SPELL_BAINE_WAR_STOMP       = 69847,

    // creature_text groups (broadcast text ids)
    SAY_ORNO_ENOUGH             = 0,        // 36893
    SAY_ORNO_GET_HIM            = 1,        // 36896
    SAY_ORNO_SHAME              = 2,        // 36899
    SAY_ORNO_NOT_OVER           = 3,        // 36917

    SAY_BAINE_SO_HAVE_I         = 0,        // 36894
    SAY_BAINE_COWARDS_POISON    = 1,        // 36900
    SAY_BAINE_WHAT_CHANCE       = 2,        // 36901
    SAY_BAINE_IT_IS_FOR_YOU     = 3,        // 36916
    SAY_BAINE_DONE_HERE         = 4,        // 42893
    SAY_BAINE_MEET_AGAIN        = 5,        // 42894

    POINT_BAINE_ARRIVE          = 1,
    POINT_BAINE_CHARGE          = 2,
    POINT_BAINE_STRIKE          = 3,
    POINT_BAINE_LEAVE           = 4,
    POINT_AMBUSHER_ENGAGE       = 1,

    // Orno
    EVENT_ORNO_BLOODY_STRIKE    = 1,
    EVENT_ORNO_SUMMON_BAINE,
    EVENT_ORNO_CHECK_BAINE,
    EVENT_ORNO_SCENE_TIMEOUT,

    // Baine
    EVENT_BAINE_ARRIVE_FALLBACK = 1,
    EVENT_BAINE_SO_HAVE_I,
    EVENT_BAINE_GET_HIM,
    EVENT_BAINE_SHAME,
    EVENT_BAINE_COWARDS_POISON,
    EVENT_BAINE_WHAT_CHANCE,
    EVENT_BAINE_KILL_AMBUSHERS,
    EVENT_BAINE_CHARGE,
    EVENT_BAINE_CHARGE_HIT,
    EVENT_BAINE_NOT_OVER,
    EVENT_BAINE_IT_IS_FOR_YOU,
    EVENT_BAINE_FINAL_BLOW,
    EVENT_BAINE_DONE_HERE,
    EVENT_BAINE_MEET_AGAIN,
    EVENT_BAINE_LEAVE
};

uint32 const WarDanceSceneFlags = UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC;

// Baine's arrival spot, on the path up from the pass 31 yd west of Orno's spawn (MoP's; on the terrain, extracted map 1: 52.96)
Position const BaineEntryPoint = { -626.309f, 207.384f, 53.1094f, 5.6f };

// Orno: an ordinary elite (Bloody Strike, TDB 4.4.2 / 12.1.0 SmartAI 36931 = Legion's row) until the threshold, then out of every
// fight, passive, IMMUNE_TO_PC | IMMUNE_TO_NPC and without regeneration until Baine kills him; one scene at a time (the state is his)
struct npc_orno_grimtotem : public ScriptedAI
{
    explicit npc_orno_grimtotem(Creature* creature) : ScriptedAI(creature), summons(creature) { }

    void Reset() override
    {
        events.Reset();
        summons.DespawnAll();
        inScene = false;
        scenePending = false;
        baineGUID.Clear();
        me->RemoveFlag(UNIT_FIELD_FLAGS, WarDanceSceneFlags);
        me->SetReactState(REACT_AGGRESSIVE);
        me->setRegeneratingHealth(true);
        if (madeActive)
        {
            me->setActive(false);
            madeActive = false;
        }
        // Back 60 s after a death (ours): corpse 30 s (Baine's closing lines take about 15 s) + 30 s, instead of the spawn's 120 s
        // plus the open world's 120 s corpse
        me->SetCorpseDelay(30);
        me->SetRespawnDelay(30);
    }

    void EnterCombat(Unit* /*who*/) override
    {
        events.ScheduleEvent(EVENT_ORNO_BLOODY_STRIKE, urand(2000, 4500));
    }

    // Nothing but Baine's script ends him while he waits. A blow that kills him from above the threshold (a high-level player) is
    // an ordinary kill and credits the objective through the kill itself
    void DamageTaken(Unit* attacker, uint32& damage, DamageEffectType /*dmgType*/) override
    {
        if (inScene || scenePending)
        {
            damage = 0;
            return;
        }

        int64 const health = int64(me->GetHealth(attacker));
        if (int64(damage) < health && health - int64(damage) < int64(me->CountPctFromMaxHealth(80, attacker)))
            scenePending = true;    // the fight is stopped in the next UpdateAI, not inside Unit::DealDamage
    }

    void AttackStart(Unit* who) override
    {
        if (!inScene && !scenePending)
            ScriptedAI::AttackStart(who);
    }

    void MoveInLineOfSight(Unit* who) override
    {
        if (!inScene && !scenePending)
            ScriptedAI::MoveInLineOfSight(who);
    }

    // During the scene Orno neither evades nor resets: he waits for Baine (EnterEvadeMode calls Reset in this core)
    void EnterEvadeMode() override
    {
        if (inScene || scenePending)
            return;

        ScriptedAI::EnterEvadeMode();
    }

    void JustSummoned(Creature* summon) override
    {
        summons.Summon(summon);
    }

    void SummonedCreatureDespawn(Creature* summon) override
    {
        summons.Despawn(summon);
    }

    void JustDied(Unit* /*killer*/) override
    {
        // Baine stays for his closing lines and leaves by himself
        events.Reset();
        inScene = false;
        scenePending = false;
    }

    void UpdateAI(uint32 diff) override
    {
        if (scenePending)
        {
            StartScene();
            return;
        }

        if (inScene)
        {
            UpdateScene(diff);
            return;
        }

        if (!UpdateVictim())
            return;

        events.Update(diff);

        if (me->HasUnitState(UNIT_STATE_CASTING))
            return;

        while (uint32 eventId = events.ExecuteEvent())
        {
            if (eventId == EVENT_ORNO_BLOODY_STRIKE)
            {
                DoCastVictim(SPELL_BLOODY_STRIKE);
                events.ScheduleEvent(EVENT_ORNO_BLOODY_STRIKE, urand(19000, 25000));
            }
        }

        DoMeleeAttackIfReady();
    }

private:
    void StartScene()
    {
        scenePending = false;
        inScene = true;

        CreditAttackers();

        me->InterruptNonMeleeSpells(false);
        me->RemoveAllAuras();               // the players' dots and snares; Orno has no addon auras
        me->SetReactState(REACT_PASSIVE);
        me->SetFlag(UNIT_FIELD_FLAGS, WarDanceSceneFlags);
        me->setRegeneratingHealth(false);
        if (!me->isActiveObject())
        {
            me->setActive(true);
            madeActive = true;
        }
        LeaveFight();

        Talk(SAY_ORNO_ENOUGH);

        events.Reset();
        events.ScheduleEvent(EVENT_ORNO_SUMMON_BAINE, 2500);
        events.ScheduleEvent(EVENT_ORNO_SCENE_TIMEOUT, 120000);
    }

    // Credit when Orno gives up (the 2010 script: Baine finishes him "for you"): every player on his threat list or tapping him, and
    // the members of their groups in this map at group reward distance of Orno (alive, or dead with the body not released), each
    // credited directly with KilledMonsterCredit. Not Player::RewardPlayerAndGroupAtEvent: its TalkedToCreature credits the kill
    // objective of a player who has the quest and then returns before the group loop (Player.cpp ~32245-32272), so his group
    // members were never reached. A second credit for a player already credited does nothing (objective count 1)
    void CreditAttackers()
    {
        std::set<Player*> attackers;
        for (HostileReference* ref : me->getThreatManager().getThreatList())
            if (Unit* victim = ref->getTarget())
                if (Player* player = victim->GetCharmerOrOwnerPlayerOrPlayerItself())
                    attackers.insert(player);

        if (Player* tapper = me->GetLootRecipient())
            attackers.insert(tapper);

        std::set<Player*> credited;
        for (Player* player : attackers)
        {
            if (!player->IsInWorld() || !player->IsInMap(me))
                continue;

            credited.insert(player);
            if (Group* group = player->GetGroup())
            {
                Creature* orno = me;
                group->ForEachMemberInMap(me->GetMap(), [orno, &credited](Player* member)
                {
                    if (member->IsInWorld() && member->IsAtGroupRewardDistance(orno) && (member->IsAlive() || !member->GetCorpse()))
                        credited.insert(member);
                });
            }
        }

        for (Player* player : credited)
            player->KilledMonsterCredit(NPC_ORNO_GRIMTOTEM, me->GetGUID());
    }

    // Out of every fight with nothing that could pull him back: no threat, no combat, no chase
    void LeaveFight()
    {
        me->DeleteThreatList();
        me->CombatStop(true);
        if (me->GetMotionMaster()->GetCurrentMovementGeneratorType() == CHASE_MOTION_TYPE)
        {
            me->GetMotionMaster()->Clear();
            me->GetMotionMaster()->MoveIdle();
            me->StopMoving();
        }
    }

    void UpdateScene(uint32 diff)
    {
        // A missile or a dot already on its way can still start a fight (Spell::DoAllEffectOnTarget -> CombatStart), and entering
        // combat drops IMMUNE_TO_PC (Unit::SetInCombatState): undo both at once
        if (me->isInCombat() || me->getVictim())
            LeaveFight();
        if ((me->GetUInt32Value(UNIT_FIELD_FLAGS) & WarDanceSceneFlags) != WarDanceSceneFlags)
            me->SetFlag(UNIT_FIELD_FLAGS, WarDanceSceneFlags);

        events.Update(diff);

        while (uint32 eventId = events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_ORNO_SUMMON_BAINE:
                {
                    // From the pass; if Orno gave up far from his spot, 20 yd from him on that side
                    Position pos = BaineEntryPoint;
                    if (me->GetExactDist2d(&BaineEntryPoint) > 50.0f)
                    {
                        float x, y, z;
                        me->GetNearPoint(me, x, y, z, 0.0f, 20.0f, me->GetAngle(&BaineEntryPoint));
                        pos.Relocate(x, y, z);
                    }
                    pos.SetOrientation(pos.GetAngle(me));
                    if (Creature* baine = me->SummonCreature(NPC_WAR_DANCE_BAINE, pos, TEMPSUMMON_TIMED_DESPAWN, 180000))
                        baineGUID = baine->GetGUID();
                    events.ScheduleEvent(EVENT_ORNO_CHECK_BAINE, 1000);
                    break;
                }
                case EVENT_ORNO_CHECK_BAINE:
                {
                    Creature* baine = ObjectAccessor::GetCreature(*me, baineGUID);
                    if (!baine || !baine->IsAlive())
                    {
                        Abort();
                        return;
                    }
                    events.ScheduleEvent(EVENT_ORNO_CHECK_BAINE, 1000);
                    break;
                }
                case EVENT_ORNO_SCENE_TIMEOUT:
                    Abort();
                    return;
                default:
                    break;
            }
        }
    }

    // Failsafe (ours): the scene could not finish. Orno goes away and comes back 60 s later at his spot, clean (Reset)
    void Abort()
    {
        TC_LOG_DEBUG("scripts", "npc_orno_grimtotem: War Dance scene aborted (guid %u), despawning for a clean respawn", me->GetDBTableGUIDLow());
        events.Reset();
        summons.DespawnAll();
        inScene = false;
        me->DespawnOrUnsummon(0, Seconds(60));
    }

    EventMap events;
    SummonList summons;
    ObjectGuid baineGUID;
    bool inScene = false;
    bool scenePending = false;
    bool madeActive = false;
};

// The scene's Baine: summoned by Orno, never fights (the fights are emotes and scripted moves), red to the Alliance as his faction
// 104 says but IMMUNE_TO_PC and IMMUNE_TO_NPC throughout (template unit_flags 768, which Unit::ClearInCombat restores, and re-applied
// every update), and he takes no damage. He runs the scene's timeline
struct npc_war_dance_baine : public ScriptedAI
{
    explicit npc_war_dance_baine(Creature* creature) : ScriptedAI(creature), summons(creature) { }

    void Reset() override { }

    void IsSummonedBy(Unit* summoner) override
    {
        if (summoner->GetTypeId() != TYPEID_UNIT || summoner->GetEntry() != NPC_ORNO_GRIMTOTEM)
            return;

        ornoGUID = summoner->GetGUID();
        entryPoint = me->GetPosition();
        me->setActive(true);
        me->SetReactState(REACT_PASSIVE);
        KeepUntouchable();
        DoCast(me, SPELL_WAR_HARNESS, true);

        float x, y, z;
        summoner->GetNearPoint(me, x, y, z, 0.0f, 8.0f, summoner->GetAngle(me));
        me->SetWalk(false);
        me->GetMotionMaster()->MovePoint(POINT_BAINE_ARRIVE, x, y, z);
        events.ScheduleEvent(EVENT_BAINE_ARRIVE_FALLBACK, 20000);
    }

    void AttackStart(Unit* /*who*/) override { }
    void MoveInLineOfSight(Unit* /*who*/) override { }
    void EnterEvadeMode() override { }

    void DamageTaken(Unit* /*attacker*/, uint32& damage, DamageEffectType /*dmgType*/) override
    {
        damage = 0;
    }

    void JustSummoned(Creature* summon) override
    {
        summons.Summon(summon);
    }

    void SummonedCreatureDespawn(Creature* summon) override
    {
        summons.Despawn(summon);
    }

    void MovementInform(uint32 type, uint32 pointId) override
    {
        if (type != POINT_MOTION_TYPE)
            return;

        switch (pointId)
        {
            case POINT_BAINE_ARRIVE:
                if (!arrived)
                {
                    arrived = true;
                    events.CancelEvent(EVENT_BAINE_ARRIVE_FALLBACK);
                    events.ScheduleEvent(EVENT_BAINE_SO_HAVE_I, 1);
                }
                break;
            case POINT_BAINE_CHARGE:
                events.RescheduleEvent(EVENT_BAINE_CHARGE_HIT, 1);
                break;
            case POINT_BAINE_STRIKE:
                events.RescheduleEvent(EVENT_BAINE_FINAL_BLOW, 500);
                break;
            case POINT_BAINE_LEAVE:
                me->DespawnOrUnsummon();
                break;
            default:
                break;
        }
    }

    void UpdateAI(uint32 diff) override
    {
        KeepUntouchable();

        if (ornoGUID.IsEmpty())
            return;

        // Until the final blow every step needs a living Orno; after it, only Baine's own lines and his leaving are left
        Creature* orno = ObjectAccessor::GetCreature(*me, ornoGUID);
        if (!ornoKilled && (!orno || !orno->IsAlive()))
        {
            // Orno's failsafe despawned him (or he is gone some other way): the scene is over
            summons.DespawnAll();
            me->DespawnOrUnsummon();
            return;
        }

        events.Update(diff);

        while (uint32 eventId = events.ExecuteEvent())
        {
            // After the final blow Orno may be gone (corpse removed); only the events below that need no Orno are left then
            switch (eventId)
            {
                case EVENT_BAINE_ARRIVE_FALLBACK:
                {
                    // The run did not end (no path): put him in place, the facing in the teleport
                    float x, y, z;
                    orno->GetNearPoint(me, x, y, z, 0.0f, 8.0f, orno->GetAngle(me));
                    me->GetMotionMaster()->Clear();
                    me->StopMoving();
                    Position const spot(x, y, z, 0.0f);
                    me->NearTeleportTo(x, y, z, spot.GetAngle(orno));
                    arrived = true;
                    events.ScheduleEvent(EVENT_BAINE_SO_HAVE_I, 500);
                    break;
                }
                case EVENT_BAINE_SO_HAVE_I:
                    me->SetFacingToObject(orno);
                    orno->SetFacingToObject(me);
                    Talk(SAY_BAINE_SO_HAVE_I);
                    events.ScheduleEvent(EVENT_BAINE_GET_HIM, 3000);
                    break;
                case EVENT_BAINE_GET_HIM:
                    orno->AI()->Talk(SAY_ORNO_GET_HIM);
                    SummonAmbusher(float(M_PI));                // 69827: the caster's back
                    SummonAmbusher(float(M_PI) * 1.25f);        // 69834: the caster's back right
                    events.ScheduleEvent(EVENT_BAINE_SHAME, 4000);
                    break;
                case EVENT_BAINE_SHAME:
                    orno->AI()->Talk(SAY_ORNO_SHAME);
                    events.ScheduleEvent(EVENT_BAINE_COWARDS_POISON, 4000);
                    break;
                case EVENT_BAINE_COWARDS_POISON:
                    Talk(SAY_BAINE_COWARDS_POISON);
                    events.ScheduleEvent(EVENT_BAINE_WHAT_CHANCE, 7000);
                    break;
                case EVENT_BAINE_WHAT_CHANCE:
                    Talk(SAY_BAINE_WHAT_CHANCE);
                    DoCast(me, SPELL_BAINE_WAR_STOMP, true);
                    events.ScheduleEvent(EVENT_BAINE_KILL_AMBUSHERS, 1000);
                    break;
                case EVENT_BAINE_KILL_AMBUSHERS:
                {
                    // "Baine warstomps, killing any remaining Grimtotem Ambushers"
                    GuidList ambushers = summons;
                    for (ObjectGuid const& guid : ambushers)
                        if (Creature* ambusher = ObjectAccessor::GetCreature(*me, guid))
                            if (ambusher->IsAlive())
                                me->Kill(ambusher);
                    events.ScheduleEvent(EVENT_BAINE_CHARGE, 1500);
                    break;
                }
                case EVENT_BAINE_CHARGE:
                {
                    float x, y, z;
                    orno->GetNearPoint(me, x, y, z, 0.0f, 0.5f, orno->GetAngle(me));
                    me->GetMotionMaster()->MoveCharge(x, y, z, SPEED_CHARGE, POINT_BAINE_CHARGE);
                    events.ScheduleEvent(EVENT_BAINE_CHARGE_HIT, 3000);     // if the charge never lands
                    break;
                }
                case EVENT_BAINE_CHARGE_HIT:
                    // "charges into Orno, knocking him back, depleting his health to 1"
                    if (chargeHit)
                        break;
                    chargeHit = true;
                    me->SetFacingToObject(orno);
                    me->HandleEmoteCommand(EMOTE_ONESHOT_ATTACK1H);
                    orno->SetHealth(1);
                    orno->KnockbackFrom(me->GetPositionX(), me->GetPositionY(), 8.0f, 4.0f);
                    events.ScheduleEvent(EVENT_BAINE_NOT_OVER, 2500);
                    break;
                case EVENT_BAINE_NOT_OVER:
                    orno->AI()->Talk(SAY_ORNO_NOT_OVER);
                    events.ScheduleEvent(EVENT_BAINE_IT_IS_FOR_YOU, 3000);
                    break;
                case EVENT_BAINE_IT_IS_FOR_YOU:
                {
                    Talk(SAY_BAINE_IT_IS_FOR_YOU);
                    float x, y, z;
                    orno->GetNearPoint(me, x, y, z, 0.0f, 0.5f, orno->GetAngle(me));
                    me->SetWalk(true);
                    me->GetMotionMaster()->MovePoint(POINT_BAINE_STRIKE, x, y, z);
                    events.ScheduleEvent(EVENT_BAINE_FINAL_BLOW, 4000);     // if he never gets there
                    break;
                }
                case EVENT_BAINE_FINAL_BLOW:
                    if (ornoKilled)
                        break;
                    me->SetFacingToObject(orno);
                    me->HandleEmoteCommand(EMOTE_ONESHOT_ATTACK1H);
                    ornoKilled = true;
                    me->Kill(orno);
                    events.ScheduleEvent(EVENT_BAINE_DONE_HERE, 4000);
                    break;
                case EVENT_BAINE_DONE_HERE:
                    Talk(SAY_BAINE_DONE_HERE);
                    events.ScheduleEvent(EVENT_BAINE_MEET_AGAIN, 6000);
                    break;
                case EVENT_BAINE_MEET_AGAIN:
                    Talk(SAY_BAINE_MEET_AGAIN);
                    events.ScheduleEvent(EVENT_BAINE_LEAVE, 5000);
                    break;
                case EVENT_BAINE_LEAVE:
                    me->SetWalk(true);
                    me->GetMotionMaster()->MovePoint(POINT_BAINE_LEAVE, entryPoint);
                    me->DespawnOrUnsummon(30000);   // gone on arrival (MovementInform); this only covers a walk that never ends
                    break;
                default:
                    break;
            }
        }
    }

private:
    void KeepUntouchable()
    {
        if ((me->GetUInt32Value(UNIT_FIELD_FLAGS) & WarDanceSceneFlags) != WarDanceSceneFlags)
            me->SetFlag(UNIT_FIELD_FLAGS, WarDanceSceneFlags);
        if (me->isInCombat())
            me->CombatStop(true);
    }

    void SummonAmbusher(float relativeAngle)
    {
        Position pos = me->GetNearPosition(4.0f, relativeAngle);
        me->UpdateAllowedPositionZ(pos.m_positionX, pos.m_positionY, pos.m_positionZ);
        pos.SetOrientation(pos.GetAngle(me));
        me->SummonCreature(NPC_GRIMTOTEM_AMBUSHER, pos, TEMPSUMMON_TIMED_DESPAWN, 60000);
    }

    EventMap events;
    SummonList summons;
    ObjectGuid ornoGUID;
    Position entryPoint;
    bool arrived = false;
    bool chargeHit = false;
    bool ornoKilled = false;
};

// Grimtotem Ambusher: summoned behind Baine, it runs to him and swings at him (emotes; Baine is immune to NPCs and never in combat).
// Players may kill it for its loot (creature_loot_template 37062); attacked, it fights back. It does not pull passers-by, leaves when
// Baine is gone and in any case despawns 60 s after the summon (corpse included), so none are left behind
struct npc_grimtotem_ambusher : public ScriptedAI
{
    explicit npc_grimtotem_ambusher(Creature* creature) : ScriptedAI(creature) { }

    void Reset() override
    {
        swingTimer = urand(500, 1500);
        moving = false;
    }

    void IsSummonedBy(Unit* summoner) override
    {
        if (summoner->GetTypeId() != TYPEID_UNIT || summoner->GetEntry() != NPC_WAR_DANCE_BAINE)
            return;

        baineGUID = summoner->GetGUID();
        me->setActive(true);
        me->SetReactState(REACT_DEFENSIVE);
        me->SetNoCallAssistance(true);
        MoveToBaine(summoner);
    }

    void MoveInLineOfSight(Unit* who) override
    {
        if (baineGUID.IsEmpty())
            ScriptedAI::MoveInLineOfSight(who);
    }

    void MovementInform(uint32 type, uint32 pointId) override
    {
        if (type == POINT_MOTION_TYPE && pointId == POINT_AMBUSHER_ENGAGE)
            moving = false;
    }

    void JustReachedHome() override
    {
        moving = false;
    }

    void UpdateAI(uint32 diff) override
    {
        if (UpdateVictim())
        {
            DoMeleeAttackIfReady();
            return;
        }

        if (baineGUID.IsEmpty() || me->IsInEvadeMode() || me->isInCombat())
            return;

        Creature* baine = ObjectAccessor::GetCreature(*me, baineGUID);
        if (!baine || !baine->IsAlive())
        {
            me->DespawnOrUnsummon();
            return;
        }

        if (moving)
            return;

        if (!me->IsWithinDist(baine, 4.0f))
        {
            MoveToBaine(baine);
            return;
        }

        if (swingTimer <= diff)
        {
            me->SetFacingToObject(baine);
            me->HandleEmoteCommand(EMOTE_ONESHOT_ATTACK1H);
            swingTimer = 2000;
        }
        else
            swingTimer -= diff;
    }

private:
    void MoveToBaine(Unit* baine)
    {
        float x, y, z;
        baine->GetNearPoint(me, x, y, z, 0.0f, 0.5f, baine->GetAngle(me));
        me->SetWalk(false);
        me->GetMotionMaster()->MovePoint(POINT_AMBUSHER_ENGAGE, x, y, z);
        moving = true;
    }

    ObjectGuid baineGUID;
    uint32 swingTimer = 1000;
    bool moving = false;
};

/*######
## end of K1
######*/

void AddSC_mulgore()
{
    new npc_skorn_whitecloud();

    // K1 (Mulgore port)
    RegisterSpellScript(spell_mulgore_funeral_offering);
    RegisterCreatureAI(npc_camp_narache_sparring);
    new player_mulgore_rite_of_the_winds();
    RegisterCreatureAI(npc_orno_grimtotem);
    RegisterCreatureAI(npc_war_dance_baine);
    RegisterCreatureAI(npc_grimtotem_ambusher);
    // end of K1
    // K2
    RegisterCreatureAI(npc_kyle_frenzied);
}
