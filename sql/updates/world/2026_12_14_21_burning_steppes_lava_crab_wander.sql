-- Burning Steppes: the Lava Crabs (9700) scuttle about instead of standing frozen. All 31 Lava Crabs of zone 46 had
-- MovementType 0 / spawndist 0 (the 52 in Searing Gorge already wander). AzerothCore has Lava Crabs at 26 of these spots (within
-- 8 yd), every one MovementType 1 / wander_distance 5; MoP wanders 3 yd at the same spots. TDB 4.4.2 / 12.1 have them static
-- (sniffed idle). Only these 26 by guid, with AzerothCore's 5; the five without an AzerothCore spot (94889, 95265, 95350,
-- 95432, 95517) stay as sniffed. No creature_addon path, formation, pool, game_event or guid SmartAI touches them.
UPDATE `creature` SET `MovementType`=1,`spawndist`=5 WHERE `id`=9700 AND `MovementType`=0 AND `guid` IN
(684,94715,94777,94786,94799,94803,94808,94892,94913,94920,95014,95041,95074,95096,95126,95170,95178,95181,95207,95251,
95256,95325,95403,95439,95485,95552);
