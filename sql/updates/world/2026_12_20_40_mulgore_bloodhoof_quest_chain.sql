-- Mulgore: Morin Cloudstalker (24459) is a breadcrumb again, The Venture Co. (26179) waits for The Ravaged Caravan (751),
-- and Morin no longer offers the retired classic The Venture Co. (764) beside its replacement.
-- Sourced: TDB 12.1.0 and 4.4.2 quest_template_addon: 24459 BreadcrumbForQuestId 749 with NextQuestID 0, 749 without a
-- PrevQuestID, 26179 PrevQuestID 751 (26180 already has it here); Wowhead 2010-11-25 [+24] Solarax; warcraft.wiki.gg
-- "The Venture Co." / "Supervisor Fizsprocket" (classic 764 / 765): {{Classic only|patch=4.0.3a}}, replaced by 26179 / 26180.
-- Legion has no BreadcrumbForQuestId: a breadcrumb is RewardNextQuest (24459 -> 749 already set) with no Prev/Next gate
-- (QuestData.cpp ~1152-1161: a NextQuestID makes the quest a prerequisite of the next; SatisfyQuestNextChain /
-- SatisfyQuestPrevChain close 24459 once 749 is taken and hold 749 while 24459 is in the log).
-- Overwrites Legion: quest_template_addon 24459 NextQuestID 749 -> 0 and 749 PrevQuestID 24459 -> 0 (together they made the
-- breadcrumb mandatory: whoever skipped or abandoned it never got 749 / 751 / 26179 / 26180); 26179 PrevQuestID 0 -> 751.
-- Retired 764 / 765 are disabled as Legion already does for 746 (sourceType 1); their starter/ender rows stay (TDB parity).
UPDATE `quest_template_addon` SET `NextQuestID`=0 WHERE `ID`=24459;
UPDATE `quest_template_addon` SET `PrevQuestID`=0 WHERE `ID`=749;
UPDATE `quest_template_addon` SET `PrevQuestID`=751 WHERE `ID`=26179;
DELETE FROM `disables` WHERE `sourceType`=1 AND `entry` IN (764,765);
INSERT INTO `disables` (`sourceType`,`entry`,`flags`,`params_0`,`params_1`,`comment`) VALUES
(1,764,0,'','','Deprecated quest: The Venture Co. (classic, replaced by 26179)'),
(1,765,0,'','','Deprecated quest: Supervisor Fizsprocket (classic, replaced by 26180)');
