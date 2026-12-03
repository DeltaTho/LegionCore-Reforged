-- The Lost Isles, 14244 Up, Up & Away!: Gallywix comes, names the player, and runs to the Rocket Sling.
-- On accepting 14244 at Sassy the player casts 68815 "Up, Up & Away!: Quest Accept" (Sassy's SmartAI): Trade Prince Gallywix
-- appears by the sling (personal summon, 60 s, at the sniffed spot), yells his three lines to the player (the last "Mark my
-- words! I'm gonna get you, <name>!"), runs to the sling and is gone 8 s later.
-- His own Sling Rocket (68819 -> 68817 summons 36514 above the sling; 7.3.5: infinite duration, wild, VehicleId 0 in Legion)
-- and its flight are event brief E6 (section C-L2b): that section adds the cast (action list 3651300) with the
-- spell_target_position of 68817 and the rocket. Left out here so no rocket is summoned that nothing seats or removes.
-- Was: a static Gallywix 36513 stood beside Sassy at the Wild Overlook from Forward Movement on, yelling his three lines
-- every 30-50 s to nobody ($n stayed literal, legion_lint L1), and nothing happened on accept.
-- Also the sniffed summon spot of the player's own Sling Rocket (68804, 36505, Flight 1): above the sling (GO 196439 at
-- 878.67, 2741.24, 123.23), where npc_sling_rocket's path starts (point 1 at 882.5, 2726.1, 146.1), not at the player.
-- Sourced: 68815 / 68804 spell_target_position (TDB 12.1 and 4.4.2; orientations MoP's), SummonProperties 3048 (personal);
-- wiki "Gallywix runs to the rocket sling and takes off"; neither TDB spawns 36513 statically.
-- Ours: the spot 3 yd from the sling he runs to, and the timings after his last line.
DELETE FROM `creature` WHERE `guid` = 190063 AND `id` = 36513;
DELETE FROM `creature_addon` WHERE `guid` = 190063;

DELETE FROM `spell_target_position` WHERE `id` IN (68804,68815);
INSERT INTO `spell_target_position` (`id`,`target_map`,`target_position_x`,`target_position_y`,`target_position_z`,`target_orientation`) VALUES
(68804,648,878.42,2740.18,130.784,4.91261),
(68815,648,856.168,2751.02,118.784,2.27097);
DELETE FROM `smart_scripts` WHERE `entryorguid` = 36425 AND `source_type` = 0 AND `id` = 1;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(36425,0,1,0,'',47,0,100,0,14244,0,0,0,0,85,68815,2,0,0,0,0,7,0,0,0,0,0,0,0,0,'Sassy Hardwrench - On Quest Up, Up & Away! Accepted - Invoker Cast Quest Accept (summons Gallywix)');

UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 36513 AND `ScriptName` = '';
DELETE FROM `smart_scripts` WHERE (`entryorguid` = 36513 AND `source_type` = 0) OR (`entryorguid` = 3651300 AND `source_type` = 9);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(36513,0,0,0,'',54,0,100,0,0,0,0,0,0,80,3651300,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Trade Prince Gallywix - On Just Summoned - Run Script'),
(3651300,9,0,0,'',0,0,100,0,1,1,0,0,0,1,0,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Trade Prince Gallywix - On Script - Say Line 0 to the summoner'),
(3651300,9,1,0,'',0,0,100,0,8000,8000,0,0,0,1,1,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Trade Prince Gallywix - On Script - Say Line 1 to the summoner'),
(3651300,9,2,0,'',0,0,100,0,20000,20000,0,0,0,1,2,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Trade Prince Gallywix - On Script - Say Line 2 to the summoner'),
(3651300,9,3,0,'',0,0,100,0,1000,1000,0,0,0,59,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Trade Prince Gallywix - On Script - Set Run'),
(3651300,9,4,0,'',0,0,100,0,0,0,0,0,0,69,1,0,0,0,0,0,8,0,0,0,0,876.0,2743.0,122.6,0,'Trade Prince Gallywix - On Script - Run to the Rocket Sling'),
(3651300,9,5,0,'',0,0,100,0,8000,8000,0,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Trade Prince Gallywix - On Script - Despawn at the Rocket Sling (E6 adds his rocket before this)');
