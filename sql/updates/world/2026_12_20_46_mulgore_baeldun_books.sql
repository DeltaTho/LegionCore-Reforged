-- Mulgore, Bael'dun Digsite: the three books of Well Read (achievement 1244) lie on the table again: The Battle of Grim
-- Batol 175750, Ironforge - the Awakening of the Dwarves 175736, War of the Three Hammers 175739.
-- Sourced: TDB 12.1.0 gameobject 214670 / 214671 / 214672 (also in 4.4.2; 12.1 has a second sniff batch 232542-232544 at the
-- same spots); Wowhead 2012-05-27 [+13] names the three. Legion spawns none of them in Mulgore. Positions, rotations and
-- respawn as the TDB.
-- Removes no Legion row.
DELETE FROM `gameobject` WHERE `guid` BETWEEN 25950200 AND 25950202;
INSERT INTO `gameobject` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`rotation0`,`rotation1`,`rotation2`,`rotation3`,`spawntimesecs`,`animprogress`,`state`) VALUES
(25950200,175750,1,215,404,1,1,'',-1965.77,428.316,134.913,1.01229,0,0,0.484809,0.87462,120,255,1), -- TDB 214670
(25950201,175736,1,215,404,1,1,'',-1966.76,426.639,134.949,4.24115,0,0,0.85264,-0.522498,120,255,1), -- TDB 214671
(25950202,175739,1,215,404,1,1,'',-1965.7,426.689,134.916,4.85202,0,0,0.656057,-0.754711,120,255,1); -- TDB 214672
