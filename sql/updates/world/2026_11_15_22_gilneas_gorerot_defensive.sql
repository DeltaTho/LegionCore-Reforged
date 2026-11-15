-- Gilneas: Gorerot 38331 (level 83, the jail) attacked every player who walked by in the battle stage before the battle.
--    He now fights only when attacked (REACT_DEFENSIVE, ours): the battle's militia and the jail's worgen engage him, and
--    players who join in. SmartAI ignores creature_template_spell, so his two template spells (Thunderclap 8078, Smash
--    71774, Legion's creature_template_spell rows) are cast by rows (timers ours). Liam's C++ still makes him yell (group 0).
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 38331 AND `ScriptName` = '';
DELETE FROM `smart_scripts` WHERE `entryorguid` = 38331 AND `source_type` = 0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(38331, 0, 0, 0, '', 25, 0, 100, 0, 0, 0, 0, 0, 0, 8, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Gorerot - On Reset (spawn, respawn, evade) - Set React Defensive'),
(38331, 0, 1, 0, '', 0, 0, 100, 0, 4000, 7000, 10000, 15000, 0, 11, 8078, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Gorerot - In Combat - Cast Thunderclap'),
(38331, 0, 2, 0, '', 0, 0, 100, 0, 8000, 12000, 14000, 20000, 0, 11, 71774, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Gorerot - In Combat - Cast Smash on victim');
