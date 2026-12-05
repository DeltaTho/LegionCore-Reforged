-- Northern Barrens: Zhevra Chargers speed up when attacked, like the giraffes and Savannah Patriarchs beside them.
-- 3426 had no SmartAI rows, no AIName and an empty creature_template_spell list (legion_lint L19), so it only meleed;
-- 1e8c0f61 (2026_12_27_14) gave the row to 3241 / 3248 and missed this one. Row as MoP's 6d8f6c15 (LoA PR 15 abilities)
-- and AzerothCore's identical row (WotLK); TDB 12.1 / 4.4.2 have none.
-- 7.3.5 spell (spell_diff, area 17): Speed 17498 = +5% run speed on self (aura 129; 5.4.8 aura 31, same effect).
-- Spawns: 10, nine in zone 17 and one (89698) in Southern Barrens 4709; no guid SmartAI on any. Removes no Legion row.
DELETE FROM `smart_scripts` WHERE `entryorguid` = 3426 AND `source_type` = 0 AND `id` = 0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(3426, 0, 0, 0, '', 4, 0, 100, 0, 0, 0, 0, 0, 0, 11, 17498, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Zhevra Charger - On Aggro - Cast Speed');
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 3426 AND `ScriptName` = '';
