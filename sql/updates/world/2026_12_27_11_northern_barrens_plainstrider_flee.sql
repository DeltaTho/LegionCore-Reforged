-- Northern Barrens: a Greater Plainstrider runs away in fear once at 25% health.
-- Sourced: TDB 12.1.0 and 4.4.2 both have this as 3244's only SmartAI row (HEALTH_PCT 0-25, not repeatable ->
-- FLEE_FOR_ASSIST with the emote "%s attempts to run away in fear!"). Legion's 3244 has AIName SmartAI; its id 0 (Dust
-- Cloud between 60% and 30%) comes from S6's 2026_12_26_56 and is kept; this file adds id 1 only.
-- Legion's action 25 is FLEE_FOR_ASSIST (param1 = with emote, SmartScript.cpp DoFleeToGetAssistance), event 2 HEALTH_PCT.
-- Removes no Legion row.
DELETE FROM `smart_scripts` WHERE `entryorguid` = 3244 AND `source_type` = 0 AND `id` = 1;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(3244, 0, 1, 0, '', 2, 0, 100, 1, 0, 25, 0, 0, 0, 25, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Greater Plainstrider - Between 0-25% Health - Flee For Assist (No Repeat)');
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 3244 AND `ScriptName` = '';
