-- Badlands: the Beetles, Black Rats, Crag Coyotes, Ridge Stalkers, Ridge Huntresses and Ridge Stalker Patriarchs wander
-- instead of standing frozen.
-- Cause: these spawns were MovementType 0 / spawndist 0 (zone 3, map 0); no creature_addon path, formation, pool, game event or
-- movement SmartAI action touches them (checked on world_legion 2026-11-30; the SmartAI of 2728-2731 and 2734 only casts and talks).
-- Sources: Beetle 15475 TDB 4.4.2 and 12.1 112/112 MovementType 1 wander 8; Black Rat 2110 is static in TDB but AzerothCore moves
-- most rows (wander 5, 10 on 24); the coyotes, Ridge Stalker and Huntress AzerothCore wander 10 on most rows (TDB static); the
-- Patriarch AzerothCore wander 5 on 13/22. MoP moves all of them. Gold Beetle, Billy Goat, Rattlesnake, Scorpid and Lizard are
-- left alone: TDB static and no AzerothCore row. By guid, only MovementType 0 spawns; path spawn 123658 (2732) is not touched.
-- The 8 doubled beetles and rats that 2026_12_15_11 removes are left out here.

-- 15475 Beetle (TDB 4.4.2 and 12.1, 112/112 wander 8), 118 spawns
UPDATE `creature` SET `MovementType`=1,`spawndist`=8 WHERE `id`=15475 AND `guid` IN
(95764,95766,95770,95782,95786,95789,95790,95818,95823,95825,95826,95829,95830,95833,95834,95835,
95836,95839,95840,95842,95843,95844,95846,95855,95856,95857,95884,95887,95889,95891,95892,95893,
123246,123247,123248,123249,123250,123251,123252,123256,123257,123258,123294,123314,123315,123317,123358,123361,
123362,123405,123407,123408,123413,123416,123417,123418,123420,123421,123423,123424,123451,123454,123455,123464,
123467,123469,123470,123473,123476,123477,123480,123485,123500,123503,123533,123539,123540,123542,123544,123549,
123554,123556,123557,123562,123564,123567,123568,123571,123572,123575,123576,123593,123595,123617,123626,123641,
123720,123721,123723,123724,123732,123736,123754,123759,123760,123764,123771,123774,123775,123783,123800,123801,
123804,123844,123848,123850,123851,123852);

-- 2110 Black Rat (AzerothCore 110/190 wander 5 or more, TDB static), 46 spawns
UPDATE `creature` SET `MovementType`=1,`spawndist`=5 WHERE `id`=2110 AND `guid` IN
(95272,95297,95781,95799,95831,95848,95872,95888,123387,123388,123389,123390,123391,123392,123438,123502,
123587,123588,123591,123702,123712,123714,123717,123718,123719,123727,123748,123762,123788,123822,123824,123825,
123827,123885,123886,123922,123964,124062,124063,124102,124104,124106,124166,124168,124171,124172);

-- 2728 Feral Crag Coyote (AzerothCore 35/39 wander 10), 10 spawns
UPDATE `creature` SET `MovementType`=1,`spawndist`=10 WHERE `id`=2728 AND `guid` IN
(123051,123086,123099,123104,123124,123125,123151,123153,123215,123265);

-- 2729 Elder Crag Coyote (AzerothCore 40/46 wander 10), 23 spawns
UPDATE `creature` SET `MovementType`=1,`spawndist`=10 WHERE `id`=2729 AND `guid` IN
(123319,123328,123331,123336,123352,123368,123377,123396,123525,123528,123530,123550,123581,123614,123615,123657,
123659,123663,123664,123694,123696,123859,123872);

-- 2730 Rabid Crag Coyote (AzerothCore wander 10 on half, 5 on the rest), 10 spawns
UPDATE `creature` SET `MovementType`=1,`spawndist`=10 WHERE `id`=2730 AND `guid` IN
(123974,124022,124028,124029,124054,124058,124076,124079,124119,124121);

-- 2731 Ridge Stalker (AzerothCore 16/25 wander 10), 2 spawns
UPDATE `creature` SET `MovementType`=1,`spawndist`=10 WHERE `id`=2731 AND `guid` IN
(123216,123278);

-- 2732 Ridge Huntress (AzerothCore 23/42 wander 10), 27 spawns
UPDATE `creature` SET `MovementType`=1,`spawndist`=10 WHERE `id`=2732 AND `guid` IN
(123299,123300,123332,123334,123341,123342,123343,123376,123378,123518,123520,123522,123523,123527,123531,123618,
123656,123665,123695,123697,123699,123832,123841,123867,123868,123869,123884);

-- 2734 Ridge Stalker Patriarch (AzerothCore wander 5 on 13/22), 9 spawns
UPDATE `creature` SET `MovementType`=1,`spawndist`=5 WHERE `id`=2734 AND `guid` IN
(123941,123942,123961,124038,124039,124056,124073,124118,124164);
