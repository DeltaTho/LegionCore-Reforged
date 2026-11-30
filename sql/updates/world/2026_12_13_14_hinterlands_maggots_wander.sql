-- The Hinterlands: the Maggots crawl about instead of standing frozen.
-- Cause: 33 of the zone's 37 Maggot spawns were MovementType 0 / spawndist 0. TDB 12.1 has a Maggot at the same spot (0.0 yd)
-- for each of them, all MovementType 1 / wander_distance 8. The other 4 have no TDB spawn at their spot and stay as they are.
-- None has a pool, game event, formation, path, phase or guid SmartAI.

-- 16030 Maggot: 33 spawns, TDB wander 8
UPDATE `creature` SET `MovementType`=1,`spawndist`=8 WHERE `id`=16030 AND `MovementType`=0 AND `guid` IN
(103188,103203,103493,103494,103496,103499,103503,103504,103505,103506,103518,103542,103548,103550,103555,103556,103557,103561,
103563,103565,103566,103567,103626,103628,103641,103643,103644,103651,103690,103691,103702,103705,103709);
