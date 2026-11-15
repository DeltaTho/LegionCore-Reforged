-- Hillsbrad Foothills, Durnholde Keep and Dun Garok: Zephyrus, Bloodvenom, Teracula and Infernus (the Durnholde Challenge,
-- 28643-28646) and the Dun Garok Spirits cast their abilities on scripted timers: Zephyrus's Tornado every 18-22 s and Wind Shear
-- when his victim casts, Water Spout and Rupture Line every 12-15 s, Conflagration every 17-20 s, Rush of Flame only below 60%
-- health, Ghostly Touch every 20-25 s.
-- Legion before this file: no AIName, so the generic AI cast every creature_template_spell entry from the pull on timers derived
-- from the spell (5-10 s for these instants and casts): a tornado every 5-10 s, Wind Shear on a timer rather than on a cast,
-- Infernus's charge and a loose fire patch (75024) from full health. SmartAI replaces it (the creature_template_spell rows stay).
-- Sourced: the SmartAI rows of TDB 4.4.2 and 12.1.0 (identical; TC-scripted values, no sniffed timers exist for these mobs).
-- Ours: Wind Shear targets the victim whose cast fired the event (the TDBs target the last of the threat list). MoP's 20-30 s
-- Wind Shear (its 987 ability file) is not taken: the TDBs have 5-8 s.
-- Event 0 UPDATE_IC (first min/max, repeat min/max), 2 HEALTH_PCT (min %, max %, repeat min/max), 13 VICTIM_CASTING (repeat
-- min/max); action 11 CAST (spell, cast flags: 2 TRIGGERED); targets 1 SELF, 2 VICTIM, 4 HOSTILE_LAST_AGGRO.
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (49263,49264,49265,49266,49269);
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (49263,49264,49265,49266,49269) AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(49263,0,0,0,'',0,0,100,0,5000,8000,18000,22000,0,11,80066,0,0,0,0,0,4,0,0,0,0,0,0,0,0,'Zephyrus - In Combat - Cast Tornado'),
(49263,0,1,0,'',13,0,100,0,5000,8000,0,0,0,11,95038,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Zephyrus - On Victim Casting - Cast Wind Shear'),
(49264,0,0,0,'',0,0,100,0,5000,8000,12000,15000,0,11,39207,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Bloodvenom - In Combat - Cast Water Spout'),
(49265,0,0,0,'',0,0,100,0,5000,8000,12000,15000,0,11,89932,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Teracula - In Combat - Cast Rupture Line'),
(49266,0,0,0,'',0,0,100,0,5000,8000,17000,20000,0,11,90257,0,0,0,0,0,4,0,0,0,0,0,0,0,0,'Infernus - In Combat - Cast Conflagration'),
(49266,0,1,0,'',2,0,100,0,0,60,22000,25000,0,11,75025,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'Infernus - Below 60% Health - Cast Rush of Flame'),
(49269,0,0,0,'',0,0,100,0,5000,8000,20000,25000,0,11,31376,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Dun Garok Spirit - In Combat - Cast Ghostly Touch');
