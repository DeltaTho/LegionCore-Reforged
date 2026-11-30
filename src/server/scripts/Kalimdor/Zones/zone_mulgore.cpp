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

/*#####
# npc_kyle_frenzied
######*/

enum KyleFrenzied
{
    //emote signed for 7780 but propably thats wrong id.
    EMOTE_SEE_LUNCH         = -1000340,
    EMOTE_EAT_LUNCH         = -1000341,
    EMOTE_DANCE             = -1000342,

    SPELL_LUNCH             = 42222,
    NPC_KYLE_FRENZIED       = 23616,
    NPC_KYLE_FRIENDLY       = 23622,
    POINT_ID                = 1
};

class npc_kyle_frenzied : public CreatureScript
{
public:
    npc_kyle_frenzied() : CreatureScript("npc_kyle_frenzied") {}

    CreatureAI* GetAI(Creature* creature) const
    {
        return new npc_kyle_frenziedAI (creature);
    }

    struct npc_kyle_frenziedAI : public ScriptedAI
    {
        npc_kyle_frenziedAI(Creature* creature) : ScriptedAI(creature) {}

        bool EventActive;
        bool IsMovingToLunch;
        ObjectGuid PlayerGUID;
        uint32 EventTimer;
        uint8 EventPhase;

        void Reset()
        {
            EventActive = false;
            IsMovingToLunch = false;
            PlayerGUID.Clear();
            EventTimer = 5000;
            EventPhase = 0;

            if (me->GetEntry() == NPC_KYLE_FRIENDLY)
                me->UpdateEntry(NPC_KYLE_FRENZIED);
        }

        void SpellHit(Unit* Caster, SpellInfo const* Spell)
        {
            if (!me->getVictim() && !EventActive && Spell->Id == SPELL_LUNCH)
            {
                if (Caster->GetTypeId() == TYPEID_PLAYER)
                    PlayerGUID = Caster->GetGUID();

                if (me->GetMotionMaster()->GetCurrentMovementGeneratorType() == WAYPOINT_MOTION_TYPE)
                {
                    me->GetMotionMaster()->MovementExpired();
                    me->GetMotionMaster()->MoveIdle();
                    me->StopMoving();
                }

                EventActive = true;
                DoScriptText(EMOTE_SEE_LUNCH, me);
                me->SetUInt32Value(UNIT_FIELD_EMOTE_STATE, EMOTE_ONESHOT_CREATURE_SPECIAL);
            }
        }

        void MovementInform(uint32 Type, uint32 PointId)
        {
            if (Type != POINT_MOTION_TYPE || !EventActive)
                return;

            if (PointId == POINT_ID)
                IsMovingToLunch = false;
        }

        void UpdateAI(uint32 diff)
        {
            if (EventActive)
            {
                if (IsMovingToLunch)
                    return;

                if (EventTimer <= diff)
                {
                    EventTimer = 5000;
                    ++EventPhase;

                    switch (EventPhase)
                    {
                        case 1:
                            if (Unit* unit = Unit::GetUnit(*me, PlayerGUID))
                            {
                                if (GameObject* go = unit->GetGameObject(SPELL_LUNCH))
                                {
                                    IsMovingToLunch = true;
                                    me->GetMotionMaster()->MovePoint(POINT_ID, go->GetPositionX(), go->GetPositionY(), go->GetPositionZ());
                                }
                            }
                            break;
                        case 2:
                            DoScriptText(EMOTE_EAT_LUNCH, me);
                            me->SetUInt32Value(UNIT_FIELD_EMOTE_STATE, EMOTE_STATE_USE_STANDING);
                            break;
                        case 3:
                            if (Player* unit = Unit::GetPlayer(*me, PlayerGUID))
                                unit->TalkedToCreature(me->GetEntry(), me->GetGUID());

                            me->UpdateEntry(NPC_KYLE_FRIENDLY);
                            break;
                        case 4:
                            EventTimer = 30000;
                            DoScriptText(EMOTE_DANCE, me);
                            me->SetUInt32Value(UNIT_FIELD_EMOTE_STATE, EMOTE_STATE_DANCESPECIAL);
                            break;
                        case 5:
                            me->SetUInt32Value(UNIT_FIELD_EMOTE_STATE, EMOTE_STATE_NONE);
                            Reset();
                            me->GetMotionMaster()->Clear();
                            break;
                    }
                }
                else
                    EventTimer -= diff;
            }
        }
    };

};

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
## end of K1
######*/

void AddSC_mulgore()
{
    new npc_skorn_whitecloud();
    new npc_kyle_frenzied();

    // K1 (Mulgore port)
    RegisterSpellScript(spell_mulgore_funeral_offering);
    RegisterCreatureAI(npc_camp_narache_sparring);
    new player_mulgore_rite_of_the_winds();
    // end of K1
}
