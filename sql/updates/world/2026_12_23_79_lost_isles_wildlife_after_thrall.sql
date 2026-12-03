-- The Lost Isles: wildlife on the second island while Thrall is freed (phase 179, Legion bit 1024: 14326 accepted until the
-- plunger). Legion had none at all there; TDB 12.1 has 311 Jungle Panthers, 58 Spiny Raptors, 28 Wild Cluckers, 108 Strand
-- Crabs ... in 179, mostly the same animals sniffed again in 180. Legion's phase-180 animal (mask 2048) of the same entry
-- within 10 yd (3 yd in height) of a TDB 179 row now also shows in 179: 101 spawns (34 panthers, 33 raptors, 19 cluckers,
-- 10 crabs, 4 lurkers, 1 frog). None stands within 40 yd of the 179 cast or the Alliance Sailors of 14243. Clucker clicks
-- only act with 24671 incomplete (npc_wild_clucker).
-- Iceeya 40067 / Venom Spitter 40068: TDB 12.1 has them in 179 (22 / 27) and 180 (13 / 15) as well as 183 / 184; Legion only
-- in 183 / 184. The 20 Legion plants within 5 yd of a TDB 179 / 180 row of their entry get those bits too.
UPDATE `creature` SET `phaseMask` = 3072 WHERE `map` = 648 AND `zoneId` = 4720 AND `phaseMask` = 2048
  AND `id` IN (6827, 13321, 36681, 38111, 38187, 40064) AND `guid` IN (
  240781, 240785, 240790, 240817, 240820, 240821, 240824, 240827, 240828, 240832, 240841, 240843, 240845, 240847,
  240848, 240849, 240850, 240852, 240853, 240854, 240857, 240858, 240859, 240860, 240861, 240862, 240863, 240864,
  240865, 240867, 240868, 240869, 240870, 240871, 240873, 240874, 240877, 240879, 240880, 240881, 240883, 240884,
  240885, 240886, 240887, 240892, 240893, 240894, 240895, 240898, 240899, 240900, 240901, 240902, 240917, 240919,
  240921, 240922, 240923, 240924, 240928, 240930, 240932, 240934, 240935, 240936, 240939, 240940, 240941, 240942,
  240943, 240947, 240957, 240959, 240961, 240962, 240963, 240964, 240965, 240966, 240967, 240970, 240971, 240972,
  240973, 240974, 240976, 240977, 240978, 240979, 240980, 240981, 240982, 240998, 241015, 241017, 241046, 241061,
  241068, 241121, 241136);
UPDATE `creature` SET `phaseMask` = 19456 WHERE `id` IN (40067, 40068) AND `phaseMask` = 16384
  AND `guid` IN (242435, 242445, 242460, 242475, 242514, 242517);
UPDATE `creature` SET `phaseMask` = 17408 WHERE `id` IN (40067, 40068) AND `phaseMask` = 16384 AND `guid` IN (242512, 242685);
UPDATE `creature` SET `phaseMask` = 33792 WHERE `id` IN (40067, 40068) AND `phaseMask` = 32768
  AND `guid` IN (242859, 242863, 242868, 242873, 242874, 242875, 242876, 243032, 243034, 243036);
UPDATE `creature` SET `phaseMask` = 35840 WHERE `id` IN (40067, 40068) AND `phaseMask` = 32768 AND `guid` IN (242880, 242921);
