-- New Kargath: the three Biker Helmets lie on the inn table beside the Bad Dogs (Amakkar, Gargal and Jurrix Whitemane).
-- Legion (read 2026-11-22): gameobject_template 206542 Biker Helmet (type 5, display 10084) exists with no spawn; the Bad Dogs
--   stand at the table (250440-250442, 1-2 yd from the spots below).
-- Sourced: the object's name in the client data (one helmet per biker). Ours (MoP's spawn data; neither TDB spawns the helmets or
--   the static Bad Dogs): positions, rotations, 300 s, area 5565. A gameobject cannot carry the Vikings section's quest
--   invisibility, so the helmets stay on the table while the trio is out with a player (as on MoP; cosmetic).
-- Inserts gameobject 25948750-25948752 (none existed; no other row of this file's range).
DELETE FROM `gameobject` WHERE `guid` BETWEEN 25948750 AND 25948752;
INSERT INTO `gameobject` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`rotation0`,`rotation1`,`rotation2`,`rotation3`,`spawntimesecs`,`animprogress`,`state`) VALUES
(25948750,206542,0,3,5565,1,1,'',-6732.69,-2484.38,274.187,1.0472,0,0,0.5,0.866025,300,255,1),
(25948751,206542,0,3,5565,1,1,'',-6728.91,-2479.87,274.181,-3.00194,0,0,-0.997563,0.0697663,300,255,1),
(25948752,206542,0,3,5565,1,1,'',-6733.01,-2479.93,274.183,0,0,0,0,1,300,255,1);
