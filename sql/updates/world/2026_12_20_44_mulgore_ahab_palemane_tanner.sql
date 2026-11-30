-- Mulgore: Ahab Wheathoof (23618, Kyle's Gone Missing! 11129) hammers a lost-dog flier into the pole and asks passers-by for
-- help; Palemane Tanners (2949) flee for help when low.
-- Sourced: smart_scripts 23618 / 2361800 / 2949 of TDB 12.1.0 (= 4.4.2): Ahab's phase / OOC-LOS / timed list (every 60-90 s
-- face the pole (o 0.977384), hammer 2028 in hand, emote state 234 for 10 s) and "Will you help me find my dog?" within 10 yd
-- (30 s cooldown); Wowhead 2013-03-05 [+7] "he's hammering a lost dog flier into the pole". 2949: say on aggro + flee for
-- assist at 15 %. (The doubled tanner 169871 goes in 2026_12_20_70, which owns Legion's doubled wildlife.)
-- Removes Legion: smart_scripts 23618/0 id 0 (OOC-LOS say every 120 s; replaced by the TDB chain, which says the same group
-- 0 lines); smart_scripts 2949/0 id 2 (15 % "Say Text" of group 1, which 2949 does not have: it said nothing); Legion's 2949 id 0 (say on aggro, 20 %) stays.
-- Legion note: SMART_EVENT_OOC_LOS has no player-only parameter (SmartScript.cpp ~3603-3621): Ahab also greets friendly
-- NPCs that move within 10 yd; none spawn there (Elder Bloodhoof 15575, seasonal, stands 10.1 yd away).
DELETE FROM `smart_scripts` WHERE (`entryorguid`=23618 AND `source_type`=0) OR (`entryorguid`=2361800 AND `source_type`=9);
DELETE FROM `smart_scripts` WHERE `entryorguid`=2949 AND `source_type`=0 AND `id` IN (1,2);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(2949,0,1,0,'',2,0,100,1,0,15,0,0,0,25,1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,'Palemane Tanner - Between 0-15% Health - Flee For Assist (No Repeat)'),
(23618,0,0,0,'',25,0,100,0,0,0,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Ahab Wheathoof - On Reset - Set Phase 1'),
(23618,0,1,2,'',10,1,100,0,1,10,30000,30000,0,66,0,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Ahab Wheathoof - Within 1-10 Range Out of Combat LoS (Phase 1) - Face Invoker'),
(23618,0,2,3,'',61,0,100,0,0,0,0,0,0,22,2,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Ahab Wheathoof - Within 1-10 Range Out of Combat LoS - Set Phase 2'),
(23618,0,3,4,'',61,0,100,0,0,0,0,0,0,17,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Ahab Wheathoof - Within 1-10 Range Out of Combat LoS - Set Emote State 0'),
(23618,0,4,5,'',61,0,100,0,0,0,0,0,0,71,0,0,3367,0,0,0,1,0,0,0,0,0,0,0,0,'Ahab Wheathoof - Within 1-10 Range Out of Combat LoS - Equip 3367'),
(23618,0,5,0,'',61,0,100,0,0,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Ahab Wheathoof - Within 1-10 Range Out of Combat LoS - Say Line 0'),
(23618,0,6,7,'',1,2,100,0,10000,10000,10000,10000,0,66,0,0,0,0,0,0,8,0,0,0,0,0,0,0,0.977384,'Ahab Wheathoof - OOC (Phase 2) - Face the pole'),
(23618,0,7,8,'',61,0,100,0,0,0,0,0,0,17,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Ahab Wheathoof - OOC (Phase 2) - Set Emote State 0'),
(23618,0,8,9,'',61,0,100,0,0,0,0,0,0,71,0,0,2028,0,0,0,1,0,0,0,0,0,0,0,0,'Ahab Wheathoof - OOC (Phase 2) - Equip 2028'),
(23618,0,9,0,'',61,0,100,0,0,0,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Ahab Wheathoof - OOC (Phase 2) - Set Phase 1'),
(23618,0,10,0,'',1,1,100,0,60000,90000,60000,90000,0,80,2361800,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'Ahab Wheathoof - OOC (Phase 1) - Run Script'),
(23618,0,11,12,'',11,0,100,0,0,0,0,0,0,48,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Ahab Wheathoof - On Spawn - Set Active'),
(23618,0,12,0,'',61,0,100,0,0,0,0,0,0,71,0,0,2028,0,0,0,1,0,0,0,0,0,0,0,0,'Ahab Wheathoof - On Spawn - Equip 2028'),
(2361800,9,0,0,'',0,0,100,0,0,0,0,0,0,66,0,0,0,0,0,0,8,0,0,0,0,0,0,0,0.977384,'Ahab Wheathoof - Script - Face the pole'),
(2361800,9,1,0,'',0,0,100,0,0,0,0,0,0,71,0,0,2028,0,0,0,1,0,0,0,0,0,0,0,0,'Ahab Wheathoof - Script - Equip 2028'),
(2361800,9,2,0,'',0,0,100,0,0,0,0,0,0,17,234,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Ahab Wheathoof - Script - Set Emote State 234'),
(2361800,9,3,0,'',0,0,100,0,10000,10000,0,0,0,17,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Ahab Wheathoof - Script - Set Emote State 0'),
(2361800,9,4,0,'',0,0,100,0,0,0,0,0,0,71,0,0,2028,0,0,0,1,0,0,0,0,0,0,0,0,'Ahab Wheathoof - Script - Equip 2028');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (2949,23618);
