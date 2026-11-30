-- Hinterlands, Quel'Danil Invader 43541 (Andorhal sparring): the Invader fights with Sinister Strike and Deadly Poison.
-- Cause: the entry has no spell in Legion; its only SmartAI row is id 0 (out of combat: attack the closest Highvale Swiftblade).
-- MoP's two in-combat rows are missing. The entry runs npc_wpl_andorhal_sparring, a SmartAI subclass, so its rows run.
-- Source: MoP smart_scripts 43541 id 0 and 1 (event 0 = update in combat, action 11 = cast, target 2 = victim; the enum values
-- are the same in Legion's SmartScriptMgr.h). Spells in 7.3.5: 14873 Sinister Strike, 3583 Deadly Poison.
-- Change: new ids 1 and 2, row 0 untouched.
DELETE FROM `smart_scripts` WHERE `entryorguid`=43541 AND `source_type`=0 AND `id` IN (1,2);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(43541,0,1,0,'',0,0,100,0,2000,3000,12000,13000,0,11,14873,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Quel''Danil Invader - In Combat - Cast ''Sinister Strike'''),
(43541,0,2,0,'',0,0,100,0,5000,6000,16000,19000,0,11,3583,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Quel''Danil Invader - In Combat - Cast ''Deadly Poison''');
