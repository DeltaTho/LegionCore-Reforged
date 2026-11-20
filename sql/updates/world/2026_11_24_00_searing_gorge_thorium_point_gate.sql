-- Searing Gorge: Thorium Point: The Seat of the Brotherhood (27965) is offered by Jack Rockleg only after Dig-Boss Dinwhisker
-- (27964) and Lunk No Kill (27957), not on arrival beside A New Master... But Who?
-- Sourced: Wowhead 27965 comments 2010-12-04 [+21], 2010-12-10 [+7], 2011-09-13 [+3]; wiki storyline (MoP e1d5daec, ruling R-1).
-- Ours: the form (PrevQuestID 27964 plus a QUESTREWARDED condition on 27957; no negative ExclusiveGroup, which would hold back
-- A Proper Antivenom 27958, whose PrevQuestID is 27957).
-- Overwrites Legion's quest_template_addon 27965 PrevQuestID 0 (offered at once). Idempotent.

UPDATE `quest_template_addon` SET `PrevQuestID`=27964 WHERE `ID`=27965;

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=19 AND `SourceGroup`=0 AND `SourceEntry`=27965 AND `SourceId`=0 AND `ConditionTypeOrReference`=8 AND `ConditionValue1`=27957;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(19,0,27965,0,0,8,0,27957,0,0,0,0,'','Thorium Point: The Seat of the Brotherhood - only after Lunk No Kill');
