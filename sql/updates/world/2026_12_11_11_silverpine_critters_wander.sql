-- Silverpine Forest and the Ruins of Gilneas: the Rabbits, Squirrels, Toads, Snakes, Lake Frenzies, Highlands Foxes and Gilnean Hounds
-- hop, crawl and swim about instead of standing frozen.
-- Cause: every spawn of these critters in zones 130 and 4706 had MovementType 0 and spawndist 0; no creature_addon path, formation,
-- pool, game_event or per-guid SmartAI touches them (checked 2026-11-30).
-- Source: TDB 4.4.2 and 12.1 both move them at our spots (nearest sniffed spawn of the entry within 6 yd, MovementType 1): Rabbit
-- 18/20 (wander 15), Squirrel 10/12 (20), Toad 81/92 (8), Snake 31/31 (5), Lake Frenzy 16/24 (10), Highlands Fox 32/32 (10),
-- Gilnean Hound 31/31 (10); MoP moves them as well. Wander capped at 10 yd. Unmatched spawns, the Toad 344016 and the 7 Lake Frenzy twins
-- that 2026_12_11_20 removes are left out. Lake Frenzy swims only (creature_template_movement), so it stays
-- under water.

-- 721 Rabbit, wander 10 (TDB 15): 18
UPDATE `creature` SET `MovementType`=1,`spawndist`=10 WHERE `id`=721 AND `guid` IN
(128155,128230,128231,128232,128234,128237,128253,128427,128433,128524,128564,128622,129224,129390,129431,129527,
131517,134907);

-- 1412 Squirrel, wander 10 (TDB 20): 10
UPDATE `creature` SET `MovementType`=1,`spawndist`=10 WHERE `id`=1412 AND `guid` IN
(128148,128241,128252,128263,128361,128454,128862,131515,131516,134912);

-- 1420 Toad, wander 8 (TDB 8): 81
UPDATE `creature` SET `MovementType`=1,`spawndist`=8 WHERE `id`=1420 AND `guid` IN
(128170,128174,128175,128177,128179,128183,128184,128187,128191,128193,128194,128196,128197,128198,128199,128200,
128220,128221,128222,128223,128229,128633,128636,128644,128725,128726,128727,128730,128732,128733,128738,128743,
128746,128749,128750,128753,128763,128766,128896,128897,128907,128908,128928,128947,128965,128966,128967,128992,
128993,128995,129107,129108,129127,129135,129139,129140,129181,129285,129291,129305,129307,129314,129338,129339,
129340,129341,129342,129348,129351,129352,129357,129359,129361,129362,129464,129465,129466,129486,129487,344038,
344051);

-- 2914 Snake, wander 5: 31
UPDATE `creature` SET `MovementType`=1,`spawndist`=5 WHERE `id`=2914 AND `guid` IN
(128379,128415,128418,128441,128487,128490,128492,128545,128617,128625,128708,128846,128849,128850,129002,129087,
129091,129187,129191,129196,129198,129236,129279,129282,129376,129378,129437,129440,129588,129597,129599);

-- 6033 Lake Frenzy, wander 10: 16
UPDATE `creature` SET `MovementType`=1,`spawndist`=10 WHERE `id`=6033 AND `guid` IN
(128642,128643,128645,128731,128765,128927,128991,129110,129111,129112,129180,129293,129355,129356,129358,129463);

-- 45335 Highlands Fox, wander 10: 32
UPDATE `creature` SET `MovementType`=1,`spawndist`=10 WHERE `id`=45335 AND `guid` IN
(1278,1279,1282,1284,1289,1291,1296,1297,1298,1310,1312,1313,1325,1326,1337,1338,1356,1357,1368,1370,1371,1374,1375,
1377,1378,1380,1381,1382,1383,1397,1398,1399);

-- 45367 Gilnean Hound, wander 10: 31
UPDATE `creature` SET `MovementType`=1,`spawndist`=10 WHERE `id`=45367 AND `guid` IN
(1280,1281,1283,1285,1286,1287,1288,1290,1292,1293,1294,1295,1299,1302,1311,1314,1315,1327,1367,1369,1372,1373,1376,
1379,1384,1385,1386,1387,1400,1401,1402);
