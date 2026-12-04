-- Durotar: Northwatch Scout (39317, Invaders in Our Home, 31 spawns) fights back when pulled from range.
-- Wrong in Legion: its 17-row "stand and shoot" SmartAI turns combat movement off on aggro, casts Shoot 6660 once, and then
-- relies on RANGE events (5-30 shoot, 30-80 walk in, 11-25 stop, 0-10 melee) to toggle movement. Pulled from a hunter's
-- max range the scout stays rooted and never answers (user report, 2026-12-04).
-- Fix: the TDB 12.1 rows (MoP mop_world has the same four): Shoot every 2.3-3.9 s with cast flag 64 (SMARTCAST_COMBAT_MOVE:
-- stand while the shot lands, chase when it fails on range or LOS; SmartScript.cpp SMART_ACTION_CAST) and Fan of Knives
-- 79584 within 10 yd every 15-22 s. TDB's two Stealth 58506 casts (respawn, evade) are left out: the template addon already
-- holds 58506 (2026_12_03_16). No guid rows on any 39317 spawn. Spells unchanged in 7.3.5 but for base points.
DELETE FROM `smart_scripts` WHERE `entryorguid` = 39317 AND `source_type` = 0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `action_type`, `action_param1`, `action_param2`, `target_type`, `comment`) VALUES
(39317, 0, 0, 0, 0, 0, 100, 0, 0, 0, 2300, 3900, 11, 6660, 64, 2, 'Northwatch Scout - In Combat - Cast Shoot (chase when out of range)'),
(39317, 0, 1, 0, 9, 0, 100, 0, 0, 10, 15000, 22000, 11, 79584, 0, 1, 'Northwatch Scout - Within 0-10 Range - Cast Fan of Knives');
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 39317 AND `ScriptName` = '';
