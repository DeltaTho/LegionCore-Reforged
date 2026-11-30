-- Arathi Highlands: four Dabyrie Militia 2581 patrol the farmstead's slopes instead of standing still (97362, 97339, 97330,
-- 97364).
--
-- Cause: world_legion stores every Arathi Dabyrie Militia static (MovementType 0, no path), as TDB 4.4.2 and TDB 12.1 do.
--
-- Sources: AzerothCore (WotLK; Dabyrie's Farmstead was not rebuilt in Cataclysm) gives these militiamen walking patrols
-- (MovementType 2, move_type 0 walk, no delays, no formation). Each Legion spawn stands exactly (0.0 yd) on a node of one of
-- them - the retail sniff caught it mid-walk: 97362 on 117270 node 1/5, 97339 on 119130 node 6/14, 97330 on 120500 node 4/12,
-- 97364 on 120480 node 3. MoP's sniffed path 161143 (spawn 0.2 yd from 97362) walks 117270's nodes 5-6 at the same heights.
-- Every node's height follows the slope between the neighbouring militia, laborers 2582 and MoP's own spawns/waypoints; no
-- spawned object lies on a leg.
-- Not used elsewhere: no quest, condition, pool, game event, formation, C++ or guid SmartAI uses these guids; 2581's SmartAI
-- only casts Shield Bash in combat.
-- Change: each walks its AzerothCore path; AzerothCore's paths are closed loops (out and back), copied as they are and
-- renumbered to start at the node after the spawn spot (where a spawn sits on two nodes, the one its sniffed facing leaves
-- from). Path id = guid * 10; bytes2 1 copied from the template addon (a guid addon replaces it).
-- Note: Dabyrie Militia 97337 stands on 120500's far turnaround (it is AzerothCore 12050's own spawn spot) and 97329 near
-- 119130 node 7; both stay where they are, and the patrollers walk up to them and back.

-- 97362: AzerothCore 11727 path 117270 (8 nodes, 91 yd round), from its node 2
UPDATE `creature` SET `MovementType`=2,`spawndist`=0 WHERE `guid`=97362 AND `id`=2581;
DELETE FROM `creature_addon` WHERE `guid`=97362;
INSERT INTO `creature_addon` (`guid`,`path_id`,`mount`,`bytes1`,`bytes2`,`emote`,`auras`) VALUES
(97362,973620,0,0,1,0,NULL);
DELETE FROM `waypoint_data` WHERE `id`=973620;
INSERT INTO `waypoint_data` (`id`,`point`,`position_x`,`position_y`,`position_z`,`orientation`,`delay`,`move_type`,`action`,`action_chance`) VALUES
(973620,1,-1018.74,-2873.39,56.6381,0,0,0,0,100),
(973620,2,-1015.59,-2882.48,62.2631,0,0,0,0,100),
(973620,3,-1018.74,-2873.39,56.6381,0,0,0,0,100),
(973620,4,-1027.88,-2866.24,50.072,0,0,0,0,100),
(973620,5,-1037.06,-2861.97,45.773,0,0,0,0,100),
(973620,6,-1050.2,-2856.65,42.648,0,0,0,0,100),
(973620,7,-1037.06,-2861.97,45.773,0,0,0,0,100),
(973620,8,-1027.88,-2866.24,50.072,0,0,0,0,100);

-- 97339: AzerothCore 11913 path 119130 (14 nodes, 189 yd round), from its node 1
UPDATE `creature` SET `MovementType`=2,`spawndist`=0 WHERE `guid`=97339 AND `id`=2581;
DELETE FROM `creature_addon` WHERE `guid`=97339;
INSERT INTO `creature_addon` (`guid`,`path_id`,`mount`,`bytes1`,`bytes2`,`emote`,`auras`) VALUES
(97339,973390,0,0,1,0,NULL);
DELETE FROM `waypoint_data` WHERE `id`=973390;
INSERT INTO `waypoint_data` (`id`,`point`,`position_x`,`position_y`,`position_z`,`orientation`,`delay`,`move_type`,`action`,`action_chance`) VALUES
(973390,1,-1014.42,-2918.99,59.6612,0,0,0,0,100),
(973390,2,-1027.29,-2926.18,54.0362,0,0,0,0,100),
(973390,3,-1036.63,-2924.02,50.4014,0,0,0,0,100),
(973390,4,-1027.29,-2926.18,54.0362,0,0,0,0,100),
(973390,5,-1014.42,-2918.99,59.6612,0,0,0,0,100),
(973390,6,-1005.88,-2919.23,62.1612,0,0,0,0,100),
(973390,7,-992.674,-2920.18,63.9166,0,0,0,0,100),
(973390,8,-978.077,-2906.09,65.0416,0,0,0,0,100),
(973390,9,-973.424,-2891.94,64.4779,0,0,0,0,100),
(973390,10,-980.814,-2881.13,62.9779,0,0,0,0,100),
(973390,11,-973.424,-2891.94,64.4779,0,0,0,0,100),
(973390,12,-978.077,-2906.09,65.0416,0,0,0,0,100),
(973390,13,-992.674,-2920.18,63.9166,0,0,0,0,100),
(973390,14,-1005.88,-2919.23,62.1612,0,0,0,0,100);

-- 97330: AzerothCore 12050 path 120500 (16 nodes, 193 yd round), from its node 5
UPDATE `creature` SET `MovementType`=2,`spawndist`=0 WHERE `guid`=97330 AND `id`=2581;
DELETE FROM `creature_addon` WHERE `guid`=97330;
INSERT INTO `creature_addon` (`guid`,`path_id`,`mount`,`bytes1`,`bytes2`,`emote`,`auras`) VALUES
(97330,973300,0,0,1,0,NULL);
DELETE FROM `waypoint_data` WHERE `id`=973300;
INSERT INTO `waypoint_data` (`id`,`point`,`position_x`,`position_y`,`position_z`,`orientation`,`delay`,`move_type`,`action`,`action_chance`) VALUES
(973300,1,-1072.7,-2945.52,46.197,0,0,0,0,100),
(973300,2,-1062.08,-2941.41,46.447,0,0,0,0,100),
(973300,3,-1058.89,-2930.38,42.5264,0,0,0,0,100),
(973300,4,-1057.63,-2918.99,42.5264,0,0,0,0,100),
(973300,5,-1058.89,-2930.38,42.5264,0,0,0,0,100),
(973300,6,-1062.08,-2941.41,46.447,0,0,0,0,100),
(973300,7,-1072.7,-2945.52,46.197,0,0,0,0,100),
(973300,8,-1084.85,-2946.95,46.072,0,0,0,0,100),
(973300,9,-1099.18,-2943.24,45.822,0,0,0,0,100),
(973300,10,-1107.97,-2932.9,44.6711,0,0,0,0,100),
(973300,11,-1111.09,-2921.52,42.9211,0,0,0,0,100),
(973300,12,-1110.04,-2911.98,41.6711,0,0,0,0,100),
(973300,13,-1111.09,-2921.52,42.9211,0,0,0,0,100),
(973300,14,-1107.97,-2932.9,44.6711,0,0,0,0,100),
(973300,15,-1099.18,-2943.24,45.822,0,0,0,0,100),
(973300,16,-1084.85,-2946.95,46.072,0,0,0,0,100);

-- 97364: AzerothCore 12048 path 120480 (12 nodes, 151 yd round), from its node 4
UPDATE `creature` SET `MovementType`=2,`spawndist`=0 WHERE `guid`=97364 AND `id`=2581;
DELETE FROM `creature_addon` WHERE `guid`=97364;
INSERT INTO `creature_addon` (`guid`,`path_id`,`mount`,`bytes1`,`bytes2`,`emote`,`auras`) VALUES
(97364,973640,0,0,1,0,NULL);
DELETE FROM `waypoint_data` WHERE `id`=973640;
INSERT INTO `waypoint_data` (`id`,`point`,`position_x`,`position_y`,`position_z`,`orientation`,`delay`,`move_type`,`action`,`action_chance`) VALUES
(973640,1,-1023.66,-2814.77,49.3409,0,0,0,0,100),
(973640,2,-1034.05,-2803.35,49.2394,0,0,0,0,100),
(973640,3,-1046.51,-2789.32,46.4127,0,0,0,0,100),
(973640,4,-1058.17,-2780.76,42.1627,0,0,0,0,100),
(973640,5,-1066.66,-2782.93,41.6627,0,0,0,0,100),
(973640,6,-1074.94,-2784.31,41.6549,0,0,0,0,100),
(973640,7,-1066.66,-2782.93,41.6627,0,0,0,0,100),
(973640,8,-1058.17,-2780.76,42.1627,0,0,0,0,100),
(973640,9,-1046.51,-2789.32,46.4127,0,0,0,0,100),
(973640,10,-1034.05,-2803.35,49.2394,0,0,0,0,100),
(973640,11,-1023.66,-2814.77,49.3409,0,0,0,0,100),
(973640,12,-1020.1,-2823.63,48.8409,0,0,0,0,100);
