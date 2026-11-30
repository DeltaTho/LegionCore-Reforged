-- Eastern Plaguelands: creatures that fought melee only in Legion get MoP's SmartAI cast rows. In this core an entry with no
-- AIName/ScriptName gets the Permit AI, which does not cast creature_template spell1-8, and a SmartAI entry with 0 rows casts
-- nothing; so Omasum Blighthoof 45867, Karthis Darkrune 45868, Stitched Golem 8545, Frenzied Plaguehound 8598, Noxious Plaguebat
-- 8601, Carrion Grub 8605/8603, Duggan Wildhammer 10817, the Argent Sentries 47060/16378/51986, Knight of the Ebon Blade 31094,
-- Skullmage 45691, Noxious Assassin 45692, Overstuffed Golem 45851, Plaguehound Runt 8596, Dread Weaver 8528 and Death Singer
-- 8542 had no abilities. Events 0/1/2/4/6/7/9/11/13/25/67, actions 1/11/20/21/23/25/40 and targets 1/2/5/6/7 have the same numbers
-- in both cores, the cast flags (1, 2, 32, 64) too; all 42 spells exist in 7.3.5 as casts of the same kind. MoP timers kept.
-- No ScriptName on any entry; every entry had 0 Legion rows except Dark Caster 8526, which has Shadow Bolt and Shadow Word: Pain:
-- only MoP's third row (Shadow Bolt at a random target, 11-14 s / 22-25 s) is added there as id 2, the other two stay.
-- Left out: Overstuffed Golem 45851 row 2 (Spellhit 85555 Burn Corpse -> despawn after 5 s), a quest-event behaviour, not a combat cast.
-- The Bloodworm Omasum summons (42850, L7 lint row) still casts nothing: its AI is a separate item.
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 45867 AND `ScriptName` = '';
DELETE FROM `smart_scripts` WHERE `entryorguid` = 45867 AND `source_type` = 0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(45867, 0, 0, 0, '', 0, 0, 100, 0, 10000, 10000, 21000, 25000, 0, 11, 79893, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Cast Bloodworm'),
(45867, 0, 1, 0, '', 0, 0, 100, 0, 5000, 5000, 15000, 15000, 0, 11, 79887, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Cast Death and Decay'),
(45867, 0, 2, 0, '', 9, 0, 100, 0, 10, 30, 15000, 25000, 0, 11, 79894, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Cast Death Grip on Close'),
(45867, 0, 3, 0, '', 0, 0, 100, 0, 3000, 6000, 7000, 10000, 0, 11, 79885, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Omasum Blighthoof - In Combat - Cast Heart Strike');
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 45868 AND `ScriptName` = '';
DELETE FROM `smart_scripts` WHERE `entryorguid` = 45868 AND `source_type` = 0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(45868, 0, 0, 0, '', 0, 0, 100, 0, 5000, 8000, 12000, 15000, 0, 11, 79899, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Cast Chains of Ice'),
(45868, 0, 1, 0, '', 0, 0, 100, 0, 4000, 9000, 10000, 19000, 0, 11, 79895, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Cast Frost Strike'),
(45868, 0, 2, 0, '', 9, 0, 100, 0, 0, 20, 15000, 25000, 0, 11, 79897, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Cast Icy Touch on Close'),
(45868, 0, 3, 0, '', 0, 0, 100, 0, 8000, 12000, 16000, 22000, 0, 11, 79896, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Karthis Darkrune - In Combat - Cast Howling Blast');
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 8545 AND `ScriptName` = '';
DELETE FROM `smart_scripts` WHERE `entryorguid` = 8545 AND `source_type` = 0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(8545, 0, 0, 0, '', 11, 0, 100, 1, 0, 0, 0, 0, 0, 11, 16577, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Stitched Golem - On Respawn - Cast ''Disease Cloud'' (No Repeat)');
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 8598 AND `ScriptName` = '';
DELETE FROM `smart_scripts` WHERE `entryorguid` = 8598 AND `source_type` = 0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(8598, 0, 0, 1, '', 2, 0, 100, 1, 0, 30, 0, 0, 0, 11, 8599, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Frenzied Plaguehound - Between 0-30% Health - Cast ''Enrage'' (No Repeat)'),
(8598, 0, 1, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Frenzied Plaguehound - Between 0-30% Health - Say Line 0 (No Repeat)'),
(8598, 0, 2, 0, '', 0, 0, 100, 0, 5000, 6000, 17000, 19000, 0, 11, 90789, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Cast Plague Bite');
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 8601 AND `ScriptName` = '';
DELETE FROM `smart_scripts` WHERE `entryorguid` = 8601 AND `source_type` = 0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(8601, 0, 0, 0, '', 0, 0, 100, 0, 2000, 6000, 9000, 12000, 0, 11, 7992, 32, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Noxious Plaguebat - In Combat - Cast ''Slowing Poison'' (No Repeat)');
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 8603 AND `ScriptName` = '';
DELETE FROM `smart_scripts` WHERE `entryorguid` = 8603 AND `source_type` = 0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(8603, 0, 0, 0, '', 0, 0, 100, 0, 4000, 7000, 8000, 12000, 0, 11, 16449, 32, 0, 0, 0, 0, 5, 0, 0, 0, 0, 0, 0, 0, 0, 'Carrion Grub - In Combat - Cast ''Maggot Slime'' (No Repeat)');
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 8605 AND `ScriptName` = '';
DELETE FROM `smart_scripts` WHERE `entryorguid` = 8605 AND `source_type` = 0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(8605, 0, 0, 0, '', 0, 0, 100, 0, 4000, 7000, 8000, 12000, 0, 11, 16449, 32, 0, 0, 0, 0, 5, 0, 0, 0, 0, 0, 0, 0, 0, 'Carrion Devourer - In Combat - Cast ''Maggot Slime'' (No Repeat)'),
(8605, 0, 1, 0, '', 6, 0, 100, 1, 0, 0, 0, 0, 0, 11, 17197, 7, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Carrion Devourer - On Just Died - Cast ''Maggot Goo'' (No Repeat)');
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 10817 AND `ScriptName` = '';
DELETE FROM `smart_scripts` WHERE `entryorguid` = 10817 AND `source_type` = 0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(10817, 0, 0, 1, '', 1, 0, 100, 0, 0, 0, 0, 0, 0, 21, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Duggan Wildhammer - Out of Combat - Disable Combat Movement'),
(10817, 0, 1, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 20, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Duggan Wildhammer - Out of Combat - Stop Attacking'),
(10817, 0, 2, 3, '', 4, 0, 100, 0, 0, 0, 0, 0, 0, 11, 15547, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Duggan Wildhammer - On Aggro - Cast ''Shoot'''),
(10817, 0, 3, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 23, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Duggan Wildhammer - On Aggro - Increment Phase By 1'),
(10817, 0, 4, 5, '', 9, 0, 100, 0, 5, 30, 2300, 3900, 0, 11, 15547, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Duggan Wildhammer - Within 5-30 Range - Cast ''Shoot'''),
(10817, 0, 5, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 40, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Duggan Wildhammer - Within 5-30 Range - Set Sheath Ranged'),
(10817, 0, 6, 7, '', 9, 0, 100, 0, 25, 80, 0, 0, 0, 21, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Duggan Wildhammer - Within 25-80 Range - Enable Combat Movement'),
(10817, 0, 7, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 20, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Duggan Wildhammer - Within 25-80 Range - Start Attacking'),
(10817, 0, 8, 9, '', 9, 0, 100, 0, 0, 5, 0, 0, 0, 21, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Duggan Wildhammer - Within 0-5 Range - Enable Combat Movement'),
(10817, 0, 9, 10, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 40, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Duggan Wildhammer - Within 0-5 Range - Set Sheath Melee'),
(10817, 0, 10, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 20, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Duggan Wildhammer - Within 0-5 Range - Start Attacking'),
(10817, 0, 11, 12, '', 9, 0, 100, 0, 5, 15, 0, 0, 0, 21, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Duggan Wildhammer - Within 5-15 Range - Disable Combat Movement'),
(10817, 0, 12, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 20, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Duggan Wildhammer - Within 5-15 Range - Stop Attacking'),
(10817, 0, 13, 0, '', 9, 0, 100, 0, 0, 5, 6000, 9000, 0, 11, 15284, 1, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Duggan Wildhammer - Within 0-5 Range - Cast ''Cleave'''),
(10817, 0, 14, 0, '', 2, 0, 100, 1, 0, 15, 0, 0, 0, 23, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Duggan Wildhammer - Between 0-15% Health - Increment Phase By 1'),
(10817, 0, 15, 16, '', 2, 0, 100, 0, 0, 15, 0, 0, 0, 21, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Duggan Wildhammer - Between 0-15% Health - Enable Combat Movement'),
(10817, 0, 16, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 25, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Duggan Wildhammer - Between 0-15% Health - Flee For Assist'),
(10817, 0, 17, 0, '', 7, 0, 100, 0, 0, 0, 0, 0, 0, 40, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Duggan Wildhammer - On Evade - Set Sheath Melee');
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 47060 AND `ScriptName` = '';
DELETE FROM `smart_scripts` WHERE `entryorguid` = 47060 AND `source_type` = 0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(47060, 0, 0, 0, '', 0, 0, 100, 0, 0, 0, 2300, 3900, 0, 11, 6660, 64, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Cast Shoot'),
(47060, 0, 1, 0, '', 13, 0, 100, 0, 20000, 30000, 0, 0, 0, 11, 15618, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Cast Snap Kick on Player Spell Cast'),
(47060, 0, 2, 0, '', 9, 0, 100, 0, 0, 5, 15000, 25000, 0, 11, 19643, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Cast Mortal Strike on Close');
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 16378 AND `ScriptName` = '';
DELETE FROM `smart_scripts` WHERE `entryorguid` = 16378 AND `source_type` = 0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(16378, 0, 0, 0, '', 0, 0, 100, 0, 0, 0, 2300, 3900, 0, 11, 6660, 64, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Cast Shoot'),
(16378, 0, 1, 0, '', 13, 0, 100, 0, 20000, 30000, 0, 0, 0, 11, 15618, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Cast Snap Kick on Player Spell Cast'),
(16378, 0, 2, 0, '', 9, 0, 100, 0, 0, 5, 15000, 25000, 0, 11, 19643, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Cast Mortal Strike on Close'),
(16378, 0, 3, 0, '', 4, 0, 100, 1, 0, 0, 0, 0, 0, 11, 25821, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Argent Sentry - On Aggro - Cast ''Charge'''),
(16378, 0, 4, 0, '', 0, 0, 100, 0, 1000, 3000, 9000, 12000, 0, 11, 18328, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Argent Sentry - In Combat - Cast ''Incapacitating Shout''');
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 51986 AND `ScriptName` = '';
DELETE FROM `smart_scripts` WHERE `entryorguid` = 51986 AND `source_type` = 0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(51986, 0, 0, 0, '', 9, 0, 100, 0, 0, 8, 12000, 18000, 0, 11, 18328, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Argent Sentry - Within 0-8 Range - Cast ''Incapacitating Shout'''),
(51986, 0, 1, 0, '', 0, 0, 100, 0, 2000, 4000, 8000, 12000, 0, 11, 19643, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Argent Sentry - In Combat - Cast ''Mortal Strike'''),
(51986, 0, 2, 0, '', 0, 0, 100, 0, 6000, 8000, 12000, 16000, 0, 11, 15618, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Argent Sentry - In Combat - Cast ''Snap Kick''');
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 31094 AND `ScriptName` = '';
DELETE FROM `smart_scripts` WHERE `entryorguid` = 31094 AND `source_type` = 0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(31094, 0, 0, 0, '', 0, 0, 100, 0, 9250, 14750, 10250, 15750, 0, 11, 52372, 1, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Knight of the Ebon Blade - In Combat - Cast Icy Touch'),
(31094, 0, 1, 0, '', 0, 0, 100, 0, 4500, 6200, 5500, 7200, 0, 11, 52374, 1, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Knight of the Ebon Blade - In Combat - Cast Blood Strike'),
(31094, 0, 2, 0, '', 0, 0, 100, 0, 3500, 9100, 4500, 11000, 0, 11, 52373, 1, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Knight of the Ebon Blade - In Combat - Cast Plague Strike'),
(31094, 0, 3, 0, '', 0, 0, 100, 0, 5200, 15500, 6200, 17500, 0, 11, 52375, 2, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Knight of the Ebon Blade - In Combat - Cast Death Coil');
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 45691 AND `ScriptName` = '';
DELETE FROM `smart_scripts` WHERE `entryorguid` = 45691 AND `source_type` = 0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(45691, 0, 0, 0, '', 0, 0, 100, 0, 0, 0, 3400, 4700, 0, 11, 9672, 64, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Cast Frostbolt'),
(45691, 0, 1, 0, '', 2, 0, 100, 1, 0, 15, 0, 0, 0, 25, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Flee at 15% HP'),
(45691, 0, 2, 0, '', 4, 0, 100, 1, 0, 0, 0, 0, 0, 11, 85243, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Cast Summon Chattering Swarm on Aggro'),
(45691, 0, 3, 0, '', 1, 0, 100, 1, 1000, 1000, 1000, 1000, 0, 11, 51733, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Cast Shadow Aura on Spawn'),
(45691, 0, 4, 0, '', 7, 0, 100, 1, 0, 0, 0, 0, 0, 11, 51733, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Cast Shadow Aura on Evade');
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 45692 AND `ScriptName` = '';
DELETE FROM `smart_scripts` WHERE `entryorguid` = 45692 AND `source_type` = 0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(45692, 0, 0, 0, '', 67, 0, 100, 0, 3900, 6900, 0, 0, 0, 11, 7159, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Casts Backstab'),
(45692, 0, 1, 0, '', 13, 0, 100, 0, 20000, 30000, 0, 0, 0, 11, 34802, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Cast Kick on Player Spell Cast'),
(45692, 0, 2, 0, '', 2, 0, 100, 1, 0, 15, 0, 0, 0, 25, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Flee at 15% HP');
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 45851 AND `ScriptName` = '';
DELETE FROM `smart_scripts` WHERE `entryorguid` = 45851 AND `source_type` = 0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(45851, 0, 0, 0, '', 0, 0, 100, 0, 5000, 8000, 12000, 15000, 0, 11, 14099, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Cast Mighty Blow'),
(45851, 0, 1, 0, '', 11, 0, 100, 1, 0, 0, 0, 0, 0, 11, 16577, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Cast Disease Cloud on Spawn');
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 8596 AND `ScriptName` = '';
DELETE FROM `smart_scripts` WHERE `entryorguid` = 8596 AND `source_type` = 0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(8596, 0, 0, 0, '', 0, 0, 100, 0, 5000, 8000, 12000, 15000, 0, 11, 31279, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Cast Swipe');
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 8528 AND `ScriptName` = '';
DELETE FROM `smart_scripts` WHERE `entryorguid` = 8528 AND `source_type` = 0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(8528, 0, 0, 0, '', 0, 0, 100, 0, 4000, 7000, 9000, 12000, 0, 11, 16568, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Dread Weaver - In Combat - Cast ''Mind Flay'''),
(8528, 0, 1, 0, '', 0, 0, 100, 0, 2000, 5000, 12000, 15000, 0, 11, 12542, 1, 0, 0, 0, 0, 6, 0, 0, 0, 0, 0, 0, 0, 0, 'Dread Weaver - In Combat - Cast ''Fear''');
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 8542 AND `ScriptName` = '';
DELETE FROM `smart_scripts` WHERE `entryorguid` = 8542 AND `source_type` = 0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(8542, 0, 0, 0, '', 0, 0, 100, 0, 2000, 5000, 12000, 15000, 0, 11, 5884, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Death Singer - In Combat - Cast ''Banshee Curse'' (No Repeat)'),
(8542, 0, 1, 0, '', 0, 0, 100, 0, 12000, 16000, 20000, 25000, 0, 11, 6605, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Death Singer - In Combat - Cast ''Terrifying Screech'' (No Repeat)');
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 8526 AND `ScriptName` = '';
DELETE FROM `smart_scripts` WHERE `entryorguid` = 8526 AND `source_type` = 0 AND `id` >= 2;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(8526, 0, 2, 0, '', 0, 0, 100, 0, 11000, 14000, 22000, 25000, 0, 11, 20825, 32, 0, 0, 0, 0, 5, 0, 0, 0, 0, 0, 0, 0, 0, 'Dark Caster - In Combat - Cast ''Shadow Bolt''');
