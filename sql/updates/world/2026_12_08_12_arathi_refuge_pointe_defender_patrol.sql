-- Arathi Highlands: Refuge Pointe Defender 97480 patrols the road up the hill west of Refuge Pointe instead of standing.
--
-- Cause: static in world_legion (MovementType 0, no path), as in TDB 4.4.2 and TDB 12.1.
-- Source: AzerothCore 11987 walks path 119870 (MovementType 2, move_type 0 walk, no delays, no formation): from the gate up
-- the road to -1373 -2452 and back. 97480 stands 0.2 yd off its line (2.2 yd from node 17, facing node 1). The defenders on
-- the road (Legion/TDB, 5-6 yd from nodes 4 and 16) stand at the nodes' heights, and MoP's waypoint paths 217311 and
-- 1608550 run along nodes 5-15 within 1-4 yd and 1 yd of height: the road is unchanged in Cataclysm terrain.
-- Not used elsewhere: no quest, condition, pool, game event, formation, C++ or guid SmartAI uses the guid; 10696's SmartAI
-- only casts Shoot / Defensive Stance / Shield Bash in combat.
-- Change: the closed AzerothCore loop, starting at node 1 (the node after the spawn spot in its facing). Path id = guid * 10;
-- bytes2 257 copied from the template addon (a guid addon replaces it).

-- 97480: AzerothCore 11987 path 119870 (17 nodes, 234 yd round), from its node 1
UPDATE `creature` SET `MovementType`=2,`spawndist`=0 WHERE `guid`=97480 AND `id`=10696;
DELETE FROM `creature_addon` WHERE `guid`=97480;
INSERT INTO `creature_addon` (`guid`,`path_id`,`mount`,`bytes1`,`bytes2`,`emote`,`auras`) VALUES
(97480,974800,0,0,257,0,NULL);
DELETE FROM `waypoint_data` WHERE `id`=974800;
INSERT INTO `waypoint_data` (`id`,`point`,`position_x`,`position_y`,`position_z`,`orientation`,`delay`,`move_type`,`action`,`action_chance`) VALUES
(974800,1,-1271,-2491.21,23.4325,0,0,0,0,100),
(974800,2,-1277.73,-2483.71,26.9696,0,0,0,0,100),
(974800,3,-1286.51,-2474.01,32.1496,0,0,0,0,100),
(974800,4,-1298.83,-2464.31,37.4132,0,0,0,0,100),
(974800,5,-1313.4,-2459.59,41.8536,0,0,0,0,100),
(974800,6,-1326.28,-2452.06,44.2271,0,0,0,0,100),
(974800,7,-1338.21,-2448.97,46.7328,0,0,0,0,100),
(974800,8,-1350.12,-2448.01,49.6837,0,0,0,0,100),
(974800,9,-1362.37,-2451.28,51.755,0,0,0,0,100),
(974800,10,-1373.58,-2452.05,53.6824,0,0,0,0,100),
(974800,11,-1362.04,-2451.31,51.6703,0,0,0,0,100),
(974800,12,-1345.84,-2446.86,48.7189,0,0,0,0,100),
(974800,13,-1331.67,-2450.23,45.3627,0,0,0,0,100),
(974800,14,-1317.4,-2457.55,42.5175,0,0,0,0,100),
(974800,15,-1307.09,-2461.93,39.8764,0,0,0,0,100),
(974800,16,-1291.86,-2469.87,34.4458,0,0,0,0,100),
(974800,17,-1278.55,-2483.99,27.0582,0,0,0,0,100);
