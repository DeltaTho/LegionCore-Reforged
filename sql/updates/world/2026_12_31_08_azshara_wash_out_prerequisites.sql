-- Azshara, 14345 Wash Out: only Ergll's three quests open it (14131, 14132 and 14324, ExclusiveGroup -14131).
-- 2026_12_29_43 cleared Wash Out's PrevQuestID 14133, but The Way to a Mage's Heart 14133 still pointed at it with
-- NextQuestID 14345, which QuestData.cpp:1161 puts into 14345's prevQuests. Player::SatisfyQuestPreviousQuest
-- (Player.cpp:20449-20454) accepts any rewarded positive prerequisite with ExclusiveGroup >= 0 on its own, so a character
-- with 14133 rewarded skipped the three. 14133 has no starter; no source has the link (TDB 4.4.2 and 12.1 have no
-- quest_template_addon row for 14133; it is MoP's and UWOW's).
UPDATE `quest_template_addon` SET `NextQuestID` = 0 WHERE `ID` = 14133 AND `NextQuestID` = 14345;
