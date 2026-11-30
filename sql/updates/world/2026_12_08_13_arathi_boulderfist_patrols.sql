-- Arathi Highlands: three Boulderfist ogres patrol instead of standing still - Boulderfist Brute 96933 at its camp, and in
-- the ogre tower Boulderfist Lord 97784 (up and down the ramp of its floor) and Boulderfist Mauler 97788 (round the roof).
--
-- Cause: world_legion has 96933 and 97788 static and 97784 wandering 7 yd (which on a tower floor drifts it off the ramp
-- path); no path in TDB 4.4.2 or TDB 12.1.
-- Sources: AzerothCore paths (MovementType 2, move_type 0 walk, no delays, no formation): 11644 path 116440 (96933 exactly on
-- node 7, its far turnaround), 11658 path 116580 (97784 0.4 yd from node 1, AzerothCore spawn spot), 11663 path 116630
-- (97788 1.6 yd from node 1, AzerothCore spawn spot). The tower's floors stand in Legion and TDB 12.1 at the paths' heights
-- (Lord 78.3, Shaman 2570 90.6, Mauler 99.3); MoP's sniffed path 160888 (spawn 3 yd from 97784) walks 116580's nodes 1-4.
-- 96933's nodes lie at the camp's height beside MoP's Brute 161322 (on node 1). No spawned object lies on a leg.
-- Not used elsewhere: no quest, condition, pool, game event, formation, C++ or guid SmartAI uses these guids; the entries'
-- SmartAI only speaks on aggro and casts in combat.
-- Change: the closed AzerothCore loops, renumbered to start at the node after the spawn spot. Path id = guid * 10; bytes2 1
-- copied from the template addon for 2569/2571 (a guid addon replaces it); 2566 has no template addon.

-- 96933: AzerothCore 11644 path 116440 (8 nodes, 72 yd round), from its node 8
UPDATE `creature` SET `MovementType`=2,`spawndist`=0 WHERE `guid`=96933 AND `id`=2566;
DELETE FROM `creature_addon` WHERE `guid`=96933;
INSERT INTO `creature_addon` (`guid`,`path_id`,`mount`,`bytes1`,`bytes2`,`emote`,`auras`) VALUES
(96933,969330,0,0,0,0,NULL);
DELETE FROM `waypoint_data` WHERE `id`=969330;
INSERT INTO `waypoint_data` (`id`,`point`,`position_x`,`position_y`,`position_z`,`orientation`,`delay`,`move_type`,`action`,`action_chance`) VALUES
(969330,1,-2039.69,-2809,73.8459,0,0,0,0,100),
(969330,2,-2033.67,-2815.25,74.4125,0,0,0,0,100),
(969330,3,-2028.26,-2821.85,74.3245,0,0,0,0,100),
(969330,4,-2020.39,-2829.26,74.8795,0,0,0,0,100),
(969330,5,-2028.26,-2821.85,74.3245,0,0,0,0,100),
(969330,6,-2033.67,-2815.25,74.4125,0,0,0,0,100),
(969330,7,-2039.69,-2809,73.8459,0,0,0,0,100),
(969330,8,-2044.49,-2802.61,72.6876,0,0,0,0,100);

-- 97784: AzerothCore 11658 path 116580 (28 nodes, 107 yd round), from its node 2
UPDATE `creature` SET `MovementType`=2,`spawndist`=0 WHERE `guid`=97784 AND `id`=2571;
DELETE FROM `creature_addon` WHERE `guid`=97784;
INSERT INTO `creature_addon` (`guid`,`path_id`,`mount`,`bytes1`,`bytes2`,`emote`,`auras`) VALUES
(97784,977840,0,0,1,0,NULL);
DELETE FROM `waypoint_data` WHERE `id`=977840;
INSERT INTO `waypoint_data` (`id`,`point`,`position_x`,`position_y`,`position_z`,`orientation`,`delay`,`move_type`,`action`,`action_chance`) VALUES
(977840,1,-1788.27,-1519,78.1863,0,0,0,0,100),
(977840,2,-1784.72,-1520.39,78.1863,0,0,0,0,100),
(977840,3,-1783.05,-1523.72,78.1863,0,0,0,0,100),
(977840,4,-1780.1,-1524.22,78.6499,0,0,0,0,100),
(977840,5,-1774.89,-1523.82,80.1499,0,0,0,0,100),
(977840,6,-1771.85,-1521.67,81.3832,0,0,0,0,100),
(977840,7,-1767.57,-1518.64,82.9815,0,0,0,0,100),
(977840,8,-1766.16,-1513.57,84.4143,0,0,0,0,100),
(977840,9,-1765.98,-1509.88,84.7859,0,0,0,0,100),
(977840,10,-1767.61,-1506.53,84.853,0,0,0,0,100),
(977840,11,-1765.95,-1509.83,84.7891,0,0,0,0,100),
(977840,12,-1766.62,-1514.29,84.2363,0,0,0,0,100),
(977840,13,-1768.31,-1517.6,83.1145,0,0,0,0,100),
(977840,14,-1771.25,-1520.99,81.6431,0,0,0,0,100),
(977840,15,-1775,-1523.43,80.1471,0,0,0,0,100),
(977840,16,-1779.46,-1523.91,78.7486,0,0,0,0,100),
(977840,17,-1783.82,-1522.89,78.1863,0,0,0,0,100),
(977840,18,-1785.27,-1519.46,78.1863,0,0,0,0,100),
(977840,19,-1788.21,-1519.05,78.1863,0,0,0,0,100),
(977840,20,-1789.42,-1515.55,78.3025,0,0,0,0,100),
(977840,21,-1789.68,-1511.11,79.0665,0,0,0,0,100),
(977840,22,-1789,-1508.22,80.1255,0,0,0,0,100),
(977840,23,-1787.67,-1505.53,81.0009,0,0,0,0,100),
(977840,24,-1786.77,-1503.51,81.4018,0,0,0,0,100),
(977840,25,-1788.09,-1505.31,80.9758,0,0,0,0,100),
(977840,26,-1789.39,-1508.83,79.8506,0,0,0,0,100),
(977840,27,-1790.02,-1513.63,78.5389,0,0,0,0,100),
(977840,28,-1790.29,-1515.86,78.3005,0,0,0,0,100);

-- 97788: AzerothCore 11663 path 116630 (10 nodes, 92 yd round), from its node 2
UPDATE `creature` SET `MovementType`=2,`spawndist`=0 WHERE `guid`=97788 AND `id`=2569;
DELETE FROM `creature_addon` WHERE `guid`=97788;
INSERT INTO `creature_addon` (`guid`,`path_id`,`mount`,`bytes1`,`bytes2`,`emote`,`auras`) VALUES
(97788,977880,0,0,1,0,NULL);
DELETE FROM `waypoint_data` WHERE `id`=977880;
INSERT INTO `waypoint_data` (`id`,`point`,`position_x`,`position_y`,`position_z`,`orientation`,`delay`,`move_type`,`action`,`action_chance`) VALUES
(977880,1,-1768.24,-1501.9,99.3354,0,0,0,0,100),
(977880,2,-1763.09,-1509.66,99.3457,0,0,0,0,100),
(977880,3,-1762.97,-1517.72,99.3718,0,0,0,0,100),
(977880,4,-1770.21,-1525.2,99.3559,0,0,0,0,100),
(977880,5,-1781.29,-1525.74,99.3695,0,0,0,0,100),
(977880,6,-1788.15,-1520.14,99.3564,0,0,0,0,100),
(977880,7,-1790.63,-1507.73,99.3566,0,0,0,0,100),
(977880,8,-1788.58,-1499.13,99.3781,0,0,0,0,100),
(977880,9,-1777.31,-1495.27,99.3717,0,0,0,0,100),
(977880,10,-1773.57,-1498.49,99.3066,0,0,0,0,100);
