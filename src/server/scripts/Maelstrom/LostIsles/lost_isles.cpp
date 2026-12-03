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

        void SetGUID(ObjectGuid const& guid, int32 id) override
        {
            plrGUID = guid;
            me->SetReactState(REACT_DEFENSIVE);
            Start(false, false, guid);
            DoCast(me, SPELL_SUMMON_ORE_CART);
        }

        void EnterEvadeMode() override
        {
            npc_escortAI::EnterEvadeMode();
            me->SetReactState(REACT_DEFENSIVE);
            if (Creature* cart = Unit::GetCreature(*me, cartGUID))
                me->CastSpell(cart, SPELL_VISUAL_ORE_CART_CHAIN, true);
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
            SetFollowerGUID(summon->GetGUID());
            //summon->GetMotionMaster()->MoveFollow(me, 1.0f, 0);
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

            if (caster->GetTypeId() == TYPEID_PLAYER &&
                caster->ToPlayer()->GetQuestStatus(QUEST_WEED_WHACKER) != QUEST_STATUS_INCOMPLETE)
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
                    // gyrochoppa hovered over the deck until the player was out of the escort's range.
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

        void WaypointReached(uint32 i) override
        {
            switch(i)
            {
                // last point of cycle. set 4 point, skipp start.
                case 25:
                    SetNextWaypoint(4, false, false);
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
                            SetNextWaypoint(26, false, false);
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
#include <vector>

enum LostIslesL2aData
{
    QUEST_L2A_WARCHIEFS_REVENGE     = 14243,
    QUEST_L2A_UP_UP_AND_AWAY        = 14244,

    NPC_L2A_ORC_SCOUT_COMPANION     = 36100,    // summoned by 68336, which 68338's effect 1 force-casts
    NPC_L2A_CYCLONE                 = 36178,    // npc_cyclone_of_the_elements
    NPC_L2A_SLING_ROCKET            = 36505,    // npc_sling_rocket

    SPELL_L2A_SUMMON_CYCLONE        = 68408,    // Warchief's Revenge: Summon Cyclone (vehicle summon, the player rides it by 68436)
};

// Where the L2a set-downs put a player. The deck spot is 3.4 yd from the deck Thrall 36161 (spawn 190107), who starts 14243
// (MoP's CycloneAbandonPos); the Overlook spot is the cyclone's landing, 11 yd from the 14243 ender 36188 (spawn 190064; MoP's
// CycloneOverlookPos, script_waypoint 36178 point 34 is 3 yd from it); the sling spot is 3.3 yd from the Rocket Sling GO 196439
// (spawn 101262; MoP's RocketSlingPos). Facing: the deck spot faces Thrall.
static Position const L2aDeckPos     = { 977.5f, 3822.5f, 11.3f, 0.18f };
static Position const L2aOverlookPos = { 871.797f, 2768.51f, 119.17f, 3.0f };
static Position const L2aSlingPos    = { 876.0f, 2743.0f, 122.6f, 5.0f };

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

class npc_wild_clucker : public CreatureScript
{
public:
    npc_wild_clucker() : CreatureScript("npc_wild_clucker") { }

    CreatureAI* GetAI(Creature* creature) const override
    {
        return new npc_wild_cluckerAI (creature);
    }

    struct npc_wild_cluckerAI : public npc_escortAI
    {
        npc_wild_cluckerAI(Creature* creature) : npc_escortAI(creature) {}

        void Reset() override
        {

        }

        void SpellHit(Unit* caster, SpellInfo const* spell) override
        {
            if (caster->GetTypeId() != TYPEID_PLAYER || spell->Id != SPELL_REMOTE_CONTROL_FIREWORKS)
                return;

            Player *player = caster->ToPlayer();

            if (player->GetQuestStatus(QUEST_CLUSTER_CLUCK) != QUEST_STATUS_INCOMPLETE)
                return;

            Start(false, true);
            me->SendPlaySound(6820, false);
            me->CastSpell(me, SPELL_CC_FIREWORKS_VISUAL, true);
            player->KilledMonsterCredit(NPC_CLUSTER_CLUCK_KILL_CREDIT);
        }

        void WaypointReached(uint32 i) override
        {
            switch(i)
            {
                case 12:
                    me->DespawnOrUnsummon(1000);
                    break;
                default:
                    break;
            }
        }

        void UpdateAI(uint32 diff) override
        {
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
            me->SetLevel(6);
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

            while (uint32 eventId = events.ExecuteEvent())
            {
                switch (eventId)
                {
                    case EVENT_GENERIC_1:
                        me->CastSpell(me, SPELL_FROST_NOWA, true);
                        break;
                    case EVENT_GENERIC_2:
                        if (Unit *target = me->getVictim())
                            me->CastSpell(target, SPELL_FROSTBALL, true);
                        events.ScheduleEvent(EVENT_GENERIC_2, 3000);
                        break;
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

enum Phases
{
    PHASE_INTRO = 1,
    PHASE_COMBAT,
};


class npc_faceless_of_the_deep : public CreatureScript
{
    public:
        npc_faceless_of_the_deep() : CreatureScript("npc_faceless_of_the_deep") { }

    struct npc_faceless_of_the_deepAI : public ScriptedAI
    {
        npc_faceless_of_the_deepAI(Creature* creature) : ScriptedAI(creature){}
        EventMap events;
        ObjectGuid playerGUID;
        void Reset() override
        {
            events.Reset();
            playerGUID.Clear();
            me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC);
        }


        void EnterCombat(Unit* /*victim*/) override
        {
            me->SetCanFly(false);
            me->SetDisableGravity(false);
        }

        void JustDied(Unit* /*killer*/) override
        {
            events.Reset();
        }

        void MoveInLineOfSight(Unit* who) override
        {
            Player *player = who->ToPlayer();
            if (!player || events.IsInPhase(PHASE_INTRO) || events.IsInPhase(PHASE_COMBAT))
                return;

            me->CastSpell(me, SPELL_SOE_ABSORPTION_SHIELD, true);
            
            if (player->GetQuestStatus(QUEST_SURRENDER_OR_ELSE) != QUEST_STATUS_INCOMPLETE)
                return;

            playerGUID = who->GetGUID();
            events.SetPhase(PHASE_INTRO);
            events.ScheduleEvent(EVENT_GENERIC_1, 300, 0, PHASE_INTRO);
            me->SetCanFly(true);
            me->SetDisableGravity(true);
            me->GetMotionMaster()->MovePoint(EVENT_GENERIC_1, 132.3455f,  1938.528f,  17.56664f);
            //events.ScheduleEvent(EVENT_GENERIC_2, 1000, 0, PHASE_INTRO);
        }

        void MovementInform(uint32 type, uint32 pointId) override
        {
            
            if (type != POINT_MOTION_TYPE || pointId != EVENT_GENERIC_1)
                return;
            
            if (Player* target = sObjectAccessor->GetPlayer(*me, playerGUID))
                me->SetFacingToObject(target);
            events.ScheduleEvent(EVENT_GENERIC_2, 1000, 0, PHASE_INTRO);
            me->CastSpell(me, SPELL_SOE_STRANGE_TENTACLE, true);
        }

        void UpdateAI(uint32 diff) override
        {
            if (events.IsInPhase(PHASE_COMBAT) && !UpdateVictim())
                return;

            events.Update(diff);

            while (uint32 eventId = events.ExecuteEvent())
            {
                switch (eventId)
                {
                    case EVENT_GENERIC_1:
                        me->CastSpell(me, SPELL_SOE_BEAM_EFFECT, true);
                        me->CastSpell(me, SPELL_SOE_BEAM_EFFECT, true);
                        me->CastSpell(me, SPELL_SOE_BEAM_EFFECT, true);
                        events.ScheduleEvent(EVENT_GENERIC_1, 300, 0, PHASE_INTRO);
                        break;
                    case EVENT_GENERIC_2:
                        sCreatureTextMgr->SendChat(me, TEXT_GENERIC_0);
                        events.ScheduleEvent(EVENT_GENERIC_3, 3000, 0, PHASE_INTRO);
                        break;
                    case EVENT_GENERIC_3:
                        sCreatureTextMgr->SendChat(me, TEXT_GENERIC_1);
                        events.ScheduleEvent(EVENT_GENERIC_4, 6000, 0, PHASE_INTRO);
                        break;
                    case EVENT_GENERIC_4:
                        sCreatureTextMgr->SendChat(me, TEXT_GENERIC_2);
                        events.ScheduleEvent(EVENT_GENERIC_5, 6000);
                        break;
                    case EVENT_GENERIC_5:
                        sCreatureTextMgr->SendChat(me, TEXT_GENERIC_3, playerGUID);
                        events.SetPhase(PHASE_COMBAT);
                        if (Player* target = sObjectAccessor->GetPlayer(*me, playerGUID))
                        {
                            events.ScheduleEvent(EVENT_GENERIC_6, 6000, 0, PHASE_COMBAT);
                            me->RemoveAura(SPELL_SOE_ABSORPTION_SHIELD);
                            me->RemoveAura(SPELL_SOE_STRANGE_TENTACLE);
                            me->RemoveAura(SPELL_SOE_FREEZE_ANIM);
                            me->GetMotionMaster()->MoveJump(167.6672f, 1944.108f, 5.213703f, 0.0f, 10.0f, 15.0f);
                            me->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC);
                        }else
                            EnterEvadeMode();
                        break;
                    case EVENT_GENERIC_6:
                        events.ScheduleEvent(EVENT_GENERIC_6, 6000, 0, PHASE_COMBAT);
                        if (Player* target = sObjectAccessor->GetPlayer(*me, playerGUID))
                            me->CastSpell(target, SPELL_SHADOW_CRASH, false);
                        break;
                    default:
                        break;
                }
            }

            DoMeleeAttackIfReady();
        }
    };

    CreatureAI* GetAI(Creature* creature) const override
    {
        return new npc_faceless_of_the_deepAI(creature);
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

        void Reset() override
        {
            events.Reset();
            me->setActive(true);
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

class npc_super_booster_rocket_boots : public CreatureScript
{
    public:
        npc_super_booster_rocket_boots() : CreatureScript("npc_super_booster_rocket_boots") { }

    struct npc_super_booster_rocket_bootsAI : public ScriptedAI
    {
        npc_super_booster_rocket_bootsAI(Creature* creature) : ScriptedAI(creature) { }

        void Reset() override
        {

        }

        void OnCharmed(bool /*apply*/) override
        {
        }

        void PassengerBoarded(Unit* passenger, int8 /*seatId*/, bool apply) override
        {
            if (passenger->GetTypeId() != TYPEID_PLAYER)
                return;

            if (apply)
                passenger->CastSpell(passenger, SPELL_ZVSBRB_DAMAGE_AURA, true);
            else
                passenger->RemoveAura(SPELL_ZVSBRB_DAMAGE_AURA); 
        }

        void UpdateAI(uint32 diff) override
        {
            DoMeleeAttackIfReady();
        }
    };

    CreatureAI* GetAI(Creature* creature) const override
    {
        return new npc_super_booster_rocket_bootsAI(creature);
    }
};

class npc_sassy_hardwrench : public CreatureScript
{
    public:
        npc_sassy_hardwrench() : CreatureScript("npc_sassy_hardwrench") { }

    struct npc_sassy_hardwrenchAI : public ScriptedAI
    {
        npc_sassy_hardwrenchAI(Creature* creature) : ScriptedAI(creature)
        {

        }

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
            sCreatureTextMgr->SendChat(me, TEXT_GENERIC_0, who->GetGUID());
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
            Player* player = GetPlayerForEscort();
            if (!player)
                return;

            Vehicle*  v = me->GetVehicleKit();
            if (!v)
                return;

            Unit* sassy = v->GetPassenger(0);
            if (!sassy)
                return;

            switch(i)
            {
                case 1:
                    sCreatureTextMgr->SendChat(sassy->ToCreature(), TEXT_GENERIC_0, player->GetGUID());
                    break;
                case 3:
                    sCreatureTextMgr->SendChat(sassy->ToCreature(), TEXT_GENERIC_1, player->GetGUID());
                    break;
                case 25 :
                    SetEscortPaused(true);
                    player->ExitVehicle();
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

            if (caster->GetTypeId() == TYPEID_PLAYER &&
                caster->ToPlayer()->GetQuestStatus(QUEST_COLA_GIVE_YOU_IDEAS) != QUEST_STATUS_REWARDED)
                return;

            Unit* target = GetHitUnit();
            if (!target)
                return;

            std::list<Creature*> Minions;
            caster->GetAllMinionsByEntry(Minions, NPC_KCGYI_GREELY);
            if (Minions.empty())
                caster->CastSpell(caster, SPELL_KCGYI_SUMMON_GREELY, true);            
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
                    sCreatureTextMgr->SendChat(target->ToCreature(), TEXT_GENERIC_0, caster->GetGUID());
                    caster->ToPlayer()->KilledMonsterCredit(NPC_MB_KEZAN_CITIZEN2);
                    target->SetUInt32Value(UNIT_FIELD_EMOTE_STATE, 0);
                    target->GetMotionMaster()->MoveFollow(caster, 1.0f, 0);
                    target->ToCreature()->DespawnOrUnsummon(5000);
                    break;
                case NPC_MB_IZI:
                    caster->CastSpell(caster, SPELL_FM_IZZY_FREED, true); 
                    caster->ToPlayer()->KilledMonsterCredit(NPC_MB_IZI);
                    target->ToCreature()->DespawnOrUnsummon(0);
                    break;
                case NPC_MB_GOOBER:
                    caster->CastSpell(caster, SPELL_FM_GOOBER_FREED, true); 
                    caster->ToPlayer()->KilledMonsterCredit(NPC_MB_GOOBER);
                    target->ToCreature()->DespawnOrUnsummon(0);
                    break;
                case NPC_MB_ACE:
                    caster->CastSpell(caster, SPELL_FM_ACE_FREED, true); 
                    caster->ToPlayer()->KilledMonsterCredit(NPC_MB_ACE);
                    target->ToCreature()->DespawnOrUnsummon(0);
                    break;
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

enum princePhases
{
    PHASE_PRINCE_COMBAT = 1,
    PHASE_PRINCE_FINAL,
};

const uint32 prince_spells[5] = {81000, 74003, 74005, 74000, 74004};
class npc_trade_prince_gallywix_final : public CreatureScript
{
    public:
        npc_trade_prince_gallywix_final() : CreatureScript("npc_trade_prince_gallywix_final") { }

    struct npc_trade_prince_gallywix_finalAI : public ScriptedAI
    {
        npc_trade_prince_gallywix_finalAI(Creature* creature) : ScriptedAI(creature){}
        EventMap events;
        ObjectGuid playerGUID;
        void Reset() override
        {
            playerGUID.Clear();
            events.Reset();
            me->SetCreateHealth(98260);
            me->SetMaxHealth(98260);
            me->setFaction(14);
        }

        void EnterCombat(Unit* victim) override
        {
            if (events.GetPhaseMask())
                sCreatureTextMgr->SendChat(me, TEXT_GENERIC_3);
            else
                sCreatureTextMgr->SendChat(me, TEXT_GENERIC_0);
            events.ScheduleEvent(EVENT_GENERIC_5, 3000, 0, PHASE_PRINCE_COMBAT);
        }

        void MoveInLineOfSight(Unit* who) override
        {
            Player *player = who->ToPlayer();
            if (!player || events.IsInPhase(PHASE_PRINCE_COMBAT))
                return;
            
            if (player->GetQuestStatus(QUEST_FINAL_CONFRONTATION) != QUEST_STATUS_INCOMPLETE)
                return;

            events.SetPhase(PHASE_PRINCE_COMBAT);
            sCreatureTextMgr->SendChat(me, TEXT_GENERIC_2);
            playerGUID = who->GetGUID();
        }

        void DamageTaken(Unit* attacker, uint32& damage, DamageEffectType dmgType) override
        {
            // God mode.
            if (!events.IsInPhase(PHASE_PRINCE_COMBAT))
            {
                damage = 0;
                return;
            }

            if (damage >= me->GetHealth())
            {
                damage = 0;
                events.SetPhase(PHASE_PRINCE_FINAL);
                sCreatureTextMgr->SendChat(me, TEXT_GENERIC_4);
                events.ScheduleEvent(EVENT_GENERIC_1, 3000, 0, PHASE_PRINCE_FINAL);
                if (Player* target = sObjectAccessor->GetPlayer(*me, playerGUID))
                    target->KilledMonsterCredit(me->GetEntry());
                me->setFaction(2239);
            }                
        }

        void DamageDealt(Unit* victim, uint32& damage, DamageEffectType /*damageType*/) override
        {
            damage = 0;
        }

        void UpdateAI(uint32 diff) override
        {
            if (events.IsInPhase(PHASE_PRINCE_COMBAT) && !UpdateVictim())
                return;

            events.Update(diff);
            while (uint32 eventId = events.ExecuteEvent())
            {
                switch (eventId)
                {
                    case EVENT_GENERIC_1:
                        sCreatureTextMgr->SendChat(me, TEXT_GENERIC_5);
                        events.ScheduleEvent(EVENT_GENERIC_2, 3000, 0, PHASE_PRINCE_FINAL);
                        break;
                    case EVENT_GENERIC_2:
                        sCreatureTextMgr->SendChat(me, TEXT_GENERIC_6);
                        events.ScheduleEvent(EVENT_GENERIC_3, 3000, 0, PHASE_PRINCE_FINAL);
                        break;
                    case EVENT_GENERIC_3:
                        // trall say miss text
                        //sCreatureTextMgr->SendChat(trall, TEXT_GENERIC_1);
                        events.ScheduleEvent(EVENT_GENERIC_4, 6000, 0, PHASE_PRINCE_FINAL);
                        me->DespawnOrUnsummon(1000);
                        break;
                    case EVENT_GENERIC_4:
                        // trall say miss text
                        //sCreatureTextMgr->SendChat(trall, TEXT_GENERIC_2);
                        break;
                    case EVENT_GENERIC_5:
                        sCreatureTextMgr->SendChat(me, TEXT_GENERIC_3);
                        if (Unit * target = me->getVictim())
                            me->CastSpell(target, prince_spells[urand(0, 4)], false);
                        events.ScheduleEvent(EVENT_GENERIC_5, 4000, 0, PHASE_PRINCE_COMBAT);
                        break;
                    default:
                        break;
                }
            }

            DoMeleeAttackIfReady();
        }
    };

    CreatureAI* GetAI(Creature* creature) const override
    {
        return new npc_trade_prince_gallywix_finalAI(creature);
    }
};

// ---------------------------------------------------------------------------------------------------------------
// C-L3a (goblin start port, 2026-12; internal notes dossier L3 E3): 24817 A Goblin in Shark's Clothing.
// Mechashark X-Steam 38318 = npc_li_mechashark (it was VehicleAI with no script).
// What the player sees (comments 2012-11-15 "I started to leave the strait and it said I had to go back or my shark robot
// would fall apart", 2012-09-01 "If the Mechashark dies, you are ejected back to land"; 7.3.5 spells 71749 / 71685): out
// of the Dire Strait (area 4816; Legion's strait spawns carry it) the driver gets the whisper "Return to the Dire Strait or
// the Mechashark X-Steam will mysteriously fall apart." and the 15 s "Leaving Dire Strait Warning" on him and the shark;
// back inside it is lifted; still outside after 15 s he is put out and jumps onto the beach by the controllers (71685,
// spell_target_position = the middle controller) and the shark goes. When the shark is destroyed he lands on the same
// beach. Below half health the driver is told once "Use the Mechashark's REPAIR!" (broadcast 40146 of 74899), again after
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
        player->AddDelayedEvent(500, [player]() -> void
        {
            if (!player->IsInWorld() || !player->IsAlive() || player->GetVehicle())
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
                _driverGuid.Clear();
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
    //new npc_trade_prince_gallywix_final();
    new spell_loi_nitro_potassium_bananas();      // C-L1 B-MONKEY
    // C-L2a (L2 E1 / E4 / E5)
    RegisterAuraScript(spell_lost_isles_infrared_orc_scout);
    new player_lost_isles_l2a_rides();
    // C-L2b (L2 E3 / E6)
    RegisterSpellScript(spell_lost_isles_rope_ladder_cover);
    RegisterCreatureAI(npc_lost_isles_gallywix_sling_rocket);
    RegisterCreatureAI(npc_li_mechashark);
}