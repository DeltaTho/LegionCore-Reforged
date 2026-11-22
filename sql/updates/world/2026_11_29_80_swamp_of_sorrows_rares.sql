-- Swamp of Sorrows: the zone's classic rares are out again, one of each at a time on one of its spots: Captain Wyrmak, Gilmorian,
-- Molt Thorn, Jade, the Lost One Chieftain, the Lost One Cook, Fingat and Dreamwatcher Forktongue (8 h respawn). Their abilities
-- are in _81.
-- Legion (read 2026-11-22): of the eight only Molt Thorn has a spawn (88363, Shifting Mire, on TDB 12.1.0's spot, respawn 120 s);
-- world_legion keeps empty pool templates for seven of them (pool_template 1027 Fingat, 1028 Gilmorian, 1029 Jade, 1030 Wyrmak,
-- 1031 Lost One Chieftain, 1032 Lost One Cook, 1033 Molt Thorn; max 1, no member) and a sniffed 7.3.5 scaling row for Gilmorian
-- 14447 (40-60 +2, VerifiedBuild 25996): the rares were in the 7.x zone, UWOW only lost the spawns. Retail Wowhead still says
-- Gilmorian "can be found in Swamp of Sorrows".
-- Sourced: the spots are MoP's (mop_world, the user's tested state; cedd8d8d pooled them). Wowhead MoP Classic map pins
-- (MR\wowhead\npc_<id>.html, WorldMapArea SwampOfSorrows bounds): Wyrmak's two spots 0.6 % / 0.3 % and Jade's 0.3 % from a pin; the other
-- rares have no saved page. No sniff of any rare spot exists except Molt Thorn's (Legion 88363 = TDB).
-- Ours: one pool per rare, every spot equally likely (chance 0); MoP's patrolling spots (MovementType 2, no paths in Legion)
-- wander 5 yd (Fingat 3, in Stagalbog Cave); respawn 28800 s (the 8 h rule for rares of the SG/WPL/EPL/BS ports); Forktongue gets
-- pool 713100 (no Legion template for him); the zone's 40-60 +2 scaling for the rares without a row (precedent BS 2026_11_27_78).
-- Wyrmak's second spot is MoP's copy in the Sunken Temple pit (zone 1477, z -70.9), kept as MoP has it.
-- Factions: Legion's templates of the two unspawned rares Jade 1063 (faction 32, a passive prey template: FactionGroup 0,
-- EnemyGroup 0) and Dreamwatcher Forktongue 5348 (faction 35, friendly to everyone: he could not be attacked) are placeholders;
-- TDB 4.4.2, TDB 12.1.0 and mop_world all give both faction 50 (hostile monster). The other six keep Legion's faction (Molt Thorn's
-- 91 comes with his sniffed spawn; 763/1106 51, 14445 50, 14446/14447 18 = the TDBs).
-- Legion rows overwritten: creature 88363 (Molt Thorn) spawntimesecs 120 -> 28800 (TDB 12.1.0's 120 is a hand-set rare value, not
-- a sniff), and it joins pool 1033 with MoP's second spot; creature_template 1063 faction 32 -> 50, 5348 faction 35 -> 50.
-- New: creature 146971600-146971610, their pool_creature rows (into Legion's empty templates), pool_template 713100,
-- creature_template_scaling for 763/1063/1106/5348/14445/14446/14448.
DELETE FROM `pool_creature` WHERE `guid` BETWEEN 146971600 AND 146971610 OR (`guid`=88363 AND `pool_entry`=1033);
DELETE FROM `creature` WHERE `guid` BETWEEN 146971600 AND 146971610;
DELETE FROM `pool_template` WHERE `entry`=713100;
INSERT INTO `pool_template` (`entry`,`max_limit`,`description`) VALUES (713100,1,'Dreamwatcher Forktongue (5348)');
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseMask`,`PhaseId`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`spawndist`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`,`npcflag`,`unit_flags`,`dynamicflags`,`isActive`) VALUES
(146971600,14445,0,8,5459,1,1,'',0,0,-10215.8,-3803.49,22.5547,3.8867,28800,5,0,1,0,1,0,0,0,0),
(146971601,14445,0,1477,1477,1,1,'',0,0,-10300.2,-3970.57,-70.8513,4.2992,28800,3,0,1,0,1,0,0,0,0),
(146971602,14447,0,8,300,1,1,'',0,0,-10583.5,-4377.98,3.36329,5.8915,28800,5,0,1,0,1,0,0,0,0),
(146971603,14447,0,8,300,1,1,'',0,0,-10659.0,-4339.37,1.67934,3.8921,28800,3,0,1,0,1,0,0,0,0),
(146971604,14448,0,8,8,1,1,'',0,0,-10322.5,-2890.32,24.0921,0.6353,28800,5,0,1,0,1,0,0,0,0),
(146971605,1063,0,8,8,1,1,'',0,0,-10319.7,-2856.94,24.5034,6.1097,28800,3,0,1,0,1,0,0,0,0),
(146971606,763,0,8,76,1,1,'',0,0,-9966.0,-3635.0,22.911,1.943,28800,5,0,1,0,1,0,0,0,0),
(146971607,1106,0,8,76,1,1,'',0,0,-9949.0,-3641.0,22.007,2.421,28800,5,0,1,0,1,0,0,0,0),
(146971608,1106,0,8,76,1,1,'',0,0,-9977.27,-3655.88,21.8656,0.6458,28800,3,0,1,0,1,0,0,0,0),
(146971609,14446,0,8,1817,1,1,'',0,0,-10901.0,-3632.0,16.582,2.607,28800,3,0,1,0,1,0,0,0,0),
(146971610,5348,0,8,1777,1,1,'',0,0,-10713.5,-2534.78,27.9238,0.1047,28800,3,0,1,0,1,0,0,0,0);
UPDATE `creature` SET `spawntimesecs`=28800 WHERE `guid`=88363 AND `id`=14448;
INSERT INTO `pool_creature` (`guid`,`pool_entry`,`chance`,`description`) VALUES
(146971600,1030,0,'Captain Wyrmak (14445)'),
(146971601,1030,0,'Captain Wyrmak (14445)'),
(146971602,1028,0,'Gilmorian (14447)'),
(146971603,1028,0,'Gilmorian (14447)'),
(88363,1033,0,'Molt Thorn (14448)'),
(146971604,1033,0,'Molt Thorn (14448)'),
(146971605,1029,0,'Jade (1063)'),
(146971606,1031,0,'Lost One Chieftain (763)'),
(146971607,1032,0,'Lost One Cook (1106)'),
(146971608,1032,0,'Lost One Cook (1106)'),
(146971609,1027,0,'Fingat (14446)'),
(146971610,713100,0,'Dreamwatcher Forktongue (5348)');
DELETE FROM `creature_template_scaling` WHERE `Entry` IN (763,1063,1106,5348,14445,14446,14448);
INSERT INTO `creature_template_scaling` (`Entry`,`LevelScalingMin`,`LevelScalingMax`,`LevelScalingDeltaMin`,`LevelScalingDeltaMax`,`LevelScalingDuration`,`VerifiedBuild`) VALUES
(763,40,60,2,2,0,0),
(1063,40,60,2,2,0,0),
(1106,40,60,2,2,0,0),
(5348,40,60,2,2,0,0),
(14445,40,60,2,2,0,0),
(14446,40,60,2,2,0,0),
(14448,40,60,2,2,0,0);
UPDATE `creature_template` SET `faction`=50 WHERE `entry` IN (1063,5348) AND `faction` IN (32,35);
