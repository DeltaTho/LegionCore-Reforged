-- Echo Isles: a Spirit Healer at the island graveyard, and a floating naga put back on the ground.
--
-- 1) Both TDBs (4.4.2, 12.1.0) stand a Spirit Healer 6491 at the Echo Isles graveyard (-1039.63, -5416.73, 13.3721, o 3.14159,
--    phase 169 = every player; zoneId 6453 / areaId 4875 as Legion's spawns around it). Legion has none there (its five Durotar/Valley healers stand elsewhere), so a ghost released
--    on the Echo Isles finds no healer. Spawn values as the TDB (respawn 300); guid from this port's range.
-- 2) Spitescale Wavethrasher 38300 guid 81045 (Echo Isles) floats 4.8 yd above the TDB spawn at the same x/y
--    (TDB guid 308899: z 9.42436); put on the TDB height.

DELETE FROM `creature` WHERE `guid` = 146975200;
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseMask`, `PhaseId`, `modelid`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `spawndist`, `MovementType`) VALUES
(146975200, 6491, 1, 6453, 4875, 1, 1, '', 0, 0, -1039.63, -5416.73, 13.3721, 3.14159, 300, 0, 0);
UPDATE `creature` SET `position_z` = 9.42436 WHERE `guid` = 81045 AND `id` = 38300;
