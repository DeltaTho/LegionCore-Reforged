////////////////////////////////////////////
///                                      ///
///         LEGIONCORE REFORGED          ///
///    Copyright 2026 Titans-Project     ///
///         All Rights Reserved.         ///
///                                      ///
////////////////////////////////////////////

/*
Cosmetic toDo:
-- spell 74076 by 43359
-- spell 74070 by 43359 
-- spell 74072 by 43359
-- spell 74085 by 43359
*/

#include "ScriptPCH.h"
#include "CreatureTextMgr.h"
#include "ScriptedEscortAI.h"
#include "QuestData.h"
#include "../../EasternKingdoms/Zones/zone_hillsbrad_scene.h"   // TalkToPlayer: a line to one player only (Legion's creature_text has no personal range)
#include "MovementTypedefs.h"                                   // Movement::gravity (the monkey launch, B-MONKEY)
#include "MoveSpline.h"
#include "MoveSplineInit.h"

enum isle_quests
{
    QUEST_DONT_GO_INTO_LIGHT                     = 14239,
    QUEST_GOBLIN_ESCAPE_PODS                     = 14474, // Goblin Escape Pods or 14001
    QUEST_MINER_TROUBLES                         = 14021, // Miner Troubles
    QUEST_CAPTURE_UNKNOWN                        = 14031, // Capturing the Unknown
    QUEST_WEED_WHACKER                           = 14236, // Weed Whacker
    QUEST_WARCHIEF_REVENGE                       = 14243, // Warchief's Revenge
    QUEST_CLUSTER_CLUCK                          = 24671, // Cluster Cluck
    QUEST_BIGGEST_EGG                            = 24744, // The Biggest Egg Ever
    QUEST_INVASION_IMMINENT                      = 24856, // Invasion Imminent!
    QUEST_IRRESTIBLE_POOL_PONY                   = 24864, // Irresistible Pool Pony
    QUEST_SURRENDER_OR_ELSE                      = 24868, // Surrender or Else!
    QUEST_CHILDREN_OF_TURTLE                     = 24954, // Children of a Turtle God
    QUEST_VOLCANOTH                              = 24958, // Volcanoth!
    QUEST_OLD_FRIENDS                            = 25023, // Old Friends
    QUEST_COLA_GIVE_YOU_IDEAS                    = 25110, // Kaja'Cola Gives You IDEAS! (TM)
    QUEST_MORALE_BOOST                           = 25122, // Morale Boost
    QUEST_ESCAPE_VELOCITY                        = 25214, // Escape Velocity
    QUEST_FINAL_CONFRONTATION                    = 25251, // Final Confrontation
};

enum isle_spells
{
    //Intro
    SPELL_SUMMON_DOC_ZAPNOZZLE                   = 69018, // Don't Go Into The Light!: Summon Doc Zapnozzle
    SPELL_NEAR_DEATH                             = 69010, // Near Death!
    SPELL_DOC_TO_CHAR                            = 69085, // Don't Go Into The Light!: Force Cast from Doc to Character + proc 69086
    SPELL_INTRO_VISUAL                           = 69085,
    SPELL_INTRO_RES                              = 69022,
    SPELL_INVISIBLE_INRO_DUMMY                   = 76354,
    SPELL_SUMMON_FRIGTNED_MINER                  = 68059,
    SPELL_SUMMON_ORE_CART                        = 68064,
    SPELL_VISUAL_ORE_CART_CHAIN                  = 68122,
    SPELL_VISUAL_CART_TRANSFORM                  = 68065,
    SPELL_PHOTO_VISUAL_SCREEN_EFFECT             = 70649, // Capturing The Unknown: Player's Screen Effect
    SPELL_PHOTO_VISUAL_BIND_SIGHT                = 70641, // Capturing The Unknown: Player's Bind Sight
    SPELL_PHOTO_SNAPSHOT                         = 68281, // KTC Snapflash
    SPELL_SHOOT                                  = 15620,
    SPELL_VISUAL_VILE_CAPTURE                    = 68295,
    SPELL_SUMMON_WW_CHANNEL_BUNNY                = 68216, // Weed Whacker: Summon Weed Whacker Channel Bunny
    SPELL_WEED_WHACKER                           = 68212, // Weed Whacker DMG aura
    SPELL_WEED_WHACKER_BUF                       = 68824, // Weed Whacker
    SPELL_PHASE_4                                = 67852,
    SPELL_PHASE_8                                = 67853,
    SPELL_TRALL_CHAIN_LIGHTING_RIGHT             = 68441,
    SPELL_TRALL_CHAIN_LIGHTING_LEFT              = 68440,
    SPELL_VISUAL_FLAME_AFTER_LIGHTING            = 42345,
    SPELL_VISUAL_UP_UP_ROCKET                    = 68813, // Up, Up & Away!: Force Cast from Sling Rocket
    SPELL_UP_UP_AWAY_KILL_CREDIT                 = 66127, // Up, Up & Away!: Kill Credit + Explosion
    SPELL_VISUAL_ROCKET_BLAST                    = 66110, // Rocket Scouting: Rocket Blast
    SPELL_REMOTE_CONTROL_FIREWORKS               = 71170, // Remote Control Fireworks
    SPELL_CC_FIREWORKS_VISUAL                    = 74177, // Cluster Cluck: Remote Control Fireworks Visual
    SPELL_PERMAMENT_DEATH                        = 29266,
    SPELL_FROST_NOWA                             = 11831,
    SPELL_FROSTBALL                              = 9672,
    SPELL_SUMMON_HATCHLONG1                      = 71919,
    SPELL_SUMMON_HATCHLONG2                      = 71918,
    SPELL_SUMMON_HATCHLONG3                      = 83115,
    SPELL_SUMMON_HATCHLONG4                      = 83116,
    SPELL_PONNY_AURA                             = 71914, // Surrender Or Else!: Faceless of the Deep - Beam Effect
    SPELL_SOE_FREEZE_ANIM                        = 72126, // Surrender Or Else!: Faceless of the Deep - Freeze Anim
    SPELL_SOE_ABSORPTION_SHIELD                  = 72055, // Absorption Shield
    SPELL_SOE_BEAM_EFFECT                        = 72076, 
    SPELL_SOE_STRANGE_TENTACLE                   = 71910, // Strange Tentacle: Base Effect
    SPELL_SHADOW_CRASH                           = 75903, // Shadow Crash
    SPELL_ENVELOPING_WINDS                       = 72518, // Enveloping Winds
    SPELL_ENVELOPING_WINDS_CAPTURED              = 72522, 
    SPELL_ZOMBIES_ROCKET_BOOTS_AICAST_ENTER      = 72897, // Zombies vs. Super Booster Rocket Boots: AICast on Enter Seat
    SPELL_ZVSBRB_NEW_BOOTS                       = 72948, // Zombies vs. Super Booster Rocket Boots: New Boots from Gossip. ToDo: add gossip and item check
    SPELL_ZVSBRB_DAMAGE_AURA                     = 72885, // Zombies vs. Super Booster Rocket Boots: Damage - Trigger
    SPELL_OF_BIND                                = 73135, // Old Friends: Quest Accept & Bind
    SPELL_OF_SUMMON_BOMBER                       = 73105, // Old Friends: Summon Flying Bomber
    SPELL_KCGYI_SUMMON_GREELY                    = 73603, // Kaja'Cola Gives You IDEAS! (TM): Summon Assistant Greely
    SPELL_FM_IZZY_FREED                          = 73613, // Free Their Minds: Izzy Freed
    SPELL_FM_GOOBER_FREED                        = 73614, // Free Their Minds: Gobber Freed
    SPELL_FM_ACE_FREED                           = 73602, 
    SPELL_EC_ON_INTERACT                         = 73947, // Escape Velocity: On Interact
    SPELL_EC_ROCKETS                             = 73948, // Escape Velocity: Rockets
};

enum isle_items
{
    ITEM_REMOTE_CONTROL_FIREWORKS                = 52712,
};

enum isle_npc
{
    NPC_DOC_ZAPNNOZZLE                           = 36608,
    NPC_GIZMO                                    = 36600, // Geargrinder Gizmo
    NPC_FRIGHTENED_MINER                         = 35813, // Frightened Miner
    NPC_FOREMAN_DAMPWICK                         = 35769, // Foreman Dampwick
    NPC_ORE_CART                                 = 35814, // Miner Troubles Ore Cart 35814
    NPC_FREEZYA                                  = 35897, // Weed Whacker plant
    NPC_QUEST_MINE_TROUBLES_CREDIT               = 35816,
    NPC_CLUSTER_CLUCK_KILL_CREDIT                = 38117, // Cluster Cluck Kill Credit
    NPC_RAPTOR                                   = 38187,
    NPC_BAMM_MEGABOMB                            = 38122, // Bamm Megabomb <Hunter Trainer>
    NPC_ASSISTANT_GREELY                         = 38124, // Assistant Greely
    NPC_ELM_PURPOSE_BUNNY                        = 24021, // ELM General Purpose Bunny (scale x0.01)
    NPC_NAGA_HATCHLING                           = 38412, // Naga Hatchling
    NPC_NAGA_HATCHLING2                          = 44578, // Naga Hatchling
    NPC_NAGA_HATCHLING3                          = 44579, // Naga Hatchling
    NPC_NAGA_HATCHLING4                          = 44580, // Naga Hatchling
    NPC_NAGA_KILL_CREDIT                         = 38413, // Naga Hatchling Kill Credit
    NPC_NAGA_PROTECTOR_HATCHLING                 = 38360,
    NPC_OOMLOT_SHAMAN                            = 38644, // Oomlot Shaman
    NPC_GOBLIN_ZOMBIE                            = 38753, // Goblin Zombie
    NPC_BASTIA_2                                 = 39152,
    NPC_KCGYI_GREELY                             = 39199,
    NPC_MB_KEZAN_CITIZEN                         = 38745, //Kezan Citizen
    NPC_MB_KEZAN_CITIZEN2                        = 38409,
    NPC_MB_IZI                                   = 38647,
    NPC_MB_GOOBER                                = 38746,
    NPC_MB_ACE                                   = 38441,
};

enum isle_sound
{
    SOUND_HATCHLING                             = 3437,
    MUSIC_VOLCANO                               = 23722,
};

enum isle_go
{
    GO_KAJAMITE_ORE                             = 195622, // Kaja'mite Ore
    GO_RAPTOR_TRAP                              = 201972, // Raptor Trap
    GO_RAPTOR_EGG                               = 201974,
};

enum isle_events
{
    EVENT_THE_VERY_BEGINING_1                      = 1,
    EVENT_THE_VERY_BEGINING_2                      = 2,
    EVENT_THE_VERY_BEGINING_3                      = 3,
    EVENT_THE_VERY_BEGINING_4                      = 4,
    EVENT_THE_VERY_BEGINING_5                      = 5,
    EVENT_THE_VERY_BEGINING_6                      = 6,
    EVENT_THE_VERY_BEGINING_7                      = 7,
    EVENT_THE_VERY_BEGINING_8                      = 8,
    EVENT_THE_VERY_BEGINING_9                      = 9,
    EVENT_THE_VERY_BEGINING_10                     = 10,
    EVENT_THE_VERY_BEGINING_11                     = 11,
    EVENT_THE_VERY_BEGINING_12                     = 12,
    EVENT_THE_VERY_BEGINING_13                     = 13,

    EVENT_GENERIC_1                                = 1,
    EVENT_GENERIC_2                                = 2,
    EVENT_GENERIC_3                                = 3,
    EVENT_GENERIC_4                                = 4,
    EVENT_GENERIC_5                                = 5,
    EVENT_GENERIC_6                                = 6,

    EVENT_POINT_MINE                               = 1000,
};

enum isle_emote
{
    EMOTE_FIND_MINE                                = 396,
    EMOTE_FIND_MINING                              = 233,
    EMOTE_SAFE_ORC                                 = 66,
    EMOTE_HATCHLING                                = 35,
};

enum gizmo_text
{
    TEXT_GIZMO_INTRO                             = 0,     // 36577 "That's $n?! Sorry, Doc, I thought $g he : she; was dead!" (Doc's revival scene)
    TEXT_GIZMO_QUEST                             = 1,     // 49824 "Yeah, there's tons of people still trapped in the escape pods, boss..."
    QUEST_GOBLIN_ESCAPE_PODS_MALE                = 14001, // the male copy; 14474 (QUEST_GOBLIN_ESCAPE_PODS) is the female one
};


class npc_gizmo : public CreatureScript
{
    public:
        npc_gizmo() : CreatureScript("npc_gizmo") { }

    struct npc_gizmoAI : public ScriptedAI
    {
        npc_gizmoAI(Creature* creature) : ScriptedAI(creature)
        {
            me->m_invisibilityDetect.AddFlag(INVISIBILITY_UNK7);
            me->m_invisibilityDetect.AddValue(INVISIBILITY_UNK7, 100000);
        }

        EventMap events;
        GuidSet m_player_for_event;
        void Reset() override
        {
            m_player_for_event.clear();
            events.ScheduleEvent(EVENT_GENERIC_1, 1000);
        }

        // Goblin Escape Pods accepted (either copy, the quests are split by gender): "Yeah, there's tons of people still trapped
        // in the escape pods, boss..." (group 1, broadcast 49824; MoP SAI 36600 ids 0/1, wiki). Legion said the revival-scene
        // line (group 0) and only on 14474. A plain say: Gizmo is a public NPC.
        void OnStartQuest(Player* player, Quest const* quest) override
        {
            if (!quest || (quest->GetQuestId() != QUEST_GOBLIN_ESCAPE_PODS && quest->GetQuestId() != QUEST_GOBLIN_ESCAPE_PODS_MALE))
                return;

            sCreatureTextMgr->SendChat(me, TEXT_GIZMO_QUEST, player ? player->GetGUID() : ObjectGuid::Empty);
        }

        // Remove from conteiner for posibility repeat it.
        // If plr disconect or not finish quest.
        void SetGUID(ObjectGuid const& guid, int32 id) override
        {
            m_player_for_event.erase(guid);
        }

        void MoveInLineOfSight(Unit* who) override
        {
            if (who->HasAura(SPELL_NEAR_DEATH))
            {
                // always player. don't warry
                // waiting then plr finish movie.
                if (who->ToPlayer()->isWatchingMovie())
                    return;

                GuidSet::iterator itr = m_player_for_event.find(who->GetGUID());
                if (itr == m_player_for_event.end())
                {
                    m_player_for_event.insert(who->GetGUID());
                    //me->CastSpell(537.135f, 3272.25f, 0.18f, SPELL_SUMMON_DOC_ZAPNOZZLE, true);
                    Position pos;
                    pos.Relocate(537.135f, 3272.25f, 0.18f, 2.46f);
                    if (TempSummon* summon = me->GetMap()->SummonCreature(NPC_DOC_ZAPNNOZZLE, pos))
                    {
                        summon->AddPlayerInPersonnalVisibilityList(who->GetGUID());
                        summon->AI()->SetGUID(who->GetGUID(), 0);
                        summon->AI()->SetGUID(me->GetGUID(), 1);
                    }
                }
            }
        }

        void UpdateAI(uint32 diff) override
        {
            events.Update(diff);

            while (uint32 eventId = events.ExecuteEvent())
            {
                events.ScheduleEvent(EVENT_GENERIC_1, 1000);
                if (Player* p = me->FindNearestPlayer(50.0f, true))
                    MoveInLineOfSight(p);
            }
        }
    };

    CreatureAI* GetAI(Creature* creature) const override
    {
        return new npc_gizmoAI(creature);
    }
};



enum intro_text
{
    TEXT_INTRO_1                                   = 0,
    TEXT_INTRO_2                                   = 1,
    TEXT_INTRO_3                                   = 2,
    TEXT_INTRO_4                                   = 3,
    TEXT_INTRO_5                                   = 4,
};

class npc_doc_zapnnozzle : public CreatureScript
{
    public:
        npc_doc_zapnnozzle() : CreatureScript("npc_doc_zapnnozzle") { }

    struct npc_doc_zapnnozzleAI : public ScriptedAI
    {
        npc_doc_zapnnozzleAI(Creature* creature) : ScriptedAI(creature)
        {
            creature->m_invisibilityDetect.AddFlag(INVISIBILITY_UNK7);
            creature->m_invisibilityDetect.AddValue(INVISIBILITY_UNK7, 100000);
        }

        ObjectGuid plrGUID;
        ObjectGuid gizmoGUID;
        EventMap events;

        void Reset() override
        {
            plrGUID.Clear();
            gizmoGUID.Clear();
            events.Reset();
        }

        void SetGUID(ObjectGuid const& guid, int32 id) override
        {
            switch(id)
            {
                case 0: plrGUID = guid; break;
                case 1:
                    gizmoGUID = guid;
                    events.ScheduleEvent(EVENT_THE_VERY_BEGINING_1, 1000);
                    break;
            }
        }

        // Doc is a private summon of the goblin he revives (AddPlayerInPersonnalVisibilityList), but a creature's say reaches every
        // player in range and phase: a second goblin landing at the same time heard Doc and Gizmo call the first one by name.
        // Every line of the revival goes to the revived player only (MoP; TalkToPlayer, zone_hillsbrad_scene.h).
        void SayToRevived(Creature* speaker, uint8 group)
        {
            if (Player* player = sObjectAccessor->GetPlayer(*me, plrGUID))
                TalkToPlayer(speaker, group, player);
        }

        void UpdateAI(uint32 diff) override
        {
            events.Update(diff);

            while (uint32 eventId = events.ExecuteEvent())
            {
                switch (eventId)
                {
                    case EVENT_THE_VERY_BEGINING_1:
                        SayToRevived(me, TEXT_INTRO_1);
                        events.ScheduleEvent(++eventId, 2000);
                        break;
                    case EVENT_THE_VERY_BEGINING_2:
                        events.ScheduleEvent(++eventId, 3000);
                        if (Creature* gizmo = Unit::GetCreature(*me, gizmoGUID))
                            SayToRevived(gizmo, TEXT_GIZMO_INTRO);
                        break;
                    case EVENT_THE_VERY_BEGINING_3:
                        SayToRevived(me, TEXT_INTRO_2);
                        events.ScheduleEvent(++eventId, 3000);
                        break;
                    case EVENT_THE_VERY_BEGINING_4:
                        if (Player* target = sObjectAccessor->GetPlayer(*me, plrGUID))
                            DoCast(target, SPELL_INTRO_VISUAL);
                        SayToRevived(me, TEXT_INTRO_3);
                        events.ScheduleEvent(++eventId, 1000);
                        break;
                    case EVENT_THE_VERY_BEGINING_5:
                    case EVENT_THE_VERY_BEGINING_6:
                    case EVENT_THE_VERY_BEGINING_8:
                    case EVENT_THE_VERY_BEGINING_9:
                        if (Player* target = sObjectAccessor->GetPlayer(*me, plrGUID))
                            DoCast(target, SPELL_INTRO_RES);
                        events.ScheduleEvent(++eventId, 2500);
                        break;
                    case EVENT_THE_VERY_BEGINING_7:
                        if (Player* target = sObjectAccessor->GetPlayer(*me, plrGUID))
                            DoCast(target, SPELL_INTRO_RES);
                        events.ScheduleEvent(++eventId, 2000);
                        SayToRevived(me, TEXT_INTRO_4);
                        break;
                    case EVENT_THE_VERY_BEGINING_10:
                        SayToRevived(me, TEXT_INTRO_5);
                        events.ScheduleEvent(++eventId, 2000);
                        break;
                    case EVENT_THE_VERY_BEGINING_11:
                        me->SetUInt32Value(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_QUESTGIVER);
                        if (Player* target = sObjectAccessor->GetPlayer(*me, plrGUID))
                            target->RemoveAura(SPELL_NEAR_DEATH);
                        me->RemoveAura(SPELL_INVISIBLE_INRO_DUMMY);   
                        me->DespawnOrUnsummon(30000);
                        if (Creature* gizmo = Unit::GetCreature(*me, gizmoGUID))
                            gizmo->AI()->SetGUID(plrGUID, 0);
                        break;
                    default:
                        break;
                }
            }
        }
    };

    CreatureAI* GetAI(Creature* creature) const override
    {
        return new npc_doc_zapnnozzleAI(creature);
    }
};

// NPC_FOREMAN_DAMPWICK                         = 35769, //Foreman Dampwick

enum foreman_text
{
    TEXT_FOREMAN_0          = 0,
    TEXT_FOREMAN_1          = 1,
    GOSSIP_MENU_DAMPWICK            = 10677,    // option 0 kaja'mite -> menu 10823; option 1 "another miner" -> menu 10712 (2026_12_23_03)
    GOSSIP_OPTION_ANOTHER_MINER     = 1,        // OptionID = the gossip list id the client sends back (AddMenuItem(OptionIndex))
};

// 14021 Miner Troubles (C-L1, B-DAMPWICK i/ii; MoP). Dampwick gives every player his own Frightened Miner
// (and the miner's ore cart) on accept, and another one from the gossip option "Er, Dampwick, I need another miner...."
// while the quest is open and incomplete (both TDBs, Wowhead comment 2011-02-07 [+29] "ask Foreman Dampwick for another
// miner"). Legion's CreatureScript::OnGossipSelect closed every menu and acted only on action 1, but the core passes
// AsUnderlyingType(OptionNpc) = 0 as the action for a DB menu (Player.cpp PrepareGossipMenu), so neither option did
// anything; it is gone, and the core now opens each option's reply menu (ActionMenuID, 2026_12_23_03) while the AI's
// sGossipSelect hands out the miner. Legion also kept one miner guid for all players: a second player accepting while
// another player's miner was alive got none.
class npc_foreman_dampwick : public CreatureScript
{
    public:
        npc_foreman_dampwick() : CreatureScript("npc_foreman_dampwick") { }

    struct npc_foreman_dampwickAI : public ScriptedAI
    {
        npc_foreman_dampwickAI(Creature* creature) : ScriptedAI(creature)
        {

        }

        // player -> that player's miner. Not cleared in Reset: Dampwick never fights, and a cleared map would let a player
        // have two miners after an evade.
        std::map<ObjectGuid, ObjectGuid> minerByPlayer;

        void OnStartQuest(Player* player, Quest const* quest) override
        {
            if (!quest || quest->GetQuestId() != QUEST_MINER_TROUBLES)
                return;

            if (SummonMinerFor(player))
                sCreatureTextMgr->SendChat(me, TEXT_FOREMAN_0, player->GetGUID());
        }

        // sGossipSelect runs before the core checks the menu the player was shown (HandleGossipSelectOption): the source-15
        // conditions (quest incomplete, or failed) only hide the option, so the menu, the option and the quest are checked here
        // too. Returns to the core, which opens the reply menu 10712 "What?! You think I'm made out of miners? ...".
        // A 14021 failed by Legion's old miner script (characters already on the realm) is set back to incomplete here, as
        // Legion's old gossip did (Player::IncompleteQuest, plus the log slot's fail flag it leaves).
        void sGossipSelect(Player* player, uint32 menuId, uint32 gossipListId) override
        {
            if (menuId != GOSSIP_MENU_DAMPWICK || gossipListId != GOSSIP_OPTION_ANOTHER_MINER)
                return;

            if (player->PlayerTalkClass->GetGossipMenu().GetMenuId() != menuId || !player->PlayerTalkClass->GetGossipMenu().GetItem(gossipListId))
                return;

            QuestStatus const status = player->GetQuestStatus(QUEST_MINER_TROUBLES);
            if (status != QUEST_STATUS_INCOMPLETE && status != QUEST_STATUS_FAILED)
                return;

            if (status == QUEST_STATUS_FAILED)
            {
                player->IncompleteQuest(QUEST_MINER_TROUBLES);
                uint16 const slot = player->FindQuestSlot(QUEST_MINER_TROUBLES);
                if (slot < MAX_QUEST_LOG_SIZE)
                {
                    player->RemoveQuestSlotState(slot, QUEST_STATE_FAIL);
                    player->SetQuestSlotTimer(slot, 0);     // FailQuest set it to 1
                }
            }

            SummonMinerFor(player);
        }

        // the player's old miner goes first (his cart goes with him: an owned guardian, Unit::RemoveAllControlled on removal)
        bool SummonMinerFor(Player* player)
        {
            for (auto itr = minerByPlayer.begin(); itr != minerByPlayer.end();)
            {
                Creature* miner = ObjectAccessor::GetCreature(*me, itr->second);
                if (itr->first == player->GetGUID() && miner)
                    miner->DespawnOrUnsummon();

                if (itr->first == player->GetGUID() || !miner)
                    itr = minerByPlayer.erase(itr);
                else
                    ++itr;
            }

            Position pos;
            pos.Relocate(492.4184f, 2976.321f, 8.040207f);
            TempSummon* summon = player->GetMap()->SummonCreature(NPC_FRIGHTENED_MINER, pos, NULL, 0, player);
            if (!summon)
                return false;

            summon->AddPlayerInPersonnalVisibilityList(player->GetGUID());
            summon->AI()->SetGUID(player->GetGUID(), 0);
            minerByPlayer[player->GetGUID()] = summon->GetGUID();
            return true;
        }

        void OnQuestReward(Player* player, Quest const* quest) override
        {
            if (!quest || quest->GetQuestId() != QUEST_MINER_TROUBLES)
                return;

            sCreatureTextMgr->SendChat(me, TEXT_FOREMAN_1, player->GetGUID());
        }
    };

    CreatureAI* GetAI(Creature* creature) const override
    {
        return new npc_foreman_dampwickAI(creature);
    }
};

enum miner_text
{
    TEXT_MINER_0      = 0,
    TEXT_MINER_1      = 1,
    TEXT_MINER_2      = 2,
    TEXT_MINER_3      = 3,
    TEXT_MINER_4      = 4,
    TEXT_MINER_5      = 5,
};

//! If something wrong loot ak SPELL_ATTR3_NO_INITIAL_AGGRO on spell.cpp
class npc_frightened_miner : public CreatureScript
{
public:
    npc_frightened_miner() : CreatureScript("npc_frightened_miner") {}

    CreatureAI* GetAI(Creature* creature) const override
    {
        return new npc_frightened_minerAI (creature);
    }

    struct npc_frightened_minerAI : public npc_escortAI
    {
        npc_frightened_minerAI(Creature* creature) : npc_escortAI(creature) {}

        ObjectGuid plrGUID;
        ObjectGuid cartGUID;
        ObjectGuid mineGUID;
        EventMap events;
        uint32 wpMine;

        void Reset() override
        {
            plrGUID.Clear();
            cartGUID.Clear();
            mineGUID.Clear();
            wpMine = 0;
            events.Reset();
            
        }

        // B-DAMPWICK v (MoP): "Keep the monkeys off him" - he fights back (quest text; comment 2011-02-11
        // [+5]). Template faction 775 (TDB 12.1, 2026_12_23_05), which the Smart Mining Monkeys (14) attack. He only fights
        // back: defensive, no aggro or assist on sight (npc_escortAI::MoveInLineOfSight does both). The Pygmy Witchdoctor 35838
        // (faction 14, like the Smart Mining Monkeys) can pull him too when he passes, and he fights it back the same way.
        // Being hit starts his fight (Unit::CombatStart -> AttackStart, not for a passive
        // creature); npc_escortAI holds the path while he has a victim (his engage spot becomes his home,
        // Unit::SetInCombatState for an escorted creature) and walks back to it after the evade.
        void MoveInLineOfSight(Unit* /*who*/) override { }

        // The cart chain 68122 is an endless channel: while it runs he cannot swing (UnitAI::DoMeleeAttackIfReady skips a
        // casting unit). He lets go of the cart to fight; EnterEvadeMode hooks it up again (CombatStop ends it anyway).
        void AttackStart(Unit* who) override
        {
            me->InterruptSpell(CURRENT_CHANNELED_SPELL);
            npc_escortAI::AttackStart(who);
        }

        void SetGUID(ObjectGuid const& guid, int32 id) override
        {
            plrGUID = guid;
            me->SetReactState(REACT_DEFENSIVE);
            Start(false, false, guid);
            DoCast(me, SPELL_SUMMON_ORE_CART);
        }

        // The cart, his controlled guardian, is put in combat with him (Unit::SetInCombatState walks m_Controlled) and a guardian
        // that is not a player's pet never leaves combat on its own (Unit::Update's combat timer; AnyPetAI never evades). The
        // chain is a friendly spell on a unit in combat, which puts its caster in combat (Spell::DoSpellHitOnUnit, no
        // SPELL_ATTR3_NO_INITIAL_AGGRO on 68122): re-hooking a cart still in combat started a new fight with no enemy, the
        // escort evaded again at once and he walked "back" to the spot he stood on, over and over. The cart leaves the fight
        // with him, before the chain goes back on.
        void EnterEvadeMode() override
        {
            npc_escortAI::EnterEvadeMode();
            me->SetReactState(REACT_DEFENSIVE);
            if (Creature* cart = Unit::GetCreature(*me, cartGUID))
            {
                cart->CombatStop(true);
                me->CastSpell(cart, SPELL_VISUAL_ORE_CART_CHAIN, true);
            }
        }

        // the miner is a private summon of his player: his lines go to that player only (TalkToPlayer), as Doc's (ours: a say
        // reaches every player in range, and another player's escort may be passing)
        void SayToEscorter(uint8 group)
        {
            if (Player* player = sObjectAccessor->GetPlayer(*me, plrGUID))
                TalkToPlayer(me, group, player);
        }

        void JustSummoned(Creature* summon) override
        {
            summon->AddPlayerInPersonnalVisibilityList(plrGUID);
            summon->SetWalk(false);
            summon->SetSpeed(MOVE_RUN, 1.25f);
            summon->setFaction(35);
            summon->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NON_ATTACKABLE);
            summon->SetReactState(REACT_PASSIVE);
            // He pulls it behind him on the chain. As the escort's follower it was sent to his next waypoint (npc_escortAI::
            // MovePoint) at its own run speed, got there first, and its AnyPetAI then put it on a side follow
            // (MovementInform POINT): it ran ahead and back around him at every point. A plain follow behind him instead (the
            // follow matches his walk and speed, FollowMovementGenerator); it goes with him through RemoveAllControlled.
            summon->GetMotionMaster()->MoveFollow(me, 1.0f, float(M_PI));
            cartGUID = summon->GetGUID();
        }

        // Legion failed 14021 here. The quest stays incomplete now: the player asks Dampwick for another miner (comment
        // 2011-02-07 [+29]; MoP); the ore cart goes with him (owned guardian, Unit::RemoveAllControlled on death).
        void JustDied(Unit* /*killer*/) override { }

        void seachMine()
        {
            if (GameObject* mine = me->FindNearestGameObject(GO_KAJAMITE_ORE, 20.0f))
            {
                mineGUID = mine->GetGUID();
                SetEscortPaused(true);

                events.Reset();

                //Position pos;
                //pos = mine->GetNearPosition(1.0f, 0.0f);
                me->GetMotionMaster()->MovePoint(EVENT_POINT_MINE, mine->m_positionX, mine->m_positionY, mine->m_positionZ);
                me->HandleEmoteCommand(EMOTE_FIND_MINE);
            }else if (HasEscortState(STATE_ESCORT_PAUSED))
                SetEscortPaused(false);
        }
        
        void MovementInform(uint32 moveType, uint32 pointId) override
        {
            if (pointId == EVENT_POINT_MINE)
            {
                me->SetUInt32Value(UNIT_FIELD_EMOTE_STATE, EMOTE_FIND_MINING);
                events.ScheduleEvent(EVENT_GENERIC_1, 10000);
                return;
            }
            if (HasEscortState(STATE_ESCORT_PAUSED))
                seachMine();

            npc_escortAI::MovementInform(moveType, pointId);
        }

        void WaypointReached(uint32 pointId) override
        {            
            switch(pointId)
            {
                case 1:
                    SayToEscorter(TEXT_MINER_0);
                    if (Creature* cart = Unit::GetCreature(*me, cartGUID))
                        me->CastSpell(cart, SPELL_VISUAL_ORE_CART_CHAIN, true);
                    break;
                case 7:
                    SayToEscorter(TEXT_MINER_1);
                    break;
                case 10:
                case 14:
                case 17:
                case 22:
                    wpMine = pointId;
                    seachMine();
                    break;
                case 23:
                    SayToEscorter(TEXT_MINER_5);
                    if (Player* player = GetPlayerForEscort())
                        player->KilledMonsterCredit(NPC_QUEST_MINE_TROUBLES_CREDIT);
                    break;
                case 24:
                    me->SetWalk(false);
                    break;
                default:
                    break;
            }
        }

        void UpdateAI(uint32 diff) override
        {
            npc_escortAI::UpdateAI(diff);
            events.Update(diff);

            while (uint32 eventId = events.ExecuteEvent())
            {
                switch (eventId)
                {
                    // emotes only when in vehicle.
                    case EVENT_GENERIC_1:
                    {
                        uint32 text = 0;
                        switch(wpMine)
                        {
                            case 10: text = TEXT_MINER_2; break;
                            case 14: text = TEXT_MINER_3; break;
                            case 17: text = TEXT_MINER_4; break;
                        }
                        me->SetUInt32Value(UNIT_FIELD_EMOTE_STATE, 0);
                        SetEscortPaused(false);
                        if (text)
                            SayToEscorter(text);
                        if (GameObject* go = ObjectAccessor::GetGameObject(*me, mineGUID))
                        {
                            go->SendCustomAnim(0);
                            go->SetLootState(GO_JUST_DEACTIVATED);
                        }
                        break;
                    }
                }
            }
        }
    };
};

// ---------------------------------------------------------------------------------------------------------------
// 14019 Monkey Business (C-L1, B-MONKEY): item 49028 casts 67917 Nitro-Potassium Bananas (SCRIPT_EFFECT) at a
// Bomb-Throwing Monkey 34699. The monkey "launched up into the air" and fell back after a while (completion text; Wowhead
// comments 2010-07-20, 2010-12-07, 2011-01-19). Retail threw it with 67919 Exploding Bananas, a straight-up knock-back
// (speedZ 75, speedXY 0) plus a dummy aura, but Legion moves no creature on a knock-back with no horizontal speed:
// MoveKnockbackFrom -> MoveSplineInitArgs::Validate refuses a velocity <= 0.1 (MoveSpline.cpp), the spline is dropped and
// the monkey died where it stood (SmartAI 34699 cast 67919 and DIE in one link chain). Now the monkey casts 67919 on itself
// (aura and visual) and THEN jumps: MoveJump to a point 2 yd away, speedZ 75 (about 145 yd up), speedXY 2 / flight time,
// landing after ~7.8 s. The order matters: a 67919 cast after the jump would put a new EffectMovementGenerator(0) in the
// controlled slot and the landing would report id 0. SmartAI 34699 (2026_12_23_04) credits 35760 on every banana hit (two
// quick bananas credit twice, comment 2010-12-13) and kills the monkey when the jump with id 67919 lands (dying on landing
// and the 2 yd offset are ours, as MoP). A monkey already on its way up is not launched again.
// In the air it is passive and drops its victim (no Bomb 8858 from mid-air: SmartAI 34699's RANGE row needs a victim); a
// respawn re-initialises the react state (Creature::Respawn). A monkey killed in flight would hang in the air: setDeathState
// stops the jump's spline where it is. So the flight is watched, and a corpse above the ground falls (MoP).
// ---------------------------------------------------------------------------------------------------------------
enum MonkeyBusiness
{
    NPC_BOMB_THROWING_MONKEY        = 34699,
    SPELL_EXPLODING_BANANAS         = 67919,
    POINT_MONKEY_LAUNCH             = 67919,    // MoveJump id; SmartAI 34699 id 2 (event 34 type 16) kills the monkey on it
};

// Runs on the monkey's own delayed-function queue (Unit::AddDelayedEvent): the queue lives and dies with the monkey and keeps
// running on a corpse (Creature::Update CORPSE -> Unit::Update), so the pointer is the monkey's own and always valid here.
static void WatchLaunchedMonkey(Creature* monkey, uint32 left)
{
    if (!monkey->IsInWorld())
        return;

    if (!monkey->IsAlive())
    {
        // killed in flight: MoveFall takes the corpse down to the ground (it returns at once when the ground is within 0.1 yd)
        monkey->GetMotionMaster()->MoveFall();
        return;
    }

    // landed (SmartAI id 2 kills it on landing) or out of time
    if (left < 250 || monkey->GetMotionMaster()->GetCurrentMovementGeneratorType() != EFFECT_MOTION_TYPE)
        return;

    monkey->AddDelayedEvent(250, [monkey, left]()
    {
        WatchLaunchedMonkey(monkey, left - 250);
    });
}

class spell_loi_nitro_potassium_bananas : public SpellScriptLoader
{
public:
    spell_loi_nitro_potassium_bananas() : SpellScriptLoader("spell_loi_nitro_potassium_bananas") { }

    class spell_loi_nitro_potassium_bananas_SpellScript : public SpellScript
    {
        PrepareSpellScript(spell_loi_nitro_potassium_bananas_SpellScript);

        void HandleHit(SpellEffIndex /*effIndex*/)
        {
            Creature* monkey = GetHitCreature();
            if (!monkey || monkey->GetEntry() != NPC_BOMB_THROWING_MONKEY || !monkey->IsAlive())
                return;

            // already on its way up: the hit still credits (SmartAI id 0), but it is not launched twice
            if (monkey->GetMotionMaster()->GetCurrentMovementGeneratorType() == EFFECT_MOTION_TYPE)
                return;

            // no Bomb from mid-air: drop the victim and stay passive until the landing kills it
            monkey->InterruptNonMeleeSpells(false);
            monkey->AttackStop();
            monkey->SetReactState(REACT_PASSIVE);

            monkey->CastSpell(monkey, SPELL_EXPLODING_BANANAS, true);

            float const angle = frand(0.0f, 2.0f * float(M_PI));
            float x = monkey->GetPositionX() + 2.0f * std::cos(angle);
            float y = monkey->GetPositionY() + 2.0f * std::sin(angle);
            float z = monkey->GetPositionZ();
            monkey->UpdateAllowedPositionZ(x, y, z);

            float const speedZ = 75.0f;                                     // 67919 effect 0 base points 750 x 0.1
            float const flightTime = 2.0f * speedZ / Movement::gravity;    // ~7.8 s up and down
            monkey->GetMotionMaster()->MoveJump(Position(x, y, z, monkey->GetOrientation()), 2.0f / flightTime, speedZ, POINT_MONKEY_LAUNCH);

            uint32 const watchMs = uint32(flightTime * 1000.0f) + 1000;
            monkey->AddDelayedEvent(250, [monkey, watchMs]()
            {
                WatchLaunchedMonkey(monkey, watchMs);
            });
        }

        void Register() override
        {
            OnEffectHitTarget += SpellEffectFn(spell_loi_nitro_potassium_bananas_SpellScript::HandleHit, EFFECT_0, SPELL_EFFECT_SCRIPT_EFFECT);
        }
    };

    SpellScript* GetSpellScript() const override
    {
        return new spell_loi_nitro_potassium_bananas_SpellScript();
    }
};


/*
DELETE FROM `spell_scripts` WHERE id = 68279;
INSERT INTO `spell_scripts` (`id`, `effIndex`, `delay`, `command`, `datalong`, `datalong2`, `dataint`, `x`, `y`, `z`, `o`) VALUES 
('68279', '0', '0', '15', '70649', '2', '0', '0', '0', '0', '0'),
('68279', '0', '1', '15', '70641', '3', '0', '0', '0', '0', '0'),
('68279', '0', '2', '15', '68281', '3', '0', '0', '0', '0', '0');
*/


/*-- on hit 68279 add aura  70649 on player
-- and cast 70641 on creature target witch add this aura - bind sight
-- and start channel 68281 on target witch add this aura
*/
class spell_photo_capturing : public SpellScriptLoader
{
public:
    spell_photo_capturing() : SpellScriptLoader("spell_photo_capturing") { }

    class spell_photo_capturing_SpellScript : public SpellScript
    {
        PrepareSpellScript(spell_photo_capturing_SpellScript);

        void HandleScript(SpellEffIndex effIndex)
        {
            PreventHitDefaultEffect(effIndex);

            Unit* caster =  GetCaster();
            if (!caster)
                return;

            Unit* target = GetHitUnit();
            if (!target || target->GetTypeId() != TYPEID_PLAYER)
                return;

            if (target->GetTypeId() == TYPEID_PLAYER &&
                target->ToPlayer()->GetQuestStatus(QUEST_CAPTURE_UNKNOWN) != QUEST_STATUS_INCOMPLETE)
                return;

            // The bunny is the camera: 70641 binds the player's sight to it and the client looks along its facing.
            // Its sniffed spawn facing points out of the wall into the room (every floor spawn near each bunny lies in
            // front of it), so the view looked away from the painting. Retail videos show the photo framing the
            // painting from the room side. Face the bunny into the wall for the 3 s view, then back to its spawn facing.
            if (Creature* bunny = caster->ToCreature())
            {
                bunny->SetFacingTo(Position::NormalizeOrientation(bunny->GetHomePosition().GetOrientation() + float(M_PI)));
                bunny->AddDelayedEvent(3500, [bunny]()
                {
                    if (!bunny->HasAura(SPELL_PHOTO_VISUAL_BIND_SIGHT))     // another photo of it still running keeps the turn
                        bunny->SetFacingTo(bunny->GetHomePosition().GetOrientation());
                });
            }

            target->CastSpell(target, SPELL_PHOTO_VISUAL_SCREEN_EFFECT, true);
            target->CastSpell(caster, SPELL_PHOTO_VISUAL_BIND_SIGHT, true);
            target->CastSpell(caster, SPELL_PHOTO_SNAPSHOT, true);
        }

        void Register() override
        {
            OnEffectHitTarget += SpellEffectFn(spell_photo_capturing_SpellScript::HandleScript, EFFECT_0, SPELL_EFFECT_SCRIPT_EFFECT);
        }
    };

    SpellScript* GetSpellScript() const override
    {
        return new spell_photo_capturing_SpellScript();
    }
};

//Capturing The Unknown: KTC Snapflash Effect
class spell_ctu_snap_effect : public SpellScriptLoader
{
public:
    spell_ctu_snap_effect() : SpellScriptLoader("spell_ctu_snap_effect") { }

    class spell_ctu_snap_effect_SpellScript : public SpellScript
    {
        PrepareSpellScript(spell_ctu_snap_effect_SpellScript);

        void HandleScript(SpellEffIndex effIndex)
        {
            PreventHitDefaultEffect(effIndex);

            Unit* caster =  GetCaster();
            if (!caster || caster->GetTypeId() != TYPEID_PLAYER)
                return;

            if (caster->GetTypeId() == TYPEID_PLAYER &&
                caster->ToPlayer()->GetQuestStatus(QUEST_CAPTURE_UNKNOWN) != QUEST_STATUS_INCOMPLETE)
                return;

            Unit* target = GetHitUnit();
            if (!target)
                return;

            for (int32 i = INVISIBILITY_UNK5; i < INVISIBILITY_UNK10; ++i)
            {
                if (target->m_invisibility.HasFlag((InvisibilityType)i))
                {
                    caster->m_invisibilityDetect.DelFlag((InvisibilityType)i);
                    break;
                }
            }
            caster->UpdateObjectVisibility();
            caster->RemoveAurasDueToSpell(SPELL_PHOTO_VISUAL_SCREEN_EFFECT);
            caster->ToPlayer()->KilledMonsterCredit(target->GetEntry());
        }

        void Register() override
        {
            OnEffectHitTarget += SpellEffectFn(spell_ctu_snap_effect_SpellScript::HandleScript, EFFECT_0, SPELL_EFFECT_DUMMY);
        }
    };

    SpellScript* GetSpellScript() const override
    {
        return new spell_ctu_snap_effect_SpellScript();
    }
};

//Orc Scout
class npc_orc_scout : public CreatureScript
{
    public:
        npc_orc_scout() : CreatureScript("npc_orc_scout") { }

    struct npc_orc_scoutAI : public Scripted_NoMovementAI
    {
        npc_orc_scoutAI(Creature* creature) : Scripted_NoMovementAI(creature) { }

        uint32 check;
        void Reset() override
        {
            check = 5000;
        }

        void DamageTaken(Unit* /*attacker*/, uint32& damage, DamageEffectType dmgType) override
        {
            // God mode.
            damage = 0;
        }

        void UpdateAI(uint32 diff) override
        {
            UpdateVictim();

            if (check <= diff)
            {
                Unit * target = me->getVictim();
                if (!target)
                {
                    target = me->SelectNearestTargetInAttackDistance(50.0f);
                    AttackStart(target);
                }
                if (target)
                    DoCast(target, SPELL_SHOOT);
                check = 5000;
            }else
                check -= diff;

            DoMeleeAttackIfReady();
        }
    };

    CreatureAI* GetAI(Creature* creature) const override
    {
        return new npc_orc_scoutAI(creature);
    }
};

//Strangle Vine
class npc_strangle_vine : public CreatureScript
{
    public:
        npc_strangle_vine() : CreatureScript("npc_strangle_vine") { }

    struct npc_strangle_vineAI : public Scripted_NoMovementAI
    {
        npc_strangle_vineAI(Creature* creature) : Scripted_NoMovementAI(creature) { }

        void Reset() override
        {

        }

        void OnCharmed(bool /*apply*/) override
        {
        }

        void PassengerBoarded(Unit* passenger, int8 /*seatId*/, bool apply) override
        {
            if (passenger->GetTypeId() != TYPEID_UNIT)
                return;
            if (apply)
                passenger->CastSpell(passenger, SPELL_VISUAL_VILE_CAPTURE, true);
            else if (!me->IsAlive() && urand(0, 1))
            {
                // C-L2b (L2 E2): the vine was killed and this scout came too late, "about half live and thank you while
                // the other half die" (quest_14236 comment 2010-12-10 [+18]). Ours: the even split and the 30 s corpse
                // (the accessory is TEMPSUMMON_MANUAL_DESPAWN: without it the bodies pile up with every vine respawn).
                // The kill waits for the next update: we are inside Vehicle::RemovePassenger here.
                passenger->RemoveAura(SPELL_VISUAL_VILE_CAPTURE);
                passenger->AddDelayedEvent(500, [passenger]() -> void
                {
                    if (!passenger->IsAlive())
                        return;
                    passenger->Kill(passenger);
                    if (Creature* scout = passenger->ToCreature())
                        scout->DespawnOrUnsummon(30000);
                });
            }
            else
            {
                passenger->RemoveAura(SPELL_VISUAL_VILE_CAPTURE);
                sCreatureTextMgr->SendChat(passenger->ToCreature(), TEXT_GENERIC_0);
                passenger->HandleEmoteCommand(EMOTE_SAFE_ORC);
                passenger->GetMotionMaster()->MovePoint(0, 606.6343f, 2785.689f, 88.11332f);
                passenger->ToCreature()->DespawnOrUnsummon(15000);
            }
                
        }

        void UpdateAI(uint32 diff) override
        {
            DoMeleeAttackIfReady();
        }
    };

    CreatureAI* GetAI(Creature* creature) const override
    {
        return new npc_strangle_vineAI(creature);
    }
};

//Weed Whacker 
class spell_weed_whacker : public SpellScriptLoader
{
public:
    spell_weed_whacker() : SpellScriptLoader("spell_weed_whacker") { }

    class spell_weed_whacker_SpellScript : public SpellScript
    {
        PrepareSpellScript(spell_weed_whacker_SpellScript);

        void HandleScript(SpellEffIndex effIndex)
        {
            PreventHitDefaultEffect(effIndex);

            Unit* caster =  GetCaster();
            if (!caster || caster->GetTypeId() != TYPEID_PLAYER)
                return;

            // Usable (on and off) until the quest is turned in: the 100th plant completes it, and the player may still be in the vale.
            QuestStatus const status = caster->ToPlayer()->GetQuestStatus(QUEST_WEED_WHACKER);
            if (status != QUEST_STATUS_INCOMPLETE && status != QUEST_STATUS_COMPLETE)
                return;

            if (caster->HasAura(SPELL_WEED_WHACKER))
            {
                caster->RemoveAura(SPELL_WEED_WHACKER);
                caster->RemoveAura(SPELL_WEED_WHACKER_BUF);
            }else
            {
                //caster->CastSpell(caster, 68216, true); // summon bunny
                //bunny cast channel on plr 68214 
                //if (TempSummon* summon = caster->GetMap()->SummonCreature(35903, *caster))
                //{
                //    summon->CastSpell(caster, 68214, true);
                //    summon->CastSpell(caster, 68217, true);
                //}

                caster->CastSpell(caster, SPELL_WEED_WHACKER, true);
                caster->CastSpell(caster, SPELL_WEED_WHACKER_BUF, true);
            }
        }

        void Register() override
        {
            OnEffectHitTarget += SpellEffectFn(spell_weed_whacker_SpellScript::HandleScript, EFFECT_0, SPELL_EFFECT_DUMMY);
        }
    };

    SpellScript* GetSpellScript() const override
    {
        return new spell_weed_whacker_SpellScript();
    }
};

// 68213 Weed Whacker, the tick of the 68212 aura (every 0.5 s): "Inflict 200 damage to all deadly plants within 2 yards"
// - Freezya (35897) scales to the player's level and keeps that level's full armour (base armour = mitigation / 2.6),
//   so the physical 200 comes down to ~144 (1 - 1/3.6) against a plant with 152 health at level 10 and 233 at 13:
//   the damage is doubled before armour (~289), one tick per plant up to level 14;
// - the 2 yards (plus the plant's 0.75-1.5 combat reach) are less than the 5.6 yards a player covers per tick at the
//   aura's +60% run speed: plants within 5 yards of the player are added, so walking by or through one always hits it.
class spell_weed_whacker_tick : public SpellScriptLoader
{
public:
    spell_weed_whacker_tick() : SpellScriptLoader("spell_weed_whacker_tick") { }

    class spell_weed_whacker_tick_SpellScript : public SpellScript
    {
        PrepareSpellScript(spell_weed_whacker_tick_SpellScript);

        void AddNearbyPlants(std::list<WorldObject*>& targets)
        {
            Unit* caster = GetCaster();
            if (!caster)
                return;

            std::list<Creature*> plants;
            caster->GetCreatureListWithEntryInGrid(plants, NPC_FREEZYA, 10.0f);
            for (Creature* plant : plants)
            {
                if (!plant->IsAlive() || caster->GetExactDist(plant) > 5.0f || !caster->IsValidAttackTarget(plant)
                    || !caster->IsWithinLOSInMap(plant))
                    continue;

                if (std::find(targets.begin(), targets.end(), plant) == targets.end())
                    targets.push_back(plant);
            }
        }

        void DoubleDamage(SpellEffIndex /*effIndex*/)
        {
            SetHitDamage(GetHitDamage() * 2);
        }

        void Register() override
        {
            OnObjectAreaTargetSelect += SpellObjectAreaTargetSelectFn(spell_weed_whacker_tick_SpellScript::AddNearbyPlants, EFFECT_0, TARGET_UNIT_SRC_AREA_ENEMY);
            OnObjectAreaTargetSelect += SpellObjectAreaTargetSelectFn(spell_weed_whacker_tick_SpellScript::AddNearbyPlants, EFFECT_1, TARGET_UNIT_SRC_AREA_ENEMY);
            OnEffectHitTarget += SpellEffectFn(spell_weed_whacker_tick_SpellScript::DoubleDamage, EFFECT_1, SPELL_EFFECT_SCHOOL_DAMAGE);
        }
    };

    SpellScript* GetSpellScript() const override
    {
        return new spell_weed_whacker_tick_SpellScript();
    }
};

/*
ServerToClient: SMSG_ON_MONSTER_MOVE (0x6E17) Length: 182 ConnectionIndex: 2 Time: 08/07/2012 10:46:08.603 Type: Unknown Opcode Type Number: 69708
GUID: Full: 0xF1508EE900066DF4 Type: Vehicle Entry: 36585 Low: 421364
Toggle AnimTierInTrans: False
Position: X: 867.7984 Y: 2821.093 Z: 108.3891
Move Ticks: 33381247
Spline Type: Normal (0)
Spline Flags: Walkmode, Parabolic (35651584)
Move Time: 47733
Vertical Speed: 7.431631
Async-time in ms: 45413
Waypoints: 32
Waypoint Endpoint: X: 1079.168 Y: 3239.45 Z: 81.53538
[0] Waypoint: X: 1080.983 Y: 3235.022 Z: 82.71225
[1] Waypoint: X: 1080.983 Y: 3222.522 Z: 86.21225
[2] Waypoint: X: 1071.483 Y: 3201.772 Z: 88.21225
[3] Waypoint: X: 1064.483 Y: 3190.772 Z: 88.96225
[4] Waypoint: X: 1047.733 Y: 3181.772 Z: 89.71225
[5] Waypoint: X: 1032.233 Y: 3166.522 Z: 89.71225
[6] Waypoint: X: 1020.983 Y: 3152.772 Z: 87.71225
[7] Waypoint: X: 1009.983 Y: 3138.272 Z: 83.96225
[8] Waypoint: X: 1000.733 Y: 3123.272 Z: 81.21225
[9] Waypoint: X: 991.7334 Y: 3115.522 Z: 80.21225
[10] Waypoint: X: 977.4834 Y: 3112.022 Z: 79.71225
[11] Waypoint: X: 954.7334 Y: 3111.522 Z: 80.71225
[12] Waypoint: X: 936.7334 Y: 3109.522 Z: 81.46225
[13] Waypoint: X: 921.7334 Y: 3100.772 Z: 79.46225
[14] Waypoint: X: 910.2334 Y: 3091.522 Z: 77.71225
[15] Waypoint: X: 891.2334 Y: 3076.522 Z: 75.71225
[16] Waypoint: X: 875.9834 Y: 3058.272 Z: 71.96225
[17] Waypoint: X: 867.2334 Y: 3040.272 Z: 68.21225
[18] Waypoint: X: 859.2334 Y: 3017.522 Z: 66.46225
[19] Waypoint: X: 861.9834 Y: 2996.522 Z: 65.96225
[20] Waypoint: X: 868.4834 Y: 2978.772 Z: 64.96225
[21] Waypoint: X: 879.2334 Y: 2964.772 Z: 63.96225
[22] Waypoint: X: 898.9834 Y: 2944.772 Z: 64.46225
[23] Waypoint: X: 916.2334 Y: 2930.272 Z: 64.96225
[24] Waypoint: X: 925.7334 Y: 2916.772 Z: 65.96225
[25] Waypoint: X: 926.2334 Y: 2893.772 Z: 69.46225
[26] Waypoint: X: 911.9834 Y: 2882.772 Z: 71.21225
[27] Waypoint: X: 897.9834 Y: 2867.772 Z: 74.46225
[28] Waypoint: X: 894.7334 Y: 2858.522 Z: 77.21225
[29] Waypoint: X: 892.2334 Y: 2848.022 Z: 83.96225
[30] Waypoint: X: 886.2334 Y: 2836.772 Z: 92.21225
*/
class npc_bastia : public CreatureScript
{
public:
    npc_bastia() : CreatureScript("npc_bastia") { }

    CreatureAI* GetAI(Creature* creature) const override
    {
        return new npc_bastiaAI (creature);
    }

    struct npc_bastiaAI : public npc_escortAI
    {
        npc_bastiaAI(Creature* creature) : npc_escortAI(creature) {}

        bool PlayerOn;
        void Reset() override
        {
             PlayerOn       = false;
        }

        void OnCharmed(bool /*apply*/) override
        {
        }


        void PassengerBoarded(Unit* who, int8 /*seatId*/, bool apply) override
        {
            if (!apply || who->GetTypeId() != TYPEID_PLAYER)
                return;

             PlayerOn = true;
             Start(false, true, who->GetGUID());
        }

        // The ride keeps going through the SI:7 (B20, 14240 To the Cliffs; also 39152 on 25100 Let's Ride).
        // Retail Bastia is attackable (TDB 12.1 and 4.4.2 unit_flags 0; seat 6146 hides only the rider, 0x00100000),
        // so the SI:7 may strike it, but a scripted ride does not stop. npc_escortAI holds the next waypoint while the
        // creature has a victim, and its AttackStart chases (turns to) the attacker and its evade walks back to where the
        // fight began; Start() also strips the template's UNIT_FLAG_IMMUNE_TO_NPC. While a player rides, Bastia drops its
        // combat state, starts no attack of its own and skips the evade, so the path goes on.
        bool CarriesPlayer() const
        {
            if (Vehicle* kit = me->GetVehicleKit())
                for (auto const& seat : kit->Seats)
                    if (seat.second.Passenger.Guid.IsPlayer())
                        return true;
            return false;
        }

        void LeaveCombat()
        {
            if (me->getVictim())
                me->AttackStop();
            if (me->isInCombat())
                me->ClearInCombat();
        }

        void MoveInLineOfSight(Unit* who) override
        {
            if (CarriesPlayer())
                return;
            npc_escortAI::MoveInLineOfSight(who);
        }

        void AttackStart(Unit* who) override
        {
            if (CarriesPlayer())
                return;
            npc_escortAI::AttackStart(who);
        }

        void EnterEvadeMode() override
        {
            if (CarriesPlayer())
            {
                LeaveCombat();
                return;
            }
            npc_escortAI::EnterEvadeMode();
        }

        void UpdateEscortAI(uint32 const diff) override
        {
            if (CarriesPlayer())
                return;
            npc_escortAI::UpdateEscortAI(diff);
        }

        void WaypointReached(uint32 i) override
        {
            switch(i)
            {
                case 20:
                    if (me->GetEntry() == NPC_BASTIA_2)
                        return;
                    //no break
                case 48:    // for NPC_BASTIA_2
                    if (Player* player = GetPlayerForEscort())
                    {
                        SetEscortPaused(true);
                        player->ExitVehicle();
                    }
                    break;
            }
        }

        void UpdateAI(uint32 diff) override
        {
            if ((me->isInCombat() || me->getVictim()) && CarriesPlayer())
                LeaveCombat();

            npc_escortAI::UpdateAI(diff);
            
            if (PlayerOn)
            {
                if (Player* player = GetPlayerForEscort())
                    player->SetClientControl(me, 0);
                PlayerOn = false;
            }
        }
    };
};

class npc_gyrochoppa : public CreatureScript
{
public:
    npc_gyrochoppa() : CreatureScript("npc_gyrochoppa") { }

    CreatureAI* GetAI(Creature* creature) const override
    {
        return new npc_gyrochoppaAI (creature);
    }

    struct npc_gyrochoppaAI : public npc_escortAI
    {
        npc_gyrochoppaAI(Creature* creature) : npc_escortAI(creature) {}

        bool PlayerOn;
        void Reset() override
        {
             PlayerOn       = false;
        }

        void OnCharmed(bool /*apply*/) override
        {
        }


        void PassengerBoarded(Unit* who, int8 /*seatId*/, bool apply) override
        {
            if (!apply || who->GetTypeId() != TYPEID_PLAYER)
                return;

             PlayerOn = true;
             // F-B (walk WE W2): point 6 is the last waypoint, and the escort's end-of-line branch despawned the gyrochoppa on
             // the next update (DespawnAtEnd, ScriptedEscortAI.cpp:249-288), before the explosion's 1 s below; it ends there.
             SetDespawnAtEnd(false);
             Start(false, true, who->GetGUID());
             who->ToPlayer()->PlayDistanceSound(16422, who->ToPlayer());
        }

        void WaypointReached(uint32 i) override
        {
            switch(i)
            {
                case 6:
                    if (Player* player = GetPlayerForEscort())
                    {
                        SetEscortPaused(true);
                        player->ExitVehicle();
                        sCreatureTextMgr->SendChat(me, TEXT_GENERIC_0, player->GetGUID());
                    }

                    // C-L2b (L2 E7): ... and it blows up on the deck (wiki, Precious Cargo notes). Retail: 69081 "Precious Cargo:
                    // Force Cast from Gyrochoppa" makes the player cast 66127 "Up, Up & Away!: Kill Credit + Explosion"; cast by
                    // the gyrochoppa on itself the spell shows its explosion and its KILL_CREDIT effect (target: the caster, a
                    // creature) gives nobody 50046 (Spell::EffectKillCredit takes players only). Ours: who casts it. Before, the
                    // gyrochoppa vanished one update after the player's drop (the escort's end of line); it now stays for the
                    // explosion and goes 1 s later (SetDespawnAtEnd(false) at boarding).
                    SetEscortPaused(true);
                    me->CastSpell(me, SPELL_UP_UP_AWAY_KILL_CREDIT, true);
                    me->DespawnOrUnsummon(1000);
                    break;
            }
        }

        void UpdateAI(uint32 diff) override
        {
            npc_escortAI::UpdateAI(diff);
            
            if (PlayerOn)
            {
                if (Player* player = GetPlayerForEscort())
                    player->SetClientControl(me, 0);
                PlayerOn = false;
            }
        }
    };
};

// ---------------------------------------------------------------------------------------------------------------
// C-L2b (Lost Isles L2 E3 / E6): the Vengeance Wake's rope ladders, Gallywix's own Sling Rocket.
// ---------------------------------------------------------------------------------------------------------------
enum LostIslesL2bData
{
    SPELL_L2B_ROPE_LADDER_A_COVER   = 68838,    // Warchief's Revenge: Rope Ladder A - Cover (GO 196396)
    SPELL_L2B_ROPE_LADDER_B_COVER   = 68840,    // Warchief's Revenge: Rope Ladder B - Cover (GO 196397)
    SPELL_L2B_ROPE_LADDER_A         = 68488,    // Warchief's Revenge: Rope Ladder A (JUMP_DEST, spell_target_position)
    SPELL_L2B_ROPE_LADDER_B         = 68489,    // Warchief's Revenge: Rope Ladder B (JUMP_DEST, spell_target_position)
};

// 68838 / 68840 "Warchief's Revenge: Rope Ladder A/B - Cover": the player who clicks a Rope Ladder 196396 / 196397 at the
// Vengeance Wake's hull (GO type 22, phase mask 1032) casts it on himself (GameObject::Use keeps the user as caster). Its only
// effect is a SCRIPT_EFFECT, which nothing handled: the click did nothing and a player in the sea by the ships could not get
// back aboard. Now he climbs: he casts the matching jump 68488 / 68489 (JUMP_DEST to spell_target_position, the lower deck
// beside each ladder). Sourced: the GO -> spell -> jump pairing (names, id block); the destinations are MoP's rows (MoPCore
// lineage, in neither TDB). MoP: loi_spell_rope_ladder_cover (ledger 237).
class spell_lost_isles_rope_ladder_cover : public SpellScript
{
    PrepareSpellScript(spell_lost_isles_rope_ladder_cover);

    void HandleScript(SpellEffIndex /*effIndex*/)
    {
        Unit* target = GetHitUnit();
        if (!target || !target->IsPlayer() || target->GetVehicle())
            return;

        target->CastSpell(target, GetSpellInfo()->Id == SPELL_L2B_ROPE_LADDER_A_COVER ? SPELL_L2B_ROPE_LADDER_A : SPELL_L2B_ROPE_LADDER_B, true);
    }

    void Register() override
    {
        OnEffectHitTarget += SpellEffectFn(spell_lost_isles_rope_ladder_cover::HandleScript, EFFECT_0, SPELL_EFFECT_SCRIPT_EFFECT);
    }
};

// 36514 Sling Rocket, Gallywix's own (14244 Up, Up & Away!). On accept the player summons Trade Prince Gallywix 36513 (68815,
// personal, 60 s); after his three yells he runs to the Rocket Sling and casts 68819, which makes him cast 68817: this rocket
// appears 7.5 yd above the sling (spell_target_position, sniffed). Then (wiki: "Gallywix runs to the rocket sling and takes
// off") he boards it, it climbs about 90 yd and flies off south-southeast, away from the player's own route east to the
// Landing Site, and both are gone. Before, nothing cast 68819 and Gallywix just vanished at the sling.
//  - 68817's SummonProperties 3054 carry PERSONAL_SPAWN: Map::SummonCreature makes the rocket visible to its summoner's GUID,
//    a creature, so to nobody. The rocket takes Gallywix's viewers (the player who accepted) instead.
//  - The rocket is an active object while it flies: its route ends about 430 yd from the player's landing, beyond the ~90 yd
//    in which cells update.
//  - Two straight MovePoint legs without path finding (one spline segment each, no MoveSmoothPath compression); the course is
//    over the sea and the shore at z 220-330, where Legion has no spawn above z 200 (the ground under it is z 114-125).
//  - It ends with its rider: at the end of the route, when Gallywix leaves the seat (his 60 s run out, about 8 s after the
//    planned end), or 30 s after the summon at the latest (68817 is infinite and nothing else removes it).
// Ours: the boarding (VehicleId 525 is MoP's: both TDBs have 0; 7.3.5 Vehicle 525 / seat 6028 match the player's rocket's
// 524 / 6026), the course, the speed and the timings. MoP: loi_npc_gallywix_rocket (ledger 248).
struct npc_lost_isles_gallywix_sling_rocket : public ScriptedAI
{
    enum
    {
        NPC_L2B_GALLYWIX_UP_UP_AND_AWAY = 36513,
        POINT_L2B_CLIMB                 = 1,
        POINT_L2B_AWAY                  = 2,
    };

    explicit npc_lost_isles_gallywix_sling_rocket(Creature* creature) : ScriptedAI(creature) { }

    void Reset() override
    {
        me->SetReactState(REACT_PASSIVE);
        me->SetCanFly(true);
        me->SetDisableGravity(true);
    }

    void IsSummonedBy(Unit* summoner) override
    {
        // Who sees the rocket is who sees its summoner (the summoner's own list is empty for a world NPC: then everybody)
        GuidUnorderedSet viewers;
        summoner->GetMustBeVisibleForPlayersList(viewers);
        me->RemovePlayerFromPersonnalVisibilityList(summoner->GetGUID());
        me->AddPlayersInPersonnalVisibilityList(viewers);
        me->UpdateObjectVisibility();
        me->setActive(true);

        if (summoner->IsCreature() && summoner->GetEntry() == NPC_L2B_GALLYWIX_UP_UP_AND_AWAY)
            _gallywixGUID = summoner->GetGUID();

        // boarding on the next update, outside the summoning spell's effect handler
        _seatTimer = 200;
        _failsafeTimer = 30000;
    }

    void AttackStart(Unit* /*who*/) override { }
    void EnterEvadeMode() override { }
    void OnCharmed(bool /*apply*/) override { }

    void PassengerBoarded(Unit* who, int8 /*seatId*/, bool apply) override
    {
        if (apply || _finished || who->GetGUID() != _gallywixGUID)
            return;

        // Gallywix left the seat before the end (his 60 s summon ran out): no empty rocket flying on
        _finished = true;
        me->DespawnOrUnsummon();
    }

    void MovementInform(uint32 type, uint32 id) override
    {
        if (type != POINT_MOTION_TYPE || _finished)
            return;

        if (id == POINT_L2B_CLIMB)
            me->GetMotionMaster()->MovePoint(POINT_L2B_AWAY, AwayPos, false, FlightSpeed);
        else if (id == POINT_L2B_AWAY)
            Finish();
    }

    void UpdateAI(uint32 diff) override
    {
        if (_finished)
            return;

        if (_failsafeTimer <= diff)
        {
            Finish();
            return;
        }
        _failsafeTimer -= diff;

        if (_seatTimer)
        {
            if (_seatTimer > diff)
            {
                _seatTimer -= diff;
                return;
            }
            _seatTimer = 0;

            Creature* gallywix = ObjectAccessor::GetCreature(*me, _gallywixGUID);
            if (gallywix && gallywix->IsAlive())
            {
                gallywix->GetMotionMaster()->Clear();
                gallywix->StopMoving();
                gallywix->EnterVehicle(me, 0, true);
                _launchTimer = 2000;    // seat 6028 boarding jump from the sling, 7.5 yd up
            }
            else
                Finish();       // Gallywix gone before boarding: no empty rocket flying the course
            return;
        }

        if (_launchTimer)
        {
            if (_launchTimer > diff)
            {
                _launchTimer -= diff;
                return;
            }
            _launchTimer = 0;
            me->GetMotionMaster()->MovePoint(POINT_L2B_CLIMB, ClimbPos, false, FlightSpeed);
        }
    }

private:
    void Finish()
    {
        _finished = true;
        if (Creature* gallywix = ObjectAccessor::GetCreature(*me, _gallywixGUID))
            gallywix->DespawnOrUnsummon();
        me->DespawnOrUnsummon();
    }

    // From the summon spot (878.42, 2740.18, 130.784): 90 yd up and 40 yd south-east, then 367 yd south-southeast up to z 330
    static Position const ClimbPos;
    static Position const AwayPos;
    static constexpr float FlightSpeed = 35.0f;    // MoP's flight rate 5 x 7 yd/s: about 13 s for the whole course

    ObjectGuid _gallywixGUID;
    uint32 _seatTimer = 0;
    uint32 _launchTimer = 0;
    uint32 _failsafeTimer = 30000;
    bool _finished = false;
};

Position const npc_lost_isles_gallywix_sling_rocket::ClimbPos = { 853.42f, 2710.18f, 220.78f, 0.0f };
Position const npc_lost_isles_gallywix_sling_rocket::AwayPos  = { 533.42f, 2530.18f, 330.0f, 0.0f };

// Meet Me Up Top: Quest Phase Controller Aura
// castom phaser. Blizz use it for remove phase 8 | 4 by i did it by removing them at spell_area... so just set phase logic
class spell_mmut_phase_controller : public SpellScriptLoader
{
    public:
        spell_mmut_phase_controller() : SpellScriptLoader("spell_mmut_phase_controller") { }

        class spell_mmut_phase_controller_AuraScript : public AuraScript
        {
            PrepareAuraScript(spell_mmut_phase_controller_AuraScript);

            void OnApply(AuraEffect const* aurEff, AuraEffectHandleModes /*mode*/)
            {
                Unit* owner = GetUnitOwner();
                if (!owner || owner->GetTypeId() != TYPEID_PLAYER)
                    return;

                owner->ToPlayer()->GetPhaseMgr().RegisterPhasingAuraEffect(aurEff);    
                owner->UpdateObjectVisibility();
            }

            void OnRemove(AuraEffect const* aurEff, AuraEffectHandleModes /*mode*/)
            {
                Unit* owner = GetUnitOwner();
                if (!owner  || owner->GetTypeId() != TYPEID_PLAYER)
                    return;

                owner->ToPlayer()->GetPhaseMgr().UnRegisterPhasingAuraEffect(aurEff);
                owner->UpdateObjectVisibility();
            }

            void Register() override
            {
                AfterEffectApply += AuraEffectRemoveFn(spell_mmut_phase_controller_AuraScript::OnApply, EFFECT_0, SPELL_AURA_DUMMY, AURA_EFFECT_HANDLE_REAL);
                AfterEffectRemove += AuraEffectRemoveFn(spell_mmut_phase_controller_AuraScript::OnRemove, EFFECT_0, SPELL_AURA_DUMMY, AURA_EFFECT_HANDLE_REAL);
            }
        };

        AuraScript* GetAuraScript() const override
        {
            return new spell_mmut_phase_controller_AuraScript();
        }
};


//Chain Lightning trall
class spell_trall_chain_lightning : public SpellScriptLoader
{
public:
    spell_trall_chain_lightning() : SpellScriptLoader("spell_trall_chain_lightning") { }

    class spell_trall_chain_lightning_SpellScript : public SpellScript
    {
        PrepareSpellScript(spell_trall_chain_lightning_SpellScript);

        void HandleScript(SpellEffIndex effIndex)
        {
            PreventHitDefaultEffect(effIndex);

            Unit* caster =  GetCaster();
            if (!caster)
                return;

            Unit* target = GetHitUnit();
            if (!target || target->GetTypeId() == TYPEID_PLAYER)
                return;

            if (944.0f > target->GetPositionX() || 1030.0f < target->GetPositionX())
                target->CastSpell(target, SPELL_VISUAL_FLAME_AFTER_LIGHTING, true);
        }

        void FilterTargets(std::list<WorldObject*>& targets)
        {
            Unit* caster =  GetCaster();
            if (!caster)
                return;

            for (std::list<WorldObject*>::iterator itr = targets.begin(); itr != targets.end();)
            {
                if (983.0f < (*itr)->GetPositionX())    //left
                {
                    if (m_scriptSpellId == SPELL_TRALL_CHAIN_LIGHTING_LEFT)
                        ++itr;
                    else
                        targets.erase(itr++);
                }else
                {
                    if (m_scriptSpellId == SPELL_TRALL_CHAIN_LIGHTING_RIGHT)
                        ++itr;
                    else
                        targets.erase(itr++);
                }
            }
        }

        void Register() override
        {
            OnObjectAreaTargetSelect += SpellObjectAreaTargetSelectFn(spell_trall_chain_lightning_SpellScript::FilterTargets, EFFECT_0, TARGET_UNIT_NEARBY_ENTRY);
            OnEffectHitTarget += SpellEffectFn(spell_trall_chain_lightning_SpellScript::HandleScript, EFFECT_0, SPELL_EFFECT_DUMMY);
        }
    };

    SpellScript* GetSpellScript() const override
    {
        return new spell_trall_chain_lightning_SpellScript();
    }
};

class npc_cyclone_of_the_elements : public CreatureScript
{
public:
    npc_cyclone_of_the_elements() : CreatureScript("npc_cyclone_of_the_elements") { }

    CreatureAI* GetAI(Creature* creature) const override
    {
        return new npc_cyclone_of_the_elementsAI (creature);
    }

    struct npc_cyclone_of_the_elementsAI : public npc_escortAI
    {
        npc_cyclone_of_the_elementsAI(Creature* creature) : npc_escortAI(creature) {}

        bool PlayerOn;
        bool onFinish;
        void Reset() override
        {
             PlayerOn       = false;
             onFinish       = false;
        }

        void OnCharmed(bool /*apply*/) override
        {

        }

        void PassengerBoarded(Unit* who, int8 /*seatId*/, bool apply) override
        {
            if (who->GetTypeId() != TYPEID_PLAYER)
                return;

            // C-L2a (L2 E4): the cyclone ends with its rider. Before, a rider who left it in mid-loop (abandon, death) left it
            // circling the ships with nobody on it for as long as he stayed within 50 yd of it. Ours.
            if (!apply)
            {
                me->DespawnOrUnsummon(1000);
                return;
            }

             PlayerOn = true;
             Start(false, true, who->GetGUID());
             who->ToPlayer()->PlayDistanceSound(16424, who->ToPlayer());
        }

        // C-L2a (L2 E4): the flight to the Wild Overlook has begun (14243 complete)
        bool IsFinishing() const { return onFinish; }

        // F-B (walk WE W1): fly to waypoint 'pointId' next. SetNextWaypoint(id) leaves CurrentWP on the point after 'id', and
        // npc_escortAI::MovementInform advances it once more after WaypointReached returns (ScriptedEscortAI.cpp:383-391), so
        // naming the target itself skipped two points: the loop went on at 6 instead of 4, and the flight to the Overlook
        // left out 26-27 (the climb out of the loop) and went straight down to 28 above the water. script_waypoint 36178 is
        // numbered 1-34 without gaps.
        void FlyToWaypointNext(uint32 pointId)
        {
            SetNextWaypoint(pointId - 2, false, false);
        }

        void WaypointReached(uint32 i) override
        {
            switch(i)
            {
                // last point of cycle: back to point 4, skipping the start by the deck
                case 25:
                    FlyToWaypointNext(4);
                    break;
                case 34:
                    if (Player* player = GetPlayerForEscort())
                        player->ExitVehicle();
                    break;
                default:
                {
                    if (onFinish)
                        break;
                    if (Player* player = GetPlayerForEscort())
                    {
                        if (player->GetQuestStatus(QUEST_WARCHIEF_REVENGE) == QUEST_STATUS_COMPLETE)
                        {
                            sCreatureTextMgr->SendChat(me, TEXT_GENERIC_0, player->GetGUID());
                            FlyToWaypointNext(26);
                            onFinish = true;
                        }
                    }
                    break;
                }
            }
        }

        void UpdateAI(uint32 diff) override
        {
            npc_escortAI::UpdateAI(diff);
            
            if (PlayerOn)
            {
                if (Player* player = GetPlayerForEscort())
                    player->SetClientControl(me, 0);
                PlayerOn = false;
            }
        }
    };
};

// ---------------------------------------------------------------------------------------------------------------
// C-L2a (Lost Isles L2 E1 / E4 / E5): the 14238 scout leaves with his aura, the 14243 cyclone lets an abandoning rider
// go, and the rides of 14243 / 14244 put a player who logged out on them down where the ride would have.
// ---------------------------------------------------------------------------------------------------------------
#include "../../EasternKingdoms/Zones/zone_hillsbrad_scene.h"   // HoldInAir, ScheduleGravityRestore: a scripted set-down from the air
#include <mutex>
#include <unordered_map>
#include <unordered_set>
#include <vector>

enum LostIslesL2aData
{
    QUEST_L2A_WARCHIEFS_REVENGE     = 14243,
    QUEST_L2A_UP_UP_AND_AWAY        = 14244,

    NPC_L2A_ORC_SCOUT_COMPANION     = 36100,    // summoned by 68336, which 68338's effect 1 force-casts
    NPC_L2A_CYCLONE                 = 36178,    // npc_cyclone_of_the_elements
    NPC_L2A_SLING_ROCKET            = 36505,    // npc_sling_rocket

    SPELL_L2A_SUMMON_CYCLONE        = 68408,    // Warchief's Revenge: Summon Cyclone (vehicle summon, the player rides it by 68436)

    // F-B (walk WG W2): the L5 rides
    NPC_FB_OLD_FRIENDS_BOMBER       = 38918,    // 25023 Old Friends: Sassy's Flying Bomber (npc_flying_bomber)
    SPELL_FB_PARACHUTE              = 73429,    // "Parachute": feather fall, no duration, ends on landing (AURA_INTERRUPT_FLAG_LANDING)
};

// Where the L2a set-downs put a player. The deck spot is 3.4 yd from the deck Thrall 36161 (spawn 190107), who starts 14243
// (MoP's CycloneAbandonPos); the Overlook spot is the cyclone's landing, 11 yd from the 14243 ender 36188 (spawn 190064; MoP's
// CycloneOverlookPos, script_waypoint 36178 point 34 is 3 yd from it); the sling spot is 3.3 yd from the Rocket Sling GO 196439
// (spawn 101262; MoP's RocketSlingPos). Facing: the deck spot faces Thrall.
static Position const L2aDeckPos     = { 977.5f, 3822.5f, 11.3f, 0.18f };
static Position const L2aOverlookPos = { 871.797f, 2768.51f, 119.17f, 3.0f };
static Position const L2aSlingPos    = { 876.0f, 2743.0f, 122.6f, 5.0f };
// F-B: the Warchief's Lookout, where the Old Friends bomber sets its rider down (script_waypoint 38918 point 25, 1584.9 2684.9,
// 5 yd above the slope): 8.3 yd south of the 25023 ender Bamm Megabomb 38935 (spawn 242408, 1582.86 2722.31 83.22), on the
// ground (5.4.8 terrain 83.5 there, no vmap surface; Bamm's spawn z matches the same data), facing him.
static Position const L2aLookoutPos  = { 1583.0f, 2714.0f, 83.6f, 1.59f };

// The cyclone's whole loop (script_waypoint 36178 points 1-25) lies within 141 yd of the deck spot; the Vicious Vale (the nearest
// place a player does other quests) is 260 yd away
static float const L2aShipRange = 200.0f;

// 68338 Infrared = Infradead (14238): the player's Orc Scout 36100 goes with the aura. spell_area 68338 (4720, 14238, status
// 2|8 = incomplete + complete, from S-L12's 2026_12_23_11; before it, status 8: the aura goes at the tenth assassin) removes
// it on abandon and at the hand-in, and Kilag's "I... lost my scout" option removes it
// before casting 68344 again; nothing despawned the scout (68345's 68337 Despawn Orc Scout is a script effect without a
// handler), so the old scout stayed, beside the new one. The scout is a guardian in the player's m_Controlled (SummonProperties
// 2341: ALLY, title 2): its GUIDs are taken now and the scouts despawned on the player's next update, on his map's thread
// (the abandon and gossip handlers that remove the aura run on the world thread); a scout summoned after the removal (the
// option's new one) is not among them; nor is a second new scout possible: spell_area autocast (SetQuestUpdate, zone/area
// updates) casts 68338 only while the player lacks it, and the option's remove and 68344 run in one linked SmartAI pass.
// Source: MoP dossier L2 rows 7 (wiki: return to Kilag for a new scout) and 8 (Wowhead; reward spell 68345 -> 68337 Despawn
// Orc Scout); after MoP's loi_aura_infrared_orc_scout (ledger 167 / 240).
class spell_lost_isles_infrared_orc_scout : public AuraScript
{
    PrepareAuraScript(spell_lost_isles_infrared_orc_scout);

    void AfterRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        Player* player = GetTarget()->ToPlayer();
        if (!player || !player->IsInWorld() || player->GetSession()->PlayerLogout())
            return;     // a logout unsummons the player's guardians itself

        std::vector<ObjectGuid> scouts;
        for (ObjectGuid const& guid : player->m_Controlled)
            if (guid.IsCreature() && guid.GetEntry() == NPC_L2A_ORC_SCOUT_COMPANION)
                scouts.push_back(guid);

        if (scouts.empty())
            return;

        player->AddDelayedEvent(1, [player, scouts]() -> void
        {
            if (!player->IsInWorld())
                return;

            for (ObjectGuid const& guid : scouts)
                if (Creature* scout = ObjectAccessor::GetCreature(*player, guid))
                    scout->DespawnOrUnsummon();
        });
    }

    void Register() override
    {
        AfterEffectRemove += AuraEffectRemoveFn(spell_lost_isles_infrared_orc_scout::AfterRemove, EFFECT_0, SPELL_AURA_DUMMY, AURA_EFFECT_HANDLE_REAL);
    }
};

// Logout set-downs (player_lost_isles_l2a_rides): written at logout on the rider's map thread, read at login on the world thread
static std::mutex L2aSetDownLock;
static std::unordered_map<ObjectGuid, Position> L2aSetDowns;

// 14243 Warchief's Revenge and 14244 Up, Up & Away!: the player can't leave either ride (no exit on seat 5746 / 6026), so
// (a) abandoning 14243 on the cyclone left him circling the ships for good, and (b) a logout on either ride brought him back in
// the air, where the cyclone or rocket had been (up to 175 yd over the strait on the way to the Overlook, 207 yd on the
// rocket), to fall. Each is put where its ride would have set him down or back at its start. All ours, after MoP's
// loi_player_lost_isles_quest_exits (ledger 238 / 245 / 249):
//  - Abandon 14243 on the cyclone during the loop: off the cyclone, onto the deck beside Thrall, who offers it again. Not on the
//    flight to the Overlook (the quest is complete then and the flight ends at its ender).
//  - Logout on the cyclone during the loop: back on the deck, and a new cyclone 2 s after login (68408, the accept's own spell),
//    so the kills done stay and the loop goes on; the same for a player who logs in anywhere within 200 yd of the ships with
//    14243 incomplete and no cyclone (a logout that was not recorded: a server restart in between).
//  - Logout on the cyclone with 14243 complete: at the Overlook landing.
//  - Logout on the sling rocket (14244 incomplete, the credit comes at the landing): back at the Rocket Sling to fly again.
// F-B (walk WG W2; after MoP): the L5 rides had nothing of the kind. Player::SaveToDB keeps the vehicle's position, so
// a relog on Sassy's Old Friends bomber 38918 (25023) or the Pride of Kezan 39074 (25066) brought him back high over the island
// or the sea to fall (the exit's parachute, spell_linked_spell -73427 -> 73429, does not fire at logout).
//  - Logout on the bomber: at the Lookout, where its flight ends (L2aLookoutPos, beside the 25023 ender Bamm).
//  - Any other login on map 648 more than 10 yd above the ground or water and on no ride (the Pride of Kezan, a bomber logout
//    that was not recorded, a fall cut by a disconnect): the Parachute 73429, as leaving the plane gives; the core takes it off
//    at the landing (Player::HandleFall, AURA_INTERRUPT_FLAG_LANDING). MoP's own watcher for the landing is not needed here.
//    A landing in water keeps it until the next landing (no CMSG_MOVE_FALL_LAND in water). Ours: the 10 yd (MoP's).
// Threads, as player_badlands_uncrashable: OnLogout runs on the map thread after the save and before the vehicle exit, so the
// ride is known there; OnLoadFromDB relocates the player before the client is told where he is (only the player and the set
// are touched); OnLogin (world thread) only queues the unrecorded fallback onto the player's next update, where the ground
// height can be read.
class player_lost_isles_l2a_rides : public PlayerScript
{
public:
    player_lost_isles_l2a_rides() : PlayerScript("player_lost_isles_l2a_rides") { }

    void OnQuestAbandon(Player* player, Quest const* quest) override
    {
        if (!quest || quest->GetQuestId() != QUEST_L2A_WARCHIEFS_REVENGE)
            return;

        // World thread (CMSG_QUEST_LOG_REMOVE_QUEST): the exit and the set-down on the player's next update
        player->AddDelayedEvent(1, [player]() -> void
        {
            if (!player->IsInWorld() || player->GetMapId() != 648)
                return;

            Unit* base = player->GetVehicleBase();
            Creature* cyclone = base ? base->ToCreature() : nullptr;
            if (!cyclone || cyclone->GetEntry() != NPC_L2A_CYCLONE)
                return;

            if (cyclone->IsAIEnabled)
                if (auto const* ai = dynamic_cast<npc_cyclone_of_the_elements::npc_cyclone_of_the_elementsAI const*>(cyclone->AI()))
                    if (ai->IsFinishing())
                        return;

            TC_LOG_DEBUG("scripts", "player_lost_isles_l2a_rides: %s abandoned 14243 on the cyclone, setting them down on the deck", player->GetName());

            // Gravity held over the exit's jump, the teleport 300 ms later (a teleport in the exit's tick leaves the client
            // stuck: the Hillsbrad camera helpers, Badlands' SetDownAtFuselight); the cyclone goes on its own (rider left)
            HoldInAir(player);
            player->ExitVehicle();
            player->AddDelayedEvent(300, [player]() -> void
            {
                if (player->IsInWorld() && !player->GetVehicle() && player->GetMapId() == 648 && !player->IsBeingTeleported()
                    && !player->GetSession()->PlayerLogout())
                {
                    player->SetFallInformation(0, L2aDeckPos.GetPositionZ());
                    player->NearTeleportTo(L2aDeckPos);
                }
                ScheduleGravityRestore(player);
            });
        });
    }

    void OnLogout(Player* player) override
    {
        if (player->GetMapId() != 648)
            return;

        Unit* base = player->GetVehicleBase();
        Creature* ride = base ? base->ToCreature() : nullptr;
        if (!ride)
            return;

        Position const* land = nullptr;
        if (ride->GetEntry() == NPC_L2A_CYCLONE)
            land = player->GetQuestStatus(QUEST_L2A_WARCHIEFS_REVENGE) == QUEST_STATUS_COMPLETE ? &L2aOverlookPos : &L2aDeckPos;
        else if (ride->GetEntry() == NPC_L2A_SLING_ROCKET)
            land = &L2aSlingPos;
        else if (ride->GetEntry() == NPC_FB_OLD_FRIENDS_BOMBER)
            land = &L2aLookoutPos;

        if (!land)
            return;

        TC_LOG_DEBUG("scripts", "player_lost_isles_l2a_rides: %s logged out on %u", player->GetName(), ride->GetEntry());

        std::lock_guard<std::mutex> guard(L2aSetDownLock);
        L2aSetDowns[player->GetGUID()] = *land;
    }

    void OnLoadFromDB(Player* player) override
    {
        Position land;
        {
            std::lock_guard<std::mutex> guard(L2aSetDownLock);
            auto itr = L2aSetDowns.find(player->GetGUID());
            if (itr == L2aSetDowns.end())
                return;
            land = itr->second;
            L2aSetDowns.erase(itr);
        }

        if (!player->IsAlive() || player->GetMapId() != 648)
            return;

        TC_LOG_DEBUG("scripts", "player_lost_isles_l2a_rides: %s logged out on a ride at %.1f %.1f %.1f, setting them down at %.1f %.1f %.1f",
            player->GetName(), player->GetPositionX(), player->GetPositionY(), player->GetPositionZ(),
            land.GetPositionX(), land.GetPositionY(), land.GetPositionZ());
        player->Relocate(land.GetPositionX(), land.GetPositionY(), land.GetPositionZ(), land.GetOrientation());
        player->SetFallInformation(0, land.GetPositionZ());
        // LoadFromDB stored the recall position at the saved spot
        player->SaveRecallPosition();
    }

    void OnLogin(Player* player) override
    {
        if (player->GetMapId() != 648)
            return;

        // World thread: the next Player::Update (map thread), before the client, still loading, can have fallen
        player->AddDelayedEvent(1, [player]() -> void
        {
            LoginFallback(player);
        });
    }

private:
    static bool CanBeSetDown(Player* player)
    {
        return player->IsInWorld() && player->IsAlive() && player->GetMapId() == 648 && !player->GetVehicle() && !player->isInFlight()
            && !player->IsBeingTeleported() && !player->GetSession()->PlayerLogout();
    }

    // Map thread. The recorded set-down (OnLoadFromDB) has already put the player on the ground; this covers a logout that was not
    // recorded (a restart in between), from the position alone, as MoP did, and gives a 14243 player on the deck his cyclone back.
    static void LoginFallback(Player* player)
    {
        if (!CanBeSetDown(player))
            return;

        float const toDeck = player->GetExactDist2d(L2aDeckPos.GetPositionX(), L2aDeckPos.GetPositionY());
        QuestStatus const revenge = player->GetQuestStatus(QUEST_L2A_WARCHIEFS_REVENGE);
        Position const* land = nullptr;
        bool reseat = false;

        if (revenge == QUEST_STATUS_INCOMPLETE && toDeck <= L2aShipRange)
        {
            // over the ships, in the sea or on the lower deck: up to Thrall, then a new cyclone
            reseat = true;
            if (toDeck > 25.0f || std::fabs(player->GetPositionZ() - L2aDeckPos.GetPositionZ()) > 8.0f)
                land = &L2aDeckPos;
        }
        else if (revenge == QUEST_STATUS_COMPLETE)
        {
            // still by the ships (the flight's first seconds), or high on the way to the Overlook
            float const toOverlook = player->GetExactDist2d(L2aOverlookPos.GetPositionX(), L2aOverlookPos.GetPositionY());
            if (toDeck <= L2aShipRange || (toOverlook >= 20.0f && toOverlook <= 1200.0f && HeightAboveGround(player) > 30.0f))
                land = &L2aOverlookPos;
        }
        else if (player->GetQuestStatus(QUEST_L2A_UP_UP_AND_AWAY) == QUEST_STATUS_INCOMPLETE)
        {
            float const toSling = player->GetExactDist2d(L2aSlingPos.GetPositionX(), L2aSlingPos.GetPositionY());
            if (toSling >= 15.0f && toSling <= 420.0f && HeightAboveGround(player) > 25.0f)
                land = &L2aSlingPos;
        }

        if (land)
        {
            TC_LOG_DEBUG("scripts", "player_lost_isles_l2a_rides: %s logged in at %.1f %.1f %.1f (unrecorded ride), setting them down at %.1f %.1f %.1f",
                player->GetName(), player->GetPositionX(), player->GetPositionY(), player->GetPositionZ(),
                land->GetPositionX(), land->GetPositionY(), land->GetPositionZ());
            HoldInAir(player);
            player->SetFallInformation(0, land->GetPositionZ());
            player->NearTeleportTo(*land);
            ScheduleGravityRestore(player);
        }
        else if (!reseat && HeightAboveGround(player) > 10.0f && !player->HasAura(SPELL_FB_PARACHUTE))
        {
            // F-B: still high in the air with no set-down of its own (the Pride of Kezan, ...): float down as from the plane
            TC_LOG_DEBUG("scripts", "player_lost_isles_l2a_rides: %s logged in %.1f yd up at %.1f %.1f %.1f, parachute",
                player->GetName(), HeightAboveGround(player), player->GetPositionX(), player->GetPositionY(), player->GetPositionZ());
            player->CastSpell(player, SPELL_FB_PARACHUTE, true);
        }

        if (!reseat)
            return;

        // The new cyclone 2 s on (MoP: 1 s; the client finishes loading, the set-down lands first), as the accept gives it:
        // 68408 summons it at the player and seats him; npc_cyclone_of_the_elements starts the loop at point 1, by the deck
        player->AddDelayedEvent(2000, [player]() -> void
        {
            if (!CanBeSetDown(player) || player->GetQuestStatus(QUEST_L2A_WARCHIEFS_REVENGE) != QUEST_STATUS_INCOMPLETE
                || player->GetExactDist2d(L2aDeckPos.GetPositionX(), L2aDeckPos.GetPositionY()) > 25.0f)
                return;

            TC_LOG_DEBUG("scripts", "player_lost_isles_l2a_rides: %s is back on the deck with 14243 open, new cyclone", player->GetName());
            player->CastSpell(player, SPELL_L2A_SUMMON_CYCLONE, true);
        });
    }

    // Height above the ground or water under the player (vmaps counted: a roof or the deck is ground); none found counts as high
    static float HeightAboveGround(Player* player)
    {
        float const below = player->GetMap()->GetWaterOrGroundLevel(player->GetPhases(), player->GetPositionX(), player->GetPositionY(),
            player->GetPositionZ());
        return below > INVALID_HEIGHT ? player->GetPositionZ() - below : 1000.0f;
    }
};

class npc_sling_rocket : public CreatureScript
{
public:
    npc_sling_rocket() : CreatureScript("npc_sling_rocket") { }

    CreatureAI* GetAI(Creature* creature) const override
    {
        return new npc_sling_rocketAI (creature);
    }

    struct npc_sling_rocketAI : public npc_escortAI
    {
        npc_sling_rocketAI(Creature* creature) : npc_escortAI(creature) {}

        // 14244 Up, Up & Away!: the rider's seat (vehicle 524, seat 6026) is a passenger seat without
        // VEHICLE_SEAT_FLAG_CAN_CONTROL, so boarding never charms the rocket to him and he keeps his own character as
        // mover. This AI used to call player->SetClientControl(me, 0) after boarding, as the rides with a control seat
        // in this file do (gyrochoppa 5706, cyclone 5746: there Unit::RemoveCharmedBy gives the control back at the
        // exit). Here nothing did: the client's active mover and viewpoint stayed on the rocket, and after the landing
        // the player could not move until a relog. The rocket takes nothing from its rider now, so every way off it
        // (landing, logout, death, the rocket despawning) leaves him in control.
        void Reset() override { }

        void OnCharmed(bool /*apply*/) override
        {

        }

        void PassengerBoarded(Unit* who, int8 /*seatId*/, bool apply) override
        {
            if (!apply || who->GetTypeId() != TYPEID_PLAYER)
                return;

             Start(false, true, who->GetGUID());
             who->ToPlayer()->PlayDistanceSound(2304, who->ToPlayer());
             me->CastSpell(me, SPELL_VISUAL_ROCKET_BLAST, true);
        }

        void WaypointReached(uint32 i) override
        {
            switch(i)
            {
                case 6:
                case 7:
                    me->CastSpell(me, SPELL_VISUAL_UP_UP_ROCKET, true);
                    break;
                case 8:
                    if (Player* player = GetPlayerForEscort())
                    {
                        player->ExitVehicle();
                        player->CastSpell(player, SPELL_UP_UP_AWAY_KILL_CREDIT, true);                        
                    }
                    break;
                default:
                    break;
            }
        }
    };
};

class npc_wild_clucker : public CreatureScript
{
public:
    npc_wild_clucker() : CreatureScript("npc_wild_clucker") { }

    CreatureAI* GetAI(Creature* creature) const override
    {
        return new npc_wild_cluckerAI (creature);
    }

    // 24671 Cluster Cluck (L3 E2). What the player sees (wiki Notes "watch the journey it takes all over the town before
    // landing by the poultryizer"): a fireworked clucker lights up, rockets straight up, flies Legion's 12-point loop over
    // the Town-in-a-Box (script_waypoint 38111, up to z 44.7) and comes down at the poultryizer (904.1 2334.1 6.0), where it
    // vanishes; it respawns on its own spot. Legion before: the loop went out as ground moves (no Flight row:
    // Creature::UpdateMovementFlags clears fly/gravity-off every update) at speed_fly/run 0.4 (~3 min), and a second
    // fireworks hit while it ran gave a second credit (Start refused, the credit line did not).
    // The flight is set at runtime with Creature::SetFlightMovement (as zone_badlands_stories' FlyAway), so the 95 wandering
    // cluckers keep their template movement; UpdateMovementFlags keeps a flight only while the creature is clear of the
    // ground, so it is lifted 1 yd before the take-off (under the fireworks visual). Ours: the 1 yd lift, the 10 yd
    // take-off, flight speed 2.0 (14 yd/s, ~40 s for the 500 yd loop), the untargetable flight and the 90 s failsafe.
    struct npc_wild_cluckerAI : public npc_escortAI
    {
        npc_wild_cluckerAI(Creature* creature) : npc_escortAI(creature) {}

        static uint32 const POINT_CLUCKER_TAKEOFF = 1000;
        static uint32 const CLUCKER_FAILSAFE_MS = 90 * IN_MILLISECONDS;

        bool _flying = false;
        uint32 _failsafe = 0;

        void Reset() override
        {
            if (!_flying)
                return;

            // back on its spawn after the despawn (Creature::Respawn calls Reset), or an aborted flight
            _flying = false;
            _failsafe = 0;
            Land();
            me->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE | UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);
            me->SetSpeed(MOVE_FLIGHT, me->GetCreatureTemplate()->speed_fly);
            me->InitializeReactState();
            me->setActive(false);
        }

        void Land()
        {
            me->SetFlightMovement(CreatureFlightMovementType::None);
            me->SetDisableGravity(false);
            me->SetCanFly(false);
            me->SetAnimTier(AnimTier::Ground);
        }

        void SpellHit(Unit* caster, SpellInfo const* spell) override
        {
            if (!caster || caster->GetTypeId() != TYPEID_PLAYER || spell->Id != SPELL_REMOTE_CONTROL_FIREWORKS)
                return;

            // one capture per clucker: a hit while it takes off or flies gives nothing
            if (_flying || HasEscortState(STATE_ESCORT_ESCORTING) || !me->IsAlive())
                return;

            Player *player = caster->ToPlayer();

            if (player->GetQuestStatus(QUEST_CLUSTER_CLUCK) != QUEST_STATUS_INCOMPLETE)
                return;

            player->KilledMonsterCredit(NPC_CLUSTER_CLUCK_KILL_CREDIT);
            me->SendPlaySound(6820, false);
            me->CastSpell(me, SPELL_CC_FIREWORKS_VISUAL, true);

            _flying = true;
            _failsafe = CLUCKER_FAILSAFE_MS;
            me->setActive(true);                // the loop leaves the shooter's 90 yd cells: keep it updating
            // IMMUNE_TO_NPC goes on after Start (MovementInform): Start would strip it and mark the escort as "had the flag"
            me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE | UNIT_FLAG_IMMUNE_TO_PC);
            me->SetUInt32Value(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_NONE);   // no second click in flight
            me->SetReactState(REACT_PASSIVE);
            me->CombatStop(true);
            me->DeleteThreatList();

            me->StopMoving();
            me->GetMotionMaster()->Clear();
            me->GetMotionMaster()->MoveIdle();

            // clear of the ground first, so the next UpdateMovementFlags keeps the flight on
            me->GetMap()->CreatureRelocation(me, me->GetPositionX(), me->GetPositionY(), me->GetPositionZ() + 1.0f, me->GetOrientation());
            me->SetFlightMovement(CreatureFlightMovementType::DisableGravity);
            me->SetCanFly(true);
            me->SetDisableGravity(true);
            me->SetAnimTier(AnimTier::Fly);
            me->SetSpeed(MOVE_FLIGHT, 2.0f);

            // straight up, then the loop (MovementInform)
            me->GetMotionMaster()->MovePoint(POINT_CLUCKER_TAKEOFF, me->GetPositionX(), me->GetPositionY(), me->GetPositionZ() + 10.0f, false);
        }

        void MovementInform(uint32 type, uint32 pointId) override
        {
            if (type == POINT_MOTION_TYPE && pointId == POINT_CLUCKER_TAKEOFF)
            {
                if (!_flying)
                    return;

                SetDespawnAtFar(false);
                SetDespawnAtEnd(false);         // WaypointReached(12) lands it and despawns it 1 s later
                SetWPStarTimer(1);              // no 2.5 s hover before the first point
                Start(false, true);
                me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_NPC);
                if (!HasEscortState(STATE_ESCORT_ESCORTING))    // no script_waypoint rows: don't leave it hanging
                    me->DespawnOrUnsummon(1000);
                return;
            }

            npc_escortAI::MovementInform(type, pointId);
        }

        void WaypointReached(uint32 i) override
        {
            switch(i)
            {
                case 12:
                    // down at the poultryizer: gravity back on before it vanishes
                    Land();
                    me->DespawnOrUnsummon(1000);
                    break;
                default:
                    break;
            }
        }

        void UpdateAI(uint32 diff) override
        {
            if (_flying)
            {
                if (_failsafe <= diff)
                {
                    _failsafe = CLUCKER_FAILSAFE_MS;
                    Land();
                    me->DespawnOrUnsummon();
                    return;
                }
                _failsafe -= diff;
            }

            npc_escortAI::UpdateAI(diff);
        }
    };
};

class npc_wild_clucker_egg : public CreatureScript
{
    public:
        npc_wild_clucker_egg() : CreatureScript("npc_wild_clucker_egg") { }

    struct npc_wild_clucker_eggAI : public Scripted_NoMovementAI
    {
        npc_wild_clucker_eggAI(Creature* creature) : Scripted_NoMovementAI(creature)
        {
            // No SetLevel here: the egg is a guardian (summon properties 61) and keeps its owner's level. A level set
            // in this constructor is raised again by Spell::SummonGuardian once the egg is visible, and the client
            // plays the level-up effect for a player's own summon whose level goes up.
        }

        void Reset() override
        {
            if (GameObject* mine = me->FindNearestGameObject(GO_RAPTOR_TRAP, 20.0f))
                me->GetMotionMaster()->MovePoint(EVENT_POINT_MINE, mine->m_positionX, mine->m_positionY, mine->m_positionZ);

            
            if (Unit* target = me->FindNearestCreature(NPC_RAPTOR, 100.0f, true))
            {
                if (target->GetTypeId() == TYPEID_UNIT)
                {
                    me->CombatStart(target, true);
                    target->AddThreat(me, 10000);
                }
            }
        }

        void DamageTaken(Unit* attacker, uint32& damage, DamageEffectType dmgType) override
        {
            if (attacker->GetTypeId() != TYPEID_UNIT)
                return;

            if (GameObject* trap = me->FindNearestGameObject(GO_RAPTOR_TRAP, 20.0f))
            {
                trap->SendCustomAnim(0);                
                trap->SetLootState(GO_JUST_DEACTIVATED);
                trap->SummonGameObject(GO_RAPTOR_EGG, trap->m_positionX, trap->m_positionY, trap->m_positionZ, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 30000);
                attacker->CastSpell(attacker, SPELL_PERMAMENT_DEATH, true);
                attacker->ToCreature()->DespawnOrUnsummon(10000);
                me->DespawnOrUnsummon();
            }
        }

        void UpdateAI(uint32 diff) override
        {

        }
    };

    CreatureAI* GetAI(Creature* creature) const override
    {
        return new npc_wild_clucker_eggAI(creature);
    }
};

enum eventCooking
{
    EVENT_COOOKING_1        = 1,
    EVENT_COOOKING_2        = 2,
    EVENT_COOOKING_3        = 3,
    EVENT_COOOKING_4        = 4,
    EVENT_COOOKING_5        = 5,
    EVENT_COOOKING_6        = 6,
};

class npc_hobart_grapplehammer : public CreatureScript
{
    public:
        npc_hobart_grapplehammer() : CreatureScript("npc_hobart_grapplehammer") { }

    struct npc_hobart_grapplehammerAI : public ScriptedAI
    {
        npc_hobart_grapplehammerAI(Creature* creature) : ScriptedAI(creature)
        {

        }

        EventMap events;

        void Reset() override
        {
            events.Reset();
        }

        void OnStartQuest(Player* player, Quest const* quest) override
        {
            if (!quest)
                return;
            
            switch(quest->GetQuestId())
            {
                case QUEST_CLUSTER_CLUCK:
                    sCreatureTextMgr->SendChat(me, TEXT_GENERIC_0, player->GetGUID());
                    break;
                case QUEST_BIGGEST_EGG:
                    sCreatureTextMgr->SendChat(me, TEXT_GENERIC_2, player->GetGUID());
                    break;
                case QUEST_INVASION_IMMINENT:
                    sCreatureTextMgr->SendChat(me, TEXT_GENERIC_5, player->GetGUID());
                    break;
                case QUEST_CHILDREN_OF_TURTLE:
                    sCreatureTextMgr->SendChat(me, TEXT_GENERIC_6, player->GetGUID());
                    break;
                case QUEST_VOLCANOTH:
                    sCreatureTextMgr->SendChat(me, TEXT_GENERIC_7, player->GetGUID());
                    break;
                default:
                    break;
            }
        }

        void OnQuestReward(Player* player, Quest const* quest) override
        {
            if (!quest)
                return;

            switch(quest->GetQuestId())
            {
                case QUEST_CLUSTER_CLUCK:
                    if (Creature* target = me->FindNearestCreature(NPC_BAMM_MEGABOMB, 100.0f, true))
                        sCreatureTextMgr->SendChat(target, TEXT_GENERIC_0, player->GetGUID());
                    break;
                case QUEST_BIGGEST_EGG:
                    events.ScheduleEvent(EVENT_COOOKING_1, 1000);
                    break;
                default:
                    break;
            }
        }

        void UpdateAI(uint32 diff) override
        {
            events.Update(diff);

            while (uint32 eventId = events.ExecuteEvent())
            {
                switch (eventId)
                {
                    case EVENT_COOOKING_1:
                        sCreatureTextMgr->SendChat(me, TEXT_GENERIC_3);
                        events.ScheduleEvent(EVENT_COOOKING_2, 3000);
                        break;
                    case EVENT_COOOKING_2:
                        events.ScheduleEvent(EVENT_COOOKING_3, 7000);
                        if (Creature* target = me->FindNearestCreature(NPC_ASSISTANT_GREELY, 100.0f, true))
                            sCreatureTextMgr->SendChat(target, TEXT_GENERIC_0);
                        break;
                    case EVENT_COOOKING_3:
                        events.ScheduleEvent(EVENT_COOOKING_4, 6000);
                        if (Creature* target = me->FindNearestCreature(NPC_ASSISTANT_GREELY, 100.0f, true))
                            sCreatureTextMgr->SendChat(target, TEXT_GENERIC_1);
                        break;
                    case EVENT_COOOKING_4:
                    {
                        // 
                        events.ScheduleEvent(EVENT_COOOKING_5, 5000);
                        if (Creature* target = me->FindNearestCreature(NPC_ELM_PURPOSE_BUNNY, 100.0f, true))
                            target->AI()->SetData(EVENT_COOOKING_1, true);
                        if (Creature* target = me->FindNearestCreature(NPC_ASSISTANT_GREELY, 100.0f, true))
                            sCreatureTextMgr->SendChat(target, TEXT_GENERIC_2);
                        break;
                    }
                    case EVENT_COOOKING_5:
                        events.ScheduleEvent(EVENT_COOOKING_6, 5000);
                        sCreatureTextMgr->SendChat(me, TEXT_GENERIC_4);
                        break;
                    case EVENT_COOOKING_6:
                        if (Creature* target = me->FindNearestCreature(NPC_ELM_PURPOSE_BUNNY, 100.0f, true))
                            target->AI()->SetData(EVENT_COOOKING_1, false);
                        break;
                }
            }
        }
    };

    CreatureAI* GetAI(Creature* creature) const override
    {
        return new npc_hobart_grapplehammerAI(creature);
    }
};

class npc_vashjelan_siren : public CreatureScript
{
    public:
        npc_vashjelan_siren() : CreatureScript("npc_vashjelan_siren") { }

    struct npc_vashjelan_sirenAI : public ScriptedAI
    {
        npc_vashjelan_sirenAI(Creature* creature) : ScriptedAI(creature){}
        EventMap events;

        void Reset() override
        {
            events.Reset();
        }

        void Hatchiling(std::list<Creature*>& creatureList, Unit* killer)
        {
            for (std::list<Creature*>::iterator itr = creatureList.begin(); itr != creatureList.end(); ++itr)
            {
                Creature* c = *itr;
                c->SetFlag(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_SPELLCLICK);
                c->GetMotionMaster()->MovePoint(EVENT_GENERIC_1, killer->m_positionX, killer->m_positionY, killer->m_positionZ);
                c->AI()->SetGUID(killer->GetGUID(), EVENT_GENERIC_1);
            }
        }

        void JustDied(Unit* killer) override
        {
            if (!killer->HasAura(SPELL_PONNY_AURA))
                return;

            Player *player = killer->ToPlayer();
            if (!player)
                return;

            if (player->GetQuestStatus(QUEST_IRRESTIBLE_POOL_PONY) != QUEST_STATUS_INCOMPLETE)
                return;

            std::list<Creature*> creatureList;
            me->GetCreatureListWithEntryInGrid(creatureList, NPC_NAGA_HATCHLING, 25.0f);
            Hatchiling(creatureList, killer);
            me->GetCreatureListWithEntryInGrid(creatureList, NPC_NAGA_HATCHLING2, 25.0f);
            Hatchiling(creatureList, killer);
            me->GetCreatureListWithEntryInGrid(creatureList, NPC_NAGA_HATCHLING3, 25.0f);
            Hatchiling(creatureList, killer);
            me->GetCreatureListWithEntryInGrid(creatureList, NPC_NAGA_HATCHLING4, 25.0f);
            Hatchiling(creatureList, killer);
        }

        // The Siren's spells do 27% of what the spell computes for her level (the user's tuning decision of 2026-12-06,
        // for this creature only): a hit then takes the share of a same-level player's health that a 4.x Siren's bolt
        // took, about a tenth for Frostbolt and a twentieth for Frost Nova, instead of about 37% and 18%.
        // The value the plain cast would roll, level scaling included, is computed here, cut and passed as custom base
        // points. Custom points are locked (no second roll or scaling) and CalcBaseValue takes 1 off an effect with
        // DieSides, hence the + 1. The cast itself stays a normal one: cast time, interruptible, mana cost.
        void CastScaled(Unit* target, uint32 spellId, Unit* levelTarget)
        {
            float damage = 0.0f;
            if (SpellInfo const* spellInfo = sSpellMgr->GetSpellInfo(spellId))
                damage = me->CalculateSpellDamage(levelTarget, spellInfo, EFFECT_0) * 0.27f + 1.0f;

            if (damage > 1.0f)
                me->CastCustomSpell(target, spellId, &damage, nullptr, nullptr, TRIGGERED_NONE);
            else
                me->CastSpell(target, spellId, false);
        }

        void EnterCombat(Unit* /*victim*/) override
        {
            events.ScheduleEvent(EVENT_GENERIC_1, 3000);
            events.ScheduleEvent(EVENT_GENERIC_2, 4000);
        }

        void UpdateAI(uint32 diff) override
        {
            if (!UpdateVictim())
                return;

            events.Update(diff);

            // Frostbolt has a 3 s cast: nothing else starts while it is being cast.
            if (me->HasUnitState(UNIT_STATE_CASTING))
                return;

            while (uint32 eventId = events.ExecuteEvent())
            {
                switch (eventId)
                {
                    case EVENT_GENERIC_1:
                        // cast on herself as before; the damage is taken at the level she has for her victim
                        CastScaled(me, SPELL_FROST_NOWA, me->getVictim());
                        break;
                    case EVENT_GENERIC_2:
                        // A normal cast: 3 s cast time, interruptible, costs mana. It was a triggered (instant) cast
                        // every 3 s. The repeat is the 3.4-4.7 s the SmartAI casters of this spell use.
                        if (Unit *target = me->getVictim())
                            CastScaled(target, SPELL_FROSTBALL, target);
                        events.ScheduleEvent(EVENT_GENERIC_2, urand(3400, 4700));
                        return;
                    default:
                        break;
                }
            }

            DoMeleeAttackIfReady();
        }
    };

    CreatureAI* GetAI(Creature* creature) const override
    {
        return new npc_vashjelan_sirenAI(creature);
    }
};

const uint32 sum_hat[4] = {SPELL_SUMMON_HATCHLONG1, SPELL_SUMMON_HATCHLONG2, SPELL_SUMMON_HATCHLONG3, SPELL_SUMMON_HATCHLONG4};

class npc_naga_hatchling : public CreatureScript
{
    public:
        npc_naga_hatchling() : CreatureScript("npc_naga_hatchling") { }

    struct npc_naga_hatchlingAI : public ScriptedAI
    {
        npc_naga_hatchlingAI(Creature* creature) : ScriptedAI(creature){}
        EventMap events;
        ObjectGuid plrGUID;
        void Reset() override
        {
            events.Reset();
            plrGUID.Clear();
            me->RemoveFlag(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_SPELLCLICK);
        }

        void SetGUID(ObjectGuid const& guid, int32 id) override
        {
            events.ScheduleEvent(EVENT_GENERIC_1, 20000);
            plrGUID = guid;
        }

        void OnSpellClick(Unit* clicker) override
        {
            if (!clicker || clicker->GetTypeId() != TYPEID_PLAYER)
                return;

            clicker->CastSpell(clicker, sum_hat[urand(0, 3)], true);
            me->RemoveFlag(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_SPELLCLICK);
            me->PlayDistanceSound(SOUND_HATCHLING);
            me->HandleEmoteCommand(EMOTE_HATCHLING);
            clicker->ToPlayer()->KilledMonsterCredit(NPC_NAGA_KILL_CREDIT);
            me->DespawnOrUnsummon(100);
        }

        void MovementInform(uint32 type, uint32 pointId) override
        {
            if (type != POINT_MOTION_TYPE)
                return;
            me->PlayDistanceSound(SOUND_HATCHLING);
            me->HandleEmoteCommand(EMOTE_HATCHLING);
        }

        void MoveInLineOfSight(Unit* who) override
        {
            if (!who->HasAura(SPELL_PONNY_AURA) || me->HasFlag(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_SPELLCLICK))
                return;

            Player *player = who->ToPlayer();
            if (!player)
                return;

            if (player->GetQuestStatus(QUEST_IRRESTIBLE_POOL_PONY) != QUEST_STATUS_INCOMPLETE)
                return;

            if (me->FindNearestCreature(NPC_NAGA_PROTECTOR_HATCHLING, 25.0f, true))
                return;

            me->SetFlag(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_SPELLCLICK);
            me->GetMotionMaster()->MovePoint(EVENT_GENERIC_1, who->m_positionX, who->m_positionY, who->m_positionZ);
            SetGUID(who->GetGUID(), EVENT_GENERIC_1);
        }

        void UpdateAI(uint32 diff) override
        {
            events.Update(diff);

            while (uint32 eventId = events.ExecuteEvent())
            {
                switch (eventId)
                {
                    case EVENT_GENERIC_1:
                        me->RemoveFlag(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_SPELLCLICK);
                        break;
                    default:
                        break;
                }
            }

        }
    };

    CreatureAI* GetAI(Creature* creature) const override
    {
        return new npc_naga_hatchlingAI(creature);
    }
};

// ---------------------------------------------------------------------------------------------------------------
// C-L3a (goblin start port, 2026-12; dossier L3 E1): 24868 Surrender or Else!   Faceless of the Deep 38448.
// The scene actor: a copy summoned by the player when his Ace (npc_li_surrender_ace) calls the naga leader out. It rises
// from below the void zone (TDB 12.1.0's retail spot, z -2.43) to Legion's hover point with Legion's visuals (Strange
// Tentacle 71910 at the top, Beam Effect 72076 while it hovers, Absorption Shield 72055 until it lands), yells its four
// lines when Ace tells it to (to the player and his group within 100 yd: Legion's creature_text has no personal range),
// then comes straight down onto the void zone, turns hostile and attacks the player; Shadow Crash every 6 s as
// Legion's script had it. A group member can join (kill credit by entry). Until it lands it is friendly, passive and
// immune, and it goes if its player leaves the world or drops the quest.
// Legion's old trigger (MoveInLineOfSight starting the scene for any quest player in visibility range, Ace or not; a
// MoveJump on a Flight-2 creature drawn as a launch skywards, legion_lint L2; IMMUNE_TO_PC dropped but no attack) is gone.
// The static 241144 is out of the players' phases (S-LPS); if any spawn of the entry is loaded it stays idle.
// ---------------------------------------------------------------------------------------------------------------
#include "Group.h"
#include "../../EasternKingdoms/Zones/zone_hillsbrad_scene.h"   // TalkToPlayer: a line to one player only

namespace LiSoeFaceless
{
    enum
    {
        ACTION_TALK_FIRST       = 1,    // + text group 0..3
        ACTION_TALK_LAST        = 4,
        ACTION_LAND             = 10,

        POINT_HOVER             = 1,
        POINT_LAND              = 2,

        // R15 (user 2026-12-03): creature spells at damage in line with the level. 75903 Shadow Crash (1 s cast, slow
        // missile) triggers 75902: bp 132 + 1..29, SPELL_ATTR0_LEVEL_DAMAGE_CALCULATION x 0.25 e^(0.04 L) (SpellInfo.cpp
        // CalcValue) = about 49-60 at level 10. spell_li_soe_shadow_crash sets the impact's hit to 17-23 when this entry
        // casts it; the cast bar and the dodgeable missile stay Legion's.
        SPELL_SHADOW_CRASH_IMPACT   = 75902,
        SHADOW_CRASH_HIT_MIN        = 17,
        SHADOW_CRASH_HIT_MAX        = 23,
        NPC_FACELESS_OF_THE_DEEP    = 38448,

        FACTION_FRIENDLY        = 35,
        FACTION_MONSTER         = 14,   // the template's
    };

    Position const HoverPoint = { 132.3455f, 1938.528f, 17.56664f };   // Legion's script
    Position const LandPoint  = { 131.564f, 1938.32f, 8.62286f };      // the void zone 38450 (241145) on the ground
}

class npc_faceless_of_the_deep : public CreatureScript
{
    public:
        npc_faceless_of_the_deep() : CreatureScript("npc_faceless_of_the_deep") { }

    struct npc_faceless_of_the_deepAI : public ScriptedAI
    {
        enum State
        {
            STATE_IDLE,         // a static spawn (none in the players' phases): stays as it is
            STATE_RISING,
            STATE_HOVER,
            STATE_LANDING,
            STATE_HOSTILE
        };

        npc_faceless_of_the_deepAI(Creature* creature) : ScriptedAI(creature) { }

        void IsSummonedBy(Unit* summoner) override
        {
            Player* player = summoner ? summoner->ToPlayer() : nullptr;
            if (!player)
                return;

            _playerGuid = player->GetGUID();
            _state = STATE_RISING;
            _sinceSummon = 0;
            me->setActive(true);
            me->setFaction(LiSoeFaceless::FACTION_FRIENDLY);
            me->SetReactState(REACT_PASSIVE);
            me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC);
            me->RemoveAurasDueToSpell(SPELL_SOE_FREEZE_ANIM);       // template addon: it moves at once
            me->CastSpell(me, SPELL_SOE_ABSORPTION_SHIELD, true);
            me->SetCanFly(true);
            me->SetDisableGravity(true);
            me->GetMotionMaster()->MovePoint(LiSoeFaceless::POINT_HOVER, LiSoeFaceless::HoverPoint, false, 5.0f);
        }

        void DoAction(int32 const action) override
        {
            if (action >= LiSoeFaceless::ACTION_TALK_FIRST && action <= LiSoeFaceless::ACTION_TALK_LAST)
            {
                if (_state == STATE_RISING || _state == STATE_HOVER)
                    TalkToGroup(uint8(action - LiSoeFaceless::ACTION_TALK_FIRST));
                return;
            }

            if (action == LiSoeFaceless::ACTION_LAND)
                Land();
        }

        void MovementInform(uint32 type, uint32 pointId) override
        {
            if (type != POINT_MOTION_TYPE)
                return;

            if (pointId == LiSoeFaceless::POINT_HOVER && _state == STATE_RISING)
            {
                _state = STATE_HOVER;
                me->CastSpell(me, SPELL_SOE_STRANGE_TENTACLE, true);
                if (Player* player = ObjectAccessor::GetPlayer(*me, _playerGuid))
                    me->SetFacingToObject(player);   // standing still at the top: no move to cut short
            }
            else if (pointId == LiSoeFaceless::POINT_LAND && _state == STATE_LANDING)
                TurnHostile();
        }

        void Reset() override
        {
            // ScriptedAI calls this after every evade: a hostile copy stays hostile (no IMMUNE_TO_PC again)
            _crashTimer = 6000;
        }

        void JustReachedHome() override
        {
            // an evade reloads the template addon (72126 freeze anim, 71910 tentacle): not on the fighting copy
            if (_state == STATE_HOSTILE)
            {
                me->RemoveAurasDueToSpell(SPELL_SOE_FREEZE_ANIM);
                me->RemoveAurasDueToSpell(SPELL_SOE_STRANGE_TENTACLE);
            }
        }

        void MoveInLineOfSight(Unit* who) override
        {
            if (_state == STATE_HOSTILE)
                ScriptedAI::MoveInLineOfSight(who);
        }

        void AttackStart(Unit* who) override
        {
            if (_state == STATE_HOSTILE)
                ScriptedAI::AttackStart(who);
        }

        void EnterEvadeMode() override
        {
            if (_state == STATE_HOSTILE)
                ScriptedAI::EnterEvadeMode();
        }

        void UpdateAI(uint32 diff) override
        {
            if (_state == STATE_IDLE)
                return;

            if (_state != STATE_HOSTILE)
            {
                _sinceSummon += diff;

                // the player gone (logout) or the quest dropped before it turned: it goes (Ace does the same)
                if (_checkTimer <= diff)
                {
                    _checkTimer = 1000;
                    Player* player = ObjectAccessor::GetPlayer(*me, _playerGuid);
                    if (!player || !player->IsInWorld() || player->GetQuestStatus(QUEST_SURRENDER_OR_ELSE) == QUEST_STATUS_NONE)
                    {
                        me->DespawnOrUnsummon();
                        return;
                    }
                    // nobody told it to land (its Ace gone): land anyway
                    if (_sinceSummon >= 60000 && _state != STATE_LANDING)
                        Land();
                }
                else
                    _checkTimer -= diff;

                if (_state == STATE_HOVER || _state == STATE_RISING)
                {
                    if (_beamTimer <= diff)
                    {
                        me->CastSpell(me, SPELL_SOE_BEAM_EFFECT, true);
                        _beamTimer = 300;
                    }
                    else
                        _beamTimer -= diff;
                }
                return;
            }

            if (!UpdateVictim())
                return;

            if (_crashTimer <= diff)
            {
                // Legion's cast; the impact's damage is set by spell_li_soe_shadow_crash (R15)
                me->CastSpell(me->getVictim(), SPELL_SHADOW_CRASH, false);
                _crashTimer = 6000;
            }
            else
                _crashTimer -= diff;

            DoMeleeAttackIfReady();
        }

    private:
        void TalkToGroup(uint8 group)
        {
            Player* player = ObjectAccessor::GetPlayer(*me, _playerGuid);
            if (!player)
                return;

            TalkToPlayer(me, group, player);
            if (Group* grp = player->GetGroup())
                for (GroupReference* ref = grp->GetFirstMember(); ref != nullptr; ref = ref->next())
                    if (Player* member = ref->getSource())
                        if (member != player && member->IsInWorld() && member->GetMap() == me->GetMap() && member->IsWithinDistInMap(me, 100.0f))
                            TalkToPlayer(me, group, member);
        }

        // straight down onto the void zone (not MoveJump: 38448 has Flight 2, legion_lint L2)
        void Land()
        {
            if (_state == STATE_LANDING || _state == STATE_HOSTILE)
                return;

            _state = STATE_LANDING;
            me->RemoveAurasDueToSpell(SPELL_SOE_ABSORPTION_SHIELD);
            me->RemoveAurasDueToSpell(SPELL_SOE_STRANGE_TENTACLE);
            me->RemoveAurasDueToSpell(SPELL_SOE_FREEZE_ANIM);
            me->GetMotionMaster()->Clear();
            me->GetMotionMaster()->MovePoint(LiSoeFaceless::POINT_LAND, LiSoeFaceless::LandPoint, false, 6.0f);
        }

        void TurnHostile()
        {
            _state = STATE_HOSTILE;
            me->SetCanFly(false);
            me->SetDisableGravity(false);
            me->SetHomePosition(me->GetPositionX(), me->GetPositionY(), me->GetPositionZ(), me->GetOrientation());
            me->setFaction(LiSoeFaceless::FACTION_MONSTER);
            me->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC);
            me->SetReactState(REACT_AGGRESSIVE);
            _crashTimer = 6000;

            Player* player = ObjectAccessor::GetPlayer(*me, _playerGuid);
            if (player && player->IsAlive() && player->IsInWorld() && me->IsWithinDistInMap(player, 60.0f))
                AttackStart(player);
        }

        ObjectGuid _playerGuid;
        State _state = STATE_IDLE;
        uint32 _sinceSummon = 0;
        uint32 _checkTimer = 1000;
        uint32 _beamTimer = 0;
        uint32 _crashTimer = 6000;
    };

    CreatureAI* GetAI(Creature* creature) const override
    {
        return new npc_faceless_of_the_deepAI(creature);
    }
};

// R15: 75902 Shadow Crash (the impact of the Faceless of the Deep's 75903) hits for 17-23 when the Faceless 38448 casts
// it, instead of 7.3.5's 133-161 x the level factor (about 49-60 against a level 10 player). Other casters keep the spell's
// own value. Set in OnHit, after the launch computed m_damage and before Spell::DoAllEffectOnTarget applies the taken
// modifiers (crit, resistances, absorbs).
class spell_li_soe_shadow_crash : public SpellScriptLoader
{
public:
    spell_li_soe_shadow_crash() : SpellScriptLoader("spell_li_soe_shadow_crash") { }

    class spell_li_soe_shadow_crash_SpellScript : public SpellScript
    {
        PrepareSpellScript(spell_li_soe_shadow_crash_SpellScript);

        void HandleHit()
        {
            Unit* caster = GetCaster();
            if (!caster || caster->GetEntry() != LiSoeFaceless::NPC_FACELESS_OF_THE_DEEP || !caster->ToCreature())
                return;

            if (GetHitDamage() > 0)
                SetHitDamage(int32(urand(LiSoeFaceless::SHADOW_CRASH_HIT_MIN, LiSoeFaceless::SHADOW_CRASH_HIT_MAX)));
        }

        void Register() override
        {
            OnHit += SpellHitFn(spell_li_soe_shadow_crash_SpellScript::HandleHit);
        }
    };

    SpellScript* GetSpellScript() const override
    {
        return new spell_li_soe_shadow_crash_SpellScript();
    }
};

#define MAX_OMLOT_WP_TICK    15
class npc_omlot_warrior : public CreatureScript
{
public:
    npc_omlot_warrior() : CreatureScript("npc_omlot_warrior") {}

    CreatureAI* GetAI(Creature* creature) const override
    {
        return new npc_omlot_warriorAI (creature);
    }

    struct npc_omlot_warriorAI : public npc_escortAI
    {
        npc_omlot_warriorAI(Creature* creature) : npc_escortAI(creature) {}
        EventMap events;

        // The aftermath corpses (2026_12_23_24: the 31 spawns in phase mask 8192 = retail 182, auras 71333 29266, flags
        // IMMUNE_TO_PC | IMMUNE_TO_NPC | NOT_SELECTABLE from the spawn row) lie dead in the town: no attack path, no aggro,
        // and the spawn's immune flags stay. Keyed on the data (the mask or the feign-death aura), never on guids.
        bool IsAftermathCorpse() const
        {
            return me->GetPhaseMask() == 8192 || me->HasAura(SPELL_PERMAMENT_DEATH);
        }

        void MoveInLineOfSight(Unit* who) override
        {
            if (IsAftermathCorpse())
                return;

            npc_escortAI::MoveInLineOfSight(who);
        }

        void Reset() override
        {
            events.Reset();

            if (IsAftermathCorpse())
                return;

            me->setActive(true);

            // F-B (smoke run1 Z1): Reset also runs while the patrol is already on or a fight is (a second Reset on the
            // respawn / AI-init paths), and Start then refused and logged ("Start while in combat" / "while already
            // escorting": 2000+ Server.log lines in one evening) while the SetNextWaypoint below still moved the walker to a
            // random point of its route (setPosition = true: a jump). Start and place the patrol only when it is idle.
            if (!me->getVictim() && !HasEscortState(STATE_ESCORT_ESCORTING))
            {
                Start(false, false);
                if (me->GetPositionY() < 2285.0f)
                {
                    switch(me->GetGUID().GetCounter()%3)
                    {
                        case 0:
                            SetNextWaypoint(urand(0, 15), true, false);
                            break;
                        case 1:
                            SetNextWaypoint(urand(26, 41), true, false);
                            break;
                        default:
                            SetNextWaypoint(urand(51, 66), true, false);
                            break;
                    }
                }
            }
            me->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);
            events.ScheduleEvent(EVENT_GENERIC_1, urand(20000, 40000));
        }    

        void WaypointReached(uint32 pointId) override
        {
            switch(pointId)
            {
                case 25:
                case 50:
                case 78:
                    SetEscortPaused(true);
                    break;
                default:
                    break;
            }
        }

        void DamageTaken(Unit* attacker, uint32& damage, DamageEffectType dmgType) override
        {
            if (attacker->GetTypeId() != TYPEID_PLAYER)
                damage *= 100;
        }

        void DamageDealt(Unit* /*victim*/, uint32& damage, DamageEffectType /*damageType*/) override
        { 
            damage = 0;
        }

        void UpdateAI(uint32 diff) override
        {
            npc_escortAI::UpdateAI(diff);
            events.Update(diff);

            while (uint32 eventId = events.ExecuteEvent())
            {
                events.ScheduleEvent(EVENT_GENERIC_1, 25000);
                
                if (Unit* victim = me->getVictim())
                {
                    if (me->GetPositionY() < 2340.0f && victim->GetTypeId() != TYPEID_PLAYER)
                    {
                        victim->DealDamage(me, me->GetHealth(), NULL, NODAMAGE, SPELL_SCHOOL_MASK_NORMAL, NULL, false);
                        return;
                    }
                }
            }
            DoMeleeAttackIfReady();
        }
    };
};


class npc_goblin_captive : public CreatureScript
{
public:
    npc_goblin_captive() : CreatureScript("npc_goblin_captive") {}

    CreatureAI* GetAI(Creature* creature) const override
    {
        return new npc_goblin_captiveAI (creature);
    }

    struct npc_goblin_captiveAI : public npc_escortAI
    {
        npc_goblin_captiveAI(Creature* creature) : npc_escortAI(creature) {}
        EventMap events;
        ObjectGuid sharMan;
        void Reset() override
        {
            sharMan.Clear();

            events.Reset();

            Position pos = me->GetNearPosition(4.0f, 0.0f);

            if (TempSummon* summon = me->SummonCreature(NPC_OOMLOT_SHAMAN, pos, TEMPSUMMON_CORPSE_TIMED_DESPAWN, 1000))
            {
                sharMan = summon->GetGUID();
                summon->CastSpell(me, SPELL_ENVELOPING_WINDS, true);
            }
        }    

        void SummonedCreatureDespawn(Creature* /*summon*/) override
        {
            sCreatureTextMgr->SendChat(me, TEXT_GENERIC_0);
            Start(false, true);
            me->RemoveAura(SPELL_ENVELOPING_WINDS_CAPTURED); 
        }

        void WaypointReached(uint32 pointId) override
        {
        }
    };
};

// ---- Lost Peak: Super Booster Rocket Boots (24942 Zombies vs. Super Booster Rocket Boots, 24945, 24946) ----------------
// The quest item 52013 casts 72891 (a bare SCRIPT_EFFECT on the caster, area group 2463: Lost Peak and the Oostan villages).
// Its script casts 72889, a vehicle-category summon (SummonProperties 827) of the boots 38802 whose effect value is the ride
// aura 72887, so one cast spawns the boots and seats the player (SpellEffects.cpp SUMMON_CATEGORY_VEHICLE). The summon keeps
// 72889's area group (TempSummon::CheckLocation, every 3 s) and goes with its summoner's death or logout (SummonProperties
// flag 0x8, Unit::RemoveAllControlled). The boots' AI removes them once they have no use left.
enum LostIslesRocketBootsData
{
    RB_QUEST_ZOMBIES_VS_ROCKET_BOOTS    = 24942,
    RB_QUEST_THREE_LITTLE_PYGMIES       = 24945,
    RB_QUEST_ROCKIN_POWDER              = 24946,
    RB_NPC_SUPER_BOOSTER_ROCKET_BOOTS   = 38802,
    RB_SPELL_SUMMON_ROCKET_BOOTS        = 72889, // Zombies vs. Super Booster Rocket Boots: Summon Spell (38802 + ride 72887)
    RB_CHECK_INTERVAL                   = 1000,
    RB_EMPTY_DESPAWN_TIME               = 60000, // ours: an unridden pair goes after a minute
};

// Sets the rider of a pair of boots down before the pair goes: _ExitVehicle doesn't reset the fall, so a rider set down from
// a hovering pair would take the fall from his last jump.
static void SetDownRocketBootsRider(Creature* boots, bool exitNow)
{
    Vehicle* kit = boots->GetVehicleKit();
    Unit* rider = kit ? kit->GetPassenger(0) : nullptr;
    Player* player = rider ? rider->ToPlayer() : nullptr;
    if (!player)
        return;

    player->SetFallInformation(0, player->GetPositionZ());
    if (exitNow)
        player->ExitVehicle();
}

class npc_super_booster_rocket_boots : public CreatureScript
{
    public:
        npc_super_booster_rocket_boots() : CreatureScript("npc_super_booster_rocket_boots") { }

    struct npc_super_booster_rocket_bootsAI : public ScriptedAI
    {
        npc_super_booster_rocket_bootsAI(Creature* creature) : ScriptedAI(creature), _checkTimer(RB_CHECK_INTERVAL), _emptyTime(0) { }

        void Reset() override
        {

        }

        // The rider drives the boots (seat 7562 CAN_CONTROL): an empty body keeps this AI running instead of PossessedAI.
        void OnCharmed(bool /*apply*/) override
        {
        }

        void PassengerBoarded(Unit* passenger, int8 /*seatId*/, bool apply) override
        {
            if (passenger->GetTypeId() != TYPEID_PLAYER)
                return;

            if (apply)
            {
                // Each player rides his own pair (Legion's spellclick 72887 is open to anyone, user_type 0): another
                // player who clicks it is put out on the next update (not from inside the boarding itself).
                TempSummon* summon = me->ToTempSummon();
                if (summon && passenger->GetGUID() != summon->GetSummonerGUID())
                {
                    _strangerGuid = passenger->GetGUID();
                    return;
                }

                _emptyTime = 0;
                passenger->CastSpell(passenger, SPELL_ZVSBRB_DAMAGE_AURA, true);
            }
            else
                passenger->RemoveAura(SPELL_ZVSBRB_DAMAGE_AURA);
        }

        // The pair stays while its summoner may still need it: on the same map, 24942 in the log or rewarded, not all of
        // 24942 / 24945 / 24946 rewarded (24952 needs all three, so no boots are left at the jump into the caldera), and
        // ridden at least once a minute.
        bool StillNeeded(TempSummon* summon)
        {
            Player* owner = ObjectAccessor::GetPlayer(*me, summon->GetSummonerGUID());
            if (!owner || !owner->IsInWorld())
                return false;

            if (owner->GetQuestStatus(RB_QUEST_ZOMBIES_VS_ROCKET_BOOTS) == QUEST_STATUS_NONE)
                return false;

            if (owner->GetQuestRewardStatus(RB_QUEST_ZOMBIES_VS_ROCKET_BOOTS) &&
                owner->GetQuestRewardStatus(RB_QUEST_THREE_LITTLE_PYGMIES) &&
                owner->GetQuestRewardStatus(RB_QUEST_ROCKIN_POWDER))
                return false;

            Vehicle* kit = me->GetVehicleKit();
            if (kit && kit->GetPassenger(0))
            {
                _emptyTime = 0;
                return true;
            }

            _emptyTime += RB_CHECK_INTERVAL;
            return _emptyTime < RB_EMPTY_DESPAWN_TIME;
        }

        void UpdateAI(uint32 diff) override
        {
            if (!_strangerGuid.IsEmpty())
            {
                Vehicle* kit = me->GetVehicleKit();
                Unit* rider = kit ? kit->GetPassenger(0) : nullptr;
                if (rider && rider->GetGUID() == _strangerGuid)
                    SetDownRocketBootsRider(me, true);
                _strangerGuid.Clear();
            }

            if (_checkTimer > diff)
            {
                _checkTimer -= diff;
                return;
            }
            _checkTimer = RB_CHECK_INTERVAL;

            TempSummon* summon = me->ToTempSummon();
            if (!summon || StillNeeded(summon))
                return;

            SetDownRocketBootsRider(me, false);
            summon->UnSummon();
        }

    private:
        uint32 _checkTimer;
        uint32 _emptyTime;
        ObjectGuid _strangerGuid;
    };

    CreatureAI* GetAI(Creature* creature) const override
    {
        return new npc_super_booster_rocket_bootsAI(creature);
    }
};

// 72891 Super Booster Rocket Boots (item 52013): puts the player into a pair of boots (quest text of 24942 "Use the Super
// Booster Rocket Boots"; Wowhead 24942 comments 2011-02-20 "use these boots", 2013-01-28 "take off the boots... put them
// back on"). A pair of his own still standing (left less than a minute ago) goes first, so there is only ever one.
class spell_lost_isles_super_booster_rocket_boots : public SpellScriptLoader
{
public:
    spell_lost_isles_super_booster_rocket_boots() : SpellScriptLoader("spell_lost_isles_super_booster_rocket_boots") { }

    class spell_lost_isles_super_booster_rocket_boots_SpellScript : public SpellScript
    {
        PrepareSpellScript(spell_lost_isles_super_booster_rocket_boots_SpellScript);

        bool Validate(SpellInfo const* /*spellInfo*/) override
        {
            return sSpellMgr->GetSpellInfo(RB_SPELL_SUMMON_ROCKET_BOOTS) != nullptr;
        }

        SpellCastResult CheckRide()
        {
            Unit* caster = GetCaster();
            if (!caster || !caster->IsPlayer())
                return SPELL_FAILED_BAD_TARGETS;

            if (caster->GetVehicle() || caster->ToPlayer()->isInFlight())
                return SPELL_FAILED_CANT_DO_THAT_RIGHT_NOW;

            return SPELL_CAST_OK;
        }

        void HandleScript(SpellEffIndex effIndex)
        {
            PreventHitDefaultEffect(effIndex);

            Player* player = GetHitUnit() ? GetHitUnit()->ToPlayer() : nullptr;
            if (!player || player->GetVehicle())
                return;

            GuidList oldBoots = *player->GetSummonList(RB_NPC_SUPER_BOOSTER_ROCKET_BOOTS);
            for (ObjectGuid const& guid : oldBoots)
                if (Creature* boots = ObjectAccessor::GetCreature(*player, guid))
                    if (TempSummon* summon = boots->ToTempSummon())
                    {
                        SetDownRocketBootsRider(boots, false);
                        summon->UnSummon();
                    }

            // The ride aura is cast triggered by the summon effect, past the mounted check of an untriggered ride.
            if (player->IsMounted())
            {
                player->Dismount();
                player->RemoveAurasByType(SPELL_AURA_MOUNTED);
            }

            player->CastSpell(player, RB_SPELL_SUMMON_ROCKET_BOOTS, true);
        }

        void Register() override
        {
            OnCheckCast += SpellCheckCastFn(spell_lost_isles_super_booster_rocket_boots_SpellScript::CheckRide);
            OnEffectHitTarget += SpellEffectFn(spell_lost_isles_super_booster_rocket_boots_SpellScript::HandleScript, EFFECT_0, SPELL_EFFECT_SCRIPT_EFFECT);
        }
    };

    SpellScript* GetSpellScript() const override
    {
        return new spell_lost_isles_super_booster_rocket_boots_SpellScript();
    }
};
// ---- end Lost Peak rocket boots -----------------------------------------------------------------------------------------

class npc_sassy_hardwrench : public CreatureScript
{
    public:
        npc_sassy_hardwrench() : CreatureScript("npc_sassy_hardwrench") { }

    struct npc_sassy_hardwrenchAI : public ScriptedAI
    {
        npc_sassy_hardwrenchAI(Creature* creature) : ScriptedAI(creature), _callTimer(SASSY_CALL_INTERVAL)
        {
            // Volcanoth! (24958): a credited player can stand up to ~226 yd from the bomber (Volcanoth 76 yd + 73060's
            // 150 yd kill credit), beyond the ~90 yd a player keeps cells updating: the bomber's rider stays active so her
            // call below runs. The only summoned 38928 is the accessory of the static Flying Bomber 242281 (static spawn
            // 190227 is not a summon; the personal 25023 bombers 38918 carry 38869, which doesn't run this script).
            if (creature->isSummon())
                creature->setActive(true);
        }

        enum SassyCallData
        {
            SASSY_QUEST_VOLCANOTH   = 24958,
            SASSY_CALL_INTERVAL     = 1000,
        };

        uint32 _callTimer;
        GuidSet m_player_for_event;
        void Reset() override
        {
            m_player_for_event.clear();
        }

        void MoveInLineOfSight(Unit* who) override
        {
            if (who->GetTypeId() != TYPEID_PLAYER)
                return;

            GuidSet::iterator itr = m_player_for_event.find(who->GetGUID());
            if (itr != m_player_for_event.end())
                return;
            m_player_for_event.insert(who->GetGUID());
            TalkToPlayer(me, TEXT_GENERIC_0, who->ToPlayer());
        }

        // Volcanoth! "On victory" (wiki): Sassy yells "$n, come on! Get over here!!!" within a second of the kill, wherever
        // the player stands in the caldera. The line-of-sight call above fires only inside the visibility range (90 yd on
        // map 648), so a shooter on the far side heard nothing until he walked in. Once per player, shared with the call
        // above, and personal: each player hears only his own name (TalkToPlayer). 250 yd as MoP: Volcanoth's
        // kill credit 73060 reaches 150 yd around him, 76 yd from the bomber. Only the Sassy on the bomber calls.
        void CallVolcanothSlayers()
        {
            if (!me->GetVehicleBase())
                return;

            std::list<Player*> players;
            me->GetPlayerListInGrid(players, 250.0f);
            for (Player* player : players)
            {
                if (!player->IsAlive() || player->GetQuestStatus(SASSY_QUEST_VOLCANOTH) != QUEST_STATUS_COMPLETE)
                    continue;

                if (m_player_for_event.find(player->GetGUID()) != m_player_for_event.end())
                    continue;

                if (!player->canSeeOrDetect(me))
                    continue;

                m_player_for_event.insert(player->GetGUID());
                TalkToPlayer(me, TEXT_GENERIC_0, player);
            }
        }

        void UpdateAI(uint32 diff) override
        {
            if (_callTimer <= diff)
            {
                _callTimer = SASSY_CALL_INTERVAL;
                CallVolcanothSlayers();
            }
            else
                _callTimer -= diff;

            if (!UpdateVictim())
                return;

            DoMeleeAttackIfReady();
        }

        void OnStartQuest(Player* player, Quest const* quest) override
        {
            if (!quest || quest->GetQuestId() != QUEST_OLD_FRIENDS)
                return;

            //WorldLocation loc(648, 1580.93f, 2720.48f, 83.2326f);
            //player->SetHomebind(loc, 4912);
            me->CastSpell(player, SPELL_OF_BIND, true);
            player->PlayDistanceSound(MUSIC_VOLCANO, player);
            player->CastSpell(player, SPELL_OF_SUMMON_BOMBER, true);
        }
    };

    CreatureAI* GetAI(Creature* creature) const override
    {
        return new npc_sassy_hardwrenchAI(creature);
    }
};

// 25023 Old Friends: the flight on Sassy's Flying Bomber 38918 (vehicle 657). The player boards seat 1 (VehicleSeat 7567,
// 3.5 yd under the bomber: the rope ladder 73149 of the template addon), as 73137's ride aura names it (bp 2 = seat 1).
// At "Get in the back seat..." (BroadcastText 38973) the player climbs into seat 2 (7575, the back seat) and the ladder
// goes (MoP). Sassy (38869, seat 0) has seven 7.3.5 flight lines, BroadcastText 38874 38943 38955 38958 38970
// 38973 38992 (creature_text groups 0-6); waypoints 8/11/15/19/23 for groups 2-6 are MoP's placement (ours).
enum OldFriendsFlight
{
    SPELL_OF_ROPE_LADDER                         = 73149, // Old Friends: Flying Bomber's Rope Ladder (38918 template addon)
    SPELL_OF_VEHICLE_PARACHUTE                   = 45472, // VEHICLE_SPELL_PARACHUTE, cast by Vehicle::RemovePassenger on a flying rider
    SEAT_OF_LADDER                               = 1,     // VehicleSeat 7567
    SEAT_OF_BACK_SEAT                            = 2,     // VehicleSeat 7575
    WP_OF_BACK_SEAT                              = 19,
    TEXT_OF_ON_FIRE                              = 2,     // BT 38955
    TEXT_OF_YEE_HAW                              = 3,     // BT 38958
    TEXT_OF_TOWN_IN_A_BOX                        = 4,     // BT 38970
    TEXT_OF_BACK_SEAT                            = 5,     // BT 38973
    TEXT_OF_TOAST                                = 6,     // BT 38992
    WP_OF_SET_DOWN                               = 25,    // the Warchief's Lookout
    OF_STALL_CHECK_MS                            = 3000,  // no waypoint movement for this long: issue the waypoint again (ours)
    OF_STALLS_MAX                                = 4,     // that many times with no waypoint reached: set the rider down (ours)
};

class npc_flying_bomber : public CreatureScript
{
public:
    npc_flying_bomber() : CreatureScript("npc_flying_bomber") { }

    CreatureAI* GetAI(Creature* creature) const override
    {
        return new npc_flying_bomberAI (creature);
    }

    struct npc_flying_bomberAI : public npc_escortAI
    {
        npc_flying_bomberAI(Creature* creature) : npc_escortAI(creature) {}

        bool PlayerOn;
        bool ClimbToBackSeat = false;
        uint32 StallTimer = 0;
        uint32 Stalls = 0;
        void Reset() override
        {
             PlayerOn       = false;
             ClimbToBackSeat = false;
             StallTimer     = 0;
             Stalls         = 0;
        }

        void OnCharmed(bool /*apply*/) override
        {
        }


        void PassengerBoarded(Unit* who, int8 /*seatId*/, bool apply) override
        {
            if (!apply || who->GetTypeId() != TYPEID_PLAYER)
                return;

             PlayerOn = true;

             // The climb into the back seat (waypoint 19) takes the player off seat 1 and seats him again on seat 2. The
             // re-seat charms the bomber anew: Unit::SetCharmedBy clears its active movement (the escort's MovePoint to the
             // next waypoint), and Start() refuses while escorting. Re-issue the current waypoint on the next update, and
             // take back control of the bomber from the client (PlayerOn, UpdateAI) as on the first boarding.
             if (HasEscortState(STATE_ESCORT_ESCORTING))
             {
                 who->RemoveAurasDueToSpell(SPELL_OF_VEHICLE_PARACHUTE);
                 SetWPStarTimer(1);
                 return;
             }

             Start(false, true, who->GetGUID());
        }

        void WaypointReached(uint32 i) override
        {
            Player* player = GetPlayerForEscort();
            if (!player)
                return;

            Vehicle*  v = me->GetVehicleKit();
            if (!v)
                return;

            Stalls = 0;

            if (i == WP_OF_BACK_SEAT)
            {
                // "Get in the back seat...": the ladder goes, and the player climbs into the back seat on the next update
                // (not from inside the movement generator's finalize, which is where WaypointReached runs).
                me->RemoveAurasDueToSpell(SPELL_OF_ROPE_LADDER);
                ClimbToBackSeat = true;
            }

            Unit* sassy = v->GetPassenger(0);
            if (!sassy || !sassy->ToCreature())
                return;

            switch(i)
            {
                case 1:
                    sCreatureTextMgr->SendChat(sassy->ToCreature(), TEXT_GENERIC_0, player->GetGUID());
                    break;
                case 3:
                    sCreatureTextMgr->SendChat(sassy->ToCreature(), TEXT_GENERIC_1, player->GetGUID());
                    break;
                case 8:
                    sCreatureTextMgr->SendChat(sassy->ToCreature(), TEXT_OF_ON_FIRE, player->GetGUID());
                    break;
                case 11:
                    sCreatureTextMgr->SendChat(sassy->ToCreature(), TEXT_OF_YEE_HAW, player->GetGUID());
                    break;
                case 15:
                    sCreatureTextMgr->SendChat(sassy->ToCreature(), TEXT_OF_TOWN_IN_A_BOX, player->GetGUID());
                    break;
                case WP_OF_BACK_SEAT:
                    sCreatureTextMgr->SendChat(sassy->ToCreature(), TEXT_OF_BACK_SEAT, player->GetGUID());
                    break;
                case 23:
                    sCreatureTextMgr->SendChat(sassy->ToCreature(), TEXT_OF_TOAST, player->GetGUID());
                    break;
            }

            // The set-down does not depend on Sassy being in her seat
            if (i == WP_OF_SET_DOWN)
            {
                SetEscortPaused(true);
                player->ExitVehicle();
            }
        }

        // The ride cannot go on: off the bomber and onto the ground beside Bamm Megabomb at the Warchief's Lookout, where the
        // flight ends (as a relog on the bomber does, player_lost_isles_l2a_rides). 25023 has no objective, so he can hand in.
        void SetRiderDown()
        {
            SetEscortPaused(true);

            Player* player = GetPlayerForEscort();
            if (!player || player->GetVehicleBase() != me)
                return;

            TC_LOG_ERROR("scripts", "npc_flying_bomber: the bomber of %s stopped before waypoint %u and could not go on, setting them down at the Lookout",
                player->GetName(), GetCurentWP());

            // Gravity held over the exit's jump, the teleport 300 ms later (as the 14243 abandon above)
            HoldInAir(player);
            player->ExitVehicle();
            player->AddDelayedEvent(300, [player]() -> void
            {
                if (player->IsInWorld() && !player->GetVehicle() && player->GetMapId() == 648 && !player->IsBeingTeleported()
                    && !player->GetSession()->PlayerLogout())
                {
                    player->SetFallInformation(0, L2aLookoutPos.GetPositionZ());
                    player->NearTeleportTo(L2aLookoutPos);
                }
                ScheduleGravityRestore(player);
            });
        }

        void UpdateAI(uint32 diff) override
        {
            // Before the escort's update, not after it. Both seats are control seats (VEHICLE_SEAT_FLAG_CAN_CONTROL), so each
            // boarding charms the bomber and hands it to the client; SetClientControl(me, false) takes it back, but it also
            // re-initializes the bomber's motion master (Unit::SetMovedUnit -> MotionMaster::Initialize), which deletes the
            // escort's MovePoint. On the first boarding the escort has not moved yet (its 2.5 s start delay). After the climb
            // into the back seat the waypoint is issued again on this very update: done after it, the take-back deleted that
            // MovePoint, the bomber flew out its last spline to waypoint 20 with no movement generator to report the arrival,
            // and hung there for good with the rider in a seat that has no exit, a stopped bomber he could steer.
            if (PlayerOn)
            {
                if (Player* player = GetPlayerForEscort())
                    player->SetClientControl(me, 0);
                PlayerOn = false;
            }

            npc_escortAI::UpdateAI(diff);

            // Safety net (ours): escorting, not at the set-down, not fighting or returning, and not moving to a waypoint. The
            // waypoints have no wait time, so that lasts one update at most (2.5 s before the first); longer means the
            // movement was lost. Issue the current waypoint again; if that keeps failing, set the rider down.
            if (HasEscortState(STATE_ESCORT_ESCORTING) && !HasEscortState(STATE_ESCORT_PAUSED) && !HasEscortState(STATE_ESCORT_RETURNING)
                && !me->getVictim() && me->GetMotionMaster()->GetCurrentMovementGeneratorType() != POINT_MOTION_TYPE)
            {
                StallTimer += diff;
                if (StallTimer >= OF_STALL_CHECK_MS)
                {
                    StallTimer = 0;
                    if (++Stalls > OF_STALLS_MAX)
                        SetRiderDown();
                    else
                    {
                        if (Player* player = GetPlayerForEscort())
                            player->SetClientControl(me, 0);
                        SetWPStarTimer(1);
                    }
                }
            }
            else
                StallTimer = 0;

            if (ClimbToBackSeat)
            {
                ClimbToBackSeat = false;
                Vehicle* v = me->GetVehicleKit();
                Player* player = GetPlayerForEscort();
                // Both seats have VEHICLE_SEAT_FLAG_DISABLE_GRAVITY, so the re-seat keeps him in the air (no HoldInAir needed).
                if (v && player && player->GetVehicleBase() == me && player->GetTransSeat() == SEAT_OF_LADDER && !v->GetPassenger(SEAT_OF_BACK_SEAT))
                    player->ChangeSeat(SEAT_OF_BACK_SEAT);
            }
        }
    };
};
// B33: a labor mine follower that no longer comes by itself (defined with the mine followers, C-L5b)
static bool IsLostIslesMineFollowerLost(Player* player, Creature* follower);
static void TendLostIslesMineFollower(Player* player, Creature* follower);

// Kaja'Cola Gives You IDEAS! (TM): Dummy To Assistant Greely
class spell_kcgyi_assistant_greely : public SpellScriptLoader
{
public:
    spell_kcgyi_assistant_greely() : SpellScriptLoader("spell_kcgyi_assistant_greely") { }

    class spell_kcgyi_assistant_greely_SpellScript : public SpellScript
    {
        PrepareSpellScript(spell_kcgyi_assistant_greely_SpellScript);

        void HandleScript(SpellEffIndex effIndex)
        {
            PreventHitDefaultEffect(effIndex);

            Unit* caster =  GetCaster();
            if (!caster || caster->GetTypeId() != TYPEID_PLAYER)
                return;

            // 73607 also comes from the mine's area rows now (C-L5b), which fire for a ghost too: no follower for the dead;
            // the resurrection's zone/area update brings her back
            if (!caster->IsAlive())
                return;

            if (caster->GetTypeId() == TYPEID_PLAYER &&
                caster->ToPlayer()->GetQuestStatus(QUEST_COLA_GIVE_YOU_IDEAS) != QUEST_STATUS_REWARDED)
                return;

            Unit* target = GetHitUnit();
            if (!target)
                return;

            // B33: this runs every second (73607's tick). She is there only while she is alive and still comes along: a
            // Greely left behind (no path to the player, stuck, far away) or dead used to count as present, so the one
            // quest giver and ender of Morale Boost (25122) and Throw It On the Ground! (25123) stayed away until a relog.
            // Such a one is sent away and a new one summoned at the player.
            std::list<Creature*> Minions;
            caster->GetAllMinionsByEntry(Minions, NPC_KCGYI_GREELY);
            Creature* greely = nullptr;
            for (Creature* minion : Minions)
            {
                if (minion->IsAlive() && !IsLostIslesMineFollowerLost(caster->ToPlayer(), minion))
                {
                    greely = minion;
                    break;
                }
            }

            if (greely)
            {
                TendLostIslesMineFollower(caster->ToPlayer(), greely);
                return;
            }

            for (Creature* minion : Minions)
                minion->DespawnOrUnsummon();

            caster->CastSpell(caster, SPELL_KCGYI_SUMMON_GREELY, true);
            GreetOnce(caster->ToPlayer());
        }

        // F-B (walks WG M2, C-L5b review M1): "I'VE GOT AN IDEA!" (39199 group 0, BroadcastText 39259, a yell) comes once per
        // player when she first joins him after the 25110 hand-in, before he takes Morale Boost from her. It was her SmartAI
        // AI-init row (Legion's 39199 id 0, removed in SQL), so every re-summon yelled it: zone change, login, resurrection
        // and, since C-L5b's mine area rows, every walk back into the mine, Sky Falls or the lumber yard. The summon above is
        // synchronous (73603, triggered), so the new minion is found at once. Ours: once per player per server run, only
        // while 25122 is not yet taken (MoP yells it on the 73631 tick).
        static void GreetOnce(Player* player)
        {
            if (!player || player->GetQuestStatus(QUEST_MORALE_BOOST) != QUEST_STATUS_NONE)
                return;

            // the newest one: a lost Greely sent away in this same update is still in the list (B33)
            std::list<Creature*> greelys;
            player->GetAllMinionsByEntry(greelys, NPC_KCGYI_GREELY);
            if (greelys.empty())
                return;

            {
                static std::mutex lock;
                static std::unordered_set<ObjectGuid> greeted;
                std::lock_guard<std::mutex> guard(lock);
                if (!greeted.insert(player->GetGUID()).second)
                    return;
            }

            sCreatureTextMgr->SendChat(greelys.back(), 0, player->GetGUID());
        }

        void Register() override
        {
            OnEffectHitTarget += SpellEffectFn(spell_kcgyi_assistant_greely_SpellScript::HandleScript, EFFECT_0, SPELL_EFFECT_DUMMY);
        }
    };

    SpellScript* GetSpellScript() const override
    {
        return new spell_kcgyi_assistant_greely_SpellScript();
    }
};

// 25122 Morale Boost (C-L5a): a Kaja'Cola Zero-One thrown at a goblin of the labor mine makes it yell an idea from one
// shared pool (BroadcastText 37326-37365, 37413-37429; creature_text 38409 group 2, 38745 group 1, 2026_12_24_38).
enum MoraleBoostIdeas
{
    SPELL_MB_INTIMIDATED                         = 73617, // the cowering slaves of the mine (creature_addon, TDB 12.1)
    TEXT_MB_IDEA_SURVIVOR                        = 2,     // Goblin Survivor 38409
    TEXT_MB_IDEA_CITIZEN                         = 1,     // Kezan Citizen 38745
    NPC_MB_FOLLOWER_ACE                          = 39198, // summoned by 73602 -> 73601
    NPC_MB_FOLLOWER_IZZY                         = 39200, // 73613 -> 73609
    NPC_MB_FOLLOWER_GOBBER                       = 39201, // 73614 -> 73611
};

//Kaja'Cola Zero-One
class spell_cola_zero_one : public SpellScriptLoader
{
public:
    spell_cola_zero_one() : SpellScriptLoader("spell_cola_zero_one") { }

    class spell_cola_zero_one_SpellScript : public SpellScript
    {
        PrepareSpellScript(spell_cola_zero_one_SpellScript);

        void HandleScript(SpellEffIndex effIndex)
        {
            PreventHitDefaultEffect(effIndex);

            Unit* caster =  GetCaster();
            if (!caster || caster->GetTypeId() != TYPEID_PLAYER)
                return;

            //if (caster->GetTypeId() == TYPEID_PLAYER &&
            //    caster->ToPlayer()->GetQuestStatus(QUEST_MORALE_BOOST) != QUEST_STATUS_REWARDED)
            //    return;

            Unit* target = GetHitUnit();
            if (!target || !target->ToCreature())
                return;

            switch(target->GetEntry())
            {
                case NPC_MB_KEZAN_CITIZEN:
                case NPC_MB_KEZAN_CITIZEN2:
                    // C-L5a: the idea pool group (group 0 mixes ideas with hurt lines), and the goblin stands up: the
                    // Intimidated aura goes, so the cola's conditions refuse a second cola on a goblin that is leaving.
                    sCreatureTextMgr->SendChat(target->ToCreature(), target->GetEntry() == NPC_MB_KEZAN_CITIZEN2 ? TEXT_MB_IDEA_SURVIVOR : TEXT_MB_IDEA_CITIZEN, caster->GetGUID());
                    target->RemoveAurasDueToSpell(SPELL_MB_INTIMIDATED);
                    caster->ToPlayer()->KilledMonsterCredit(NPC_MB_KEZAN_CITIZEN2);
                    target->SetUInt32Value(UNIT_FIELD_EMOTE_STATE, 0);
                    target->GetMotionMaster()->MoveFollow(caster, 1.0f, 0);
                    target->ToCreature()->DespawnOrUnsummon(5000);
                    break;
                // The mine copy stays for everyone else (it used to despawn for all players for its 120 s respawn): the
                // Freed spell takes this player's See Quest Invisibility aura (73593 / 73595 / 73597, C-L5b), so only he
                // loses sight of it, and summons his follower with its controller. The credit comes first: the
                // controller's check (spell_lost_isles_mine_follower_controller) wants the freed objective counted.
                case NPC_MB_IZI:
                    caster->ToPlayer()->KilledMonsterCredit(NPC_MB_IZI);
                    caster->CastSpell(caster, SPELL_FM_IZZY_FREED, true);
                    break;
                case NPC_MB_GOOBER:
                    caster->ToPlayer()->KilledMonsterCredit(NPC_MB_GOOBER);
                    caster->CastSpell(caster, SPELL_FM_GOOBER_FREED, true);
                    break;
                case NPC_MB_ACE:
                    caster->ToPlayer()->KilledMonsterCredit(NPC_MB_ACE);
                    caster->CastSpell(caster, SPELL_FM_ACE_FREED, true);
                    break;
            }

            // C-L5a: Ace, Izzy and Gobber yell their idea from the follower the Freed spell gave the player (TDB 12.1: "Ace to
            // Player" 39198, "Izzy to Player" 39200; Gobber 39201 the shared pool, ours). Half a second later, once the
            // Freed spell's triggered summon has surely run.
            uint32 followerEntry = 0;
            switch (target->GetEntry())
            {
                case NPC_MB_ACE:    followerEntry = NPC_MB_FOLLOWER_ACE;    break;
                case NPC_MB_IZI:    followerEntry = NPC_MB_FOLLOWER_IZZY;   break;
                case NPC_MB_GOOBER: followerEntry = NPC_MB_FOLLOWER_GOBBER; break;
                default: break;
            }

            if (followerEntry)
            {
                caster->AddDelayedEvent(500, [caster, followerEntry]() -> void
                {
                    std::list<Creature*> followers;
                    caster->GetAllMinionsByEntry(followers, followerEntry);
                    for (Creature* follower : followers)
                    {
                        if (!follower->IsAlive())
                            continue;
                        sCreatureTextMgr->SendChat(follower, TEXT_GENERIC_0, caster->GetGUID());
                        break;
                    }
                });
            }
        }

        void Register() override
        {
            OnEffectHitTarget += SpellEffectFn(spell_cola_zero_one_SpellScript::HandleScript, EFFECT_0, SPELL_EFFECT_DUMMY);
        }
    };

    SpellScript* GetSpellScript() const override
    {
        return new spell_cola_zero_one_SpellScript();
    }
};

class npc_footbomb_uniform : public CreatureScript
{
public:
    npc_footbomb_uniform() : CreatureScript("npc_footbomb_uniform") { }

    CreatureAI* GetAI(Creature* creature) const override
    {
        return new npc_footbomb_uniformAI (creature);
    }

    struct npc_footbomb_uniformAI : public npc_escortAI
    {
        npc_footbomb_uniformAI(Creature* creature) : npc_escortAI(creature) {}

        bool PlayerOn;
        void Reset() override
        {
             PlayerOn       = false;
        }

        void OnCharmed(bool /*apply*/) override
        {
        }

        void PassengerBoarded(Unit* who, int8 /*seatId*/, bool apply) override
        {
            if (!apply || who->GetTypeId() != TYPEID_PLAYER)
                return;

             PlayerOn = true;
             Start(false, true, who->GetGUID());
        }

        void WaypointReached(uint32 i) override
        {
            if (i == 12)
            {
                if (Player* player = GetPlayerForEscort())
                {
                    SetEscortPaused(true);
                    player->ExitVehicle();
                }
            }
        }

        void UpdateAI(uint32 diff) override
        {
            npc_escortAI::UpdateAI(diff);
            
            if (PlayerOn)
            {
                if (Player* player = GetPlayerForEscort())
                    player->SetClientControl(me, 0);
                PlayerOn = false;
            }
        }
    };
};

class npc_captured_goblin : public CreatureScript
{
    public:
        npc_captured_goblin() : CreatureScript("npc_captured_goblin") { }

    struct npc_captured_goblinAI : public Scripted_NoMovementAI
    {
        npc_captured_goblinAI(Creature* creature) : Scripted_NoMovementAI(creature) { }

        EventMap events;

        void Reset() override
        {
            events.Reset();
        }
        
        void SpellHit(Unit* caster, SpellInfo const* spell) override
        {
            if (caster->GetTypeId() != TYPEID_PLAYER || spell->Id != SPELL_EC_ON_INTERACT)
                return;

            Player *player = caster->ToPlayer();

            if (player->GetQuestStatus(QUEST_ESCAPE_VELOCITY) != QUEST_STATUS_INCOMPLETE)
                return;

            sCreatureTextMgr->SendChat(me, TEXT_GENERIC_0, caster->GetGUID());
            me->CastSpell(me, SPELL_EC_ROCKETS, true);
            player->KilledMonsterCredit(me->GetEntry());
            events.ScheduleEvent(EVENT_GENERIC_1, 3000);
        }

        void MovementInform(uint32 moveType, uint32 pointId) override
        {
            if (pointId == EVENT_POINT_MINE)
                me->DespawnOrUnsummon(0);
        }

        void UpdateAI(uint32 diff) override
        {

            events.Update(diff);

            while (uint32 eventId = events.ExecuteEvent())
                me->GetMotionMaster()->MovePoint(EVENT_POINT_MINE, me->m_positionX, me->m_positionY, me->m_positionZ+200.0f);
            // SMSG_SET_PLAY_HOVER_ANIM
        }
    };

    CreatureAI* GetAI(Creature* creature) const override
    {
        return new npc_captured_goblinAI(creature);
    }
};

#include "TaskScheduler.h"

// ---- C-L6 (goblin-start port): Good-bye, Sweet Oil 25207 explosions -------------------------------------------------
// Pressing the Big Red Button (GO 205061, a type-22 spellcaster: the player casts 73892 on himself in GameObject::Use)
// sets the KTC oil platform off. The DB2 has the pieces and nothing cast them: 73888 "Summon Explosion Controller Bunny"
// (summons 39383 at the caster for 10 s, plus a second credit for 39393) and 73904 / 73890 / 73891 "Explosions 01-03"
// (dummies at TARGET_DEST_NEARBY_ENTRY; conditions name the gigantic bunnies 39375). Sourced: the spells, comment
// 2011-01-20 ("a lot of things caught on fire"). Ours (MoP): six blasts, 0.5 s then every 1.5 s, each
// at a random bunny within 250 yd. The trigger is a SpellScript on 73892, because Legion's SmartGameObjectAI never sees a
// type-22 use (no GossipUse override, no loot state change).
enum LostIslesSweetOil
{
    QUEST_GOODBYE_SWEET_OIL                 = 25207,
    SPELL_SWEET_OIL_SUMMON_CONTROLLER       = 73888,
    SPELL_SWEET_OIL_EXPLOSIONS_01           = 73904,
    SPELL_SWEET_OIL_EXPLOSIONS_02           = 73890,
    SPELL_SWEET_OIL_EXPLOSIONS_03           = 73891,
    NPC_SWEET_OIL_GIGANTIC_BUNNY            = 39375,
};

// 73892 Big Red Button: with Good-bye, Sweet Oil in the log (incomplete or complete), the press also starts the explosions.
class spell_lost_isles_big_red_button : public SpellScript
{
    PrepareSpellScript(spell_lost_isles_big_red_button);

    void HandleAfterCast()
    {
        Player* player = GetCaster() ? GetCaster()->ToPlayer() : nullptr;
        if (!player)
            return;

        QuestStatus const status = player->GetQuestStatus(QUEST_GOODBYE_SWEET_OIL);
        if (status == QUEST_STATUS_INCOMPLETE || status == QUEST_STATUS_COMPLETE)
            player->CastSpell(player, SPELL_SWEET_OIL_SUMMON_CONTROLLER, true);
    }

    void Register() override
    {
        AfterCast += SpellCastFn(spell_lost_isles_big_red_button::HandleAfterCast);
    }
};

// 39383 Good-bye, Sweet Oil Explosion Controller Bunny: six triggered explosions over about 8 s, then 73888's 10 s run out.
struct npc_lost_isles_sweet_oil_explosion_controller : public ScriptedAI
{
    npc_lost_isles_sweet_oil_explosion_controller(Creature* creature) : ScriptedAI(creature) { }

    void IsSummonedBy(Unit* /*summoner*/) override
    {
        static uint32 const sequence[] = { SPELL_SWEET_OIL_EXPLOSIONS_01, SPELL_SWEET_OIL_EXPLOSIONS_02, SPELL_SWEET_OIL_EXPLOSIONS_03,
            SPELL_SWEET_OIL_EXPLOSIONS_01, SPELL_SWEET_OIL_EXPLOSIONS_02, SPELL_SWEET_OIL_EXPLOSIONS_03 };

        uint32 delay = 500;
        for (uint32 spellId : sequence)
        {
            _scheduler.Schedule(Milliseconds(delay), [this, spellId](TaskContext /*context*/)
            {
                me->CastSpell(me, spellId, true);
            });
            delay += 1500;
        }
    }

    void AttackStart(Unit* /*who*/) override { }
    void MoveInLineOfSight(Unit* /*who*/) override { }

    void UpdateAI(uint32 diff) override
    {
        _scheduler.Update(diff);
    }

private:
    TaskScheduler _scheduler;
};

// 73904 / 73890 / 73891: the nearby search returns the closest gigantic bunny only; pick a random one of the caster's
// phase within 250 yd instead, so the blasts spread over the platform (5 bunnies share mask 32768 today, 14 after LP's H-3).
class spell_lost_isles_sweet_oil_explosion : public SpellScript
{
    PrepareSpellScript(spell_lost_isles_sweet_oil_explosion);

    void PickBunny(WorldObject*& target)
    {
        Unit* caster = GetCaster();
        if (!caster)
            return;

        std::list<Creature*> bunnies;
        caster->GetCreatureListWithEntryInGrid(bunnies, NPC_SWEET_OIL_GIGANTIC_BUNNY, 250.0f);
        if (!bunnies.empty())
            target = Trinity::Containers::SelectRandomContainerElement(bunnies);
    }

    void Register() override
    {
        OnObjectTargetSelect += SpellObjectTargetSelectFn(spell_lost_isles_sweet_oil_explosion::PickBunny, EFFECT_0, TARGET_DEST_NEARBY_ENTRY);
    }
};
// ---- end C-L6 Good-bye, Sweet Oil ------------------------------------------------------------------------------------

// ---- C-L6 (goblin-start port): Final Confrontation 25251, the Ultimate Footbomb Uniform leash ------------------------
// A driver who strays from the Slave Pits (4956) and the Gallywix Docks (4954) is warned once (BroadcastText 39579, boss
// whisper, creature_text 39598 group 0) and loses the suit after 15 s outside. Sourced: comment 2013-12-25 [+6] ("a message
// that you need to return to the Slave Pits if you stray too far, and you get about 15-20 seconds before you lose the
// suit"), BroadcastText 39579 (7.3.5). Ours (MoP 24060194): the 15 s, the two areas, a plain exit instead of the unproven
// involuntary-exit spells 74016 / 74017, and the exit when 25251 has left the log by abandoning it (the hand-in exit is
// Sassy's SmartAI on 25251 reward). The seat (7638) is CAN_CONTROL: VehicleAI::OnCharmed keeps this AI running while the
// player drives (it does not hand the creature to PossessedAI as CreatureAI::OnCharmed does).
enum LostIslesUniformLeash
{
    AREA_LI_GALLYWIX_DOCKS                  = 4954,
    AREA_LI_SLAVE_PITS                      = 4956,
    TEXT_UNIFORM_OUT_OF_BOUNDS              = 0,
    UNIFORM_LEASH_MS                        = 15000,
};

struct npc_lost_isles_ultimate_footbomb_uniform : public VehicleAI
{
    npc_lost_isles_ultimate_footbomb_uniform(Creature* creature) : VehicleAI(creature), _checkTimer(1000), _outside(0) { }

    void UpdateAI(uint32 diff) override
    {
        VehicleAI::UpdateAI(diff);

        if (_checkTimer > diff)
        {
            _checkTimer -= diff;
            return;
        }
        uint32 const elapsed = 1000 + (diff - _checkTimer);
        _checkTimer = 1000;

        Vehicle* kit = me->GetVehicleKit();
        Unit* passenger = kit ? kit->GetPassenger(0) : nullptr;
        Player* player = passenger ? passenger->ToPlayer() : nullptr;
        if (!player)
        {
            _outside = 0;
            return;
        }

        // Abandoned while seated: nothing to fight for any more.
        if (player->GetQuestStatus(QUEST_FINAL_CONFRONTATION) == QUEST_STATUS_NONE)
        {
            _outside = 0;
            player->ExitVehicle();
            me->DespawnOrUnsummon(1000);
            return;
        }

        uint32 const area = player->GetAreaId();
        if (area == AREA_LI_GALLYWIX_DOCKS || area == AREA_LI_SLAVE_PITS)
        {
            _outside = 0;
            return;
        }

        if (!_outside)
            Talk(TEXT_UNIFORM_OUT_OF_BOUNDS, player->GetGUID());

        _outside += elapsed;
        if (_outside >= UNIFORM_LEASH_MS)
        {
            _outside = 0;
            player->ExitVehicle();
            me->DespawnOrUnsummon(1000);
        }
    }

private:
    uint32 _checkTimer;
    uint32 _outside;
};
// ---- end C-L6 uniform leash ------------------------------------------------------------------------------------------

// ---- C-L6 (goblin-start port): Final Confrontation 25251, Trade Prince Gallywix at the docks -------------------------
// Replaces UWOW's unregistered npc_trade_prince_gallywix_final (its fight actor was the hostile copy 395820, removed in SQL).
// What the player sees: Thrall and Gallywix are already trading blows on the docks. A player in the Ultimate Footbomb
// Uniform (39598) coming within 40 yd makes Gallywix yell and turn on the uniform; he yells the line of each ability he
// uses (Revenue Stream, Unload Toxic Assets, Downsizing, You're Fired; Call A Meeting without a line) and fights only
// uniforms. Thrall's blows never take him below 10 %, so the uniformed player finishes him. The finishing blow does not
// kill: he surrenders (Uncle / beaten / your goblin / Thrall grunts / Thrall: remain Trade Prince / representative /
// new home / Long live; the order of Wowpedia, TDB 12.1 and UWOW's own chain), the credit goes to the finisher, his group within 80 yd and every uniformed player within 80 yd,
// and both leave, back after 120 s. A player who loses his suit or steps away puts the fight on hold: Gallywix keeps his
// wounds, uses no abilities and Thrall's blows do nothing, until a uniform comes back; after 2 min on hold, or with no
// player on 25251 alive within 250 yd, the encounter resets (full health).
// Sourced: quest text and Wowpedia (Thrall "locked in combat" with Gallywix, the uniform fight, "they both disappear"),
// TDB 12.1 texts per ability and the surrender lines (SQL), the five spells (7.3.5 DB2). Ours (MoP lovolc_npc_prince):
// the 40 yd start, the 10 % / 90 % NPC damage floors, Thrall's 80 % floor, the 5 s minimum ability timer, the 80 yd credit, the
// hold with its 2 min / 250 yd and the 1 s pause between voices.
// Lines never talk over each other (B1, 2026-12-09): each yell waits until the voice of the one before is over, by the
// length of its 7.3.5 sound file (wow.zamimg.com sound-ids, VO_QE_LI_Gallywix_LIEvent01-17, VO_QE_DT_Thrall_LIEvent08-10;
// longest variant of a group). The next ability waits for its line to end plus 1 s, the first one for the arrival yell
// (9.4 s); the surrender chain keeps its order with 1 s between voices. A player whose Gallywix credit is in his log is no
// opponent any more (B2): he can stand at the docks in his uniform without starting the fight again, and Gallywix and
// Thrall come back after their spawntimesecs (120 s, as TDB 12.1's two 39582 spawns) rather than 5 s.
// Legion specifics: Creature::Respawn skips UpdateEntry for an unchanged entry and CreatureAI::EnterEvadeMode does not heal,
// so Reset gives the template faction back and heals (Reset runs on evade, respawn and AI init only); Thrall is passive
// (SQL) and fights only because this script gives him Gallywix; the rider sits in seat 7638 (PASSENGER_NOT_SELECTABLE,
// Unit::Attack refuses him), so the target is always the uniform creature.
#include "Group.h"

enum LostIslesFinalConfrontation
{
    NPC_LI_ULTIMATE_FOOTBOMB_UNIFORM        = 39598,
    NPC_LI_THRALL_DOCKS                     = 39594,
    NPC_LI_GALLYWIX_CREDIT                  = 39582,

    SPELL_GALLYWIX_REVENUE_STREAM           = 74005,
    SPELL_GALLYWIX_UNLOAD_TOXIC_ASSETS      = 74000,
    SPELL_GALLYWIX_DOWNSIZING               = 74003,
    SPELL_GALLYWIX_YOURE_FIRED              = 74004,
    SPELL_GALLYWIX_CALL_A_MEETING           = 81000,

    TEXT_GALLYWIX_ARRIVAL                   = 0,
    TEXT_GALLYWIX_REVENUE_STREAM            = 1,
    TEXT_GALLYWIX_TOXIC_ASSETS              = 2,
    TEXT_GALLYWIX_DOWNSIZING                = 3,
    TEXT_GALLYWIX_YOURE_FIRED               = 4,
    TEXT_GALLYWIX_UNCLE                     = 5,
    TEXT_GALLYWIX_BEATEN                    = 6,
    TEXT_GALLYWIX_YOUR_GOBLIN               = 7,
    TEXT_GALLYWIX_LONG_LIVE                 = 8,

    TEXT_THRALL_REMAIN_TRADE_PRINCE         = 0,
    TEXT_THRALL_REPRESENTATIVE              = 1,
    TEXT_THRALL_NEW_HOME                    = 2,
    TEXT_THRALL_GRUNTS                      = 3,

    // Voice length of the longest line in each ability group (ms), and the pause after a voice before the next one.
    VOICE_GALLYWIX_ARRIVAL_MS               = 9400, // 19567
    VOICE_GALLYWIX_REVENUE_STREAM_MS        = 4100, // 19577 (19578 3.1 s, 19579 2.3 s)
    VOICE_GALLYWIX_TOXIC_ASSETS_MS          = 5600, // 19569 (19568 4.3 s, 19570 4.3 s)
    VOICE_GALLYWIX_DOWNSIZING_MS            = 4900, // 19573 (19571 3.9 s, 39557 silent)
    VOICE_GALLYWIX_YOURE_FIRED_MS           = 4300, // 19575 (19574 3.1 s, 39564 silent)
    VOICE_GAP_MS                            = 1000,
    GALLYWIX_ABILITY_MS                     = 5000,
};

struct npc_lost_isles_gallywix_final : public ScriptedAI
{
    npc_lost_isles_gallywix_final(Creature* creature) : ScriptedAI(creature) { }

    void Reset() override
    {
        _scheduler.CancelAll();
        _started = false;
        _ended = false;
        _holding = false;
        _holdTime = 0;
        _spellTimer = GALLYWIX_ABILITY_MS;

        me->setFaction(me->GetCreatureTemplate()->faction);
        if (me->IsAlive())
            me->SetFullHealth();

        StopThrall();
        SchedulePreFight();
    }

    void MoveInLineOfSight(Unit* who) override
    {
        if (!who || _ended || (_started && !_holding) || me->IsInEvadeMode() || !me->IsWithinDistInMap(who, 40.0f))
            return;

        Creature* uniform = RiddenUniform(who);
        if (!uniform)
            return;

        if (_holding)
        {
            _holding = false;
            _holdTime = 0;
            me->AddThreat(uniform, 1.0f);
            AttackStart(uniform);
            return;
        }

        _started = true;
        _spellTimer = VOICE_GALLYWIX_ARRIVAL_MS + VOICE_GAP_MS;
        if (Unit* rider = uniform->GetVehicleKit()->GetPassenger(0))
            Talk(TEXT_GALLYWIX_ARRIVAL, rider->GetGUID());

        me->getThreatManager().resetAllAggro();
        me->AddThreat(uniform, 1.0f);
        AttackStart(uniform);

        if (Creature* thrall = me->FindNearestCreature(NPC_LI_THRALL_DOCKS, 60.0f))
            if (thrall->IsAIEnabled && !thrall->isInCombat() && !thrall->IsInEvadeMode())
                thrall->AI()->AttackStart(me);
    }

    void DamageTaken(Unit* attacker, uint32& damage, DamageEffectType /*dmgType*/) override
    {
        if (_ended)
        {
            damage = 0;
            return;
        }

        Player* owner = attacker ? attacker->GetCharmerOrOwnerPlayerOrPlayerItself() : nullptr;
        if (!owner)
        {
            // Thrall and any other NPC: nothing while on hold, never below 90 % before the fight and 10 % in it.
            if (_holding)
            {
                damage = 0;
                return;
            }

            uint64 const floorHp = me->CountPctFromMaxHealth(_started ? 10 : 90);
            uint64 const health = me->GetHealth();
            damage = health > floorHp ? uint32(std::min<uint64>(damage, health - floorHp)) : 0;
            return;
        }

        if (damage < me->GetHealth())
            return;

        damage = 0;
        Surrender(owner);
    }

    void DamageDealt(Unit* victim, uint32& damage, DamageEffectType /*damageType*/) override
    {
        // Thrall is never beaten below 80 % (MoP's sparring value; Legion has no creature_sparring_template).
        if (!victim || victim->GetEntry() != NPC_LI_THRALL_DOCKS)
            return;

        uint64 const floorHp = victim->CountPctFromMaxHealth(80);
        uint64 const health = victim->GetHealth();
        damage = health > floorHp ? uint32(std::min<uint64>(damage, health - floorHp)) : 0;
    }

    void UpdateAI(uint32 diff) override
    {
        _scheduler.Update(diff);

        if (_ended)
            return;

        // In the fight the target is chosen here, not by UpdateVictim: Legion's ThreatContainer::selectNextVictim ranks a
        // charmed unit (the driven uniform) as second choice and would hand the victim to Thrall on every update.
        if (_started && !_holding)
        {
            if (!me->isInCombat())
                return;
        }
        else if (!UpdateVictim())
            return;

        // Sort the threat list: the target is always a live, ridden uniform. Unsuited players, riderless uniforms and any
        // other unit get no threat; Thrall keeps his while there is no uniform (pre-fight and hold) and none in the fight.
        std::vector<Unit*> thralls;
        std::vector<Unit*> others;
        Unit* uniformTarget = nullptr;
        std::list<HostileReference*> const threatList = me->getThreatManager().getThreatList();
        for (HostileReference* ref : threatList)
        {
            Unit* victim = ref ? ref->getTarget() : nullptr;
            if (!victim)
                continue;

            if (Creature* uniform = RiddenUniform(victim))
            {
                // Out of his reach (Creature::canCreatureAttack: leash from home, visibility) counts as no uniform: hold.
                if (!me->canCreatureAttack(uniform))
                    continue;
                if (!uniformTarget || victim == uniform)
                    uniformTarget = uniform;
            }
            else if (victim->GetEntry() == NPC_LI_THRALL_DOCKS)
                thralls.push_back(victim);
            else
                others.push_back(victim);
        }

        for (Unit* unit : others)
            me->getThreatManager().modifyThreatPercent(unit, -100);

        // Before anyone comes in a uniform: blows with Thrall only, no abilities or yells.
        if (!_started)
        {
            if (me->getVictim() && me->getVictim()->GetEntry() != NPC_LI_THRALL_DOCKS)
                AttackThrall();
            DoMeleeAttackIfReady();
            return;
        }

        if (!uniformTarget)
        {
            if (!_holding)
            {
                _holding = true;
                _holdTime = 0;
            }
            _holdTime += diff;

            if (_holdTime >= 2 * MINUTE * IN_MILLISECONDS || !AnyEngagedPlayer())
            {
                EnterEvadeMode();
                return;
            }

            if (me->getVictim() && me->getVictim()->GetEntry() != NPC_LI_THRALL_DOCKS)
                AttackThrall();
            DoMeleeAttackIfReady();
            return;
        }

        _holding = false;
        _holdTime = 0;

        for (Unit* thrall : thralls)
            me->getThreatManager().modifyThreatPercent(thrall, -100);

        if (me->getVictim() != uniformTarget && (!me->getVictim() || !RiddenUniform(me->getVictim())))
        {
            me->AddThreat(uniformTarget, 1.0f);
            AttackStart(uniformTarget);
        }

        if (_spellTimer <= diff)
        {
            // The next ability waits until this one's line has been spoken (B1).
            uint32 voice = 0;
            if (Unit* victim = me->getVictim())
            {
                switch (urand(0, 4))
                {
                    case 0:
                        me->CastSpell(victim, SPELL_GALLYWIX_REVENUE_STREAM, true);
                        Talk(TEXT_GALLYWIX_REVENUE_STREAM);
                        voice = VOICE_GALLYWIX_REVENUE_STREAM_MS;
                        break;
                    case 1:
                        me->CastSpell(victim, SPELL_GALLYWIX_UNLOAD_TOXIC_ASSETS, true);
                        Talk(TEXT_GALLYWIX_TOXIC_ASSETS);
                        voice = VOICE_GALLYWIX_TOXIC_ASSETS_MS;
                        break;
                    case 2:
                        me->CastSpell(victim, SPELL_GALLYWIX_DOWNSIZING, true);
                        Talk(TEXT_GALLYWIX_DOWNSIZING);
                        voice = VOICE_GALLYWIX_DOWNSIZING_MS;
                        break;
                    case 3:
                        me->CastSpell(victim, SPELL_GALLYWIX_YOURE_FIRED, true);
                        Talk(TEXT_GALLYWIX_YOURE_FIRED);
                        voice = VOICE_GALLYWIX_YOURE_FIRED_MS;
                        break;
                    default:
                        me->CastSpell(victim, SPELL_GALLYWIX_CALL_A_MEETING, true);
                        break;
                }
            }
            _spellTimer = std::max<uint32>(GALLYWIX_ABILITY_MS, voice + VOICE_GAP_MS);
        }
        else
            _spellTimer -= diff;

        DoMeleeAttackIfReady();
    }

private:
    // A live uniform with a player in its seat, given the uniform itself or its rider.
    static Creature* RiddenUniform(Unit* unit)
    {
        if (!unit)
            return nullptr;

        Unit* base = unit->GetTypeId() == TYPEID_PLAYER ? unit->GetVehicleBase() : unit;
        if (!base || base->GetEntry() != NPC_LI_ULTIMATE_FOOTBOMB_UNIFORM || !base->IsAlive() || base->GetTypeId() != TYPEID_UNIT)
            return nullptr;

        Vehicle* kit = base->GetVehicleKit();
        Unit* rider = kit ? kit->GetPassenger(0) : nullptr;
        if (!rider || rider->GetTypeId() != TYPEID_PLAYER)
            return nullptr;

        // A rider who has his Gallywix credit (or no Final Confrontation in the log) is no opponent: he does not start or
        // resume the fight, is not targeted and gets no threat (B2: a finished player at the docks restarted it).
        if (!NeedsGallywixCredit(rider->ToPlayer()))
            return nullptr;

        return base->ToCreature();
    }

    static bool NeedsGallywixCredit(Player* player)
    {
        return player->GetQuestStatus(QUEST_FINAL_CONFRONTATION) == QUEST_STATUS_INCOMPLETE &&
            player->GetQuestObjectiveData(QUEST_FINAL_CONFRONTATION, NPC_LI_GALLYWIX_CREDIT) < 1;
    }

    void AttackThrall()
    {
        if (Creature* thrall = me->FindNearestCreature(NPC_LI_THRALL_DOCKS, 60.0f))
        {
            me->AddThreat(thrall, 1.0f);
            AttackStart(thrall);
        }
    }

    void Surrender(Player* killer)
    {
        _ended = true;
        me->setFaction(35);
        me->CombatStop(true);
        me->DeleteThreatList();
        StopThrall();

        killer->KilledMonsterCredit(NPC_LI_GALLYWIX_CREDIT);

        // His group shares the credit as for a kill: members on this map within 80 yd, in a uniform or not.
        if (Group* group = killer->GetGroup())
            for (GroupReference* ref = group->GetFirstMember(); ref; ref = ref->next())
                if (Player* member = ref->getSource())
                    if (member != killer && member->IsInMap(me) && member->IsAlive() && me->IsWithinDistInMap(member, 80.0f))
                        member->KilledMonsterCredit(NPC_LI_GALLYWIX_CREDIT);

        // Anyone else still in a uniform close by.
        Map::PlayerList const& players = me->GetMap()->GetPlayers();
        for (Map::PlayerList::const_iterator itr = players.begin(); itr != players.end(); ++itr)
            if (Player* player = itr->getSource())
                if (player != killer && player->IsAlive() && me->IsWithinDistInMap(player, 80.0f) && RiddenUniform(player))
                    player->KilledMonsterCredit(NPC_LI_GALLYWIX_CREDIT);

        // Each voice ends before the next starts (B1; voice lengths in brackets): Uncle 2.0 s (3.9), beaten 7.0 s (8.6),
        // your goblin 16.6 s (2.7), Thrall grunts 20.3 s (emote, no voice), remain 21.3 s (4.6), representative 26.9 s
        // (7.3), new home 35.2 s (7.1), Long live 43.3 s (7.2), gone at 51.5 s.
        _scheduler.Schedule(Milliseconds(2000), [this](TaskContext /*context*/) { Talk(TEXT_GALLYWIX_UNCLE); });
        _scheduler.Schedule(Milliseconds(7000), [this](TaskContext /*context*/) { Talk(TEXT_GALLYWIX_BEATEN); });
        _scheduler.Schedule(Milliseconds(16600), [this](TaskContext /*context*/) { Talk(TEXT_GALLYWIX_YOUR_GOBLIN); });
        _scheduler.Schedule(Milliseconds(20300), [this](TaskContext /*context*/) { ThrallTalk(TEXT_THRALL_GRUNTS); });
        _scheduler.Schedule(Milliseconds(21300), [this](TaskContext /*context*/) { ThrallTalk(TEXT_THRALL_REMAIN_TRADE_PRINCE); });
        _scheduler.Schedule(Milliseconds(26900), [this](TaskContext /*context*/) { ThrallTalk(TEXT_THRALL_REPRESENTATIVE); });
        _scheduler.Schedule(Milliseconds(35200), [this](TaskContext /*context*/) { ThrallTalk(TEXT_THRALL_NEW_HOME); });
        _scheduler.Schedule(Milliseconds(43300), [this](TaskContext /*context*/) { Talk(TEXT_GALLYWIX_LONG_LIVE); });
        _scheduler.Schedule(Milliseconds(51500), [this](TaskContext /*context*/)
        {
            // "They both disappear" (Wowpedia); static spawns, back after their spawntimesecs (120 s, as TDB 12.1) for the
            // next player, not 5 s later in front of the one who just finished (B2).
            if (Creature* thrall = me->FindNearestCreature(NPC_LI_THRALL_DOCKS, 60.0f))
                thrall->DespawnOrUnsummon(0, Seconds(std::max<uint32>(thrall->GetRespawnDelay(), 1)));
            me->DespawnOrUnsummon(0, Seconds(std::max<uint32>(me->GetRespawnDelay(), 1)));
        });
    }

    // Thrall "locked in combat" with Gallywix while nobody fights him: every 5 s, if neither is fighting, they engage.
    void SchedulePreFight()
    {
        _scheduler.Schedule(Seconds(5), [this](TaskContext context)
        {
            if (_started || _ended)
                return;

            if (me->IsAlive() && !me->isInCombat() && !me->IsInEvadeMode())
                if (Creature* thrall = me->FindNearestCreature(NPC_LI_THRALL_DOCKS, 30.0f))
                    if (thrall->IsAIEnabled && !thrall->isInCombat() && !thrall->IsInEvadeMode())
                    {
                        AttackStart(thrall);
                        thrall->AI()->AttackStart(me);
                    }

            context.Repeat(Seconds(5));
        });
    }

    // Thrall leaves the fight when it ends (surrender) or when Gallywix resets.
    void StopThrall()
    {
        if (!me->IsInWorld())
            return;

        if (Creature* thrall = me->FindNearestCreature(NPC_LI_THRALL_DOCKS, 60.0f))
            if (thrall->IsAIEnabled && thrall->isInCombat() && thrall->getVictim() == me)
                thrall->AI()->EnterEvadeMode();
    }

    void ThrallTalk(uint8 group)
    {
        if (Creature* thrall = me->FindNearestCreature(NPC_LI_THRALL_DOCKS, 60.0f))
            if (thrall->IsAIEnabled)
                thrall->AI()->Talk(group);
    }

    bool AnyEngagedPlayer() const
    {
        Map::PlayerList const& players = me->GetMap()->GetPlayers();
        for (Map::PlayerList::const_iterator itr = players.begin(); itr != players.end(); ++itr)
            if (Player* player = itr->getSource())
                if (player->IsAlive() && player->GetQuestStatus(QUEST_FINAL_CONFRONTATION) == QUEST_STATUS_INCOMPLETE &&
                    me->IsWithinDistInMap(player, 250.0f))
                    return true;
        return false;
    }

    TaskScheduler _scheduler;
    bool _started = false;
    bool _ended = false;
    bool _holding = false;
    uint32 _holdTime = 0;
    uint32 _spellTimer = GALLYWIX_ABILITY_MS;
};
// ---- end C-L6 Gallywix final ------------------------------------------------------------------------------------------

// ---------------------------------------------------------------------------------------------------------------
// C-L3a (goblin start port, 2026-12; internal notes dossier L3 E3): 24817 A Goblin in Shark's Clothing.
// Mechashark X-Steam 38318 = npc_li_mechashark (it was VehicleAI with no script).
// What the player sees (comments 2012-11-15 "I started to leave the strait and it said I had to go back or my shark robot
// would fall apart", 2012-09-01 "If the Mechashark dies, you are ejected back to land"; 7.3.5 spells 71749 / 71685): out
// of the Dire Strait (area 4816; Legion's strait spawns carry it) the driver gets the whisper "Return to the Dire Strait or
// the Mechashark X-Steam will mysteriously fall apart." and the 15 s "Leaving Dire Strait Warning" on him and the shark;
// back inside it is lifted; still outside after 15 s he is put out and jumps onto the beach by the controllers (71685,
// spell_target_position = the middle controller) and the shark goes. When the shark is destroyed he lands on the same
// beach, and so he does when he leaves the shark himself (B11, 2026-12-06: see PassengerBoarded). Below half health the driver is told once "Use the Mechashark's REPAIR!" (broadcast 40146 of 74899), again after
// a repair above 75 %.
// Sourced: the messages, the spells, the area. Ours (as MoP's loi_npc_mechashark): the 1 s check, the exit by script
// (71690 would force the jump on a seated passenger), the 0.5 s between the exit and the jump, the 75 % re-arm.
// The rest stays VehicleAI (VehicleAI::OnCharmed does not swap the AI while the player drives the CAN_CONTROL seat 7527).
// ---------------------------------------------------------------------------------------------------------------
namespace LiMechashark
{
    enum
    {
        AREA_DIRE_STRAIT                    = 4816,
        SPELL_LEAVING_DIRE_STRAIT_WARNING   = 71749,    // 15 s, on the shark (eff 0) and its master (eff 1)
        SPELL_INVOLUNTARY_EXIT_EFFECT       = 71685,    // jump to spell_target_position + sanctuary
        WHISPER_RETURN                      = 0,        // creature_text 38318 (boss whispers to the driver)
        WHISPER_REPAIR                      = 1,
    };

    // The 0.5 s after the exit is the passenger's own exit jump; then the jump to the beach (the player's own delayed
    // event: dropped with him if he logs out first). His fall starts where he is (the vehicle exit keeps the old fall
    // information, runtime-movement).
    static void JumpToDireStraitBeach(Player* player)
    {
        // A driver whom a teleport took out of the shark (hearthstone, a summon) is elsewhere by then: he is left there.
        Position const from = player->GetPosition();
        player->AddDelayedEvent(500, [player, from]() -> void
        {
            if (!player->IsInWorld() || !player->IsAlive() || player->GetVehicle())
                return;
            if (player->IsBeingTeleported() || player->GetExactDist(&from) > 50.0f)
                return;
            player->SetFallInformation(0, player->GetPositionZ());
            player->CastSpell(player, SPELL_INVOLUNTARY_EXIT_EFFECT, true);
        });
    }
}

struct npc_li_mechashark : public VehicleAI
{
    explicit npc_li_mechashark(Creature* creature) : VehicleAI(creature) { }

    void PassengerBoarded(Unit* passenger, int8 /*seatId*/, bool apply) override
    {
        if (!passenger)
            return;

        if (apply)
        {
            if (passenger->IsPlayer())
                _driverGuid = passenger->GetGUID();
            _warned = false;
            _outsideMs = 0;
            _checkTimer = 1000;
        }
        else
        {
            passenger->RemoveAurasDueToSpell(LiMechashark::SPELL_LEAVING_DIRE_STRAIT_WARNING);
            me->RemoveAurasDueToSpell(LiMechashark::SPELL_LEAVING_DIRE_STRAIT_WARNING);
            _warned = false;
            _outsideMs = 0;
            // a voluntary exit (the shark alive) forgets the driver, so a later death of the empty shark throws nobody;
            // the death unseat comes from RemoveAllAurasOnDeath after Unit::setDeathState has set JUST_DIED, and keeps him
            if (me->IsAlive() && passenger->GetGUID() == _driverGuid)
            {
                _driverGuid.Clear();

                // Leaving by the exit button (or any other way out that is not the fall-apart or the death, which jump
                // on their own): the core's exit puts him where the shark is, out in the strait, and the shark, his
                // control-vehicle summon (SummonProperties 827), is gone 200 ms later. He jumps back onto the beach by
                // the controllers like after the other two. Inferred from the 7.3.5 spells: the shark has a force-cast
                // for the jump on its master (71690 -> 71685) and a 0.1 s "Don't Jump" mark for him (71735), which only
                // a jump on every exit needs; comment 2012-01-01 "exit the shark, I pop out ... Do I teleport?".
                if (!_ejecting)
                    if (Player* player = passenger->ToPlayer())
                        LiMechashark::JumpToDireStraitBeach(player);
            }
        }
    }

    void UpdateAI(uint32 diff) override
    {
        VehicleAI::UpdateAI(diff);

        if (_ejecting)
            return;

        if (_checkTimer > diff)
        {
            _checkTimer -= diff;
            return;
        }
        _checkTimer = 1000;

        Player* driver = GetDriver();
        if (!driver)
            return;

        if (me->GetAreaId() == LiMechashark::AREA_DIRE_STRAIT)
        {
            if (_warned)
            {
                me->RemoveAurasDueToSpell(LiMechashark::SPELL_LEAVING_DIRE_STRAIT_WARNING);
                driver->RemoveAurasDueToSpell(LiMechashark::SPELL_LEAVING_DIRE_STRAIT_WARNING);
                _warned = false;
            }
            _outsideMs = 0;
            return;
        }

        if (!_warned)
        {
            Talk(LiMechashark::WHISPER_RETURN, driver->GetGUID());
            me->CastSpell(me, LiMechashark::SPELL_LEAVING_DIRE_STRAIT_WARNING, true);
            _warned = true;
            _outsideMs = 0;
            return;
        }

        _outsideMs += 1000;
        if (_outsideMs < 15000)
            return;

        // "falls apart": the driver out, onto the beach, the shark gone
        _ejecting = true;
        driver->RemoveAurasDueToSpell(LiMechashark::SPELL_LEAVING_DIRE_STRAIT_WARNING);
        driver->ExitVehicle();
        LiMechashark::JumpToDireStraitBeach(driver);
        me->DespawnOrUnsummon(1000);
    }

    void DamageTaken(Unit* attacker, uint32& damage, DamageEffectType dmgType) override
    {
        VehicleAI::DamageTaken(attacker, damage, dmgType);

        if (damage >= me->GetHealth())
            return;

        bool const below = me->GetHealth() - damage < me->CountPctFromMaxHealth(50);
        if (below && !_repairHinted)
        {
            _repairHinted = true;
            if (Player* driver = GetDriver())
                Talk(LiMechashark::WHISPER_REPAIR, driver->GetGUID());
        }
        else if (!below && me->GetHealthPct() > 75.0f)
            _repairHinted = false;
    }

    void JustDied(Unit* killer) override
    {
        VehicleAI::JustDied(killer);

        // the vehicle's death puts the passenger out first; he lands on the beach like after a fall-apart
        if (_ejecting)
            return;
        _ejecting = true;
        if (Player* player = ObjectAccessor::GetPlayer(*me, _driverGuid))
            if (player->IsInWorld() && player->GetDistance(me) < 100.0f)
                LiMechashark::JumpToDireStraitBeach(player);
    }

private:
    Player* GetDriver() const
    {
        Unit* charmer = me->GetCharmer();
        Player* driver = charmer ? charmer->ToPlayer() : nullptr;
        if (driver && driver->GetVehicleBase() == me)
            return driver;
        return nullptr;
    }

    ObjectGuid _driverGuid;
    uint32 _checkTimer = 1000;
    uint32 _outsideMs = 0;
    bool _warned = false;
    bool _ejecting = false;
    bool _repairHinted = false;
};

// ---------------------------------------------------------------------------------------------------------------
// C-L3a (goblin start port, 2026-12; dossier L3 E1): 24868 Surrender or Else!   Ace 38455 = npc_li_surrender_ace,
// Megs Mechawrench 38432 = npc_li_megs (SmartAI underneath), player_li_surrender_or_else.
// What the player sees (wiki Surrender or Else!, comments): on accepting at Megs, Ace with a goblin banner (72077) and
// twelve naga hatchlings (72073 bp 12) says "I got these little hellions on a short leash, <name>..." and "You ready to make
// their leader surrender...? Okay, here we go." and leads him down the hill and through the ruins to the south island,
// yelling one of his two march lines every 9-12 s and waiting whenever the player falls more than 30 yd behind. The naga are
// "merely unfriendly" (wiki) from then on: on the way down within 40 yd of Ace (off beyond 60 yd), and from the scene
// until hand-in, through the fight and the walk back (comments 2010-12-22, 2011-01-03 "as long as you don't turn in the
// quest"); hostile again after a death, abandon, leaving the zone or logout (comment 2010-12-22 reply). At the island Ace yells "Alright, naga leader, come on out...!"; the Faceless of the Deep rises from below the
// void zone, yells "WHO DARES?!", "Little goblins? ...", "I care nothing for your threats..."; Ace says "Um, dude, this does
// not look good. I'm out of here!" and runs off with the hatchlings; the Faceless yells "Now, young <name>, you will die!",
// comes down and attacks.
// Sourced: the sequence and every line (Legion's sniffed creature_text of 38455 groups 0-5 and 38448 groups 0-3, broadcast
// 38356-38381 / 38338-38359), the spells, Ace's route (Legion's path 38441 from Megs's hill to the island; ours: its middle, see AceRoute), the
// Faceless below the void zone (TDB 12.1.0). Ours (as MoP's loi_npc_crack): run speed, the 30 yd wait, the 10 yd / 15 yd
// trigger, the timings, the calm mechanism (72002 has no effect in 7.3.5: a forced reaction to faction 960), the 150 yd /
// 90 s give-up, the 60 s stuck teleport, the 15 min limit, the re-summons (Megs's hello, login near the route).
// Actors: Ace and his hatchlings are personal (the player alone sees them; his lines go to him only); the Faceless is the
// player's plain summon, visible to all, so a group member can help (one Faceless per group: a group member's Ace reuses it).
// ---------------------------------------------------------------------------------------------------------------
#include "ReputationMgr.h"
#include "SmartAI.h"

namespace LiSoe
{
    enum
    {
        NPC_MEGS                    = 38432,
        NPC_ACE_ESCORT              = 38455,    // 72058 "Surrender Or Else!: Summon Ace" (not cast: DEST_NEARBY_ENTRY, no target row)
        NPC_HATCHLING_ESCORT        = 38457,    // 72073 "Surrender Or Else!: Summon Naga Hatchlings", bp 12
        NPC_FACELESS                = 38448,
        SPELL_GOBLIN_BANNER_AURA    = 72077,
        FACTION_VASHJELAN_NAGA      = 960,      // Faction of FactionTemplate 1771 (Vashj'elan Warrior 38359 / Siren 38360), 7.3.5 DB2
        FACTION_TEMPLATE_NAGA       = 1771,
        ZONE_LOST_ISLES             = 4720,
        HATCHLING_COUNT             = 12,

        // Ace 38455 creature_text (Legion)
        ACE_SAY_LEASH               = 0,
        ACE_SAY_READY               = 1,
        ACE_YELL_MARCH_A            = 2,
        ACE_YELL_MARCH_B            = 3,
        ACE_YELL_COME_OUT           = 4,
        ACE_SAY_OUT_OF_HERE         = 5,

        ACTION_DISMISS              = 1,
        POINT_RUN_OFF               = 100,
    };

    // Legion's path 38441 (`waypoints`, 20 points): the walk of the old SmartAI Ace, Megs's hill -> the south island.
    // Ours: its six points through the shallows between 468 and 277 (426.126 2008.61, 388.856 1995.63, 370.298 1983.66,
    // 340.747 1969.85, 317.057 1955.07, 296.758 1955.52) passed 5.4 yd and 9.5 yd from two Strange Tentacles 33420 (spawns
    // 241053 at 417.5 1999.8 and 241058 at 320.6 1968.4; faction 14, Shadow Bolt, sniffed spawns the naga truce does not
    // cover), which attacked every player Ace led past them. The seven points marked below go south of both: 31 yd and
    // 32 yd clear (aggro radius about 14 yd), over the same flat shallows (navmesh checked every yard, no gap).
    Position const AceRoute[] =
    {
        { 670.76f,  2016.55f, 45.2499f   },
        { 656.954f, 2006.26f, 35.9849f   },
        { 637.834f, 1996.38f, 24.4633f   },
        { 606.539f, 1985.16f, 13.962f    },
        { 581.767f, 1986.69f, 10.3273f   },
        { 547.512f, 1998.12f,  5.69211f  },
        { 505.936f, 2010.57f,  2.39915f  },
        { 468.498f, 2011.23f, -0.252713f },
        { 446.0f,   1980.0f,  -0.4f      },    // ours, clear of the Strange Tentacles (7 points)
        { 420.0f,   1966.0f,  -0.4f      },
        { 394.0f,   1973.0f,  -0.4f      },
        { 364.0f,   1969.0f,  -0.4f      },
        { 347.0f,   1945.0f,  -0.4f      },
        { 328.0f,   1934.0f,  -0.4f      },
        { 302.0f,   1939.0f,  -0.4f      },
        { 276.705f, 1948.27f,  1.11036f  },
        { 241.438f, 1945.89f, -0.601602f },
        { 215.118f, 1946.0f,   0.247102f },
        { 192.619f, 1943.71f,  2.13696f  },
        { 174.446f, 1940.79f,  4.28503f  },
        { 150.659f, 1939.27f,  5.89154f  },
    };
    uint32 const AceRouteSize = sizeof(AceRoute) / sizeof(AceRoute[0]);

    Position const MegsHill         = { 679.226f, 2026.58f, 50.2261f };    // Megs 240915
    Position const FacelessVoidZone = { 131.564f, 1938.32f, 8.62286f };    // 38450 spawn 241145
    float const FacelessRiseStartZ  = -2.43f;                              // TDB 12.1.0: the retail Faceless below the void zone

    // "the naga are merely unfriendly instead of actively hostile" (wiki)
    static void SetNagaCalm(Player* player, bool apply)
    {
        if (!player || !player->GetSession())
            return;

        bool const has = player->GetReputationMgr().GetForcedRankIfAny(uint32(FACTION_VASHJELAN_NAGA)) != nullptr;
        if (has == apply)
            return;

        player->GetReputationMgr().ApplyForceReaction(FACTION_VASHJELAN_NAGA, REP_UNFRIENDLY, apply);
        player->GetReputationMgr().SendForceReactions();
    }

    // living summons of an entry summoned by this player (Ace is personal: only his summoner's)
    static std::list<Creature*> FindSummonsOf(Player* player, uint32 entry, float range)
    {
        std::list<Creature*> found;
        player->GetCreatureListWithEntryInGrid(found, entry, range);
        found.remove_if([player](Creature* creature)
        {
            if (!creature->IsAlive() || creature->IsDespawn() || !creature->isSummon())
                return true;
            return creature->ToTempSummon()->GetSummonerGUID() != player->GetGUID();
        });
        return found;
    }

    static bool IsNearRoute(Player* player)
    {
        if (player->GetZoneId() != ZONE_LOST_ISLES)
            return false;
        if (player->GetExactDist2d(&MegsHill) < 120.0f)
            return true;
        for (Position const& pos : AceRoute)
            if (player->GetExactDist2d(&pos) < 120.0f)
                return true;
        return false;
    }

    // Ace and his hatchlings for this player. Any older Ace of his goes first.
    static void SummonEscort(Player* player)
    {
        for (Creature* old : FindSummonsOf(player, NPC_ACE_ESCORT, 600.0f))
            if (old->IsAIEnabled)
                old->AI()->DoAction(ACTION_DISMISS);

        Position pos = player->GetNearPosition(2.0f, 0.0f);
        pos.SetOrientation(player->GetOrientation() + float(M_PI));
        player->SummonCreature(NPC_ACE_ESCORT, pos, TEMPSUMMON_MANUAL_DESPAWN, 0, 0, player->GetGUID());
    }

    // a new Ace only while the quest is open, none of his is about and no Faceless of his is up
    static void ResummonEscortIfNeeded(Player* player)
    {
        if (!player->IsInWorld() || !player->IsAlive() || player->GetQuestStatus(QUEST_SURRENDER_OR_ELSE) != QUEST_STATUS_INCOMPLETE)
            return;
        if (!IsNearRoute(player))
            return;
        if (!FindSummonsOf(player, NPC_ACE_ESCORT, 600.0f).empty() || !FindSummonsOf(player, NPC_FACELESS, 200.0f).empty())
            return;
        SummonEscort(player);
    }
}

struct npc_li_surrender_ace : public ScriptedAI
{
    enum Stage
    {
        STAGE_INTRO,
        STAGE_LEAD,
        STAGE_AT_SPOT,
        STAGE_SCENE,
        STAGE_LEAVE
    };

    explicit npc_li_surrender_ace(Creature* creature) : ScriptedAI(creature) { }

    void IsSummonedBy(Unit* summoner) override
    {
        Player* player = summoner ? summoner->ToPlayer() : nullptr;
        if (!player)
        {
            me->DespawnOrUnsummon();
            return;
        }

        _playerGuid = player->GetGUID();
        me->setActive(true);
        me->SetReactState(REACT_PASSIVE);
        me->SetWalk(false);
        me->CastSpell(me, LiSoe::SPELL_GOBLIN_BANNER_AURA, true);

        // lead from the route point nearest to where he appears (Megs's hill on accept; on the way after a login)
        float best = 0.0f;
        for (uint32 i = 0; i < LiSoe::AceRouteSize; ++i)
        {
            float const dist = me->GetExactDist2d(&LiSoe::AceRoute[i]);
            if (i == 0 || dist < best)
            {
                best = dist;
                _point = i;
            }
        }

        for (uint32 i = 0; i < LiSoe::HATCHLING_COUNT; ++i)
        {
            float const angle = float(M_PI) * 2.0f * float(i) / float(LiSoe::HATCHLING_COUNT);
            Position pos = me->GetNearPosition(2.0f, angle);
            if (TempSummon* hatchling = me->SummonCreature(LiSoe::NPC_HATCHLING_ESCORT, pos, TEMPSUMMON_TIMED_DESPAWN, 900000, 0, player->GetGUID()))
            {
                hatchling->setActive(true);
                hatchling->SetReactState(REACT_PASSIVE);
                hatchling->GetMotionMaster()->MoveFollow(me, 1.5f + float(i % 3), angle);
                _hatchlings.push_back(hatchling->GetGUID());
            }
        }

        LiSoe::SetNagaCalm(player, true);
        TalkToPlayer(me, LiSoe::ACE_SAY_LEASH, player);
        _stage = STAGE_INTRO;
        _timer = 5000;
    }

    void DoAction(int32 const action) override
    {
        if (action == LiSoe::ACTION_DISMISS)
            Dismiss();
    }

    void MovementInform(uint32 type, uint32 id) override
    {
        if (type == POINT_MOTION_TYPE && id == _point)
            _arrived = true;
    }

    void AttackStart(Unit* /*who*/) override { }
    void MoveInLineOfSight(Unit* /*who*/) override { }
    void EnterEvadeMode() override { }

    void UpdateAI(uint32 diff) override
    {
        if (_playerGuid.IsEmpty())
            return;

        Player* player = ObjectAccessor::GetPlayer(*me, _playerGuid);
        if (!player || !player->IsInWorld())
        {
            Dismiss();
            return;
        }

        _lifeMs += diff;

        if (_stage < STAGE_SCENE)
        {
            // abandoned, or the Faceless already dealt with (a group member's kill); or 15 min without reaching the island
            if (player->GetQuestStatus(QUEST_SURRENDER_OR_ELSE) != QUEST_STATUS_INCOMPLETE || _lifeMs >= 900000)
            {
                Dismiss();
                return;
            }

            // gave up: the player went away (a death far off, a hearth); Megs brings him back
            if (!me->IsWithinDistInMap(player, 150.0f))
            {
                _farTimer += diff;
                if (_farTimer >= 90000)
                {
                    Dismiss();
                    return;
                }
            }
            else
                _farTimer = 0;

            // before the scene the naga stay calm while the player is with Ace; any death ends it, as does going away
            // from him. From the scene on it lasts until hand-in (death, abandon, zone change and logout still end it)
            if (!player->IsAlive())
                LiSoe::SetNagaCalm(player, false);
            else if (me->IsWithinDistInMap(player, 40.0f))
                LiSoe::SetNagaCalm(player, true);
            else if (!me->IsWithinDistInMap(player, 60.0f))
                LiSoe::SetNagaCalm(player, false);
        }
        else if (_stage == STAGE_SCENE && player->GetQuestStatus(QUEST_SURRENDER_OR_ELSE) == QUEST_STATUS_NONE)
        {
            Dismiss();      // abandoned during the scene: the Faceless he called goes with him
            return;
        }

        if (_stage == STAGE_LEAD)
        {
            if (_yellTimer > diff)
                _yellTimer -= diff;
            else
            {
                TalkToPlayer(me, urand(0, 1) ? LiSoe::ACE_YELL_MARCH_A : LiSoe::ACE_YELL_MARCH_B, player);
                _yellTimer = urand(9000, 12000);
            }
        }

        if (_stage == STAGE_LEAD || _stage == STAGE_AT_SPOT)
        {
            if (_tick > diff)
            {
                _tick -= diff;
                return;
            }
            _tick = 1000;
            Lead(player);
            return;
        }

        if (_timer > diff)
        {
            _timer -= diff;
            return;
        }

        switch (_stage)
        {
            case STAGE_INTRO:
                TalkToPlayer(me, LiSoe::ACE_SAY_READY, player);
                _stage = STAGE_LEAD;
                MoveToPoint();
                break;
            case STAGE_SCENE:
                SceneStep(player);
                break;
            case STAGE_LEAVE:
                Dismiss();
                break;
            default:
                break;
        }
    }

private:
    void MoveToPoint()
    {
        _arrived = false;
        _legTimer = 0;
        me->GetMotionMaster()->Clear();
        me->GetMotionMaster()->MovePoint(_point, LiSoe::AceRoute[_point]);
    }

    void Lead(Player* player)
    {
        if (_stage == STAGE_AT_SPOT)
        {
            // the player steps up to him: the leader is called out
            if (player->IsAlive() && (me->IsWithinDistInMap(player, 10.0f) || player->GetExactDist2d(&LiSoe::FacelessVoidZone) < 15.0f))
            {
                _stage = STAGE_SCENE;
                _step = 0;
                _timer = 0;
            }
            return;
        }

        if (!_arrived)
        {
            _legTimer += 1000;
            if (_legTimer >= 60000)   // stuck on a leg (path finding): put him on the point
            {
                Position const& pos = LiSoe::AceRoute[_point];
                me->StopMoving();
                me->NearTeleportTo(pos.GetPositionX(), pos.GetPositionY(), pos.GetPositionZ(), me->GetOrientation());
                _arrived = true;
            }
            return;
        }

        if (_point + 1 >= LiSoe::AceRouteSize)
        {
            me->SetFacingTo(me->GetAngle(LiSoe::FacelessVoidZone.GetPositionX(), LiSoe::FacelessVoidZone.GetPositionY()));
            _stage = STAGE_AT_SPOT;
            return;
        }

        // wait for the player (dead, or more than 30 yd behind; one who ran ahead - nearer the island than Ace - is not waited for)
        Position const& goal = LiSoe::AceRoute[LiSoe::AceRouteSize - 1];
        if (!player->IsAlive() || (!me->IsWithinDistInMap(player, 30.0f) && player->GetExactDist2d(&goal) > me->GetExactDist2d(&goal)))
        {
            if (!_waiting)
                me->SetFacingToObject(player);  // he stands on the point: no move to cut short
            _waiting = true;
            return;
        }

        _waiting = false;
        ++_point;
        MoveToPoint();
    }

    void FacelessAction(int32 action)
    {
        if (!_driveFaceless)
            return;
        if (Creature* faceless = ObjectAccessor::GetCreature(*me, _facelessGuid))
            if (faceless->IsAlive() && faceless->IsAIEnabled)
                faceless->AI()->DoAction(action);
    }

    void SceneStep(Player* player)
    {
        switch (_step++)
        {
            case 0:
            {
                TalkToPlayer(me, LiSoe::ACE_YELL_COME_OUT, player);
                _driveFaceless = false;
                if (Creature* other = FindSceneFaceless(player))
                    _facelessGuid = other->GetGUID();   // his own already up, or a group member's: not driven here
                else if (TempSummon* faceless = player->SummonCreature(LiSoe::NPC_FACELESS, LiSoe::FacelessVoidZone.GetPositionX(),
                    LiSoe::FacelessVoidZone.GetPositionY(), LiSoe::FacelessRiseStartZ, LiSoe::FacelessVoidZone.GetAngle(player),
                    TEMPSUMMON_TIMED_OR_DEAD_DESPAWN, 600000))
                {
                    // npc_faceless_of_the_deep rises from its summon by the player
                    _facelessGuid = faceless->GetGUID();
                    _driveFaceless = true;
                }
                _timer = 4500;
                break;
            }
            case 1:
                FacelessAction(LiSoeFaceless::ACTION_TALK_FIRST + 0);   // WHO DARES?!
                _timer = 4000;
                break;
            case 2:
                FacelessAction(LiSoeFaceless::ACTION_TALK_FIRST + 1);   // Little goblins? ...
                _timer = 5000;
                break;
            case 3:
                FacelessAction(LiSoeFaceless::ACTION_TALK_FIRST + 2);   // I care nothing for your threats ...
                _timer = 5000;
                break;
            case 4:
                TalkToPlayer(me, LiSoe::ACE_SAY_OUT_OF_HERE, player);
                // runs off the way he came, the hatchlings with him
                me->GetMotionMaster()->Clear();
                me->GetMotionMaster()->MovePoint(LiSoe::POINT_RUN_OFF, LiSoe::AceRoute[LiSoe::AceRouteSize - 4]);
                _timer = 3000;
                break;
            case 5:
                FacelessAction(LiSoeFaceless::ACTION_TALK_FIRST + 3);   // Now, young <name>, you will die!
                _timer = 2500;
                break;
            case 6:
            default:
                if (_driveFaceless)
                    FacelessAction(LiSoeFaceless::ACTION_LAND);
                else if (Creature* faceless = ObjectAccessor::GetCreature(*me, _facelessGuid))
                {
                    // a group member's (his Ace lands it) or his own from before: join in once it is hostile
                    if (faceless->IsAlive() && faceless->IsAIEnabled && faceless->getFaction() == LiSoeFaceless::FACTION_MONSTER &&
                        !faceless->isInCombat() && player->IsAlive() && faceless->IsWithinDistInMap(player, 60.0f))
                        faceless->AI()->AttackStart(player);
                }
                _stage = STAGE_LEAVE;
                _timer = 8000;
                break;
        }
    }

    void Dismiss()
    {
        // a Faceless this Ace called that has not yet turned on the player (logout, abandon during the scene) would hover
        // friendly and unattackable and block the next Ace
        if (_driveFaceless && _stage == STAGE_SCENE)
            if (Creature* faceless = ObjectAccessor::GetCreature(*me, _facelessGuid))
                if (faceless->IsAlive() && faceless->getFaction() == LiSoeFaceless::FACTION_FRIENDLY)
                    faceless->DespawnOrUnsummon();

        // he gave up or was replaced before the island: the naga are hostile again
        if (_stage < STAGE_SCENE)
            if (Player* player = ObjectAccessor::GetPlayer(*me, _playerGuid))
                LiSoe::SetNagaCalm(player, false);

        for (ObjectGuid const& guid : _hatchlings)
            if (Creature* hatchling = ObjectAccessor::GetCreature(*me, guid))
                hatchling->DespawnOrUnsummon();
        _hatchlings.clear();
        _playerGuid.Clear();
        me->DespawnOrUnsummon();
    }

    // a Faceless already up at the void zone for this player or a member of his group: one actor per group
    Creature* FindSceneFaceless(Player* player)
    {
        std::list<Creature*> found;
        me->GetCreatureListWithEntryInGrid(found, LiSoe::NPC_FACELESS, 60.0f);
        for (Creature* faceless : found)
        {
            if (!faceless->IsAlive() || faceless->IsDespawn() || !faceless->isSummon())
                continue;
            Unit* summoner = faceless->ToTempSummon()->GetSummoner();
            Player* owner = summoner ? summoner->ToPlayer() : nullptr;
            if (owner && (owner == player || player->IsInSameGroupWith(owner)))
                return faceless;
        }
        return nullptr;
    }

    Stage _stage = STAGE_INTRO;
    uint32 _timer = 5000;
    uint32 _tick = 1000;
    uint32 _yellTimer = 9000;
    uint32 _legTimer = 0;
    uint32 _farTimer = 0;
    uint32 _lifeMs = 0;
    uint32 _point = 0;
    uint32 _step = 0;
    bool _arrived = false;
    bool _waiting = false;
    bool _driveFaceless = false;
    ObjectGuid _playerGuid;
    ObjectGuid _facelessGuid;
    std::vector<ObjectGuid> _hatchlings;
};

// Megs keeps her SmartAI rows (24858 / 24864 / 24897 lines); talking to her while 24868 is open and none of the player's
// Ace or Faceless is about brings Ace again (ours: after a death far away, or when Ace gave up waiting).
struct npc_li_megs : public SmartAI
{
    explicit npc_li_megs(Creature* creature) : SmartAI(creature) { }

    void sGossipHello(Player* player) override
    {
        SmartAI::sGossipHello(player);
        if (player)
            LiSoe::ResummonEscortIfNeeded(player);
    }
};

// 24868 accept (at Megs, or shared near the route): Ace comes for the player a second later (the player's own update, on
// his map). The naga turn hostile again on hand-in, abandon, death or leaving the zone; a logout drops the forced reaction
// by itself (not saved). A login near the route while 24868 is open brings Ace back.
class player_li_surrender_or_else : public PlayerScript
{
public:
    player_li_surrender_or_else() : PlayerScript("player_li_surrender_or_else") { }

    void OnQuestAccept(Player* player, Quest const* quest) override
    {
        if (!quest || quest->GetQuestId() != QUEST_SURRENDER_OR_ELSE || !LiSoe::IsNearRoute(player))
            return;

        player->AddDelayedEvent(1000, [player]() -> void
        {
            if (player->IsInWorld() && player->GetQuestStatus(QUEST_SURRENDER_OR_ELSE) == QUEST_STATUS_INCOMPLETE)
                LiSoe::SummonEscort(player);
        });
    }

    void OnLogin(Player* player) override
    {
        if (player->GetQuestStatus(QUEST_SURRENDER_OR_ELSE) != QUEST_STATUS_INCOMPLETE)
            return;

        player->AddDelayedEvent(3000, [player]() -> void
        {
            LiSoe::ResummonEscortIfNeeded(player);
        });
    }

    void OnQuestAbandon(Player* player, Quest const* quest) override
    {
        if (quest && quest->GetQuestId() == QUEST_SURRENDER_OR_ELSE)
            LiSoe::SetNagaCalm(player, false);    // Ace sees the quest gone and leaves by himself
    }

    void OnQuestReward(Player* player, Quest const* quest) override
    {
        if (quest && quest->GetQuestId() == QUEST_SURRENDER_OR_ELSE)
            LiSoe::SetNagaCalm(player, false);
    }

    void OnUpdateZone(Player* player, uint32 newZone, uint32 /*newArea*/) override
    {
        if (newZone != LiSoe::ZONE_LOST_ISLES)
            LiSoe::SetNagaCalm(player, false);
    }

    void OnPlayerKilledByCreature(Creature* /*killer*/, Player* killed) override
    {
        LiSoe::SetNagaCalm(killed, false);
    }
};

// ---------------------------------------------------------------------------------------------------------------
// C-L3b: 24864 Irresistible Pool Pony - the lured hatchlings leave with their player (L3 E4)
// What the player sees: the Naga Hatchlings he lured (44588-44591, summoned by 71918/71919/83115/83116 with
// SummonProperties 3023: Control ALLY, Title 0 -> a plain TempSummon owned by the player, TEMPSUMMON_TIMED_DESPAWN with the
// spells' duration -1 = 4294967295 ms, ~49.7 days) trail after him only while the quest runs: they go when he hands 24864 in
// to Megs, abandons it, or logs out.
// Legion before: nothing unsummoned them (no usable duration, not in the owner's controlled list, Megs' SmartAI has no 24864
// reward row): they followed after the hand-in and the abandon, and a logout left them standing in the world.
// A PlayerScript (not Megs' AI: npc_li_megs belongs to section C-L3a). Ours: the hooks and the 150 yd search.
// ---------------------------------------------------------------------------------------------------------------
namespace LostIslesPoolPony
{
    uint32 const QUEST_POOL_PONY = 24864;
    uint32 const LuredHatchlings[] = { 44588, 44589, 44590, 44591 };

    static void DismissLuredHatchlings(Player* player, uint32 delayMs)
    {
        if (!player || !player->IsInWorld())
            return;

        std::list<Creature*> hatchlings;
        for (uint32 entry : LuredHatchlings)
            player->GetCreatureListWithEntryInGridAppend(hatchlings, entry, 150.0f);

        for (Creature* hatchling : hatchlings)
        {
            TempSummon* summon = hatchling->ToTempSummon();
            if (!summon || summon->GetSummonerGUID() != player->GetGUID())
                continue;

            summon->DespawnOrUnsummon(delayMs);
        }
    }
}

class player_li_pool_pony_hatchlings : public PlayerScript
{
public:
    player_li_pool_pony_hatchlings() : PlayerScript("player_li_pool_pony_hatchlings") { }

    void OnQuestReward(Player* player, Quest const* quest) override
    {
        if (quest->GetQuestId() == LostIslesPoolPony::QUEST_POOL_PONY)
            LostIslesPoolPony::DismissLuredHatchlings(player, 1000);    // a moment after Megs takes them
    }

    void OnQuestAbandon(Player* player, Quest const* quest) override
    {
        if (quest->GetQuestId() == LostIslesPoolPony::QUEST_POOL_PONY)
            LostIslesPoolPony::DismissLuredHatchlings(player, 0);
    }

    void OnLogout(Player* player) override
    {
        if (player->GetMapId() == 648)
            LostIslesPoolPony::DismissLuredHatchlings(player, 0);
    }
};

// 25123 Throw It On the Ground!: Blastshadow's Soulstone (73702) used on Blastshadow the Brutemaster's corpse.
// What the player sees: the credit (39194's SmartAI SPELLHIT row: kill credit 39276), then the corpse vanishes a second
// later (MoP; ours: the 1 s). SmartAI's FORCE_DESPAWN runs from SmartAI::UpdateAI, which a corpse never runs
// (Creature::Update calls the AI only while alive), so the despawn is done here. The spell's conditions (13/17) allow
// only his corpse; the 39194 / dead check stays here so nothing else is ever removed.
enum ThrowItOnTheGround
{
    NPC_BLASTSHADOW_THE_BRUTEMASTER              = 39194,
};

class spell_li_blastshadows_soulstone : public SpellScriptLoader
{
public:
    spell_li_blastshadows_soulstone() : SpellScriptLoader("spell_li_blastshadows_soulstone") { }

    class spell_li_blastshadows_soulstone_SpellScript : public SpellScript
    {
        PrepareSpellScript(spell_li_blastshadows_soulstone_SpellScript);

        void HandleDummy(SpellEffIndex /*effIndex*/)
        {
            Creature* target = GetHitCreature();
            if (!target || target->GetEntry() != NPC_BLASTSHADOW_THE_BRUTEMASTER || target->IsAlive())
                return;

            target->DespawnOrUnsummon(1000);
        }

        void Register() override
        {
            OnEffectHitTarget += SpellEffectFn(spell_li_blastshadows_soulstone_SpellScript::HandleDummy, EFFECT_0, SPELL_EFFECT_DUMMY);
        }
    };

    SpellScript* GetSpellScript() const override
    {
        return new spell_li_blastshadows_soulstone_SpellScript();
    }
};

// 25024 Repel the Paratroopers: the battle at the two ramps below the Warchief's Lookout (L5 B5, MoP).
// What the player sees (quest text: planes drop Alliance Paratroopers onto the coast, the battlesworn and scouts hold the
// two ramps; comment 2014 [+4]: the fight is right beside the Lookout): Alliance Paratroopers float down on parachutes
// (73429) onto the beach in front of each ramp and fight the Orc Battlesworn at its foot, who also go for a paratrooper
// that stands within 20 yd. Neither side wins: no NPC takes a paratrooper below 55 % (a player who finishes it gets the
// credit: Creature::IsDamageEnoughForLootingAndReward wants half the damage from players) nor an orc below 85 %.
// Legion has the 26 Battlesworn and 6 Scouts of TDB 12.1's phase 183 at the ramps (mask 16384) with no AI, and no dropper.
// The drop controller is the Battlesworn standing first in each ramp's line (TDB 12.1 394271 / 394307; Legion has no
// per-spawn ScriptName, so the role goes by spawn position). Retail's drop spell 73327 (summon 39042 at the caster: the
// plane) has no caster here.
// Ours (MoP's): the drop points (beach, 20-30 yd in front of each ramp), every 30-40 s, at most 2 per ramp alive, only
// while a player is within 70 yd of the drop point, a 30 yd fall at 3 yd/s, 5 min lifetime that also runs in a fight, the
// 20 yd / 40 yd searches, the 55 % / 85 % floors.
// The fall: a flying spline without the gravity flags (Creature::UpdateMovementFlags turns them off every update for an
// entry without a Flight row, and a Flight row would make the landed paratrooper path like a flyer).
enum RampBattle
{
    NPC_RB_ALLIANCE_PARATROOPER                  = 39042,
    NPC_RB_ORC_BATTLESWORN                       = 39044,
    SPELL_RB_PARACHUTE                           = 73429,
    SPELL_RB_SHOOT                               = 6660,  // the paratroopers' creature_template_spell
    RB_DROPS_ALIVE_MAX                           = 2,
    RB_ORC_FLOOR_PCT                             = 85,
    RB_PARATROOPER_FLOOR_PCT                     = 55,
    RB_FALL_HEIGHT                               = 30,
    RB_FALL_TIMEOUT                              = 20000, // a drop not down by then is set down where it is
    ACTION_RB_LANDED                             = 1,
};

struct RampBattleRamp
{
    Position Controller;  // spawn spot of the Battlesworn that drops this ramp's paratroopers
    Position Drops[2];
};

static RampBattleRamp const RampBattleRamps[2] =
{
    { { 1704.24f, 2859.21f, 12.243f }, { { 1705.0f, 2885.0f, 8.7f }, { 1725.0f, 2888.0f, 8.0f } } },    // north ramp (Kilag's), 242446
    { { 1855.82f, 2757.10f, 13.8325f }, { { 1862.0f, 2780.0f, 10.4f }, { 1850.0f, 2785.0f, 9.8f } } },  // east ramp, 242485
};

// Damage from anything that is not a player (or a player's pet) never takes the creature below pct of its health.
static void RampBattleHealthFloor(Creature* me, Unit* attacker, uint32& damage, uint32 pct)
{
    if (!damage || !attacker || attacker->GetCharmerOrOwnerPlayerOrPlayerItself())
        return;

    uint64 const floor = me->CountPctFromMaxHealth(pct);
    if (me->GetHealth() <= floor)
        damage = 0;
    else if (me->GetHealth() - damage < floor)
        damage = uint32(me->GetHealth() - floor);
}

// Orc Battlesworn 39044: every spawn (the Lookout's too) attacks a landed paratrooper within 20 yd; the first of each ramp
// line also drops them.
class npc_li_ramp_orc : public CreatureScript
{
public:
    npc_li_ramp_orc() : CreatureScript("npc_li_ramp_orc") { }

    struct npc_li_ramp_orcAI : public ScriptedAI
    {
        npc_li_ramp_orcAI(Creature* creature) : ScriptedAI(creature) { }

        struct Drop
        {
            ObjectGuid Guid;
            Position Ground;
            uint32 FallTime;
            bool Landed;
        };

        void Reset() override
        {
            _searchTimer = urand(3000, 6000);
        }

        void DamageTaken(Unit* attacker, uint32& damage, DamageEffectType /*dmgType*/) override
        {
            RampBattleHealthFloor(me, attacker, damage, RB_ORC_FLOOR_PCT);
        }

        void UpdateAI(uint32 diff) override
        {
            if (!_rampChecked)
            {
                // the role goes by the spawn spot (the creature's spawn data), checked once it is in the world
                _rampChecked = true;
                float x, y, z;
                me->GetRespawnPosition(x, y, z);
                for (int8 i = 0; i < 2; ++i)
                    if (RampBattleRamps[i].Controller.GetExactDist(x, y, z) < 2.0f)
                        _ramp = i;
            }

            if (_ramp >= 0)
                UpdateController(diff);

            if (!me->isInCombat() && !me->IsInEvadeMode())
            {
                if (_searchTimer <= diff)
                {
                    _searchTimer = urand(3000, 6000);
                    if (Creature* para = FindLandedParatrooper(20.0f))
                        AttackStart(para);
                }
                else
                    _searchTimer -= diff;
            }

            if (!UpdateVictim())
                return;

            DoMeleeAttackIfReady();
        }

    private:
        bool _rampChecked = false;
        int8 _ramp = -1;
        uint32 _searchTimer = 3000;
        uint32 _dropTimer = urand(5000, 15000);
        uint32 _tick = 500;
        std::vector<Drop> _drops;

        Creature* FindLandedParatrooper(float range) const
        {
            std::list<Creature*> paras;
            me->GetCreatureListWithEntryInGrid(paras, NPC_RB_ALLIANCE_PARATROOPER, range);
            Creature* nearest = nullptr;
            for (Creature* para : paras)
            {
                if (!para->IsAlive() || para->HasAura(SPELL_RB_PARACHUTE) || !me->IsValidAttackTarget(para))
                    continue;
                if (!nearest || me->GetExactDist(para) < me->GetExactDist(nearest))
                    nearest = para;
            }
            return nearest;
        }

        void UpdateController(uint32 diff)
        {
            if (_tick <= diff)
            {
                _tick = 500;
                UpdateDrops();
            }
            else
                _tick -= diff;

            if (_dropTimer <= diff)
            {
                _dropTimer = urand(30000, 40000);
                TryDrop();
            }
            else
                _dropTimer -= diff;
        }

        void TryDrop()
        {
            if (_drops.size() >= RB_DROPS_ALIVE_MAX || !me->IsAlive())
                return;

            Position ground = RampBattleRamps[_ramp].Drops[urand(0, 1)];
            ground.m_positionX += frand(-4.0f, 4.0f);
            ground.m_positionY += frand(-4.0f, 4.0f);
            float const groundZ = me->GetHeight(ground.GetPositionX(), ground.GetPositionY(), ground.GetPositionZ() + 5.0f, true, 20.0f);
            if (groundZ > INVALID_HEIGHT)
                ground.m_positionZ = groundZ;

            // only for players who can see the fall: their cells update, and nothing drops onto an empty beach
            std::list<Player*> players;
            me->GetPlayerListInGrid(players, 100.0f);
            bool watched = false;
            for (Player* player : players)
                if (player->IsAlive() && player->GetExactDist2d(ground.GetPositionX(), ground.GetPositionY()) < 70.0f)
                    watched = true;
            if (!watched)
                return;

            TempSummon* para = me->SummonCreature(NPC_RB_ALLIANCE_PARATROOPER, ground.GetPositionX(), ground.GetPositionY(),
                ground.GetPositionZ() + float(RB_FALL_HEIGHT), frand(0.0f, float(M_PI) * 2.0f), TEMPSUMMON_TIMED_DESPAWN, 300000);
            if (!para)
                return;

            // home is the landing point from the start: a drop that evades while still falling goes down, not back up
            para->SetHomePosition(ground.GetPositionX(), ground.GetPositionY(), ground.GetPositionZ(), para->GetOrientation());
            para->SetReactState(REACT_PASSIVE);
            para->CastSpell(para, SPELL_RB_PARACHUTE, true);
            LaunchFall(para, ground);
            _drops.push_back({ para->GetGUID(), ground, 0, false });
        }

        // a 30 yd fall at 3 yd/s (about 10 s), on a flying spline (see the note above the enum)
        static void LaunchFall(Creature* para, Position const& ground)
        {
            para->GetMotionMaster()->MoveIdle();
            Movement::MoveSplineInit init(*para);
            init.MoveTo(ground.GetPositionX(), ground.GetPositionY(), ground.GetPositionZ(), false, true);
            init.SetFly();
            init.SetVelocity(3.0f);
            init.Launch();
        }

        void UpdateDrops()
        {
            for (auto itr = _drops.begin(); itr != _drops.end();)
            {
                Creature* para = ObjectAccessor::GetCreature(*me, itr->Guid);
                if (!para || !para->IsAlive())
                {
                    itr = _drops.erase(itr);
                    continue;
                }

                if (!itr->Landed)
                {
                    itr->FallTime += 500;
                    bool const down = para->GetExactDist(&itr->Ground) < 2.0f;
                    if (!down && itr->FallTime < RB_FALL_TIMEOUT && para->movespline->Finalized())
                        LaunchFall(para, itr->Ground);   // something stopped the fall (a knock-back): float on down
                    else if (down || itr->FallTime >= RB_FALL_TIMEOUT)
                    {
                        itr->Landed = true;
                        if (!down)
                            para->NearTeleportTo(itr->Ground.GetPositionX(), itr->Ground.GetPositionY(), itr->Ground.GetPositionZ(), para->GetOrientation());
                        para->RemoveAurasDueToSpell(SPELL_RB_PARACHUTE);
                        para->SetHomePosition(itr->Ground.GetPositionX(), itr->Ground.GetPositionY(), itr->Ground.GetPositionZ(), para->GetOrientation());
                        para->SetReactState(REACT_AGGRESSIVE);
                        if (para->IsAIEnabled)
                            para->AI()->DoAction(ACTION_RB_LANDED);
                    }
                }
                ++itr;
            }
        }
    };

    CreatureAI* GetAI(Creature* creature) const override
    {
        return new npc_li_ramp_orcAI(creature);
    }
};

// Alliance Paratrooper 39042, as dropped by npc_li_ramp_orc: passive while it falls; landed, it goes for the nearest
// Battlesworn within 40 yd, shoots (6660) from range and fights in melee; players find it hostile as before.
class npc_li_alliance_paratrooper : public CreatureScript
{
public:
    npc_li_alliance_paratrooper() : CreatureScript("npc_li_alliance_paratrooper") { }

    struct npc_li_alliance_paratrooperAI : public ScriptedAI
    {
        npc_li_alliance_paratrooperAI(Creature* creature) : ScriptedAI(creature) { }

        void Reset() override
        {
            _shootTimer = urand(1000, 3000);
            _searchTimer = 1000;
        }

        void DoAction(int32 action) override
        {
            if (action == ACTION_RB_LANDED)
                _landed = true;
        }

        void MoveInLineOfSight(Unit* who) override
        {
            if (me->HasAura(SPELL_RB_PARACHUTE))
                return;

            ScriptedAI::MoveInLineOfSight(who);
        }

        void DamageTaken(Unit* attacker, uint32& damage, DamageEffectType /*dmgType*/) override
        {
            RampBattleHealthFloor(me, attacker, damage, RB_PARATROOPER_FLOOR_PCT);
        }

        void UpdateAI(uint32 diff) override
        {
            if (_landed && !me->isInCombat() && !me->IsInEvadeMode())
            {
                if (_searchTimer <= diff)
                {
                    _searchTimer = 3000;
                    if (Creature* orc = me->FindNearestCreature(NPC_RB_ORC_BATTLESWORN, 40.0f, true))
                        if (me->IsValidAttackTarget(orc))
                            AttackStart(orc);
                }
                else
                    _searchTimer -= diff;
            }

            if (!UpdateVictim())
                return;

            if (_shootTimer <= diff)
            {
                _shootTimer = urand(4500, 5700);
                if (Unit* victim = me->getVictim())
                    if (!me->IsWithinMeleeRange(victim) && me->IsWithinDistInMap(victim, 30.0f))
                        DoCast(victim, SPELL_RB_SHOOT);
            }
            else
                _shootTimer -= diff;

            DoMeleeAttackIfReady();
        }

    private:
        bool _landed = false;
        uint32 _shootTimer = 2000;
        uint32 _searchTimer = 1000;
    };

    CreatureAI* GetAI(Creature* creature) const override
    {
        return new npc_li_alliance_paratrooperAI(creature);
    }
};

// ---------------------------------------------------------------------------------------------------------------------
// C-L5b: the labor mine followers (25110 / 25122 / 25184).
// What the player sees: once Ace, Izzy or Gobber is freed with the Kaja'Cola (Morale Boost 25122), that goblin follows him
// and the kneeling mine copy is gone for him alone (it stays for everyone else); Assistant Greely (25110's reward) and the
// three come back after he leaves the Gallywix Labor Mine / Sky Falls / the lumber yard and returns, after a death or a
// relog, and they go when 25122 is abandoned (Ace / Izzy / Gobber) or the Wild Mine Cart Ride is done.
// Sourced (7.3.5 DB2): the "<npc> Controller" auras 73633 / 73635 / 73637 (periodic 1 s, AreaGroup 2533 = 4923 / 4924 /
// 4951), the "Resummon <npc>" spells 73608 / 73610 / 73612 (39203 / 39204 / 39205 near the player, which re-apply the
// controller), the "See Quest Invisibility 01-03" detections 73593 / 73595 / 73597 (types 7 / 8 / 9) that the "Freed"
// spells take away. Inferred from those: the matching Quest Invisibility auras 49414 / 65317 / 65758 on the mine copies (as
// MoP; TDB 12.1 sniffed only 73617 on them, as a sniff sees them only with the detection). Ours: the controller's checks (freed
// objective or 25122 handed in, alive, not on a vehicle or a taxi), passive and immune to NPCs (no source says they fight;
// MoP did the same), the area rows (the controllers' and Greely's 73607) that bring them back on entering the mine.
// B33 (play-test 2026-12-06, "my followers got lost during Morale Boost ... had to re-log for Assistant Greely"): a
// follower left behind comes back within a second or two, without a relog. The core's follow (TargetedMovementGenerator
// ::SetTargetLocation) only waits and retries when it finds no path to the player (the shortcut is for real pets, not
// guardians) and never catches up by itself, and "is my follower there" was "a living minion of that entry exists", so a
// follower standing stuck somewhere in the mine blocked its own re-summon for good; Greely's test did not even ask for
// alive. Now every 1 s tick (the controllers, Greely's 73607 -> 73631) takes a follower for lost when it is more than
// 30 yd from the player, or more than 10 yd away and not coming (no path, or no follow movement left), sends it away and
// summons a new one at the player with the same DB2 spells as before (Resummon 73608 / 73610 / 73612, Greely's 73603).
// Sourced: the 1 s controllers and the Resummon spells (5 yd around the caster) are Blizzard's own. Ours: the distances.
// ---------------------------------------------------------------------------------------------------------------------
enum LostIslesMineFollowers
{
    LI_MINE_QUEST_MORALE_BOOST          = 25122,
    LI_MINE_QUEST_WILD_MINE_CART_RIDE   = 25184,
};

struct LostIslesMineFollowerInfo
{
    uint32 Controller;      // "Free Their Minds: Summon <npc> Controller"
    uint32 Resummon;        // "Free Their Minds: Resummon <npc>"
    uint32 Entry;           // summoned by the Freed chain (73601 / 73609 / 73611)
    uint32 ResummonEntry;   // summoned by the Resummon spell
    uint32 FreedCredit;     // 25122 objective (ObjectID) of his freed mind
};

static LostIslesMineFollowerInfo const LostIslesMineFollowerList[] =
{
    { 73633, 73608, 39198, 39203, 38441 },  // Ace
    { 73635, 73610, 39200, 39204, 38647 },  // Izzy
    { 73637, 73612, 39201, 39205, 38746 },  // Gobber
};

static LostIslesMineFollowerInfo const* GetLostIslesMineFollower(uint32 controllerSpellId)
{
    for (LostIslesMineFollowerInfo const& info : LostIslesMineFollowerList)
        if (info.Controller == controllerSpellId)
            return &info;
    return nullptr;
}

enum LostIslesMineFollowerReach
{
    LI_MINE_FOLLOWER_LOST_DIST          = 30,   // yd: further than this he is fetched whatever he is doing
    LI_MINE_FOLLOWER_STUCK_DIST         = 10,   // yd: further than this he must be on his way
};

// B33: true for a follower that will not come back by itself. Never while he or the player rides (the mine cart seats
// them), and the "not coming" test waits while the player swims or is in the air (no path to him then is no fault).
static bool IsLostIslesMineFollowerLost(Player* player, Creature* follower)
{
    if (!player || !follower || !follower->IsInWorld() || follower->GetMap() != player->GetMap())
        return true;

    if (follower->IsOnVehicle() || player->GetVehicle() || player->isInFlight())
        return false;

    float dist = follower->GetExactDist(player);
    if (dist > float(LI_MINE_FOLLOWER_LOST_DIST))
        return true;

    if (dist <= float(LI_MINE_FOLLOWER_STUCK_DIST) || player->IsInWater() || player->IsFalling() || follower->getVictim())
        return false;

    return follower->CanNotReachTarget() || follower->GetMotionMaster()->GetCurrentMovementGeneratorType() != FOLLOW_MOTION_TYPE;
}

// B33: a follower at hand that stands idle (its follow was cleared) follows again, as at its summon (Spell::EffectSummonType)
static void TendLostIslesMineFollower(Player* player, Creature* follower)
{
    if (!player || !follower || follower->IsOnVehicle() || player->GetVehicle() || follower->getVictim())
        return;

    if (follower->GetMotionMaster()->GetCurrentMovementGeneratorType() == IDLE_MOTION_TYPE)
        follower->GetMotionMaster()->MoveFollow(player, follower->GetFollowDistance(), follower->GetFollowAngle());
}

// his living follower that still comes along (a lost one does not count: B33)
static Creature* FindLostIslesMineFollower(Player* owner, LostIslesMineFollowerInfo const* info)
{
    for (uint32 entry : { info->Entry, info->ResummonEntry })
    {
        std::list<Creature*> minions;
        owner->GetAllMinionsByEntry(minions, entry);
        for (Creature* minion : minions)
            if (minion->IsAlive() && !IsLostIslesMineFollowerLost(owner, minion))
                return minion;
    }
    return nullptr;
}

static void DismissLostIslesMineFollower(Unit* owner, LostIslesMineFollowerInfo const* info)
{
    for (uint32 entry : { info->Entry, info->ResummonEntry })
    {
        std::list<Creature*> minions;
        owner->GetAllMinionsByEntry(minions, entry);
        for (Creature* minion : minions)
            minion->DespawnOrUnsummon();
    }
}

static void KeepLostIslesMineFollower(Player* player, LostIslesMineFollowerInfo const* info)
{
    if (!player->IsInWorld() || !player->IsAlive() || player->isInFlight() || player->GetVehicle() || !player->HasAura(info->Controller))
        return;

    Creature* follower = FindLostIslesMineFollower(player, info);
    if (!follower)
    {
        DismissLostIslesMineFollower(player, info); // dead ones, and lost ones (B33)
        player->CastSpell(player, info->Resummon, true);
        follower = FindLostIslesMineFollower(player, info);
    }
    else
        TendLostIslesMineFollower(player, follower);

    // a guardian starts aggressive (Guardian::InitStats): they walk among the mine's brutes
    if (follower && !follower->HasFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_NPC))
    {
        follower->SetReactState(REACT_PASSIVE);
        follower->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_NPC);
    }
}

// 73633 / 73635 / 73637 "Free Their Minds: Summon <npc> Controller" (spell_area on 4923 / 4924 / 4951 with 25122 taken,
// complete or rewarded and 25184 not done; also triggered by the Summon and Resummon spells)
class spell_lost_isles_mine_follower_controller : public SpellScriptLoader
{
public:
    spell_lost_isles_mine_follower_controller() : SpellScriptLoader("spell_lost_isles_mine_follower_controller") { }

    // Refused to a dead player (spell_area would put it on a ghost) and until his goblin is freed (25122 objective) or
    // 25122 is handed in.
    class spell_lost_isles_mine_follower_controller_SpellScript : public SpellScript
    {
        PrepareSpellScript(spell_lost_isles_mine_follower_controller_SpellScript);

        SpellCastResult CheckRequirement()
        {
            Player* player = GetCaster() ? GetCaster()->ToPlayer() : nullptr;
            if (!player || !player->IsAlive())
                return SPELL_FAILED_DONT_REPORT;

            LostIslesMineFollowerInfo const* info = GetLostIslesMineFollower(GetSpellInfo()->Id);
            if (!info)
                return SPELL_FAILED_DONT_REPORT;

            if (player->GetQuestStatus(LI_MINE_QUEST_MORALE_BOOST) != QUEST_STATUS_REWARDED &&
                player->GetQuestObjectiveData(LI_MINE_QUEST_MORALE_BOOST, info->FreedCredit) <= 0)
                return SPELL_FAILED_DONT_REPORT;

            return SPELL_CAST_OK;
        }

        void Register() override
        {
            OnCheckCast += SpellCheckCastFn(spell_lost_isles_mine_follower_controller_SpellScript::CheckRequirement);
        }
    };

    // Every tick (1 s, DB2): the follower is there, or the Resummon spell brings him. Removing the controller (25122
    // abandoned, 25184 done, outside the area group) sends him away.
    class spell_lost_isles_mine_follower_controller_AuraScript : public AuraScript
    {
        PrepareAuraScript(spell_lost_isles_mine_follower_controller_AuraScript);

        void AfterApply(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
        {
            Player* player = GetTarget()->ToPlayer();
            LostIslesMineFollowerInfo const* info = GetLostIslesMineFollower(GetId());
            if (!player || !info)
                return;

            // after the spell that applied it has finished (the Freed chain summons the first copy itself)
            player->AddDelayedEvent(100, [player, info]() -> void
            {
                KeepLostIslesMineFollower(player, info);
            });
        }

        void HandlePeriodic(AuraEffect const* /*aurEff*/)
        {
            if (Player* player = GetTarget()->ToPlayer())
                if (LostIslesMineFollowerInfo const* info = GetLostIslesMineFollower(GetId()))
                    KeepLostIslesMineFollower(player, info);
        }

        void AfterRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
        {
            Unit* target = GetTarget();
            if (!target->IsInWorld())
                return;

            if (LostIslesMineFollowerInfo const* info = GetLostIslesMineFollower(GetId()))
                DismissLostIslesMineFollower(target, info);
        }

        void Register() override
        {
            AfterEffectApply += AuraEffectApplyFn(spell_lost_isles_mine_follower_controller_AuraScript::AfterApply, EFFECT_0, SPELL_AURA_PERIODIC_DUMMY, AURA_EFFECT_HANDLE_REAL);
            OnEffectPeriodic += AuraEffectPeriodicFn(spell_lost_isles_mine_follower_controller_AuraScript::HandlePeriodic, EFFECT_0, SPELL_AURA_PERIODIC_DUMMY);
            AfterEffectRemove += AuraEffectRemoveFn(spell_lost_isles_mine_follower_controller_AuraScript::AfterRemove, EFFECT_0, SPELL_AURA_PERIODIC_DUMMY, AURA_EFFECT_HANDLE_REAL);
        }
    };

    SpellScript* GetSpellScript() const override
    {
        return new spell_lost_isles_mine_follower_controller_SpellScript();
    }

    AuraScript* GetAuraScript() const override
    {
        return new spell_lost_isles_mine_follower_controller_AuraScript();
    }
};

// ---------------------------------------------------------------------------------------------------------------------
// C-L5b: Wild Mine Cart Ride (25184).
// What the player sees: accepting the quest at the Mine Cart at the top of the track (39341) seats him in a mine cart with
// his labor-mine followers (Greely, Ace, Izzy, Gobber) in the back seats; the cart rolls down the 13-point track over the
// trestle to the lumber yard (about 360 yd, 45 s), and at the end of the line a blast throws him out next to Greely
// while the followers stay behind. A lost ride (logout, death, teleport) leaves the quest open: talking to the Mine Cart
// again starts a new one.
// Sourced: the quest text ("jump in"), comment 2014-07-19 [+1] (blown out of the cart against the tarp at the end), DB2
// 73746 "Wild Mine Cart Ride: Summon Mine Cart" (39329, SummonProperties 827 = vehicle, ride 73747 "Riding Mine Cart"),
// Vehicle 688 (seat 7625 for the rider, 7626-7629 behind). Ours (as MoP): the track (MoP's script_waypoint 39329, point 0 =
// TDB 12.1's Mine Cart spot), the follower seating, the re-ride on gossip, the end-of-line jump spot, 41505's blast.
// Area check: every point and every yard between them lies in 4924 / 4951 (ADT area grid), inside AreaGroup 2533 of the
// followers' summons, so nobody is unsummoned on the way.
// The cart that is seen: 39329's only display 36769 is the invisible stalker (CreatureModelData 2790, 5.4.8 and 7.3.5
// alike), so the vehicle itself is never drawn. The cart is 88223 "Wild Mine Cart Ride: Mine Cart Visual": an infinite
// dummy aura on self whose SpellVisual 18677 (kit 17829, model attach 6907, effect name 7994) hangs the mine cart model
// (FileDataID 322357, the model of the quest giver's display 31411) on its holder, 0.75 yd behind and 1.5 yd below
// attachment 34 (chest). Ours: the rider wears it while seated (no sniff says who does; the offsets put the cart floor
// under a rider sitting in seat 7625, 0.5 yd in front of and above the vehicle's origin, with the back seats inside it).
// ---------------------------------------------------------------------------------------------------------------------
enum LostIslesMineCart
{
    LI_CART_NPC_VEHICLE                 = 39329, // Mine Cart (the ride, Vehicle 688)
    LI_CART_NPC_EXPLOSION               = 41505, // Cauldron Trigger
    LI_CART_NPC_RIDDEN_CREDIT           = 39335,
    LI_CART_SPELL_SUMMON                = 73746, // Wild Mine Cart Ride: Summon Mine Cart
    LI_CART_SPELL_RIDING                = 73747, // Riding Mine Cart (the summon's ride; its caster-side dummy shows it went through)
    LI_CART_SPELL_VISUAL                = 88223, // Wild Mine Cart Ride: Mine Cart Visual (the cart model, on the rider)
    LI_CART_SPELL_EXPLOSION             = 93569, // Mechanism Explosion
    LI_CART_SPELL_SMOKE                 = 71094, // It's A Town-In-A-Box: Dalaran ForgeArms SmokeFX
    LI_CART_POINT_END                   = 12,
    LI_CART_CREDIT_DELAY                = 1500,  // the blast is the mine phase's (16384): credit once he has landed
};

// the labor-mine followers (L5 B2): Greely, Ace, Izzy, Gobber, then the Resummon copies of the three
static uint32 const LostIslesMineCartFollowerEntries[] = { 39199, 39198, 39200, 39201, 39203, 39204, 39205 };
static Position const LostIslesMineCartLanding = { 2354.36f, 1943.21f, 24.0f, 0.0f };

// Mine Cart 39341, the quest giver of 25184 at the top of the track (mask 16384)
class npc_lost_isles_mine_cart : public CreatureScript
{
public:
    npc_lost_isles_mine_cart() : CreatureScript("npc_lost_isles_mine_cart") { }

    bool OnQuestAccept(Player* player, Creature* creature, Quest const* quest) override
    {
        if (quest->GetQuestId() == LI_MINE_QUEST_WILD_MINE_CART_RIDE)
            StartRide(player, creature);

        return false;
    }

    // a ride lost on the track (logout, death, a teleport) leaves 25184 open: talking to the cart starts a new one (ours)
    bool OnGossipHello(Player* player, Creature* creature) override
    {
        if (player->GetQuestStatus(LI_MINE_QUEST_WILD_MINE_CART_RIDE) != QUEST_STATUS_INCOMPLETE || !player->IsAlive() || player->GetVehicle())
            return false;

        player->CLOSE_GOSSIP_MENU();
        StartRide(player, creature);
        return true;
    }

private:
    static void StartRide(Player* player, Creature* creature)
    {
        if (!player->IsAlive() || player->GetVehicle())
            return;

        // a cart left from an earlier ride of this player goes first
        std::list<Creature*> carts;
        creature->GetCreatureListWithEntryInGrid(carts, LI_CART_NPC_VEHICLE, 400.0f);
        for (Creature* cart : carts)
            if (TempSummon* summon = cart->ToTempSummon())
                if (summon->GetSummonerGUID() == player->GetGUID())
                    summon->DespawnOrUnsummon();

        // the cart model of a ride that ended without its cart telling (a crash) goes too
        player->RemoveAurasDueToSpell(LI_CART_SPELL_VISUAL);

        // the ride spell is refused to a mounted or shapeshifted player
        player->RemoveAurasByType(SPELL_AURA_MOUNTED);
        player->RemoveAurasByType(SPELL_AURA_MOD_SHAPESHIFT);

        // 73746 summons the cart at the Mine Cart (conditions 13: DEST_NEARBY_ENTRY 39341) and makes him cast the ride 73747
        player->CastSpell(player, LI_CART_SPELL_SUMMON, true);
        if (player->HasAura(LI_CART_SPELL_RIDING))
            return;

        TC_LOG_ERROR("scripts", "npc_lost_isles_mine_cart: spell %u did not seat player %s, summoning the cart by script", uint32(LI_CART_SPELL_SUMMON), player->GetGUID().ToString().c_str());
        if (TempSummon* cart = player->SummonCreature(LI_CART_NPC_VEHICLE, creature->GetPositionX(), creature->GetPositionY(), creature->GetPositionZ(), creature->GetOrientation(), TEMPSUMMON_MANUAL_DESPAWN))
            player->EnterVehicle(cart, 0);
    }
};

// Mine Cart 39329, the ride (Vehicle 688), on script_waypoint 39329 (13 points)
class npc_lost_isles_mine_cart_vehicle : public CreatureScript
{
public:
    npc_lost_isles_mine_cart_vehicle() : CreatureScript("npc_lost_isles_mine_cart_vehicle") { }

    struct npc_lost_isles_mine_cart_vehicleAI : public npc_escortAI
    {
        npc_lost_isles_mine_cart_vehicleAI(Creature* creature) : npc_escortAI(creature), _seatPending(false), _throwOut(false)
        {
            SetGeneratePath(false);     // the rails run over a trestle and through the rock: straight lines between points
            SetDespawnAtEnd(false);     // WaypointReached(12) despawns it
            // DespawnAtFar stays: a rider lost on the track (> 50 yd) takes the cart away within 1 s
        }

        // seat 7625 has CAN_CONTROL: boarding charms the cart to the rider; an empty OnCharmed keeps this AI
        // (CreatureAI::OnCharmed would hand it to PossessedAI)
        void OnCharmed(bool /*apply*/) override { }
        void AttackStart(Unit* /*who*/) override { }
        void MoveInLineOfSight(Unit* /*who*/) override { }
        void EnterEvadeMode() override { }
        void DamageTaken(Unit* /*attacker*/, uint32& damage, DamageEffectType /*dmgType*/) override { damage = 0; }

        void PassengerBoarded(Unit* who, int8 /*seatId*/, bool apply) override
        {
            if (Player* player = who->ToPlayer())
            {
                // the vehicle's display is the invisible stalker: the rider wears the cart model while he sits in it
                if (apply)
                    player->CastSpell(player, LI_CART_SPELL_VISUAL, true);
                else
                    player->RemoveAurasDueToSpell(LI_CART_SPELL_VISUAL);

                if (apply)
                {
                    if (!HasEscortState(STATE_ESCORT_ESCORTING))
                    {
                        _riderGuid = player->GetGUID();
                        _seatPending = true;
                        Start(false, true, player->GetGUID());
                    }
                }
                else if (!_throwOut)
                    me->DespawnOrUnsummon(1000);    // rider lost on the track (death, logout, teleport)
                return;
            }

            // a follower leaving the cart is not needed any more (the lumber yard has its own Greely, Ace, Izzy, Gobber)
            if (!apply && who->GetTypeId() == TYPEID_UNIT && who->ToCreature()->isSummon())
                who->ToCreature()->DespawnOrUnsummon(100);
        }

        // at the end of the line the rider comes out on the landing spot (fall information included, Unit::_ExitVehicle)
        void CalcExitVehiclePos(Position& pos) override
        {
            if (_throwOut)
                pos.Relocate(LostIslesMineCartLanding);
        }

        void WaypointReached(uint32 pointId) override
        {
            if (pointId != LI_CART_POINT_END)
                return;

            // only a summoner still sitting in this cart rode it to the end
            Player* player = nullptr;
            if (TempSummon* summon = me->ToTempSummon())
                if (Unit* summoner = summon->GetSummoner())
                    if (summoner->GetVehicleBase() == me)
                        player = summoner->ToPlayer();

            _throwOut = true;
            if (Vehicle* kit = me->GetVehicleKit())
                kit->RemoveAllPassengers();

            if (Creature* blast = me->SummonCreature(LI_CART_NPC_EXPLOSION, me->GetPosition(), TEMPSUMMON_TIMED_DESPAWN, 10000))
            {
                blast->CastSpell(blast, LI_CART_SPELL_EXPLOSION, true);
                blast->CastSpell(blast, LI_CART_SPELL_SMOKE, true);
            }

            if (player)
            {
                // the followers stay behind: controllers off (dismisses Ace / Izzy / Gobber) and the rest sent away
                for (LostIslesMineFollowerInfo const& info : LostIslesMineFollowerList)
                    player->RemoveAurasDueToSpell(info.Controller);
                for (uint32 entry : LostIslesMineCartFollowerEntries)
                {
                    std::list<Creature*> minions;
                    player->GetAllMinionsByEntry(minions, entry);
                    for (Creature* minion : minions)
                        minion->DespawnOrUnsummon();
                }

                player->GetMotionMaster()->MoveJump(LostIslesMineCartLanding, 20.0f, 20.0f);
                player->AddDelayedEvent(LI_CART_CREDIT_DELAY, [player]() -> void
                {
                    if (player->IsInWorld() && player->GetQuestStatus(LI_MINE_QUEST_WILD_MINE_CART_RIDE) == QUEST_STATUS_INCOMPLETE)
                        player->KilledMonsterCredit(LI_CART_NPC_RIDDEN_CREDIT);
                });
            }

            me->DespawnOrUnsummon(500);
        }

        void UpdateAI(uint32 diff) override
        {
            npc_escortAI::UpdateAI(diff);

            if (!_seatPending)
                return;

            _seatPending = false;
            Player* player = ObjectAccessor::GetPlayer(*me, _riderGuid);
            if (!player || player->GetVehicleBase() != me)
                return;

            // take the cart back from the rider's client (Vehicle.cpp: a CAN_CONTROL seat makes it the mover), as
            // npc_footbomb_uniform does
            player->SetClientControl(me, false);

            // his followers take the back seats 1-4 (VehicleSeat 7626-7629)
            int8 seat = 1;
            for (uint32 entry : LostIslesMineCartFollowerEntries)
            {
                std::list<Creature*> minions;
                player->GetAllMinionsByEntry(minions, entry);
                for (Creature* follower : minions)
                {
                    if (seat > 4)
                        return;
                    if (!follower->IsAlive() || follower->IsOnVehicle())
                        continue;

                    follower->StopMoving();
                    follower->GetMotionMaster()->Clear();
                    follower->EnterVehicle(me, seat++);
                }
            }
        }

    private:
        ObjectGuid _riderGuid;
        bool _seatPending;
        bool _throwOut;
    };

    CreatureAI* GetAI(Creature* creature) const override
    {
        return new npc_lost_isles_mine_cart_vehicleAI(creature);
    }
};

void AddSC_lost_isle()
{
    new npc_gizmo();
    new npc_doc_zapnnozzle();
    new npc_foreman_dampwick();
    new npc_frightened_miner();
    new spell_photo_capturing();
    new spell_ctu_snap_effect();
    new npc_orc_scout();
    new npc_strangle_vine();
    new spell_weed_whacker();
    new spell_weed_whacker_tick();
    new npc_bastia();
    new npc_gyrochoppa();
    new spell_mmut_phase_controller();
    new spell_trall_chain_lightning();
    new npc_cyclone_of_the_elements();
    new npc_sling_rocket();
    new npc_wild_clucker();
    new npc_wild_clucker_egg();
    new npc_hobart_grapplehammer();
    new npc_vashjelan_siren();
    new npc_naga_hatchling();
    new npc_faceless_of_the_deep();
    new npc_omlot_warrior();
    new npc_goblin_captive();
    new npc_super_booster_rocket_boots();
    new npc_sassy_hardwrench();
    new npc_flying_bomber();
    new spell_kcgyi_assistant_greely();
    new spell_cola_zero_one();
    new npc_footbomb_uniform();
    new npc_captured_goblin();
    new spell_loi_nitro_potassium_bananas();      // C-L1 B-MONKEY
    // C-L2a (L2 E1 / E4 / E5)
    RegisterAuraScript(spell_lost_isles_infrared_orc_scout);
    new player_lost_isles_l2a_rides();
    // C-L2b (L2 E3 / E6)
    RegisterSpellScript(spell_lost_isles_rope_ladder_cover);
    RegisterCreatureAI(npc_lost_isles_gallywix_sling_rocket);
    RegisterCreatureAI(npc_li_mechashark);
    RegisterCreatureAI(npc_li_surrender_ace);
    RegisterCreatureAI(npc_li_megs);
    new player_li_surrender_or_else();
    new spell_li_soe_shadow_crash();
    new player_li_pool_pony_hatchlings();
    new spell_lost_isles_super_booster_rocket_boots();
    new spell_li_blastshadows_soulstone();
    new npc_li_ramp_orc();
    new npc_li_alliance_paratrooper();
    new spell_lost_isles_mine_follower_controller();
    new npc_lost_isles_mine_cart();
    new npc_lost_isles_mine_cart_vehicle();
    RegisterSpellScript(spell_lost_isles_big_red_button);
    RegisterCreatureAI(npc_lost_isles_sweet_oil_explosion_controller);
    RegisterSpellScript(spell_lost_isles_sweet_oil_explosion);
    RegisterCreatureAI(npc_lost_isles_ultimate_footbomb_uniform);
    RegisterCreatureAI(npc_lost_isles_gallywix_final);
}