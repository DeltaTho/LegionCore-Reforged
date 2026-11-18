-- The Hinterlands, Revantusk Village: Smith Slagtree works: in a 164 s round he walks to his workplace 12 yd from the anvil,
-- calls out his trade and works there about two minutes, kneels, walks back to the anvil and hammers there for half a minute.
-- Legion: 14737 has no AI (AIName '') and no emote, so he stands at the anvil (2026_11_19_04) without working.
-- Sourced: TDB 4.4.2 and 12.1.0 smart_scripts 14737 id 0 (OOC every 164 s, action list 1473700) and 1473700 ids 0-13 (emote state
-- 69 USESTANDING, walk to -595.75 -4559.67, face, say line 0, face back, kneel 3 s, walk back, Spirit Hammer 23488, emote state 233
-- WORK_MINING for 24 s), creature_text 14737 group 0 (BroadcastText 9959, frFR in hotfixes_legion). Legion numbers (enum_map,
-- SmartScript.cpp): event 1 UPDATE_OOC; action 80 CALL_TIMED_ACTIONLIST (id, stop after combat, timer type 0 OOC), 17 SET_EMOTE_STATE,
-- 59 SET_RUN, 69 MOVE_TO_POS (target 8 POSITION xyz), 66 SET_ORIENTATION (target 8 uses target_o), 1 TALK, 90/91
-- SET/REMOVE_UNIT_FIELD_BYTES_1 (bytes 8 = kneel, byte index 0), 11 CAST. Spirit Hammer (a dummy visual) and both emotes exist in 7.3.5.
-- Overwrites Legion rows: creature_template 14737 AIName ('' -> SmartAI; no creature_template_spell rows, gossip menu 6085 kept).
-- Adds smart_scripts 14737 id 0, 1473700 ids 0-13 and creature_text 14737 group 0.
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=14737;
DELETE FROM `smart_scripts` WHERE `entryorguid`=14737 AND `source_type`=0 AND `id`=0;
DELETE FROM `smart_scripts` WHERE `entryorguid`=1473700 AND `source_type`=9 AND `id` BETWEEN 0 AND 13;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(14737,0,0,0,'',1,0,100,0,1000,1000,164000,164000,0,80,1473700,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Smith Slagtree - OOC - Run Script'),
(1473700,9,0,0,'',0,0,100,0,0,0,0,0,0,17,69,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Smith Slagtree - Script - Set Emote State 69'),
(1473700,9,1,0,'',0,0,100,0,0,0,0,0,0,59,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Smith Slagtree - Script - Set Run Off'),
(1473700,9,2,0,'',0,0,100,0,2000,2000,0,0,0,69,0,0,0,0,0,0,8,0,0,0,0,-595.75,-4559.67,9.16149,0,'Smith Slagtree - Script - Move To Pos'),
(1473700,9,3,0,'',0,0,100,0,6000,6000,0,0,0,66,0,0,0,0,0,0,8,0,0,0,0,0,0,0,5.96903,'Smith Slagtree - Script - Set Orientation'),
(1473700,9,4,0,'',0,0,100,0,1000,1000,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Smith Slagtree - Script - Say Line 0'),
(1473700,9,5,0,'',0,0,100,0,3000,3000,0,0,0,66,0,0,0,0,0,0,8,0,0,0,0,0,0,0,3.22886,'Smith Slagtree - Script - Set Orientation'),
(1473700,9,6,0,'',0,0,100,0,115000,115000,0,0,0,17,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Smith Slagtree - Script - Set Emote State 0'),
(1473700,9,7,0,'',0,0,100,0,0,0,0,0,0,90,8,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Smith Slagtree - Script - Set Bytes1 Kneel'),
(1473700,9,8,0,'',0,0,100,0,3000,3000,0,0,0,91,8,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Smith Slagtree - Script - Remove Bytes1 Kneel'),
(1473700,9,9,0,'',0,0,100,0,0,0,0,0,0,69,0,0,0,0,0,0,8,0,0,0,0,-589.954,-4548.46,9.16149,0,'Smith Slagtree - Script - Move To Pos'),
(1473700,9,10,0,'',0,0,100,0,6000,6000,0,0,0,66,0,0,0,0,0,0,8,0,0,0,0,0,0,0,0.610865,'Smith Slagtree - Script - Set Orientation'),
(1473700,9,11,0,'',0,0,100,0,2000,2000,0,0,0,11,23488,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Smith Slagtree - Script - Cast Spirit Hammer'),
(1473700,9,12,0,'',0,0,100,0,2000,2000,0,0,0,17,233,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Smith Slagtree - Script - Set Emote State 233'),
(1473700,9,13,0,'',0,0,100,0,24000,24000,0,0,0,17,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Smith Slagtree - Script - Set Emote State 0');
DELETE FROM `creature_text` WHERE `CreatureID`=14737 AND `GroupID`=0;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
(14737,0,0,'Don''t fight in broken weapons and armor! Expert armor and weapon repairing done here - while you wait!',12,0,100,1,0,0,9959,0,0,0,'Smith Slagtree');
