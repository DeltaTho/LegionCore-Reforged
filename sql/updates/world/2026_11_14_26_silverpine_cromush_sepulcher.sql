-- Silverpine Forest: High Warlord Cromush at the Sepulcher, with Apply Quest Invis Zone 4 (LoA's spawn of him there carries that
-- aura; neither TDB nor Legion has the spawn). He is seen with Detect: Quest Invis Zone 4 once the ride of Lordaeron has brought
-- the player in (Lordaeron complete or rewarded) until The Great Escape is rewarded, when he is at the Forsaken Front (45631):
-- bounds ours (the user's 75291625, b179e298 986_66). He starts Warchief's Command: Hillsbrad Foothills! (28089) here, as at
-- Forsaken High Command.
SET @CGUID := 146941102;
DELETE FROM `creature` WHERE `guid` = @CGUID;
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseMask`, `PhaseId`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `spawndist`, `MovementType`) VALUES
(@CGUID, 44640, 0, 130, 228, 1, 1, '', 515.936, 1567.05, 129.833, 3.25311, 300, 0, 0);
DELETE FROM `creature_addon` WHERE `guid` = @CGUID;
INSERT INTO `creature_addon` (`guid`, `path_id`, `mount`, `bytes1`, `bytes2`, `emote`, `auras`) VALUES
(@CGUID, 0, 0, 0, 0, 0, '84183'); -- bytes as Legion's 44640 template addon
DELETE FROM `spell_area` WHERE `spell` = 84184 AND `area` = 228;
INSERT INTO `spell_area` (`spell`, `area`, `quest_start`, `quest_end`, `aura_spell`, `racemask`, `classmask`, `active_event`, `gender`, `autocast`, `quest_start_status`, `quest_end_status`) VALUES
(84184, 228, 27098, 27438, 0, 0, 0, 0, 2, 1, 66, 43);
