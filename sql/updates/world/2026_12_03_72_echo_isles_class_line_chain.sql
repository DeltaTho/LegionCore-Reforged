-- Echo Isles class line: More Than Expected follows Proving Pit, as in 7.x, where the Arts quests are gone.
-- The Arts quests (Arts of a Warrior/Mage/Shaman/Druid/Rogue/Hunter/Warlock/Monk, Learnin' tha Word) were removed in patch 7.0.3
-- (warcraft.wiki.gg "Learnin' tha Word": "Patch 7.0.3 (2016-07-19): Removed."; TDB 12.1.0 Flags 0x4000 on all nine). Legion
-- already disables eight of them (UWOW base for 24752, 2026_11_22_12 for the rest) but kept the 5.x chain around them:
-- Proving Pit's RewardNextQuest still offered the disabled Arts quest, More Than Expected's PrevQuestID was the Arts quest, and
-- the warrior's A Rough Start (NextQuestID 24643) opened More Than Expected before Proving Pit.
-- Sourced (TDB 12.1.0, the post-7.0 chain; MoP 2026_12_08_01 for PrevQuestID): Proving Pit RewardNextQuest = More Than Expected,
-- More Than Expected PrevQuestID = Proving Pit, Arts and A Rough Start NextQuestID = 0. Learnin' tha Word joins the disabled set.
-- Left alone: Legion's Proving Pit NextQuestID = More Than Expected on eight classes (same gate as PrevQuestID).
UPDATE `quest_template_addon` SET `PrevQuestID` = 24642 WHERE `ID` = 24643;
UPDATE `quest_template_addon` SET `PrevQuestID` = 24754 WHERE `ID` = 24755;
UPDATE `quest_template_addon` SET `PrevQuestID` = 24762 WHERE `ID` = 24763;
UPDATE `quest_template_addon` SET `PrevQuestID` = 24768 WHERE `ID` = 24769;
UPDATE `quest_template_addon` SET `PrevQuestID` = 24774 WHERE `ID` = 24775;
UPDATE `quest_template_addon` SET `PrevQuestID` = 24780 WHERE `ID` = 24781;
UPDATE `quest_template_addon` SET `PrevQuestID` = 24786 WHERE `ID` = 24787;
UPDATE `quest_template_addon` SET `PrevQuestID` = 26276 WHERE `ID` = 26277;
UPDATE `quest_template_addon` SET `PrevQuestID` = 31161 WHERE `ID` = 31163;
UPDATE `quest_template_addon` SET `NextQuestID` = 0 WHERE `ID` IN (24640, 24752, 24760, 24766, 24772, 24778, 24784, 26274, 31162, 24641);
UPDATE `quest_template` SET `RewardNextQuest` = 24643 WHERE `ID` = 24642;
UPDATE `quest_template` SET `RewardNextQuest` = 24755 WHERE `ID` = 24754;
UPDATE `quest_template` SET `RewardNextQuest` = 24763 WHERE `ID` = 24762;
UPDATE `quest_template` SET `RewardNextQuest` = 24769 WHERE `ID` = 24768;
UPDATE `quest_template` SET `RewardNextQuest` = 24775 WHERE `ID` = 24774;
UPDATE `quest_template` SET `RewardNextQuest` = 24781 WHERE `ID` = 24780;
UPDATE `quest_template` SET `RewardNextQuest` = 24787 WHERE `ID` = 24786;
UPDATE `quest_template` SET `RewardNextQuest` = 26277 WHERE `ID` = 26276;
UPDATE `quest_template` SET `RewardNextQuest` = 31163 WHERE `ID` = 31161;
DELETE FROM `disables` WHERE `sourceType` = 1 AND `entry` = 24784;
INSERT INTO `disables` (`sourceType`, `entry`, `flags`, `params_0`, `params_1`, `comment`) VALUES
(1, 24784, 0, '', '', 'Quest removed in patch 7.0.3: Learnin'' tha Word (troll priest)');
