-- The Lost Isles, crash site (dossier L1-lost-isles-crash-site-to-aggra, port table rows 160/184/188 + Legion-only 14473):
-- Help Wanted and The Enemy of My Enemy wait for all three quests before them, and It's Our Problem Now is open to both
-- Goblin Escape Pods quests.
--
-- What the player sees:
-- * Sassy offers 14248 Help Wanted only once 14014 Get Our Stuff Back!, 14019 Monkey Business and 14473 It's Our Problem Now
--   are all handed in (was: after 14014 alone).
-- * Sassy offers 14234 The Enemy of My Enemy only once 14021 Miner Troubles, 14031 Capturing the Unknown and 14233 Orcs Can
--   Write? are all handed in (was: after 14031 or 14233 alone). Without it a player could reach 14237 Forward Movement with
--   14031 open; 14237's accept ends phase aura 67851 (mask 2, spell_area 67851 end 14237) and the four Capturing the Unknown
--   markers (37872/37895/37896/37897, phaseMask 2) disappear for good.
-- * 14473 It's Our Problem Now: Legion had PrevQuestID 14001, so a female goblin (14474, condition 19 gender 1) never got it;
--   with the all-three gate above she would also never get Help Wanted. Now: 14001 OR 14474 rewarded (as MoP).
-- * 14019 Monkey Business: no prerequisite in Legion (Bamm is only visible from 14014's accept, phase mask 14); the same
--   14001-or-14474 gate as MoP and both TDBs (PrevQuestID 14001) is added.
--
-- Core (Legion, verified): Player::SatisfyQuestPreviousQuest (Player.cpp:20148) walks prevQuests = PrevQuestID + every quest
-- whose NextQuestID points here (QuestData.cpp:1141-1162); the first rewarded one with ExclusiveGroup >= 0 satisfies at once,
-- one with ExclusiveGroup < 0 demands every member of its group rewarded. SatisfyQuestExclusiveGroup ignores groups <= 0.
-- So 14014 must join group -14014 too (its own PrevQuestID link would otherwise satisfy 14248 alone), and the 14234 trio
-- shares group -14021 (14234's own PrevQuestID 14233 is in that group, so it stays).
-- Sourced: both TDBs (14019/14473 NextQuestID 14248 group -14014; 14021/14031/14233 NextQuestID 14234), wiki "previous" of
-- 14248 and 14234, comment 14234 2010-12-10. Ours (as MoP 2ddd923a): 14014 in group -14014, all three of the
-- 14234 trio in one negative group (TDB: 14031/14233 positive group 14031, read by this core as "any one").
-- SHIPS WITH the Foreman Dampwick C++ (event brief B-DAMPWICK) and 2026_12_23_03: the 14021 escort becomes a gate.
-- Idempotent: absolute UPDATEs; conditions DELETE + INSERT on their own keys.

UPDATE `quest_template_addon` SET `NextQuestID` = 14248, `ExclusiveGroup` = -14014 WHERE `ID` IN (14014, 14019, 14473);
UPDATE `quest_template_addon` SET `PrevQuestID` = 0 WHERE `ID` = 14473 AND `PrevQuestID` = 14001;
UPDATE `quest_template_addon` SET `NextQuestID` = 14234, `ExclusiveGroup` = -14021 WHERE `ID` IN (14021, 14031, 14233);

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 19 AND `SourceGroup` = 0 AND `SourceEntry` IN (14019, 14473);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(19,0,14019,0,0,8,0,14001,0,0,0,0,'','Monkey Business - Goblin Escape Pods (14001) rewarded'),
(19,0,14019,0,1,8,0,14474,0,0,0,0,'','Monkey Business - or Goblin Escape Pods (14474) rewarded'),
(19,0,14473,0,0,8,0,14001,0,0,0,0,'','It''s Our Problem Now - Goblin Escape Pods (14001) rewarded'),
(19,0,14473,0,1,8,0,14474,0,0,0,0,'','It''s Our Problem Now - or Goblin Escape Pods (14474) rewarded');
