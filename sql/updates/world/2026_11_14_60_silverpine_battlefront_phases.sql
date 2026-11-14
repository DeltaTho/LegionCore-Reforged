-- Silverpine Forest, the Battlefront: Sylvanas and Cromush stand there only once Cities in Dust is done, and Archmage Ataeric and his
-- Forsaken Mages only once they have been raised in Ambermill.
-- Sylvanas 46124 (the Battlefront, ends Cities in Dust and gives Empire of Dirt) stood there from the start; High Warlord Cromush 46125
-- beside her, and Ataeric 46049 with his mages 46048 (raised by Daschla after Transdimensional Warfare: Chapter III), had no spawn at
-- all. Spots, orientations and wander from the MoP layout (LoA guids 312219/312220, 312298, 312334-312662; no sniff has them). Phase ids
-- 197/198 are the generic Phase.db2 ids the MoP fix chose (flags 0, unused in world_legion); the phases are zone-wide (130).

-- entry 70: phase 198 once Cities in Dust is completed or rewarded; entry 71: phase 197 once Chapter III is rewarded
DELETE FROM `phase_definitions` WHERE `zoneId` = 130 AND `entry` IN (70, 71);
INSERT INTO `phase_definitions` (`zoneId`, `entry`, `phasemask`, `phaseId`, `PreloadMapID`, `VisibleMapID`, `UiWorldMapAreaID`, `flags`, `comment`) VALUES
(130, 70, 0, '198', 0, 0, 0, 16, 'Silverpine - the Battlefront: Sylvanas and Cromush after Cities in Dust'),
(130, 71, 0, '197', 0, 0, 0, 16, 'Silverpine - the Battlefront: Archmage Ataeric and the Forsaken Mages after Transdimensional Warfare: Chapter III');

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 23 AND `SourceGroup` = 130 AND `SourceEntry` IN (70, 71);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(23, 130, 70, 0, 0, 28, 0, 27601, 0, 0, 0, 0, '', 'Silverpine phase 198 - Cities in Dust complete'),
(23, 130, 70, 0, 1, 8, 0, 27601, 0, 0, 0, 0, '', 'Silverpine phase 198 - or Cities in Dust rewarded'),
(23, 130, 71, 0, 0, 8, 0, 27518, 0, 0, 0, 0, '', 'Silverpine phase 197 - Transdimensional Warfare: Chapter III rewarded');

-- Sylvanas of the Battlefront (Legion's own spawn, same spot as MoP's): into phase 198
UPDATE `creature` SET `PhaseId` = '198' WHERE `guid` = 388316 AND `id` = 46124;

-- Cromush kneels beside her (MoP template addon StandState 8); the mages and Ataeric keep Energize (85863) as on MoP
DELETE FROM `creature_template_addon` WHERE `entry` IN (46125, 46048, 46049);
INSERT INTO `creature_template_addon` (`entry`, `path_id`, `mount`, `bytes1`, `bytes2`, `emote`, `auras`) VALUES
(46125, 0, 0, 8, 1, 0, ''),
(46048, 0, 0, 0, 1, 0, '85863'),
(46049, 0, 0, 0, 1, 0, '85863');

-- Legion's templates of the mages and Ataeric are level 1 (never spawned): mop_world's levels
UPDATE `creature_template` SET `minlevel` = 17, `maxlevel` = 18 WHERE `entry` = 46048;
UPDATE `creature_template` SET `minlevel` = 19, `maxlevel` = 19 WHERE `entry` = 46049;

DELETE FROM `creature` WHERE `guid` BETWEEN 146943500 AND 146943514;
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseMask`, `PhaseId`, `modelid`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `spawndist`, `currentwaypoint`, `curhealth`, `curmana`, `MovementType`) VALUES
(146943500, 46125, 0, 130, 5456, 1, 1, '198', 0, 0, -694.822, 1545.62, 28.0851, 2.87979, 300, 0, 0, 0, 0, 0),
(146943501, 46049, 0, 130, 5456, 1, 1, '197', 0, 0, -504.448, 1328.41, 37.6397, 3.80001, 300, 3, 0, 0, 0, 1),
(146943502, 46048, 0, 130, 5456, 1, 1, '197', 0, 0, -396.486, 1288.5, 41.2654, 0.156696, 300, 3, 0, 0, 0, 1),
(146943503, 46048, 0, 130, 5456, 1, 1, '197', 0, 0, -447.72, 1378.38, 36.1235, 3.66519, 300, 3, 0, 0, 0, 1),
(146943504, 46048, 0, 130, 5456, 1, 1, '197', 0, 0, -433.033, 1287.99, 42.4745, 4.79494, 300, 3, 0, 0, 0, 1),
(146943505, 46048, 0, 130, 5456, 1, 1, '197', 0, 0, -411.99, 1252.6, 42.1209, 2.23473, 300, 3, 0, 0, 0, 1),
(146943506, 46048, 0, 130, 5456, 1, 1, '197', 0, 0, -379.769, 1378.63, 34.2337, 5.60314, 300, 3, 0, 0, 0, 1),
(146943507, 46048, 0, 130, 5456, 1, 1, '197', 0, 0, -413.828, 1394.11, 34.8155, 6.05629, 300, 3, 0, 0, 0, 1),
(146943508, 46048, 0, 130, 5456, 1, 1, '197', 0, 0, -512.377, 1332.68, 37.2976, 5.37675, 300, 3, 0, 0, 0, 1),
(146943509, 46048, 0, 130, 5456, 1, 1, '197', 0, 0, -504.132, 1321.51, 39.0756, 3.07371, 300, 3, 0, 0, 0, 1),
(146943510, 46048, 0, 130, 5456, 1, 1, '197', 0, 0, -514.231, 1328.99, 37.3491, 3.67354, 300, 3, 0, 0, 0, 1),
(146943511, 46048, 0, 130, 5456, 1, 1, '197', 0, 0, -505.377, 1324.81, 38.3478, 3.80482, 300, 3, 0, 0, 0, 1),
(146943512, 46048, 0, 130, 5456, 1, 1, '197', 0, 0, -509.759, 1324.61, 37.9903, 4.08407, 300, 3, 0, 0, 0, 1),
(146943513, 46048, 0, 130, 5456, 1, 1, '197', 0, 0, -509.71, 1328.67, 37.3338, 4.2586, 300, 3, 0, 0, 0, 1),
(146943514, 46048, 0, 130, 5456, 1, 1, '197', 0, 0, -500.781, 1323.32, 38.9534, 3.54302, 300, 3, 0, 0, 0, 1);
