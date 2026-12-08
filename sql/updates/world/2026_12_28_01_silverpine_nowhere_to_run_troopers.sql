-- Silverpine, Nowhere to Run: the seven Veteran Forsaken Troopers 45225 of 2026_11_14_21 took guids 146941000-146941006,
-- which upstream's 2026_11_14_13_deadwind_pass also uses. On the live database the Deadwind file ran later and replaced
-- them, so no trooper was left; on a fresh install the Deadwind file runs first and 2026_11_14_21 replaced its seven spawns.
-- 2026_11_14_21 now inserts the troopers at 146941200-146941206 itself (fresh installs keep both); this file is for a database
-- that applied its old version (re-hashed by contrib/sync/2026_12_08_rehash_moved_guid_updates.sql, not re-applied): it adds
-- the troopers there and removes any trooper left on the old guids, which stay with Deadwind Pass. On a fresh install it
-- re-inserts the same seven rows. zone_silverpine_sepulcher.cpp finds the troopers by entry.
DELETE FROM `creature` WHERE `guid` BETWEEN 146941000 AND 146941006 AND `id` = 45225;
DELETE FROM `creature` WHERE `guid` BETWEEN 146941200 AND 146941206;
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseMask`, `PhaseId`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `spawndist`, `MovementType`) VALUES
(146941200, 45225, 0, 130, 213, 1, 1, '', 364.993, 1093.53, 106.178, 5.323, 300, 0, 0),
(146941201, 45225, 0, 130, 213, 1, 1, '', 373.549, 1098.99, 106.346, 4.974, 300, 0, 0),
(146941202, 45225, 0, 130, 213, 1, 1, '', 369.517, 1098.67, 106.282, 5.079, 300, 0, 0),
(146941203, 45225, 0, 130, 213, 1, 1, '', 365.075, 1097.21, 106.212, 5.271, 300, 0, 0),
(146941204, 45225, 0, 130, 213, 1, 1, '', 368.543, 1095.05, 106.191, 4.974, 300, 0, 0),
(146941205, 45225, 0, 130, 213, 1, 1, '', 376.009, 1096.43, 106.276, 5.009, 300, 0, 0),
(146941206, 45225, 0, 130, 213, 1, 1, '', 372.582, 1096.04, 106.233, 4.974, 300, 0, 0);
