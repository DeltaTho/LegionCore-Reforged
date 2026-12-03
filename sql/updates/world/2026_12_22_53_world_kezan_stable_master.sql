-- Kezan: Beastblast Babblesnaff <Stable Master> stands at KTC HQ in every chapter (scope KP; MoP KP-10, adapted).
-- Beastblast Babblesnaff 68989 <Stable Master> stands at KTC HQ in every chapter: TDB 12.1 guid 251604 (-8385.02,1363.22,
-- 102.114, 3.00471), area 4765, PhaseGroup 558 = 378-384 -> mask 15 (every Legion Kezan state). Legion has the template but
-- no spawn on map 648, and the template is a plain vendor (npcflag 128, no gossip): TDB 12.1 has npcflag 4194433
-- (gossip|vendor|stable master) and creature_template_gossip 68989 -> menu 9821 (Legion's stable-master menu: stable,
-- browse goods, heal battle pets; 69 Legion stable masters use it). His Lost Isles copies (scope LS) share the template.
UPDATE `creature_template` SET `npcflag`=4194433, `gossip_menu_id`=9821 WHERE `entry`=68989;
DELETE FROM `creature` WHERE `guid`=146993000;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseMask`,`PhaseId`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`spawndist`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`,`npcflag`,`npcflag2`,`unit_flags`,`dynamicflags`,`AiID`,`MovementID`,`MeleeID`,`isActive`,`skipClone`,`personal_size`,`isTeemingSpawn`,`unit_flags3`) VALUES
(146993000,68989,648,4737,4765,1,15,'',0,0,-8385.02,1363.22,102.114,3.00471,120,0,0,1,0,0,0,0,0,0,0,0,0,0,0,0,0,0);
