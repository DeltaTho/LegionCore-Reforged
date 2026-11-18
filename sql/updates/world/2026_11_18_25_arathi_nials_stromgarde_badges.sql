-- Arathi Highlands: when Stromgarde Badges (26095) is handed in, Captain Nials at Refuge Pointe steps aside, goes through the
-- badges reading out the names of the fallen ("Privates Marcus, Tremane, Osgood, Lampret..."), sighs, says "So many lost...",
-- thanks the player by name and returns to his spot, about 20 s in all; he offers no quests while he does it. Legion-only.
-- Legion: Nials 2700 has no AI and no creature_text; the turn-in was silent.
-- Sourced: TDB 4.4.2 = 12.1.0 SmartAI 2700 ids 0-4, action list 270000, path 21601 (4 nodes) and creature_text 2700 groups 0-5
-- (BroadcastTextIDs 873-884, which carry the frFR text). Translated by name (enum_map.py, SmartScript.cpp): events 20
-- REWARD_QUEST {quest}, 40 WAYPOINT_REACHED {pointId, pathId}; actions 83 REMOVE_NPC_FLAG, 53 WP_START {run, path, repeat, quest,
-- despawn, reactState}, 80 CALL_TIMED_ACTIONLIST {id, timerType 0 = out of combat}, 54 WP_PAUSE, 17 SET_EMOTE_STATE, 1 TALK,
-- 66 SET_ORIENTATION (target 8 POSITION uses target_o), 82 ADD_NPC_FLAG; targets 1 SELF, 8 POSITION: same numbers in Legion.
-- The path is stored as SmartAI waypoints entry 270000 (21601 is a TrinityCore path id); its last node is his spawn spot.
-- Ours: WP_START reactState 2 (aggressive, his default) instead of the TDB's 0, which in Legion as in TrinityCore would leave him
-- passive after the walk until he respawns. And so that every way the scene can end leaves him a quest giver at his spot:
-- - the quest-giver flag goes on WAYPOINT_START (event 39, params 0 = any point/path; SmartAI::StartPath fires it after the first
--   MovePoint) instead of on the reward: StartPath refuses to start in combat (SmartAI.cpp:151-155), and the TDB's reward-time
--   removal then left him flagless for good; a hand-in during a fight now simply has no scene;
-- - node 4 sets his home back to his spawn spot (the forced WP_PAUSE of the action list homes him at node 2, SmartAI.cpp:212-215);
-- - aggro and evade clear emote state 69 (an out-of-combat list row dropped in combat could leave him "using" for good);
-- - death replaces the reading list by 270001 (emote state 0 only), so no line or pause is left to play after the respawn
--   (OnReset does not clear a timed action list); the respawn itself restores npcflag 3 from the template.
-- Removes no Legion row: 2700 had no smart_scripts, creature_text or AIName; waypoints 270000 and action lists 270000/270001 are free.
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=2700 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE (`entryorguid`=2700 AND `source_type`=0) OR (`entryorguid` IN (270000,270001) AND `source_type`=9);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(2700,0,0,0,'',39,0,100,0,0,0,0,0,0,83,2,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Captain Nials - On Waypoint Path Started - Remove Npc Flag Questgiver'),
(2700,0,1,0,'',20,0,100,0,26095,0,0,0,0,53,0,270000,0,0,0,2,1,0,0,0,0,0,0,0,0,'Captain Nials - On Quest Stromgarde Badges Rewarded - Start Waypoint'),
(2700,0,2,0,'',40,0,100,0,2,270000,0,0,0,80,270000,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Captain Nials - On Waypoint 2 Reached - Run Script'),
(2700,0,3,0,'',40,0,100,0,4,270000,0,0,0,66,0,0,0,0,0,0,8,0,0,0,0,0,0,0,5.27122,'Captain Nials - On Waypoint 4 Reached - Set Orientation'),
(2700,0,4,0,'',40,0,100,0,4,270000,0,0,0,82,2,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Captain Nials - On Waypoint 4 Reached - Add Npc Flag Questgiver'),
(2700,0,5,0,'',40,0,100,0,4,270000,0,0,0,101,0,0,0,0,0,0,8,0,0,0,0,-1274.69,-2516.63,21.571,5.27091,'Captain Nials - On Waypoint 4 Reached - Set Home Position To Spawn Spot'),
(2700,0,6,0,'',4,0,100,0,0,0,0,0,0,17,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Captain Nials - On Aggro - Set Emote State 0'),
(2700,0,7,0,'',7,0,100,0,0,0,0,0,0,17,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Captain Nials - On Evade - Set Emote State 0'),
(2700,0,8,0,'',6,0,100,0,0,0,0,0,0,80,270001,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'Captain Nials - On Death - Replace Action List (ends the badge reading)'),
(270000,9,0,0,'',0,0,100,0,0,0,0,0,0,54,17000,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Captain Nials - On Script - Pause Waypoint'),
(270000,9,1,0,'',0,0,100,0,1000,1000,0,0,0,17,69,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Captain Nials - On Script - Set Emote State 69'),
(270000,9,2,0,'',0,0,100,0,0,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Captain Nials - On Script - Say Line 0'),
(270000,9,3,0,'',0,0,100,0,2000,2000,0,0,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Captain Nials - On Script - Say Line 1'),
(270000,9,4,0,'',0,0,100,0,4500,4500,0,0,0,1,2,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Captain Nials - On Script - Say Line 2'),
(270000,9,5,0,'',0,0,100,0,3000,3000,0,0,0,17,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Captain Nials - On Script - Set Emote State 0'),
(270000,9,6,0,'',0,0,100,0,0,0,0,0,0,1,3,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Captain Nials - On Script - Say Line 3'),
(270000,9,7,0,'',0,0,100,0,1500,1500,0,0,0,1,4,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Captain Nials - On Script - Say Line 4'),
(270000,9,8,0,'',0,0,100,0,5000,5000,0,0,0,1,5,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Captain Nials - On Script - Say Line 5'),
(270001,9,0,0,'',0,0,100,0,0,0,0,0,0,17,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Captain Nials - On Script - Set Emote State 0');

DELETE FROM `waypoints` WHERE `entry`=270000;
INSERT INTO `waypoints` (`entry`,`pointid`,`position_x`,`position_y`,`position_z`,`point_comment`) VALUES
(270000,1,-1276.56,-2514.61,21.4246,'Captain Nials - Stromgarde Badges'),
(270000,2,-1276.63,-2512.68,21.5479,'Captain Nials - Stromgarde Badges'),
(270000,3,-1275.98,-2515.15,21.4072,'Captain Nials - Stromgarde Badges'),
(270000,4,-1274.69,-2516.63,21.4792,'Captain Nials - Stromgarde Badges');

DELETE FROM `creature_text` WHERE `CreatureID`=2700 AND `GroupID` BETWEEN 0 AND 5;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
(2700,0,0,'%s begins to search through the badges of fallen Stromgarde defenders...',16,0,100,0,0,0,873,0,0,0,'Captain Nials - Stromgarde Badges'),
(2700,1,0,'Privates Marcus, Tremane, Osgood, Lampret...',12,7,100,0,0,0,874,0,0,0,'Captain Nials - Stromgarde Badges'),
(2700,1,1,'Privates Fontane, MacDugal, Wilcott...',12,7,100,0,0,0,875,0,0,0,'Captain Nials - Stromgarde Badges'),
(2700,1,2,'Privates Theoric, Kitrin, Blythe, Agmond...',12,7,100,0,0,0,876,0,0,0,'Captain Nials - Stromgarde Badges'),
(2700,1,3,'Privates Horus, Tilling, Rockwell...',12,7,100,0,0,0,877,0,0,0,'Captain Nials - Stromgarde Badges'),
(2700,2,0,'...Sampson, Yorick, Chamley...',12,7,100,0,0,0,878,0,0,0,'Captain Nials - Stromgarde Badges'),
(2700,2,1,'Clemens, Bartholemew, Enderman, Wyles...',12,7,100,0,0,0,879,0,0,0,'Captain Nials - Stromgarde Badges'),
(2700,2,2,'Tormil, Gamlor, Shefferd, Cowry...',12,7,100,0,0,0,880,0,0,0,'Captain Nials - Stromgarde Badges'),
(2700,2,3,'Martens, Reblock, Adinay, Nikeson...',12,7,100,0,0,0,881,0,0,0,'Captain Nials - Stromgarde Badges'),
(2700,3,0,'%s sighs...',16,0,100,0,0,0,882,0,0,0,'Captain Nials - Stromgarde Badges'),
(2700,4,0,'So many lost.  And so many more we must lose before this battle ends.',12,0,100,1,0,0,883,0,0,0,'Captain Nials - Stromgarde Badges'),
(2700,5,0,'Thank you for these badges, $n.  I will send news to the families of the deceased.',12,0,100,1,0,0,884,0,0,0,'Captain Nials - Stromgarde Badges');
