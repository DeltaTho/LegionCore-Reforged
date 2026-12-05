-- Kezan: Ace, Gobber and Izzy are at the KTC HQ party (Life of the Party 14113/14153).
-- Legion has the party entries 35207/35209/35210 (templates, gossip-hello emote SmartAI as TDB) but no spawn on any map,
-- so the homies were missing from the party. Spawns from TDB 12.1 (retail 379 -> Legion bit 2, aura 59073 in KTC HQ 4765;
-- position, orientation, Gobber's equipment 1, respawn 120); MoP has the same three spots. No gossip menu is set: TDB's
-- menus 10632-10634 name npc_text 14725-14727, which no source has (MoP "Missing npc_text"), so the templates stay at 0.
-- Removes no Legion row.
DELETE FROM `creature` WHERE `guid` BETWEEN 146995909 AND 146995911;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseMask`,`PhaseId`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`spawndist`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`,`npcflag`,`npcflag2`,`unit_flags`,`dynamicflags`,`AiID`,`MovementID`,`MeleeID`,`isActive`,`skipClone`,`personal_size`,`isTeemingSpawn`,`unit_flags3`) VALUES
(146995909,35207,648,4737,4765,1,2,'',0,0,-8451.6,1297.69,102.529,3.1765,120,0,0,1,0,0,0,0,0,0,0,0,0,0,0,0,0,0),
(146995910,35209,648,4737,4765,1,2,'',0,1,-8453.21,1295.81,102.485,1.39626,120,0,0,1,0,0,0,0,0,0,0,0,0,0,0,0,0,0),
(146995911,35210,648,4737,4765,1,2,'',0,0,-8454.5,1297.87,102.174,6.16101,120,0,0,1,0,0,0,0,0,0,0,0,0,0,0,0,0,0);
