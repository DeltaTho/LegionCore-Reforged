-- The Forsaken Front (area 5387, zone 130): the camp around Godfrey's body and the camp after Rise, Godfrey
-- Legion had the sniffed base camp (Dark Rangers, Dreadguards, catapults, abominations, apothecaries: TDB 12.1.0 and the
-- Cataclysm Classic database, phase 0) plus, all at once: Lady Sylvanas Windrunner 45525 twice (one on the very spot of the
-- Sylvanas after Rise, Godfrey, 45617, one placed by hand at the camp's entrance), Sylvanas 45617, Daschla 45626, Cromush
-- 45631 and 24 Orc Sea Dogs 46057 placed by hand. Godfrey's body, Walden, Ashbury, the val'kyr, Torok and Hatchet were missing,
-- so The Great Escape ended at a camp with no body to raise and players saw both Sylvanases.
-- The base camp stays as the sniff has it, in no phase (MoP 986_27 phased it away because it also ported the two army
-- layers that stand on its spots; those armies are not ported here). The named NPCs come from the MoP data (MoP 986_27's
-- phases 284/278 and 986_78's 191), without the "Apply Quest Invis Zone N" template auras MoP carried (Legion's templates
-- have none, so the detections of MoP 986_61/986_63 are not needed). Phase.db2 ids; which stage uses which is ours:
--   284 "The Forsaken Front"  Sylvanas 45525, Godfrey's, Walden's and Ashbury's bodies, Agatha, Daschla, Arthura, Cromush 45593,
--                             Torok and Hatchet: The Great Escape taken, completed or rewarded and Rise, Godfrey not taken
--                             (they make way for the player's own actors while Rise, Godfrey is in progress)
--   277 "The Forsaken Front"  the army that came with the escape (here Legion's 24 Orc Sea Dogs): from The Great Escape taken
--   278 "The Forsaken Front"  Sylvanas 45617, Daschla 45626, Cromush 45631, Agatha, Arthura, Torok, Hatchet: from Rise, Godfrey
--                             completed (the Orc Sea Dogs stay: they carry 277 and 278)
--   191 "Quest Zone-Specific 16"  the risen Godfrey, Walden and Ashbury: from Rise, Godfrey completed until Taking the
--                             Battlefront is rewarded, when they go with the player (scope E's companions)
-- All four definitions use flags 16, as Legion's own rows. Spawns in no phase (the base camp) stay visible in every stage.
-- Removes Legion's second Sylvanas 45525 at the camp's entrance (guid 4552500, placed by hand, in neither world database
-- nor MoP): with the camp phased she would be a second giver of Rise, Godfrey beside the one by the body.

DELETE FROM `phase_definitions` WHERE `zoneId`=130 AND `entry` BETWEEN 50 AND 53;
INSERT INTO `phase_definitions` (`zoneId`, `entry`, `phasemask`, `phaseId`, `PreloadMapID`, `VisibleMapID`, `UiWorldMapAreaID`, `flags`, `comment`) VALUES
(130, 50, 0, '284', 0, 0, 0, 16, 'The Forsaken Front - Sylvanas and Godfrey''s body before Rise, Godfrey'),
(130, 51, 0, '277', 0, 0, 0, 16, 'The Forsaken Front - the army from The Great Escape on'),
(130, 52, 0, '278', 0, 0, 0, 16, 'The Forsaken Front - camp after Rise, Godfrey'),
(130, 53, 0, '191', 0, 0, 0, 16, 'The Forsaken Front - risen Godfrey, Walden and Ashbury before they go with the player');

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=23 AND `SourceGroup`=130 AND `SourceEntry` BETWEEN 50 AND 53;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(23, 130, 50, 0, 0, 9, 0, 27438, 0, 0, 0, 0, '', 'The Forsaken Front - phase 284: The Great Escape in progress'),
(23, 130, 50, 0, 0, 14, 0, 27472, 0, 0, 0, 0, '', 'The Forsaken Front - phase 284: and Rise, Godfrey not taken'),
(23, 130, 50, 0, 1, 28, 0, 27438, 0, 0, 0, 0, '', 'The Forsaken Front - phase 284: The Great Escape complete'),
(23, 130, 50, 0, 1, 14, 0, 27472, 0, 0, 0, 0, '', 'The Forsaken Front - phase 284: and Rise, Godfrey not taken'),
(23, 130, 50, 0, 2, 8, 0, 27438, 0, 0, 0, 0, '', 'The Forsaken Front - phase 284: The Great Escape rewarded'),
(23, 130, 50, 0, 2, 14, 0, 27472, 0, 0, 0, 0, '', 'The Forsaken Front - phase 284: and Rise, Godfrey not taken'),
(23, 130, 51, 0, 0, 9, 0, 27438, 0, 0, 0, 0, '', 'The Forsaken Front - phase 277 while The Great Escape is in progress'),
(23, 130, 51, 0, 1, 28, 0, 27438, 0, 0, 0, 0, '', 'The Forsaken Front - phase 277 while The Great Escape is complete'),
(23, 130, 51, 0, 2, 8, 0, 27438, 0, 0, 0, 0, '', 'The Forsaken Front - phase 277 once The Great Escape is rewarded'),
(23, 130, 52, 0, 0, 28, 0, 27472, 0, 0, 0, 0, '', 'The Forsaken Front - phase 278 while Rise, Godfrey is complete'),
(23, 130, 52, 0, 1, 8, 0, 27472, 0, 0, 0, 0, '', 'The Forsaken Front - phase 278 once Rise, Godfrey is rewarded'),
(23, 130, 53, 0, 0, 28, 0, 27472, 0, 0, 0, 0, '', 'The Forsaken Front - phase 191 while Rise, Godfrey is complete'),
(23, 130, 53, 0, 1, 8, 0, 27472, 0, 0, 0, 0, '', 'The Forsaken Front - phase 191: Rise, Godfrey rewarded'),
(23, 130, 53, 0, 1, 14, 0, 27542, 0, 0, 0, 0, '', 'The Forsaken Front - phase 191: and Taking the Battlefront not taken'),
(23, 130, 53, 0, 2, 8, 0, 27472, 0, 0, 0, 0, '', 'The Forsaken Front - phase 191: Rise, Godfrey rewarded'),
(23, 130, 53, 0, 2, 9, 0, 27542, 0, 0, 0, 0, '', 'The Forsaken Front - phase 191: and Taking the Battlefront in progress'),
(23, 130, 53, 0, 3, 8, 0, 27472, 0, 0, 0, 0, '', 'The Forsaken Front - phase 191: Rise, Godfrey rewarded'),
(23, 130, 53, 0, 3, 28, 0, 27542, 0, 0, 0, 0, '', 'The Forsaken Front - phase 191: and Taking the Battlefront complete');

-- Legion's own spawns take the phase of their stage (matched by entry and position)
-- Lady Sylvanas Windrunner who ends The Great Escape and gives Rise, Godfrey stood on the very spot of the Sylvanas after Rise,
-- Godfrey (45617, -153,1270); she now stands by Godfrey's body, where her own actor of Rise, Godfrey appears (Summon Sylvanas
-- 85150's destination, MoP's spawn)
UPDATE `creature` SET `PhaseId`='284', `position_x`=-182.658, `position_y`=1275.42, `position_z`=46.5371, `orientation`=3.12414 WHERE `guid`=250336 AND `id`=45525;
UPDATE `creature` SET `PhaseId`='278' WHERE `guid`=145798 AND `id`=45617; -- Lady Sylvanas Windrunner after Rise, Godfrey
UPDATE `creature` SET `PhaseId`='278' WHERE `guid`=250338 AND `id`=45626; -- Daschla (Unyielding Servitors, scope D)
UPDATE `creature` SET `PhaseId`='278' WHERE `guid`=250337 AND `id`=45631; -- High Warlord Cromush after Rise, Godfrey
UPDATE `creature` SET `PhaseId`='277 278' WHERE `guid` BETWEEN 4605716 AND 4605739 AND `id`=46057; -- Orc Sea Dogs
DELETE FROM `creature_addon` WHERE `guid`=4552500;
DELETE FROM `creature` WHERE `guid`=4552500 AND `id`=45525;
-- Cromush around Godfrey's body also takes Korok's Second Head (retail npcflag 2; Legion already lists him as an ender of
-- Korok the Colossus, MoP 986_44, but had neither the flag nor a spawn)
UPDATE `creature_template` SET `npcflag`=`npcflag`|2 WHERE `entry`=45593;

-- Forsaken Front named NPCs: 16 spawns, guids 146976346-146976361
DELETE FROM `creature_addon` WHERE `guid` BETWEEN 146976346 AND 146976361;
DELETE FROM `waypoint_data` WHERE `id` BETWEEN 146976346 AND 146976361;
DELETE FROM `creature` WHERE `guid` BETWEEN 146976346 AND 146976361;
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseMask`, `PhaseId`, `modelid`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `spawndist`, `MovementType`) VALUES
(146976346, 45576, 0, 130, 5387, 1, 1, '284', 0, 0, -198.5870, 1275.1900, 40.0797, 0.0000, 300, 0, 0),
(146976347, 45577, 0, 130, 5387, 1, 1, '284', 0, 0, -198.3260, 1271.9600, 40.9007, 0.8203, 300, 0, 0),
(146976348, 45578, 0, 130, 5387, 1, 1, '284', 0, 0, -197.3980, 1279.1800, 39.6435, 5.2011, 300, 0, 0),
(146976349, 45583, 0, 130, 5387, 1, 1, '284', 0, 0, -193.2880, 1282.3700, 42.8246, 3.8397, 300, 0, 0),
(146976350, 45584, 0, 130, 5387, 1, 1, '284', 0, 0, -194.3510, 1269.2300, 45.1189, 2.1991, 300, 0, 0),
(146976351, 45585, 0, 130, 5387, 1, 1, '284', 0, 0, -203.3060, 1275.5400, 43.1806, 6.1959, 300, 0, 0),
(146976352, 45593, 0, 130, 5387, 1, 1, '284', 0, 1, -180.2000, 1280.6000, 45.9175, 3.1241, 300, 0, 0),
(146976353, 45598, 0, 130, 5387, 1, 1, '284', 0, 1, -228.9130, 1339.7400, 37.4052, 1.6755, 300, 0, 0),
(146976354, 45599, 0, 130, 5387, 1, 1, '284', 0, 0, -233.5940, 1342.4500, 37.7244, 6.2491, 300, 0, 0),
(146976355, 45622, 0, 130, 5387, 1, 1, '191', 0, 0, -165.7360, 1270.1100, 49.3052, 0.1920, 300, 0, 0),
(146976356, 45623, 0, 130, 5387, 1, 1, '191', 0, 0, -166.8250, 1271.9000, 48.9649, 0.1571, 300, 0, 0),
(146976357, 45624, 0, 130, 5387, 1, 1, '191', 0, 0, -167.1270, 1268.2700, 49.4687, 0.2443, 300, 0, 0),
(146976358, 45625, 0, 130, 5387, 1, 1, '278', 0, 0, -151.3060, 1277.5200, 53.8505, 3.2289, 300, 0, 0),
(146976359, 45627, 0, 130, 5387, 1, 1, '278', 0, 0, -152.0690, 1263.5200, 55.4892, 2.9322, 300, 0, 0),
(146976360, 45633, 0, 130, 5387, 1, 1, '278', 0, 1, -228.9130, 1339.7400, 37.4052, 1.6755, 300, 0, 0),
(146976361, 45634, 0, 130, 5387, 1, 1, '278', 0, 0, -229.9640, 1342.3300, 37.3722, 6.2491, 300, 0, 0);
INSERT INTO `creature_addon` (`guid`, `path_id`, `mount`, `bytes1`, `bytes2`, `emote`, `auras`) VALUES
(146976346, 0, 0, 0, 1, 0, '29266'),
(146976347, 0, 0, 0, 1, 0, '29266'),
(146976348, 0, 0, 0, 1, 0, '29266'),
(146976349, 0, 0, 33554432, 1, 0, ''),
(146976350, 0, 0, 33554432, 1, 0, ''),
(146976351, 0, 0, 33554432, 1, 0, ''),
(146976358, 0, 0, 33554432, 1, 0, ''),
(146976359, 0, 0, 33554432, 1, 0, '');
