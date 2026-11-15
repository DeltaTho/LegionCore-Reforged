-- Hillsbrad Foothills, the Sludge Fields: Magistrate Burnside's Arcane Storm (89161, a 1 s periodic trigger of 89160: dummy,
-- visual 19037, TARGET_UNIT_SRC_AREA_ENTRY, 90 yd) had no condition, so every second its arcs went to the player, Lydon and
-- Johnny and every creature of the town within 90 yd, besides the 23 Generic Camera Targets floating around him. TCPP has the
-- condition (custom_2018_12_21_00_world_updatepack.sql); MoP 2026_11_04_10. Legion's own handling of Burnside (immune in his
-- bubble until Lydon comes, his two lines, the jump down, the auras removed before the fight) stays as it is.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=89160;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,89160,0,0,31,0,3,47943,0,0,0,'','Arcane Storm - Target Generic Camera Target');
