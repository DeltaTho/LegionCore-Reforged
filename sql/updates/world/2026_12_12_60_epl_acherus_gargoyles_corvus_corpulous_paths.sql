-- Eastern Plaguelands, Acherus: The Ebon Hold over Light's Hope (map 0): seven Vigilant Gargoyles 29239 fly their rounds between
-- the hold's perches and circle its halls, Master Siegesmith Corvus 28500 paces his forge and Corpulous 29205 walks the ring
-- floor, instead of all standing frozen.
-- Cause: world_legion stores every map-0 Acherus spawn of the three static (MovementType 0, no path).
-- Sources: TDB 12.1 (retail sniff) moves all of them: the eight map-0 gargoyles 125826-125833 (guid addon paths 10066080-10066640),
-- Corvus (template addon path 10286160) and Corpulous 125759 (path 10060720). Each Legion spawn below lies on one of those paths,
-- caught by the sniff mid-flight or at a perch: 127982 exactly on 10066080 node 7 (a perch), 128044 on 10066480 node 1 (0.8 yd,
-- TDB's own spawn spot), 128076 on 10066560 node 1 (0.0 yd, TDB's own spawn spot); 128047 1.98 yd from leg 8-9 of 10066400,
-- 128048 2.81 yd from leg 7-1 of 10066320, 128049 1.70 yd from leg 4-5 of 10066640 (each at that circle's exact height), 128079
-- 2.87 yd from leg 8-9 of 10066240; Corvus 128113 1.14 yd from leg 7-8 of 10286160; Corpulous 127978 1.45 yd from leg 4-5 of
-- 10060720. Each sniffed facing points along its leg (or is the perch node's facing).
-- Not used elsewhere: no quest objective, pool, game event, formation, linked respawn, condition, C++ or SmartAI uses these guids
-- or entries (Corvus ends quest 12625; a walker pauses for players, as in TDB). The DK start's map-609 copies (Corvus 71164,
-- Corpulous 71064) are not touched.
-- Ours: each path starts at the node after the spawn spot (the leg's end; at a perch, the first node off it). TDB's repeated nodes
-- on one spot (a perch wait split as 10 s + 3 s and so on) are merged into one node with the summed delay, so no zero-length leg is
-- sent. move_type 0 instead of TDB's legacy 2 (LAND, which in this core sets the ground anim tier on every leg and halts at every
-- node); the gargoyles fly anyway (creature_template_movement Flight 1). TDB's empty facings stay 0. Path id = guid * 10; the guid
-- addon copies the template addon (gargoyles bytes1 9 / bytes2 1, Corvus bytes2 1, Corpulous bytes2 257), since a guid addon
-- replaces it whole.
-- Skipped: gargoyle 128108 (2386.5, -5591.9) is 10 yd from the end of TDB's open 4-node path 10066160 and on none of its legs.

-- 127982: TDB 12.1 path 10066080 (13 nodes, 10 after merging repeated spots), from its node 9
UPDATE `creature` SET `MovementType`=2,`spawndist`=0 WHERE `guid`=127982 AND `id`=29239 AND `map`=0;
DELETE FROM `creature_addon` WHERE `guid`=127982;
INSERT INTO `creature_addon` (`guid`,`path_id`,`mount`,`bytes1`,`bytes2`,`emote`,`auras`) VALUES
(127982,1279820,0,9,1,0,NULL);
DELETE FROM `waypoint_data` WHERE `id`=1279820;
INSERT INTO `waypoint_data` (`id`,`point`,`position_x`,`position_y`,`position_z`,`orientation`,`delay`,`move_type`,`action`,`action_chance`,`wpguid`) VALUES
(1279820,1,2463.19,-5545.83,455.546,0,0,0,0,100,0),
(1279820,2,2449.12,-5599.83,455.546,0,0,0,0,100,0),
(1279820,3,2440.7,-5639.31,450.32,0,0,0,0,100,0),
(1279820,4,2437.7,-5653.26,447.963,0,0,0,0,100,0),
(1279820,5,2434.21,-5662.73,444.346,0.820305,68000,0,0,100,0),
(1279820,6,2437.7,-5653.26,447.963,0,0,0,0,100,0),
(1279820,7,2440.7,-5639.31,450.32,0,0,0,0,100,0),
(1279820,8,2449.12,-5599.83,455.546,0,0,0,0,100,0),
(1279820,9,2463.19,-5545.83,455.546,0,0,0,0,100,0),
(1279820,10,2462.16,-5519.81,445.019,5.09636,93000,0,0,100,0);

-- 128044: TDB 12.1 path 10066480 (10 nodes, 8 after merging repeated spots), from its node 3
UPDATE `creature` SET `MovementType`=2,`spawndist`=0 WHERE `guid`=128044 AND `id`=29239 AND `map`=0;
DELETE FROM `creature_addon` WHERE `guid`=128044;
INSERT INTO `creature_addon` (`guid`,`path_id`,`mount`,`bytes1`,`bytes2`,`emote`,`auras`) VALUES
(128044,1280440,0,9,1,0,NULL);
DELETE FROM `waypoint_data` WHERE `id`=1280440;
INSERT INTO `waypoint_data` (`id`,`point`,`position_x`,`position_y`,`position_z`,`orientation`,`delay`,`move_type`,`action`,`action_chance`,`wpguid`) VALUES
(1280440,1,2440.2,-5553.77,447.152,0,0,0,0,100,0),
(1280440,2,2479.28,-5579.33,458.901,0,0,0,0,100,0),
(1280440,3,2508.33,-5596.56,458.901,0,0,0,0,100,0),
(1280440,4,2534.25,-5595.29,445.207,3.49066,58000,0,0,100,0),
(1280440,5,2508.33,-5596.56,458.901,0,0,0,0,100,0),
(1280440,6,2479.28,-5579.33,458.901,0,0,0,0,100,0),
(1280440,7,2440.2,-5553.77,447.152,0,0,0,0,100,0),
(1280440,8,2430.07,-5548.54,444.124,5.23599,43000,0,0,100,0);

-- 128047: TDB 12.1 path 10066400 (14 nodes, 14 after merging repeated spots), from its node 9
UPDATE `creature` SET `MovementType`=2,`spawndist`=0 WHERE `guid`=128047 AND `id`=29239 AND `map`=0;
DELETE FROM `creature_addon` WHERE `guid`=128047;
INSERT INTO `creature_addon` (`guid`,`path_id`,`mount`,`bytes1`,`bytes2`,`emote`,`auras`) VALUES
(128047,1280470,0,9,1,0,NULL);
DELETE FROM `waypoint_data` WHERE `id`=1280470;
INSERT INTO `waypoint_data` (`id`,`point`,`position_x`,`position_y`,`position_z`,`orientation`,`delay`,`move_type`,`action`,`action_chance`,`wpguid`) VALUES
(1280470,1,2485.81,-5558.36,434.865,0,0,0,0,100,0),
(1280470,2,2486.56,-5585.89,434.865,0,0,0,0,100,0),
(1280470,3,2512.01,-5598.65,434.865,0,0,0,0,100,0),
(1280470,4,2498.43,-5621.79,434.865,0,0,0,0,100,0),
(1280470,5,2473.18,-5621.09,434.865,0,0,0,0,100,0),
(1280470,6,2464.31,-5642.48,434.865,0,0,0,0,100,0),
(1280470,7,2451.7,-5646.18,434.865,0,0,0,0,100,0),
(1280470,8,2439.38,-5633.58,434.865,0,0,0,0,100,0),
(1280470,9,2435.8,-5612.65,434.865,0,0,0,0,100,0),
(1280470,10,2415.5,-5592.08,434.865,0,0,0,0,100,0),
(1280470,11,2420.02,-5564.29,434.865,0,0,0,0,100,0),
(1280470,12,2442.14,-5561.77,434.865,0,0,0,0,100,0),
(1280470,13,2455.83,-5546.95,434.865,0,0,0,0,100,0),
(1280470,14,2473.26,-5540.89,434.865,0,0,0,0,100,0);

-- 128048: TDB 12.1 path 10066320 (7 nodes, 7 after merging repeated spots), from its node 1
UPDATE `creature` SET `MovementType`=2,`spawndist`=0 WHERE `guid`=128048 AND `id`=29239 AND `map`=0;
DELETE FROM `creature_addon` WHERE `guid`=128048;
INSERT INTO `creature_addon` (`guid`,`path_id`,`mount`,`bytes1`,`bytes2`,`emote`,`auras`) VALUES
(128048,1280480,0,9,1,0,NULL);
DELETE FROM `waypoint_data` WHERE `id`=1280480;
INSERT INTO `waypoint_data` (`id`,`point`,`position_x`,`position_y`,`position_z`,`orientation`,`delay`,`move_type`,`action`,`action_chance`,`wpguid`) VALUES
(1280480,1,2483.34,-5565.3,465.364,0,0,0,0,100,0),
(1280480,2,2496.26,-5592,465.364,0,0,0,0,100,0),
(1280480,3,2487.79,-5622.76,465.364,0,0,0,0,100,0),
(1280480,4,2454.34,-5633.35,465.364,0,0,0,0,100,0),
(1280480,5,2425.15,-5610.25,465.364,0,0,0,0,100,0),
(1280480,6,2428.72,-5575.9,465.364,0,0,0,0,100,0),
(1280480,7,2455.77,-5556.59,465.364,0,0,0,0,100,0);

-- 128049: TDB 12.1 path 10066640 (7 nodes, 7 after merging repeated spots), from its node 5
UPDATE `creature` SET `MovementType`=2,`spawndist`=0 WHERE `guid`=128049 AND `id`=29239 AND `map`=0;
DELETE FROM `creature_addon` WHERE `guid`=128049;
INSERT INTO `creature_addon` (`guid`,`path_id`,`mount`,`bytes1`,`bytes2`,`emote`,`auras`) VALUES
(128049,1280490,0,9,1,0,NULL);
DELETE FROM `waypoint_data` WHERE `id`=1280490;
INSERT INTO `waypoint_data` (`id`,`point`,`position_x`,`position_y`,`position_z`,`orientation`,`delay`,`move_type`,`action`,`action_chance`,`wpguid`) VALUES
(1280490,1,2446.33,-5619.12,481.038,0,0,0,0,100,0),
(1280490,2,2468.88,-5620.94,481.038,0,0,0,0,100,0),
(1280490,3,2486.97,-5604.07,481.038,0,0,0,0,100,0),
(1280490,4,2488.31,-5584.39,481.038,0,0,0,0,100,0),
(1280490,5,2454.49,-5564.5,481.038,0,0,0,0,100,0),
(1280490,6,2435.28,-5578,481.038,0,0,0,0,100,0),
(1280490,7,2431.28,-5602.2,481.038,0,0,0,0,100,0);

-- 128076: TDB 12.1 path 10066560 (8 nodes, 6 after merging repeated spots), from its node 3
UPDATE `creature` SET `MovementType`=2,`spawndist`=0 WHERE `guid`=128076 AND `id`=29239 AND `map`=0;
DELETE FROM `creature_addon` WHERE `guid`=128076;
INSERT INTO `creature_addon` (`guid`,`path_id`,`mount`,`bytes1`,`bytes2`,`emote`,`auras`) VALUES
(128076,1280760,0,9,1,0,NULL);
DELETE FROM `waypoint_data` WHERE `id`=1280760;
INSERT INTO `waypoint_data` (`id`,`point`,`position_x`,`position_y`,`position_z`,`orientation`,`delay`,`move_type`,`action`,`action_chance`,`wpguid`) VALUES
(1280760,1,2499.79,-5572.24,447.68,0,0,0,0,100,0),
(1280760,2,2471.41,-5619.1,454.346,0,0,0,0,100,0),
(1280760,3,2458.67,-5667.23,444.355,1.91986,38000,0,0,100,0),
(1280760,4,2471.41,-5619.1,454.346,0,0,0,0,100,0),
(1280760,5,2499.79,-5572.24,447.68,0,0,0,0,100,0),
(1280760,6,2504.88,-5563.37,444.887,3.76991,63000,0,0,100,0);

-- 128079: TDB 12.1 path 10066240 (10 nodes, 8 after merging repeated spots), from its node 9
UPDATE `creature` SET `MovementType`=2,`spawndist`=0 WHERE `guid`=128079 AND `id`=29239 AND `map`=0;
DELETE FROM `creature_addon` WHERE `guid`=128079;
INSERT INTO `creature_addon` (`guid`,`path_id`,`mount`,`bytes1`,`bytes2`,`emote`,`auras`) VALUES
(128079,1280790,0,9,1,0,NULL);
DELETE FROM `waypoint_data` WHERE `id`=1280790;
INSERT INTO `waypoint_data` (`id`,`point`,`position_x`,`position_y`,`position_z`,`orientation`,`delay`,`move_type`,`action`,`action_chance`,`wpguid`) VALUES
(1280790,1,2440.29,-5586.84,449.832,0,0,0,0,100,0),
(1280790,2,2398.94,-5570.21,446.666,0,0,0,0,100,0),
(1280790,3,2391.41,-5567.29,444.372,5.48033,28000,0,0,100,0),
(1280790,4,2398.94,-5570.21,446.666,0,0,0,0,100,0),
(1280790,5,2440.29,-5586.84,449.832,0,0,0,0,100,0),
(1280790,6,2505.82,-5612.69,449.832,0,0,0,0,100,0),
(1280790,7,2529.11,-5619.67,445.193,2.33874,33000,0,0,100,0),
(1280790,8,2505.82,-5612.69,449.832,0,0,0,0,100,0);

-- 128113: TDB 12.1 path 10286160 (15 nodes, 15 after merging repeated spots), from its node 8
UPDATE `creature` SET `MovementType`=2,`spawndist`=0 WHERE `guid`=128113 AND `id`=28500 AND `map`=0;
DELETE FROM `creature_addon` WHERE `guid`=128113;
INSERT INTO `creature_addon` (`guid`,`path_id`,`mount`,`bytes1`,`bytes2`,`emote`,`auras`) VALUES
(128113,1281130,0,0,1,0,'');
DELETE FROM `waypoint_data` WHERE `id`=1281130;
INSERT INTO `waypoint_data` (`id`,`point`,`position_x`,`position_y`,`position_z`,`orientation`,`delay`,`move_type`,`action`,`action_chance`,`wpguid`) VALUES
(1281130,1,2449.72,-5646.9,420.645,0,12000,0,0,100,0),
(1281130,2,2447.02,-5638.45,420.644,0,0,0,0,100,0),
(1281130,3,2435.52,-5638.24,420.644,0,16000,0,0,100,0),
(1281130,4,2436.86,-5641.62,420.644,0,0,0,0,100,0),
(1281130,5,2431.86,-5645.49,420.647,0,12000,0,0,100,0),
(1281130,6,2451.48,-5657.58,420.648,0,10000,0,0,100,0),
(1281130,7,2459.3,-5652.77,420.647,0,0,0,0,100,0),
(1281130,8,2468.15,-5654.19,420.647,0,0,0,0,100,0),
(1281130,9,2466.95,-5656.07,420.648,0,12000,0,0,100,0),
(1281130,10,2465.03,-5651.67,420.646,0,0,0,0,100,0),
(1281130,11,2467.87,-5645.8,420.645,0,0,0,0,100,0),
(1281130,12,2472.52,-5646.79,420.647,0,0,0,0,100,0),
(1281130,13,2472.09,-5647.99,420.646,0,10000,0,0,100,0),
(1281130,14,2469.81,-5646.23,420.645,0,0,0,0,100,0),
(1281130,15,2448.07,-5653.32,420.647,0,0,0,0,100,0);

-- 127978: TDB 12.1 path 10060720 (10 nodes, 10 after merging repeated spots), from its node 5
UPDATE `creature` SET `MovementType`=2,`spawndist`=0 WHERE `guid`=127978 AND `id`=29205 AND `map`=0;
DELETE FROM `creature_addon` WHERE `guid`=127978;
INSERT INTO `creature_addon` (`guid`,`path_id`,`mount`,`bytes1`,`bytes2`,`emote`,`auras`) VALUES
(127978,1279780,0,0,257,0,'');
DELETE FROM `waypoint_data` WHERE `id`=1279780;
INSERT INTO `waypoint_data` (`id`,`point`,`position_x`,`position_y`,`position_z`,`orientation`,`delay`,`move_type`,`action`,`action_chance`,`wpguid`) VALUES
(1279780,1,2438.5,-5554.26,420.644,0,0,0,0,100,0),
(1279780,2,2417.75,-5577.3,420.644,0,0,0,0,100,0),
(1279780,3,2418.65,-5602.62,420.644,0,0,0,0,100,0),
(1279780,4,2431.13,-5627.26,420.644,0,0,0,0,100,0),
(1279780,5,2463.25,-5636.65,420.643,0,0,0,0,100,0),
(1279780,6,2484.3,-5627.07,420.309,0,0,0,0,100,0),
(1279780,7,2495.99,-5616.46,420.643,0,0,0,0,100,0),
(1279780,8,2500.64,-5594.66,420.582,0,0,0,0,100,0),
(1279780,9,2491.96,-5571.82,420.463,0,0,0,0,100,0),
(1279780,10,2468.08,-5552.55,420.605,0,0,0,0,100,0);
