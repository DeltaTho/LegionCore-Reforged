-- Mulgore, The Restless Earth (14491): the Bael'dun Digsite corpses lie still, and the six missing digger corpses are back.
-- Legion: 14 Bael'dun Digger corpses (36869) and 12 Bael'dun Appraiser corpses (36870), every one on a spot of TDB 12.1.0
-- (= 4.4.2), but 173262 (digger) and 175972-175977 (appraisers) wander 3 yd while posed dead (Permanent Feign Death 29266
-- and STUNNED from the template): bodies sliding about. Both TDBs have every corpse idle. TDB 12.1.0 has 20 distinct digger
-- spots: the 6 with no Legion digger corpse within 6 yd are added (idle, respawn 120 as the TDB).
-- Overwrites Legion: creature 173262 (36869) and 175972-175977 (36870) MovementType 1 / spawndist 3 -> 0 / 0.
UPDATE `creature` SET `MovementType`=0, `spawndist`=0 WHERE `id` IN (36869,36870) AND `guid` IN (173262,175972,175973,175974,175975,175976,175977);
DELETE FROM `creature` WHERE `guid` BETWEEN 146990622 AND 146990627;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseMask`,`PhaseId`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`spawndist`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`,`npcflag`,`unit_flags`,`dynamicflags`) VALUES
(146990622,36869,1,215,404,1,1,'',0,0,-1984.59,440.955,133.673,0.0872665,120,0,0,1,0,0,0,0,0), -- TDB 12.1 294239
(146990623,36869,1,215,404,1,1,'',0,0,-1915.57,453.708,136.179,1.36136,120,0,0,1,0,0,0,0,0), -- TDB 12.1 294240
(146990624,36869,1,215,404,1,1,'',0,0,-1937.57,459.587,134.607,0.244346,120,0,0,1,0,0,0,0,0), -- TDB 12.1 294241
(146990625,36869,1,215,404,1,1,'',0,0,-1962.91,450.34,133.673,3.28122,120,0,0,1,0,0,0,0,0), -- TDB 12.1 294243
(146990626,36869,1,215,404,1,1,'',0,0,-1906.03,436.144,136.704,5.23599,120,0,0,1,0,0,0,0,0), -- TDB 12.1 294248
(146990627,36869,1,215,404,1,1,'',0,0,-1903.41,422.316,138.288,1.27409,120,0,0,1,0,0,0,0,0); -- TDB 12.1 294256
