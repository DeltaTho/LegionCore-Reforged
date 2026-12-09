-- Azshara (Legion port, scope C3), A Hello to Arms 24458: Friz Groundspin's airlift. MoP (2026_12_16_84) plus the
-- older LoA rows it built on, which Legion never had: Friz without menu or AI, the Loaned Gyrocopter 37020 without a
-- vehicle id (Summon Gyrocopter 69794 stops at "not a vehicle", SpellEffects.cpp:4030), script or path. The quest itself
-- is complete on accept, so today the player walks or takes the taxi to Bleenik.
-- Sourced (wiki A_Hello_to_Arms notes, quest objectives): Friz's quest line 36889, the option "Just give me the 'copter,
-- Friz." (36890), the autopilot tour of the harbor. Vehicle 570 = one passenger seat (6727); path = MoP's 29 points.

-- 1. Gossip: the quest text and the copter option only while the quest is in the log (complete on accept: QUEST_COMPLETE 28;
--    QUESTTAKEN 9 as the second ElseGroup for an incomplete state).
DELETE FROM `npc_text` WHERE `ID` = 15084;
INSERT INTO `npc_text` (`ID`,`Probability0`,`BroadcastTextID0`,`VerifiedBuild`) VALUES (15084,1,36889,0);
DELETE FROM `gossip_menu` WHERE `MenuID` = 10861 AND `TextID` = 15084;
INSERT INTO `gossip_menu` (`MenuID`,`TextID`) VALUES (10861,15084);
DELETE FROM `gossip_menu_option` WHERE `MenuID` = 10861 AND `OptionID` = 0;
INSERT INTO `gossip_menu_option` (`MenuID`,`OptionID`,`OptionNpc`,`OptionText`,`OptionBroadcastTextID`,`ActionMenuID`,`ActionPoiID`,`BoxCoded`,`BoxMoney`,`BoxText`,`BoxBroadcastTextID`,`VerifiedBuild`) VALUES
(10861,0,0,'Just give me the ''copter, Friz.',36890,0,0,0,0,'',0,0);
DELETE FROM `conditions` WHERE (`SourceTypeOrReferenceId` = 14 AND `SourceGroup` = 10861 AND `SourceEntry` IN (15083,15084)) OR (`SourceTypeOrReferenceId` = 15 AND `SourceGroup` = 10861 AND `SourceEntry` = 0);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(14,10861,15083,0,0,28,0,24458,0,0,1,0,'','Friz Groundspin - default text unless A Hello to Arms is in the log (not complete)'),
(14,10861,15083,0,0,9,0,24458,0,0,1,0,'','Friz Groundspin - default text unless A Hello to Arms is in the log (not in progress)'),
(14,10861,15084,0,0,28,0,24458,0,0,0,0,'','Friz Groundspin - airlift text while A Hello to Arms is complete'),
(14,10861,15084,0,1,9,0,24458,0,0,0,0,'','Friz Groundspin - airlift text while A Hello to Arms is in progress'),
(15,10861,0,0,0,28,0,24458,0,0,0,0,'','Friz Groundspin - copter option while A Hello to Arms is complete'),
(15,10861,0,0,1,9,0,24458,0,0,0,0,'','Friz Groundspin - copter option while A Hello to Arms is in progress');

-- 2. Friz force-casts the summon (69793 -> the player casts 69794 triggered, so a mounted player is not refused).
UPDATE `creature_template` SET `gossip_menu_id` = 10861, `npcflag` = `npcflag` | 1, `AIName` = 'SmartAI' WHERE `entry` = 37005;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 37005 AND `source_type` = 0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(37005,0,0,1,62,0,100,0,10861,0,0,0,0,11,69793,2,0,0,0,0,7,0,0,0,0,0,0,0,0,'Friz Groundspin - On Gossip Option 0 Selected - Cast ''Force Cast Ride Gyrocopter'' on Invoker'),
(37005,0,1,0,61,0,100,0,0,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Friz Groundspin - Linked - Close Gossip');

-- 3. The copter: vehicle 570, flying, on its path once its rider is seated; at the last point it empties its seat and goes
--    (the pattern of Legion's own Wings of Steel rows; the rider gets Parachute 61243 before the eject, as there). MoP started it 1 s after the summon and ended by removing all auras.
UPDATE `creature_template` SET `VehicleId` = 570, `AIName` = 'SmartAI', `speed_run` = 2 WHERE `entry` = 37020;
DELETE FROM `creature_template_movement` WHERE `CreatureId` = 37020;
INSERT INTO `creature_template_movement` (`CreatureId`,`Ground`,`Swim`,`Flight`,`Rooted`,`Random`) VALUES (37020,1,1,1,0,0);
DELETE FROM `smart_scripts` WHERE `entryorguid` = 37020 AND `source_type` = 0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(37020,0,0,3,27,0,100,0,0,0,0,0,0,53,1,37020,0,0,0,0,1,0,0,0,0,0,0,0,0,'Loaned Gyrocopter - On Passenger Boarded - Waypoint Start'),
(37020,0,3,0,61,0,100,0,0,0,0,0,0,64,1,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Loaned Gyrocopter - Linked - Store Rider As Target 1'),
(37020,0,1,4,40,0,100,0,29,37020,0,0,0,11,61243,2,0,0,0,0,12,1,0,0,0,0,0,0,0,'Loaned Gyrocopter - On Waypoint 29 Reached - Cast ''Parachute'' On Stored Rider'),
(37020,0,4,2,61,0,100,0,0,0,0,0,0,11,68576,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Loaned Gyrocopter - Linked - Cast ''Eject All Passengers'''),
(37020,0,2,0,61,0,100,0,0,0,0,0,0,41,2000,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Loaned Gyrocopter - Linked - Despawn after 2 s');
DELETE FROM `waypoints` WHERE `entry` = 37020;
INSERT INTO `waypoints` (`entry`,`pointid`,`position_x`,`position_y`,`position_z`,`point_comment`) VALUES
(37020,1,2656.65,-6219.88,105.632,'Loaned Gyrocopter'),
(37020,2,2676.3,-6239.93,109.579,'Loaned Gyrocopter'),
(37020,3,2689.74,-6251.42,112.079,'Loaned Gyrocopter'),
(37020,4,2721.94,-6277.25,117.834,'Loaned Gyrocopter'),
(37020,5,2752.17,-6300.9,123.305,'Loaned Gyrocopter'),
(37020,6,2816.69,-6346.41,133.194,'Loaned Gyrocopter'),
(37020,7,2911.92,-6422.65,92.2494,'Loaned Gyrocopter'),
(37020,8,3015.21,-6512.21,71.1104,'Loaned Gyrocopter'),
(37020,9,3114.52,-6615.2,84.7494,'Loaned Gyrocopter'),
(37020,10,3231.22,-6731.44,117.638,'Loaned Gyrocopter'),
(37020,11,3287.7,-6786.96,141.166,'Loaned Gyrocopter'),
(37020,12,3392.02,-6857.39,128.916,'Loaned Gyrocopter'),
(37020,13,3568.51,-6921.36,67.8049,'Loaned Gyrocopter'),
(37020,14,3598.82,-6870.69,108.055,'Loaned Gyrocopter'),
(37020,15,3597.52,-6804.56,128.611,'Loaned Gyrocopter'),
(37020,16,3617.69,-6788.74,132.249,'Loaned Gyrocopter'),
(37020,17,3633.01,-6766.65,129.638,'Loaned Gyrocopter'),
(37020,18,3638.02,-6743.81,133.305,'Loaned Gyrocopter'),
(37020,19,3625.07,-6698.33,119.333,'Loaned Gyrocopter'),
(37020,20,3600.02,-6655.69,118.972,'Loaned Gyrocopter'),
(37020,21,3580.93,-6632.53,122.166,'Loaned Gyrocopter'),
(37020,22,3530.62,-6621.18,106.083,'Loaned Gyrocopter'),
(37020,23,3443.29,-6623.06,85.7771,'Loaned Gyrocopter'),
(37020,24,3427.29,-6586.64,84.1938,'Loaned Gyrocopter'),
(37020,25,3438.81,-6563.61,83.9995,'Loaned Gyrocopter'),
(37020,26,3466.98,-6555.02,80.5828,'Loaned Gyrocopter'),
(37020,27,3490.4,-6546.48,55.0828,'Loaned Gyrocopter'),
(37020,28,3509.38,-6546.99,41.9994,'Loaned Gyrocopter'),
(37020,29,3520.12,-6548.22,41.5827,'Loaned Gyrocopter');

-- 4. Friz's gossip-select row (event id 0) also fires for a hidden option: the source-15 gate again, as source 22.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 22 AND `SourceGroup` = 1 AND `SourceEntry` = 37005 AND `SourceId` = 0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,1,37005,0,0,28,0,24458,0,0,0,0,'','Friz Groundspin - the copter row fires only with A Hello to Arms complete'),
(22,1,37005,0,1,9,0,24458,0,0,0,0,'','Friz Groundspin - the copter row fires only with A Hello to Arms in progress');
