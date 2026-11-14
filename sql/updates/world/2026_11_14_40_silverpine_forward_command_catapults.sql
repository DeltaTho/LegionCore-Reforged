-- Ruins of Gilneas: the Forsaken Catapults (45282) at Forward Command (spawned by 2026_11_14_31) had no script. Wowhead (MoP
-- Classic) has them casting Plague Barrel (84804, missile -> 84803 impact and the Plague Slime pool 84802) and Flame Breath
-- (84806 -> 84807 frontal cone); the spells are unchanged in 7.3.5. They hold their ground, lob barrels at what they fight and
-- breathe fire at anything that closes in; the timings are ours (MoP 986_55). The Blightspreader crews' Demoralizing Shout
-- (45374, the other half of MoP 986_55) is in scope F's 2026_11_14_71.
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=45282 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=45282 AND `source_type`=0 AND `id` BETWEEN 0 AND 3;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(45282, 0, 0, 1, '', 4, 0, 100, 0, 0, 0, 0, 0, 0, 21, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Forsaken Catapult - On Aggro - Disable Combat Movement'),
(45282, 0, 1, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 20, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Forsaken Catapult - On Aggro - Disable Melee'),
(45282, 0, 2, 0, '', 0, 0, 100, 0, 1000, 3000, 7000, 9000, 0, 11, 84804, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Forsaken Catapult - In Combat - Cast Plague Barrel'),
(45282, 0, 3, 0, '', 9, 0, 100, 0, 0, 8, 10000, 14000, 0, 11, 84806, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Forsaken Catapult - Within 0-8 Range - Cast Flame Breath');
