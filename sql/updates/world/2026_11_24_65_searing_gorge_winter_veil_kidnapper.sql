-- Searing Gorge: the Dark Iron Kidnapper of Winter Veil (the reindeer kidnappers of Metzen the Reindeer) appears only during the
-- Feast of Winter Veil, and shouts one of its lines when it is attacked.
-- Legion: its one spawn 179225 (-6599.6,-1847.6) belongs to no game event, so a hostile level-45 Kidnapper stands in the
-- south-east of the zone all year; its template has AIName SmartAI with no smart_scripts row and no creature_text, so it says
-- nothing (and casts nothing: its list is empty).
-- The spawn's event is LoA data, not a sniff (no TDB spawns 15692): mop_world 52634 on the same spot is in game event 2, and its eight lines (below)
-- are about Winter Veil, Metzen and the reindeer (quest 8762 Metzen the Reindeer). The aggro line: TDB 4.4.2 = 12.1.0 smart_scripts
-- 15692 id 0 (aggro, 15 % chance, say group 0) and creature_text 15692 group 0 ids 0-7 with BroadcastText 11397-11404 (in
-- hotfixes_legion.broadcast_text, enUS + frFR; creature_text sends the broadcast text, so no creature_text_locale row is needed).
-- MoP 65a32493 used 100 %; the TDB's 15 % is kept here.
-- Legion rows overwritten: none (no smart_scripts, creature_text or game_event_creature row existed for 15692 / 179225).
DELETE FROM `game_event_creature` WHERE `guid`=179225;
INSERT INTO `game_event_creature` (`eventEntry`,`guid`) VALUES (2,179225);
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=15692 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=15692 AND `source_type`=0 AND `id`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(15692,0,0,0,'',4,0,15,0,0,0,0,0,0,1,0,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Dark Iron Kidnapper - On Aggro - Say Line 0 (15 %)');
DELETE FROM `creature_text` WHERE `CreatureID`=15692 AND `GroupID`=0 AND `ID` BETWEEN 0 AND 7;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
(15692,0,0,'Ye''ll be feasting on me blade this Winter Veil!  Yeargh!',12,0,100,0,0,0,11397,0,0,0,'Dark Iron Kidnapper - aggro'),
(15692,0,1,'No scallywag $c is taking our Winter Veil plunder!  Get ''em!',12,0,100,0,0,0,11398,0,0,0,'Dark Iron Kidnapper - aggro'),
(15692,0,2,'These land lubbers are here for the reindeer!  Give ''em the shank!',12,0,100,0,0,0,11399,0,0,0,'Dark Iron Kidnapper - aggro'),
(15692,0,3,'It''s a rescue attempt!  Let no one escape!',12,0,100,0,0,0,11400,0,0,0,'Dark Iron Kidnapper - aggro'),
(15692,0,4,'Let me give you my regards for Greatfather Winter, scum...',12,0,100,0,0,0,11401,0,0,0,'Dark Iron Kidnapper - aggro'),
(15692,0,5,'Humbug!  Die!',12,0,100,0,0,0,11402,0,0,0,'Dark Iron Kidnapper - aggro'),
(15692,0,6,'It''s a rescue attempt!  Slay them all!',12,0,100,0,0,0,11403,0,0,0,'Dark Iron Kidnapper - aggro'),
(15692,0,7,'The only thing Metzen is going to be doing this Winter Veil is roasting on a spit!',12,0,100,0,0,0,11404,0,0,0,'Dark Iron Kidnapper - aggro');
