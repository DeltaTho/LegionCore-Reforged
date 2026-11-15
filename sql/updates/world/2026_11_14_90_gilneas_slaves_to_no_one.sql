-- Gilneas: Marcus stands beside Lorna Crowley at the Livery Outpost, so Slaves to No One (24674) can be taken and handed in.
-- Position from TDB 4.4.2 (guid 256557); mask as the other Livery Outpost NPCs (0x4000 | 0x40000).
DELETE FROM `creature` WHERE `guid` = 146931400;
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseMask`, `PhaseId`, `modelid`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `spawndist`, `currentwaypoint`, `curhealth`, `curmana`, `MovementType`) VALUES
(146931400, 37803, 654, 4714, 4842, 1, 278528, '', 0, 0, -1371.58, 1207.51, 35.6669, 5.09315, 120, 0, 0, 0, 0, 0);
