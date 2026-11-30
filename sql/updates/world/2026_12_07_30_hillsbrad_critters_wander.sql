-- Hillsbrad Foothills: the Rabbits, Maggots, Red-Tailed Chipmunks, Toads, Squirrels, the Snake and the Lake Frenzies hop, crawl
-- and swim about instead of standing frozen.
-- Cause: every Hillsbrad (zone 267, map 0) spawn of these critters had MovementType 0 and spawndist 0 (one chipmunk, 129639,
-- already wandered 7 yd). Movement comes from the spawn row only (Creature::LoadFromDB -> m_defaultMovementType; ObjectMgr turns
-- MovementType 1 with spawndist 0 into idle), and no creature_addon path, formation, pool or movement SmartAI touches them.
-- Sources (both retail sniffs move them; the Legion spots are the sniffed spots):
--  - 721 Rabbit: TDB 4.4.2 and 12.1, 52 spawns around the zone, all MovementType 1 / wander_distance 15; 53 of our 56 spots
--    match one within 5 yd. AzerothCore 9/9 wander 10.
--  - 16030 Maggot: TDB 4.4.2 = 12.1, 53/53 wander 8, all 53 spots match.
--  - 49778 Red-Tailed Chipmunk: TDB 61/61 wander 15, all 61 spots match.
--  - 1420 Toad: TDB 18/18 wander 8, all 18 spots match.
--  - 1412 Squirrel: TDB 3/3 wander 20, all 3 spots match.
--  - 2914 Snake: our one spawn (343999, 7.x layer) has no sniffed twin nearby; TDB 12.1 has the entry 754 times, every one
--    MovementType 1 / wander 5.
--  - 6033 Lake Frenzy (swim only: creature_template_movement Ground 0 Swim 1, so RandomMovementGenerator keeps it under water):
--    TDB 4/4 wander 10, our 3 spots match.
-- Change: MovementType 1 with TDB's wander distance, capped at 10 yd so a critter stays near its sniffed spot on Hillsbrad's
-- slopes (RandomMovementGenerator also refuses legs steeper than ~25 degrees or out of line of sight). Only the zone's static
-- spawns, by guid.

-- 721 Rabbit (TDB 15, AzerothCore 10)
UPDATE `creature` SET `MovementType`=1,`spawndist`=10 WHERE `id`=721 AND `guid` IN
(129651,129761,129766,129782,129795,129830,129871,129899,129905,129994,130002,130005,130048,130102,130133,130161,130270,130292,
130352,130398,130420,130434,130457,130491,130586,130636,130677,130679,130786,130793,130795,130811,130823,130879,130914,130920,
131073,131104,131274,131281,131283,131437,131440,131447,131451,131468,131475,131519,131569,131612,131704,131895,344189,344294,
344295,344296);

-- 16030 Maggot (TDB 8)
UPDATE `creature` SET `MovementType`=1,`spawndist`=8 WHERE `id`=16030 AND `guid` IN
(130103,130104,130121,130122,130123,130125,130129,130130,130131,130134,130136,130236,130239,130240,130251,130256,130259,130273,
130278,130281,130284,130320,130327,130328,130333,130353,130401,130730,130731,130743,130867,130868,130871,130872,130876,130877,
130888,130893,130894,130896,130902,130903,130907,131010,131119,131120,131121,131122,131125,131355,131358,131360,131362);

-- 49778 Red-Tailed Chipmunk (TDB 15)
UPDATE `creature` SET `MovementType`=1,`spawndist`=10 WHERE `id`=49778 AND `guid` IN
(129650,129783,129816,129817,129896,129901,129959,129976,129979,130013,130035,130040,130148,130150,130164,130209,130211,130223,
130272,130285,130294,130405,130431,130499,130500,130526,130543,130579,130588,130589,130595,130596,130601,130645,130704,130707,
130715,130724,130751,130773,130824,130910,130921,130971,131029,131031,131117,131145,131153,131441,131449,131452,131464,131478,
131514,131609,131667,131705,131743,131815);

-- 1420 Toad (TDB 8)
UPDATE `creature` SET `MovementType`=1,`spawndist`=8 WHERE `id`=1420 AND `guid` IN
(130017,130027,130054,130057,130064,130067,130073,130074,130137,130141,130166,130173,130174,130178,130182,130183,130192,130217);

-- 1412 Squirrel (TDB 20)
UPDATE `creature` SET `MovementType`=1,`spawndist`=10 WHERE `id`=1412 AND `guid` IN (130528,131796,131862);

-- 2914 Snake (TDB 5)
UPDATE `creature` SET `MovementType`=1,`spawndist`=5 WHERE `id`=2914 AND `guid`=343999;

-- 6033 Lake Frenzy (TDB 10)
UPDATE `creature` SET `MovementType`=1,`spawndist`=10 WHERE `id`=6033 AND `guid` IN (128735,128744,128764);
