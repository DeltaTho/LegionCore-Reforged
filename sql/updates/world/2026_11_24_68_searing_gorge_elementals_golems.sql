-- Searing Gorge, the Pyrox Flats and the Cauldron rim: one elemental per sniffed elemental spot and one Heavy War Golem per
-- golem spot, instead of a second band of elementals and golems standing among the first.
-- Legion: 113 elementals (Blazing 5850 x40, Inferno 5852 x32, Magma 5855 x41) and 45 Heavy War Golems 5854 (after file _64's
-- same-spot doubles: 109 and 45), where TDB 4.4.2 = 12.1.0 has 64 elemental spots (63 of them carry a row of each of the three
-- entries: one spawn point, three candidates) and 28 golem spots. The same layout MoP's user reported in play on 2026-11-18
-- ("some of the elementals and war golems in Pyrox Flats appear to be duplicate spawns"), fixed there in 218937f4.
-- Rule (ours, MoP's): each TDB spot keeps the nearest Legion spawn (elementals: any of the three entries within 12 yd; golems
-- within 20 yd); a spawn left without a spot that stands within 15 yd of a kept one is deleted; spawns without a spot that stand
-- alone are kept (4 elementals, 6 golems). Result: elementals 25 / 18 / 23 (66), golems 32 - MoP's numbers after its fix.
-- Quests: Curse These Fat Fingers 27976 (12 Heavy War Golems) and Furnace Flasks from any living elemental (27981) keep 32 / 66.
-- Legion rows removed: the creatures below (none has an addon, pool, event, formation, linked respawn, guid SmartAI row or
-- condition; checked in the dossier). Run after _64 (four elemental doubles are removed there).
DELETE FROM `creature` WHERE (`guid`,`id`) IN ((178228,5850),(178243,5850),(178250,5850),(178439,5850),(178464,5850),(178547,5850),(178633,5850),(178636,5850),(178640,5850),(178769,5850),(178802,5850),(178939,5850),(179079,5850),(178213,5852),(178223,5852),(178229,5852),(178242,5852),(178245,5852),(178253,5852),(178435,5852),(178436,5852),(178568,5852),(179025,5852),(179055,5852),(179077,5852),(179135,5852),(178208,5855),(178211,5855),(178224,5855),(178246,5855),(178251,5855),(178440,5855),(178451,5855),(178508,5855),(178558,5855),(178608,5855),(178630,5855),(178639,5855),(178742,5855),(178790,5855),(178800,5855),(179030,5855),(179136,5855));
DELETE FROM `creature` WHERE (`guid`,`id`) IN ((178238,5854),(178614,5854),(178622,5854),(178688,5854),(178692,5854),(178977,5854),(178990,5854),(178999,5854),(179000,5854),(179003,5854),(179007,5854),(179009,5854),(179144,5854));
