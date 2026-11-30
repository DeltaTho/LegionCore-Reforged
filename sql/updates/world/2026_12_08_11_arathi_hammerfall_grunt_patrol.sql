-- Arathi Highlands: Hammerfall Grunt 97294 walks its round through Hammerfall instead of standing still.
--
-- Cause: static in world_legion (MovementType 0, no path), as in TDB 4.4.2 and TDB 12.1.
-- Source: AzerothCore 14778 (1.1 yd from 97294) walks path 147780 (MovementType 2, move_type 0 walk, no delays, no
-- formation). 97294 stands 0.8 yd from its node 10. The nodes keep to Hammerfall's yard at 12-14 yd height, beside the
-- peons 2618 of Legion and MoP at the same heights; no spawned object lies on a leg.
-- Not used elsewhere: no quest, condition, pool, game event, formation, C++ or guid SmartAI uses the guid; 2619's SmartAI only
-- casts Sunder Armor / Blood Fury in combat.
-- Change: the closed AzerothCore loop, renumbered to start at the node after the spawn spot. Path id = guid * 10; the entry
-- has no template addon.

-- 97294: AzerothCore 14778 path 147780 (18 nodes, 191 yd round), from its node 11
UPDATE `creature` SET `MovementType`=2,`spawndist`=0 WHERE `guid`=97294 AND `id`=2619;
DELETE FROM `creature_addon` WHERE `guid`=97294;
INSERT INTO `creature_addon` (`guid`,`path_id`,`mount`,`bytes1`,`bytes2`,`emote`,`auras`) VALUES
(97294,972940,0,0,0,0,NULL);
DELETE FROM `waypoint_data` WHERE `id`=972940;
INSERT INTO `waypoint_data` (`id`,`point`,`position_x`,`position_y`,`position_z`,`orientation`,`delay`,`move_type`,`action`,`action_chance`) VALUES
(972940,1,-1483.08,-3040.98,12.0878,0,0,0,0,100),
(972940,2,-1491.94,-3035.03,12.528,0,0,0,0,100),
(972940,3,-1503.13,-3034.43,12.5446,0,0,0,0,100),
(972940,4,-1505.57,-3026.96,12.7495,0,0,0,0,100),
(972940,5,-1504.03,-3033.91,12.481,0,0,0,0,100),
(972940,6,-1492.28,-3033.45,12.6173,0,0,0,0,100),
(972940,7,-1484.48,-3043.66,12.2127,0,0,0,0,100),
(972940,8,-1479.69,-3056.75,12.786,0,0,0,0,100),
(972940,9,-1482.67,-3058.57,12.8748,0,0,0,0,100),
(972940,10,-1481.98,-3073.64,13.1098,0,0,0,0,100),
(972940,11,-1481.93,-3087.09,13.5146,0,0,0,0,100),
(972940,12,-1486.04,-3094.41,13.6497,0,0,0,0,100),
(972940,13,-1486.93,-3102.17,13.7158,0,0,0,0,100),
(972940,14,-1485.25,-3104.43,13.6557,0,0,0,0,100),
(972940,15,-1486.17,-3101.24,13.7518,0,0,0,0,100),
(972940,16,-1482.07,-3089.65,13.4974,0,0,0,0,100),
(972940,17,-1482.59,-3073.99,13.0749,0,0,0,0,100),
(972940,18,-1482.13,-3059.97,12.9453,0,0,0,0,100);
