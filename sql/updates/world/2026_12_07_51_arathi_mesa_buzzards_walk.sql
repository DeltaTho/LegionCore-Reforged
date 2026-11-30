-- Arathi Highlands: the Mesa Buzzards (Young 2578, Mesa 2579, Elder 2580) walk the plains and the mesa slopes instead of
-- standing still.
--
-- Cause: all 38 spawns in world_legion are static (MovementType 0, spawndist 0), as in TDB 4.4.2 and TDB 12.1, which store
-- them without path, addon or formation.
--
-- Sources (no quest use, no C++ or guid script, no formation; the SmartAI of 2579/2580 only casts Fevered Fatigue in combat):
--  - AzerothCore: every spawn wanders on the ground (2578 18/18: 12 at 10 yd, 5 at 5; 2579 14/14: 8 at 10, 6 at 5; 2580 8/8,
--    mostly 3).
--  - MoP: 2578 9 of 19 on MovementType 2 paths, 2579 13/13 (5 paths), 2580 9/9 (5 paths). The paths are ground walks, not
--    flights: every node is at ground height (path 160579 climbs from 46.8 to 61.4 along the slope), move_flag 0 (walk), no
--    fly flag. TDB 12.1 has no creature_template_movement row for them; MoP's is Ground 1 / Flight 2 (may fly, does not).
--    So nobody flies them in circles. Legion's own template row for 2578 (Ground 0, Flight 1, from UWOW) is left as it is:
--    RandomMovementGenerator keeps a flyer's height above the ground, which is about 0 for these ground spawns.
-- Change:
--  - Three spawns lie on a MoP path (a node within 6 yd of the spawn, the path 10+ yd long) and walk it: 2579 97643 MoP
--    160579 (34 nodes, up the slope and back; MoP walks a second buzzard on the reverse, 191530), 2578 97482 MoP 160438 and
--    97922 MoP 160269. MoP's nodes walk one way and jump straight back; here the path returns over the same nodes, starts at
--    the node after the spawn spot, and nodes under 1.5 yd apart are merged. Walk (move_type 0), path id = guid * 10,
--    bytes2 from the template addon (2578: 1).
--  - The other MoP paths start 16-110 yd from any Legion spawn of the entry (MoP's layout differs) and are not used.
--  - Every other spawn wanders the distance of the nearest AzerothCore spawn of its entry within 25 yd (3 raised to 5), else
--    the entry's most common AzerothCore distance (2578/2579: 10, 2580: 5).

UPDATE `creature` SET `MovementType`=1,`spawndist`=5 WHERE `id`=2578 AND `MovementType`=0 AND `guid` IN
(97849,97876,97919);
UPDATE `creature` SET `MovementType`=1,`spawndist`=10 WHERE `id`=2578 AND `MovementType`=0 AND `guid` IN
(97089,97096,97207,97213,97216,97246,97326,97400,97486,97847,97870,97890,97899);
-- 97482: MoP path 160438 (9 nodes), from the node after its spawn spot (MoP node 7)
UPDATE `creature` SET `MovementType`=2,`spawndist`=0 WHERE `guid`=97482 AND `id`=2578;
DELETE FROM `creature_addon` WHERE `guid`=97482;
INSERT INTO `creature_addon` (`guid`,`path_id`,`mount`,`bytes1`,`bytes2`,`emote`,`auras`) VALUES
(97482,974820,0,0,1,0,NULL);
DELETE FROM `waypoint_data` WHERE `id`=974820;
INSERT INTO `waypoint_data` (`id`,`point`,`position_x`,`position_y`,`position_z`,`orientation`,`delay`,`move_type`,`action`,`action_chance`) VALUES
(974820,1,-1603.22,-2429.02,84.4498,0,0,0,0,100),
(974820,2,-1606.64,-2431.1,83.3248,0,0,0,0,100),
(974820,3,-1610.05,-2433.19,82.0748,0,0,0,0,100),
(974820,4,-1613.46,-2435.27,80.8897,0,0,0,0,100),
(974820,5,-1622,-2440.49,79.8897,0,0,0,0,100),
(974820,6,-1628.93,-2443.83,78.2647,0,0,0,0,100),
(974820,7,-1622,-2440.49,79.8897,0,0,0,0,100),
(974820,8,-1613.46,-2435.27,80.8897,0,0,0,0,100),
(974820,9,-1610.05,-2433.19,82.0748,0,0,0,0,100),
(974820,10,-1606.64,-2431.1,83.3248,0,0,0,0,100);
-- 97922: MoP path 160269 (16 nodes), from the node after its spawn spot (MoP node 3)
UPDATE `creature` SET `MovementType`=2,`spawndist`=0 WHERE `guid`=97922 AND `id`=2578;
DELETE FROM `creature_addon` WHERE `guid`=97922;
INSERT INTO `creature_addon` (`guid`,`path_id`,`mount`,`bytes1`,`bytes2`,`emote`,`auras`) VALUES
(97922,979220,0,0,1,0,NULL);
DELETE FROM `waypoint_data` WHERE `id`=979220;
INSERT INTO `waypoint_data` (`id`,`point`,`position_x`,`position_y`,`position_z`,`orientation`,`delay`,`move_type`,`action`,`action_chance`) VALUES
(979220,1,-1071.34,-1590.59,46.9396,0,0,0,0,100),
(979220,2,-1062.42,-1595.12,46.2992,0,0,0,0,100),
(979220,3,-1059.74,-1596.48,46.9242,0,0,0,0,100),
(979220,4,-1052.6,-1600.1,47.6584,0,0,0,0,100),
(979220,5,-1048.14,-1602.37,43.6584,0,0,0,0,100),
(979220,6,-1043.67,-1604.63,44.2834,0,0,0,0,100),
(979220,7,-1040.53,-1606.23,44.7834,0,0,0,0,100),
(979220,8,-1043.67,-1604.63,44.2834,0,0,0,0,100),
(979220,9,-1048.14,-1602.37,43.6584,0,0,0,0,100),
(979220,10,-1052.6,-1600.1,47.6584,0,0,0,0,100),
(979220,11,-1059.74,-1596.48,46.9242,0,0,0,0,100),
(979220,12,-1062.42,-1595.12,46.2992,0,0,0,0,100),
(979220,13,-1071.34,-1590.59,46.9396,0,0,0,0,100),
(979220,14,-1080.27,-1586.06,46.3146,0,0,0,0,100);
UPDATE `creature` SET `MovementType`=1,`spawndist`=10 WHERE `id`=2579 AND `MovementType`=0 AND `guid` IN
(96951,96977,96984,97318,97319,97409,97514,97527,97549,97562,97906);
-- 97643: MoP path 160579 (34 nodes), from the node after its spawn spot (MoP node 21)
UPDATE `creature` SET `MovementType`=2,`spawndist`=0 WHERE `guid`=97643 AND `id`=2579;
DELETE FROM `creature_addon` WHERE `guid`=97643;
INSERT INTO `creature_addon` (`guid`,`path_id`,`mount`,`bytes1`,`bytes2`,`emote`,`auras`) VALUES
(97643,976430,0,0,0,0,NULL);
DELETE FROM `waypoint_data` WHERE `id`=976430;
INSERT INTO `waypoint_data` (`id`,`point`,`position_x`,`position_y`,`position_z`,`orientation`,`delay`,`move_type`,`action`,`action_chance`) VALUES
(976430,1,-889.584,-2380.73,57.9201,0,0,0,0,100),
(976430,2,-887.5,-2382.29,58.1701,0,0,0,0,100),
(976430,3,-883.334,-2384.38,58.6701,0,0,0,0,100),
(976430,4,-879.166,-2391.67,59.2951,0,0,0,0,100),
(976430,5,-875.963,-2394.06,59.9201,0,0,0,0,100),
(976430,6,-870.834,-2397.92,60.5451,0,0,0,0,100),
(976430,7,-866.666,-2397.92,60.7951,0,0,0,0,100),
(976430,8,-862.5,-2398.96,61.2755,0,0,0,0,100),
(976430,9,-866.666,-2397.92,60.7951,0,0,0,0,100),
(976430,10,-870.834,-2397.92,60.5451,0,0,0,0,100),
(976430,11,-875.963,-2394.06,59.9201,0,0,0,0,100),
(976430,12,-879.166,-2391.67,59.2951,0,0,0,0,100),
(976430,13,-883.334,-2384.38,58.6701,0,0,0,0,100),
(976430,14,-887.5,-2382.29,58.1701,0,0,0,0,100),
(976430,15,-889.584,-2380.73,57.9201,0,0,0,0,100),
(976430,16,-891.666,-2378.13,57.5451,0,0,0,0,100),
(976430,17,-893.75,-2375,57.2951,0,0,0,0,100),
(976430,18,-896.875,-2370.83,56.6701,0,0,0,0,100),
(976430,19,-898.438,-2368.75,56.5451,0,0,0,0,100),
(976430,20,-901.041,-2366.67,55.584,0,0,0,0,100),
(976430,21,-902.871,-2364.01,55.2785,0,0,0,0,100),
(976430,22,-905.703,-2359.89,53.7785,0,0,0,0,100),
(976430,23,-906.836,-2358.24,52.6535,0,0,0,0,100),
(976430,24,-907.969,-2356.59,51.5285,0,0,0,0,100),
(976430,25,-909.102,-2354.95,50.4035,0,0,0,0,100),
(976430,26,-910.234,-2353.3,49.5285,0,0,0,0,100),
(976430,27,-911.367,-2351.65,48.4035,0,0,0,0,100),
(976430,28,-912.5,-2350,47.4035,0,0,0,0,100),
(976430,29,-916.666,-2345.83,47.4035,0,0,0,0,100),
(976430,30,-924.386,-2339.44,46.7785,0,0,0,0,100),
(976430,31,-916.666,-2345.83,47.4035,0,0,0,0,100),
(976430,32,-912.5,-2350,47.4035,0,0,0,0,100),
(976430,33,-911.367,-2351.65,48.4035,0,0,0,0,100),
(976430,34,-910.234,-2353.3,49.5285,0,0,0,0,100),
(976430,35,-909.102,-2354.95,50.4035,0,0,0,0,100),
(976430,36,-907.969,-2356.59,51.5285,0,0,0,0,100),
(976430,37,-906.836,-2358.24,52.6535,0,0,0,0,100),
(976430,38,-905.703,-2359.89,53.7785,0,0,0,0,100),
(976430,39,-902.871,-2364.01,55.2785,0,0,0,0,100),
(976430,40,-901.041,-2366.67,55.584,0,0,0,0,100),
(976430,41,-898.438,-2368.75,56.5451,0,0,0,0,100),
(976430,42,-896.875,-2370.83,56.6701,0,0,0,0,100),
(976430,43,-893.75,-2375,57.2951,0,0,0,0,100),
(976430,44,-891.666,-2378.13,57.5451,0,0,0,0,100);
UPDATE `creature` SET `MovementType`=1,`spawndist`=5 WHERE `id`=2580 AND `MovementType`=0 AND `guid` IN
(96932,97582,97681,97789,97790,97791,97793,97794);
