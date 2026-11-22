-- Burning Steppes: the zone's classic rares are out again, one of each at a time on one of its spots: Hematos, Thauris Balgarr,
-- Gruklash, the Malfunctioning Reaver, Hahk'Zor, Gorgon'och, Deathmaw and Terrorspark (8 h respawn). Their abilities are in _76.
-- Legion (read 2026-11-20): none of the eight has a spawn anywhere, yet world_legion keeps empty pool templates for seven of them
-- (pool_template 1043 Deathmaw, 1044 Gorgon'och, 1045 Gruklash, 1046 Hahk'Zor, 1048 Malfunctioning Reaver, 1049 Terrorspark,
-- 1050 Thauris Balgarr; max 1, no member), sniffed 7.x scaling rows for 8979 / 9604 / 10077 (40-60 +2, VerifiedBuild 25996) and
-- 7.x spell lists with Taste of Blood 213738 for 8978 / 8979 / 9602 / 9604: the rares were in the 7.x zone, UWOW only lost the spawns.
-- Sourced: the spots are MoP's (mop_world, the user's tested state), kept only where they sit within 2 % of a Wowhead MoP Classic map
-- pin of the rare (MR\wowhead\npc_<id>.html g_mapperData, converted with WorldMapArea 29's bounds): 18 of MoP's 27 spots; the nine
-- dropped are classic path starts 3.7-10.9 % from any pin (Thauris 131449, Gruklash 6785/74375, Reaver 53490/129664, Hahk'Zor 6619,
-- Gorgon'och 53512, Terrorspark 6669/131450). Comments after the Cataclysm (2011-2014) and on retail since 2019 place these rares in
-- the zone; no 7.x sniff of their spots exists (TDB spawns no rare), so the spots are the 5.x ones.
-- Ours: one pool per rare, every spot equally likely (chance 0); MoP's patrolling spots (MovementType 2, Legion has no paths) wander
-- 5 yd; respawn 28800 s (the 8 h rule for rares used in the SG/WPL/EPL ports); Hahk'Zor 9602 keeps the generic AI (TDB and Legion's
-- list give him only the Taste of Blood death cast); Hematos gets pool 713000 (no Legion template for him). Chiaa 50792 and Favored of
-- Isiset 50810 (the zone's Cataclysm rare beasts, spawned in Legion and not on MoP) get the same 8 h respawn; 8976, 8978, 10078, 50792
-- and 50810 get the zone's 40-60 +2 scaling (precedent WPL 2026_11_20_83, EPL 2026_11_22_47, SG 2026_11_24_62).
-- Legion rows overwritten: creature 372183 / 11752532 spawntimesecs 300 -> 28800. New: 18 creature rows 146969600-146969617, their
-- pool_creature rows (into Legion's empty templates), pool_template 713000, creature_template_scaling for 8976/8978/10078/50792/50810;
-- creature_template_scaling 8981 / 9602 LevelScalingDelta 0/0 -> 2/2 (unsourced rows, VerifiedBuild empty).
DELETE FROM `pool_creature` WHERE `guid` BETWEEN 146969600 AND 146969617;
DELETE FROM `creature` WHERE `guid` BETWEEN 146969600 AND 146969617;
DELETE FROM `pool_template` WHERE `entry`=713000;
INSERT INTO `pool_template` (`entry`,`max_limit`,`description`) VALUES (713000,1,'Hematos (8976)');
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseMask`,`PhaseId`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`spawndist`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`,`npcflag`,`unit_flags`,`dynamicflags`,`isActive`) VALUES
(146969600,8976,0,46,46,1,1,'',0,0,-8203.09,-922.076,133.28,0.9649,28800,5,0,1,0,1,0,0,0,0),
(146969601,8976,0,46,46,1,1,'',0,0,-8226.77,-1336.63,148.037,6.0912,28800,3,0,1,0,1,0,0,0,0),
(146969602,8978,0,46,250,1,1,'',0,0,-7848.0,-2203.0,133.314,2.955,28800,5,0,1,0,1,0,0,0,0),
(146969603,8978,0,46,250,1,1,'',0,0,-7778.19,-2312.87,137.082,5.5185,28800,5,0,1,0,1,0,0,0,0),
(146969604,8978,0,46,250,1,1,'',0,0,-7806.29,-2110.23,133.455,2.4869,28800,5,0,1,0,1,0,0,0,0),
(146969605,8978,0,46,250,1,1,'',0,0,-7825.89,-1849.83,133.522,4.311,28800,3,0,1,0,1,0,0,0,0),
(146969606,8979,0,46,252,1,1,'',0,0,-7714.08,-1470.02,140.796,2.3479,28800,5,0,1,0,1,0,0,0,0),
(146969607,8979,0,46,5653,1,1,'',0,0,-7760.92,-1526.08,132.015,0.3142,28800,3,0,1,0,1,0,0,0,0),
(146969608,8981,0,46,250,1,1,'',0,0,-7750.98,-2078.94,133.522,2.0246,28800,3,0,1,0,1,0,0,0,0),
(146969609,9602,0,46,5655,1,1,'',0,0,-7827.66,-2624.97,122.19,5.2662,28800,3,0,1,0,1,0,0,0,0),
(146969610,9604,0,46,249,1,1,'',0,0,-7965.03,-2491.85,135.267,1.85,28800,3,0,1,0,1,0,0,0,0),
(146969611,10077,0,46,2420,1,1,'',0,0,-8016.11,-2825.6,133.664,2.5128,28800,10,0,1,0,1,0,0,0,0),
(146969612,10077,0,46,2420,1,1,'',0,0,-7623.64,-2689.91,132.954,1.4902,28800,10,0,1,0,1,0,0,0,0),
(146969613,10077,0,46,249,1,1,'',0,0,-7673.32,-2479.38,140.85,4.5486,28800,10,0,1,0,1,0,0,0,0),
(146969614,10077,0,46,5677,1,1,'',0,0,-8137.99,-2654.29,133.44,1.9301,28800,10,0,1,0,1,0,0,0,0),
(146969615,10078,0,46,250,1,1,'',0,0,-7789.66,-2083.15,131.194,4.6695,28800,5,0,1,0,1,0,0,0,0),
(146969616,10078,0,46,250,1,1,'',0,0,-7645.22,-2275.46,131.835,4.5203,28800,5,0,1,0,1,0,0,0,0),
(146969617,10078,0,46,250,1,1,'',0,0,-7672.74,-2277.09,142.251,0.3455,28800,3,0,1,0,1,0,0,0,0);
INSERT INTO `pool_creature` (`guid`,`pool_entry`,`chance`,`description`) VALUES
(146969600,713000,0,'Hematos (8976)'),
(146969601,713000,0,'Hematos (8976)'),
(146969602,1050,0,'Thauris Balgarr (8978)'),
(146969603,1050,0,'Thauris Balgarr (8978)'),
(146969604,1050,0,'Thauris Balgarr (8978)'),
(146969605,1050,0,'Thauris Balgarr (8978)'),
(146969606,1045,0,'Gruklash (8979)'),
(146969607,1045,0,'Gruklash (8979)'),
(146969608,1048,0,'Malfunctioning Reaver (8981)'),
(146969609,1046,0,'Hahk''Zor (9602)'),
(146969610,1044,0,'Gorgon''och (9604)'),
(146969611,1043,0,'Deathmaw (10077)'),
(146969612,1043,0,'Deathmaw (10077)'),
(146969613,1043,0,'Deathmaw (10077)'),
(146969614,1043,0,'Deathmaw (10077)'),
(146969615,1049,0,'Terrorspark (10078)'),
(146969616,1049,0,'Terrorspark (10078)'),
(146969617,1049,0,'Terrorspark (10078)');
-- Respawn of the zone's two Cataclysm rare beasts, as the classic rares (8 h).
UPDATE `creature` SET `spawntimesecs`=28800 WHERE `guid` IN (372183,11752532) AND `id` IN (50792,50810);
-- Scaling: every rare 40-60 +2 as the sniffed rows of 8979/9604/10077 (VerifiedBuild 25996): new rows for 8976/8978/10078/50792/50810;
-- 8981 / 9602 had unsourced rows at +0 (VerifiedBuild empty, not a sniff) and get +2 like the rest.
DELETE FROM `creature_template_scaling` WHERE `Entry` IN (8976,8978,8981,9602,10078,50792,50810);
INSERT INTO `creature_template_scaling` (`Entry`,`LevelScalingMin`,`LevelScalingMax`,`LevelScalingDeltaMin`,`LevelScalingDeltaMax`,`LevelScalingDuration`,`VerifiedBuild`) VALUES
(8976,40,60,2,2,0,0),
(8978,40,60,2,2,0,0),
(8981,40,60,2,2,0,0),
(9602,40,60,2,2,0,0),
(10078,40,60,2,2,0,0),
(50792,40,60,2,2,0,0),
(50810,40,60,2,2,0,0);
