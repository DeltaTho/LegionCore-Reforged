-- Azshara (Legion port, scope C3), The Conquest of Azshara 24439: Commander Jarrodenus announces his Hadouken as he casts it.
-- MoP (2026_12_16_66).
-- Legion: the same four rows as MoP before its fix (both lines at once on aggro, Hadouken in silence), and they never ran:
-- AIName was '' (F2's 2026_12_30_69 switches it on; repeated here with the same value so that this file stands alone).
-- Removes: smart_scripts 36884/0/0-3 (rewritten below; the Hadouken and kick timers are kept).
-- creature_text 36884 groups 0 and 1 exist (43407 say, 43408 yell).
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 36884;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 36884 AND `source_type` = 0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(36884,0,0,1,9,0,100,0,0,40,25000,26000,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Commander Jarrodenus - Within 0-40 Range - Say Line 0 (Haaadoouuuu....)'),
(36884,0,1,0,61,0,100,0,0,0,0,0,0,11,81005,1,0,0,0,0,2,0,0,0,0,0,0,0,0,'Commander Jarrodenus - Linked - Cast ''Hadouken'''),
(36884,0,2,0,31,0,100,0,81005,0,5000,5000,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Commander Jarrodenus - On Spellhit Target ''Hadouken'' - Say Line 1 (... KEN!!)'),
(36884,0,3,0,0,0,100,0,6000,7000,14000,21000,0,11,81014,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Commander Jarrodenus - In Combat - Cast ''Flaming Dragon Kick''');
