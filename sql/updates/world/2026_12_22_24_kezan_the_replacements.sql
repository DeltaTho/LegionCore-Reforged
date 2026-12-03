-- Kezan: The Replacements (24488) (triage KB1-D4).
-- 1. Coach Crosscheck's accept line (MoP npc_gw::OnQuestAccept Talk(0); wiki; TDB). Legion 37106 has rows for 24502/24503
--    only and no text with BT 49025. New text group 2 and row id 4.
DELETE FROM `creature_text` WHERE `CreatureID`=37106 AND `GroupID`=2;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
(37106,2,0,'You gotta hurry, kid. We gotta get you into the game. But first, we gotta get the parts for that shredder!',12,0,100,0,0,0,49025,0,0,0,'Coach Crosscheck - The Replacements accepted');
DELETE FROM `smart_scripts` WHERE `entryorguid`=37106 AND `source_type`=0 AND `id`=4;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(37106,0,4,0,'',19,0,100,0,24488,0,0,0,0,1,2,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Coach Crosscheck - On Quest 24488 Taken - Say Line 2');
-- 2. Replacement Parts boxes 201603: Legion's 21 spawns respawn in 300 s (TDB 12.1: 120 s, 58 spawns; MoP 60 s, 57).
UPDATE `gameobject` SET `spawntimesecs`=120 WHERE `id`=201603 AND `map`=648 AND `spawntimesecs`=300;
