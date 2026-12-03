-- The Lost Isles: no Slave Pits brawl or idle Alliance soldiers for a player outside the quest phases, and no two
-- paratroopers on the beach in every phase.
-- The phase-less (mask 1) layer: 58 Orc Battlesworn 39591, 18 Brute Bodyguards 39589, 49 Alliance Paratroopers 39042 and 8
-- Gnomeregan Pilots 39041 (TDB 12.1 has no phase-less Lost Isles layer; only 3 orcs stand within 4 yd of a TDB spot:
-- 190390 / 190391 by a 185 spot that Legion's 243112 covers, 190395 by two 184 spots; Legion's 184 layer, 29 orcs / 16
-- brutes, is thinner than TDB's 37 / 19, and stays as it is). A goblin in any quest
-- state never sees mask 1; whoever has no phase aura on the island (state 0, a visitor) saw 76 hostile orcs / brutes and 57
-- idle Alliance soldiers at the Slave Pits and the beach. The 184 / 185 crowds (29 + 8 orcs, 16 brutes) stay.
-- Two Alliance Paratroopers 39069 at mask 65535 (every phase 170-184), 55-80 yd from TDB's beach spots (183 only); the 13
-- in 183 stay. No addon, formation, pool, event, linked respawn or SmartAI row names any of these guids.
DELETE FROM `creature` WHERE `id` = 39591 AND `map` = 648 AND `phaseMask` = 1 AND `guid` IN (189397,190226,190228,190374,190375,190376,190377,190378,190379,190380,190381,190382,190383,190384,190385,190386,190387,190388,190389,190390,190391,190392,190393,190394,190395,190396,190397,190398,190399,190400,190401,190402,190403,190404,190405,190406,190407,190408,190412,190553,190554,190555,190556,190557,190558,190559,190567,190659,190820,190821,190822,190823,190824,190825,190826,190827,190828,190829);
DELETE FROM `creature` WHERE `id` = 39589 AND `map` = 648 AND `phaseMask` = 1 AND `guid` IN (190570,190571,190572,190573,190574,190575,190576,190577,190578,190579,190580,190581,190582,190583,190584,190585,190586,190587);
DELETE FROM `creature` WHERE `id` = 39042 AND `map` = 648 AND `phaseMask` = 1 AND `guid` IN (190598,190599,190600,190601,190602,190603,190604,190605,190606,190607,190608,190609,190610,190612,190613,190614,190615,190616,190617,190618,190619,190620,190621,190622,190623,190624,190625,190626,190627,190628,190629,190631,190634,190635,190636,190639,190641,190642,190643,190644,190646,190647,190648,190650,190651,190652,190653,190654,190819);
DELETE FROM `creature` WHERE `id` = 39041 AND `map` = 648 AND `phaseMask` = 1 AND `guid` IN (190630,190632,190633,190637,190638,190640,190645,190649);
DELETE FROM `creature` WHERE `id` = 39069 AND `map` = 648 AND `phaseMask` = 65535 AND `guid` IN (146735681, 146735682);
