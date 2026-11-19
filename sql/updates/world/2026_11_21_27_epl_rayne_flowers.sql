-- Eastern Plaguelands, Amidst Death, Life (27421): Rayne's Seeds credit the ziggurat; now flowers bloom on its floor too.
--
-- What the player should see (sourced): on the pedestal of each Fungal Vale ziggurat the seeds credit that ziggurat and "create
-- flower beds that spread out over about half the ziggurat's floor before dying out" (wiki note); "You can plant more seeds in
-- the same place for increased effect", "I just sat there watching flowers bloom" (comments 2013-06-27, 2010-12-03, 2010-11-28).
-- The 7.3.5 data holds the pieces: six spells 85439-85444 "Summon Flower, Red / Red Stemmed / Blurple / Blurple Stemmed / Green /
-- Green Stemmed" (each a wild summon of one Growing Flower 45832-45837 near its caster, 50 s, SummonProperties 64: seen by
-- everyone), cast by nothing; and 227 invisible Necropolis Flowers bunnies 45485 in three rings around the controllers 45486
-- (south-east), 45487 (north-east), 45488 (west), with no AI.
--
-- Legion's own rows stay: on the seed's hit each controller credits its ziggurat (row 0) and puts "Amidst Death, Life: Flower
-- Aura" 84961 (10 s, with a model-attach spell visual) on the bunnies within 15 yd (row 1). Its link goes from 0 to 2.
-- Ours (MoP's design; no sniff records the caster of the summon spells): the controller then sets data 1 1 on the bunnies within
-- 20 yd (its own ring; the controllers are 156-187 yd apart); each bunny waits 0-8 s and casts one of the six at random, so the
-- bed spreads and dies out after 50 s. Cap: the bunny's data-set row has a 58 s cooldown (8 s longest delay + 50 s flower life),
-- so a ring holds at most one flower per bunny; a seed planted while the bed is up gives its credit only.
-- The six Growing Flowers become NOT_SELECTABLE | IMMUNE_TO_PC | IMMUNE_TO_NPC (Legion: unit_flags 0 on all six; none is spawned
-- in Legion, so only the summons are affected).

UPDATE `creature_template` SET `unit_flags` = 33555200 WHERE `entry` BETWEEN 45832 AND 45837;
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 45485;

UPDATE `smart_scripts` SET `link` = 2 WHERE `entryorguid` IN (45486, 45487, 45488) AND `source_type` = 0 AND `id` = 1 AND `action_type` = 75;

DELETE FROM `smart_scripts` WHERE (`entryorguid` IN (45486, 45487, 45488) AND `source_type` = 0 AND `id` = 2) OR (`entryorguid` = 45485 AND `source_type` = 0) OR (`entryorguid` BETWEEN 4548500 AND 4548505 AND `source_type` = 9);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(45486, 0, 2, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 45, 1, 1, 0, 0, 0, 0, 11, 45485, 20, 0, 0, 0, 0, 0, 0, 'Ziggurat SE - Linked - Set Data 1 1 on Necropolis Flowers within 20 yd'),
(45487, 0, 2, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 45, 1, 1, 0, 0, 0, 0, 11, 45485, 20, 0, 0, 0, 0, 0, 0, 'Ziggurat NE - Linked - Set Data 1 1 on Necropolis Flowers within 20 yd'),
(45488, 0, 2, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 45, 1, 1, 0, 0, 0, 0, 11, 45485, 20, 0, 0, 0, 0, 0, 0, 'Ziggurat W - Linked - Set Data 1 1 on Necropolis Flowers within 20 yd'),
(45485, 0, 0, 0, '', 38, 0, 100, 0, 1, 1, 58000, 58000, 0, 87, 4548500, 4548501, 4548502, 4548503, 4548504, 4548505, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Necropolis Flowers - On Data Set 1 1 (58 s cooldown) - Call Random Timed Action List (one flower)'),
(4548500, 9, 0, 0, '', 0, 0, 100, 0, 0, 8000, 0, 0, 0, 11, 85439, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Necropolis Flowers - After 0-8 s - Cast Summon Flower, Red'),
(4548501, 9, 0, 0, '', 0, 0, 100, 0, 0, 8000, 0, 0, 0, 11, 85440, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Necropolis Flowers - After 0-8 s - Cast Summon Flower, Red Stemmed'),
(4548502, 9, 0, 0, '', 0, 0, 100, 0, 0, 8000, 0, 0, 0, 11, 85441, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Necropolis Flowers - After 0-8 s - Cast Summon Flower, Blurple'),
(4548503, 9, 0, 0, '', 0, 0, 100, 0, 0, 8000, 0, 0, 0, 11, 85442, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Necropolis Flowers - After 0-8 s - Cast Summon Flower, Blurple Stemmed'),
(4548504, 9, 0, 0, '', 0, 0, 100, 0, 0, 8000, 0, 0, 0, 11, 85443, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Necropolis Flowers - After 0-8 s - Cast Summon Flower, Green'),
(4548505, 9, 0, 0, '', 0, 0, 100, 0, 0, 8000, 0, 0, 0, 11, 85444, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Necropolis Flowers - After 0-8 s - Cast Summon Flower, Green Stemmed');
