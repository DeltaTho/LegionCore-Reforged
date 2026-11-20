-- Searing Gorge, Rasha'krak (quest 28099): one Rasha'krak patrols between the lava pools south of Thorium Point and comes back
-- two minutes after a kill, instead of four standing copies on 300 s timers.
-- Legion: four spawns of 47553 wander 7 yd around (-6695.9,-1230.2) 178791, (-6716.5,-1181.2) 178901, (-6666.4,-1269.1) 178998 and
-- (-6729.4,-1151.7) 179121, respawn 300 s; up to four can be fought at once for a one-kill quest.
-- Sourced: TDB 4.4.2 = 12.1.0 spawn 359795 on 178901's spot with path 28783600 (20 nodes out and back between (-6654,-1275)
-- and (-6748,-1011)) and respawn 120 s; quest and npc comments (47553 2011-04-01 "he cycles the way between the pools"; 28099
-- 2014-03-18 "his patrol brought him near me five times", MR evidence). MoP 38868577 did the same. Ours: the path id (guid*10).
-- Legion rows removed: creature 178791, 178998, 179121 (copies; no addon, pool, event, formation, linked respawn, guid SmartAI
-- or condition). Overwritten: creature 178901 spawntimesecs 300 -> 120, MovementType 1 -> 2, spawndist 7 -> 0.
-- New: creature_addon 178901 (path 1789010; bytes2 1 as the template addon, which a guid addon replaces), waypoint_data 1789010.
DELETE FROM `creature` WHERE (`guid`,`id`) IN ((178791,47553),(178998,47553),(179121,47553));
UPDATE `creature` SET `position_x`=-6716.52, `position_y`=-1181.18, `position_z`=241.089, `orientation`=5.35671, `spawntimesecs`=120, `spawndist`=0, `MovementType`=2, `currentwaypoint`=0 WHERE `guid`=178901 AND `id`=47553;
DELETE FROM `creature_addon` WHERE `guid`=178901;
INSERT INTO `creature_addon` (`guid`,`path_id`,`mount`,`bytes1`,`bytes2`,`emote`,`auras`) VALUES (178901,1789010,0,0,1,0,'');
DELETE FROM `waypoint_data` WHERE `id`=1789010;
INSERT INTO `waypoint_data` (`id`,`point`,`position_x`,`position_y`,`position_z`,`orientation`,`delay`,`move_type`,`action`,`action_chance`,`wpguid`) VALUES
(1789010,1,-6716.52,-1181.18,241.089,0,0,0,0,100,0),(1789010,2,-6708.34,-1203.88,241.384,0,0,0,0,100,0),
(1789010,3,-6683.96,-1240.97,243.005,0,0,0,0,100,0),(1789010,4,-6666.49,-1268.94,244.606,0,0,0,0,100,0),
(1789010,5,-6654.02,-1275.29,249.731,0,0,0,0,100,0),(1789010,6,-6666.38,-1269.14,243.949,0,0,0,0,100,0),
(1789010,7,-6683.96,-1240.97,243.005,0,0,0,0,100,0),(1789010,8,-6708.34,-1203.88,241.384,0,0,0,0,100,0),
(1789010,9,-6716.52,-1181.18,241.089,0,0,0,0,100,0),(1789010,10,-6733.22,-1137.64,249.745,0,0,0,0,100,0),
(1789010,11,-6745.31,-1119.27,245.825,0,0,0,0,100,0),(1789010,12,-6752.15,-1089.18,244.589,0,0,0,0,100,0),
(1789010,13,-6755.38,-1055.65,240.103,0,0,0,0,100,0),(1789010,14,-6755.26,-1024.71,237.896,0,0,0,0,100,0),
(1789010,15,-6747.73,-1010.96,237.8,0,0,0,0,100,0),(1789010,16,-6755.26,-1024.71,237.896,0,0,0,0,100,0),
(1789010,17,-6755.38,-1055.65,240.103,0,0,0,0,100,0),(1789010,18,-6752.14,-1089.16,244.724,0,0,0,0,100,0),
(1789010,19,-6745.31,-1118.75,245.825,0,0,0,0,100,0),(1789010,20,-6733.22,-1137.64,249.745,0,0,0,0,100,0);
