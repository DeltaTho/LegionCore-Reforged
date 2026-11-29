-- Durotar, Valley of Trials: Hana'zua offers Sarkoth without Canaga's breadcrumb, and sits up to send the player off.
-- Sarkoth (25129): 25128 Hana'zua had NextQuestID 25129, which this core turns into "25129 needs 25128 rewarded"
-- (QuestData.cpp LoadQuests: NextQuestID -> prevQuests of the target; Player::SatisfyQuestPreviousQuest), and 25129 had
-- PrevQuestID 25128 itself: a player who walked to Hana'zua without talking to Canaga was offered nothing.
-- Sourced: both TDBs (4.4.2, 12.1) make 25128 a breadcrumb (BreadcrumbForQuestId 25129) and give 25129 no prerequisite;
-- Wowhead 25129 2013-02-02 "available even if you haven't done the previous quest ... available to Horde level 1".
-- Unchanged: 25128 RewardNextQuest 25129 (the hand-in still offers Sarkoth; SatisfyQuestNextChain closes the breadcrumb once
-- Sarkoth is taken), 25130 Back to the Den still needs 25129 (PrevQuestID 25129, 25129 NextQuestID 25130).
UPDATE `quest_template_addon` SET `NextQuestID` = 0 WHERE `ID` = 25128;
UPDATE `quest_template_addon` SET `PrevQuestID` = 0 WHERE `ID` = 25129;

-- Hana'zua (3287) lies wounded; on the Sarkoth hand-in he sits up, faces the player, kneels, says "Go swiftly, $n. My fate is
-- in your hands." (bct 1341) and lies down again a minute later. His SmartAI waited for the reward of 790, the pre-Cataclysm
-- Sarkoth (disabled, no starter), so none of it ever ran. Same rows otherwise (SMART_EVENT_REWARD_QUEST 20, same number in
-- Legion). Overwrites Legion's smart_scripts 3287 id 0 event_param1 790.
UPDATE `smart_scripts` SET `event_param1` = 25129, `comment` = 'Hana''zua - On Quest ''Sarkoth'' Rewarded - Remove Bytes 1 Dead'
WHERE `entryorguid` = 3287 AND `source_type` = 0 AND `id` = 0;
