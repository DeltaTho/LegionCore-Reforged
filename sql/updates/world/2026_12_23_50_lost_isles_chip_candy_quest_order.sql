-- The Lost Isles: the Chip and Candy quests are split by gender, The Slave Pits waits for the Chip quest, and Final
-- Confrontation waits for Escape Velocity and one Candy quest (TDB 4.4.2/12.1 quest groups, MoP's conditions).
--
-- 1. The Slave Pits 25213 only after the Chip quest (port of MoP F8). Sourced: Wowhead 25213 comment 2011-01-29 [+3]
--    ("You must do the quest 'the fastest way to his heart' before you can get the slave pit"); wiki previous quests; the
--    25243 / 25244 texts ("since you 'dealt' with Chip"). Legion today: 25213 needs only 25207 (PrevQuestID).
--    Quest-accept conditions (Player::SatisfyQuestConditions; GetQuestDialogStatus also reads source 19, Player.cpp ~22084).
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 19 AND `SourceGroup` = 0 AND `SourceEntry` = 25213 AND `ConditionTypeOrReference` = 8;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(19,0,25213,0,0,8,0,25202,0,0,0,0,'','The Slave Pits - after The Fastest Way to His Heart (female)'),
(19,0,25213,0,1,8,0,25203,0,0,0,0,'','The Slave Pits - or after What Kind of Name is Chip, Anyway? (male)');

-- 2. Gender split (Legion-only: Legion has no condition, so every goblin is offered all four quests and must hand in
--    25214 + 25243 + 25244 for Final Confrontation). Sourced: Wowhead 25202 2010-12-08 [+5] "available to female characters
--    only", 25203 2010-12-08 [+27] "male characters only", 25243 [+11] male, 25244 [+14] female, 25202 2010-12-30 [+22] (the
--    four quests); MoP mop_world has the same rows. Female: 25202 (Chip's heart) then 25244 (slay Candy); male: 25203 (slay
--    Chip) then 25243 (Candy's heart). CONDITION_GENDER 20, value = Player::getGender() (0 male, 1 female).
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 19 AND `SourceGroup` = 0 AND `SourceEntry` IN (25202, 25203, 25243, 25244) AND `ConditionTypeOrReference` = 20;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(19,0,25202,0,0,20,0,1,0,0,0,0,'','The Fastest Way to His Heart - female characters only'),
(19,0,25203,0,0,20,0,0,0,0,0,0,'','What Kind of Name is Chip, Anyway? - male characters only'),
(19,0,25243,0,0,20,0,0,0,0,0,0,'','She Loves Me, She Loves Me NOT! - male characters only'),
(19,0,25244,0,0,20,0,1,0,0,0,0,'','What Kind of Name is Candy, Anyway? - female characters only');

-- 3. Final Confrontation 25251 after Escape Velocity and one Candy quest. Legion's group -25214 {25214, 25243, 25244} with
--    NextQuestID 25251 needs all three rewarded (SatisfyQuestPreviousQuest, Player.cpp ~20148): with the gender split nobody
--    could take 25251. TDB 4.4.2 + 12.1: 25243 / 25244 ExclusiveGroup 25243 (one of), NextQuestID 25251; 25214 no group and
--    no NextQuestID. 25214 is required by a quest-accept condition instead (port of MoP M3; wiki 25251 previous =
--    Escape Velocity, She Loves Me / What Kind of Name is Candy). 25251's own PrevQuestID 25244 stays (any-of with 25243).
UPDATE `quest_template_addon` SET `ExclusiveGroup` = 25243 WHERE `ID` IN (25243, 25244) AND `ExclusiveGroup` = -25214;
UPDATE `quest_template_addon` SET `ExclusiveGroup` = 0, `NextQuestID` = 0 WHERE `ID` = 25214 AND `ExclusiveGroup` = -25214 AND `NextQuestID` = 25251;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 19 AND `SourceGroup` = 0 AND `SourceEntry` = 25251 AND `ConditionTypeOrReference` = 8 AND `ConditionValue1` = 25214;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(19,0,25251,0,0,8,0,25214,0,0,0,0,'','Final Confrontation - after Escape Velocity');
