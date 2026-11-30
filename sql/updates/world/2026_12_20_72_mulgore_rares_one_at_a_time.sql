-- Mulgore: each rare is up once at a time. Ghost Howl stands up at one of his fourteen spots round the Wildmane well, not all
-- fourteen at once, and is back 10 minutes after a kill; Sister Hatelash at one of her three spots; The Rake and Enforcer
-- Emilgund are in the zone again, one at a time.
-- Legion today: Ghost Howl 3056 has 14 unpooled spawns 258056-258069 (300 s, wander 7) on a ring round (-750,-150), every one
-- dropping the cloak of 770; Sister Hatelash 5785 three unpooled spawns 173171/173172/175957 (28800 s); The Rake 5807 and
-- Enforcer Emilgund 5787 have no spawn (Emilgund's template also has AIName '' over its three SmartAI rows, which then never run).
-- Sourced: Wowhead MoP Classic pins (one of each rare; The Rake 92, Emilgund 12 pins: MoP dossier D 3.1), Wowhead comments of
-- 770 (Ghost Howl back after 10-45 min, 2012-09 and 2014-06); TDB 12.1 spawns none of these rares (it lacks the zone's rares).
-- MoP did this on its own spawns in (Ghost Howl 600 s is MoP ruling R3).
-- Ours: keeping all of Legion's spots as pool points (Ghost Howl's 14 look like one patrolling wolf sniffed at 14 moments);
-- the 600 s respawn; The Rake's and Emilgund's spots are MoP's (mop_world 52633, 261947, 262223 / 34569, 262030), wandering 5 yd
-- where MoP's two Rake paths were, with MoP's 28800 s respawn; scaling 4-20 as the zone's other mobs.
-- Pools 713780-713783 (top of the port's 713600-713799 reservation).

-- Ghost Howl 3056: one of fourteen
DELETE FROM `pool_creature` WHERE `guid` BETWEEN 258056 AND 258069;
DELETE FROM `pool_template` WHERE `entry`=713780;
INSERT INTO `pool_template` (`entry`,`max_limit`,`description`) VALUES (713780,1,'Ghost Howl (3056), Mulgore');
INSERT INTO `pool_creature` (`guid`,`pool_entry`,`chance`,`description`) VALUES
(258056,713780,0,'Ghost Howl'),(258057,713780,0,'Ghost Howl'),(258058,713780,0,'Ghost Howl'),(258059,713780,0,'Ghost Howl'),
(258060,713780,0,'Ghost Howl'),(258061,713780,0,'Ghost Howl'),(258062,713780,0,'Ghost Howl'),(258063,713780,0,'Ghost Howl'),
(258064,713780,0,'Ghost Howl'),(258065,713780,0,'Ghost Howl'),(258066,713780,0,'Ghost Howl'),(258067,713780,0,'Ghost Howl'),
(258068,713780,0,'Ghost Howl'),(258069,713780,0,'Ghost Howl');
UPDATE `creature` SET `spawntimesecs`=600 WHERE `id`=3056 AND `guid` BETWEEN 258056 AND 258069;

-- Sister Hatelash 5785: one of three
DELETE FROM `pool_creature` WHERE `guid` IN (173171,173172,175957);
DELETE FROM `pool_template` WHERE `entry`=713781;
INSERT INTO `pool_template` (`entry`,`max_limit`,`description`) VALUES (713781,1,'Sister Hatelash (5785), Mulgore');
INSERT INTO `pool_creature` (`guid`,`pool_entry`,`chance`,`description`) VALUES
(173171,713781,0,'Sister Hatelash'),(173172,713781,0,'Sister Hatelash'),(175957,713781,0,'Sister Hatelash');

-- The Rake 5807: three spots, one up
DELETE FROM `pool_creature` WHERE `guid` IN (146991200,146991201,146991202);
DELETE FROM `creature` WHERE `guid` IN (146991200,146991201,146991202);
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`spawndist`,`MovementType`) VALUES
(146991200,5807,1,215,820,1,1,'',-895.99,-399.22,-32.62,5.67867,28800,5,1),
(146991201,5807,1,215,820,1,1,'',-1216.56,-629.78,-57.74,4.71002,28800,3,1),
(146991202,5807,1,215,820,1,1,'',-978.96,-495.67,-53.95,2.06372,28800,5,1);
DELETE FROM `pool_template` WHERE `entry`=713782;
INSERT INTO `pool_template` (`entry`,`max_limit`,`description`) VALUES (713782,1,'The Rake (5807), Mulgore');
INSERT INTO `pool_creature` (`guid`,`pool_entry`,`chance`,`description`) VALUES
(146991200,713782,0,'The Rake'),(146991201,713782,0,'The Rake'),(146991202,713782,0,'The Rake');

-- Enforcer Emilgund 5787: two spots, one up; his SmartAI rows (Uppercut, Frenzy and its line at 30 %) run
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=5787;
DELETE FROM `pool_creature` WHERE `guid` IN (146991203,146991204);
DELETE FROM `creature` WHERE `guid` IN (146991203,146991204);
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`spawndist`,`MovementType`) VALUES
(146991203,5787,1,215,398,1,1,'',-811,-29,-13,5.498,28800,7,1),
(146991204,5787,1,215,360,1,1,'',-1890.67,-1094.77,89.83,3.85718,28800,3,1);
DELETE FROM `pool_template` WHERE `entry`=713783;
INSERT INTO `pool_template` (`entry`,`max_limit`,`description`) VALUES (713783,1,'Enforcer Emilgund (5787), Mulgore');
INSERT INTO `pool_creature` (`guid`,`pool_entry`,`chance`,`description`) VALUES
(146991203,713783,0,'Enforcer Emilgund'),(146991204,713783,0,'Enforcer Emilgund');
