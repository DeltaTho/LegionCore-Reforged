-- Mulgore, ledger row 5 (MoP 828f9397 "put old-world gathering nodes back on the ground"): two Legion spawns that share
-- their x/y with a node MoP moved, and sit below Legion's own terrain. Terrain height read from Legion's ClientData maps
-- (GridMap::getHeightFromFloat, 7.3.5 .map v9/v8 grids): 50476 -2767,-205 terrain 26.24 (z 23.503, 2.7 yd under);
-- 50470 -2806,-144 terrain 25.11 (z 22.177, 2.9 yd under); no TDB 12.1 / 4.4.2 spawn within 60 yd of either.
-- Left alone: Shiny Stones 32816 (z 39.3297 = TDB 12.1 214515, the retail sniff, 1.5 yd under the grid: still in reach),
-- 50648 (0.5 yd above terrain) and the two cave nodes 54237/54238 (WMO floor, not terrain).
-- Guarded on the old z, so a replay or a later hand edit is not overwritten.
UPDATE `gameobject` SET `position_z` = 26.24 WHERE `guid` = 50476 AND `id` = 1731 AND ABS(`position_z` - 23.503) < 0.01;
UPDATE `gameobject` SET `position_z` = 25.11 WHERE `guid` = 50470 AND `id` = 1731 AND ABS(`position_z` - 22.177) < 0.01;
