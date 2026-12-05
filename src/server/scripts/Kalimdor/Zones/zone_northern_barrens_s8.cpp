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

// Northern Barrens, Grol'dom Farm (port section S8): Drag it Out of Them (13961) and The Grol'dom Militia (13973).
// After MoP 5.4.8's npc_razormane_pillager / spell_groldom_net / spell_snared_in_net (zone_the_barrens.cpp,
// e37c3381d, f7ea2b913, 6740932cb, 1e7dbf657, fe05e13bf), rebuilt on Legion's own rows: Legion's Togrik pulse and
// Hogtied Razormane SmartAI (follow, rope, credit on Togrik's data) stay and run.

#include "ScriptMgr.h"
#include "ScriptedCreature.h"
#include "ScriptedGossip.h"
#include "SmartAI.h"
#include "Player.h"
#include "TemporarySummon.h"
#include "ChatTextBuilder.h"
#include "CreatureTextMgr.h"
#include "CreatureTextMgrImpl.h"
#include "Language.h"

enum GroldomFarmS8
{
    QUEST_DRAG_IT_OUT_OF_THEM       = 13961,

    SPELL_GROLDOM_NET               = 65580,    // item 46722; DUMMY + ATTACK_ME, condition 17: a Razormane Pillager, 13961 in progress
    SPELL_SNARED_IN_NET             = 65581,    // stun, infinite in the DB2: the pillager AI ends it
    SPELL_SUMMON_HOGTIED_RAZORMANE  = 65595,    // 34514, SummonProperties 1901 (ally, slot 6; Legion does not clear the slot)
    SPELL_HOGTIED_RAZORMANE_ROPE    = 65596,    // on the player, cast by 34514's SmartAI (reset row)
    SPELL_DRAGGING_A_RAZORMANE      = 65601,    // on the player, 600 s, AreaGroup 2711 = Northern Barrens

    NPC_RAZORMANE_PILLAGER          = 34503,
    NPC_HOGTIED_RAZORMANE           = 34514,

    FACTION_NETTED_PILLAGER         = 35,

    GOSSIP_MENU_POUND               = 10519,    // option 0 "<Pound this chump.>" (BT 34693)
    NPC_TEXT_POUND                  = 14553,    // "<Snort> Is this how cowards fight, $r?" (BT 34692)
    GOSSIP_ACTION_POUND             = GOSSIP_ACTION_INFO_DEF + 1,

    TALK_PILLAGER_ENSNARED          = 0,        // "%s is ensnared!" (BT 34691)
    TALK_PILLAGER_BREAKS_FREE       = 1,        // "%s breaks out of the net." (BT 34690)
};

uint32 const NET_DURATION       = 300 * IN_MILLISECONDS;   // ours (MoP's value): nothing sourced says how long the net holds
float const POUND_CLAIM_RANGE   = 50.0f;                    // the netter keeps his claim while he is this close

// Razormane Pillager 34503 (ScriptName npc_nb_razormane_pillager).
// What the player sees (sourced: Wowhead 13961 comments 2010-12-04 [+59] and 2011-07-17 [+12] with its reply - pillagers that
// charge the barricade while the Grunts shoot them can be netted too; they turn green and offer <Pound this chump.>; creature_text
// 34503 groups 0/1 from BT 34691/34690; TDB 4.4.2 and 12.1 "Between 0-15% Health - Flee For Assist (No Repeat)"): a netted
// pillager, idle or fighting the player or a Grunt, stops fighting at once, emotes "is ensnared!", turns green and lies stunned
// and rooted; the player and the Grunts let go of it. The player who netted it (or his group) can talk to it: "<Snort> Is this
// how cowards fight?" and <Pound this chump.>, which knocks it out: it vanishes and a Hogtied Razormane lies on a rope behind
// the player. Left alone for 300 s (ours) it emotes "breaks out of the net.", turns hostile and walks home. Free pillagers flee
// for help once below 15 %.
// Before (Legion's SmartAI 34503 ids 0-1): the net's hit replaced the pillager at once with the hogtied copy: no green, no
// emote, no gossip; and 34503's npcflag 0 / gossip_menu_id 0 kept the sniffed pound option unreachable.
class npc_nb_razormane_pillager : public CreatureScript
{
public:
    npc_nb_razormane_pillager() : CreatureScript("npc_nb_razormane_pillager") { }

    struct npc_nb_razormane_pillagerAI : public ScriptedAI
    {
        npc_nb_razormane_pillagerAI(Creature* creature) : ScriptedAI(creature) { }

        bool netted = false;
        bool pounded = false;
        bool fled = false;
        uint32 netTimer = 0;
        ObjectGuid netterGUID;

        void Reset() override
        {
            fled = false;
            // A respawn keeps a runtime faction: give the template's back unless the net still holds it
            if (!netted)
                me->RestoreFaction();
        }

        // The net goes on after the whole spell has hit: Spell::DoAllEffectOnTarget calls SpellHit after the effects, so the
        // ATTACK_ME effect has already turned the pillager on the thrower and the net then ends that fight
        void SpellHit(Unit* caster, SpellInfo const* spell) override
        {
            if (spell->Id != SPELL_GROLDOM_NET || !me->IsAlive())
                return;

            // A second net on a netted pillager: its ATTACK_ME effect has just put the thrower on the threat list again, and
            // a netted pillager neither updates its victim nor evades, so end that fight here and change nothing else
            if (netted)
            {
                me->DeleteThreatList();
                me->CombatStop(true);
                return;
            }

            Player* player = caster ? caster->GetCharmerOrOwnerPlayerOrPlayerItself() : nullptr;
            if (!player)
                return;

            netted = true;
            pounded = false;
            netterGUID = player->GetGUID();
            netTimer = NET_DURATION;

            me->CastSpell(me, SPELL_SNARED_IN_NET, true);
            // A pillager netted while it flees for help stops fleeing; the net holds it where it lies
            if (me->HasUnitState(UNIT_STATE_FLEEING))
                me->SetControlled(false, UNIT_STATE_FLEEING);
            me->InterruptNonMeleeSpells(false);
            me->DeleteThreatList();
            me->CombatStop(true);       // also makes its attackers (players, Grol'dom Grunts) let go: Unit::RemoveAllAttackers
            me->StopMoving();
            me->SetControlled(true, UNIT_STATE_ROOT);
            me->setFaction(FACTION_NETTED_PILLAGER);
            me->SetFlag(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_GOSSIP);
            Talk(TALK_PILLAGER_ENSNARED);
        }

        // Undo the net: aura, root, gossip flag, faction. The caller decides what comes next (despawn or walk home).
        void ClearNet()
        {
            netted = false;
            netTimer = 0;
            me->RemoveAurasDueToSpell(SPELL_SNARED_IN_NET);
            me->SetControlled(false, UNIT_STATE_ROOT);
            me->RemoveFlag(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_GOSSIP);
            me->RestoreFaction();
        }

        // May this player pound it? The netter and his group; anybody on the quest once the netter is gone or far away.
        bool CanPound(Player* player) const
        {
            if (!netted || pounded || !me->IsAlive())
                return false;

            if (player->GetQuestStatus(QUEST_DRAG_IT_OUT_OF_THEM) != QUEST_STATUS_INCOMPLETE)
                return false;

            // one prisoner at a time: Legion's slot handling (SpellEffects.cpp, properties 3347 only) would let a second one follow
            if (player->HasAura(SPELL_DRAGGING_A_RAZORMANE))
                return false;

            if (player->GetGUID() == netterGUID)
                return true;

            Player* netter = ObjectAccessor::GetPlayer(*me, netterGUID);
            if (!netter || !netter->IsInWorld() || !netter->IsWithinDistInMap(me, POUND_CLAIM_RANGE))
                return true;

            return player->IsInSameRaidWith(netter);
        }

        void Pound(Player* player)
        {
            pounded = true;
            player->CastSpell(player, SPELL_SUMMON_HOGTIED_RAZORMANE, true);
            ClearNet();     // the faction goes back before the despawn: a respawn keeps a runtime faction
            me->DespawnOrUnsummon();
        }

        // A netted pillager never evades: an evade strips every aura (the net) and sends it home. The net's end does that itself.
        void EnterEvadeMode() override
        {
            if (netted)
                return;

            ScriptedAI::EnterEvadeMode();
        }

        void DamageTaken(Unit* /*attacker*/, uint32& damage, DamageEffectType /*dmgType*/) override
        {
            if (fled || netted)
                return;

            if (damage < me->GetHealth() && me->HealthBelowPctDamaged(15, damage))
            {
                fled = true;
                me->DoFleeToGetAssistance();
                // "%s attempts to run away in fear!" (BT 1150), as SMART_ACTION_FLEE_FOR_ASSIST with its emote parameter does:
                // TDB 4.4.2 and 12.1 run 34503's flee with action 25 param1 1
                Trinity::BroadcastTextBuilder builder(me, CHAT_MSG_MONSTER_EMOTE, BROADCAST_TEXT_FLEE_FOR_ASSIST);
                CreatureTextMgr::SendChatPacket(me, builder, CHAT_MSG_MONSTER_EMOTE);
            }
        }

        void UpdateAI(uint32 diff) override
        {
            if (netted)
            {
                // the net is over: its 300 s, or the stun aura taken off by anything else
                if (netTimer <= diff || !me->HasAura(SPELL_SNARED_IN_NET))
                {
                    ClearNet();
                    Talk(TALK_PILLAGER_BREAKS_FREE);
                    EnterEvadeMode();       // back to its spot (no victim: the evade only walks it home)
                }
                else
                    netTimer -= diff;
                return;
            }

            if (!UpdateVictim())
                return;

            DoMeleeAttackIfReady();
        }
    };

    bool OnGossipHello(Player* player, Creature* creature) override
    {
        if (npc_nb_razormane_pillagerAI* ai = CAST_AI(npc_nb_razormane_pillagerAI, creature->AI()))
            if (ai->CanPound(player))
                player->ADD_GOSSIP_ITEM_DB(GOSSIP_MENU_POUND, 0, GOSSIP_SENDER_MAIN, GOSSIP_ACTION_POUND);

        player->SEND_GOSSIP_MENU(NPC_TEXT_POUND, creature->GetGUID());
        return true;
    }

    bool OnGossipSelect(Player* player, Creature* creature, uint32 /*sender*/, uint32 action) override
    {
        player->PlayerTalkClass->ClearMenus();
        player->CLOSE_GOSSIP_MENU();

        if (action != GOSSIP_ACTION_POUND)
            return true;

        // checked again: the option was shown a moment ago, maybe to two players at once
        npc_nb_razormane_pillagerAI* ai = CAST_AI(npc_nb_razormane_pillagerAI, creature->AI());
        if (!ai || !ai->CanPound(player) || !player->IsWithinDistInMap(creature, INTERACTION_DISTANCE + 5.0f))
            return true;

        ai->Pound(player);
        return true;
    }

    CreatureAI* GetAI(Creature* creature) const override
    {
        return new npc_nb_razormane_pillagerAI(creature);
    }
};

// Hogtied Razormane 34514 (ScriptName npc_nb_hogtied_razormane), summoned by 65595 when the player pounds a netted pillager.
// Derives from SmartAI: Legion's own rows keep running (34514 ids 0-2: Permanent Feign Death 58951, follow the summoner, rope
// 65596 on him; ids 3-4: on data 0 1 from Togrik 34513 - his pulse within 7 yd - AreaExploredOrEventHappens(13961) for the
// summoner, then despawn).
// What the player sees (sourced: 65601 lasts 600 s and is limited to AreaGroup 2711 = the Northern Barrens in the 7.3.5 DB2;
// Wowhead 13961 comments "10 mins" (reply to 2010-12-30) and "took him to Orgrimmar and he disappeared" (2010-12-30,
// 2011-02-22)): the razormane lies trussed up on a rope a few yards behind the player for up to ten minutes and nobody can
// attack it; it is gone, rope and drag aura with it, the moment he delivers it at Togrik, abandons the quest, leaves the
// Barrens, dies or logs out.
// Before: nothing cast 65601; the hogtied copy (player faction, which an Alliance player could attack) followed at distance 0
// for ever, through abandons, deaths and zone changes, and left the rope aura on the player.
struct npc_nb_hogtied_razormane : public SmartAI
{
    explicit npc_nb_hogtied_razormane(Creature* creature) : SmartAI(creature) { }

    ObjectGuid ownerGUID;
    uint32 checkTimer = 1000;
    bool setupPending = false;

    void IsSummonedBy(Unit* summoner) override
    {
        SmartAI::IsSummonedBy(summoner);    // ids 0 / 2: feign death, follow

        Player* player = summoner ? summoner->ToPlayer() : nullptr;
        if (!player)
            return;

        ownerGUID = player->GetGUID();
        me->CastSpell(player, SPELL_DRAGGING_A_RAZORMANE, true);
        SetFollow(player, 2.5f, float(M_PI));   // on its rope behind him; id 2's distance 0 put it inside the player
        setupPending = true;                    // Spell::EffectSummonType gives it the player's faction after this returns
        checkTimer = 1000;
    }

    // The rope and the drag aura come off the owner with the razormane
    void EndDrag(Player* owner)
    {
        if (owner)
        {
            owner->RemoveAurasDueToSpell(SPELL_DRAGGING_A_RAZORMANE, me->GetGUID());
            owner->RemoveAurasDueToSpell(SPELL_HOGTIED_RAZORMANE_ROPE, me->GetGUID());
        }
        ownerGUID.Clear();
    }

    // Togrik's pulse (data 0 1): ids 3-4 credit the owner and despawn it; the auras go with it
    void SetData(uint32 id, uint32 value) override
    {
        SmartAI::SetData(id, value);

        if (id == 0 && value == 1 && !ownerGUID.IsEmpty())
            EndDrag(ObjectAccessor::GetPlayer(*me, ownerGUID));
    }

    void UpdateAI(uint32 diff) override
    {
        SmartAI::UpdateAI(diff);

        if (ownerGUID.IsEmpty())
            return;

        if (setupPending)
        {
            setupPending = false;
            me->setFaction(FACTION_NETTED_PILLAGER);
            me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC | UNIT_FLAG_PACIFIED);
        }

        if (checkTimer > diff)
        {
            checkTimer -= diff;
            return;
        }
        checkTimer = 1000;

        Player* owner = ObjectAccessor::GetPlayer(*me, ownerGUID);
        if (!owner || !owner->IsInWorld() || !owner->IsAlive() || owner->GetMapId() != me->GetMapId()
            || !owner->HasAura(SPELL_DRAGGING_A_RAZORMANE, me->GetGUID())
            || owner->GetQuestStatus(QUEST_DRAG_IT_OUT_OF_THEM) != QUEST_STATUS_INCOMPLETE
            || !me->IsWithinDistInMap(owner, 100.0f))
        {
            // expired, left the Barrens (65601's area check), abandoned, dead, logged out, teleported away
            EndDrag(owner);
            me->DespawnOrUnsummon();
            return;
        }

        // only a lost follow is given again (a teleport on the map, a cleared motion master): no new order every tick
        if (me->GetMotionMaster()->GetCurrentMovementGeneratorType() != FOLLOW_MOTION_TYPE)
            SetFollow(owner, 2.5f, float(M_PI));
    }
};

// WorldSession::LogoutPlayer saves the player while his Hogtied Razormane still exists, and Aura::CanBeSaved keeps auras a plain
// TempSummon cast (isAnySummons covers guardians, pets, totems and vehicles only): "Dragging a Razormane" 65601 and the rope 65596
// would come back at login with no razormane behind him, and CanPound would refuse every new prisoner for up to 10 minutes.
// The razormane never survives a logout (it despawns once its owner is gone), so both auras are removed at login; an autosave
// followed by a crash comes back the same way. (MoP: spell_custom_attribute DONT_SAVE; Legion has no such table.)
class player_nb_dragging_razormane : public PlayerScript
{
public:
    player_nb_dragging_razormane() : PlayerScript("player_nb_dragging_razormane") { }

    void OnLogin(Player* player) override
    {
        player->RemoveAurasDueToSpell(SPELL_DRAGGING_A_RAZORMANE);
        player->RemoveAurasDueToSpell(SPELL_HOGTIED_RAZORMANE_ROPE);
    }
};

void AddSC_zone_northern_barrens_s8()
{
    new npc_nb_razormane_pillager();
    RegisterCreatureAI(npc_nb_hogtied_razormane);
    new player_nb_dragging_razormane();
}
