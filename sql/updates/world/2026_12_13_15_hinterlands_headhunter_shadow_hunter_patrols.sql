-- The Hinterlands: a Vilebranch Headhunter (146961204) and a Vilebranch Shadow Hunter (103609) walk their rounds through
-- Jintha'Alor instead of standing still.
-- Cause: static in world_legion (MovementType 0, no path). TDB 12.1 has each at exactly this spot (0.0 yd) as node 1 of a
-- MovementType 2 path: 278633 -> path 22290640 (14 nodes, there and back along the ridge) and 278889 -> path 22311120 (16 nodes,
-- there and back along the terrace); both walk, no delays, no formation.
-- Not used elsewhere: no quest, condition, pool, game event, formation, C++ or guid SmartAI uses the two guids.
-- Change: the TDB nodes renumbered to start at the node after the spawn spot (the spawn spot itself closes the loop as the
-- last node). Path id = guid * 10. A guid addon row replaces the whole template addon, so the entry's own fields are carried
-- (2641 and 2645: bytes2 1). The third patrol spawn of the sweep, Wildhammer Sentry 103879, is 1.7 yd from its TDB node and is left alone.

-- 146961204 Vilebranch Headhunter: TDB path 22290640, from its node 2
UPDATE `creature` SET `MovementType`=2,`spawndist`=0 WHERE `guid`=146961204 AND `id`=2641;
DELETE FROM `creature_addon` WHERE `guid`=146961204;
INSERT INTO `creature_addon` (`guid`,`path_id`,`mount`,`bytes1`,`bytes2`,`emote`,`auras`) VALUES
(146961204,1469612040,0,0,1,0,NULL);
DELETE FROM `waypoint_data` WHERE `id`=1469612040;
INSERT INTO `waypoint_data` (`id`,`point`,`position_x`,`position_y`,`position_z`,`orientation`,`delay`,`move_type`,`action`,`action_chance`) VALUES
(1469612040,1,-295.688,-4087.87,152.484,0,0,0,0,100),
(1469612040,2,-304.242,-4087.69,152.297,0,0,0,0,100),
(1469612040,3,-314.238,-4088.34,152.297,0,0,0,0,100),
(1469612040,4,-322.751,-4087.33,152.589,0,0,0,0,100),
(1469612040,5,-331.191,-4082.11,152.507,0,0,0,0,100),
(1469612040,6,-338.173,-4086.67,153.314,0,0,0,0,100),
(1469612040,7,-342.32,-4093.81,152.258,0,0,0,0,100),
(1469612040,8,-338.173,-4086.67,153.314,0,0,0,0,100),
(1469612040,9,-331.191,-4082.11,152.507,0,0,0,0,100),
(1469612040,10,-322.751,-4087.33,152.589,0,0,0,0,100),
(1469612040,11,-314.238,-4088.34,152.297,0,0,0,0,100),
(1469612040,12,-304.242,-4087.69,152.297,0,0,0,0,100),
(1469612040,13,-295.688,-4087.87,152.484,0,0,0,0,100),
(1469612040,14,-284.571,-4085.3,152.14,0,0,0,0,100);

-- 103609 Vilebranch Shadow Hunter: TDB path 22311120, from its node 2
UPDATE `creature` SET `MovementType`=2,`spawndist`=0 WHERE `guid`=103609 AND `id`=2645;
DELETE FROM `creature_addon` WHERE `guid`=103609;
INSERT INTO `creature_addon` (`guid`,`path_id`,`mount`,`bytes1`,`bytes2`,`emote`,`auras`) VALUES
(103609,1036090,0,0,1,0,NULL);
DELETE FROM `waypoint_data` WHERE `id`=1036090;
INSERT INTO `waypoint_data` (`id`,`point`,`position_x`,`position_y`,`position_z`,`orientation`,`delay`,`move_type`,`action`,`action_chance`) VALUES
(1036090,1,-302.216,-3884.26,216.484,0,0,0,0,100),
(1036090,2,-274.361,-3882.77,216.361,0,0,0,0,100),
(1036090,3,-239.115,-3883.23,216.242,0,0,0,0,100),
(1036090,4,-226.044,-3880.7,215.986,0,0,0,0,100),
(1036090,5,-215.985,-3886.69,215.986,0,0,0,0,100),
(1036090,6,-195.26,-3882.41,215.986,0,0,0,0,100),
(1036090,7,-180.624,-3884.5,215.986,0,0,0,0,100),
(1036090,8,-169.008,-3889.67,215.986,0,0,0,0,100),
(1036090,9,-180.624,-3884.5,215.986,0,0,0,0,100),
(1036090,10,-195.26,-3882.41,215.986,0,0,0,0,100),
(1036090,11,-215.985,-3886.69,215.986,0,0,0,0,100),
(1036090,12,-226.044,-3880.7,215.986,0,0,0,0,100),
(1036090,13,-239.115,-3883.23,216.242,0,0,0,0,100),
(1036090,14,-274.361,-3882.77,216.361,0,0,0,0,100),
(1036090,15,-302.216,-3884.26,216.484,0,0,0,0,100),
(1036090,16,-317.657,-3877.56,217.399,0,0,0,0,100);
