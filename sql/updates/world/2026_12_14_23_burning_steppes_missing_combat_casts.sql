-- Burning Steppes: combat casts MoP gives four entries and Legion's port left out (2026_11_27_76 took TDB's rows where it had
-- them; for these entries TDB has nothing or only part). Event 0 (UPDATE_IC), 61 (LINK), action 11 (CAST), targets 1 (self) and 2
-- (victim) have the same names and numbers in both cores. All spells exist in 7.3.5 (Fireball 9053, Fire Shield 11968, Summon
-- Flamekin Torcher 15710, Summon Flamekin Rager 15711, Improved Blocking 3248, Cleave 40505, Shoot 95826, Fire Blast 13342). AIName
-- 'SmartAI' only where ScriptName is empty. Not taken: the Draco-Incarcinatrix rows of Flamescale Broodling 7049 (quest 4726 is
-- retired and disabled in Legion).
-- 10078 Terrorspark (3 spawns): Legion had only Immolate (row 0, TDB); MoP also Fireball (3.0-3.4 s), Fire Shield 11968 (an
-- area fire burst around itself every 2-10 s), and every 33-53 s a Flamekin Torcher summoned (the Rager follows by link, both
-- summons last 60 s; their own SmartAI rows are in the zone already).
-- 48153 Goblin Flamethrower (4 spawns, faction 40, no AI): Improved Blocking on itself every 15-20 s. 51539 Flame Crest Bruiser (2
-- spawns, faction 2161, no AI): Cleave and Shoot on its victim.
-- 7049 Flamescale Broodling: Fire Blast 13342 (in its Legion spell list) next to Fireball.
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` IN (48153, 51539) AND `ScriptName` = '';
DELETE FROM `smart_scripts` WHERE `source_type` = 0 AND ((`entryorguid` = 10078 AND `id` IN (1,2,3,4)) OR (`entryorguid` = 7049 AND `id` = 1) OR `entryorguid` IN (48153, 51539));
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(10078, 0, 1, 0, '', 0, 0, 100, 0, 0, 0, 3000, 3400, 0, 11, 9053, 64, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Terrorspark - In Combat - Cast ''Fireball'' (MoP)'),
(10078, 0, 2, 0, '', 0, 0, 100, 0, 4800, 29300, 2300, 9700, 0, 11, 11968, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Terrorspark - In Combat - Cast ''Fire Shield'' (MoP)'),
(10078, 0, 3, 4, '', 0, 0, 100, 0, 10900, 23300, 33000, 53400, 0, 11, 15710, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Terrorspark - In Combat - Cast ''Summon Flamekin Torcher'' (MoP)'),
(10078, 0, 4, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 11, 15711, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Terrorspark - Link - Cast ''Summon Flamekin Rager'' (MoP)'),
(48153, 0, 0, 0, '', 0, 0, 100, 0, 3000, 6000, 15000, 20000, 0, 11, 3248, 32, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Goblin Flamethrower - In Combat - Cast ''Improved Blocking'' (MoP)'),
(51539, 0, 0, 0, '', 0, 0, 100, 0, 2000, 4000, 8000, 12000, 0, 11, 40505, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Flame Crest Bruiser - In Combat - Cast ''Cleave'' (MoP)'),
(51539, 0, 1, 0, '', 0, 0, 100, 0, 4000, 7000, 12000, 16000, 0, 11, 95826, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Flame Crest Bruiser - In Combat - Cast ''Shoot'' (MoP)'),
(7049, 0, 1, 0, '', 0, 0, 100, 0, 6700, 12700, 8200, 13300, 0, 11, 13342, 1, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Flamescale Broodling - In Combat - Cast ''Fire Blast'' (MoP)');
