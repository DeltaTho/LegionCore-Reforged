-- The Lost Isles, 14241 Get to the Gyrochoppa!: the Gyrochoppa Pilot shouts "Hey! Get away from my flying machine!" when attacked.
-- Sourced: wiki Get to the Gyrochoppa! notes (BroadcastText 36157). Ours: said on aggro. 36129 had no AI, no text and no
-- creature_template_spell (so SmartAI takes no casts away).
DELETE FROM `creature_text` WHERE `CreatureID` = 36129 AND `GroupID` = 0;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
(36129,0,0,'Hey! Get away from my flying machine!',12,0,100,0,0,0,36157,0,0,0,'Gyrochoppa Pilot - aggro');
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 36129 AND `ScriptName` = '';
DELETE FROM `smart_scripts` WHERE `entryorguid` = 36129 AND `source_type` = 0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(36129,0,0,0,'',4,0,100,0,0,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Gyrochoppa Pilot - On Aggro - Say Line 0');
