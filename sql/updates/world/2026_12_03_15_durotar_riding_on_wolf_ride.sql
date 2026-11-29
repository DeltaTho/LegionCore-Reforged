-- Durotar, Sen'jin Village: Riding On (25171): Raider Jhash's Durotar Riding Wolf carries the player through the Sen'jin gate and up the
-- road to Razor Hill, with Raider Kerr running behind and the "Bad dog!" pit stop.
-- Legion before: Jhash's gossip (10676 id 3, UWOW) summoned a Black Wolf 357 (vehicle 490) beside him for 300 s, left the gossip open,
-- and the player had to click it (spellclick 63151); its path 357 (17 points) skipped the pit stop and Kerr. Anyone could click
-- another player's wolf. 39239 Durotar Riding Wolf (the ride creature: 7.3.5 spell 73678 summons it, vehicle 678, in Legion's
-- creature_template_wdb VerifiedBuild 22566) had no AI and no path; Raider Kerr 10682 had AIName SmartAI and no rows.
-- Sourced (MoP f5c68424): TDB 12.1.0 smart_scripts 39239 and waypoint paths 3923900/3923901 (here one path, points 1-11 the gate leg,
-- 12-45 the road), sound 6319 B_WolfriderPissed3 and the Accident puddle 203112, Raider Kerr (76496 in the TDB, 80 s), Wowhead 25171
-- 2011-06-21 [+33] "...Oh, BAD DOG!" and 2010-11-24 "the wolf took a pit stop".
-- Boarding: 73678 (SummonProperties 161, vehicle category) - Legion's Spell::EffectSummonType SUMMON_CATEGORY_VEHICLE has the caster
-- cast Ride Vehicle Hardcoded (46598) triggered on the summon (SpellEffects.cpp:4006-4031); seat 7600 FlagsB 0x02000000 (7.3.5).
-- Ours (MoP): the path and Kerr start when the passenger boards; a wolf nobody boarded in 2.5 s despawns; when the passenger leaves
-- the wolf sends its own stored Kerr away and despawns; Kerr is summoned by the wolf with a 150 s timed despawn, passive, following
-- his wolf at 2 yd / 4 rad. Ours (Legion): WP_START without the escort quest parameter (25171 completes on accept); Jhash's cast
-- with cast flag 2 TRIGGERED (MoP 16 = Legion FORCE_TARGET_SELF, not needed), so a mounted player still gets the wolf.
-- Replaces Legion's smart_scripts 10676 id 3 (summon 357). Legion's 357 rows stay (nothing else summons 357).
DELETE FROM `smart_scripts` WHERE `entryorguid` = 10676 AND `source_type` = 0 AND `id` IN (3, 4);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(10676,0,3,4,'',62,0,100,0,11189,0,0,0,0,85,73678,2,0,0,0,0,7,0,0,0,0,0,0,0,0,'Raider Jhash - On Gossip Select - Invoker Cast Summon Durotar Riding Wolf (triggered: a mounted player still gets it)'),
(10676,0,4,0,'',61,0,100,0,0,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Raider Jhash - Linked To Id 3 - Close Gossip');
DELETE FROM `waypoints` WHERE `entry` = 39239;
INSERT INTO `waypoints` (`entry`,`pointid`,`position_x`,`position_y`,`position_z`,`point_comment`) VALUES
(39239,1,-787.175,-4851.32,19.3997,'Durotar Riding Wolf - gate to the pit stop'),
(39239,2,-757.425,-4830.07,19.1497,'Durotar Riding Wolf - gate to the pit stop'),
(39239,3,-741.175,-4816.82,22.1497,'Durotar Riding Wolf - gate to the pit stop'),
(39239,4,-728.175,-4805.57,25.6497,'Durotar Riding Wolf - gate to the pit stop'),
(39239,5,-716.925,-4795.07,29.6497,'Durotar Riding Wolf - gate to the pit stop'),
(39239,6,-701.675,-4781.57,33.6497,'Durotar Riding Wolf - gate to the pit stop'),
(39239,7,-680.175,-4763.32,33.8997,'Durotar Riding Wolf - gate to the pit stop'),
(39239,8,-663.175,-4746.82,33.8997,'Durotar Riding Wolf - gate to the pit stop'),
(39239,9,-641.925,-4731.07,33.8997,'Durotar Riding Wolf - gate to the pit stop'),
(39239,10,-621.175,-4725.07,34.8997,'Durotar Riding Wolf - gate to the pit stop'),
(39239,11,-606.297,-4724.68,34.9756,'Durotar Riding Wolf - gate to the pit stop'),
(39239,12,-591.606,-4735.14,33.6657,'Durotar Riding Wolf'),
(39239,13,-555.918,-4744.07,33.2341,'Durotar Riding Wolf'),
(39239,14,-525.587,-4756.05,32.8557,'Durotar Riding Wolf'),
(39239,15,-499.273,-4766.02,32.3088,'Durotar Riding Wolf'),
(39239,16,-469.24,-4774.02,32.4108,'Durotar Riding Wolf'),
(39239,17,-441.08,-4780.39,32.7105,'Durotar Riding Wolf'),
(39239,18,-415.996,-4791.22,32.3369,'Durotar Riding Wolf'),
(39239,19,-392.153,-4803.29,32.4044,'Durotar Riding Wolf'),
(39239,20,-372.151,-4811.6,32.2775,'Durotar Riding Wolf'),
(39239,21,-347.844,-4812.67,31.8915,'Durotar Riding Wolf'),
(39239,22,-318.059,-4807.02,30.2798,'Durotar Riding Wolf'),
(39239,23,-292.337,-4801.08,29.6089,'Durotar Riding Wolf'),
(39239,24,-263.773,-4795.03,27.5809,'Durotar Riding Wolf'),
(39239,25,-229.802,-4786.03,25.2157,'Durotar Riding Wolf'),
(39239,26,-198.078,-4774.98,23.7437,'Durotar Riding Wolf'),
(39239,27,-168.069,-4764.53,23.2603,'Durotar Riding Wolf'),
(39239,28,-132.807,-4753.15,22.5032,'Durotar Riding Wolf'),
(39239,29,-105.254,-4747,21.8531,'Durotar Riding Wolf'),
(39239,30,-74.9219,-4746.31,20.7799,'Durotar Riding Wolf'),
(39239,31,-41.0833,-4747.56,21.1075,'Durotar Riding Wolf'),
(39239,32,-17.0382,-4749.41,21.545,'Durotar Riding Wolf'),
(39239,33,16.5677,-4746.46,22.0367,'Durotar Riding Wolf'),
(39239,34,42.1007,-4743.79,20.907,'Durotar Riding Wolf'),
(39239,35,58.1111,-4744.43,19.7751,'Durotar Riding Wolf'),
(39239,36,82.6597,-4743.16,17.7463,'Durotar Riding Wolf'),
(39239,37,97.8628,-4746.3,16.8021,'Durotar Riding Wolf'),
(39239,38,122.576,-4760.18,13.7035,'Durotar Riding Wolf'),
(39239,39,141.448,-4767.58,12.2902,'Durotar Riding Wolf'),
(39239,40,156.293,-4760.38,11.8314,'Durotar Riding Wolf'),
(39239,41,182.731,-4750.92,11.3994,'Durotar Riding Wolf'),
(39239,42,211.969,-4745.92,10.3757,'Durotar Riding Wolf'),
(39239,43,231.312,-4739.25,10.1021,'Durotar Riding Wolf'),
(39239,44,241.84,-4736.72,10.1021,'Durotar Riding Wolf'),
(39239,45,249.76,-4737.88,10.1021,'Durotar Riding Wolf');
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` IN (39239, 10682) AND `ScriptName` = '';
DELETE FROM `smart_scripts` WHERE `entryorguid` = 39239 AND `source_type` = 0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(39239,0,0,8,'',27,0,100,0,0,0,0,0,0,80,3923900,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'Durotar Riding Wolf - On Passenger Boarded - Run Script (Kerr, path)'),
(39239,0,1,5,'',40,0,100,0,11,39239,0,0,0,54,3600,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Durotar Riding Wolf - On Waypoint 11 Reached - Pause 3.6 s (pit stop)'),
(39239,0,2,3,'',58,0,100,0,45,39239,0,0,0,28,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Durotar Riding Wolf - On Waypoint 45 Ended - Remove All Auras (set the rider down)'),
(39239,0,3,4,'',61,0,100,0,0,0,0,0,0,45,0,1,0,0,0,0,12,1,0,0,0,0,0,0,0,'Durotar Riding Wolf - Linked To Id 2 - Set Data 0 1 on its own Raider Kerr (stored)'),
(39239,0,4,0,'',61,0,100,0,0,0,0,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Durotar Riding Wolf - Linked To Id 3 - Despawn'),
(39239,0,5,6,'',61,0,100,0,0,0,0,0,0,4,6319,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Durotar Riding Wolf - Linked To Id 1 - Play Sound 6319 (Bad dog!)'),
(39239,0,6,0,'',61,0,100,0,0,0,0,0,0,50,203112,10,0,0,0,0,1,0,0,0,0,0,0,0,0,'Durotar Riding Wolf - Linked To Id 5 - Summon Gameobject Accident (10 s)'),
(39239,0,7,0,'',54,0,100,0,0,0,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Durotar Riding Wolf - On Just Summoned - Set Event Phase 1 (waiting for its rider)'),
(39239,0,8,0,'',61,0,100,0,0,0,0,0,0,22,2,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Durotar Riding Wolf - Linked To Id 0 - Set Event Phase 2 (ridden)'),
(39239,0,9,0,'',1,1,100,1,2500,2500,0,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Durotar Riding Wolf - Out of Combat 2.5 s (Phase 1, nobody boarded) - Despawn'),
(39239,0,10,11,'',28,0,100,0,0,0,0,0,0,45,0,1,0,0,0,0,12,1,0,0,0,0,0,0,0,'Durotar Riding Wolf - On Passenger Removed - Set Data 0 1 on its own Raider Kerr (stored)'),
(39239,0,11,0,'',61,0,100,0,0,0,0,0,0,41,1000,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Durotar Riding Wolf - Linked To Id 10 - Despawn in 1 s'),
(39239,0,12,0,'',17,0,100,0,10682,0,0,0,0,64,1,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Durotar Riding Wolf - On Raider Kerr Summoned - Store Him (target list 1)');
DELETE FROM `smart_scripts` WHERE `entryorguid` = 3923900 AND `source_type` = 9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(3923900,9,0,0,'',0,0,100,0,1000,1000,0,0,0,12,10682,3,150000,0,0,0,1,0,0,0,0,0,0,0,0,'Durotar Riding Wolf - On Script - Summon Raider Kerr (150 s timed despawn)'),
(3923900,9,1,0,'',0,0,100,0,2000,2000,0,0,0,53,1,39239,0,0,0,0,1,0,0,0,0,0,0,0,0,'Durotar Riding Wolf - On Script - Waypoint Start');
DELETE FROM `smart_scripts` WHERE `entryorguid` = 10682 AND `source_type` = 0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(10682,0,0,1,'',54,0,100,0,0,0,0,0,0,59,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Raider Kerr - On Just Summoned - Set Run'),
(10682,0,1,0,'',61,0,100,0,0,0,0,0,0,29,2,4,0,0,0,0,23,0,0,0,0,0,0,0,0,'Raider Kerr - Linked To Id 0 - Follow Owner/Summoner (his wolf) at 2 yd, angle 4 rad'),
(10682,0,2,0,'',38,0,100,0,0,1,0,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Raider Kerr - On Data Set 0 1 - Despawn'),
(10682,0,3,0,'',54,0,100,0,0,0,0,0,0,8,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Raider Kerr - On Just Summoned - Set React State Passive');
