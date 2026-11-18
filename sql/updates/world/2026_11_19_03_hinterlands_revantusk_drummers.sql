-- The Hinterlands, Revantusk Village: the three Revantusk Drummers on the platform drum.
-- Legion: 14734 (guids 104103, 104104, 104120) already stand still on the TDB spots (MovementType 0), with no AI (AIName '').
-- Sourced: TDB 4.4.2 and 12.1.0 smart_scripts 14734 (AIName SmartAI in 12.1.0's sniffed template): out of combat, play emote 36
-- every 1.2 s; MoP 9fe57a08. Legion numbers: event 1 UPDATE_OOC, action 5 PLAY_EMOTE, target 1 SELF (same as TDB).
-- Overwrites Legion rows: creature_template 14734 AIName '' -> SmartAI (it had no AI rows, so its generic AI had nothing to cast:
-- no creature_template_spell rows). The MoP part that stopped them wandering is not needed (Legion's spawns already stand).
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=14734;
DELETE FROM `smart_scripts` WHERE `entryorguid`=14734 AND `source_type`=0 AND `id`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(14734,0,0,0,'',1,0,100,0,1200,1200,1200,1200,0,5,36,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Revantusk Drummer - OOC - Play Emote 36');
