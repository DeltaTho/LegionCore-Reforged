-- The Lost Isles (25093 The Heads of the SI:7): Cyn Sprint (39142) sprints away once at 30 % health.
-- Legion's ids 0-2 (casts 3583, 60195, 60850) are kept; MoP's Sprint row was its id 2, which Legion uses: id 3.
DELETE FROM `smart_scripts` WHERE `entryorguid` = 39142 AND `source_type` = 0 AND `id` = 3;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(39142,0,3,0,'',2,0,100,1,0,30,0,0,0,11,66060,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Cyn Sprint - Between 0-30% Health - Cast Sprint (no repeat)');
