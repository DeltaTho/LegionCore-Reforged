-- Durotar: Gazz'uz stands at his sniffed spot in Skull Rock, and Screamslash walks his sniffed patrol along the northern
-- Southfury bank instead of wandering at random.
--
-- 1) Gazz'uz 3204 guid 79280 (the unphased spawn every levelling player meets) stood 19.6 yd from the one spot both TDBs
--    have (TDB 310652: 1467.13, -4689.79, 6.615, o 0.507, idle) at z -2.6, wandering 5 yd. Sourced: TDB position, idle.
--    Legion's phase-7425 copy 350451 (Legion intro, idle, 180 s) stands 2.8 yd from that spot; a player with phase 7425 also sees
--    unphased creatures (Object.cpp InSamePhaseId), so he would see two Gazz'uz side by side. The copy is removed: 79280 serves
--    the intro players at the same spot (same entry; no addon, path, pool, formation, event, linked respawn or guid SmartAI uses
--    350451). The other 7425 cultists of Skull Rock are not touched (E dossier H-1).
-- 2) Screamslash 39385 guid 79801 wandered 7 yd around (652.6, -3872.2), 36 yd off the TDB spawn; both TDBs give him a
--    50-node patrol (path 24809360) from (688.6, -3873.4) east to (781, -3854) and back by (641.5, -3842.2).
--    Ours: the sniff's nodes 8-24 (17 jitter points within 2 yd of one spot, the sniffer standing still) and 35-41
--    (z bouncing 22.7-25.7 on one slope) are left out; the 25 kept nodes are the TDB's own coordinates. Path id = guid * 10.
--    No addon row existed for either guid (checked), so the inserted addon row loses nothing.

DELETE FROM `creature` WHERE `guid` = 350451 AND `id` = 3204 AND `PhaseId` = '7425';
UPDATE `creature` SET `position_x` = 1467.13, `position_y` = -4689.79, `position_z` = 6.615, `orientation` = 0.507,
  `MovementType` = 0, `spawndist` = 0 WHERE `guid` = 79280 AND `id` = 3204;

DELETE FROM `waypoint_data` WHERE `id` = 798010;
INSERT INTO `waypoint_data` (`id`, `point`, `position_x`, `position_y`, `position_z`, `orientation`, `delay`, `move_type`, `action`, `action_chance`) VALUES
(798010, 1, 688.581, -3873.44, 20.9953, 0, 0, 0, 0, 100),
(798010, 2, 701.081, -3866.94, 21.7453, 0, 0, 0, 0, 100),
(798010, 3, 714.081, -3860.19, 21.2453, 0, 0, 0, 0, 100),
(798010, 4, 721.312, -3855.96, 21.1928, 0, 0, 0, 0, 100),
(798010, 5, 753.251, -3836.46, 21.4198, 0, 0, 0, 0, 100),
(798010, 6, 768.181, -3838.11, 21.0849, 0, 0, 0, 0, 100),
(798010, 7, 779.349, -3853.46, 21.129, 0, 0, 0, 0, 100),
(798010, 8, 768.642, -3847.65, 21.8934, 0, 0, 0, 0, 100),
(798010, 9, 743.642, -3837.65, 21.3934, 0, 0, 0, 0, 100),
(798010, 10, 738.142, -3835.4, 20.6434, 0, 0, 0, 0, 100),
(798010, 11, 729.892, -3831.9, 20.3934, 0, 0, 0, 0, 100),
(798010, 12, 721.308, -3828.52, 20.46, 0, 0, 0, 0, 100),
(798010, 13, 717.058, -3831.52, 21.21, 0, 0, 0, 0, 100),
(798010, 14, 713.058, -3834.52, 21.71, 0, 0, 0, 0, 100),
(798010, 15, 708.558, -3838.02, 22.21, 0, 0, 0, 0, 100),
(798010, 16, 691.836, -3850.24, 22.4192, 0, 0, 0, 0, 100),
(798010, 17, 687.336, -3854.24, 23.1692, 0, 0, 0, 0, 100),
(798010, 18, 674.086, -3865.74, 21.9192, 0, 0, 0, 0, 100),
(798010, 19, 671.836, -3867.74, 21.6692, 0, 0, 0, 0, 100),
(798010, 20, 668.35, -3870.69, 21.6569, 0, 0, 0, 0, 100),
(798010, 21, 652.85, -3867.94, 21.1569, 0, 0, 0, 0, 100),
(798010, 22, 635.958, -3864.72, 21.5664, 0, 0, 0, 0, 100),
(798010, 23, 638.958, -3852.47, 22.0664, 0, 0, 0, 0, 100),
(798010, 24, 642.612, -3843.3, 22.0536, 0, 0, 0, 0, 100),
(798010, 25, 641.542, -3842.15, 22.1786, 0, 0, 0, 0, 100);
DELETE FROM `creature_addon` WHERE `guid` = 79801;
INSERT INTO `creature_addon` (`guid`, `path_id`, `mount`, `bytes1`, `bytes2`, `emote`, `auras`) VALUES (79801, 798010, 0, 0, 1, 0, '');
UPDATE `creature` SET `position_x` = 688.581, `position_y` = -3873.44, `position_z` = 20.9953, `orientation` = 6.24024,
  `MovementType` = 2, `spawndist` = 0 WHERE `guid` = 79801 AND `id` = 39385;
