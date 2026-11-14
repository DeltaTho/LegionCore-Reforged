-- Silverpine Forest: Warlord Torok and Admiral Hatchet at the Sepulcher. After Lordaeron they move there with Sylvanas: Hair of
-- the Dog, Reinforcements from Fenris and The Waters Run Red... are handed in to them "at the Sepulcher". Legion had them only
-- at the Forsaken Rear Guard. Nothing sniffed them at the Sepulcher: Torok at 45.8, 42.0 on the map (a screenshot), Hatchet on
-- his left as at the Rear Guard (the user's b179e298 986_23). Their template auras carry Apply Quest Invis Zone 5, the
-- Rear Guard's (seen there from The Warchief's Fleet taken until Lordaeron is rewarded, file 25): these spawns go without it,
-- Hatchet keeps his Spyglass.
-- They are seen only once Lordaeron (27098) is rewarded: phase mask 0x20 on the spawns, and zone 130's phase definition 30
-- (mask 0x21, so the normal world stays in view) while 27098 is rewarded. Before that the Rear Guard pair serves every Rear
-- Guard quest (file 25), so the Sepulcher pair can't take or end them early (MoP showed them at all times).
SET @CGUID := 146941100;
DELETE FROM `creature` WHERE `guid` BETWEEN @CGUID+0 AND @CGUID+1;
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseMask`, `PhaseId`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `spawndist`, `MovementType`) VALUES
(@CGUID+0, 44917, 0, 130, 228, 1, 32, '', 490.67, 1526.40, 131.08, 1.31, 300, 0, 0), -- Warlord Torok
(@CGUID+1, 44916, 0, 130, 228, 1, 32, '', 488.74, 1526.92, 131.38, 1.62, 300, 0, 0); -- Admiral Hatchet
DELETE FROM `creature_addon` WHERE `guid` BETWEEN @CGUID+0 AND @CGUID+1;
INSERT INTO `creature_addon` (`guid`, `path_id`, `mount`, `bytes1`, `bytes2`, `emote`, `auras`) VALUES
(@CGUID+0, 0, 0, 65536, 1, 0, ''),       -- the template's bytes, without 84240
(@CGUID+1, 0, 0, 65536, 0, 0, '83847');  -- the template's bytes and Spyglass, without 84240

DELETE FROM `phase_definitions` WHERE `zoneId` = 130 AND `entry` = 30;
INSERT INTO `phase_definitions` (`zoneId`, `entry`, `phasemask`, `phaseId`, `PreloadMapID`, `VisibleMapID`, `UiWorldMapAreaID`, `flags`, `comment`) VALUES
(130, 30, 33, '', 0, 0, 0, 16, 'Silverpine Forest - Torok and Hatchet at the Sepulcher (mask 0x20) once Lordaeron is rewarded');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 23 AND `SourceGroup` = 130 AND `SourceEntry` = 30;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(23, 130, 30, 0, 0, 8, 0, 27098, 0, 0, 0, 0, '', 'Silverpine Forest - phase definition 30 once Lordaeron is rewarded');
