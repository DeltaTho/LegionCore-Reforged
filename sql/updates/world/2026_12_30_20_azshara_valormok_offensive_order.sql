-- Azshara (Legion port, scope C3): the Valormok offensive and the two Bilgewater capstones are offered in order.
-- 24430 does not wait for 24433: line 500 puts 24433 after 24430 (7.3.5); MoP's Cata-era reading is in internal notes gating-points.tsv.
-- MoP (2026_12_16_60), (2026_12_16_83), (24463's PrevQuestID).
-- Legion: PrevQuestID 0 on all of them, no source-19 rows (read 2026-12-08). 7.3.5 QuestLineXQuest line 500 lists them in this
-- order: 14391 (73) .. 24467 (76), 14392 (77), 24497 (78), 14462, 14464, 14475, 14476, 14477, 24430 (84), 24434, 24433, 24439 (87).
-- Sources as on MoP: Wowhead 24439 2010-12-27 Siatia [+17] and replies, wiki infoboxes, 24439's reward text for 24463.
-- Not here: 24497 <- 24449 + 14392 and 14462 <- 24497 are in F2's 2026_12_30_65 (same model); 24463's three conditions
-- against 13866 / 13612 / 28493 name Ashenvale quests and belong to Ashenvale's port.
-- Needs 2026_12_30_27 in the same build: 24430 waits for Push the Button! 14477.
UPDATE `quest_template_addon` SET `PrevQuestID` = 24497 WHERE `ID` IN (24433, 24434) AND `PrevQuestID` = 0;
UPDATE `quest_template_addon` SET `PrevQuestID` = 14477 WHERE `ID` = 24430 AND `PrevQuestID` = 0;
UPDATE `quest_template_addon` SET `PrevQuestID` = 24430 WHERE `ID` = 24439 AND `PrevQuestID` = 0;
UPDATE `quest_template_addon` SET `PrevQuestID` = 24439 WHERE `ID` = 24463 AND `PrevQuestID` = 0;
UPDATE `quest_template_addon` SET `PrevQuestID` = 14388 WHERE `ID` = 24458 AND `PrevQuestID` = 0;
UPDATE `quest_template_addon` SET `PrevQuestID` = 14391 WHERE `ID` = 24467 AND `PrevQuestID` = 0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 19 AND `SourceGroup` = 0 AND `SourceEntry` IN (24430, 24439);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(19,0,24430,0,0,8,0,14462,0,0,0,0,'','Blacken the Skies requires Where''s My Head?'),
(19,0,24439,0,0,8,0,24434,0,0,0,0,'','The Conquest of Azshara requires Commando Drop');
