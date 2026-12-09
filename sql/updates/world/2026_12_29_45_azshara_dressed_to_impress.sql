-- Azshara, quest 14340 Dressed to Impress: approaching Xylem credits only a player on 14340 wearing the Dingy Wizard Hat.
-- Ported from MoP (2026_12_15_06_world.sql):
--   - Legion already has only Sorata 36210 as starter (35187 is not in creature_queststarter for 14340).
--   - Adds source-13 target conditions on 68536 (Dressed to Impress Credit Force Cast) requiring aura 68531 and quest 14340.

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 13 AND `SourceGroup` = 1 AND `SourceEntry` = 68536;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`,
 `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(13, 1, 68536, 0, 0, 1, 0, 68531, 0, 0, 0, 0, '', 'Dressed to Impress Credit Force Cast - target wears the Dingy Wizard Hat (aura 68531)'),
(13, 1, 68536, 0, 0, 9, 0, 14340, 0, 0, 0, 0, '', 'Dressed to Impress Credit Force Cast - target has quest 14340 in progress');
