-- Restore Apprentice Vor'el at Andilien Estate. His existing relations start and end quest 9281.
-- Cataclysm and Retail TDB agree on the stationary placement, near Wowhead's 46.4, 56.4 map pin.
-- Use the existing MoP facing and a new Legion GUID. Skip insertion if Vor'el already has a spawn on map 530.
INSERT INTO `creature`
    (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseMask`, `PhaseId`,
     `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `MovementType`)
SELECT 146991205, 16480, 530, 3433, 3506, 1, 1, '', 7025.41, -6814.60, 42.1224, 2.9649, 300, 0
WHERE NOT EXISTS (SELECT 1 FROM `creature` WHERE `id` = 16480 AND `map` = 530);
