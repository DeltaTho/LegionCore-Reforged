-- Searing Gorge: the breadcrumbs into the zone are optional, and only one of them is offered at a time.
-- Legion before: To the Aid of the Thorium Brotherhood 28512, Warchief's Command 28581 and Hero's Call 28582 had NextQuestID 27963
-- and A New Master... But Who? 27963 had PrevQuestID 28512, so the zone's first quest was offered only to a player who had handed in
-- one of them (Player::SatisfyQuestPreviousQuest; prevQuests built from PrevQuestID + others' NextQuestID, QuestData.cpp:1131-1143).
-- Sourced: wiki 27963 "previous = Hero's Call / Warchief's Command (both optional)"; Wowhead 28512 2011-06-19, 28581 2011-03-12,
-- 2011-12-06. Ours (MoP 0c5ecb85): the conditions that close a breadcrumb once 27963 is taken or while another breadcrumb is held.
-- Hand-in emotes: TDB 12.1 for 28581 (1, 1, 5) and 28582 (1), TDB 4.4.2 for 28512 (1; not in 12.1). Legion's rows
-- had every emote 0 (VerifiedBuild 0).
-- Replaces: quest_template_addon 28512/28581/28582 NextQuestID 27963 (-> 0) and 27963 PrevQuestID 28512 (-> 0); quest_offer_reward
-- emotes 0 of the three (VerifiedBuild 0). Nothing deleted (no source-19 rows existed for the three).
UPDATE `quest_template_addon` SET `NextQuestID`=0, `ExclusiveGroup`=0 WHERE `ID` IN (28512,28581,28582);
UPDATE `quest_template_addon` SET `PrevQuestID`=0 WHERE `ID`=27963;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=19 AND `SourceGroup`=0 AND `SourceEntry` IN (28512,28581,28582);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(19,0,28512,0,0,14,0,27963,0,0,0,0,'','To the Aid of the Thorium Brotherhood - only before A New Master... But Who?'),
(19,0,28512,0,0,28,0,28581,0,0,1,0,'','To the Aid of the Thorium Brotherhood - not while Warchief''s Command is held'),
(19,0,28512,0,0,28,0,28582,0,0,1,0,'','To the Aid of the Thorium Brotherhood - not while Hero''s Call is held'),
(19,0,28581,0,0,14,0,27963,0,0,0,0,'','Warchief''s Command: Searing Gorge! - only before A New Master... But Who?'),
(19,0,28581,0,0,28,0,28512,0,0,1,0,'','Warchief''s Command: Searing Gorge! - not while To the Aid of the Thorium Brotherhood is held'),
(19,0,28582,0,0,14,0,27963,0,0,0,0,'','Hero''s Call: Searing Gorge! - only before A New Master... But Who?'),
(19,0,28582,0,0,28,0,28512,0,0,1,0,'','Hero''s Call: Searing Gorge! - not while To the Aid of the Thorium Brotherhood is held');
UPDATE `quest_offer_reward` SET `Emote1`=1 WHERE `ID` IN (28512,28582);
UPDATE `quest_offer_reward` SET `Emote1`=1, `Emote2`=1, `Emote3`=5 WHERE `ID`=28581;
