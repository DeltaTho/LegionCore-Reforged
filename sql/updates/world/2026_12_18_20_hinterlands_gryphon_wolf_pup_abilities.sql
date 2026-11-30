-- The Hinterlands: Razorbeak Gryphon 2658 (6 spawns; AIName SmartAI but no rows) and Vilebranch Wolf Pup 2680 (12 spawns, no AIName)
-- only meleed. MoP's SmartAI: the gryphon casts Rend Flesh 3147 (every 14 s) and Wing Flap 11019 (every 10 s) at its victim; the pup
-- casts Furious Howl 3149 on itself once between 80% and 20% health (cast flag 32 = AURA_NOT_PRESENT in both cores). Events 0 and 2,
-- action 11 and targets 1/2 have the same numbers in both cores. All four spells exist in 7.3.5 with the same effect kinds (Rend Flesh's
-- bleed bp 4 -> 22, scaled). No ScriptName; no other row uses these entries.
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` IN (2658, 2680) AND `ScriptName` = '';
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (2658, 2680) AND `source_type` = 0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(2658, 0, 0, 0, '', 0, 0, 100, 0, 1000, 2000, 14000, 14000, 0, 11, 3147, 0, 1, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Razorbeak Gryphon - In Combat - Cast ''Rend Flesh'' Every 14 seconds'),
(2658, 0, 1, 0, '', 0, 0, 100, 0, 5000, 6000, 10000, 10000, 0, 11, 11019, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Razorbeak Gryphon - In Combat - Cast ''Wing Flap'' Every 10 seconds'),
(2680, 0, 0, 0, '', 2, 0, 100, 1, 20, 80, 0, 0, 0, 11, 3149, 32, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Vilebranch Wolf Pup - Between 20-80% Health - Cast ''Furious Howl'' (No Repeat)');
