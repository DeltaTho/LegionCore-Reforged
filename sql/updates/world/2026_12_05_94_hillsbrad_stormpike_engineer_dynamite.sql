-- Hillsbrad Foothills, Alterac foothills: the Stormpike Engineer 49116 (20 spawns) had no AI, so it only meleed. Both retail TDBs
-- (12.1 VerifiedBuild 69497, 4.4.2) and MoP agree: in combat it throws Heavy Dynamite 32191 at its victim every 3.5-4.1 s (cast
-- flag 64 SMARTCAST_COMBAT_MOVE: stands and throws, closes in when out of range or sight), and flees at 15% health (4.4.2, MoP).
-- 32191 in 7.3.5: school damage 133-161 in 8 yd around the target plus trigger 34672, instant, range index 4, speed 14.
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 49116;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 49116 AND `source_type` = 0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `target_type`, `comment`) VALUES
(49116, 0, 0, 0, 0, 0, 100, 0, 0, 0, 3500, 4100, 11, 32191, 64, 0, 2, 'Stormpike Engineer - In Combat - Cast Heavy Dynamite'),
(49116, 0, 1, 0, 2, 0, 100, 1, 0, 15, 0, 0, 25, 0, 0, 0, 0, 'Stormpike Engineer - Between 0-15% Health - Flee For Assist');
