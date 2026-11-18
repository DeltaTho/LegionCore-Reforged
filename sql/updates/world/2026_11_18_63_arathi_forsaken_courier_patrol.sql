-- Arathi Highlands: the Forsaken Courier (Just Like Old Times) patrols the trail south of Go'Shek Farm instead of standing on it.
-- Legion: one Forsaken Courier 2714 (guid 97320) stands at -1640.5 -2919.5 (MovementType 0, no path), a spot on the sniffed patrol;
-- no Forsaken Bodyguards (as the sources). TDB 4.4.2 and 12.1.0 have the one courier (their 285848) walking a 10-node path (22867840)
-- from -1644.77 -2970.93, respawn 120 s; Wowhead comments on 26110: "Pats back and forth on the trail south of the farm".
-- Sourced: the TDB path nodes (as MoP's 4c842587 took them). Ours: path id 973200 (guid * 10).
-- Overwrites Legion rows: creature 97320 position/MovementType (was standing at node 5's spot); no creature_addon existed.
DELETE FROM `waypoint_data` WHERE `id`=973200;
INSERT INTO `waypoint_data` (`id`,`point`,`position_x`,`position_y`,`position_z`,`orientation`,`delay`,`move_type`,`action`,`action_chance`,`wpguid`) VALUES
(973200,1,-1644.77,-2970.93,26.889,0,0,0,0,100,0),
(973200,2,-1643.69,-2961.7,27.8141,0,0,0,0,100,0),
(973200,3,-1640.91,-2951.57,28.433,0,0,0,0,100,0),
(973200,4,-1639.89,-2948.18,28.7621,0,0,0,0,100,0),
(973200,5,-1640.86,-2917.59,27.2608,0,0,0,0,100,0),
(973200,6,-1641.81,-2914.43,26.8585,0,0,0,0,100,0),
(973200,7,-1641.82,-2914.76,26.7874,0,0,0,0,100,0),
(973200,8,-1639.27,-2923.27,27.669,0,0,0,0,100,0),
(973200,9,-1637.15,-2931.19,28.2743,0,0,0,0,100,0),
(973200,10,-1642.04,-2956,28.0418,0,0,0,0,100,0);
DELETE FROM `creature_addon` WHERE `guid`=97320;
INSERT INTO `creature_addon` (`guid`,`path_id`,`mount`,`bytes1`,`bytes2`,`emote`,`auras`) VALUES (97320,973200,0,0,1,0,'');
UPDATE `creature` SET `position_x`=-1644.77,`position_y`=-2970.93,`position_z`=26.889,`orientation`=4.98914,`MovementType`=2,`spawndist`=0,`currentwaypoint`=0 WHERE `guid`=97320 AND `id`=2714;
