-- Azshara: the Bilgewater line is offered hub by hub, each hub only after the one before it.
--
-- What the player sees: the givers of the Forlorn Ridge, the Shattered Strand, the Ruins of Eldarath and Valormok stand
-- in the world for everybody (they are all phaseMask 1, no phase_definitions / spell_area row names them) and offer
-- nothing until the hub before is handed in. Before, Another Warm Body, the three ridge quests, In The Face!,
-- Profitability Scouting, the Operation Fishgut poster, Halo Drops, First Come First Served, Field Promotion, the five
-- Eldarath quests, Airborne Again and Where's My Head? were offered to any Horde character of the level, and Shore Leave
-- after Still Beating Heart alone.
--
-- Sourced (MoP 5.4.8 internal notes E-phase-and-visibility.md "Zone gating model": wiki infoboxes and
-- 2010-2014 Wowhead comments per line; the 7.3.5 QuestLineXQuest line 500 lists the hubs in this order and leaves the
-- breadcrumbs 14162, 14424, 25275, 28496 out of the line):
--   14468 Another Warm Body       after Refleshification 14194, Basilisk Bashin' 14161 and A Quota to Meet 14197
--   14469 / 14470 / 14471         after 14468
--   14472 In The Face!            after all three
--   24452 Profitability Scouting  after 14472
--   14478 Operation Fishgut       after 24452
--   24436 / 24437                 after There Are Many Like It 14479
--   24448 Field Promotion         after Mop Up 24435 and Halo Drops 24436
--   14480 / 14484-14487           all five together after 24448
--   24449 Shore Leave             after all five (NextQuestID 24449 + ExclusiveGroup -14480 on the five)
--   24497 Airborne Again          after Shore Leave 24449 and Farewell, Minnow 14392
--   14462 Where's My Head?        after 24497
-- Report to Horzak 14162 is the breadcrumb of Basilisk Bashin' 14161, not its key: offered by Grabbit after Arborcide
-- (its text thanks the player for the lumber operations), never required. Legion has no BreadcrumbForQuestId column: the
-- breadcrumb is quest_template.RewardNextQuest 14161 (already there, sniffed), which Player::SatisfyQuestNextChain reads
-- (14162 is no longer offered once 14161 is taken) and SatisfyQuestPrevChain (14161 waits while 14162 is in the log).
-- Its NextQuestID must be 0: the loader adds a NextQuestID to the next quest's prerequisites (QuestData.cpp:1152-1161).
-- Ours: the form of each AND (PrevQuestID for one predecessor, CONDITION_QUESTREWARDED rows of source 19 for the
-- others; Player::PrepareQuestMenu and the giver's status mark both read source 19). All quests are Horde-only.
-- Not written here (other scopes, same model): 24433 / 24434 <- 24497, 24430, 24439 (C3), 24458 <- 14388, 24467 <- 14391,
-- 14201 / 14202 <- 24453 (A3), 14392 (B3), 14345 (B1).
-- Idempotent: absolute UPDATEs; DELETE + INSERT. Every quest_template_addon row below exists (checked 2026-12-08).

UPDATE `quest_template_addon` SET `PrevQuestID` = 14194 WHERE `ID` = 14468;
UPDATE `quest_template_addon` SET `PrevQuestID` = 14468 WHERE `ID` IN (14469, 14470, 14471);
UPDATE `quest_template_addon` SET `PrevQuestID` = 14470 WHERE `ID` = 14472;
UPDATE `quest_template_addon` SET `PrevQuestID` = 14472 WHERE `ID` = 24452;
UPDATE `quest_template_addon` SET `PrevQuestID` = 24452 WHERE `ID` = 14478;
UPDATE `quest_template_addon` SET `PrevQuestID` = 14479 WHERE `ID` IN (24436, 24437);
UPDATE `quest_template_addon` SET `PrevQuestID` = 24435 WHERE `ID` = 24448;
UPDATE `quest_template_addon` SET `PrevQuestID` = 24448, `NextQuestID` = 24449, `ExclusiveGroup` = -14480
  WHERE `ID` IN (14480, 14484, 14485, 14486, 14487);
UPDATE `quest_template_addon` SET `PrevQuestID` = 24449 WHERE `ID` = 24497;
UPDATE `quest_template_addon` SET `PrevQuestID` = 24497 WHERE `ID` = 14462;

-- Report to Horzak: a breadcrumb after Arborcide. Basilisk Bashin' stands open at Horzak like Stone Cold.
UPDATE `quest_template_addon` SET `PrevQuestID` = 14155, `NextQuestID` = 0 WHERE `ID` = 14162;
UPDATE `quest_template_addon` SET `PrevQuestID` = 0 WHERE `ID` = 14161;

-- Source 19 = CONDITION_SOURCE_TYPE_QUEST_ACCEPT, type 8 = CONDITION_QUESTREWARDED.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 19 AND `SourceGroup` = 0 AND `SourceId` = 0
  AND `SourceEntry` IN (14468, 14472, 24448, 24497);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,
  `ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,
  `ErrorTextId`,`ScriptName`,`Comment`) VALUES
(19,0,14468,0,0,8,0,14161,0,0,0,0,'','Another Warm Body requires Basilisk Bashin'''),
(19,0,14468,0,0,8,0,14197,0,0,0,0,'','Another Warm Body requires A Quota to Meet'),
(19,0,14472,0,0,8,0,14469,0,0,0,0,'','In The Face! requires Hand-me-downs'),
(19,0,14472,0,0,8,0,14471,0,0,0,0,'','In The Face! requires First Degree Mortar'),
(19,0,24448,0,0,8,0,24436,0,0,0,0,'','Field Promotion requires Halo Drops'),
(19,0,24497,0,0,8,0,14392,0,0,0,0,'','Airborne Again requires Farewell, Minnow');
