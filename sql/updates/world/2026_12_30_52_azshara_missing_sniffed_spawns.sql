-- Azshara: the rats of the Ruins of Eldarath and the southern coast are back, and Beezle Spinspark stands at the
-- Orgrimmar Rocketway Exchange.
-- Legion: no Rat 4075 anywhere in zone 16 (TDB 12.1.0: 15, MoP: 16) and no spawn of Beezle Spinspark 43708 at all,
-- though his template (npcflag 4225: gossip, vendor, repair), 18 npc_vendor rows and 10-60 scaling row exist.
-- Sourced: TDB 12.1.0 creature rows 283845..284300 (Rat, MovementType 1 wander 10, default phase) and
-- 358715 (Beezle, 2941.9 -4997.5 166.2, PhaseId 169 = the default phase; MoP has him on the same spot, guid 241667).
-- TDB 4.4.2 has the same 16 rows (same guids and spots), so they bracket 7.3.5. Respawn 300 s (rats) and 120 s (Beezle) and
-- Beezle's equipment 1 as both TDBs. Ours: areaId from the nearest
-- Legion spawn. New guids 147007000-147007015 (F1 reservation). Removes or overwrites no Legion row.
DELETE FROM `creature` WHERE `guid` BETWEEN 147007000 AND 147007015;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseMask`,`PhaseId`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`spawndist`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`,`npcflag`,`unit_flags`,`dynamicflags`,`isActive`) VALUES
(147007000,4075,1,16,1216,1,1,'',0,0,4222.19,-5156.79,153.566,2.73601,300,10,0,1,0,1,0,0,0,0),
(147007001,4075,1,16,1216,1,1,'',0,0,4186.42,-5208.45,136.773,0.944081,300,10,0,1,0,1,0,0,0,0),
(147007002,4075,1,16,1216,1,1,'',0,0,4172.1,-5134.94,147.162,0.835805,300,10,0,1,0,1,0,0,0,0),
(147007003,4075,1,16,1216,1,1,'',0,0,4131.06,-5085,144.363,3.72472,300,10,0,1,0,1,0,0,0,0),
(147007004,4075,1,16,1216,1,1,'',0,0,4062.99,-5078.69,121.682,0.0683663,300,10,0,1,0,1,0,0,0,0),
(147007005,4075,1,16,1216,1,1,'',0,0,4034.74,-5055.64,125.396,5.7017,300,10,0,1,0,1,0,0,0,0),
(147007006,4075,1,16,1216,1,1,'',0,0,3987.87,-5053.15,136.976,3.36005,300,10,0,1,0,1,0,0,0,0),
(147007007,4075,1,16,1216,1,1,'',0,0,3972.37,-5070.56,136.124,0.965868,300,10,0,1,0,1,0,0,0,0),
(147007008,4075,1,16,1216,1,1,'',0,0,3963.02,-5032.81,137.305,0.720546,300,10,0,1,0,1,0,0,0,0),
(147007009,4075,1,16,1216,1,1,'',0,0,3945.8,-5053.29,137.535,0.048837,300,10,0,1,0,1,0,0,0,0),
(147007010,4075,1,16,1232,1,1,'',0,0,2528.64,-6771.06,102.705,0.22402,300,10,0,1,0,1,0,0,0,0),
(147007011,4075,1,16,1232,1,1,'',0,0,2503.32,-6768.1,100.203,4.19191,300,10,0,1,0,1,0,0,0,0),
(147007012,4075,1,16,1232,1,1,'',0,0,2582.31,-6829.79,117.935,6.18925,300,10,0,1,0,1,0,0,0,0),
(147007013,4075,1,16,1232,1,1,'',0,0,2524.29,-6812.52,108.352,2.03522,300,10,0,1,0,1,0,0,0,0),
(147007014,4075,1,16,1232,1,1,'',0,0,2457.13,-6865.45,106.057,0.197365,300,10,0,1,0,1,0,0,0,0),
(147007015,43708,1,16,4830,1,1,'',0,1,2941.93,-4997.47,166.16,0,120,0,0,1,0,0,0,0,0,0);
