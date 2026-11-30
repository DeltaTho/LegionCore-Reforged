-- Tirisfal Glades: Scarlet Sentry 4283 (5 spawns, Scarlet Monastery grounds) only meleed - no AIName, no smart_scripts. MoP gives it
-- SmartAI: Improved Blocking 3639 on itself once between 80% and 20% health. Event 2 HEALTH_PCT, action 11 CAST, target 1 SELF and
-- cast flag numbers are the same in both cores; the spell exists in 7.3.5 (aura 51 MOD_BLOCK, bp 85, as MoP). No ScriptName; no other row uses 4283.
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 4283 AND `ScriptName` = '';
DELETE FROM `smart_scripts` WHERE `entryorguid` = 4283 AND `source_type` = 0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(4283, 0, 0, 0, '', 2, 0, 100, 1, 20, 80, 0, 0, 0, 11, 3639, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Scarlet Sentry - Between 20-80% Health - Cast ''Improved Blocking'' (No Repeat)');
