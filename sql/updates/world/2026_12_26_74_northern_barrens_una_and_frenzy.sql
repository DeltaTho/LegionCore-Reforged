-- Northern Barrens, The Grol'dom Militia (13973) / Consumed by Hatred (899): Una Wolfclaw paces her hut on the sniffed path and
-- becomes enraged at 30 % health; Razormane Frenzies go into a frenzy at 30 %. Both run their own SmartAI rows, which UWOW left
-- dormant (AIName ''): until now the generic AI cast Enrage 8599 / Frenzy 3019 (creature_template_spell) on a timer at any health.
-- Rows switched on, unchanged: 34560 ids 0-1 (Enrage 8599 on self + emote group 0 "%s becomes enraged!", once per fight) and
-- 34545 ids 0-1 (Frenzy 3019 on self + emote group 0 "%s goes into a frenzy!", once per fight); no $n in either text.
-- Una's path: both TDBs (4.4.2 and 12.1: creature_addon 303734, path 24298720, 6 nodes, 6 s at each end). Legion had her
-- wander 7 yd in her hut. Overwrites creature 85780 MovementType 1 -> 2, spawndist 7 -> 0; her addon copies the template
-- addon (bytes1 0, bytes2 256, no aura) because a guid addon replaces it.
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` IN (34560, 34545) AND `ScriptName` = '';

UPDATE `creature` SET `MovementType` = 2, `spawndist` = 0 WHERE `guid` = 85780 AND `id` = 34560;
DELETE FROM `creature_addon` WHERE `guid` = 85780;
INSERT INTO `creature_addon` (`guid`, `path_id`, `mount`, `bytes1`, `bytes2`, `emote`, `auras`) VALUES
(85780, 857800, 0, 0, 256, 0, '');
DELETE FROM `waypoint_data` WHERE `id` = 857800;
INSERT INTO `waypoint_data` (`id`, `point`, `position_x`, `position_y`, `position_z`, `orientation`, `delay`, `delay_chance`, `move_type`, `speed`, `action`, `action_chance`, `entry`, `wpguid`) VALUES
(857800, 1, 238.021, -2899.69, 98.1011, 0, 6000, 0, 0, 0, 0, 100, 0, 0),
(857800, 2, 237.951, -2899.78, 98.3611, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(857800, 3, 234.776, -2901.86, 98.4251, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(857800, 4, 233.776, -2902.11, 98.4251, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(857800, 5, 233.514, -2902.14, 98.3966, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(857800, 6, 231.764, -2902.64, 98.3966, 0, 6000, 0, 0, 0, 0, 100, 0, 0);
