-- Western Plaguelands: Scarlet Hunter 1831, Scarlet Medic 10605 and Scarlet Invoker 1835 are SmartAI entries with 0 rows in Legion
-- (AIName set, nothing to run), so they fought melee only. MoP's rows are ported unchanged (same event/action/target numbers in both
-- cores, spells Shoot 6660, Summon Scarlet Hound 17164, Resist Arcane 17175, Renew 11640, Flash Heal 17137, Arcane Missiles 15736 and
-- Arcane Explosion 11975 exist in 7.3.5 as casts of the same kind), timers kept. No ScriptName; no other row uses these entries.
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 1831 AND `ScriptName` = '';
DELETE FROM `smart_scripts` WHERE `entryorguid` = 1831 AND `source_type` = 0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(1831, 0, 0, 0, '', 0, 0, 100, 0, 0, 0, 2300, 3900, 0, 11, 6660, 64, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Scarlet Hunter - In Combat CMC - Cast ''Shoot'''),
(1831, 0, 1, 0, '', 2, 0, 100, 1, 0, 15, 0, 0, 0, 25, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Scarlet Hunter - Between 0-15% Health - Flee For Assist (No Repeat)'),
(1831, 0, 2, 0, '', 25, 0, 100, 0, 0, 0, 0, 0, 0, 11, 17164, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Scarlet Hunter - On Reset - Cast to summon Scarlet Hound');
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 10605 AND `ScriptName` = '';
DELETE FROM `smart_scripts` WHERE `entryorguid` = 10605 AND `source_type` = 0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(10605, 0, 0, 0, '', 1, 0, 100, 0, 0, 0, 0, 0, 0, 11, 17175, 32, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Scarlet Medic - Out of Combat - Cast ''Resist Arcane'''),
(10605, 0, 1, 0, '', 2, 0, 100, 1, 5, 95, 0, 0, 0, 11, 11640, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Scarlet Medic - Between 5-95% Health - Cast ''Renew'' (No Repeat)'),
(10605, 0, 2, 0, '', 2, 0, 100, 1, 5, 20, 0, 0, 0, 11, 17137, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Scarlet Medic - Between 5-20% Health - Cast ''Flash Heal'' (No Repeat)');
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 1835 AND `ScriptName` = '';
DELETE FROM `smart_scripts` WHERE `entryorguid` = 1835 AND `source_type` = 0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(1835, 0, 0, 0, '', 0, 0, 100, 0, 2000, 6000, 12000, 16000, 0, 11, 15736, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Scarlet Invoker - In Combat - Cast ''Arcane Missiles'' (No Repeat)'),
(1835, 0, 1, 0, '', 0, 0, 100, 0, 8000, 11000, 12000, 20000, 0, 11, 11975, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Scarlet Invoker - In Combat - Cast ''Arcane Explosion'' (No Repeat)'),
(1835, 0, 2, 0, '', 2, 0, 100, 1, 0, 15, 0, 0, 0, 25, 1, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Scarlet Invoker - Between 0-15% Health - Flee For Assist (No Repeat)');
