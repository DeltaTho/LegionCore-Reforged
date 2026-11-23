-- Badlands: Kalaran the Annihilator 46859 (The Wrath of a Dragonflight 27829 / 27894) walks a loop over the Dustbowl instead of
-- standing at his spawn point.
--
-- Legion (read 2026-11-22): his one spawn, guid 123912, stands at the sniffed point (-6732.09 -2707.58 241.79, = both TDBs) with
--   MovementType 0, no creature_addon row and no waypoint_data path 123912; template addon bytes2 1, auras NULL, no
--   creature_template_movement row (a ground walker). No SmartAI: his Flame Breath 51219 comes from the generic AI.
-- Sourced: "patrols around 32,43" (724945 2011-02-26 [+5]); "after a few minutes he'll free himself and carry on patrolling"
--   (IMissThottbot 2013-12-12 [+20]); "hard to find" (cutelilrikki 2012-01-17); Wowhead's 80 pins spread over 24-31 x 38-49.
--   Neither TDB nor UWOW has a path (all idle); no 7.x source either way (U-4).
-- Ours (MoP 2026_11_20_16, play-tested there): the 8-point loop over the pin cloud starting at the sniffed point, z from the
--   server's map files, each leg checked against the vmap models on MoP. Path id = the spawn's guid (Legion's convention: 8040
--   creature_addon rows have path_id = guid). The guid row repeats the template addon (bytes2 1, nothing else), since a guid row
--   replaces the template addon whole.
-- Not ported (MoP-only): ee7fe3c1's removal of LoA's own SmartAI death rows (Legion never had them; his death leaves the
--   companions alone already).
-- Legion rows overwritten: creature 123912 MovementType 0 -> 2 (position kept: already the sniffed point). creature_addon 123912
--   and waypoint_data 123912: none existed (inserted).

UPDATE `creature` SET `MovementType` = 2, `spawndist` = 0, `currentwaypoint` = 0 WHERE `guid` = 123912 AND `id` = 46859;

DELETE FROM `creature_addon` WHERE `guid` = 123912;
INSERT INTO `creature_addon` (`guid`, `path_id`, `mount`, `bytes1`, `bytes2`, `emote`, `auras`) VALUES
(123912, 123912, 0, 0, 1, 0, '');

DELETE FROM `waypoint_data` WHERE `id` = 123912;
INSERT INTO `waypoint_data` (`id`, `point`, `position_x`, `position_y`, `position_z`, `orientation`, `delay`, `delay_chance`, `move_type`, `speed`, `action`, `action_chance`, `entry`, `wpguid`) VALUES
(123912, 1, -6732.1, -2707.6, 241.7, 0, 0, 100, 0, 0, 0, 100, 0, 0),
(123912, 2, -6672.5, -2761.9, 242.8, 0, 0, 100, 0, 0, 0, 100, 0, 0),
(123912, 3, -6690.0, -2838.7, 242.4, 0, 0, 100, 0, 0, 0, 100, 0, 0),
(123912, 4, -6785.0, -2838.7, 241.9, 0, 0, 100, 0, 0, 0, 100, 0, 0),
(123912, 5, -6780.0, -2790.0, 242.2, 0, 0, 100, 0, 0, 0, 100, 0, 0),
(123912, 6, -6836.2, -2761.9, 241.7, 0, 0, 100, 0, 0, 0, 100, 0, 0),
(123912, 7, -6815.7, -2669.8, 241.9, 0, 0, 100, 0, 0, 0, 100, 0, 0),
(123912, 8, -6754.4, -2654.4, 241.1, 0, 0, 100, 0, 0, 0, 100, 0, 0);
