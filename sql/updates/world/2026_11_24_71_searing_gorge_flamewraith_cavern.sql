-- Searing Gorge, the Flamewraith cavern below the Slag Pit (Minions of Calcinder 28061: kill 6): twelve Searing Flamewraiths on
-- their sniffed spots, six of them walking their sniffed rounds, instead of 34 with four piled within 3 yd of one another.
-- Legion: 34 spawns of 47463 (respawn 300 s, all wandering 3-7 yd, no path): the LoA layer plus a second band, so 178143 / 178759 /
-- 179001 / 179131 stand within 3 yd of each other and 178142/178983, 178997/179115 in pairs. TDB 4.4.2 = 12.1.0 has 12 (359766-
-- 359777, respawn 120 s): six on waypoint paths 28781280-28781680 (8-20 nodes), six wandering 5 yd.
-- Sourced: the TDB spots, paths, wander and respawn. Ours: each TDB spot takes the nearest Legion spawn (each used once; 0.6 to 38 yd
-- from it) and moves onto the spot; the path ids are guid * 10. MoP (mop_world) has 12 on the LoA spots instead, respawn 60 s and four
-- paths of its own: not taken.
-- Legion rows removed: creature 178142 178143 178144 178594 178601 178759 178760 178764 178767 178770 178771 178983 178985 178993 179115 179117 179123 179126 179131 179132 179133 179139 (22 extra flamewraiths; none has an addon, pool, game event, formation, linked respawn, guid SmartAI
-- row or condition, and no other section's draft names one).
-- Overwritten: the 12 kept spawns' position, spawntimesecs 300 -> 120, spawndist and MovementType as the TDB (listed per row).
-- New: creature_addon for the six path spawns, waypoint_data of their six paths.
DELETE FROM `creature` WHERE `id`=47463 AND `guid` IN (178142,178143,178144,178594,178601,178759,178760,178764,178767,178770,178771,178983,178985,178993,179115,179117,179123,179126,179131,179132,179133,179139);
UPDATE `creature` SET `position_x`=-6437.63, `position_y`=-1436.27, `position_z`=143.785, `orientation`=5.3868, `spawntimesecs`=120, `spawndist`=0, `MovementType`=2, `currentwaypoint`=0 WHERE `guid`=178599 AND `id`=47463;  -- TDB 359766 (moved 38.2 yd)
UPDATE `creature` SET `position_x`=-6502.56, `position_y`=-1301.53, `position_z`=137.925, `orientation`=2.62784, `spawntimesecs`=120, `spawndist`=0, `MovementType`=2, `currentwaypoint`=0 WHERE `guid`=179122 AND `id`=47463;  -- TDB 359767 (moved 8.4 yd)
UPDATE `creature` SET `position_x`=-6464.62, `position_y`=-1325.38, `position_z`=130.46, `orientation`=1.11494, `spawntimesecs`=120, `spawndist`=0, `MovementType`=2, `currentwaypoint`=0 WHERE `guid`=178963 AND `id`=47463;  -- TDB 359768 (moved 24.8 yd)
UPDATE `creature` SET `position_x`=-6678.35, `position_y`=-1430.83, `position_z`=166.428, `orientation`=5.15266, `spawntimesecs`=120, `spawndist`=0, `MovementType`=2, `currentwaypoint`=0 WHERE `guid`=178763 AND `id`=47463;  -- TDB 359769 (moved 29.7 yd)
UPDATE `creature` SET `position_x`=-6529.76, `position_y`=-1404.27, `position_z`=151.375, `orientation`=6.23951, `spawntimesecs`=120, `spawndist`=0, `MovementType`=2, `currentwaypoint`=0 WHERE `guid`=179118 AND `id`=47463;  -- TDB 359770 (moved 12.1 yd)
UPDATE `creature` SET `position_x`=-6472.92, `position_y`=-1461.78, `position_z`=149.465, `orientation`=0.375205, `spawntimesecs`=120, `spawndist`=0, `MovementType`=2, `currentwaypoint`=0 WHERE `guid`=179127 AND `id`=47463;  -- TDB 359771 (moved 0.6 yd)
UPDATE `creature` SET `position_x`=-6417.43, `position_y`=-1332.71, `position_z`=136.456, `orientation`=1.04389, `spawntimesecs`=120, `spawndist`=5, `MovementType`=1, `currentwaypoint`=0 WHERE `guid`=179114 AND `id`=47463;  -- TDB 359772 (moved 1.7 yd)
UPDATE `creature` SET `position_x`=-6420.75, `position_y`=-1388.87, `position_z`=139.702, `orientation`=4.90086, `spawntimesecs`=120, `spawndist`=5, `MovementType`=1, `currentwaypoint`=0 WHERE `guid`=178598 AND `id`=47463;  -- TDB 359773 (moved 6.7 yd)
UPDATE `creature` SET `position_x`=-6477.03, `position_y`=-1412.27, `position_z`=147.506, `orientation`=2.50665, `spawntimesecs`=120, `spawndist`=5, `MovementType`=1, `currentwaypoint`=0 WHERE `guid`=178602 AND `id`=47463;  -- TDB 359774 (moved 2.1 yd)
UPDATE `creature` SET `position_x`=-6501.77, `position_y`=-1453.23, `position_z`=148.682, `orientation`=3.7566, `spawntimesecs`=120, `spawndist`=5, `MovementType`=1, `currentwaypoint`=0 WHERE `guid`=178997 AND `id`=47463;  -- TDB 359775 (moved 5.5 yd)
UPDATE `creature` SET `position_x`=-6611.61, `position_y`=-1458.28, `position_z`=167.33, `orientation`=4.1554, `spawntimesecs`=120, `spawndist`=5, `MovementType`=1, `currentwaypoint`=0 WHERE `guid`=179001 AND `id`=47463;  -- TDB 359776 (moved 9.6 yd)
UPDATE `creature` SET `position_x`=-6653.52, `position_y`=-1494.26, `position_z`=167.738, `orientation`=1.55956, `spawntimesecs`=120, `spawndist`=5, `MovementType`=1, `currentwaypoint`=0 WHERE `guid`=179130 AND `id`=47463;  -- TDB 359777 (moved 2.9 yd)
DELETE FROM `creature_addon` WHERE `guid` IN (178599,179122,178963,178763,179118,179127);
INSERT INTO `creature_addon` (`guid`,`path_id`,`mount`,`bytes1`,`bytes2`,`emote`,`auras`) VALUES
(178599,1785990,0,0,1,0,''),
(179122,1791220,0,0,1,0,''),
(178963,1789630,0,0,1,0,''),
(178763,1787630,0,0,1,0,''),
(179118,1791180,0,0,1,0,''),
(179127,1791270,0,0,1,0,'');
DELETE FROM `waypoint_data` WHERE `id` IN (1785990,1791220,1789630,1787630,1791180,1791270);
INSERT INTO `waypoint_data` (`id`,`point`,`position_x`,`position_y`,`position_z`,`orientation`,`delay`,`move_type`,`action`,`action_chance`,`wpguid`) VALUES
(1785990,1,-6437.63,-1436.27,143.785,0,0,0,0,100,0),
(1785990,2,-6449.31,-1421.66,144.566,0,0,0,0,100,0),
(1785990,3,-6462.03,-1409.35,144.934,0,0,0,0,100,0),
(1785990,4,-6477.68,-1396.75,145.443,0,0,0,0,100,0),
(1785990,5,-6499.46,-1378.97,143.653,0,0,0,0,100,0),
(1785990,6,-6477.68,-1396.75,145.443,0,0,0,0,100,0),
(1785990,7,-6462.03,-1409.35,144.934,0,0,0,0,100,0),
(1785990,8,-6449.31,-1421.66,144.566,0,0,0,0,100,0),
(1791220,1,-6502.56,-1301.53,137.925,0,0,0,0,100,0),
(1791220,2,-6489.69,-1303.8,135.979,0,0,0,0,100,0),
(1791220,3,-6470.64,-1307.98,131.689,0,0,0,0,100,0),
(1791220,4,-6448.49,-1320.48,130.29,0,0,0,0,100,0),
(1791220,5,-6433.3,-1337.73,137.951,0,0,0,0,100,0),
(1791220,6,-6417.97,-1346.56,138.826,0,0,0,0,100,0),
(1791220,7,-6401.33,-1359,136.485,0,0,0,0,100,0),
(1791220,8,-6417.97,-1346.56,138.826,0,0,0,0,100,0),
(1791220,9,-6433.3,-1337.73,137.951,0,0,0,0,100,0),
(1791220,10,-6448.49,-1320.48,130.29,0,0,0,0,100,0),
(1791220,11,-6470.64,-1307.98,131.689,0,0,0,0,100,0),
(1791220,12,-6489.69,-1303.8,135.979,0,0,0,0,100,0),
(1789630,1,-6464.62,-1325.38,130.46,0,0,0,0,100,0),
(1789630,2,-6482.88,-1340.96,132.699,0,0,0,0,100,0),
(1789630,3,-6496.4,-1371.52,141.223,0,0,0,0,100,0),
(1789630,4,-6509.56,-1398.36,147.568,0,0,0,0,100,0),
(1789630,5,-6519.96,-1412.57,149.845,0,0,0,0,100,0),
(1789630,6,-6509.56,-1398.36,147.568,0,0,0,0,100,0),
(1789630,7,-6496.4,-1371.52,141.223,0,0,0,0,100,0),
(1789630,8,-6482.88,-1340.96,132.699,0,0,0,0,100,0),
(1787630,1,-6678.35,-1430.83,166.428,0,0,0,0,100,0),
(1787630,2,-6667.74,-1453.35,166.003,0,0,0,0,100,0),
(1787630,3,-6654.9,-1467.21,168.01,0,0,0,0,100,0),
(1787630,4,-6640.4,-1474.09,167.667,0,0,0,0,100,0),
(1787630,5,-6623.37,-1476.31,167.115,0,0,0,0,100,0),
(1787630,6,-6602.77,-1469.67,166.02,0,0,0,0,100,0),
(1787630,7,-6623.37,-1476.31,167.115,0,0,0,0,100,0),
(1787630,8,-6640.4,-1474.09,167.667,0,0,0,0,100,0),
(1787630,9,-6654.9,-1467.21,168.01,0,0,0,0,100,0),
(1787630,10,-6667.74,-1453.35,166.003,0,0,0,0,100,0),
(1791180,1,-6529.76,-1404.27,151.375,0,0,0,0,100,0),
(1791180,2,-6557.22,-1403.07,156.821,0,0,0,0,100,0),
(1791180,3,-6567.78,-1430.39,162.59,0,0,0,0,100,0),
(1791180,4,-6582.63,-1444.13,165.907,0,0,0,0,100,0),
(1791180,5,-6589.78,-1459.51,165.599,0,0,0,0,100,0),
(1791180,6,-6583.51,-1470.7,161.644,0,0,0,0,100,0),
(1791180,7,-6566.38,-1472.49,154.992,0,0,0,0,100,0),
(1791180,8,-6548.24,-1468.58,149.839,0,0,0,0,100,0),
(1791180,9,-6526.77,-1461.91,147.317,0,0,0,0,100,0),
(1791180,10,-6510.17,-1458.73,146.975,0,0,0,0,100,0),
(1791180,11,-6526.77,-1461.91,147.317,0,0,0,0,100,0),
(1791180,12,-6548.24,-1468.58,149.839,0,0,0,0,100,0),
(1791180,13,-6566.38,-1472.49,154.992,0,0,0,0,100,0),
(1791180,14,-6583.51,-1470.7,161.644,0,0,0,0,100,0),
(1791180,15,-6589.78,-1459.51,165.599,0,0,0,0,100,0),
(1791180,16,-6582.63,-1444.13,165.907,0,0,0,0,100,0),
(1791180,17,-6567.78,-1430.39,162.59,0,0,0,0,100,0),
(1791180,18,-6557.22,-1403.07,156.821,0,0,0,0,100,0),
(1791270,1,-6472.92,-1461.78,149.465,0,0,0,0,100,0),
(1791270,2,-6462.51,-1457.68,149.227,0,0,0,0,100,0),
(1791270,3,-6454.49,-1448.42,146.491,0,0,0,0,100,0),
(1791270,4,-6447.68,-1432.29,144.766,0,0,0,0,100,0),
(1791270,5,-6434.4,-1413.64,142.67,0,0,0,0,100,0),
(1791270,6,-6418.41,-1403.4,140.363,0,0,0,0,100,0),
(1791270,7,-6402.68,-1396.88,138.667,0,0,0,0,100,0),
(1791270,8,-6390.85,-1389.92,138.072,0,0,0,0,100,0),
(1791270,9,-6387.33,-1378.43,137.712,0,0,0,0,100,0),
(1791270,10,-6388.15,-1365.94,136.108,0,0,0,0,100,0),
(1791270,11,-6390.51,-1350.63,132.404,0,0,0,0,100,0),
(1791270,12,-6388.15,-1365.94,136.108,0,0,0,0,100,0),
(1791270,13,-6387.33,-1378.43,137.712,0,0,0,0,100,0),
(1791270,14,-6390.85,-1389.92,138.072,0,0,0,0,100,0),
(1791270,15,-6402.68,-1396.88,138.667,0,0,0,0,100,0),
(1791270,16,-6418.41,-1403.4,140.363,0,0,0,0,100,0),
(1791270,17,-6434.4,-1413.64,142.67,0,0,0,0,100,0),
(1791270,18,-6447.68,-1432.29,144.766,0,0,0,0,100,0),
(1791270,19,-6454.49,-1448.42,146.491,0,0,0,0,100,0),
(1791270,20,-6462.51,-1457.68,149.227,0,0,0,0,100,0);
