-- Northern Barrens: a Horde Laborer at 15% health runs away with the flee emote ("%s attempts to run away in fear!"), as both
-- TDBs (review M3 on 2026_12_27_13). TDB 12.1 / 4.4.2 14718: 0 HEALTH_PCT 0-15 FLEE_FOR_ASSIST with emote (param1 1),
-- 1 aggro talk group 0 ("%s attempts to get help!"), 2 aggro CALL_FOR_HELP 30. Legion had flee without emote (id 0) plus its
-- own id 1 talking group 0 at 15%; now id 0 flees with the emote and Legion's id 1 goes.
-- Overwrites Legion smart_scripts 14718 id 0 action_param1 0 -> 1; removes 14718 id 1 (talk group 0 at 0-15%, not repeatable).
UPDATE `smart_scripts` SET `action_param1` = 1 WHERE `entryorguid` = 14718 AND `source_type` = 0 AND `id` = 0 AND `action_type` = 25;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 14718 AND `source_type` = 0 AND `id` = 1 AND `action_type` = 1;
