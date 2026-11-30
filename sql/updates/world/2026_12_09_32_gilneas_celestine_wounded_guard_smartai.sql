-- Gilneas: Celestine of the Harvest channels Nature Channeling when out of combat, and the Wounded Guards look wounded
-- (Wounded, every 30 s out of combat), as in MoP. Ported as-is from mop_world smart_scripts 35873 id 0 and 47091 id 3
-- (event 1 UPDATE_OOC, action 11 CAST, target 1 SELF: the same numbers in both cores). Neither entry had AIName or
-- ScriptName in Legion.
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (35873,47091) AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (35873,47091) AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(35873,0,0,0,1,0,100,0,1000,1000,0,0,0,11,13236,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Celestine of the Harvest - OOC - Cast Nature Channeling'),
(47091,0,0,0,1,0,100,0,1,1,30000,30000,0,11,46577,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Wounded Guard - OOC every 30 s - Cast Wounded');
