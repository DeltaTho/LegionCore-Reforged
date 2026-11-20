-- Searing Gorge: Thorium Point's and the Iron Summit's quests open in story order: the Thorium Point leaders after Thorium Point:
-- The Seat of the Brotherhood 27965 (the last quest of the Thorium Advance chain), Dark Ministry after Curse These Fat Fingers and
-- Recon Essentials, Rendan's and Agnes' quests after In the Hall of the Mountain-Lord, and Deceit only after all three Iron Summit
-- quests.
-- Legion before [V world_legion 2026-11-20]: no PrevQuestID on 27976 27977 27979 27980 27981 27982 28099 28028 28029 28030 28032
-- (all offered at level 46 with nothing done); Deceit 28033 opened after any one of Siege! / Set Them Ablaze! / They Build a Better
-- Bullet (their NextQuestID 28033 and its PrevQuestID 28028, each a positive previous quest: Player::SatisfyQuestPreviousQuest).
-- Sourced: Thorium Point after 27965 (Wowhead 27976 2012-04-09 [+29], 27977 2011-04-09 [+14], 27979 2014-03-19 [+10], 28032
-- 2012-02-22 [+43]; wiki previous=27965); Rendan's and Agnes' after 27986 (28028 2011-12-06 [+12], 47393 2010-12-10 replies,
-- 28032 2011-06-27 [+9]; wiki previous=27986).
-- Ours (MoP 5008107d, tested there): 27979 after 27976 (PrevQuestID) + 27977 rewarded (condition); Deceit after all three by the
-- negative ExclusiveGroup -28028 on 28028-28030 (Legion's SatisfyQuestPreviousQuest then needs every member rewarded; 28033 is the
-- only quest naming any of them as previous or next, so the group changes nothing else).
-- Replaces: nothing of Legion's (every PrevQuestID and ExclusiveGroup set here was 0; no source-19 rows existed for 27979). MoP's
-- three starter deletions are not needed: Legion has no such extra starters (27986 only 14627, 28035 only 47393, 27470 only 14625).
-- SHIP ORDER: with scope C's ddbc97c4 (Taskmaster Scrange visible), never before it: Dark Ministry now needs Recon Essentials 27977
-- rewarded, and Scrange, its giver and ender, is invisible in Legion without that commit.
-- All eleven quest_template_addon rows exist in Legion: absolute UPDATEs.
UPDATE `quest_template_addon` SET `PrevQuestID`=27965 WHERE `ID` IN (27976,27977,27980,27981,27982,28099);
UPDATE `quest_template_addon` SET `PrevQuestID`=27976 WHERE `ID`=27979;
UPDATE `quest_template_addon` SET `PrevQuestID`=27986, `ExclusiveGroup`=-28028 WHERE `ID` IN (28028,28029,28030);
UPDATE `quest_template_addon` SET `PrevQuestID`=27986, `ExclusiveGroup`=0 WHERE `ID`=28032;

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=19 AND `SourceGroup`=0 AND `SourceEntry`=27979;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(19,0,27979,0,0,8,0,27977,0,0,0,0,'','Dark Ministry - requires Recon Essentials rewarded');
