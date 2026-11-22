-- Swamp of Sorrows, Bogpaddle: the Fortune's Fist frigate has its gilblins (In With a Bang 27600), and the Splinterspear tower
-- grunt stops walking through the floors.
--
-- What was wrong in Legion [V world_legion]:
-- - The frigate had no creature at all: Gilblin Trespasser 45914 / Gilblin Slasher 45934 have templates and no spawn, so the
--   three goods (205826-205828) lay unguarded.
-- - Stonard Grunt 866 guid 88557 inside the Splinterspear tower wandered 7 yd (MovementType 1) through its floors.
-- What the player sees now: 11 gilblins standing on the frigate's three decks (respawn 120 s) who fight him for the goods; the
--   tower grunt standing at his post like the other two (88552, 88554).
-- Sourced: Wowhead comments 27600 2010-11-24 [+88] ("3 or so gilblins next to you" on landing), 2011-09-11 [+9], 2024-07-07
--   (Cataclysm Classic) fights on deck and at the return cannon; the tower grunts idle in both TDBs.
-- Ours: the gilblin positions (no TDB spawns the frigate: MoP's eleven after its de-duplication, LoA data), idle (a wander on a
--   three-deck ship walks them through the decks), 120 s respawn (Legion's value for the zone's mobs; MoP 300).
-- Legion rows overwritten (reason): creature 88557 MovementType 1 / spawndist 7 -> 0 / 0 (walks through the tower floors).
--   Nothing deleted outside this file's own guids (146970000-146970010, empty before).
-- Idempotent: absolute UPDATE, DELETE + INSERT.

DELETE FROM `creature` WHERE `guid` BETWEEN 146970000 AND 146970010;
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseMask`, `PhaseId`, `modelid`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `spawndist`, `currentwaypoint`, `curhealth`, `curmana`, `MovementType`) VALUES
(146970000, 45934, 0, 8, 5718, 1, 1, '', 0, 0,  -9994.17, -4553.86,  6.43326, 5.28835, 120, 0, 0, 1, 0, 0),
(146970001, 45914, 0, 8, 5718, 1, 1, '', 0, 0,  -9990.17, -4558.47, 17.1748,  4.29351, 120, 0, 0, 1, 0, 0),
(146970002, 45934, 0, 8, 5718, 1, 1, '', 0, 0,  -9970.73, -4554.85, 11.6938,  2.87979, 120, 0, 0, 1, 0, 0),
(146970003, 45914, 0, 8, 5718, 1, 1, '', 0, 0,  -9970.27, -4538.76, 11.7459,  5.11381, 120, 0, 0, 1, 0, 0),
(146970004, 45914, 0, 8, 5718, 1, 1, '', 0, 0,  -9953.39, -4538.55, 12.2599,  3.9619,  120, 0, 0, 1, 0, 0),
(146970005, 45914, 0, 8, 5718, 1, 1, '', 0, 0, -10004.7,  -4559.06,  6.42863, 1.64061, 120, 0, 0, 1, 0, 0),
(146970006, 45914, 0, 8, 5718, 1, 1, '', 0, 0,  -9975.07, -4541.85, -0.888697, 0.366519, 120, 0, 0, 1, 0, 0),
(146970007, 45934, 0, 8, 5718, 1, 1, '', 0, 0,  -9987.28, -4559.22, -0.888704, 0.506145, 120, 0, 0, 1, 0, 0),
(146970008, 45914, 0, 8, 5718, 1, 1, '', 0, 0,  -9961.92, -4536.51,  6.43356, 4.29351, 120, 0, 0, 1, 0, 0),
(146970009, 45914, 0, 8, 5718, 1, 1, '', 0, 0,  -9974.8,  -4546.38,  6.43326, 4.29351, 120, 0, 0, 1, 0, 0),
(146970010, 45914, 0, 8, 5718, 1, 1, '', 0, 0,  -9960.67, -4541.1,  -0.888703, 0.558505, 120, 0, 0, 1, 0, 0);

UPDATE `creature` SET `MovementType` = 0, `spawndist` = 0 WHERE `guid` = 88557 AND `id` = 866;
