-- Deathknell: the Mangy Duskbats are back between the Rotbrain Encampment and Night Web's Hollow
-- Legion had no spawn of Mangy Duskbat (1513), though its template, loot (Duskbat Wing 3264 for The Damned 26802) and display
-- (47211, as TDB 12.1.0) are there. Both TDBs (4.4.2 and 12.1.0) and MoP have the same 17 spawns; Wowhead lists the NPC in
-- Deathknell. Positions, orientation, 120 s respawn and 10 yd wander as TDB 12.1.0 (guids 325322-325487 there, modelid 0 =
-- the template's model); none lies within 15 yd of a Legion Duskbat (1512), whose TDB spawns Legion has at the same spots.
-- Legion's template carries npcflag 1 (gossip) on this wild bat, which both TDBs and the Duskbat 1512 have as 0: with it, a
-- right-click talks to the bat instead of attacking it. Set to 0 here (no spawn used the template until now).
-- Level scaling 1-10 as the other Deathknell mobs (2026_11_13_09 gives 1512 the same; ours, not sniffed).
-- Guids from the reserved range 146930900-146931199. Nothing else of Legion's is replaced (no 1513 spawn or scaling row exists).
UPDATE `creature_template` SET `npcflag` = 0 WHERE `entry` = 1513;
DELETE FROM `creature` WHERE `guid` BETWEEN 146930900 AND 146930916;
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseMask`, `PhaseId`, `modelid`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `spawndist`, `currentwaypoint`, `curhealth`, `curmana`, `MovementType`) VALUES
(146930900, 1513, 0, 6454, 154, 1, 1, '', 0, 0, 1863.4, 1488.16, 89.1091, 4.01065, 120, 10, 0, 0, 0, 1),
(146930901, 1513, 0, 6454, 154, 1, 1, '', 0, 0, 1983.39, 1492.14, 84.0811, 2.89496, 120, 10, 0, 0, 0, 1),
(146930902, 1513, 0, 6454, 154, 1, 1, '', 0, 0, 2041.64, 1487.78, 71.6982, 5.95447, 120, 10, 0, 0, 0, 1),
(146930903, 1513, 0, 6454, 154, 1, 1, '', 0, 0, 2121, 1500.36, 71.8187, 4.96297, 120, 10, 0, 0, 0, 1),
(146930904, 1513, 0, 6454, 154, 1, 1, '', 0, 0, 2135.87, 1444.86, 69.1315, 0.411684, 120, 10, 0, 0, 0, 1),
(146930905, 1513, 0, 6454, 154, 1, 1, '', 0, 0, 2052.29, 1448, 67.5716, 5.4353, 120, 10, 0, 0, 0, 1),
(146930906, 1513, 0, 6454, 154, 1, 1, '', 0, 0, 2083.06, 1424.53, 61.5899, 5.62171, 120, 10, 0, 0, 0, 1),
(146930907, 1513, 0, 6454, 154, 1, 1, '', 0, 0, 1984.46, 1446.7, 70.9778, 2.28292, 120, 10, 0, 0, 0, 1),
(146930908, 1513, 0, 6454, 154, 1, 1, '', 0, 0, 1986.8, 1422.75, 62.4976, 0.709966, 120, 10, 0, 0, 0, 1),
(146930909, 1513, 0, 6454, 154, 1, 1, '', 0, 0, 1936.64, 1436.09, 68.8852, 4.70653, 120, 10, 0, 0, 0, 1),
(146930910, 1513, 0, 6454, 154, 1, 1, '', 0, 0, 1973.75, 1369.48, 64.4882, 1.25459, 120, 10, 0, 0, 0, 1),
(146930911, 1513, 0, 6454, 154, 1, 1, '', 0, 0, 2079.97, 1387.23, 60.9105, 2.2861, 120, 10, 0, 0, 0, 1),
(146930912, 1513, 0, 6454, 154, 1, 1, '', 0, 0, 2042.71, 1359.45, 61.7168, 0.686808, 120, 10, 0, 0, 0, 1),
(146930913, 1513, 0, 6454, 154, 1, 1, '', 0, 0, 2140.33, 1385.49, 70.0972, 1.35732, 120, 10, 0, 0, 0, 1),
(146930914, 1513, 0, 6454, 154, 1, 1, '', 0, 0, 2090.45, 1328.53, 60.529, 1.42293, 120, 10, 0, 0, 0, 1),
(146930915, 1513, 0, 6454, 154, 1, 1, '', 0, 0, 2045.02, 1336.09, 68.6009, 1.88761, 120, 10, 0, 0, 0, 1),
(146930916, 1513, 0, 6454, 154, 1, 1, '', 0, 0, 1970.84, 1328.89, 77.7441, 3.0235, 120, 10, 0, 0, 0, 1);
DELETE FROM `creature_template_scaling` WHERE `Entry` = 1513;
INSERT INTO `creature_template_scaling` (`Entry`, `LevelScalingMin`, `LevelScalingMax`, `LevelScalingDeltaMin`, `LevelScalingDeltaMax`, `LevelScalingDuration`) VALUES
(1513, 1, 10, 0, 0, 0); -- Mangy Duskbat
