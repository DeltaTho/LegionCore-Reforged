-- Arathi Highlands: the elemental exiles drift around their spots instead of standing still - Rumbling Exile 2592,
-- Burning Exile 2760, Cresting Exile 2761, Thundering Exile 2762.
--
-- Cause: all 56 spawns in world_legion are static (MovementType 0, spawndist 0), as in TDB 4.4.2 and TDB 12.1.
--
-- Sources (elementals, not a humanoid camp; no quest objective, giver, C++ or guid script, formation or SmartAI movement -
-- their SmartAI casts Hardened / Frost Armor / Rock Bash / Lightning Bolt / Shock, and 2760/2761 despawn when hit by their
-- Banish spell; conditions 31 only let Banish 4130/4131/4132 target them, which does not depend on where they stand):
--  - AzerothCore: every spawn wanders (2592 16/16, 2760 14/14, 2761 14/14, 2762 12/12; 3, 5 and 10 yd). Its spawns lie 2-6
--    yd from ours (median), so the match is per spawn.
--  - MoP: every spawn moves, mostly wander 3; 2761 has three MovementType 2 paths, 2760 one (4 nodes within 1 yd).
-- Change:
--  - Cresting Exiles 97203 and 97200 lie on MoP paths 160919 / 160753 (nodes 0.4 / 2.7 yd from the spawn) and walk them:
--    MoP's nodes walk one way and jump straight back; here the path returns over the same nodes, starts at the node after the
--    spawn spot, and nodes under 1.5 yd apart are merged. Path id = guid * 10; the entry has no template addon.
--  - Every other spawn wanders the distance of the nearest AzerothCore spawn of its entry (3 raised to 5; all within 25 yd).

UPDATE `creature` SET `MovementType`=1,`spawndist`=5 WHERE `id`=2592 AND `MovementType`=0 AND `guid` IN
(97518,97519,97520,97521,97533,97538,97539,97540,97545,97546,97547);
UPDATE `creature` SET `MovementType`=1,`spawndist`=10 WHERE `id`=2592 AND `MovementType`=0 AND `guid` IN
(97524,97534,97535,97536,97537);
UPDATE `creature` SET `MovementType`=1,`spawndist`=5 WHERE `id`=2760 AND `MovementType`=0 AND `guid` IN
(97881,97882,97885,97886,97887,97888,97925);
UPDATE `creature` SET `MovementType`=1,`spawndist`=10 WHERE `id`=2760 AND `MovementType`=0 AND `guid` IN
(97878,97879,97883,97884,97894,97924,97926);
UPDATE `creature` SET `MovementType`=1,`spawndist`=5 WHERE `id`=2761 AND `MovementType`=0 AND `guid` IN
(97199,97201,97202,97241,97242,97243);
UPDATE `creature` SET `MovementType`=1,`spawndist`=10 WHERE `id`=2761 AND `MovementType`=0 AND `guid` IN
(97198,97209,97239,97240,97244,97253);
-- 97203: MoP path 160919 (6 nodes), from the node after its spawn spot (MoP node 4)
UPDATE `creature` SET `MovementType`=2,`spawndist`=0 WHERE `guid`=97203 AND `id`=2761;
DELETE FROM `creature_addon` WHERE `guid`=97203;
INSERT INTO `creature_addon` (`guid`,`path_id`,`mount`,`bytes1`,`bytes2`,`emote`,`auras`) VALUES
(97203,972030,0,0,0,0,NULL);
DELETE FROM `waypoint_data` WHERE `id`=972030;
INSERT INTO `waypoint_data` (`id`,`point`,`position_x`,`position_y`,`position_z`,`orientation`,`delay`,`move_type`,`action`,`action_chance`) VALUES
(972030,1,-819.354,-3286.83,80.6553,0,0,0,0,100),
(972030,2,-813.078,-3283.73,81.2803,0,0,0,0,100),
(972030,3,-804.811,-3280.01,81.9053,0,0,0,0,100),
(972030,4,-813.078,-3283.73,81.2803,0,0,0,0,100),
(972030,5,-819.354,-3286.83,80.6553,0,0,0,0,100),
(972030,6,-820.877,-3287.58,80.5303,0,0,0,0,100);
-- 97200: MoP path 160753 (5 nodes), from the node after its spawn spot (MoP node 4)
UPDATE `creature` SET `MovementType`=2,`spawndist`=0 WHERE `guid`=97200 AND `id`=2761;
DELETE FROM `creature_addon` WHERE `guid`=97200;
INSERT INTO `creature_addon` (`guid`,`path_id`,`mount`,`bytes1`,`bytes2`,`emote`,`auras`) VALUES
(97200,972000,0,0,0,0,NULL);
DELETE FROM `waypoint_data` WHERE `id`=972000;
INSERT INTO `waypoint_data` (`id`,`point`,`position_x`,`position_y`,`position_z`,`orientation`,`delay`,`move_type`,`action`,`action_chance`) VALUES
(972000,1,-803.25,-3255.11,82.4181,0,0,0,0,100),
(972000,2,-812.957,-3252.71,81.6681,0,0,0,0,100),
(972000,3,-818.747,-3252.27,81.0431,0,0,0,0,100),
(972000,4,-812.957,-3252.71,81.6681,0,0,0,0,100);
UPDATE `creature` SET `MovementType`=1,`spawndist`=5 WHERE `id`=2762 AND `MovementType`=0 AND `guid` IN
(97384,97385,97404,97405);
UPDATE `creature` SET `MovementType`=1,`spawndist`=10 WHERE `id`=2762 AND `MovementType`=0 AND `guid` IN
(97383,97386,97388,97389,97402,97403,97406,97408);
