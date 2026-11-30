-- Swamp of Sorrows: the Toads, Parrots, Sorrow Spinners, Huge Toads, Silt and Monstrous Crawlers, Strand Crabs and Sawfin
-- Frenzies move about instead of standing frozen.
-- Cause: every spawn below (zone 8, map 0) had MovementType 0 / spawndist 0; none has a creature_addon path, formation,
-- pool, event link, linked respawn or guid SmartAI, and no quest giver or stunned/feign-death NPC that a hostile mover could
-- reach stands within 15 yd (the feign-death bodies 46014 are IMMUNE_TO_NPC; the crab 87877 is a civilian critter).
-- Sources: 1420 Toad: TDB 4.4.2 and 12.1 wander 8 on all 172 sniffed spawns. 9600 Parrot: TDB 12.1 86/86 wander 5
-- (template movement row already has Flight 1). 858 Sorrow Spinner, 6653 Huge Toad, 922, 1088 and 14356: TDB static but
-- AzerothCore moves them all (wander 5; the Spinner 5 on 21 of 27, 10 on 6) and MoP moves them. 6827 Strand Crab: AzerothCore
-- wander 5 on 78 of its spawns elsewhere, MoP moves it; no Swamp of Sorrows twin in either, so 5 is the cautious pick.
-- Swimming: 14356 Sawfin Frenzy has creature_template_movement Ground 0 Swim 1, so its wander stays in the water; the
-- crawlers and crab are Ground 1 Swim 1 (shore walkers). Left static on purpose: 51983 Deadwind Widow (npc_deadwind_widow
-- hangs it on a thread; check in game), the Stonard Kodo Beast and Marshtide Steed (battle mounts), 48249 Sorrow Screecher
-- (no TDB or AzerothCore row moves it, only MoP's blanket wander 3).

-- 858 Sorrow Spinner
UPDATE `creature` SET `MovementType`=1,`spawndist`=5 WHERE `id`=858 AND `guid` IN
(88369,88376,88402,88450,88451,88456,88458,88460,88468,88516,88585,88586,88590,88591,88593,88594,88604,88700,88715,88717,88724,88729);

-- 1420 Toad
UPDATE `creature` SET `MovementType`=1,`spawndist`=8 WHERE `id`=1420 AND `guid` IN
(87824,87936,87947,87951,88005,88018,88038,88059,88069,88070,88241,88270,88373,88375,88453,88462,88466,88473,88520,88525,88534,88556,88560,88583,88597,88699,88713,88740,88787);

-- 9600 Parrot
UPDATE `creature` SET `MovementType`=1,`spawndist`=5 WHERE `id`=9600 AND `guid` IN
(87942,88404,88452,88488,88558,88599,88707,88719,88899);

-- 6653 Huge Toad
UPDATE `creature` SET `MovementType`=1,`spawndist`=5 WHERE `id`=6653 AND `guid` IN
(87956,87961,88037,88043,88068,88165,88246,88364,88371,88408,88469,88483,88521,88531,88541,88567,88574,88605,88666,88716,88721,88722,88727,88728,88882,88918);

-- 922 Silt Crawler
UPDATE `creature` SET `MovementType`=1,`spawndist`=5 WHERE `id`=922 AND `guid` IN
(87900,87901,87902,87904,87905,87911,87916,87918,87919,87920,87921,87928,87971,87974,87990);

-- 1088 Monstrous Crawler
UPDATE `creature` SET `MovementType`=1,`spawndist`=5 WHERE `id`=1088 AND `guid` IN
(87884,87885,87903,87986,88001,88003,88822,88823,88829,88842,88845,88850,88854,88863,88865,88866,88873,88879,88880,88883,88948,88955);

-- 6827 Strand Crab
UPDATE `creature` SET `MovementType`=1,`spawndist`=5 WHERE `id`=6827 AND `guid` IN
(87877,87888,87930,87935,87970,87972,87979,87980,87987,87993,87998,87999,88004,88007,88015,88820,88827,88831,88836,88841,88843,88844,88848,88852,88857,88861,88864,88869,88870,88872,88944,88945,88950,88954,88957,88960);

-- 14356 Sawfin Frenzy
UPDATE `creature` SET `MovementType`=1,`spawndist`=5 WHERE `id`=14356 AND `guid` IN
(87889,87913,88170,88264,88266,88267,88269,88271,88272,88294,88348,88885);
