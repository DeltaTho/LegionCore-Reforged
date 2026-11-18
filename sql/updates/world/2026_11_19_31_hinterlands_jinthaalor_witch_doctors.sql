-- Start Taking Back (26306): Jintha'Alor's lower terraces get back the four Vilebranch Witch Doctors and four Headhunters the
-- retail sniff has there, so the quest's 5 Witch Doctors and 5 Headhunters don't depend on three Witch Doctors respawning.
-- Legion before: 3 Witch Doctors 2640 and 6 Headhunters 2641 in the whole zone (TDB 12.1.0: 7 and 10 in Jintha'Alor); every other
-- Vilebranch entry of the quests matches the sniff spawn for spawn (2642 9/9, 2643 17/17, 2646 28/28, 2647 15/15).
-- Sourced: TDB 12.1.0 creature 250036, 250037, 278817, 278833 (2640) and 278633, 278844, 278848, 278863 (2641): positions,
-- orientation, 120 s, wander 2 (TDB 4.4.2 holds the same box). Ours: 278633 is a path patrol in TDB (path 22290640); it stands here
-- (MovementType 0) rather than importing the path. TDB 279149 (a Witch Doctor at the Altar of Zul) is left out.
-- equipment_id 0 and curhealth 1 as on every Legion spawn of these two entries (siblings look the same).
-- New rows only (guids 146961200-146961207, scope B's range). AIName SmartAI with no rows on both entries: see the silent-mob hand-off.
DELETE FROM `creature` WHERE `guid` BETWEEN 146961200 AND 146961207;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseMask`,`PhaseId`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`spawndist`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(146961200,2640,0,47,354,1,1,'',0,0,-296.891,-4167.81,136.447,0.984924,120,2,0,1,0,1),
(146961201,2640,0,47,354,1,1,'',0,0,-294.711,-4111.45,137.478,4.02711,120,2,0,1,0,1),
(146961202,2640,0,47,354,1,1,'',0,0,-336.711,-4213.3,152.19,0.211405,120,2,0,1,0,1),
(146961203,2640,0,47,354,1,1,'',0,0,-313.777,-4228.96,136.69,3.15905,120,2,0,1,0,1),
(146961204,2641,0,47,354,1,1,'',0,0,-284.571,-4085.3,152.14,3.20686,120,0,0,1,0,0),
(146961205,2641,0,47,354,1,1,'',0,0,-351.271,-4181.3,152.113,1.68542,120,2,0,1,0,1),
(146961206,2641,0,47,354,1,1,'',0,0,-351.989,-4205.65,152.305,2.48516,120,2,0,1,0,1),
(146961207,2641,0,47,354,1,1,'',0,0,-348.025,-4222.73,152.355,3.40067,120,2,0,1,0,1);
