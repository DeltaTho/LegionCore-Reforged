-- Hillsbrad Foothills, Durnholde Keep: Infernus walks his 7-point round in the ruined houses and Teracula walks up and down his
-- stretch of the wall, instead of wandering at random.
-- Legion before this file: both moved at random within 7 yd of their spawn (MovementType 1); Teracula stands on the wall top
-- (z 89), where a random point can lie off the wall. Infernus's spawn was also about 11 yd off his sniffed spot.
-- Sourced: TDB 4.4.2 and 12.1.0 guids 322294 (Infernus, MovementType 2, path 25783520, 7 points, walking) and 322435 (Teracula,
-- path 25794800, 4 points); each spawn moves to the first point of its path. MoP 8045bac3 did Infernus; MoP already had Teracula's.
-- Legion's spawns 129633 and 129774 (matched by entry and position; path ids = spawn guids, the zone's convention). A
-- creature_addon row by guid replaces the template addon, so it repeats the template's bytes2 1.
UPDATE `creature` SET `position_x`=-573.038,`position_y`=-1449.43,`position_z`=53.9236,`orientation`=0.405148,`MovementType`=2,`spawndist`=0 WHERE `guid`=129633 AND `id`=49266;
DELETE FROM `creature_addon` WHERE `guid`=129633;
INSERT INTO `creature_addon` (`guid`,`path_id`,`mount`,`bytes1`,`bytes2`,`emote`,`auras`) VALUES (129633,129633,0,0,1,0,NULL);
DELETE FROM `waypoint_data` WHERE `id`=129633;
INSERT INTO `waypoint_data` (`id`,`point`,`position_x`,`position_y`,`position_z`,`orientation`,`delay`,`delay_chance`,`move_type`,`speed`,`action`,`action_chance`,`entry`,`wpguid`) VALUES
(129633,1,-573.038,-1449.43,53.9236,0,0,0,0,0,0,100,49266,0),
(129633,2,-561.08,-1444.3,52.5659,0,0,0,0,0,0,100,49266,0),
(129633,3,-554.135,-1448.94,52.5659,0,0,0,0,0,0,100,49266,0),
(129633,4,-552.07,-1463.92,52.5659,0,0,0,0,0,0,100,49266,0),
(129633,5,-553.804,-1475.3,52.5659,0,0,0,0,0,0,100,49266,0),
(129633,6,-565.997,-1476.44,52.6729,0,0,0,0,0,0,100,49266,0),
(129633,7,-573.389,-1463.56,52.9468,0,0,0,0,0,0,100,49266,0);
UPDATE `creature` SET `position_x`=-462.533,`position_y`=-1424.41,`position_z`=90.7787,`orientation`=0.299539,`MovementType`=2,`spawndist`=0 WHERE `guid`=129774 AND `id`=49265;
DELETE FROM `creature_addon` WHERE `guid`=129774;
INSERT INTO `creature_addon` (`guid`,`path_id`,`mount`,`bytes1`,`bytes2`,`emote`,`auras`) VALUES (129774,129774,0,0,1,0,'');
DELETE FROM `waypoint_data` WHERE `id`=129774;
INSERT INTO `waypoint_data` (`id`,`point`,`position_x`,`position_y`,`position_z`,`orientation`,`delay`,`delay_chance`,`move_type`,`speed`,`action`,`action_chance`,`entry`,`wpguid`) VALUES
(129774,1,-462.533,-1424.41,90.7787,0,0,0,0,0,0,100,49265,0),
(129774,2,-449.686,-1420.6,96.0688,0,0,0,0,0,0,100,49265,0),
(129774,3,-462.533,-1424.41,90.7787,0,0,0,0,0,0,100,49265,0),
(129774,4,-477.587,-1429.04,88.905,0,0,0,0,0,0,100,49265,0);
