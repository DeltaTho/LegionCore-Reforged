-- Azshara: Xylem's Tower - Coral Moongale 36373 on the way up and six Images of Archmage Xylem 37152 on the tower top,
-- missing in Legion; from TDB 12.1 (same rows in TDB 4.4.2, which bracket 7.3.5: user ruling U7).
-- curhealth is not read for these entries (RegenHealth 1: Creature::LoadFromDB takes the maximum health).
DELETE FROM `creature` WHERE `guid` BETWEEN 147003000 AND 147003006;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseMask`,`PhaseId`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`spawndist`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(147003000,36373,1,16,1224,1,1,'',0,0,3931.04,-4732.13,266.654,0.558505,120,0,0,1,0,0),
(147003001,37152,1,16,8495,1,1,'',0,0,3964.14,-4777.66,304.805,1.49325,120,0,0,1,0,0),
(147003002,37152,1,16,8495,1,1,'',0,0,3975.16,-4793.59,304.806,2.58306,120,0,0,1,0,0),
(147003003,37152,1,16,8495,1,1,'',0,0,3972.1,-4771.88,304.71,3.9492,120,0,0,1,0,0),
(147003004,37152,1,16,8495,1,1,'',0,0,3982.59,-4762.01,304.888,0.925025,120,0,0,1,0,0),
(147003005,37152,1,16,8495,1,1,'',0,0,3984.79,-4758.24,304.888,4.66003,120,0,0,1,0,0),
(147003006,37152,1,16,8495,1,1,'',0,0,4006.94,-4775.55,304.888,0.767945,120,0,0,1,0,0);

-- Both entries scale with the zone (10-60) like the trial Images 36334-36337 / 36361 (file 50); template levels 62 / 85.
DELETE FROM `creature_template_scaling` WHERE `Entry` IN (36373,37152);
INSERT INTO `creature_template_scaling` (`Entry`,`LevelScalingMin`,`LevelScalingMax`,`LevelScalingDeltaMin`,`LevelScalingDeltaMax`,`LevelScalingDuration`) VALUES
(36373,10,60,0,0,0),
(37152,10,60,0,0,0);
