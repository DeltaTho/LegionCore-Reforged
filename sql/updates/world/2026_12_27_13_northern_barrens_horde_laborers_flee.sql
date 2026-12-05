-- Northern Barrens: Horde Laborers call for help when attacked and flee for help at 15% health.
-- Their SmartAI rows existed but never ran (AIName '', no ScriptName; plan ruling 12). Legion's rows, switched on:
-- 0 at 0-15% FLEE_FOR_ASSIST (once), 1 at 0-15% emote group 0 "%s attempts to get help!" (BT 6311, once), 2 on aggro
-- talk, 3 on aggro CALL_FOR_HELP 30 yd. Both TDBs have the same behaviour (flee 15%, aggro emote group 0, call for help).
-- Fix: id 2 talked group 1, which 14718 does not have (one group, 0); it now talks group 0 as both TDBs (on aggro the
-- laborer "attempts to get help" while it calls for help). Overwrites Legion smart_scripts 14718 id 2 action_param1 1 -> 0.
-- Spawns: 6, all zone 17; no guid SmartAI.
UPDATE `smart_scripts` SET `action_param1` = 0 WHERE `entryorguid` = 14718 AND `source_type` = 0 AND `id` = 2 AND `action_type` = 1;
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 14718 AND `ScriptName` = '';
