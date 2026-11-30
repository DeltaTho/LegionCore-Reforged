-- Arathi Highlands: the plains beasts graze and wander instead of standing still - Highland Striders 2559, Highland
-- Thrashers 2560, Highland Fleshstalkers 2561, Plains Creepers 2563, Giant Plains Creepers 2565, and the Ocean Crawlers
-- 41295 / Ocean Shredfin 44110 off the coast.
--
-- Cause: Legion's Arathi spawns (map 0, zone 45) are the retail sniff as TrinityCore ships it: TDB 4.4.2 and TDB 12.1 store
-- every one with MovementType 0 and wander_distance 0, no path, addon, formation or pool. In world_legion 2559 has 112 of 113
-- static, 2563 90/91, 2560 33/35, 2565 31/31, 2561 17/17, 41295 3/3, 44110 1/1. The Arathi port's dossier (D-zonewide L7)
-- kept TDB's "idle"; the Hillsbrad play-test showed that sniffs store ambient animals static (Wild Horses, Foothill Stalkers).
--
-- Sources (none of these entries has quest use, SmartAI movement, a C++ script, a guid script or a formation; their SmartAI
-- only casts in combat):
--  - AzerothCore (WotLK, same spawn spots, Arathi was not revamped): every spawn wanders. 2559 118/118 (77 at 10 yd, 35 at 5,
--    6 at 3), 2563 111/113 (69 at 10, 37 at 5), 2560 65/67, 2565 43/43, 2561 19/19.
--  - MoP (mop_world): every spawn moves, wander 3, plus a few MovementType 2 paths (e.g. 160386, 217226).
-- Change:
--  - Each static spawn wanders the distance of the nearest AzerothCore spawn of its entry within 25 yd (3 raised to 5), else
--    the entry's most common AzerothCore distance (2559/2561/2563: 10, 2560/2565: 5). 41295 and 44110 have no AzerothCore
--    spawn (Cataclysm entries): 5, MoP has them wandering 3.
--  - Two spawns lie on a MoP path and walk it instead (node within 6 yd of the spawn): Plains Creeper 97813 MoP 160386 and
--    Highland Fleshstalker 96929 MoP 217226. MoP's nodes walk one way and jump straight back; here the path returns over the
--    same nodes, starts at the node after the spawn spot, and nodes under 1.5 yd apart are merged. Path id = guid * 10;
--    bytes2 copied from the template addon (a guid addon replaces it).
--  - The spawns already moving (2559 1, 2560 2, 2563 1) are left as they are.

UPDATE `creature` SET `MovementType`=1,`spawndist`=5 WHERE `id`=2559 AND `MovementType`=0 AND `guid` IN
(96945,97098,97151,97196,97197,97256,97258,97353,97354,97397,97401,97407,97500,97503,97506,97513,97516,97810,97848,97893,97900,97901,97927);
UPDATE `creature` SET `MovementType`=1,`spawndist`=10 WHERE `id`=2559 AND `MovementType`=0 AND `guid` IN
(97090,97094,97195,97205,97206,97214,97218,97234,97235,97236,97237,97238,97245,97247,97248,97249,97251,97252,97254,97255,97259,97272,97273,97274,97303,97304,97305,97306,97307,97308,97324,97325,97327,97328,97345,97355,97373,97387,97390,97391,97392,97398,97399,97413,97415,97420,97422,97427,97433,97439,97441,97442,97443,97444,97493,97494,97497,97499,97501,97502,97504,97542,97563,97565,97566,97568,97574,97575,97576,97577,97578,97579,97580,97800,97809,97856,97857,97858,97866,97867,97868,97869,97892,97895,97897,97920,97929,97930,97946);
UPDATE `creature` SET `MovementType`=1,`spawndist`=5 WHERE `id`=2560 AND `MovementType`=0 AND `guid` IN
(96974,96975,96976,96986,97265,97374,97378,97508,97511,97512,97522,97525,97528,97531,97815,97855,97898,97903,97912,97915);
UPDATE `creature` SET `MovementType`=1,`spawndist`=10 WHERE `id`=2560 AND `MovementType`=0 AND `guid` IN
(96982,97484,97510,97523,97526,97529,97548,97758,97852,97909,97910,97911,97916);
UPDATE `creature` SET `MovementType`=1,`spawndist`=5 WHERE `id`=2561 AND `MovementType`=0 AND `guid` IN
(96927,96943,96944,97375,97410);
UPDATE `creature` SET `MovementType`=1,`spawndist`=10 WHERE `id`=2561 AND `MovementType`=0 AND `guid` IN
(96930,96931,96941,96946,96947,96978,97055,97056,97348,97349,97376);
-- 96929: MoP path 217226 (7 nodes), from the node after its spawn spot (MoP node 6)
UPDATE `creature` SET `MovementType`=2,`spawndist`=0 WHERE `guid`=96929 AND `id`=2561;
DELETE FROM `creature_addon` WHERE `guid`=96929;
INSERT INTO `creature_addon` (`guid`,`path_id`,`mount`,`bytes1`,`bytes2`,`emote`,`auras`) VALUES
(96929,969290,0,0,0,0,NULL);
DELETE FROM `waypoint_data` WHERE `id`=969290;
INSERT INTO `waypoint_data` (`id`,`point`,`position_x`,`position_y`,`position_z`,`orientation`,`delay`,`move_type`,`action`,`action_chance`) VALUES
(969290,1,-2079.81,-2547.35,72.4651,0,0,0,0,100),
(969290,2,-2078.13,-2550,71.9651,0,0,0,0,100),
(969290,3,-2075.71,-2550,71.7151,0,0,0,0,100),
(969290,4,-2068.53,-2549.2,71.5901,0,0,0,0,100),
(969290,5,-2075.71,-2550,71.7151,0,0,0,0,100),
(969290,6,-2078.13,-2550,71.9651,0,0,0,0,100);
UPDATE `creature` SET `MovementType`=1,`spawndist`=5 WHERE `id`=2563 AND `MovementType`=0 AND `guid` IN
(96973,97091,97231,97417,97485,97487,97489,97498,97507,97515,97550,97902);
UPDATE `creature` SET `MovementType`=1,`spawndist`=10 WHERE `id`=2563 AND `MovementType`=0 AND `guid` IN
(97054,97087,97088,97092,97093,97095,97097,97099,97100,97101,97102,97108,97109,97204,97208,97210,97212,97215,97217,97230,97233,97257,97412,97414,97416,97418,97419,97421,97423,97424,97425,97426,97428,97437,97438,97440,97459,97460,97463,97483,97488,97491,97505,97517,97530,97532,97541,97551,97564,97572,97573,97757,97795,97796,97799,97801,97802,97814,97825,97843,97850,97851,97853,97854,97871,97875,97891,97896,97904,97905,97907,97908,97913,97914,97917,97918,97921);
-- 97813: MoP path 160386 (8 nodes), from the node after its spawn spot (MoP node 3)
UPDATE `creature` SET `MovementType`=2,`spawndist`=0 WHERE `guid`=97813 AND `id`=2563;
DELETE FROM `creature_addon` WHERE `guid`=97813;
INSERT INTO `creature_addon` (`guid`,`path_id`,`mount`,`bytes1`,`bytes2`,`emote`,`auras`) VALUES
(97813,978130,0,0,1,0,NULL);
DELETE FROM `waypoint_data` WHERE `id`=978130;
INSERT INTO `waypoint_data` (`id`,`point`,`position_x`,`position_y`,`position_z`,`orientation`,`delay`,`move_type`,`action`,`action_chance`) VALUES
(978130,1,-1394.74,-1688.51,52.4813,0,0,0,0,100),
(978130,2,-1391.2,-1686.64,53.1063,0,0,0,0,100),
(978130,3,-1386.78,-1684.31,53.7313,0,0,0,0,100),
(978130,4,-1384.13,-1682.91,54.3563,0,0,0,0,100),
(978130,5,-1386.78,-1684.31,53.7313,0,0,0,0,100),
(978130,6,-1391.2,-1686.64,53.1063,0,0,0,0,100),
(978130,7,-1394.74,-1688.51,52.4813,0,0,0,0,100),
(978130,8,-1397,-1688.99,51.7313,0,0,0,0,100);
UPDATE `creature` SET `MovementType`=1,`spawndist`=5 WHERE `id`=2565 AND `MovementType`=0 AND `guid` IN
(96983,96993,97000,97282,97314,97315,97316,97351,97377,97379,97380,97382,97461,97567,97569,97571,97798);
UPDATE `creature` SET `MovementType`=1,`spawndist`=10 WHERE `id`=2565 AND `MovementType`=0 AND `guid` IN
(96942,96948,96980,96985,96987,97317,97346,97347,97350,97352,97381,97462,97570,97797);
UPDATE `creature` SET `MovementType`=1,`spawndist`=5 WHERE `id`=41295 AND `MovementType`=0 AND `guid` IN
(96925,96926,120197);
UPDATE `creature` SET `MovementType`=1,`spawndist`=5 WHERE `id`=44110 AND `MovementType`=0 AND `guid` IN
(119974);
