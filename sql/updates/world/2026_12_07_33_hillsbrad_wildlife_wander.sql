-- Hillsbrad Foothills: the zone's other wildlife roams around its spawn point instead of standing still: Elder Gray Bears,
-- Forest Creepers, Snapjaws, the Domesticated Creepers of the spider farm, Rams, Snowshoe Hares, Huge Toads, Vicious Black
-- Bears, Araga and her cubs, Creepthess, Big Samras and the Infected Deer.
-- Cause: every Hillsbrad (zone 267, map 0) spawn listed below had MovementType 0 / spawndist 0, no addon path, formation, pool
-- or movement SmartAI. TDB 4.4.2 and 12.1 store the same spots static (the sniff's positions only), as they did the Wild Horses
-- and Foothill Stalkers the play-test showed roaming (2026_12_05_99, 2026_12_06_50). The zone's Deer, Sheep, Cows, Spiders and
-- Foothill Stalkers already wander 5 yd.
-- Sources, per entry (AzerothCore base SQL by entry, its spots are the pre-4.0 layout; MoP = mop_world):
--  - 2356 Elder Gray Bear, 43 spawns: AzerothCore 56 of 58 wander (41 x 10, 13 x 5); MoP 2/2. -> 5
--  - 2350 Forest Creeper, 115 static (130041 already wanders 7): AzerothCore 38 of 39 wander (10/5/3); MoP 20 wander + 2
--    paths. -> 5. Its SmartAI row is an in-combat cast only.
--  - 2408 Snapjaw, 61: AzerothCore 81/81 wander 10; MoP 35/35. -> 5
--  - 2349 Domesticated Creeper, 12 (faction Undercity, the Forsaken spider farm): AzerothCore 20/20 wander (10/5/3); MoP 6 paths
--    + 5 wander 3. -> 3, so the farm's spiders stay in their pens; the nearest Alliance spawn (Hillsbrad Miner) is 26 yd away.
--  - 2098 Ram, 8: AzerothCore 7/7 wander 5; MoP 6 wander + 4 paths. -> 5
--  - 26614 Snowshoe Hare, 15: MoP 6 paths + 4 wander (no AzerothCore spawn). -> 5
--  - 6653 Huge Toad, 23 static: MoP 8/8 wander; two of ours (130046, 130179) already wander 7. -> 7
--  - 49249 Vicious Black Bear, 11 static: MoP 1/1 wander; one of ours (129643) already wanders 7. -> 7
--  - 14222 Araga and her eight cubs 20615 (within 7 yd of her): MoP has the same nine spots, each wandering 3; AzerothCore's
--    Araga wanders (50, a pre-4.0 roaming rare). -> 3 each, so the family stays together in its den.
--  - 14279 Creepthess: MoP wander 3 at our spot (5/8 at its other spawn points). -> 5
--  - 14280 Big Samras: MoP wander 3 at our spot (7 and 5 elsewhere). -> 5
--  - 10780 Infected Deer (one spawn, 131894): AzerothCore 15 of 16 wander (5/10); TDB 12.1 has 5 of its 53 spawns at 5. -> 5
-- Hostile neighbours (faction check of every spawn within 30 yd, 7.3.5 FactionTemplate): only the Elder Gray Bears and the
-- Rabbits/Chipmunks they share hillsides with (predator and prey, as the factions intend) and the spider-farm case above.
-- Not changed: 47205 Domesticated Mine Creeper and 47565 Baby (Azurelode Mine, idle 8-17 yd from the Alliance miners and
-- sentries: legion_lint L5; a wander would start fights in the mine, which needs an in-game decision first), 22480 Brown Marmot
-- (TDB 62/62 and AzerothCore static), 5185 Hammerhead Shark (TDB static, only MoP's blanket wander).

-- 2356 Elder Gray Bear
UPDATE `creature` SET `MovementType`=1,`spawndist`=5 WHERE `id`=2356 AND `guid` IN
(130542,130546,130547,130578,130581,130583,130585,130587,130593,130597,130713,130912,131272,131286,131421,131438,131448,131454,
131458,131463,131465,131466,131469,131476,131477,131522,131524,131558,131567,131598,131608,131611,131617,131666,131686,131697,
131742,131762,131763,131829,131855,131856,344188);

-- 2350 Forest Creeper
UPDATE `creature` SET `MovementType`=1,`spawndist`=5 WHERE `id`=2350 AND `guid` IN
(130036,130037,130038,130039,130042,130043,130200,130207,130208,130210,130213,130215,130218,130222,130225,130226,130342,130415,
130421,130476,130477,130478,130483,130545,130548,130576,130580,130582,130584,130590,130591,130592,130594,130662,130668,130669,
130670,130675,130726,130797,130812,130979,131072,131075,131273,131276,131279,131284,131377,131444,131445,131446,131450,131453,
131455,131456,131457,131459,131460,131461,131462,131467,131470,131471,131472,131473,131479,131523,131525,131528,131559,131560,
131561,131565,131566,131597,131616,131619,131620,131622,131623,131650,131684,131699,131700,131741,131745,131759,131764,131765,
131814,131819,131820,131821,131824,131825,131826,131827,131828,131830,131831,131832,131834,131835,131839,131853,131854,131865,
344184,344185,344186,344190,344191,344283,344293);

-- 2408 Snapjaw
UPDATE `creature` SET `MovementType`=1,`spawndist`=5 WHERE `id`=2408 AND `guid` IN
(128641,128909,128934,128935,128949,128954,130018,130021,130030,130055,130056,130059,130065,130071,130072,130138,130142,130146,
130167,130176,130180,130184,130185,130186,130187,130188,130190,130191,130193,130194,130196,130198,130199,130203,130204,130212,
130216,130221,130224,131836,131837,131838,131840,131841,131842,131843,131844,131845,131846,131847,131848,131849,131850,131851,
131857,131863,131864,131889,343996,343998,344000);

-- 2349 Domesticated Creeper
UPDATE `creature` SET `MovementType`=1,`spawndist`=3 WHERE `id`=2349 AND `guid` IN
(130705,130708,130936,130970,131219,131379,131392,131417,131418,131487,131490,131494);

-- 2098 Ram
UPDATE `creature` SET `MovementType`=1,`spawndist`=5 WHERE `id`=2098 AND `guid` IN
(130663,130809,131275,131698,131752,131767,131833,344298);

-- 26614 Snowshoe Hare
UPDATE `creature` SET `MovementType`=1,`spawndist`=5 WHERE `id`=26614 AND `guid` IN
(131295,131308,131532,131548,131549,131550,131651,131656,131695,131701,131749,131768,262572,262573,262574);

-- 6653 Huge Toad
UPDATE `creature` SET `MovementType`=1,`spawndist`=7 WHERE `id`=6653 AND `guid` IN
(129998,130019,130028,130029,130052,130053,130060,130063,130068,130070,130140,130149,130165,130168,130172,130181,130189,130197,
130201,130202,130214,130219,130220);

-- 49249 Vicious Black Bear
UPDATE `creature` SET `MovementType`=1,`spawndist`=7 WHERE `id`=49249 AND `guid` IN
(129637,129644,129654,129722,129752,129786,129787,129799,129825,129829,129958);

-- 14222 Araga and 20615 Araga's Cub
UPDATE `creature` SET `MovementType`=1,`spawndist`=3 WHERE `id`=14222 AND `guid`=130769;
UPDATE `creature` SET `MovementType`=1,`spawndist`=3 WHERE `id`=20615 AND `guid` IN
(130760,130761,130762,130763,130764,130765,130766,130767);

-- 14279 Creepthess, 14280 Big Samras, 10780 Infected Deer
UPDATE `creature` SET `MovementType`=1,`spawndist`=5 WHERE `id`=14279 AND `guid`=130458;
UPDATE `creature` SET `MovementType`=1,`spawndist`=5 WHERE `id`=14280 AND `guid`=130014;
UPDATE `creature` SET `MovementType`=1,`spawndist`=5 WHERE `id`=10780 AND `guid`=131894;
