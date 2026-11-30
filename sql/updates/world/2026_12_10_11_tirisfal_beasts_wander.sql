-- Tirisfal Glades (zone 85, with Deathknell 6454): the Rabbits, Tirisfal Stags, Tirisfal Fawns and Brightwater Snails move
-- instead of standing frozen.
-- Cause: all their spawns had MovementType 0 and spawndist 0, and no path, formation, pool or movement SmartAI touches them.
-- Sources: TDB 4.4.2 and 12.1 move all of them: 721 Rabbit wander 15 (15/15 spots match at 0.0 yd; AzerothCore wanders them
-- too), 51961 Stag and 51965 Fawn wander 10 (0.0 yd), 53526 Brightwater Snail wander 10 (0.0 yd). MoP has the Stags, Fawns and
-- Snails static, so it is no evidence against.
-- Change: MovementType 1; spawndist 10 (the Rabbits' 15 capped at 10, as for the Hillsbrad critters).
-- Left out on purpose: Brightwater Snail guids 135855, 135856, 135857, 135858, whose guid SmartAI rows are a stale Minchar Beam
-- Stalker channel (fixed separately).

-- 721 Rabbit (TDB 15, capped) (15 spawns)
UPDATE `creature` SET `MovementType`=1,`spawndist`=10 WHERE `id`=721 AND `guid` IN
(134058,134110,134362,134558,134709,134869,134890,135182,135394,135418,135456,135646,135811,135853,135876);

-- 51961 Tirisfal Stag (9 spawns)
UPDATE `creature` SET `MovementType`=1,`spawndist`=10 WHERE `id`=51961 AND `guid` IN
(133805,133817,133826,133833,133834,133870,133893,133902,133910);

-- 51965 Tirisfal Fawn (11 spawns)
UPDATE `creature` SET `MovementType`=1,`spawndist`=10 WHERE `id`=51965 AND `guid` IN
(133804,133807,133808,133810,133828,133871,133882,133883,133896,133897,133907);

-- 53526 Brightwater Snail (30 spawns)
UPDATE `creature` SET `MovementType`=1,`spawndist`=10 WHERE `id`=53526 AND `guid` IN
(135672,135676,135765,135766,135799,135804,135806,135807,135840,135841,135842,135844,135845,135846,135851,135854,135859,135861,
135870,135871,135872,135874,135900,135901,135902,135903,135904,135906,135921,135924);
