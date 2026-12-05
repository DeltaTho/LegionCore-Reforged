-- Northern Barrens: Dorak 34284, the giver of Through Fire and Flames (13878) at the burning stables, paces and roars.
-- Legion before: Dorak (spawn 85448) wandered at random within 7 yd of his spot (MovementType 1) and had no script.
-- Now (sourced: TDB 4.4.2's Dorak, path 274273 and its SmartAI rows 34284 0-3, sniff-derived; MR evidence for 13878, Wowhead
-- comments 2011-01-31 and 2011-08-17, describe him running back and forth and roaring; MoP has the roar row 34284/0): he runs
-- a four-point loop between the stable doors 37 yd apart (Legion's spawn spot is TDB's, 69.17 -3618.47), waits 4 s at the
-- south end (point 2), and at the north end by his spot (point 4) roars (emote 15) and waits 4 s, again and again; after a
-- fight or a respawn he starts the loop over (On Reset).
-- The points are TDB's sniffed positions, unchanged; the waypoints table is keyed by creature entry here (Legion's
-- convention, e.g. 36834, 39239), entry 34284 has no rows in world_legion; no new spawn or guid is needed.
-- Ours: reactState 2 on WP_START (Legion's SetReactState takes the parameter as is; TDB's 0 would make him passive, he keeps
-- his default aggressive state).
-- Overwrites Legion's creature 85448 spawndist 7 -> 0 and MovementType 1 -> 0 (the random wander would fight the path) and
-- creature_template 34284 AIName '' -> SmartAI (34284 had no smart_scripts rows, so nothing dormant wakes up). Adds waypoints
-- 34284 points 1-4 and smart_scripts 34284 ids 0-3. His gossip, quests and spawn stay as they are.
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=34284;
UPDATE `creature` SET `spawndist`=0, `MovementType`=0 WHERE `guid`=85448 AND `id`=34284;

DELETE FROM `waypoints` WHERE `entry`=34284;
INSERT INTO `waypoints` (`entry`,`pointid`,`position_x`,`position_y`,`position_z`,`point_comment`) VALUES
(34284,1,68.3908,-3655.05,27.2275,'Dorak - pacing at the burning stables (TDB 4.4.2 path 274273)'),
(34284,2,65.6666,-3654.42,27.2899,'Dorak - pacing at the burning stables (TDB 4.4.2 path 274273), south end: wait'),
(34284,3,70.9096,-3618.55,28.506,'Dorak - pacing at the burning stables (TDB 4.4.2 path 274273)'),
(34284,4,68.826,-3618.87,28.6913,'Dorak - pacing at the burning stables (TDB 4.4.2 path 274273), north end: roar and wait');

DELETE FROM `smart_scripts` WHERE `entryorguid`=34284 AND `source_type`=0 AND `id` IN (0,1,2,3);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(34284,0,0,0,'',25,0,100,0,0,0,0,0,0,53,1,34284,1,0,0,2,1,0,0,0,0,0,0,0,0,'Dorak - On reset - Start pacing path 34284 (run, repeat, stays aggressive)'),
(34284,0,1,0,'',40,0,100,0,2,34284,0,0,0,54,4000,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Dorak - On waypoint 2 - Pause 4 s'),
(34284,0,2,3,'',40,0,100,0,4,34284,0,0,0,5,15,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Dorak - On waypoint 4 - Roar'),
(34284,0,3,0,'',61,0,100,0,0,0,0,0,0,54,4000,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Dorak - Linked - Pause 4 s');
