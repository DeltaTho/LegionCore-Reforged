-- Hillsbrad Foothills: the four pairs of Dreadguards on Tarren Mill's roads walk up and down them side by side.
-- Tarren Mill road Dreadguards 47214: four pairs walk up and down their roads side by side (user report on MoP; TCPP's sniff import
-- tags exactly these pairs as moving; Wowhead pins on the routes). THE ROUTES ARE OURS (MoP 5.4.8 1e2560da), matched to Legion's
-- spawns by position: 130230/130231 (MoP 3120000/1), 130403/130404 (3120006/7), 130411/130412 (3120010/11), 130432/130433 (3120013/14).
-- Legion's formation offset is relative to the leader's direction of travel (CreatureGroup::LeaderMoveTo), with no point_1/point_2
-- mirroring as on MoP: the angles below put each partner where it stands at spawn on the first leg (checked against the spawns),
-- and it keeps that side of its leader as they walk, so it crosses to the leader's other side at each turn (ours, cosmetic).
UPDATE `creature` SET `MovementType`=2,`spawndist`=0 WHERE `id`=47214 AND `guid` IN (130230,130403,130411,130432);
UPDATE `creature` SET `MovementType`=0,`spawndist`=0 WHERE `id`=47214 AND `guid` IN (130231,130404,130412,130433);
DELETE FROM `creature_addon` WHERE `guid` IN (130230,130403,130411,130432);
INSERT INTO `creature_addon` (`guid`,`path_id`,`mount`,`bytes1`,`bytes2`,`emote`,`auras`) VALUES
(130230,1302300,0,0,257,0,'5301'),
(130403,1304030,0,0,257,0,'5301'),
(130411,1304110,0,0,257,0,'5301'),
(130432,1304320,0,0,257,0,'5301');
DELETE FROM `waypoint_data` WHERE `id` IN (1302300,1304030,1304110,1304320);
INSERT INTO `waypoint_data` (`id`,`point`,`position_x`,`position_y`,`position_z`,`orientation`,`delay`,`move_type`,`action`,`action_chance`,`wpguid`) VALUES
(1302300,1,14,-1026.75,56.02,0,0,0,0,100,0),
(1302300,2,24,-1026,56.54,0,4000,0,0,100,0),
(1302300,3,2.17,-1027.32,56.12,0,0,0,0,100,0),
(1302300,4,-16,-1031,54.47,0,4000,0,0,100,0),
(1302300,5,2.17,-1027.32,56.12,0,0,0,0,100,0),
(1304030,1,-113.7,-832.4,56.88,0,0,0,0,100,0),
(1304030,2,-120,-833.5,56.47,0,4000,0,0,100,0),
(1304030,3,-105.86,-831.22,57.37,0,0,0,0,100,0),
(1304030,4,-85,-833,57.14,0,4000,0,0,100,0),
(1304030,5,-105.86,-831.22,57.37,0,0,0,0,100,0),
(1304110,1,15,-835.6,57.85,0,0,0,0,100,0),
(1304110,2,22,-835,57.63,0,4000,0,0,100,0),
(1304110,3,10.7,-835.9,58.43,0,0,0,0,100,0),
(1304110,4,-10,-837.5,60.07,0,4000,0,0,100,0),
(1304110,5,10.7,-835.9,58.43,0,0,0,0,100,0),
(1304320,1,-49.4,-832.7,56.73,0,0,0,0,100,0),
(1304320,2,-51.5,-836.7,56.52,0,4000,0,0,100,0),
(1304320,3,-42,-822.8,57.19,0,0,0,0,100,0),
(1304320,4,-17.2,-802.6,58.75,0,4000,0,0,100,0),
(1304320,5,-42,-822.8,57.19,0,0,0,0,100,0),
(1304320,6,-47.31,-828.73,56.88,0,0,0,0,100,0);
DELETE FROM `creature_formations` WHERE `leaderGUID` IN (130230,130403,130411,130432) OR `memberGUID` IN (130230,130231,130403,130404,130411,130412,130432,130433);
INSERT INTO `creature_formations` (`leaderGUID`,`memberGUID`,`dist`,`angle`,`groupAI`) VALUES
(130230,130230,0,0,2),(130230,130231,3,270,2),
(130403,130403,0,0,2),(130403,130404,3,90,2),
(130411,130411,0,0,2),(130411,130412,3,270,2),
(130432,130432,0,0,2),(130432,130433,3,90,2);
