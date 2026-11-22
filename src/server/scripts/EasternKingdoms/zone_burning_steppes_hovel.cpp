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

// Burning Steppes: Black Tooth Hovel and the Blackrock disguise (Tailor's Table, Unmask, the cudgel).
// Ported from MoP 5.4.8's zone_burning_steppes.cpp onto Legion's hooks; the dossiers are internal notes B-*.md
// and C-*.md (event briefs E1-E4 and C-E1).

#include "ScriptMgr.h"
#include "ScriptedCreature.h"
#include "ScriptedGossip.h"
#include "GameObjectAI.h"
#include "GameTime.h"
#include "Player.h"
#include "GossipDef.h"
#include <array>
#include <unordered_map>

/* A Perfect Costume (28202-28205 / 28428-28431): the Tailor's Table 206947 and Thelaron Direneedle 48001 at Black Tooth Hovel.
   What the player sees (wiki 28428 / 28431 notes and reaction tables; 28428 2012-07-01 [+6]; 28205 2010-11-28; 28202 [+4]): at
   the table "Several piles..." -> "Investigate the hides." -> take one to four hides -> one to four handfuls of mud -> one to
   four spools of thread -> "You have gathered your supplies. Bring them to Thelaron..." (menu 12375, through the menus'
   ActionMenuID). Thelaron: "I brought you some hides, mud, and thread." only for a player who took all three; he checks the race
   recipe (orc 2-4-2, ogre 4-1-3, goblin 1-3-4, troll 3-2-1) in the order hides, mud, thread and says what is wrong (the player goes
   back to the table), or "This... this is perfect!" with the Costume Credit 47910. The disguise itself comes on accepting Into
   the Black Tooth Hovel (its StartItem; 28202 reply 773680), or from Thelaron when remaking a lost one.
   Race groups: the AllowableRaces of Legion's costume quests (= TDB 12.1), the same masks as the race-aura conditions of
   2026_11_27_14: orc = Human, Orc, Dwarf, Undead, Void Elf; ogre = Tauren, Draenei, Worgen, Pandaren, Highmountain,
   Lightforged; goblin = Gnome, Goblin; troll = Night Elf, Troll, Blood Elf, Nightborne.
   Ours (MoP's): who may use the table (a costume quest in the log, or one handed in while the player has no disguise in bags or
   bank and Locked and Loaded 28327 / 28453 is not done: the remake) - everyone else sees "There is nothing of interest on the
   table" (17382); the choice is kept 10 minutes per player; a remake only for a player without a disguise, refused with the
   bag-full error (choice kept) when it does not fit. */
enum TailorsTable
{
    NPC_COSTUME_CREDIT              = 47910,
    ITEM_BLACKROCK_DISGUISE         = 63357,

    QUEST_LOCKED_AND_LOADED_A       = 28327,
    QUEST_LOCKED_AND_LOADED_H       = 28453,

    MENU_TABLE                      = 12371,
    MENU_TABLE_HIDES                = 12372,
    MENU_TABLE_MUD                  = 12373,
    MENU_TABLE_THREAD               = 12374,
    TEXT_TABLE_NOTHING              = 17382,
    TEXT_TABLE_PILES                = 17383,

    MENU_THELARON                   = 12376,
    TEXT_THELARON_GREETING          = 17394,
    TEXT_THELARON_WHAT_BROUGHT      = 17395,
    OPTION_THELARON_BROUGHT         = 0,
    ACTION_THELARON_BROUGHT         = GOSSIP_ACTION_INFO_DEF + 1,

    // Legion's creature_text groups of 48001 (0, 2, 4, 5 sniffed; 1, 3, 6 added by 2026_11_27_16)
    SAY_THELARON_MUD_TOO_MUCH       = 0,    // 48236
    SAY_THELARON_HIDE_TOO_MUCH      = 1,    // 48237
    SAY_THELARON_HIDE_TOO_LITTLE    = 2,    // 48235
    SAY_THELARON_MUD_TOO_LITTLE     = 3,    // 48238
    SAY_THELARON_THREAD_TOO_LITTLE  = 4,    // 48239
    SAY_THELARON_PERFECT            = 5,    // 48241
    SAY_THELARON_THREAD_TOO_MUCH    = 6,    // 48240
};

static uint32 const CostumeQuests[] = { 28202, 28203, 28204, 28205, 28428, 28429, 28430, 28431 };

// Race masks (1 << (race - 1)), the same values as the conditions of the race auras 89253-89260
static uint64 const RACEMASK_COSTUME_OGRE   = 731907104;   // Tauren, Draenei, Worgen, Pandaren x3, Highmountain, Lightforged
static uint64 const RACEMASK_COSTUME_GOBLIN = 320;         // Gnome, Goblin
static uint64 const RACEMASK_COSTUME_TROLL  = 67109512;    // Night Elf, Troll, Blood Elf, Nightborne
                                                           // orc (268435479): Human, Orc, Dwarf, Undead, Void Elf

struct TailorsChoice
{
    uint8 Hides = 0;
    uint8 Mud = 0;
    uint8 Thread = 0;
    time_t TakenAt = 0;
};

// Per player, written by the table and read by Thelaron; both stand on map 0, so only that map's update thread touches it.
static std::unordered_map<ObjectGuid, TailorsChoice> TailorsChoices;
static time_t const TailorsChoiceExpiry = 10 * MINUTE;

static bool HasCostumeQuestInProgress(Player* player)
{
    for (uint32 questId : CostumeQuests)
        if (player->GetQuestStatus(questId) == QUEST_STATUS_INCOMPLETE)
            return true;
    return false;
}

static bool CanUseTailorsTable(Player* player)
{
    if (HasCostumeQuestInProgress(player))
        return true;

    bool handedIn = false;
    for (uint32 questId : CostumeQuests)
        if (player->IsQuestRewarded(questId))
            handedIn = true;

    return handedIn && !player->HasItemCount(ITEM_BLACKROCK_DISGUISE, 1, true)
        && !player->IsQuestRewarded(QUEST_LOCKED_AND_LOADED_A) && !player->IsQuestRewarded(QUEST_LOCKED_AND_LOADED_H);
}

static TailorsChoice const* GetFullTailorsChoice(Player* player)
{
    auto itr = TailorsChoices.find(player->GetGUID());
    if (itr == TailorsChoices.end())
        return nullptr;

    if (GameTime::GetGameTime() > itr->second.TakenAt + TailorsChoiceExpiry)
    {
        TailorsChoices.erase(itr);
        return nullptr;
    }

    return itr->second.Thread ? &itr->second : nullptr;
}

// Tailor's Table 206947 (a QUESTGIVER go without quests, locked by 1852 "Open" / "Inspecting": a click casts the open spell,
// EffectOpenLock -> Spell::SendLoot asks GossipHello(player, true) and would otherwise send the questgiver menu itself; a plain
// GameObject::Use asks GossipUse. NPCHandler calls GossipSelect before Player::OnGossipSelect, which then follows the option's
// ActionMenuID to the next menu)
struct go_burning_steppes_tailors_table : public GameObjectAI
{
    go_burning_steppes_tailors_table(GameObject* gameObject) : GameObjectAI(gameObject) { }

    // isUse false: CMSG_GAMEOBJ_REPORT_USE, nothing to do
    bool GossipHello(Player* player, bool isUse) override
    {
        return isUse && GossipUse(player);
    }

    bool GossipUse(Player* player) override
    {
        PlayerMenu* menu = player->PlayerTalkClass;
        if (!CanUseTailorsTable(player))
        {
            menu->ClearMenus();
            menu->GetGossipMenu().SetMenuId(MENU_TABLE);
            menu->SendGossipMenu(TEXT_TABLE_NOTHING, go->GetGUID());
            return true;
        }

        player->PrepareGossipMenu(go, MENU_TABLE);
        menu->SendGossipMenu(TEXT_TABLE_PILES, go->GetGUID());
        return true; // the QUESTGIVER branches of Spell::SendLoot / GameObject::Use would send the menu a second time
    }

    // Only records the choice: the menus go on through gossip_menu_option.ActionMenuID (Player::OnGossipSelect runs after this).
    bool GossipSelect(Player* player, uint32 menuId, uint32 gossipListId) override
    {
        // The menu id comes from the packet: only the menu this player has open, and only while he may use the table
        // (NPCHandler already refuses a select beyond the interaction distance + 10 yd)
        if (player->PlayerTalkClass->GetGossipMenu().GetMenuId() != menuId || !CanUseTailorsTable(player))
            return false;

        uint8 amount = uint8(std::min<uint32>(gossipListId, 3) + 1);
        switch (menuId)
        {
            case MENU_TABLE:
                TailorsChoices.erase(player->GetGUID());
                break;
            case MENU_TABLE_HIDES:
            {
                TailorsChoice& choice = TailorsChoices[player->GetGUID()];
                choice = TailorsChoice();
                choice.Hides = amount;
                choice.TakenAt = GameTime::GetGameTime();
                break;
            }
            case MENU_TABLE_MUD:
            {
                auto itr = TailorsChoices.find(player->GetGUID());
                if (itr != TailorsChoices.end() && itr->second.Hides)
                    itr->second.Mud = amount;
                break;
            }
            case MENU_TABLE_THREAD:
            {
                auto itr = TailorsChoices.find(player->GetGUID());
                if (itr != TailorsChoices.end() && itr->second.Hides && itr->second.Mud)
                {
                    itr->second.Thread = amount;
                    itr->second.TakenAt = GameTime::GetGameTime();
                    TC_LOG_DEBUG("scripts", "Burning Steppes: player %u took %u hides, %u mud, %u thread at the Tailor's Table",
                        uint32(player->GetGUID().GetCounter()), uint32(itr->second.Hides), uint32(itr->second.Mud), uint32(itr->second.Thread));
                }
                break;
            }
            default:
                break;
        }
        return false;
    }
};

// Thelaron Direneedle 48001. A CreatureScript with its own gossip: ScriptMgr's OnGossipHello returning true keeps the core from
// sending the template menu first (NPCHandler.cpp HandleGossipHelloOpcode / QuestHandler.cpp quest giver hello).
class npc_burning_steppes_thelaron_direneedle : public CreatureScript
{
public:
    npc_burning_steppes_thelaron_direneedle() : CreatureScript("npc_burning_steppes_thelaron_direneedle") { }

    static std::array<uint8, 3> RecipeFor(Player* player)
    {
        uint64 raceMask = player->getRaceMask();
        if (raceMask & RACEMASK_COSTUME_OGRE)
            return { { 4, 1, 3 } };
        if (raceMask & RACEMASK_COSTUME_GOBLIN)
            return { { 1, 3, 4 } };
        if (raceMask & RACEMASK_COSTUME_TROLL)
            return { { 3, 2, 1 } };
        return { { 2, 4, 2 } };     // orc
    }

    bool OnGossipHello(Player* player, Creature* creature) override
    {
        PlayerMenu* menu = player->PlayerTalkClass;
        menu->ClearMenus();
        menu->GetGossipMenu().SetMenuId(MENU_THELARON);
        if (creature->isQuestGiver())
            player->PrepareQuestMenu(creature->GetGUID());

        if (GetFullTailorsChoice(player))
        {
            player->ADD_GOSSIP_ITEM_DB(MENU_THELARON, OPTION_THELARON_BROUGHT, GOSSIP_SENDER_MAIN, ACTION_THELARON_BROUGHT);
            menu->SendGossipMenu(TEXT_THELARON_WHAT_BROUGHT, creature->GetGUID());
        }
        else
            menu->SendGossipMenu(TEXT_THELARON_GREETING, creature->GetGUID());
        return true;
    }

    bool OnGossipSelect(Player* player, Creature* creature, uint32 /*sender*/, uint32 action) override
    {
        // sender / action come from the menu item the server built, so they are this player's own
        if (action != ACTION_THELARON_BROUGHT || player->PlayerTalkClass->GetGossipMenu().GetMenuId() != MENU_THELARON)
            return true;

        player->PlayerTalkClass->SendCloseGossip();

        TailorsChoice const* choice = GetFullTailorsChoice(player);
        if (!choice)
            return true;

        // The choice may be older than the player's state: abandoned the costume quest, or found / was given a disguise since
        if (!CanUseTailorsTable(player))
        {
            TailorsChoices.erase(player->GetGUID());
            return true;
        }

        std::array<uint8, 3> recipe = RecipeFor(player);
        uint8 line = SAY_THELARON_PERFECT;
        if (choice->Hides < recipe[0])
            line = SAY_THELARON_HIDE_TOO_LITTLE;
        else if (choice->Hides > recipe[0])
            line = SAY_THELARON_HIDE_TOO_MUCH;
        else if (choice->Mud < recipe[1])
            line = SAY_THELARON_MUD_TOO_LITTLE;
        else if (choice->Mud > recipe[1])
            line = SAY_THELARON_MUD_TOO_MUCH;
        else if (choice->Thread < recipe[2])
            line = SAY_THELARON_THREAD_TOO_LITTLE;
        else if (choice->Thread > recipe[2])
            line = SAY_THELARON_THREAD_TOO_MUCH;

        // During A Perfect Costume the right answer is the credit only: the disguise comes with Into the Black Tooth Hovel's
        // StartItem. A player remaking a lost disguise (no costume quest in the log; CanUseTailorsTable already checked he has
        // none and Locked and Loaded is not done) gets the item - with full bags nothing at all: the bag-full error, and the
        // choice is kept for the next try.
        bool remake = !HasCostumeQuestInProgress(player);
        if (line == SAY_THELARON_PERFECT && remake)
        {
            ItemPosCountVec dest;
            InventoryResult msg = player->CanStoreNewItem(NULL_BAG, NULL_SLOT, dest, ITEM_BLACKROCK_DISGUISE, 1);
            if (msg != EQUIP_ERR_OK)
            {
                player->SendEquipError(msg, nullptr, nullptr, ITEM_BLACKROCK_DISGUISE);
                return true;
            }
        }

        // A wrong answer means a new trip to the table (28428 [+0])
        TailorsChoices.erase(player->GetGUID());
        if (creature->IsAIEnabled)
            creature->AI()->Talk(line, player->GetGUID());

        if (line != SAY_THELARON_PERFECT)
            return true;

        if (remake)
            player->AddItem(ITEM_BLACKROCK_DISGUISE, 1);
        else
            player->KilledMonsterCredit(NPC_COSTUME_CREDIT);
        return true;
    }
};

/* Grunt Work (28245 / 28433): polishing Blackrock Boots 206977 sometimes lets Boot Spiders 48106 out (28245 [+10] + reply; 28433
   [+3] + replies "2-4, most times 4", "usually 3, sometimes 2"). The boots' Data10 89467 is a spell 7.3.5 lacks (GameObject::Use
   casts nothing); 89466 Summon Boot Spiders (one 48106, wild, SummonProperties 187: no flags, no faction) is unchanged in 7.3.5.
   What the player sees: after the "Polishing Vigorously" bar, two to four spiders crawl out in front of him and attack (also in
   the disguise: spiders are not Blackrock, faction 575). Sourced: 2-4 spiders, spell 89466. Ours (MoP's): two spiders plus two
   50 % rolls per polish, only while Grunt Work is in the log incomplete; the player casts the summon (triggered) instead of the
   boots: a go cast without an owner goes through a short-lived faction-14 trigger (GameObject::CastSpell), the player's cast puts
   the spiders 1-2 yd in front of him and in his phases. The polish credit stays the goober's own (KillCreditGO). */
enum BlackrockBoots
{
    QUEST_GRUNT_WORK_A              = 28245,
    QUEST_GRUNT_WORK_H              = 28433,
    SPELL_SUMMON_BOOT_SPIDERS       = 89466,
    BOOT_SPIDERS_MIN                = 2,
    BOOT_SPIDER_ROLLS               = 2,
    BOOT_SPIDER_CHANCE              = 50,
};

// Blackrock Boots 206977 (a locked goober: the polish opens it through EffectOpenLock -> GameObject::Use -> GossipUse, once per
// completed polish)
struct go_burning_steppes_blackrock_boots : public GameObjectAI
{
    go_burning_steppes_blackrock_boots(GameObject* gameObject) : GameObjectAI(gameObject) { }

    bool GossipUse(Player* player) override
    {
        if (player->GetQuestStatus(QUEST_GRUNT_WORK_A) != QUEST_STATUS_INCOMPLETE && player->GetQuestStatus(QUEST_GRUNT_WORK_H) != QUEST_STATUS_INCOMPLETE)
            return false;

        // GameObject::Use asks this before its own spawned / in-use checks: no spiders from a polish that gives no credit (boots
        // another player is polishing or just polished stay in use for their autoclose)
        if (!go->isSpawned() || go->HasFlag(GAMEOBJECT_FIELD_FLAGS, GO_FLAG_IN_USE | GO_FLAG_NOT_SELECTABLE))
            return false;

        uint8 spiders = BOOT_SPIDERS_MIN;
        for (uint8 i = 0; i < BOOT_SPIDER_ROLLS; ++i)
            if (roll_chance_i(BOOT_SPIDER_CHANCE))
                ++spiders;
        for (uint8 i = 0; i < spiders; ++i)
            player->CastSpell(player, SPELL_SUMMON_BOOT_SPIDERS, true);

        return false; // the goober's own use (credit, despawn timer) goes on
    }
};

void AddSC_burning_steppes_hovel()
{
    RegisterGameObjectAI(go_burning_steppes_tailors_table);
    new npc_burning_steppes_thelaron_direneedle();
    RegisterGameObjectAI(go_burning_steppes_blackrock_boots);
}
