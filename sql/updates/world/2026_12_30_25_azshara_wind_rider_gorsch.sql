-- Azshara (Legion port, scope C3): Wind Rider Gorsch, the sick pilot beside Jr. Bombardier Hackel. MoP (2026_12_16_67).
-- Legion: npcflag 0, no menu, no texts, no AI. TDB 12.1: npcflag 1 (gossip), unit_flags 0x200, aura 69526 (Legion has the aura).
-- Menu 10849 / npc_text 15062 are free in Legion as on MoP; the chatter timer is MoP's own.
DELETE FROM `npc_text` WHERE `ID` = 15062;
INSERT INTO `npc_text` (`ID`,`Probability0`,`BroadcastTextID0`,`VerifiedBuild`) VALUES (15062,1,36729,0);
DELETE FROM `gossip_menu` WHERE `MenuID` = 10849;
INSERT INTO `gossip_menu` (`MenuID`,`TextID`) VALUES (10849,15062);
UPDATE `creature_template` SET `gossip_menu_id` = 10849, `npcflag` = `npcflag` | 1, `unit_flags` = `unit_flags` | 512, `AIName` = 'SmartAI' WHERE `entry` = 36902;
DELETE FROM `creature_text` WHERE `CreatureID` = 36902;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
(36902,0,0,'*Urp!*',12,0,100,0,0,0,36730,0,0,0,'Wind Rider Gorsch - sick chatter'),
(36902,0,1,'Shouldn''t have had ... the clams ...',12,0,100,0,0,0,36731,0,0,0,'Wind Rider Gorsch - sick chatter'),
(36902,0,2,'It was ... the chowder.',12,0,100,0,0,0,36732,0,0,0,'Wind Rider Gorsch - sick chatter'),
(36902,0,3,'"All you can eat" he says. *Gulp*',12,0,100,0,0,0,36733,0,0,0,'Wind Rider Gorsch - sick chatter'),
(36902,0,4,'The ... clam strips ...',12,0,100,0,0,0,36734,0,0,0,'Wind Rider Gorsch - sick chatter'),
(36902,0,5,'What was in that "bisque?"',12,0,100,0,0,0,36735,0,0,0,'Wind Rider Gorsch - sick chatter');
DELETE FROM `smart_scripts` WHERE `entryorguid` = 36902 AND `source_type` = 0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(36902,0,0,0,1,0,100,0,10000,30000,45000,90000,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Wind Rider Gorsch - Out of Combat - Say Line 0 (random sick line)');
