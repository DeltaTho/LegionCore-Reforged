-- Searing Gorge: a Spirit Healer waits at the Dustfire Valley graveyard, and a skeleton sits above the Iron Summit camp.
-- Legion: game_graveyard_zone sends a ghost of zone 51 to graveyard 1847 (Dustfire Valley, (-6557,-1957) in WorldSafeLocs)
-- among others, but no Spirit Healer 6491 stands within 500 yd of it (the zone's six stand at the Cauldron x2, Thorium Point x2,
-- the south-west and the Sea of Cinders): a player who dies in Dustfire Valley finds no healer at his graveyard.
-- The Sitting Skeleton 185434 of the Iron Summit inn terrace is not spawned in zone 51.
-- Sourced: TDB 4.4.2 = 12.1.0 spawn 359507 (healer, same spot and facing) and 3802927 (skeleton, same spot and rotation).
-- Respawn 600 s like Legion's other healers of the zone; skeleton 120 s as the TDB. Ours: none.
-- Ported from MoP ff34fc5c (MoP guids 3133000 / 3133500 are not used here). New rows only: guids 146967600 (creature) and
-- 25945200 (gameobject) from scope D's reservation; no Legion row is removed or overwritten.
DELETE FROM `creature` WHERE `guid`=146967600;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseMask`,`PhaseId`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`spawndist`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`,`npcflag`,`unit_flags`,`dynamicflags`,`isActive`) VALUES
(146967600,6491,0,51,1959,1,1,'',0,0,-6558.31,-1959.74,247.225,1.0472,600,0,0,4120,0,0,0,0,0,0);
DELETE FROM `gameobject` WHERE `guid`=25945200;
INSERT INTO `gameobject` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`rotation0`,`rotation1`,`rotation2`,`rotation3`,`spawntimesecs`,`animprogress`,`state`) VALUES
(25945200,185434,0,51,5628,1,1,'',-7122.82,-1188.2,308.281,4.46804,0,0,-0.788011,0.615662,120,255,1);
