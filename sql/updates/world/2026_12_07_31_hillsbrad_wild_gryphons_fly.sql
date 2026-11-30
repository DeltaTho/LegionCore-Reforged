-- Hillsbrad Foothills: the Wild Gryphons 49251 circle and drift over the hills instead of hanging motionless in the sky.
-- Cause: 14 of the 15 Hillsbrad spawns had MovementType 0 / spawndist 0 (only 129814 wandered, 7 yd) and no addon path. They
-- fly (creature_template_movement Flight 1, template addon bytes1 0x03000000 = AnimTier fly), so they hung in place at
-- 10-175 yd above the ground. TDB 4.4.2 and 12.1 keep the same 16 sniffed spots static (spawn positions only).
-- Sources:
--  - MoP (mop_world) has 7 Wild Gryphons, every one MovementType 2 on an 11-node path: an octagon of radius ~23 yd at one
--    height, nodes 9-11 repeating 1-3. Six of our spawns lie on one of those circles at its height (each spawn is within
--    ~8 yd of a node; MoP's 160063 and 191372 share one circle):
--      97928  -> MoP 160099 (73.3)    129632 -> MoP 160062 (110.4)   129676 -> MoP 217735 (59.1)
--      129759 -> MoP 160063 (104.4)   129767 -> MoP 191371 (240.8)   129768 -> MoP 191370 (198.9)
--  - Ground under each circle (5.4.8 terrain + vmaps, unchanged in Hillsbrad since 4.0): at least 12 yd below every leg.
--  - The other 9 have no MoP path nearby. This core's RandomMovementGenerator flies a flyer (Unit::CanFly) from leg to leg
--    without stopping, at its spawn height above the ground give or take a quarter (RandomMovementGenerator.cpp
--    SetRandomLocation, "_airborne"); their spawns are 10-85 yd above the ground.
-- Change:
--  - The six: MovementType 2, path = MoP's nodes 1-8 (the closed octagon; MoP's 9-11 only repeat 1-3, and looping from 11
--    back to 1 would cut a chord). Path ids guid*10 (1297680 is taken by guid 1297680's path, so 129768 uses 1297681).
--    WaypointMovementGenerator flies a flyer's legs in straight lines. The guid addon copies the template addon (bytes1
--    0x03000000 flying, bytes2 1), since a guid addon replaces it whole.
--  - The other nine (129814 included, 7 -> 20): MovementType 1, spawndist 20, a flying wander about as wide as MoP's circles;
--    a radius of 7 gives legs of 3-7 yd, a stutter at gryphon speed.

UPDATE `creature` SET `MovementType`=2,`spawndist`=0 WHERE `id`=49251 AND `guid` IN (97928,129632,129676,129759,129767,129768);
DELETE FROM `creature_addon` WHERE `guid` IN (97928,129632,129676,129759,129767,129768);
INSERT INTO `creature_addon` (`guid`,`path_id`,`mount`,`bytes1`,`bytes2`,`emote`,`auras`) VALUES
(97928,979280,0,50331648,1,0,NULL),
(129632,1296320,0,50331648,1,0,NULL),
(129676,1296760,0,50331648,1,0,NULL),
(129759,1297590,0,50331648,1,0,NULL),
(129767,1297670,0,50331648,1,0,NULL),
(129768,1297681,0,50331648,1,0,NULL);
DELETE FROM `waypoint_data` WHERE `id` IN (979280,1296320,1296760,1297590,1297670,1297681);
INSERT INTO `waypoint_data` (`id`,`point`,`position_x`,`position_y`,`position_z`,`orientation`,`delay`,`move_type`,`action`,`action_chance`,`wpguid`) VALUES
(979280,1,-633.15,-1625.5,73.3119,0,0,0,0,100,0),
(979280,2,-624.363,-1646.71,73.3119,0,0,0,0,100,0),
(979280,3,-633.15,-1667.93,73.3119,0,0,0,0,100,0),
(979280,4,-654.363,-1676.71,73.3119,0,0,0,0,100,0),
(979280,5,-675.576,-1667.93,73.3119,0,0,0,0,100,0),
(979280,6,-684.363,-1646.71,73.3119,0,0,0,0,100,0),
(979280,7,-675.576,-1625.5,73.3119,0,0,0,0,100,0),
(979280,8,-654.363,-1616.71,73.3119,0,0,0,0,100,0),
(1296320,1,-598.696,-1411.41,110.42,0,0,0,0,100,0),
(1296320,2,-589.91,-1432.62,110.42,0,0,0,0,100,0),
(1296320,3,-598.696,-1453.84,110.42,0,0,0,0,100,0),
(1296320,4,-619.91,-1462.62,110.42,0,0,0,0,100,0),
(1296320,5,-641.123,-1453.84,110.42,0,0,0,0,100,0),
(1296320,6,-649.91,-1432.62,110.42,0,0,0,0,100,0),
(1296320,7,-641.123,-1411.41,110.42,0,0,0,0,100,0),
(1296320,8,-619.91,-1402.62,110.42,0,0,0,0,100,0),
(1296760,1,-1156.04,-1094.42,59.1018,0,0,0,0,100,0),
(1296760,2,-1147.26,-1073.21,59.1018,0,0,0,0,100,0),
(1296760,3,-1156.04,-1051.99,59.1018,0,0,0,0,100,0),
(1296760,4,-1177.26,-1043.21,59.1018,0,0,0,0,100,0),
(1296760,5,-1198.47,-1051.99,59.1018,0,0,0,0,100,0),
(1296760,6,-1207.26,-1073.21,59.1018,0,0,0,0,100,0),
(1296760,7,-1198.47,-1094.42,59.1018,0,0,0,0,100,0),
(1296760,8,-1177.26,-1103.21,59.1018,0,0,0,0,100,0),
(1297590,1,-408.809,-1720.11,104.381,0,0,0,0,100,0),
(1297590,2,-400.023,-1698.9,104.381,0,0,0,0,100,0),
(1297590,3,-408.809,-1677.68,104.381,0,0,0,0,100,0),
(1297590,4,-430.023,-1668.9,104.381,0,0,0,0,100,0),
(1297590,5,-451.236,-1677.68,104.381,0,0,0,0,100,0),
(1297590,6,-460.023,-1698.9,104.381,0,0,0,0,100,0),
(1297590,7,-451.236,-1720.11,104.381,0,0,0,0,100,0),
(1297590,8,-430.023,-1728.9,104.381,0,0,0,0,100,0),
(1297670,1,-332.368,-1797.24,240.779,0,0,0,0,100,0),
(1297670,2,-323.582,-1818.45,240.779,0,0,0,0,100,0),
(1297670,3,-332.368,-1839.67,240.779,0,0,0,0,100,0),
(1297670,4,-353.582,-1848.45,240.779,0,0,0,0,100,0),
(1297670,5,-374.795,-1839.67,240.779,0,0,0,0,100,0),
(1297670,6,-383.582,-1818.45,240.779,0,0,0,0,100,0),
(1297670,7,-374.795,-1797.24,240.779,0,0,0,0,100,0),
(1297670,8,-353.582,-1788.45,240.779,0,0,0,0,100,0),
(1297681,1,-267.964,-1741.26,198.943,0,0,0,0,100,0),
(1297681,2,-259.177,-1720.05,198.943,0,0,0,0,100,0),
(1297681,3,-267.964,-1698.83,198.943,0,0,0,0,100,0),
(1297681,4,-289.177,-1690.05,198.943,0,0,0,0,100,0),
(1297681,5,-310.39,-1698.83,198.943,0,0,0,0,100,0),
(1297681,6,-319.177,-1720.05,198.943,0,0,0,0,100,0),
(1297681,7,-310.39,-1741.26,198.943,0,0,0,0,100,0),
(1297681,8,-289.177,-1750.05,198.943,0,0,0,0,100,0);

UPDATE `creature` SET `MovementType`=1,`spawndist`=20 WHERE `id`=49251 AND `guid` IN
(129628,129653,129778,129780,129793,129814,129831,129879,129900);
