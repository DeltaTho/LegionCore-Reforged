-- Northern Barrens, Raging River Ride (26769): Horton Hornblower's riverboat up the Southfury River from the dock east of
-- Ratchet to the pier on the west bank below Nozzlepot's Outpost.
-- Legion's own ride stays: the parked boat 44057 (spellclick 82457 summons the moving boat 44055 and seats the clicker, its
-- SmartAI row 0 gives the board credit 44054), Horton's copy as 44055's accessory in seat 1, and 44055's 17 waypoints
-- (every leg over water on the river maps) with their start on spawn (row 0).
-- What changes:
-- * Horton's five ride lines are said where the boat is on the river (boat rows 2-6 at waypoints 7, 9, 11, 14 and 16): the
--   "tight squeeze" after the narrows, the stop line before the pier. Before, his copy said the "tight squeeze" line as the
--   boat left the dock and the rest every 30 s, and the dock Horton said "We're pulling up near your stop" to nobody 213 s
--   after every spawn (Legion's 44058 rows 0-4 and their condition, replaced).
-- * The dock Horton (guid 81304) greets a player on the quest who comes near and motions to the boat (BT 44368, 45711).
-- * The texts carry their broadcast texts (client-localised, the apostrophes Legion had as backticks).
-- * The parked boat can be clicked again while the quest is complete but not handed in (the click itself completes it), so
--   a ride that ended early can be taken again.
-- * The stop (zone_northern_barrens_s10.cpp, npc_nb_riverboat on 44055, still running these SmartAI rows): at the last
--   waypoint the player is set down on the pier's deck, and the boat sails off downriver with Horton and is gone. Before,
--   row 1 made the boat invisible 3 s after arriving with the player still seated, and dropped him 5 s later at the boat's
--   spot, in the pier's planks at water level (Legion's 44055 row 1, replaced).
-- Sourced: BroadcastText 44368 / 45711 / 44386-44390 (hotfixes_legion, 7.3.5) and the line order of the wiki and comments
-- 2010-11-24 [+17] and 2011-02-23 [+14] ("tight squeeze" after the narrows, the stop line near the end); video DQKchWmk8v4
-- (5.4.8): put off on a wooden pier on the west bank, the boat sails off. Ours: the waypoints each line is said at, the
-- greeting's trigger (15 yd, 30 s, a player on the quest who is not aboard), the re-click while complete.

-- Parked boat: the click while Raging River Ride is in the log, incomplete (Legion's row) or complete (new)
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=18 AND `SourceGroup`=44057 AND `SourceEntry`=82457 AND `ElseGroup`=1;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(18,44057,82457,0,1,28,0,26769,0,0,0,0,'','Riverboat - click also with Raging River Ride complete, not handed in');

-- Moving boat: C++ stop on top of its SmartAI; Horton's lines at the waypoints
UPDATE `creature_template` SET `AIName`='SmartAI', `ScriptName`='npc_nb_riverboat' WHERE `entry`=44055;
DELETE FROM `smart_scripts` WHERE `entryorguid`=44055 AND `source_type`=0 AND `id` BETWEEN 1 AND 6;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(44055,0,2,0,'',40,0,100,0,7,44055,0,0,0,1,0,0,0,0,0,0,19,44058,10,0,0,0,0,0,0,'Riverboat - Waypoint 7 (past the narrows) - Horton says the tight squeeze line'),
(44055,0,3,0,'',40,0,100,0,9,44055,0,0,0,1,1,0,0,0,0,0,19,44058,10,0,0,0,0,0,0,'Riverboat - Waypoint 9 - Horton says the smell of Durotar line'),
(44055,0,4,0,'',40,0,100,0,11,44055,0,0,0,1,2,0,0,0,0,0,19,44058,10,0,0,0,0,0,0,'Riverboat - Waypoint 11 - Horton says the something wrong line'),
(44055,0,5,0,'',40,0,100,0,14,44055,0,0,0,1,3,0,0,0,0,0,19,44058,10,0,0,0,0,0,0,'Riverboat - Waypoint 14 - Horton says the why a boat line'),
(44055,0,6,0,'',40,0,100,0,16,44055,0,0,0,1,4,0,0,0,0,0,19,44058,10,0,0,0,0,0,0,'Riverboat - Waypoint 16 (before the pier) - Horton says the stop line');

-- Horton: his copies on the boats speak from the boat's rows; the dock spawn greets
DELETE FROM `smart_scripts` WHERE `entryorguid`=44058 AND `source_type`=0 AND `id` BETWEEN 0 AND 4;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=1 AND `SourceEntry`=44058 AND `SourceId`=0;
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=44058;
DELETE FROM `smart_scripts` WHERE `entryorguid`=-81304 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(-81304,0,0,1,'',10,0,100,0,1,15,30000,30000,0,1,5,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Horton Hornblower (dock) - OOC LoS player on Raging River Ride within 15 yd - Say greeting'),
(-81304,0,1,0,'',61,0,100,0,0,0,0,0,0,1,6,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Horton Hornblower (dock) - Linked - Emote: motions to the riverboat');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=1 AND `SourceEntry`=-81304 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,1,-81304,0,0,9,0,26769,0,0,0,0,'','Horton Hornblower (dock) - greet only a player with Raging River Ride in progress'),
(22,1,-81304,0,0,56,0,0,0,0,1,0,'','Horton Hornblower (dock) - and not already aboard a boat');

DELETE FROM `creature_text` WHERE `CreatureID`=44058 AND `GroupID` BETWEEN 0 AND 6;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
(44058,0,0,'Whew, that was a bit of a tight squeeze, but the rest of the trip should be a breeze.',12,0,100,0,0,0,44386,0,0,0,'Horton Hornblower - ride line 1 (past the narrows)'),
(44058,1,0,'There''s nothing quite like the smell of Durotar on a warm, comfortable boat ride.',12,0,100,0,0,0,44387,0,0,0,'Horton Hornblower - ride line 2'),
(44058,2,0,'This is where you''d expect something to go wrong on a beautiful trip like this.',12,0,100,0,0,0,44388,0,0,0,'Horton Hornblower - ride line 3'),
(44058,3,0,'Everyone always says, "Horton, why do you drive a boat up and down the river?" I ask them, "Why don''t you?"  ... that''s usually where I run out of witty retorts.',12,0,100,0,0,0,44389,0,0,0,'Horton Hornblower - ride line 4'),
(44058,4,0,'We''re pulling up near your stop. Head due west along the road to reach Nozzlepot''s Outpost.',12,0,100,0,0,0,44390,0,0,0,'Horton Hornblower - ride line 5 (before the pier)'),
(44058,5,0,'You''re $n, right? Gazlowe told me to take ya up the river! Hop in when you''re ready to go.',12,0,100,0,0,0,44368,0,0,0,'Horton Hornblower - greeting at the dock'),
(44058,6,0,'Horton motions to the rickety riverboat nearby.',16,0,100,0,0,0,45711,0,0,0,'Horton Hornblower - emote at the dock');
