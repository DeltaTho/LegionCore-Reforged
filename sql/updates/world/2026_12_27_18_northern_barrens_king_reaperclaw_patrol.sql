-- Northern Barrens: King Reaperclaw walks his retail patrol through the Thorn Hill raptor camp with his two consorts in tow
-- (It's Gotta be the Horn 865: he drops the horn).
-- Sourced: TDB 12.1.0 and 4.4.2 (identical): Reaperclaw 303909 spawns at (-566.854,-3476.53,92.0672) o 3.78431, respawn
-- 120 s, MovementType 2 on path 24312720 (49 walking nodes, no delays, a loop east through the camp past the quest marker
-- at (-365,-3506) to (-331,-3485) and back); consorts 303907 / 303908 on his spot, standing, formation (leader 303909)
-- dist 3, angles 45 / 315, groupAI 515. MoP ported the same (93535879).
-- Legion before: Reaperclaw 85606 wandered 7 yd at (-366.4,-3512.4) (his orientation is TDB's: one sniff, caught mid-path),
-- consorts 85607 / 85608 stood 5-10 yd from him with no formation, so they never went with him.
-- Now: the three on the TDB spot (Legion's own orientations kept, = TDB's), Reaperclaw on the path, the consorts in
-- formation (Legion's loader maps groupAI 515 to 5: every member joins a fight, members follow the leader's moves; angle
-- 0 = behind). Path id 85606 (= guid) is free. The path starts at TDB node 2 (node 1 is the spawn spot; node 49 returns
-- to it). The guid creature_addon replaces the template addon (34829: bytes2 1), so bytes2 1 is repeated.
-- Overwrites Legion: creature 85606 position / MovementType 1 -> 2 / spawndist 7 -> 0; creature 85607 / 85608 position.
-- Adds creature_addon 85606, waypoint_data 85606, creature_formations for 85606-85608. No pool, event, addon or guid
-- SmartAI hung on them before. Kept: Reaperclaw's template (Tear Armor), his 120 s respawn, the horn loot (S2), Mebok's scene.
UPDATE `creature` SET `position_x` = -566.854, `position_y` = -3476.53, `position_z` = 92.0672, `MovementType` = 2, `spawndist` = 0, `currentwaypoint` = 0 WHERE `guid` = 85606 AND `id` = 34829;
UPDATE `creature` SET `position_x` = -566.854, `position_y` = -3476.53, `position_z` = 92.0672, `MovementType` = 0, `spawndist` = 0 WHERE `guid` IN (85607, 85608) AND `id` = 44165;
DELETE FROM `creature_addon` WHERE `guid` = 85606;
INSERT INTO `creature_addon` (`guid`, `path_id`, `mount`, `bytes1`, `bytes2`, `emote`, `auras`) VALUES (85606, 85606, 0, 0, 1, 0, NULL);
DELETE FROM `creature_formations` WHERE `leaderGUID` = 85606 OR `memberGUID` IN (85606, 85607, 85608);
INSERT INTO `creature_formations` (`leaderGUID`, `memberGUID`, `dist`, `angle`, `groupAI`) VALUES
(85606, 85606, 0, 0, 515),
(85606, 85607, 3, 45, 515),
(85606, 85608, 3, 315, 515);
DELETE FROM `waypoint_data` WHERE `id` = 85606;
INSERT INTO `waypoint_data` (`id`, `point`, `position_x`, `position_y`, `position_z`, `orientation`, `delay`, `delay_chance`, `move_type`, `speed`, `action`, `action_chance`, `entry`, `wpguid`) VALUES
(85606, 1, -550.51, -3505.43, 92.039, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(85606, 2, -548.508, -3530.61, 92.3121, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(85606, 3, -553.758, -3554.86, 92.8121, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(85606, 4, -554.758, -3558.61, 93.3121, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(85606, 5, -556.008, -3564.61, 93.8121, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(85606, 6, -540.933, -3572.97, 93.5621, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(85606, 7, -529.183, -3577.72, 93.0621, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(85606, 8, -556.561, -3565.56, 93.8352, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(85606, 9, -556.792, -3566.53, 93.8352, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(85606, 10, -541.086, -3573.07, 93.2843, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(85606, 11, -529.076, -3578.07, 92.664, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(85606, 12, -503.075, -3588.9, 93.289, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(85606, 13, -503.075, -3588.9, 93.289, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(85606, 14, -502.718, -3588.56, 93.5241, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(85606, 15, -490.468, -3578.31, 92.7741, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(85606, 16, -486.218, -3574.81, 92.5241, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(85606, 17, -471.932, -3562.92, 92.1469, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(85606, 18, -452.432, -3546.42, 92.6469, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(85606, 19, -447.682, -3542.42, 93.1469, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(85606, 20, -438.36, -3535.65, 94.1023, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(85606, 21, -420.61, -3524.4, 93.8523, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(85606, 22, -406.36, -3515.65, 94.3523, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(85606, 23, -399.61, -3511.4, 94.8523, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(85606, 24, -395.988, -3508.8, 94.9892, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(85606, 25, -381.988, -3504.8, 94.2392, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(85606, 26, -375.238, -3502.8, 93.9892, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(85606, 27, -375.009, -3502.71, 93.6738, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(85606, 28, -373.759, -3502.46, 93.4238, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(85606, 29, -369.009, -3500.96, 93.1738, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(85606, 30, -343.821, -3492.74, 93.4359, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(85606, 31, -331.321, -3485.24, 92.9359, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(85606, 32, -331.768, -3487.51, 92.8565, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(85606, 33, -351.768, -3505.76, 92.6065, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(85606, 34, -370.768, -3523.26, 93.1065, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(85606, 35, -379.518, -3531.26, 93.6065, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(85606, 36, -398.608, -3548.75, 93.6861, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(85606, 37, -408.608, -3549.25, 93.4361, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(85606, 38, -435.641, -3548.52, 93.0866, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(85606, 39, -469.641, -3538.02, 92.5866, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(85606, 40, -485.891, -3532.77, 93.0866, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(85606, 41, -487.465, -3532.51, 93.039, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(85606, 42, -495.715, -3536.26, 92.289, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(85606, 43, -583.854, -3541.18, 92.6113, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(85606, 44, -588.954, -3538.21, 93.172, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(85606, 45, -600.699, -3516.98, 93.6015, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(85606, 46, -589.949, -3503.73, 93.1015, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(85606, 47, -586.199, -3499.48, 92.3515, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(85606, 48, -566.902, -3476.69, 92.0488, 0, 0, 0, 0, 0, 0, 100, 0, 0);
