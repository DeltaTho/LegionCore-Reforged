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
#include "Group.h"
#include "GossipDef.h"
#include "SpellScript.h"
#include "MotionMaster.h"
#include "Spell.h"
#include "SpellAuras.h"
#include "SpellAuraEffects.h"
#include "ChatPackets.h"
#include "DB2Stores.h"
#include "WorldSession.h"
#include <array>
#include <cmath>
#include <limits>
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

/* Strategic Cuts (28246 / 28434): the Razor-Sharp Scorpid Barb 89447 (a bare DUMMY, 7 yd) on the three marks.
   What the player sees (wiki 28246 notes; 28434 [+9], [+7]; 48100 [+8]; 48099 [+11]; 9176 2011-02-06 [+19], reply [+5]):
   - Voodooist Timan 48100 atop the Pillar of Ash: yells "OW, MON!", hexes the stabber, yells "HEX YOU! HEX YOU! HEX YOU!" and falls
     off the tower to his death.
   - Worgmistress Othana 48099 in the worg pens berates her worgs now and then (five lines). Stabbed: "Ahh! I... I can't move!", the
     worgs close in, "No... no... get them away from me!", "NO! AHHHHHHH!!!!" and she is eaten alive.
   - Gorlop 9176 runs between two lava pools on the south side: at each "This lava hot.", a few seconds, "Gorlop wonder if other lava
     hot?", and off to the other. The barb works only while he stands at a pool ("Invalid target" otherwise); then "OWIE! GORLOP
     CAN'T MOVE! GORLOP GONNA FALL!" and he jumps into the lava and dies.
   Killing them the normal way (disguise off: they are Blackrock, faction 40) still counts (kill credit by entry).
   Ours (MoP's): C++ in place of their SmartAI (their combat spells and timers carried over); credit for the stabber and his group
   in reward range (a scripted death has no loot recipient; not Player::RewardPlayerAndGroupAtEvent, which in Legion returns after
   crediting the stabber alone whenever he still needs the mark, Player.cpp:32026); the barb refused on anything but a ready mark,
   which also covers Gorlop away from a pool; timings; Timan's landing point (-8086.7, -1867.9, 133.1), 15 yd north of the platform;
   Gorlop's pools (west = his spawn, = TDB; east wiki 43.9, 60.1 at terrain height), he jumps 3 yd ahead; the worgs walk to Othana,
   bite for three seconds and walk home; the scenes run once per life.
   Legion's creature_text groups 1 of the three (48328 / 48327 / 48330) are kept; the other lines use the groups around them. */
enum StrategicCuts
{
    SPELL_RAZOR_SHARP_SCORPID_BARB  = 89447,

    NPC_GORLOP                      = 9176,
    NPC_WORGMISTRESS_OTHANA         = 48099,
    NPC_VOODOOIST_TIMAN             = 48100,
    NPC_BLACKROCK_WORG              = 7055,

    DATA_BARB_READY                 = 1,
    POINT_MARK_FALL                 = 1,
    POINT_GORLOP_WEST_POOL          = 2,
    POINT_GORLOP_EAST_POOL          = 3,
    POINT_WORG_TO_OTHANA            = 4,

    // Timan
    SPELL_TIMAN_HEX                 = 89459,
    SPELL_TIMAN_SHRINK              = 15802,
    SPELL_TIMAN_DRAIN_LIFE          = 17173,
    SPELL_TIMAN_POISON_BOLT         = 21067,
    SAY_TIMAN_OW_MON                = 1,    // 48328 yell (Legion's)
    SAY_TIMAN_HEX_YOU               = 2,    // 48329 yell
    EVENT_TIMAN_HEX                 = 1,
    EVENT_TIMAN_SHRINK,
    EVENT_TIMAN_DRAIN_LIFE,
    EVENT_TIMAN_POISON_BOLT,

    // Othana
    SAY_OTHANA_WHIP                 = 0,    // 48319-48323
    SAY_OTHANA_NO                   = 1,    // 48327 yell (Legion's)
    SAY_OTHANA_CANT_MOVE            = 2,    // 48325
    SAY_OTHANA_GET_THEM_AWAY        = 3,    // 48326

    // Gorlop
    SPELL_GORLOP_GROUND_SMASH       = 12734,
    SPELL_GORLOP_KNOCK_AWAY         = 10101,
    SPELL_GORLOP_THRASH             = 12787,
    SAY_GORLOP_THIS_LAVA_HOT        = 0,    // 48334
    SAY_GORLOP_GONNA_FALL           = 1,    // 48330 yell (Legion's)
    SAY_GORLOP_OTHER_LAVA           = 2,    // 48335
    EVENT_GORLOP_GROUND_SMASH       = 1,
    EVENT_GORLOP_KNOCK_AWAY,
    EVENT_GORLOP_THRASH,
};

Position const TimanFallPos         = { -8086.7f, -1867.9f, 133.1f, 0.0f };
Position const GorlopWestPoolPos    = { -8258.11f, -1727.39f, 140.665f, 1.817f };
Position const GorlopEastPoolPos    = { -8247.5f, -1848.4f, 144.11f, 4.959f };

// Shared by the three marks: one scene per life, started by the barb, the credit for the stabber and his group.
struct npc_burning_steppes_strategic_mark : public ScriptedAI
{
    npc_burning_steppes_strategic_mark(Creature* creature) : ScriptedAI(creature) { }

    EventMap events;
    TaskScheduler scheduler;
    bool inScene = false;
    ObjectGuid stabberGUID;

    virtual bool IsBarbReady() const { return true; }
    virtual void StartScene(Player* stabber) = 0;

    uint32 GetData(uint32 type) const override
    {
        if (type == DATA_BARB_READY)
            return (!inScene && me->IsAlive() && IsBarbReady()) ? 1 : 0;
        return 0;
    }

    void Reset() override
    {
        events.Reset();
        scheduler.CancelAll();
        inScene = false;
        stabberGUID = ObjectGuid::Empty;
        me->SetReactState(REACT_AGGRESSIVE);
    }

    void SpellHit(Unit* caster, SpellInfo const* spellInfo) override
    {
        if (spellInfo->Id != SPELL_RAZOR_SHARP_SCORPID_BARB || inScene || !me->IsAlive())
            return;

        Player* stabber = caster ? caster->ToPlayer() : nullptr;
        if (!stabber)
            return;

        inScene = true;
        stabberGUID = stabber->GetGUID();
        events.Reset();
        scheduler.CancelAll();
        me->InterruptNonMeleeSpells(false);
        me->SetReactState(REACT_PASSIVE);
        me->AttackStop();
        me->StopMoving();
        TC_LOG_DEBUG("scripts", "Burning Steppes: %s stabbed by player %u, scene starts", me->GetName(), uint32(stabber->GetGUID().GetCounter()));
        StartScene(stabber);
    }

    // An undisguised stabber is in combat with the mark: it stays put, passive, until its scene ends.
    void EnterEvadeMode() override
    {
        if (inScene)
            return;
        ScriptedAI::EnterEvadeMode();
    }

    void CreditAndDie()
    {
        if (!me->IsAlive())
            return;
        if (Player* stabber = ObjectAccessor::GetPlayer(*me, stabberGUID))
        {
            uint32 entry = me->GetEntry();
            ObjectGuid guid = me->GetGUID();
            stabber->KilledMonsterCredit(entry, guid);
            // the rest of his group in reward range, as Player::RewardPlayerAndGroupAtEvent's group loop
            if (Group* group = stabber->GetGroup())
                group->ForEachMemberInMap(stabber->GetMap(), [&](Player* member)
                {
                    if (member == stabber || !member->IsInWorld() || !member->IsAtGroupRewardDistance(me))
                        return;
                    if (member->IsAlive() || !member->GetCorpse())
                        member->KilledMonsterCredit(entry, guid);
                });
        }
        me->Kill(me);
    }
};

// Voodooist Timan 48100
struct npc_burning_steppes_voodooist_timan : public npc_burning_steppes_strategic_mark
{
    npc_burning_steppes_voodooist_timan(Creature* creature) : npc_burning_steppes_strategic_mark(creature) { }

    void EnterCombat(Unit* /*who*/) override
    {
        if (inScene)
            return;
        events.ScheduleEvent(EVENT_TIMAN_POISON_BOLT, 0);
        events.ScheduleEvent(EVENT_TIMAN_SHRINK, 5 * IN_MILLISECONDS);
        events.ScheduleEvent(EVENT_TIMAN_HEX, 9 * IN_MILLISECONDS);
        events.ScheduleEvent(EVENT_TIMAN_DRAIN_LIFE, 1 * IN_MILLISECONDS);
    }

    void StartScene(Player* stabber) override
    {
        Talk(SAY_TIMAN_OW_MON, stabber->GetGUID());
        scheduler
            .Schedule(Milliseconds(1500), [this](TaskContext /*context*/)
            {
                // Whether a triggered Hex lands on a player the disguise makes friendly is open (B dossier U-2); the line comes
                // either way.
                if (Player* stabber = ObjectAccessor::GetPlayer(*me, stabberGUID))
                    me->CastSpell(stabber, SPELL_TIMAN_HEX, true);
                Talk(SAY_TIMAN_HEX_YOU, stabberGUID);
            })
            .Schedule(Milliseconds(3500), [this](TaskContext /*context*/)
            {
                me->GetMotionMaster()->Clear();
                me->GetMotionMaster()->MoveJump(TimanFallPos, 10.0f, 6.0f, POINT_MARK_FALL);
            })
            .Schedule(Milliseconds(9000), [this](TaskContext /*context*/)
            {
                CreditAndDie(); // the landing did not report
            });
    }

    void MovementInform(uint32 type, uint32 pointId) override
    {
        if (type == EFFECT_MOTION_TYPE && pointId == POINT_MARK_FALL && inScene)
            CreditAndDie();
    }

    void UpdateAI(uint32 diff) override
    {
        scheduler.Update(diff);

        if (inScene || !UpdateVictim())
            return;

        events.Update(diff);

        if (me->HasUnitState(UNIT_STATE_CASTING))
            return;

        while (uint32 eventId = events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_TIMAN_POISON_BOLT:
                    DoCastVictim(SPELL_TIMAN_POISON_BOLT);
                    events.ScheduleEvent(EVENT_TIMAN_POISON_BOLT, urand(3400, 4700));
                    break;
                case EVENT_TIMAN_SHRINK:
                    DoCastVictim(SPELL_TIMAN_SHRINK);
                    events.ScheduleEvent(EVENT_TIMAN_SHRINK, urand(27000, 32000));
                    break;
                case EVENT_TIMAN_HEX:
                    if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, 30.0f, true))
                        DoCast(target, SPELL_TIMAN_HEX);
                    events.ScheduleEvent(EVENT_TIMAN_HEX, urand(24000, 27000));
                    break;
                case EVENT_TIMAN_DRAIN_LIFE:
                    if (HealthBelowPct(40))
                    {
                        DoCastVictim(SPELL_TIMAN_DRAIN_LIFE);
                        events.ScheduleEvent(EVENT_TIMAN_DRAIN_LIFE, urand(22000, 25000));
                    }
                    else
                        events.ScheduleEvent(EVENT_TIMAN_DRAIN_LIFE, 1 * IN_MILLISECONDS);
                    break;
                default:
                    break;
            }
        }

        DoMeleeAttackIfReady();
    }
};

// Worgmistress Othana 48099
struct npc_burning_steppes_worgmistress_othana : public npc_burning_steppes_strategic_mark
{
    npc_burning_steppes_worgmistress_othana(Creature* creature) : npc_burning_steppes_strategic_mark(creature) { }

    std::vector<ObjectGuid> worgGUIDs;
    uint32 whipTimer = 0;

    void Reset() override
    {
        npc_burning_steppes_strategic_mark::Reset();
        me->SetControlled(false, UNIT_STATE_ROOT);
        me->SetUInt32Value(UNIT_FIELD_EMOTE_STATE, 0);
        worgGUIDs.clear();
        whipTimer = urand(5000, 20000);
    }

    void StartScene(Player* stabber) override
    {
        me->SetControlled(true, UNIT_STATE_ROOT);
        me->SetUInt32Value(UNIT_FIELD_EMOTE_STATE, EMOTE_STATE_STUN);
        Talk(SAY_OTHANA_CANT_MOVE, stabber->GetGUID());

        // Her own worgs close in; one already fighting someone stays in its fight.
        std::list<Creature*> worgs;
        GetCreatureListWithEntryInGrid(worgs, me, NPC_BLACKROCK_WORG, 20.0f);
        worgGUIDs.clear();
        for (Creature* worg : worgs)
        {
            if (!worg->IsAlive() || worg->isInCombat())
                continue;
            float angle = me->GetAngle(worg);
            Position pos = me->GetPosition();
            pos.m_positionX += 2.5f * std::cos(angle);
            pos.m_positionY += 2.5f * std::sin(angle);
            worg->UpdateGroundPositionZ(pos.m_positionX, pos.m_positionY, pos.m_positionZ);
            worg->SetWalk(false);
            worg->GetMotionMaster()->MovePoint(POINT_WORG_TO_OTHANA, pos);
            worgGUIDs.push_back(worg->GetGUID());
        }

        scheduler
            .Schedule(Seconds(3), [this](TaskContext /*context*/)
            {
                Talk(SAY_OTHANA_GET_THEM_AWAY, stabberGUID);
                WorgsBite();
            })
            .Schedule(Seconds(4), [this](TaskContext /*context*/) { WorgsBite(); })
            .Schedule(Seconds(5), [this](TaskContext /*context*/) { WorgsBite(); })
            .Schedule(Seconds(6), [this](TaskContext /*context*/)
            {
                Talk(SAY_OTHANA_NO, stabberGUID);
                WorgsBite();
            })
            .Schedule(Seconds(7), [this](TaskContext /*context*/)
            {
                WorgsBite();
                SendWorgsHome();
                CreditAndDie();
            });
    }

    void WorgsBite()
    {
        for (ObjectGuid const& guid : worgGUIDs)
            if (Creature* worg = ObjectAccessor::GetCreature(*me, guid))
                if (worg->IsAlive() && !worg->isInCombat())
                {
                    worg->SetFacingToObject(me);
                    worg->HandleEmoteCommand(EMOTE_ONESHOT_ATTACK1H);
                }
    }

    void SendWorgsHome()
    {
        for (ObjectGuid const& guid : worgGUIDs)
            if (Creature* worg = ObjectAccessor::GetCreature(*me, guid))
                if (worg->IsAlive() && !worg->isInCombat())
                {
                    worg->SetWalk(true);
                    worg->GetMotionMaster()->MoveTargetedHome();
                }
        worgGUIDs.clear();
    }

    void JustDied(Unit* /*killer*/) override
    {
        SendWorgsHome();
    }

    void UpdateAI(uint32 diff) override
    {
        scheduler.Update(diff);

        if (inScene)
            return;

        if (!me->isInCombat())
        {
            if (whipTimer <= diff)
            {
                Talk(SAY_OTHANA_WHIP);
                whipTimer = urand(20000, 40000);
            }
            else
                whipTimer -= diff;
        }

        if (!UpdateVictim())
            return;

        DoMeleeAttackIfReady();
    }
};

// Gorlop 9176
struct npc_burning_steppes_gorlop : public npc_burning_steppes_strategic_mark
{
    npc_burning_steppes_gorlop(Creature* creature) : npc_burning_steppes_strategic_mark(creature) { }

    bool atPool = false;
    uint32 lastPool = POINT_GORLOP_WEST_POOL;

    bool IsBarbReady() const override { return atPool && !me->isInCombat(); }

    void Reset() override
    {
        npc_burning_steppes_strategic_mark::Reset();
        me->SetControlled(false, UNIT_STATE_ROOT);
        atPool = false;
        // A fresh spawn or respawn starts here (at his spawn, the west pool); an evade sets UNIT_STATE_EVADE before Reset and is
        // left to JustReachedHome, so the round never starts twice.
        if (me->IsInEvadeMode())
            return;
        me->SetHomePosition(GorlopWestPoolPos);
        lastPool = POINT_GORLOP_WEST_POOL;
        scheduler.Schedule(Seconds(2), [this](TaskContext /*context*/)
        {
            if (!me->IsInEvadeMode() && !me->isInCombat())
                RunTo(POINT_GORLOP_WEST_POOL); // arrives at once and starts the round with "This lava hot."
        });
    }

    // Home is the pool he last stood at (SetHomePosition on arrival): back there after an evade, he goes on to the other one.
    void JustReachedHome() override
    {
        RunTo(lastPool == POINT_GORLOP_WEST_POOL ? POINT_GORLOP_EAST_POOL : POINT_GORLOP_WEST_POOL);
    }

    void RunTo(uint32 pointId)
    {
        atPool = false;
        me->SetWalk(false);
        me->GetMotionMaster()->MovePoint(pointId, pointId == POINT_GORLOP_WEST_POOL ? GorlopWestPoolPos : GorlopEastPoolPos);
    }

    void MovementInform(uint32 type, uint32 pointId) override
    {
        if (type == EFFECT_MOTION_TYPE && pointId == POINT_MARK_FALL && inScene)
        {
            CreditAndDie();
            return;
        }

        if (type != POINT_MOTION_TYPE || inScene || (pointId != POINT_GORLOP_WEST_POOL && pointId != POINT_GORLOP_EAST_POOL))
            return;

        atPool = true;
        lastPool = pointId;
        me->SetHomePosition(pointId == POINT_GORLOP_WEST_POOL ? GorlopWestPoolPos : GorlopEastPoolPos);
        me->SetFacingTo(pointId == POINT_GORLOP_WEST_POOL ? GorlopWestPoolPos.GetOrientation() : GorlopEastPoolPos.GetOrientation());
        Talk(SAY_GORLOP_THIS_LAVA_HOT);
        uint32 next = pointId == POINT_GORLOP_WEST_POOL ? POINT_GORLOP_EAST_POOL : POINT_GORLOP_WEST_POOL;
        scheduler
            .Schedule(Seconds(6), [this](TaskContext /*context*/)
            {
                Talk(SAY_GORLOP_OTHER_LAVA);
            })
            .Schedule(Seconds(8), [this, next](TaskContext /*context*/)
            {
                RunTo(next);
            });
    }

    void EnterCombat(Unit* /*who*/) override
    {
        if (inScene)
            return;
        atPool = false;
        scheduler.CancelAll();
        // Attacked on his run between the pools: Legion leashes an unowned creature from its home, so the fight is measured from
        // where it starts (back there after an evade, he goes on to the pool he was not at last)
        me->SetHomePosition(me->GetPosition());
        events.ScheduleEvent(EVENT_GORLOP_GROUND_SMASH, urand(10100, 12000));
        events.ScheduleEvent(EVENT_GORLOP_KNOCK_AWAY, urand(17300, 20800));
        events.ScheduleEvent(EVENT_GORLOP_THRASH, urand(4800, 18800));
    }

    void StartScene(Player* stabber) override
    {
        atPool = false;
        me->GetMotionMaster()->Clear();
        me->SetControlled(true, UNIT_STATE_ROOT);
        Talk(SAY_GORLOP_GONNA_FALL, stabber->GetGUID());
        scheduler
            .Schedule(Milliseconds(2000), [this](TaskContext /*context*/)
            {
                me->SetControlled(false, UNIT_STATE_ROOT);
                Position pos = me->GetNearPosition(3.0f, 0.0f);
                me->GetMotionMaster()->MoveJump(pos, 6.0f, 6.0f, POINT_MARK_FALL);
            })
            .Schedule(Milliseconds(6000), [this](TaskContext /*context*/)
            {
                CreditAndDie(); // the landing did not report
            });
    }

    void UpdateAI(uint32 diff) override
    {
        scheduler.Update(diff);

        if (inScene || !UpdateVictim())
            return;

        events.Update(diff);

        if (me->HasUnitState(UNIT_STATE_CASTING))
            return;

        while (uint32 eventId = events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_GORLOP_GROUND_SMASH:
                    DoCast(me, SPELL_GORLOP_GROUND_SMASH);
                    events.ScheduleEvent(EVENT_GORLOP_GROUND_SMASH, urand(18900, 23400));
                    break;
                case EVENT_GORLOP_KNOCK_AWAY:
                    DoCastVictim(SPELL_GORLOP_KNOCK_AWAY);
                    events.ScheduleEvent(EVENT_GORLOP_KNOCK_AWAY, urand(38600, 44300));
                    break;
                case EVENT_GORLOP_THRASH:
                    DoCast(me, SPELL_GORLOP_THRASH);
                    events.ScheduleEvent(EVENT_GORLOP_THRASH, urand(7300, 12100));
                    break;
                default:
                    break;
            }
        }

        DoMeleeAttackIfReady();
    }
};

// 89447 Razor-Sharp Scorpid Barb: only on a mark that is ready for its scene ("Invalid target" otherwise, as retail on Gorlop).
// Legion's source-13 target conditions (the three entries) stay; this adds the readiness.
class spell_burning_steppes_scorpid_barb : public SpellScript
{
    PrepareSpellScript(spell_burning_steppes_scorpid_barb);

    SpellCastResult CheckTarget()
    {
        Creature* target = GetExplTargetUnit() ? GetExplTargetUnit()->ToCreature() : nullptr;
        if (!target || !target->IsAlive())
            return SPELL_FAILED_BAD_TARGETS;

        switch (target->GetEntry())
        {
            case NPC_GORLOP:
            case NPC_WORGMISTRESS_OTHANA:
            case NPC_VOODOOIST_TIMAN:
                break;
            default:
                return SPELL_FAILED_BAD_TARGETS;
        }

        if (!target->IsAIEnabled || !target->AI()->GetData(DATA_BARB_READY))
            return SPELL_FAILED_BAD_TARGETS;

        return SPELL_CAST_OK;
    }

    void Register() override
    {
        OnCheckCast += SpellCheckCastFn(spell_burning_steppes_scorpid_barb::CheckTarget);
    }
};

/* Unmask 89596 (I Am the Law and I Am the Lash 28278 / 28439, Abuse of Power 28279 / 28440; designed with the Black Tooth Hovel).
   Cast by a Blackrock troop on the disguised player who cudgeled it (the troops' SmartAI of 2026_11_27_30: Blackrock Soldier 7025,
   Smolderthorn Assassin 48119, Firegut Flamespeaker 48121 on a "notice" roll, Blackrock Sergeant 48201 on his first hit; target =
   the invoker). An 8 s channel; its aura's one periodic dummy tick (amplitude = duration, 7.3.5 DB2) is the end of the channel.
   Nothing scripted it in Legion, so nobody was ever unmasked.
   What the player sees (28278 2011-04-27 [+18], 2010-12-03 [+5], 2011-01-30 [+2], 2013-05-07 [+6]; wiki 28278): at once a raid-boss
   whisper "You've been spotted! Club your target to death before you are unmasked!" (48432) and the Unmask buff counting down;
   killing the troop in time, breaking its channel or right-clicking the buff (core c5c9effe, coder K) and nothing happens - the
   troop "just stands there"; otherwise the player casts Unmask Effect 89594 on himself (removes 89261, and through the
   spell_linked_spell rows of 2026_11_27_14 the race aura and its forced reaction), gets "You've been unmasked! Get to safety, then
   put your disguise back on!" (48433) and the troop and every Blackrock within 10 yd attack.
   Removal modes in Legion (coder K, [V] Unit.cpp / Spell.cpp): troop dies, troop interrupted, player right-clicks -> CANCEL; player
   out of range -> DEFAULT; player dies -> DEATH; channel completes -> EXPIRE. So the unmask fires on the tick or on removal by
   EXPIRE only, whichever comes first, once, and only while the troop lives.
   Ours (MoP's): the whispers as raid-boss whispers from the troop, sent only to a player who wears the disguise (an undisguised
   target is ignored); the attack and the 10 yd call for help.
   The troop does not regenerate health while it channels Unmask on a disguised player: a cudgeled troop stays friendly and out of
   combat (the cudgel has NO_THREAT and the player is forced friendly), and Legion heals an out-of-combat creature by max/1.2 every
   5 s (Creature::RegenerateHealth): without the hold a spotted troop could not be clubbed to death in time (four quick hits kill it,
   wiki 28278 / 28279; 28440 2010-12-06). Regeneration comes back (the template's value) when the aura ends, however it ends; and,
   because that restore finds the troop through the aura's caster (a player who changes map inside the 8 s takes the aura with
   him), the troop also restores it itself 9 s after the hold began, or later while it still channels Unmask. */
enum Unmask
{
    SPELL_BLACKROCK_DISGUISE        = 89261,
    SPELL_UNMASK                    = 89596,
    SPELL_UNMASK_EFFECT             = 89594,
    BCT_YOU_HAVE_BEEN_SPOTTED       = 48432,
    BCT_YOU_HAVE_BEEN_UNMASKED      = 48433,
};

// A raid-boss whisper of a broadcast text from `speaker` to one player (Creature::Whisper takes a trinity_string id in Legion)
static void BossWhisperBroadcastText(Unit* speaker, uint32 broadcastTextId, Player* player)
{
    if (!player->GetSession())
        return;

    BroadcastTextEntry const* broadcastText = sBroadcastTextStore.LookupEntry(broadcastTextId);
    if (!broadcastText)
        return;

    LocaleConstant locale = player->GetSession()->GetSessionDbLocaleIndex();
    WorldPackets::Chat::Chat chat;
    chat.Initialize(CHAT_MSG_RAID_BOSS_WHISPER, LANG_UNIVERSAL, speaker, player,
        DB2Manager::GetBroadcastTextValue(broadcastText, locale, speaker->getGender()), 0, "", locale);
    player->SendDirectMessage(chat.Write());
}

// The cudgel's regeneration hold (spell_burning_steppes_blackrock_cudgel below): per troop, the time of its latest hit and the
// creature object holding it. The entry lives exactly as long as the troop's watcher event: the watcher erases it when the hold
// ends, and also when the event is aborted (an evade's KillAllEvents, the creature's removal), so no entry outlives its watcher.
// The troops stand on map 0, so only that map's update thread touches it. The Unmask restores below leave a running cudgel hold
// alone.
struct CudgelRegenHoldState
{
    uint32 LastHitAt = 0;
    Creature const* Troop = nullptr;
};
static std::unordered_map<ObjectGuid, CudgelRegenHoldState> CudgelRegenHolds;

static bool HasCudgelRegenHold(Creature const* troop)
{
    auto itr = CudgelRegenHolds.find(troop->GetGUID());
    return itr != CudgelRegenHolds.end() && itr->second.Troop == troop;
}

// The troop's own backstop for the regeneration hold: restore the template's value once it no longer channels Unmask
class UnmaskRegenBackstop : public BasicEvent
{
public:
    explicit UnmaskRegenBackstop(Creature* troop) : _troop(troop) { }

    bool Execute(uint64 /*eventTime*/, uint32 /*diff*/) override
    {
        Spell* channel = _troop->GetCurrentSpell(CURRENT_CHANNELED_SPELL);
        if (channel && channel->GetSpellInfo()->Id == SPELL_UNMASK)
        {
            _troop->m_Events.AddEvent(new UnmaskRegenBackstop(_troop), _troop->m_Events.CalculateTime(1000));
            return true;
        }
        if (!HasCudgelRegenHold(_troop))
            _troop->setRegeneratingHealth(_troop->GetCreatureTemplate()->RegenHealth);
        return true;
    }

private:
    Creature* _troop;
};

// 89596 Unmask
class spell_burning_steppes_unmask : public AuraScript
{
    PrepareAuraScript(spell_burning_steppes_unmask);

    bool unmasked = false;
    bool regenHeld = false;

    void AfterApply(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        Player* player = GetTarget()->ToPlayer();
        Unit* caster = GetCaster();
        if (!player || !caster || !player->HasAura(SPELL_BLACKROCK_DISGUISE))
            return;

        BossWhisperBroadcastText(caster, BCT_YOU_HAVE_BEEN_SPOTTED, player);

        // Out of combat it would heal back almost fully every 5 s: the player could not club it to death before the unmask
        if (Creature* troop = caster->ToCreature())
        {
            troop->setRegeneratingHealth(false);
            regenHeld = true;
            troop->m_Events.AddEvent(new UnmaskRegenBackstop(troop), troop->m_Events.CalculateTime(9000));
        }
    }

    void RestoreRegen()
    {
        if (!regenHeld)
            return;
        regenHeld = false;

        if (Creature* troop = GetCaster() ? GetCaster()->ToCreature() : nullptr)
            if (!HasCudgelRegenHold(troop))
                troop->setRegeneratingHealth(troop->GetCreatureTemplate()->RegenHealth);
    }

    void DoUnmask()
    {
        if (unmasked)
            return;
        unmasked = true;

        Player* player = GetTarget()->ToPlayer();
        Creature* troop = GetCaster() ? GetCaster()->ToCreature() : nullptr;
        // A dead troop (its death removes the aura by CANCEL anyway) unmasks nobody; nor does anything happen to an undisguised
        // or dead player
        if (!player || !player->IsAlive() || !player->HasAura(SPELL_BLACKROCK_DISGUISE) || !troop || !troop->IsAlive())
            return;

        // Unmask Effect's REMOVE_AURA runs 10 ms later (Spell::EffectRemoveAura delays it), so the disguise would still force the
        // troop friendly when it is told to attack: take it off now (the links of 2026_11_27_14 take the race aura and its forced
        // reaction with it), then cast the effect for its visual (its own removal finds nothing left)
        player->RemoveAurasDueToSpell(SPELL_BLACKROCK_DISGUISE);
        player->CastSpell(player, SPELL_UNMASK_EFFECT, true);
        TC_LOG_DEBUG("scripts", "Burning Steppes: player %u unmasked by %s", uint32(player->GetGUID().GetCounter()), troop->GetName());

        BossWhisperBroadcastText(troop, BCT_YOU_HAVE_BEEN_UNMASKED, player);
        if (troop->IsAIEnabled && troop->IsValidAttackTarget(player))
        {
            troop->AI()->AttackStart(player);
            troop->CallForHelp(10.0f);
        }
    }

    void HandleTick(AuraEffect const* /*aurEff*/)
    {
        DoUnmask();
    }

    void AfterRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        if (GetTargetApplication()->GetRemoveMode() == AURA_REMOVE_BY_EXPIRE)
            DoUnmask();

        RestoreRegen();
    }

    void Register() override
    {
        AfterEffectApply += AuraEffectApplyFn(spell_burning_steppes_unmask::AfterApply, EFFECT_0, SPELL_AURA_PERIODIC_DUMMY, AURA_EFFECT_HANDLE_REAL);
        OnEffectPeriodic += AuraEffectPeriodicFn(spell_burning_steppes_unmask::HandleTick, EFFECT_0, SPELL_AURA_PERIODIC_DUMMY);
        AfterEffectRemove += AuraEffectRemoveFn(spell_burning_steppes_unmask::AfterRemove, EFFECT_0, SPELL_AURA_PERIODIC_DUMMY, AURA_EFFECT_HANDLE_REAL);
    }
};

// 89594 Unmask Effect: eff0 removes 89261; eff1 SCRIPT_EFFECT has nothing left to do (the race aura goes by spell_linked_spell)
class spell_burning_steppes_unmask_effect : public SpellScript
{
    PrepareSpellScript(spell_burning_steppes_unmask_effect);

    void HandleScript(SpellEffIndex effIndex)
    {
        PreventHitDefaultEffect(effIndex);
    }

    void Register() override
    {
        OnEffectHitTarget += SpellEffectFn(spell_burning_steppes_unmask_effect::HandleScript, EFFECT_1, SPELL_EFFECT_SCRIPT_EFFECT);
    }
};

/* 89562 Blackrock Cudgel of Discipline (item 63390; I Am the Law and I Am the Lash 28278 / 28439, Abuse of Power 28279 / 28440).
   7.3.5 DB2: eff0 DAMAGE_FROM_MAX_HEALTH_PCT 25 on TARGET_UNIT_TARGET_ANY, eff1 TRIGGER_SPELL 89568 (untargeted: LAUNCH mode), and
   89568 = KILL_CREDIT 48195 on the caster + a 30 s exclude aura on the target. In Legion that meant: any unit (players too) could
   be clubbed for a quarter of its health and gave a group credit once per unit per 30 s (Legion's effect 90 credits the group,
   SpellEffects.cpp KillCredit), and the quarter went through the damage variance and the troop's armor (physical school), so a
   troop needed more than four hits and Legion's out-of-combat regeneration healed it back between them.
   What the player sees now (wiki 28278 "a quarter of the target's health, and does not have a cooldown"; comments 2010-11-24
   [+15], 2010-12-23 [+7], 2010-12-29 [+6], 28279 2011-02-06 [+7]): every hit on a Fields of Honor troop (Blackrock Soldier 7025,
   Smolderthorn Assassin 48119, Firegut Flamespeaker 48121, Blackrock Sergeant 48201) counts once for "Blackrock minions
   cudgeled", the same troop again and again, sergeants included, and takes exactly a quarter of its health: four hits kill it at
   any player level.
   Ours (MoP's): the target list (16 Blackrock entries, LoA's; neither TDB nor 7.3.5 restricts the spell), the rounding up, the
   personal credit per hit (the hitter only, not his group: as TrinityCore's personal KILL_CREDIT).
   Adapted: the quarter is dealt here with Unit::DealDamage (the normal path applies the variance and armor in
   CalculateSpellDamageTaken after the script hooks, and Legion has no spell_custom_attribute table); DealDamage divides by the
   troop's health multiplier for the hitter and works on the health the hitter sees (GetHealth(Unit*) / ModifyHealth: the troop's
   health scaled to the hitter's level, 40-60), so the quarter is taken of GetMaxHealth(hitter), as Legion's own
   EffectDamageFromMaxHealthPCT does, times that multiplier, rounded up. Loot recipient, kill path and NO_THREAT are DealDamage's
   own, unchanged. The SmartAI hit / notice / Unmask rows (2026_11_27_30) still see the hit: AI SpellHit runs after the effects
   (gated on ALIVE, so a corpse says nothing).
   The cudgel starts no combat (NO_THREAT, the troop is friendly to the disguised hitter), and Legion heals an out-of-combat
   creature by max/1.2 on a fixed 5 s tick (Creature::RegenerateHealth) that no hit resets: a tick in the middle of a four-hit
   series refilled the troop. So each surviving out-of-combat troop stops regenerating until 6 s after the last hit (ours), and
   not while it channels Unmask (whose own restores leave the cudgel's hold alone). The hold ends at once when the troop enters
   combat, evades or dies: an evading creature with regeneration off keeps its low health (the spawn's curhealth path), so a troop
   unmasking the player and then evading must get its regeneration back. */
enum BlackrockCudgel
{
    NPC_BLACKROCK_MINION_CREDIT     = 48195,
    CUDGEL_REGEN_HOLD_MS            = 6000,
};

// One watcher per held troop, every half second: the hold ends 6 s after the latest hit (not while the troop channels Unmask),
// or at once when the troop enters combat, evades or dies.
class CudgelRegenHold : public BasicEvent
{
public:
    explicit CudgelRegenHold(Creature* troop) : _troop(troop) { }

    bool Execute(uint64 /*eventTime*/, uint32 /*diff*/) override
    {
        auto itr = CudgelRegenHolds.find(_troop->GetGUID());
        if (itr == CudgelRegenHolds.end() || itr->second.Troop != _troop)
            return true;

        bool const over = !_troop->IsAlive() || _troop->isInCombat() || _troop->IsInEvadeMode();
        if (!over)
        {
            Spell* channel = _troop->GetCurrentSpell(CURRENT_CHANNELED_SPELL);
            bool const channelling = channel && channel->GetSpellInfo()->Id == SPELL_UNMASK;
            if (channelling || getMSTimeDiff(itr->second.LastHitAt, getMSTime()) < CUDGEL_REGEN_HOLD_MS)
            {
                _troop->m_Events.AddEvent(new CudgelRegenHold(_troop), _troop->m_Events.CalculateTime(500));
                return true;
            }
        }

        CudgelRegenHolds.erase(itr);
        _troop->setRegeneratingHealth(_troop->GetCreatureTemplate()->RegenHealth);
        return true;
    }

    // An evade (CreatureAI::EnterEvadeMode -> m_Events.KillAllEvents) or the creature's removal aborts the watcher without
    // Execute: end the hold here too, or the entry would keep regeneration off for good and block the next watcher
    void Abort(uint64 /*eventTime*/) override
    {
        auto itr = CudgelRegenHolds.find(_troop->GetGUID());
        if (itr == CudgelRegenHolds.end() || itr->second.Troop != _troop)
            return;

        CudgelRegenHolds.erase(itr);
        _troop->setRegeneratingHealth(_troop->GetCreatureTemplate()->RegenHealth);
    }

private:
    Creature* _troop;
};

static void HoldCudgelRegen(Creature* troop)
{
    bool const watched = HasCudgelRegenHold(troop);
    CudgelRegenHoldState& state = CudgelRegenHolds[troop->GetGUID()];
    state.Troop = troop;
    state.LastHitAt = getMSTime();
    troop->setRegeneratingHealth(false);
    if (!watched)
        troop->m_Events.AddEvent(new CudgelRegenHold(troop), troop->m_Events.CalculateTime(500));
}

static bool IsCudgelTarget(uint32 entry)
{
    switch (entry)
    {
        case 7025: case 7026: case 7027: case 7028: case 7033: case 7034: case 7035: case 47782:
        case 48118: case 48119: case 48120: case 48121: case 48201: case 48413: case 48414: case 48432:
            return true;
        default:
            return false;
    }
}

static bool IsFieldsOfHonorTroop(uint32 entry)
{
    return entry == 7025 || entry == 48119 || entry == 48121 || entry == 48201;
}

class spell_burning_steppes_blackrock_cudgel : public SpellScript
{
    PrepareSpellScript(spell_burning_steppes_blackrock_cudgel);

    SpellCastResult CheckTarget()
    {
        Unit* target = GetExplTargetUnit();
        if (!target || !target->IsCreature() || !IsCudgelTarget(target->GetEntry()))
            return SPELL_FAILED_BAD_TARGETS;
        return SPELL_CAST_OK;
    }

    // eff1 TRIGGER_SPELL 89568: the DBC's own once-per-30-s group credit; the credit is given per hit below instead
    void PreventTrigger(SpellEffIndex effIndex)
    {
        PreventHitDefaultEffect(effIndex);
    }

    void HandleDamage(SpellEffIndex effIndex)
    {
        PreventHitDefaultEffect(effIndex);

        Unit* caster = GetCaster();
        Unit* target = GetHitUnit();
        if (!caster || !target || !target->IsAlive())
            return;

        if (Player* player = caster->ToPlayer())
            if (IsFieldsOfHonorTroop(target->GetEntry()))
                player->KilledMonsterCredit(NPC_BLACKROCK_MINION_CREDIT);

        uint64 pct = uint64(std::max(GetEffectValue(), 0));
        uint64 quarter = (uint64(target->GetMaxHealth()) * pct + 99) / 100;         // of the real health: DealDamage divides by the multiplier below
        double dealt = std::ceil(double(quarter) * double(target->GetHealthMultiplierForTarget(caster))) + 1.0; // +1: DealDamage truncates after its division
        uint32 damage = uint32(std::min<double>(dealt, double(std::numeric_limits<uint32>::max())));

        caster->SendSpellNonMeleeDamageLog(target, GetSpellInfo()->Id, damage, SPELL_SCHOOL_MASK_NORMAL, 0, 0, true, 0, GetSpell()->m_SpellVisual);
        caster->DealDamage(target, damage, nullptr, SPELL_DIRECT_DAMAGE, SPELL_SCHOOL_MASK_NORMAL, GetSpellInfo(), false);

        if (Creature* troop = target->ToCreature())
            if (troop->IsAlive() && !troop->isInCombat())
                HoldCudgelRegen(troop);
    }

    void Register() override
    {
        OnCheckCast += SpellCheckCastFn(spell_burning_steppes_blackrock_cudgel::CheckTarget);
        OnEffectLaunch += SpellEffectFn(spell_burning_steppes_blackrock_cudgel::PreventTrigger, EFFECT_1, SPELL_EFFECT_TRIGGER_SPELL);
        OnEffectLaunchTarget += SpellEffectFn(spell_burning_steppes_blackrock_cudgel::PreventTrigger, EFFECT_1, SPELL_EFFECT_TRIGGER_SPELL);
        OnEffectHitTarget += SpellEffectFn(spell_burning_steppes_blackrock_cudgel::HandleDamage, EFFECT_0, SPELL_EFFECT_DAMAGE_FROM_MAX_HEALTH_PCT);
    }
};

/* The cudgel (63390) is the StartItem of I Am the Law / I Am the Lash (28278 / 28439) and of Abuse of Power (28279 / 28440), which
   the player runs at the same time (Abuse of Power comes by radio on accepting the other). Legion destroys a quest's StartItem at
   its hand-in (Player::RewardQuest -> TakeQuestSourceItem, Player.cpp:19480) and on abandon (QuestHandler.cpp:584 and 603), so
   handing Abuse of Power in from the log first took the cudgel I Am the Law still needs (and the other way round). The sources
   use one cudgel for both (wiki 28278 / 28279: the same "Blackrock Cudgel of Discipline" clubs soldiers and sergeants; MoP's
   RewardQuest keeps start items). So when one of the pair is handed in or abandoned while the other is still in the log, the
   cudgel comes back (only if none is held). Abandon destroys it twice around OnQuestAbandon, so the give-back waits 100 ms.
   SpecialFlags 0x10 (NOT_REMOVE_SOURCE) is not used: it also reads as IsMonthly(), which changes the auto-complete hand-in path
   of 28279 / 28440 (Player.cpp:18684-18686), and does nothing on abandon. Ours: the mechanism. */
enum CudgelQuests
{
    ITEM_BLACKROCK_CUDGEL           = 63390,
};

static uint32 CudgelPartnerQuest(uint32 questId)
{
    switch (questId)
    {
        case 28278: return 28279;
        case 28279: return 28278;
        case 28439: return 28440;
        case 28440: return 28439;
        default:    return 0;
    }
}

static void ScheduleCudgelGiveBack(Player* player, uint32 questId)
{
    uint32 partner = CudgelPartnerQuest(questId);
    if (!partner)
        return;

    ObjectGuid guid = player->GetGUID();
    player->AddDelayedEvent(100, [guid, partner]() -> void
    {
        Player* player = ObjectAccessor::FindPlayer(guid);
        if (!player)
            return;

        QuestStatus status = player->GetQuestStatus(partner);
        if (status != QUEST_STATUS_INCOMPLETE && status != QUEST_STATUS_COMPLETE)
            return;
        if (player->HasItemCount(ITEM_BLACKROCK_CUDGEL, 1, true))
            return;

        ItemPosCountVec dest;
        if (player->CanStoreNewItem(NULL_BAG, NULL_SLOT, dest, ITEM_BLACKROCK_CUDGEL, 1) == EQUIP_ERR_OK)
            player->AddItem(ITEM_BLACKROCK_CUDGEL, 1);
        else
            player->SendEquipError(EQUIP_ERR_INV_FULL, nullptr, nullptr, ITEM_BLACKROCK_CUDGEL);
    });
}

class player_burning_steppes_cudgel_kept : public PlayerScript
{
public:
    player_burning_steppes_cudgel_kept() : PlayerScript("player_burning_steppes_cudgel_kept") { }

    void OnQuestReward(Player* player, Quest const* quest) override
    {
        ScheduleCudgelGiveBack(player, quest->GetQuestId());
    }

    void OnQuestAbandon(Player* player, Quest const* quest) override
    {
        ScheduleCudgelGiveBack(player, quest->GetQuestId());
    }
};

void AddSC_burning_steppes_hovel()
{
    RegisterGameObjectAI(go_burning_steppes_tailors_table);
    new npc_burning_steppes_thelaron_direneedle();
    RegisterGameObjectAI(go_burning_steppes_blackrock_boots);
    RegisterCreatureAI(npc_burning_steppes_voodooist_timan);
    RegisterCreatureAI(npc_burning_steppes_worgmistress_othana);
    RegisterCreatureAI(npc_burning_steppes_gorlop);
    RegisterSpellScript(spell_burning_steppes_scorpid_barb);
    RegisterAuraScript(spell_burning_steppes_unmask);
    RegisterSpellScript(spell_burning_steppes_unmask_effect);
    RegisterSpellScript(spell_burning_steppes_blackrock_cudgel);
    new player_burning_steppes_cudgel_kept();
}
