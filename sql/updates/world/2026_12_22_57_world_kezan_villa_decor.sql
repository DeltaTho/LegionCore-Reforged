-- Kezan: the villa's decorative falcon, Goblin Lisa and Ultimate Bomb stand there before the heist (scope KP; MoP KP-11, adapted).
-- The villa's decorative Maldy's Falcon 195522 / The Goblin Lisa 195523 / The Ultimate Bomb 195524 (type 5) stand in retail 378
-- (TDB 12.1 222542-222544); the lootable copies (195515/195516/195518, Waltz Right In) are 383. Legion has only the lootable
-- ones. Added at 1|2|4|64 = 71 (378-382; the villa is unsniffed in 379-382: ours), so they leave when the loot copies come.
DELETE FROM `gameobject` WHERE `guid` BETWEEN 25951500 AND 25951502;
INSERT INTO `gameobject` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`rotation0`,`rotation1`,`rotation2`,`rotation3`,`spawntimesecs`,`animprogress`,`AiID`,`state`,`isActive`,`personal_size`) VALUES
(25951500,195522,648,4737,4768,1,71,'',-8148.2,1903.42,69.7693,5.95157,0,0,-0.165047,0.986286,120,255,0,1,0,0),
(25951501,195523,648,4737,4768,1,71,'',-8048.06,1955.55,54.9698,4.69494,0,0,-0.71325,0.70091,120,255,0,1,0,0),
(25951502,195524,648,4737,4768,1,71,'',-8007.02,1858.76,54.2176,0.104719,0,0,0.0523357,0.99863,120,255,0,1,0,0);
