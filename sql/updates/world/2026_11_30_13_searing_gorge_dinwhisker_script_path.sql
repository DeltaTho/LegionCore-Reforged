-- Searing Gorge: Foreman Dinwhisker (47271) walks his loop around the Grimesilt dig when he rides in
-- His script starts it with MotionMaster::MovePath(4727100, true), which in this core loads the path from waypoint_data_script
-- (WaypointMgr::GetPathScript); 2026_11_24_04 put it in waypoint_data, which is only read for a creature's own path_id, so he stood
-- still where he spawned. Same 15 points, moved to the table MovePath reads; no creature_addon, creature_template_addon or SmartAI
-- row references 4727100.
DELETE FROM `waypoint_data_script` WHERE `id`=4727100;
INSERT INTO `waypoint_data_script` (`id`,`point`,`position_x`,`position_y`,`position_z`,`orientation`,`delay`,`move_type`,`action`,`action_chance`) VALUES
(4727100,1,-6772.4,-1492.1,180.7,0,0,0,0,100),
(4727100,2,-6781.3,-1532.3,192.3,0,0,0,0,100),
(4727100,3,-6793.2,-1554.6,192.4,0,0,0,0,100),
(4727100,4,-6808.1,-1572.4,195.0,0,0,0,0,100),
(4727100,5,-6808.1,-1594.7,194.9,0,0,0,0,100),
(4727100,6,-6796.1,-1612.6,189.7,0,0,0,0,100),
(4727100,7,-6787.2,-1634.9,191.9,0,0,0,0,100),
(4727100,8,-6766.4,-1648.3,191.9,0,0,0,0,100),
(4727100,9,-6745.6,-1634.9,191.9,0,0,0,0,100),
(4727100,10,-6733.7,-1617.0,192.7,0,0,0,0,100),
(4727100,11,-6730.7,-1599.2,192.4,0,0,0,0,100),
(4727100,12,-6745.6,-1568.0,194.7,0,0,0,0,100),
(4727100,13,-6745.6,-1541.2,195.3,0,0,0,0,100),
(4727100,14,-6742.6,-1514.4,191.1,0,0,0,0,100),
(4727100,15,-6766.4,-1509.9,186.1,0,0,0,0,100);
DELETE FROM `waypoint_data` WHERE `id`=4727100;
