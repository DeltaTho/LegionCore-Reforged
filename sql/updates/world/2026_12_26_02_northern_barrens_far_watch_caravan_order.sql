-- Northern Barrens: the Far Watch / Crossroads caravan chain in order, with its own givers and enders.
-- The Far Watch Offensive (872) follows In Defense of Far Watch (871) (was Supplies for the Crossroads 5041); Crossroads
-- Caravan Pickup (13949) is offered once both 872 and 5041 are done; Crossroads Caravan Delivery (13975) follows 13949.
-- Thork in the Crossroads no longer takes 871, 872 or 5041 (Kargal / Halga at Far Watch do; Thork still offers 872).
-- After this file: 871 Kargal 3337 / 3337; 872 Kargal 3337 + Thork 3429 / 3337; 5041 Halga 34258 / 34258;
-- 13949 Halga 34258 / Kranal Fiss 5907; 13975 Rocco 34578 / Thork 3429.

-- Thork's stray hand-ins.
DELETE FROM `creature_questender` WHERE `id`=3429 AND `quest` IN (871,872,5041);

-- 872 after 871 (871's NextQuestID 872 already names it; 5041 no longer does).
UPDATE `quest_template_addon` SET `PrevQuestID`=871 WHERE `ID`=872 AND `PrevQuestID` IN (5041,871);

-- 13975 after 13949.
INSERT INTO `quest_template_addon` (`ID`,`PrevQuestID`) VALUES (13975,13949) ON DUPLICATE KEY UPDATE `PrevQuestID`=13949;

-- 13949 needs both 872 and 5041 rewarded (one condition group: both must hold).
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=19 AND `SourceGroup`=0 AND `SourceEntry`=13949 AND `SourceId`=0 AND `ConditionTypeOrReference`=8 AND `ConditionValue1` IN (872,5041);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(19,0,13949,0,0,8,0,872,0,0,0,0,'','Crossroads Caravan Pickup: after The Far Watch Offensive'),
(19,0,13949,0,0,8,0,5041,0,0,0,0,'','Crossroads Caravan Pickup: after Supplies for the Crossroads');
