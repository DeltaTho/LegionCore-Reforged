-- Arathi Highlands L19 sweep: seven creatures fought melee only (AIName '', no ScriptName, no smart_scripts), while MoP
-- (mop_world) gives them SmartAI combat casts. Event 0 UPDATE_IC, 2 HEALTH_PCT, 4 AGGRO, 12 TARGET_HEALTH_PCT, action 11 CAST,
-- 25 FLEE_FOR_ASSIST and targets 1/2/7 have the same names and numbers in both cores; cast flags 1/32/64 the same. MoP timers kept.
-- All spells exist in 7.3.5 with the same effect kind (Execute 120% weapon dmg, not an instakill; Whirlwind, Battle Shout,
-- Cleave, Slap & Chop, Shoot 95826, Vicious Bite, Frenzy, Shield Block, Revenge). Skipped: Korin Fel 2772, Genavie Callow 4486,
-- Kosco Copperpinch 15125 (hollow SmartAI, MoP casts nothing either).
-- 2606 Nimar the Slayer, 19905 The Black Bride, 41295 Ocean Crawler, 42090/51819 Arathi Deathstalker, 44110 Ocean Shredfin,
-- 51899 Hammerfall Guardian.
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` IN (2606, 19905, 41295, 42090, 44110, 51819, 51899) AND `ScriptName` = '';
DELETE FROM `smart_scripts` WHERE `source_type` = 0 AND `entryorguid` IN (2606, 19905, 41295, 42090, 44110, 51819, 51899);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(2606, 0, 0, 0, '', 0, 0, 100, 0, 7800, 10000, 11100, 24200, 0, 11, 17207, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Nimar the Slayer - In Combat - Cast ''Whirlwind'''),
(2606, 0, 1, 0, '', 12, 0, 100, 1, 0, 30, 0, 0, 0, 11, 7160, 1, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Nimar the Slayer - Target Between 0-30% Health - Cast ''Execute'''),
(2606, 0, 2, 0, '', 2, 0, 100, 1, 0, 15, 0, 0, 0, 25, 1, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Nimar the Slayer - Between 0-15% Health - Flee For Assist'),
(2606, 0, 3, 0, '', 4, 0, 100, 0, 0, 0, 0, 0, 0, 11, 32064, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Nimar the Slayer - On Aggro - Cast ''Battle Shout'''),
(19905, 0, 0, 0, '', 0, 0, 100, 0, 5000, 8000, 12000, 15000, 0, 11, 15284, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'The Black Bride - In Combat - Cast ''Cleave'''),
(41295, 0, 0, 0, '', 0, 0, 100, 0, 2000, 4000, 8000, 12000, 0, 11, 79175, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Ocean Crawler - In Combat - Cast ''Slap & Chop'''),
(42090, 0, 0, 0, '', 0, 0, 100, 0, 0, 0, 2300, 3900, 0, 11, 95826, 64, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Arathi Deathstalker - In Combat - Cast ''Shoot'''),
(51819, 0, 0, 0, '', 0, 0, 100, 0, 0, 0, 2300, 3900, 0, 11, 95826, 64, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Arathi Deathstalker - In Combat - Cast ''Shoot'''),
(44110, 0, 0, 0, '', 0, 0, 100, 0, 2000, 4000, 8000, 12000, 0, 11, 69203, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Ocean Shredfin - In Combat - Cast ''Vicious Bite'''),
(44110, 0, 1, 0, '', 2, 0, 100, 1, 0, 30, 0, 0, 0, 11, 81173, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Ocean Shredfin - Between 0-30% Health - Cast ''Frenzy'' (No Repeat)'),
(51899, 0, 0, 0, '', 0, 0, 100, 0, 2000, 4000, 8000, 12000, 0, 11, 12170, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Hammerfall Guardian - In Combat - Cast ''Revenge'''),
(51899, 0, 2, 0, '', 0, 0, 100, 0, 3000, 6000, 15000, 20000, 0, 11, 12169, 32, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Hammerfall Guardian - In Combat - Cast ''Shield Block'''),
(51899, 0, 1, 0, '', 0, 0, 100, 0, 4000, 7000, 12000, 16000, 0, 11, 95826, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Hammerfall Guardian - In Combat - Cast ''Shoot''');
