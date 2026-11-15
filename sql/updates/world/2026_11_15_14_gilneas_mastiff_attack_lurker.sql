-- Gilneas City: the mastiff's Attack Lurker jumps on a Bloodfang Lurker
-- 67805 (JUMP at TARGET_UNIT_NEARBY_ENTRY) had no implicit-target conditions, so Spell::SelectImplicitNearbyTargets took
-- the nearest unit of any kind. Condition as on MoP (13/1/67805 OBJECT_ENTRY unit 35463; MoP's second row, 35385 "Bloodfang
-- Lurker Jump-to", has no spawn in Legion and is left out).
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=1 AND `SourceEntry`=67805;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,67805,0,0,31,0,3,35463,0,0,0,'','Attack Lurker - target Bloodfang Lurker');
