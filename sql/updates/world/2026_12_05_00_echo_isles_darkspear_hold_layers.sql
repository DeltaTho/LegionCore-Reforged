-- Echo Isles, Darkspear Hold: the Hold follows the story of the attack on Spitescale Cove, as both TDBs have it. From the
-- moment A Troll's Truest Companion (24622) is handed in until Breaking the Line (25035) is: Jornun, Zuni and fourteen
-- Darkspear Watchers on their bats gather by the Hold's entrance, Tortunga stands beside Jornun (the 25035 giver there) and
-- Vanira paces the entrance. Before and after that window: Tortunga stands by Vol'jin's hut, Vanira at her post, and after
-- 25035 Morakki is back at the Hold, walking his rounds. Legion had one layer with Tortunga by the hut, Jornun and Vanira
-- always, and no Zuni, Watchers, Hold Morakki or walking Vanira (templates 38931 / 39028 existed, unspawned).
-- Sourced (TDB 4.4.2 / 12.1.0): spell_area 73205 See Quest Invis 3 (type 9) in 4865/4866/4875 from 24622 rewarded (64) while
-- 25035 is not rewarded (none / complete / incomplete = 11), 73206 See Quest Invis 4 (type 4) in the same areas while the
-- player lacks 73205; window spawns carry Generic Quest Invisibility 3 (60921, type 9), the others Generic Quest Invisibility
-- 4 (65017, type 4); the TDB 12.1.0 spots, paths and the Watchers' bat mount and aura (template addon).
-- Legion spawns matched by entry and position: Tortunga 80875 = TDB 309031 (65017), Vanira 80871 = TDB 309035 (65017),
-- Jornun 80865 = TDB 309041. Jornun stands twice on one spot (TDB 251565 window / 309041 outside): Legion's 80865 takes the
-- window aura, so the 25035 ride (Jornun's gossip, 2026_12_03_98) stays with the existing spawn, and a new copy takes 65017.
-- The Hold's Morakki (38442, also the 25035 ender) is hidden while 25035 is in the log, so 25035 is still handed in at
-- Spitescale Cove. No quest loses its giver or ender: 25035 has the window Tortunga at the Hold and the unlayered one at
-- Spitescale Cove (81134); 24812-24814 keep the unlayered Morakki in the cavern (12924242).
-- Ours (as MoP e9571ab6): racemask 0 on 73205 / 73206 where the TDBs have 128 (troll): with 128 an orc or tauren would lose
-- the Hold's 25035 giver by Jornun and the ride (25035 would still be offered by the Tortunga at Spitescale Cove).
-- Overwrites creature 80865 orientation 0.244346 -> 0.83567 (TDB window Jornun 251565). New: creature_addon 80865 / 80871 / 80875 (their template addon columns plus the layer aura),
-- creature_template_addon 39028, spawns 146975710-146975728, paths 146975712 / 146975713.
DELETE FROM `spell_area` WHERE `spell` IN (73205, 73206) AND `area` IN (4865, 4866, 4875);
INSERT INTO `spell_area` (`spell`, `area`, `quest_start`, `quest_end`, `aura_spell`, `racemask`, `classmask`, `active_event`, `gender`, `autocast`, `quest_start_status`, `quest_end_status`) VALUES
(73205, 4865, 24622, 25035, 0, 0, 0, 0, 2, 1, 64, 11),
(73205, 4866, 24622, 25035, 0, 0, 0, 0, 2, 1, 64, 11),
(73205, 4875, 24622, 25035, 0, 0, 0, 0, 2, 1, 64, 11),
(73206, 4865, 0, 0, -73205, 0, 0, 0, 2, 1, 0, 0),
(73206, 4866, 0, 0, -73205, 0, 0, 0, 2, 1, 0, 0),
(73206, 4875, 0, 0, -73205, 0, 0, 0, 2, 1, 0, 0);

-- Darkspear Watchers: bat mount and the window aura on the template (TDB 12.1.0); 39028 has no other spawn
DELETE FROM `creature_template_addon` WHERE `entry` = 39028;
INSERT INTO `creature_template_addon` (`entry`, `path_id`, `mount`, `bytes1`, `bytes2`, `emote`, `auras`) VALUES
(39028, 0, 14341, 65536, 257, 0, '60921');

-- 146975710 Jornun outside the window (TDB 309041), 146975711 Tortunga by Jornun (251566), 146975712 Vanira pacing the
-- entrance (251568), 146975713 the Hold's Morakki (309061), 146975714 Zuni (251567), 146975715-728 Watchers (251551-251564)
DELETE FROM `creature` WHERE `guid` BETWEEN 146975710 AND 146975728;
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseMask`, `PhaseId`, `modelid`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `spawndist`, `MovementType`) VALUES
(146975710, 38989, 1, 6453, 4866, 1, 1, '', 0, 0, -1330.82, -5558.85, 21.4903, 0.244346, 120, 0, 0),
(146975711, 38440, 1, 6453, 4866, 1, 1, '', 0, 0, -1329.89, -5556.58, 21.5513, 4.27606, 120, 0, 0),
(146975712, 39027, 1, 6453, 4866, 1, 1, '', 0, 0, -1333.31, -5545.30, 21.0493, 1.79769, 120, 0, 2),
(146975713, 38442, 1, 6453, 4866, 1, 1, '', 0, 0, -1253.40, -5542.61, 19.1396, 0.0523599, 120, 0, 2),
(146975714, 38931, 1, 6453, 4866, 1, 1, '', 0, 0, -1327.42, -5557.94, 21.5484, 2.89215, 120, 0, 0),
(146975715, 39028, 1, 6453, 4866, 1, 1, '', 0, 0, -1294.65, -5565.74, 21.2298, 0.733038, 120, 0, 0),
(146975716, 39028, 1, 6453, 4866, 1, 1, '', 0, 0, -1267.93, -5552.05, 21.0118, 0.296706, 120, 0, 0),
(146975717, 39028, 1, 6453, 4866, 1, 1, '', 0, 0, -1273.12, -5553.08, 21.0282, 0.15708, 120, 0, 0),
(146975718, 39028, 1, 6453, 4866, 1, 1, '', 0, 0, -1270.18, -5556.09, 21.1444, 0.226893, 120, 0, 0),
(146975719, 39028, 1, 6453, 4866, 1, 1, '', 0, 0, -1342.30, -5538.68, 20.8185, 5.35816, 120, 0, 0),
(146975720, 39028, 1, 6453, 4866, 1, 1, '', 0, 0, -1271.61, -5545.94, 21.0730, 0.296706, 120, 0, 0),
(146975721, 39028, 1, 6453, 4866, 1, 1, '', 0, 0, -1273.22, -5549.73, 21.0091, 0.226893, 120, 0, 0),
(146975722, 39028, 1, 6453, 4866, 1, 1, '', 0, 0, -1268.31, -5547.90, 20.9454, 0.279253, 120, 0, 0),
(146975723, 39028, 1, 6453, 4866, 1, 1, '', 0, 0, -1318.17, -5527.40, 20.7720, 5.41052, 120, 0, 0),
(146975724, 39028, 1, 6453, 4866, 1, 1, '', 0, 0, -1324.20, -5533.59, 20.8512, 5.42797, 120, 0, 0),
(146975725, 39028, 1, 6453, 4866, 1, 1, '', 0, 0, -1321.04, -5530.47, 20.8207, 5.42797, 120, 0, 0),
(146975726, 39028, 1, 6453, 4866, 1, 1, '', 0, 0, -1337.07, -5538.21, 20.8242, 5.41052, 120, 0, 0),
(146975727, 39028, 1, 6453, 4866, 1, 1, '', 0, 0, -1331.46, -5537.67, 21.0295, 5.42797, 120, 0, 0),
(146975728, 39028, 1, 6453, 4866, 1, 1, '', 0, 0, -1327.35, -5536.04, 21.0684, 5.51524, 120, 0, 0);

-- layer auras by guid (a guid addon replaces the template addon wholesale: its columns are copied; the three window spawns
-- take the TDB 12.1.0 window addon bytes instead, VisFlags 1 / Sheath 1 / PvP 1 = 65536 / 257)
-- 80865 / 146975710 Jornun window / outside; 80875 / 146975711 Tortunga outside / window; 80871 / 146975712 Vanira
-- outside / window (pacing); 146975713 Morakki outside (walking); 146975714 Zuni window
DELETE FROM `creature_addon` WHERE `guid` IN (80865, 80871, 80875, 146975710, 146975711, 146975712, 146975713, 146975714);
INSERT INTO `creature_addon` (`guid`, `path_id`, `mount`, `bytes1`, `bytes2`, `emote`, `auras`) VALUES
(80865, 0, 0, 65536, 257, 0, '60921'),
(146975710, 0, 0, 65536, 1, 0, '65017'),
(80875, 0, 0, 0, 1, 0, '65017'),
(146975711, 0, 0, 65536, 257, 0, '60921'),
(80871, 0, 0, 65536, 257, 0, '65017'),
(146975712, 146975712, 0, 65536, 257, 0, '60921'),
(146975713, 146975713, 0, 0, 1, 0, '65017'),
(146975714, 0, 0, 65536, 257, 0, '60921');

-- Legion's Jornun 80865 stands as the TDB outside copy 309041 (0.244346); as the window copy he faces the TDB 251565 way
UPDATE `creature` SET `orientation` = 0.83567 WHERE `guid` = 80865 AND `id` = 38989;

-- paths: TDB 12.1.0 2013768 (Vanira) and 24724880 (Morakki), path id = spawn guid
DELETE FROM `waypoint_data` WHERE `id` IN (146975712, 146975713);
INSERT INTO `waypoint_data` (`id`, `point`, `position_x`, `position_y`, `position_z`, `orientation`, `delay`, `delay_chance`, `move_type`, `speed`, `action`, `action_chance`, `entry`, `wpguid`) VALUES
(146975712, 1, -1333.31, -5545.30, 21.0493, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(146975712, 2, -1333.31, -5545.30, 21.0493, 1.79769, 30000, 0, 0, 0, 0, 100, 0, 0),
(146975712, 3, -1317.90, -5539.20, 21.0698, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(146975712, 4, -1317.90, -5539.20, 21.0698, 2.19912, 0, 0, 0, 0, 0, 100, 0, 0),
(146975713, 1, -1253.40, -5542.61, 19.1396, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(146975713, 2, -1253.40, -5542.61, 19.1396, 0.0523599, 35000, 0, 0, 0, 0, 100, 0, 0),
(146975713, 3, -1277.46, -5553.07, 20.9892, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(146975713, 4, -1286.65, -5549.51, 20.9892, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(146975713, 5, -1290.42, -5537.61, 20.8642, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(146975713, 6, -1302.57, -5523.55, 20.0093, 0, 35000, 0, 0, 0, 0, 100, 0, 0),
(146975713, 7, -1286.48, -5550.00, 20.9892, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(146975713, 8, -1273.78, -5551.60, 20.9892, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(146975713, 9, -1261.03, -5544.90, 20.4103, 0, 0, 0, 0, 0, 0, 100, 0, 0);
