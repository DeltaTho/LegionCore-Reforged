-- Azshara, Twilight Highlands mobilization (Horde, level 84): Twilight Skies is offered in order.
--
-- Pre-Flight Checklist (26372) -> Twilight Skies check-in (28849) -> Twilight Skies flight (26388), and the check-in
-- waits until the ground troops (Ready the Ground Troops 26374) and the navy (Beating the Market 26337) are ready.
-- world_legion: 26372 Next/RewardNextQuest 26388, 28849 PrevQuestID 0 (Captain Krazz offered the check-in to any level
-- 84 character), 26388 PrevQuestID 26372 (the flight was offered without the check-in).
-- Sourced: the 7.3.5 quest line 546 "Twilight Highlands" (QuestLineXQuest): 26358 (54), 26361 (55), 26372 (56),
-- 26374 (57), 26335 (58), 26337 (59), 28849 (60), 26388 (61): the check-in follows the checklist, the ground troops
-- and the navy, and precedes the flight. Krazz's 26372 reward text ("Once the ground and naval forces are ready, we're
-- going to light up the skies"), 28849's description ("We wouldn't have been ready if it wasn't for your help!").
-- Not as both TDBs (4.4.2, 12.1), which make 26372 and 28849 alternatives (ExclusiveGroup 26372, both after 26361,
-- both NextQuestID 26388): the 7.3.5 quest line lists both as steps of one line.
-- Ready the Air Force (26358) keeps PrevQuestID 0 (Legion and both TDBs; the quest line puts it before 26374), so the
-- ground troops are asked for here, not through the air branch.
UPDATE `quest_template` SET `RewardNextQuest` = 28849 WHERE `ID` = 26372;
UPDATE `quest_template_addon` SET `NextQuestID` = 28849 WHERE `ID` = 26372;
UPDATE `quest_template_addon` SET `PrevQuestID` = 26372, `NextQuestID` = 26388 WHERE `ID` = 28849;
UPDATE `quest_template_addon` SET `PrevQuestID` = 28849 WHERE `ID` = 26388;

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 19 AND `SourceGroup` = 0 AND `SourceEntry` = 28849;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,
  `ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(19,0,28849,0,0,8,0,26374,0,0,0,0,'','Twilight Skies (28849) - only after Ready the Ground Troops (26374)'),
(19,0,28849,0,0,8,0,26337,0,0,0,0,'','Twilight Skies (28849) - and after Beating the Market (26337)');
