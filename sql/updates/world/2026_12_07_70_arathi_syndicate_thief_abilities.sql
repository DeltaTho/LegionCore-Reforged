-- Arathi Highlands: Syndicate Thief 24477 fought melee only - no AIName, no smart_scripts, and the generic AI does not cast
-- creature_template spell1-3 (7159, 6713, 744). MoP (mop_world) gives it SmartAI: Backstab, Disarm and Poison at its
-- victim. Event 0 UPDATE_IC, action 11 CAST and target 2 VICTIM have the same names and numbers in both cores; all three
-- spells exist in 7.3.5 unchanged but for Poison's damage (bp 4 -> 22, scaled). No ScriptName; no other row uses entry 24477.
-- The script has no reset/evade/OOC rows, so the Sleeping Sleep 42648 creature_addon of 97692 and 97695 (2026_12_07_20)
-- stays: a woken thief that evades gets it back from the addon reload at home, as before.
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 24477 AND `ScriptName` = '';
DELETE FROM `smart_scripts` WHERE `entryorguid` = 24477 AND `source_type` = 0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(24477, 0, 0, 0, '', 0, 0, 100, 0, 2000, 4000, 8000, 12000, 0, 11, 7159, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Syndicate Thief - In Combat - Cast ''Backstab'''),
(24477, 0, 1, 0, '', 0, 0, 100, 0, 6000, 8000, 12000, 16000, 0, 11, 6713, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Syndicate Thief - In Combat - Cast ''Disarm'''),
(24477, 0, 2, 0, '', 0, 0, 100, 0, 10000, 12000, 16000, 20000, 0, 11, 744, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Syndicate Thief - In Combat - Cast ''Poison''');
