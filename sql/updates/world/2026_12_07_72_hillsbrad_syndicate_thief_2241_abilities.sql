-- Hillsbrad (old Alterac): Syndicate Thief 2241 had AIName 'SmartAI' but no smart_scripts rows, so it would fight melee
-- only. MoP (mop_world) gives it Disarm, Poison, Backstab within 0-5 yd and a flee for assistance at 15% health; ported as is.
-- Event 0 UPDATE_IC, 2 HEALTH_PCT, 9 RANGE, action 11 CAST, 25 FLEE_FOR_ASSIST (param1 = with emote), target 2 VICTIM,
-- 7 ACTION_INVOKER (unused by the flee), event flag 1 NOT_REPEATABLE and cast flag 0x20 AURA_NOT_PRESENT have the same
-- names and numbers in both cores. Disarm 6713, Poison 744 (stacks to 5, so the aura check stays) and Backstab 7159 exist
-- in 7.3.5, melee range, enemy target. No ScriptName, no guid scripts, no addon, no text.
-- Note: 2241 has no spawns in world_legion, mop_world or the Cataclysm/retail TDBs (only the pre-Cataclysm AzerothCore
-- camps near Tarren Mill / Alterac), nothing summons it, and its one quest 505 is deprecated and disabled. This only
-- matters if it is ever spawned.
DELETE FROM `smart_scripts` WHERE `entryorguid` = 2241 AND `source_type` = 0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(2241, 0, 0, 0, '', 0, 0, 100, 0, 2000, 12000, 36200, 46300, 0, 11, 6713, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Syndicate Thief - In Combat - Cast ''Disarm'''),
(2241, 0, 1, 0, '', 0, 0, 100, 0, 4800, 16600, 2000, 25200, 0, 11, 744, 32, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Syndicate Thief - In Combat - Cast ''Poison'''),
(2241, 0, 2, 0, '', 9, 0, 100, 0, 0, 5, 1800, 9800, 0, 11, 7159, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Syndicate Thief - Within 0-5 Range - Cast ''Backstab'''),
(2241, 0, 3, 0, '', 2, 0, 100, 1, 0, 15, 0, 0, 0, 25, 1, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Syndicate Thief - Between 0-15% Health - Flee For Assist');
