-- Northern Barrens: Mad Magglish throws his Smoke Bomb in a fight, as on retail.
-- Legion gives 3655 AIName 'SmartAI' but no smart_scripts row (legion_lint L19), so his creature_template_spell list
-- (Smoke Bomb 7964, Sneak 22766) is never used (SmartAI does not read it) and he only melees.
-- Row as TDB 12.1 and 4.4.2 (identical, id 1): in combat, Smoke Bomb on self at once and every 9 s.
-- 7.3.5 spell (spell_diff, area 17): 7964 unchanged from 5.4.8, stun on enemies round the caster.
-- Not added: MoP's / AzerothCore's out-of-combat Sneak 22766 (id 0): neither TDB has it.
-- Spawn: one, 87039 (area 6511, the Wailing Caverns hollow); no guid SmartAI. Removes no Legion row.
DELETE FROM `smart_scripts` WHERE `entryorguid` = 3655 AND `source_type` = 0 AND `id` = 1;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(3655, 0, 1, 0, '', 0, 0, 100, 0, 0, 0, 9000, 9000, 0, 11, 7964, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Mad Magglish - In Combat - Cast Smoke Bomb');
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 3655 AND `ScriptName` = '';
