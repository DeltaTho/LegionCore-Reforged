-- Durotar: Tednug (40970) and his pet Scratchfever (40971) walk a short patrol instead of standing still.
-- Source: MoP core only (mop_world creatures 251358 / 251359, MovementType 2, creature_addon paths 251358 / 251359, no formation).
-- No retail sniff exists (TDB 12.1, TDB 4.4.2 and AzerothCore have no spawn of either): the route is our choice, not retail.
-- Legion before: Tednug 372235 at (785.403,-4573.4,3.9192) and Scratchfever 372236 at (783.55,-4572.08,3.825), MovementType 0,
-- no creature_addon, no path, no formation, 140 yd from where MoP has them.
-- Now: both spawns move to MoP's spots (on MoP's path, same map and terrain, so MoP's z values are valid), so the patrol
-- starts where it is walked and nobody walks 140 yd. Tednug walks MoP's 6-node route (700 -> 715, about 30 yd, walk, no delays;
-- MoP's 7th node repeats the 6th and is dropped). MoP's Scratchfever path is 5 yd long and parallel to his master's, so
-- she follows him in a formation (leader 372235, dist 2.5, angle 0 = behind, groupAI 515 like the Barrens consorts)
-- instead of a path of her own; she starts 2.5 yd behind Tednug on his line, not at MoP's spot 13 yd away.
-- Path id 372235 (= guid) is free in waypoint_data and waypoint_data_script.
-- Overwrites Legion: creature 372235 / 372236 position and orientation, MovementType 0 -> 2 / 0, spawndist 0.
-- The guid creature_addon replaces the template addon (bytes2 1), so bytes2 1 is repeated.
-- Adds creature_addon 372235, waypoint_data 372235, creature_formations for 372235 / 372236.
UPDATE `creature` SET `position_x` = 698.582, `position_y` = -4689.16, `position_z` = -7.66388, `orientation` = 0.758416, `MovementType` = 2, `spawndist` = 0, `currentwaypoint` = 0 WHERE `guid` = 372235 AND `id` = 40970;
UPDATE `creature` SET `position_x` = 696.4, `position_y` = -4691.22, `position_z` = -7.9, `orientation` = 0.758416, `MovementType` = 0, `spawndist` = 0 WHERE `guid` = 372236 AND `id` = 40971;
DELETE FROM `creature_addon` WHERE `guid` = 372235;
INSERT INTO `creature_addon` (`guid`, `path_id`, `mount`, `bytes1`, `bytes2`, `emote`, `auras`) VALUES (372235, 372235, 0, 0, 1, 0, NULL);
DELETE FROM `creature_formations` WHERE `leaderGUID` = 372235 OR `memberGUID` IN (372235, 372236);
INSERT INTO `creature_formations` (`leaderGUID`, `memberGUID`, `dist`, `angle`, `groupAI`) VALUES
(372235, 372235, 0, 0, 515),
(372235, 372236, 2.5, 0, 515);
DELETE FROM `waypoint_data` WHERE `id` = 372235;
INSERT INTO `waypoint_data` (`id`, `point`, `position_x`, `position_y`, `position_z`, `orientation`, `delay`, `delay_chance`, `move_type`, `speed`, `action`, `action_chance`, `entry`, `wpguid`) VALUES
(372235, 1, 693.285, -4693.7, -8.0411, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(372235, 2, 694.087, -4693.1, -8.0411, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(372235, 3, 695.644, -4691.94, -7.95017, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(372235, 4, 701.449, -4686.44, -7.38447, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(372235, 5, 707.979, -4680.25, -6.75947, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(372235, 6, 715.913, -4672.74, -6.38447, 0, 0, 0, 0, 0, 0, 100, 0, 0);
