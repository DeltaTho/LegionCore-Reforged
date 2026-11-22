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

// Burning Steppes: Morgan's Vigil and Flame Crest (the radio quests, commander lines, the Bogpaddle Bullet).
//
// Research: internal notes D-morgan-s-vigil-and-flame-crest-quests-de.md (event briefs D-E1, D-E2) and
// plan.md section D. The behaviour is MoP's (MoP 5.4.8 32aa07cf radio spells, 9bc2b360 lines, db13de2a the rocket), translated
// to Legion's quest, AI and vehicle code. What is sourced and what is ours is said at each script.

#include "ScriptMgr.h"
#include "ScriptedCreature.h"
#include "CombatAI.h"
#include "Player.h"
#include "QuestData.h"
#include "WorldSession.h"

// ---------------------------------------------------------------------------------------------------------------------------
// The radio quests: Placing the Pawns, Locked and Loaded, Abuse of Power
// ---------------------------------------------------------------------------------------------------------------------------

namespace
{
    // What the player sees (sourced: wiki start=Automatic on 28326 / 28449 / 28327 / 28453, PortraitGiver Troteman 33272 /
    // Eitrigg 36191 in the TDBs; Abuse of Power "radioed in" on accepting I Am the Law / the Lash, Wowhead 28440 2010-11-26
    // [+11]): once the last quest of a set is handed in, the next quest is put in his log by itself, wherever he is, without a
    // window or sound (Wowhead 28453 2011-05-26 [+1]: "accepted without text or sound ... good that you can see the questionmark
    // on the map"). Retail did this with server-side QUEST_START spells (89848, 90404, 90372, 90500)
    // that do not exist in the 7.3.5 data, and Legion has no server-side spell store: a PlayerScript does it.
    //
    // Ours: the one-second delay (RewardQuest and the accept handlers are still running when the hooks are called; the add
    // waits until they are done), and no retry at login: a player whose log was full at the hand-in, or who abandoned the quest, takes it from Colonel
    // Troteman / Eitrigg, who offer both camp radio quests (2026_11_27_38). Abuse of Power has its Chiselgrip starters.
    struct RadioLink
    {
        uint32 Trigger;
        uint32 Next;
    };

    // On the reward of any quest of a set; the next quest's prerequisites (2026_11_27_38) make it wait for the whole set
    RadioLink const RadioOnReward[] =
    {
        { 28314, 28326 }, { 28315, 28326 }, { 28316, 28326 },   // Blood Tour group (A) -> Placing the Pawns
        { 28446, 28449 }, { 28447, 28449 }, { 28448, 28449 },   // Blood Tour group (H) -> Placing the Pawns
        { 28317, 28327 }, { 28318, 28327 }, { 28319, 28327 },   // the deliveries (A) -> Locked and Loaded
        { 28450, 28453 }, { 28451, 28453 }, { 28452, 28453 },   // the deliveries (H) -> Locked and Loaded
    };

    // On accepting I Am the Law / I Am the Lash (Abuse of Power's own gate is scope C's: "in the log or done", 2026_11_27_29)
    RadioLink const RadioOnAccept[] =
    {
        { 28278, 28279 },   // I Am the Law and I Am the Lash (A) -> Abuse of Power
        { 28439, 28440 },   // I Am the Law and I Am the Lash (H) -> Abuse of Power
    };

    uint32 const RadioDelay = 1000;

    // The quest is added only if the player could take it from an NPC now (prerequisites, conditions, race, level) and has room
    // for it (CanAddQuest tells him when the log is full). Added silently, as retail (no quest window: SmartAI OFFER_QUEST
    // directAdd would open one for an AUTO_ACCEPT quest). Placing the Pawns and Locked and Loaded have no objectives, so
    // AddQuestAndCheckCompletion completes them at once; Abuse of Power has its kill objective and is handed in from the log.
    void TryRadioQuest(Player* player, uint32 questId)
    {
        if (!player->IsInWorld() || player->GetSession()->PlayerLogout())
            return;

        Quest const* quest = sQuestDataStore->GetQuestTemplate(questId);
        if (!quest || player->GetQuestStatus(questId) != QUEST_STATUS_NONE)
            return;

        if (!player->CanTakeQuest(quest, false) || !player->CanAddQuest(quest, true))
            return;

        player->AddQuestAndCheckCompletion(quest, nullptr);
    }

    // The event lives on the player (Unit::m_Functions): it dies with him at logout, so the captured pointer cannot dangle
    void ScheduleRadioQuest(Player* player, uint32 questId)
    {
        player->AddDelayedEvent(RadioDelay, [player, questId]() -> void
        {
            TryRadioQuest(player, questId);
        });
    }
}

// Legion's paths (each read in this tree):
// - OnQuestReward: Player::RewardQuest puts the quest in m_RewardedQuests, then SendQuestReward calls
//   ScriptMgr::OnPlayerQuestReward, for every hand-in (at an NPC, an object, or from the log).
// - OnQuestAccept(player, quest) runs at the end of Player::AddQuestAndCheckCompletion, but only when the accept has a giver:
//   at an NPC, an object, an item, the auto-accepted follow-up of HandleQuestGiverChooseReward, and a party-shared accept
//   (HandleQuestGiverAcceptQuest with the sharer as the giver). It is NOT called for a giver-less add (HandleQuestConfirmAccept
//   of a QUEST_FLAGS_PARTY_ACCEPT quest, SmartAI OFFER_QUEST directAdd, this script's own adds): I Am the Law / the Lash have
//   neither the flag nor such a starter (Flags 0x300008; starter General Thorg'izog 48133), so every way to take them is covered.
class player_bs_vigil_crest_radio : public PlayerScript
{
public:
    player_bs_vigil_crest_radio() : PlayerScript("player_bs_vigil_crest_radio") { }

    void OnQuestReward(Player* player, Quest const* quest) override
    {
        for (RadioLink const& link : RadioOnReward)
            if (link.Trigger == quest->GetQuestId())
                ScheduleRadioQuest(player, link.Next);
    }

    void OnQuestAccept(Player* player, Quest const* quest) override
    {
        for (RadioLink const& link : RadioOnAccept)
            if (link.Trigger == quest->GetQuestId())
                ScheduleRadioQuest(player, link.Next);
    }
};

// ---------------------------------------------------------------------------------------------------------------------------
// The Blackrock commanders: the delivery lines and Thorg'izog's aggro yell
// ---------------------------------------------------------------------------------------------------------------------------

enum BlackrockCommanders
{
    NPC_GENERAL_THORGIZOG           = 48316,

    TALK_COMMANDER_DELIVERY         = 0,    // 48316 BT 48784 (yell), 48314 BT 48785, 48312 BT 48786
    TALK_THORGIZOG_AGGRO            = 5,    // BT 50368 "Lok-Narash! To battle!"; not group 1 (AggressorAI's 1-in-4 combat group)
};

uint32 const DeliveryQuests[] = { 28317, 28318, 28319, 28450, 28451, 28452 };

// 48312 High Warlock Xi'lun, 48314 Dragon-Lord Neeralak, 48316 General Thorg'izog (the deliveries' enders, Glory Amidst Chaos'
// targets)
// What the player sees (sourced: the delivery lines on the wiki pages and BT 48784-48786; the yell, Wowhead 28321 2012-04-13):
// the commander he hands a delivery to speaks its line to him (Thorg'izog yells it); Thorg'izog yells "Lok-Narash! To battle!"
// whenever he is pulled. They fight as Legion's generic AI makes them (AggressorAI: their 7.x creature_template_spell lists,
// Demon Armor, the felhunter, the 1-in-4 combat text group 1, which they have none of): a script without that base, or SmartAI,
// would drop their abilities. Ours: the yell on every pull (MoP's SmartAI did the same; a named NPC's line).
// Walk: engage = the base's EnterCombat after the yell; evade, death, respawn = the base's (this AI keeps no state); the hand-in
// is CreatureAI::OnQuestReward, which Player::SendQuestReward calls on the giver's AI for every reward at a creature.
struct npc_bs_blackrock_commander : public AggressorAI
{
    explicit npc_bs_blackrock_commander(Creature* creature) : AggressorAI(creature) { }

    void EnterCombat(Unit* who) override
    {
        if (me->GetEntry() == NPC_GENERAL_THORGIZOG)
            Talk(TALK_THORGIZOG_AGGRO, who ? who->GetGUID() : ObjectGuid::Empty);

        AggressorAI::EnterCombat(who);
    }

    void OnQuestReward(Player* player, Quest const* quest) override
    {
        for (uint32 questId : DeliveryQuests)
            if (quest->GetQuestId() == questId)
            {
                Talk(TALK_COMMANDER_DELIVERY, player->GetGUID());
                return;
            }
    }
};

void AddSC_burning_steppes_vigil()
{
    new player_bs_vigil_crest_radio();
    RegisterCreatureAI(npc_bs_blackrock_commander);
}
