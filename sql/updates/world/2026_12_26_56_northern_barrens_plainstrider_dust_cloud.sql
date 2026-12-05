-- Northern Barrens: Greater Plainstriders kick up a Dust Cloud once in a fight (between 60% and 30% health).
-- Sourced: MoP's row (LoA's PR 15 creature abilities); 7.3.5 spell 7272 Dust Cloud (aura 54 -20% hit on enemies round the
-- caster, unchanged from 5.4.8). Legion's 3244 has AIName SmartAI and no rows, so it only melees (legion_lint L19).
DELETE FROM `smart_scripts` WHERE `entryorguid` = 3244 AND `source_type` = 0 AND `id` = 0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(3244, 0, 0, 0, '', 2, 0, 100, 1, 30, 60, 0, 0, 0, 11, 7272, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Greater Plainstrider - Between 30-60% Health - Cast Dust Cloud (No Repeat)');
