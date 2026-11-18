-- The Hinterlands: Gammerita (Gammerita, Mon! 26210) patrols the beach east of Revantusk Village and fights back.
-- Legion: her one spawn (guid 104146) stands still at -191.98 -4551.39, a spot on the sniffed beach route (nodes 20/30), with AIName
-- SmartAI and no smart_scripts rows, so she neither walks nor casts (her creature_template_spell list, Crushing Bite 80604 and Shell
-- Shield 83488, is ignored by SmartAI). No creature_addon row, no path.
-- Sourced: TDB 4.4.2 and 12.1.0 path 22266160 (48 nodes, out along the beach and back) with spawn 278327 on node 1 (same orientation
-- as Legion's 4.46174), as MoP 73cf1860; TDB 4.4.2 and 12.1.0 smart_scripts 7977 ids 0-1 (Crushing Bite on the victim after
-- 3.5-4.5 s, every 14.5-16.5 s; Shell Shield below 40 % health, every 18-21 s; the same rows as MoP 6d8f6c15). Both spells are
-- unchanged in 7.3.5 (spell_diff). Ours: the path id 1041460 (guid * 10, free).
-- Overwrites Legion rows: creature 104146 position and MovementType (0 -> 2). Adds creature_addon 104146 (bytes2 1 as her template
-- addon, which a spawn addon replaces) and smart_scripts 7977 ids 0-1 (none existed).
DELETE FROM `waypoint_data` WHERE `id`=1041460;
INSERT INTO `waypoint_data` (`id`,`point`,`position_x`,`position_y`,`position_z`,`orientation`,`delay`,`move_type`,`action`,`action_chance`,`wpguid`) VALUES
(1041460,1,-463.816,-4545.51,8.88044,0,0,0,0,100,0),
(1041460,2,-475.361,-4525.61,13.195,0,0,0,0,100,0),
(1041460,3,-458.021,-4518.71,10.4174,0,0,0,0,100,0),
(1041460,4,-444.339,-4521.28,9.71792,0,0,0,0,100,0),
(1041460,5,-432.587,-4521.14,9.45734,0,0,0,0,100,0),
(1041460,6,-406.361,-4518.18,8.63922,0,0,0,0,100,0),
(1041460,7,-395.474,-4516.98,7.59934,0,0,0,0,100,0),
(1041460,8,-379.344,-4514.67,7.70725,0,0,0,0,100,0),
(1041460,9,-363.026,-4516.37,8.69364,0,0,0,0,100,0),
(1041460,10,-348.41,-4529.74,9.5994,0,0,0,0,100,0),
(1041460,11,-353.306,-4560.21,8.47627,0,0,0,0,100,0),
(1041460,12,-360.155,-4586.94,5.41019,0,0,0,0,100,0),
(1041460,13,-359.984,-4616.25,6.88803,0,0,0,0,100,0),
(1041460,14,-340.438,-4646.48,8.03659,0,0,0,0,100,0),
(1041460,15,-308.995,-4626.66,9.0562,0,0,0,0,100,0),
(1041460,16,-285.033,-4582.7,11.2121,0,0,0,0,100,0),
(1041460,17,-246.266,-4582.21,10.0842,0,0,0,0,100,0),
(1041460,18,-214.531,-4586.79,9.04836,0,0,0,0,100,0),
(1041460,19,-196.627,-4569.62,11.2599,0,0,0,0,100,0),
(1041460,20,-190.497,-4545.6,12.5962,0,0,0,0,100,0),
(1041460,21,-210.408,-4529.25,11.4781,0,0,0,0,100,0),
(1041460,22,-229.693,-4514.13,11.2281,0,0,0,0,100,0),
(1041460,23,-219.354,-4488.84,11.5137,0,0,0,0,100,0),
(1041460,24,-201.812,-4484.83,12.3006,0,0,0,0,100,0),
(1041460,25,-178.946,-4499.56,12.418,0,0,0,0,100,0),
(1041460,26,-201.812,-4484.83,12.3006,0,0,0,0,100,0),
(1041460,27,-219.354,-4488.84,11.5137,0,0,0,0,100,0),
(1041460,28,-229.693,-4514.13,11.2281,0,0,0,0,100,0),
(1041460,29,-210.408,-4529.25,11.4781,0,0,0,0,100,0),
(1041460,30,-190.497,-4545.6,12.5962,0,0,0,0,100,0),
(1041460,31,-196.627,-4569.62,11.2599,0,0,0,0,100,0),
(1041460,32,-214.531,-4586.79,9.04836,0,0,0,0,100,0),
(1041460,33,-246.266,-4582.21,10.0842,0,0,0,0,100,0),
(1041460,34,-285.033,-4582.7,11.2121,0,0,0,0,100,0),
(1041460,35,-308.959,-4626.65,9.05131,0,0,0,0,100,0),
(1041460,36,-340.306,-4646.71,7.92648,0,0,0,0,100,0),
(1041460,37,-359.852,-4616.48,6.89707,0,0,0,0,100,0),
(1041460,38,-360.155,-4586.94,5.41019,0,0,0,0,100,0),
(1041460,39,-353.306,-4560.21,8.47627,0,0,0,0,100,0),
(1041460,40,-348.41,-4529.74,9.5994,0,0,0,0,100,0),
(1041460,41,-363.026,-4516.37,8.69364,0,0,0,0,100,0),
(1041460,42,-379.344,-4514.67,7.70725,0,0,0,0,100,0),
(1041460,43,-395.474,-4516.98,7.59934,0,0,0,0,100,0),
(1041460,44,-406.361,-4518.18,8.63922,0,0,0,0,100,0),
(1041460,45,-432.587,-4521.14,9.45734,0,0,0,0,100,0),
(1041460,46,-444.339,-4521.28,9.71792,0,0,0,0,100,0),
(1041460,47,-458.021,-4518.71,10.4174,0,0,0,0,100,0),
(1041460,48,-475.361,-4525.61,13.1649,0,0,0,0,100,0);
DELETE FROM `creature_addon` WHERE `guid`=104146;
INSERT INTO `creature_addon` (`guid`,`path_id`,`mount`,`bytes1`,`bytes2`,`emote`,`auras`) VALUES (104146,1041460,0,0,1,0,'');
UPDATE `creature` SET `position_x`=-463.816,`position_y`=-4545.51,`position_z`=8.88044,`orientation`=4.46174,`MovementType`=2,`spawndist`=0,`currentwaypoint`=0 WHERE `guid`=104146 AND `id`=7977;
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=7977;
DELETE FROM `smart_scripts` WHERE `entryorguid`=7977 AND `source_type`=0 AND `id` IN (0,1);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(7977,0,0,0,'',0,0,100,0,3500,4500,14500,16500,0,11,80604,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Gammerita - In Combat - Cast Crushing Bite'),
(7977,0,1,0,'',2,0,100,0,0,40,18000,21000,0,11,83488,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Gammerita - Between 0-40% Health - Cast Shell Shield');
