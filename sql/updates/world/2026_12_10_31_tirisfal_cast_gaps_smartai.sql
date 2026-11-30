-- Tirisfal Glades: four creatures cast nothing in Legion. mop_world gives them SmartAI (same event/action/target numbers in both
-- cores: events 0 UPDATE_IC, 1 OOC, 2 HEALTH_PCT, 4 AGGRO, 7 EVADE, 9 RANGE, 61 LINK; actions 11 CAST, 20 AUTO_ATTACK,
-- 21 ALLOW_COMBAT_MOVEMENT, 23 INC_EVENT_PHASE, 25 FLEE_FOR_ASSIST, 40 SET_SHEATH; targets 1 SELF, 2 VICTIM, 5 HOSTILE_RANDOM).
-- Legion has the AIName but no rows for 1911 Deeb, 10357 Ressan the Needler and 16096 Steamwheedle Bruiser, and no AIName for
-- 1553 Greater Duskbat. All spells exist in 7.3.5 (3242 Ravage, 9532 Lightning Bolt, 2607 Shock, 8281 Sonic Burst, 6660 Shoot,
-- 12024 Net) with the same effect shape; only Shoot and Lightning Bolt damage is rescaled. No ScriptName on any of them and no
-- guid script on their spawns. Lilian Voss and the Scarlet Bodyguard are quest-scripted and left alone.
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` IN (1553, 1911, 10357, 16096) AND `ScriptName` = '';
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (1553, 1911, 10357, 16096) AND `source_type` = 0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(1553, 0, 0, 0, '', 0, 0, 75, 0, 1000, 1000, 9000, 9000, 0, 11, 3242, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Greater Duskbat - In Combat - Cast ''Ravage'' (No Repeat)');
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(1911, 0, 0, 0, '', 0, 0, 100, 0, 0, 0, 2400, 3800, 0, 11, 9532, 64, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Deeb - In Combat CMC - Cast ''Lightning Bolt'''),
(1911, 0, 1, 0, '', 0, 0, 100, 0, 2000, 6000, 6000, 10000, 0, 11, 2607, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Deeb - In Combat - Cast ''Shock'''),
(1911, 0, 2, 0, '', 2, 0, 100, 1, 0, 15, 0, 0, 0, 25, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Deeb - Between 0-15% Health - Flee For Assist (No Repeat)');
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(10357, 0, 0, 0, '', 0, 0, 70, 0, 4000, 4000, 18000, 18000, 0, 11, 8281, 0, 0, 0, 0, 0, 5, 0, 0, 0, 0, 0, 0, 0, 0, 'Ressan the Needler - In Combat - Cast ''Sonic Burst''');
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(16096, 0, 0, 1, '', 1, 0, 100, 1, 0, 0, 0, 0, 0, 21, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Steamwheedle Bruiser - Out of Combat - Disable Combat Movement (No Repeat)'),
(16096, 0, 1, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 20, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Steamwheedle Bruiser - Out of Combat - Stop Attacking (No Repeat)'),
(16096, 0, 2, 3, '', 4, 0, 100, 1, 0, 0, 0, 0, 0, 11, 6660, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Steamwheedle Bruiser - On Aggro - Cast ''Shoot'' (No Repeat)'),
(16096, 0, 3, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 23, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Steamwheedle Bruiser - On Aggro - Increment Phase By 1 (No Repeat)'),
(16096, 0, 4, 5, '', 9, 1, 100, 0, 5, 30, 2200, 3800, 0, 11, 6660, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Steamwheedle Bruiser - Within 5-30 Range - Cast ''Shoot'' (Phase 1)'),
(16096, 0, 5, 0, '', 61, 1, 100, 0, 0, 0, 0, 0, 0, 40, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Steamwheedle Bruiser - Within 5-30 Range - Set Sheath Ranged (Phase 1)'),
(16096, 0, 6, 7, '', 9, 1, 100, 0, 25, 80, 0, 0, 0, 21, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Steamwheedle Bruiser - Within 25-80 Range - Enable Combat Movement (Phase 1)'),
(16096, 0, 7, 0, '', 61, 1, 100, 0, 0, 0, 0, 0, 0, 20, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Steamwheedle Bruiser - Within 25-80 Range - Start Attacking (Phase 1)'),
(16096, 0, 8, 9, '', 9, 1, 100, 0, 0, 5, 0, 0, 0, 21, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Steamwheedle Bruiser - Within 0-5 Range - Enable Combat Movement (Phase 1)'),
(16096, 0, 9, 10, '', 61, 1, 100, 0, 0, 0, 0, 0, 0, 40, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Steamwheedle Bruiser - Within 0-5 Range - Set Sheath Melee (Phase 1)'),
(16096, 0, 10, 0, '', 61, 1, 100, 0, 0, 0, 0, 0, 0, 20, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Steamwheedle Bruiser - Within 0-5 Range - Start Attacking (Phase 1)'),
(16096, 0, 11, 12, '', 9, 1, 100, 0, 5, 15, 0, 0, 0, 21, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Steamwheedle Bruiser - Within 5-15 Range - Disable Combat Movement (Phase 1)'),
(16096, 0, 12, 0, '', 61, 1, 100, 0, 0, 0, 0, 0, 0, 20, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Steamwheedle Bruiser - Within 5-15 Range - Stop Attacking (Phase 1)'),
(16096, 0, 13, 0, '', 0, 0, 100, 0, 500, 1800, 11000, 18000, 0, 11, 12024, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Steamwheedle Bruiser - In Combat - Cast ''Net'' (Phase 1)'),
(16096, 0, 14, 15, '', 2, 0, 100, 1, 0, 15, 0, 0, 0, 23, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Steamwheedle Bruiser - Between 0-15% Health - Increment Phase By 1 (No Repeat)'),
(16096, 0, 15, 16, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 21, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Steamwheedle Bruiser - Between 0-15% Health - Enable Combat Movement (No Repeat)'),
(16096, 0, 16, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 25, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Steamwheedle Bruiser - Between 0-15% Health - Flee For Assist (No Repeat)'),
(16096, 0, 17, 0, '', 7, 0, 100, 1, 0, 0, 0, 0, 0, 40, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Steamwheedle Bruiser - On Evade - Set Sheath Melee (No Repeat)');
