-- Gilneas: the ambient Snakes, Wild Horses, Brown Stags, Graveyard Rats, Underground Spiders, Disturbed Spirits and Restless
-- Ancestors move about instead of standing frozen.
-- Cause: every spawn of these entries in 4714/4755 had MovementType 0 and spawndist 0; no creature_addon path, formation, pool or
-- per-guid SmartAI touches them (the Rat's entry SmartAI, torch kill, is unaffected by movement).
-- Source: TDB 12.1 (map 654), spawn by spawn: each of ours matched to the nearest TDB spawn of the entry within 4 yd; only
-- those sitting on a MovementType 1 TDB spawn move, with TDB's wander (Snake 5, the rest 10; cap 10). Unmatched spawns and
-- ones on static TDB spawns stay as they are. 149633 (Brown Stag twin, deleted in 2026_12_09_20) is left out.
-- Counts: Snake 6/7, Wild Horse 9/13, Brown Stag 9/22, Graveyard Rat 23/42, Underground Spider 3/12, Disturbed Spirit 3/11,
-- Restless Ancestor 1/3.

-- 2914 Snake, wander 5: 6
UPDATE `creature` SET `MovementType`=1,`spawndist`=5 WHERE `id`=2914 AND `guid` IN
(149406,149407,149414,149418,149420,149422);

-- 37785 Wild Horse, wander 10: 9
UPDATE `creature` SET `MovementType`=1,`spawndist`=10 WHERE `id`=37785 AND `guid` IN
(149594,149596,149601,149606,149610,149613,149615,149616,149617);

-- 37786 Brown Stag, wander 10: 9
UPDATE `creature` SET `MovementType`=1,`spawndist`=10 WHERE `id`=37786 AND `guid` IN
(149619,149630,149632,149635,149639,149644,149668,149669,149673);

-- 37889 Graveyard Rat, wander 10: 23
UPDATE `creature` SET `MovementType`=1,`spawndist`=10 WHERE `id`=37889 AND `guid` IN
(148218,148227,148234,148235,148241,148256,148261,148262,148264,148414,148415,148416,148417,148418,148420,148422,148423,
148728,148967,149337,149338,149339,149362);

-- 37891 Underground Spider, wander 10: 3
UPDATE `creature` SET `MovementType`=1,`spawndist`=10 WHERE `id`=37891 AND `guid` IN
(148253,148258,148965);

-- 37884 Disturbed Spirit, wander 10: 3
UPDATE `creature` SET `MovementType`=1,`spawndist`=10 WHERE `id`=37884 AND `guid` IN
(148190,148193,148233);

-- 37885 Restless Ancestor, wander 10: 1
UPDATE `creature` SET `MovementType`=1,`spawndist`=10 WHERE `id`=37885 AND `guid` IN
(148250);
