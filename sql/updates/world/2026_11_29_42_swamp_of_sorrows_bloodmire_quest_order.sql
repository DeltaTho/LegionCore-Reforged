-- Swamp of Sorrows, Marshtide Watch and Stonard: the battle quests in their stages, Neeka Bloodscar after the battle, and the
-- faction breadcrumbs closed once the hub's first quests are taken.
--
-- What was wrong in Legion: Joanna Blueheart and Dispatch Commander Ruag offer all their quests at once (every
-- quest_template_addon row of the hub has PrevQuestID 0 and ExclusiveGroup 0), so the stage phases stack and the assault
-- can be taken first; Neeka Bloodscar (27906) is offered by Ruag from the start and also after Prayerblossom or Secrets of the
-- Mire are taken; To Marshtide Watch / To Stonard stay offered after Joanna's / Ruag's quests are known.
--
-- Sourced: the first two quests of each giver come first and the three stage-II quests need both (wiki previous; 27795
-- comment 2013-02-18 [+6], 27854 2012-01-05 [+13]); Assault on Stonard and Cutting Supply need the three Alliance stage-II
-- quests (wiki; 27849 2012-01-18 [+5] "MUST do the other 5"), We're Under Attack! the three Horde ones (wiki); Neeka Bloodscar
-- comes from Ruag after We're Under Attack! and is not offered once Prayerblossom or Secrets of the Mire is taken (27906
-- 2011-12-09 [+3]); "This quest does not appear if you have already found Marshtide Watch" (27870 2014-01-18 [+1]).
-- Ours: the encoding. A PrevQuestID that is a member of a negative ExclusiveGroup needs every member of that group rewarded
-- (Player::SatisfyQuestPreviousQuest, Player.cpp:19986-20019), and a negative group never excludes (SatisfyQuestExclusiveGroup
-- returns true for <= 0). MoP's QUESTSTATE masks become Legion types: mask 74 (complete|incomplete|rewarded) = NOT QUESTTAKEN,
-- NOT QUEST_COMPLETE, NOT QUESTREWARDED; mask 1 (never taken) = QUEST_NONE 14 (status NONE: never accepted, not rewarded).
-- Overwrites quest_template_addon PrevQuestID / ExclusiveGroup 0 on the fourteen quests below (all 0 in Legion).
-- Neeka herself is not a starter of 27906 in Legion (creature_queststarter has Ruag 7623 only): nothing to remove.

INSERT INTO `quest_template_addon` (`ID`,`PrevQuestID`,`ExclusiveGroup`) VALUES
(27821,0,-27821),(27822,0,-27821),
(27795,27821,-27795),(27843,27821,-27795),(27845,27821,-27795),
(27849,27795,0),(27851,27795,0),
(27852,0,-27852),(27853,0,-27852),
(27854,27852,-27854),(27855,27852,-27854),(27856,27852,-27854),
(27857,27854,0),
(27906,27857,0)
ON DUPLICATE KEY UPDATE `PrevQuestID`=VALUES(`PrevQuestID`),`ExclusiveGroup`=VALUES(`ExclusiveGroup`);

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=19 AND `SourceGroup`=0 AND `SourceEntry` IN (27906,27870,27871);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(19,0,27906,0,0,9,0,27907,0,0,1,0,'','Neeka Bloodscar (breadcrumb) - Prayerblossom not in progress'),
(19,0,27906,0,0,28,0,27907,0,0,1,0,'','Neeka Bloodscar (breadcrumb) - Prayerblossom not complete'),
(19,0,27906,0,0,8,0,27907,0,0,1,0,'','Neeka Bloodscar (breadcrumb) - Prayerblossom not rewarded'),
(19,0,27906,0,0,9,0,27908,0,0,1,0,'','Neeka Bloodscar (breadcrumb) - Secrets of the Mire not in progress'),
(19,0,27906,0,0,28,0,27908,0,0,1,0,'','Neeka Bloodscar (breadcrumb) - Secrets of the Mire not complete'),
(19,0,27906,0,0,8,0,27908,0,0,1,0,'','Neeka Bloodscar (breadcrumb) - Secrets of the Mire not rewarded'),
(19,0,27870,0,0,14,0,27821,0,0,0,0,'','To Marshtide Watch (breadcrumb) - Orcs and Humans never taken'),
(19,0,27870,0,0,14,0,27822,0,0,0,0,'','To Marshtide Watch (breadcrumb) - Lumbering Oafs never taken'),
(19,0,27871,0,0,14,0,27852,0,0,0,0,'','To Stonard (breadcrumb) - Orcs and Humans never taken'),
(19,0,27871,0,0,14,0,27853,0,0,0,0,'','To Stonard (breadcrumb) - Lumbering Oafs never taken');
