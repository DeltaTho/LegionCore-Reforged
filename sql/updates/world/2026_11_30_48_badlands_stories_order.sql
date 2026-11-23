-- Badlands, the storytellers' camp in the Scar: the three stories are offered in order, The Day that Deathwing Came 27713 ->
-- The Real Story 27714 -> What Really Happened 27715. Legion offered Lucien's and Martek's stories at once, before Theldurin's.
--
-- Sourced: the wiki infoboxes (27714 previous = 27713, 27715 previous = 27714), comment 2012-01-15 [+21] on 27715 "You MUST do
--   the other 2 quests in the chain first", the quest texts (each teller answers the one before), the turn-in lines (Lucien
--   speaks up at 27713's turn-in, Theldurin at 27714's). MoP 4a0967aa (Badlands ruling R2: enforced against both TDBs, which
--   have no link). Legion's addon rows for both quests exist with PrevQuestID 0; only that column changes.

INSERT IGNORE INTO `quest_template_addon` (`ID`) VALUES (27714), (27715);
UPDATE `quest_template_addon` SET `PrevQuestID` = 27713 WHERE `ID` = 27714;
UPDATE `quest_template_addon` SET `PrevQuestID` = 27714 WHERE `ID` = 27715;
