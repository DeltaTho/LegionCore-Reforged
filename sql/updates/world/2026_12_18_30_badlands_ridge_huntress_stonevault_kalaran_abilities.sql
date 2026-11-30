-- Badlands: Ridge Huntress 2732 (29 spawns), Stonevault Wanderer 46713 (23) and Kalaran the Annihilator 46859 (1) only meleed - no
-- AIName, no smart_scripts. MoP's SmartAI: Ridge Huntress casts Enrage 18501 on itself below 30% health (once) and Rip 36590 at its
-- victim; Stonevault Wanderer casts Stone Splinter 84857 at its victim; Kalaran casts Flame Breath 51219 (cast flag 32) at its victim.
-- Events 0 and 2, action 11 and targets 1/2 have the same numbers in both cores. All four spells exist in 7.3.5 with the same effect
-- kinds (Rip and Stone Splinter damage and Enrage's aura 13 -> 79 are 7.3.5 scaling/renumbering). No ScriptName; no other row uses these entries.
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` IN (2732, 46713, 46859) AND `ScriptName` = '';
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (2732, 46713, 46859) AND `source_type` = 0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(2732, 0, 0, 0, '', 2, 0, 100, 1, 0, 30, 0, 0, 0, 11, 18501, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Ridge Huntress - Between 0-30% Health - Cast ''Enrage'' (No Repeat)'),
(2732, 0, 1, 0, '', 0, 0, 100, 0, 4000, 7000, 12000, 13000, 0, 11, 36590, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Ridge Huntress - In Combat - Cast ''Rip'''),
(46713, 0, 0, 0, '', 0, 0, 100, 0, 6000, 8000, 14000, 15000, 0, 11, 84857, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Stonevault Wanderer - In Combat - Cast ''Stone Splinter'''),
(46859, 0, 0, 0, '', 0, 0, 100, 0, 4000, 9000, 15000, 20000, 0, 11, 51219, 32, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Kalaran the Annihilator - In Combat - Cast ''Flame Breath''');
