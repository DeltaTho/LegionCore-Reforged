-- Deathknell: The Shadow Grave - Darnell comes to show the way into the Shadow Grave
-- Wowhead (quest 28608): "Here, Darnell will join you. He knows the way." Both TDBs (4.4.2 and 12.1.0): Undertaker Mordo
-- (1568) on accepting The Shadow Grave makes the player cast Summon Darnell (91576 -> 49141, same effect in 7.3.5);
-- Darnell greets the player, walks path 393129 down into the grave, searches, says where the supplies are, walks back up and
-- despawns. Legion had the template 49141 with no AI and one of his lines, and Mordo had no AI: no Darnell came.
-- Not needed for credit (the two supplies are gameobjects 207255/207256): a guide and his lines only.
-- Translation: TDB smart rows as they are (event 54 JUST_SUMMONED, 40 WAYPOINT_REACHED (pointId, pathId), action 80
-- CALL_TIMED_ACTIONLIST, 53 WP_START (run, path, repeat, quest, despawn, react), 54 WP_PAUSE, 1 TALK, 41 FORCE_DESPAWN,
-- 85 INVOKER_CAST; targets 1 SELF, 7 ACTION_INVOKER, 23 OWNER_OR_SUMMONER: same numbers and parameters in Legion's
-- SmartScriptMgr.h). The path is TDB's waypoint_path_node 393129 under Legion's key 4914100 (free).
-- Checked in Legion's code: SmartAI waypoints are numbered from 1 (SmartWaypointMgr::LoadFromDB expects point 1 first,
-- SmartAI::GetNextWayPoint starts at mCurrentWPID 1) and WAYPOINT_REACHED passes the table's pointid, as TDB's path nodes 1-17, so
-- the TDB point ids stand. The summon (SummonProperties 2919: Guardian through Spell::SummonGuardian, personal) is told to follow
-- only while its movement is idle; SmartAI::StartPath (4 s later, from the action list) replaces that with MovePoint, and
-- nothing re-issues the follow (no guardian follow in TempSummon/Unit updates), so he walks the path. WP_START's react state 0 =
-- passive; WP_PAUSE from an action list is a forced pause that resumes on the same point (SmartAI::PausePath/ResumePath).
-- Not sourced, as TDB: Summon Darnell's dummy aura (infinite) stays on the player; nothing uses it.

UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` IN (1568, 49141) AND `ScriptName` = '';

-- Mordo: on accepting The Shadow Grave the player summons Darnell (TDB 1568 id 0). Mordo had no smart_scripts rows.
DELETE FROM `smart_scripts` WHERE `entryorguid` = 1568 AND `source_type` = 0 AND `id` = 0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(1568, 0, 0, 0, '', 19, 0, 100, 0, 28608, 0, 0, 0, 0, 85, 91576, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Undertaker Mordo - On Quest Accept The Shadow Grave - Invoker Cast Summon Darnell');

-- Darnell (guide): TDB 49141 ids 0-6 and action lists 4914100-4914104. Legion had no rows for these keys.
DELETE FROM `smart_scripts` WHERE `entryorguid` = 49141 AND `source_type` = 0;
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (4914100, 4914101, 4914102, 4914103, 4914104) AND `source_type` = 9;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(49141, 0, 0, 0, '', 54, 0, 100, 0, 0, 0, 0, 0, 0, 80, 4914100, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Darnell - Just Summoned - Run Script'),
(49141, 0, 1, 0, '', 40, 0, 100, 0, 4, 0, 0, 0, 0, 80, 4914101, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Darnell - Waypoint 4 Reached - Run Script'),
(49141, 0, 2, 0, '', 40, 0, 100, 0, 8, 0, 0, 0, 0, 80, 4914102, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Darnell - Waypoint 8 Reached - Run Script'),
(49141, 0, 3, 0, '', 40, 0, 100, 0, 9, 0, 0, 0, 0, 80, 4914103, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Darnell - Waypoint 9 Reached - Run Script'),
(49141, 0, 4, 0, '', 40, 0, 100, 0, 10, 0, 0, 0, 0, 80, 4914104, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Darnell - Waypoint 10 Reached - Run Script'),
(49141, 0, 5, 0, '', 40, 0, 100, 0, 13, 0, 0, 0, 0, 1, 10, 0, 0, 0, 0, 0, 23, 0, 0, 0, 0, 0, 0, 0, 0, 'Darnell - Waypoint 13 Reached - Say Line 10'),
(49141, 0, 6, 0, '', 40, 0, 100, 0, 17, 0, 0, 0, 0, 41, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Darnell - Waypoint 17 Reached - Despawn'),
(4914100, 9, 0, 0, '', 0, 0, 100, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 23, 0, 0, 0, 0, 0, 0, 0, 0, 'Darnell - Script - Say Line 0'),
(4914100, 9, 1, 0, '', 0, 0, 100, 0, 4000, 4000, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 23, 0, 0, 0, 0, 0, 0, 0, 0, 'Darnell - Script - Say Line 1'),
(4914100, 9, 2, 0, '', 0, 0, 100, 0, 0, 0, 0, 0, 0, 53, 1, 4914100, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Darnell - Script - Start Waypoint'),
(4914101, 9, 0, 0, '', 0, 0, 100, 0, 0, 0, 0, 0, 0, 1, 2, 0, 0, 0, 0, 0, 23, 0, 0, 0, 0, 0, 0, 0, 0, 'Darnell - Script - Say Line 2'),
(4914102, 9, 0, 0, '', 0, 0, 100, 0, 0, 0, 0, 0, 0, 54, 4000, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Darnell - Script - Pause Waypoint'),
(4914102, 9, 1, 0, '', 0, 0, 100, 0, 0, 0, 0, 0, 0, 1, 3, 0, 0, 0, 0, 0, 23, 0, 0, 0, 0, 0, 0, 0, 0, 'Darnell - Script - Say Line 3'),
(4914103, 9, 0, 0, '', 0, 0, 100, 0, 0, 0, 0, 0, 0, 54, 6000, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Darnell - Script - Pause Waypoint'),
(4914103, 9, 1, 0, '', 0, 0, 100, 0, 0, 0, 0, 0, 0, 1, 4, 0, 0, 0, 0, 0, 23, 0, 0, 0, 0, 0, 0, 0, 0, 'Darnell - Script - Say Line 4'),
(4914103, 9, 2, 0, '', 0, 0, 100, 0, 0, 0, 0, 0, 0, 1, 5, 0, 0, 0, 0, 0, 23, 0, 0, 0, 0, 0, 0, 0, 0, 'Darnell - Script - Say Line 5'),
(4914103, 9, 3, 0, '', 0, 0, 100, 0, 3000, 3000, 0, 0, 0, 1, 6, 0, 0, 0, 0, 0, 23, 0, 0, 0, 0, 0, 0, 0, 0, 'Darnell - Script - Say Line 6'),
(4914103, 9, 4, 0, '', 0, 0, 100, 0, 4000, 4000, 0, 0, 0, 1, 7, 0, 0, 0, 0, 0, 23, 0, 0, 0, 0, 0, 0, 0, 0, 'Darnell - Script - Say Line 7'),
(4914104, 9, 0, 0, '', 0, 0, 100, 0, 0, 0, 0, 0, 0, 54, 10000, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Darnell - Script - Pause Waypoint'),
(4914104, 9, 1, 0, '', 0, 0, 100, 0, 0, 0, 0, 0, 0, 1, 8, 0, 0, 0, 0, 0, 23, 0, 0, 0, 0, 0, 0, 0, 0, 'Darnell - Script - Say Line 8'),
(4914104, 9, 2, 0, '', 0, 0, 100, 0, 4000, 4000, 0, 0, 0, 1, 9, 0, 0, 0, 0, 0, 23, 0, 0, 0, 0, 0, 0, 0, 0, 'Darnell - Script - Say Line 9');

-- His lines (TDB creature_text 49141 groups 0-10, BroadcastTextIDs 49295-49305). Replaces Legion's only row (group 0
-- "No, not over here.", BroadcastTextID 49300, which TDB has as group 6 and nothing used); no creature_text_locale rows exist.
DELETE FROM `creature_text` WHERE `CreatureID` = 49141;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextID`, `MinTimer`, `MaxTimer`, `SpellID`, `comment`) VALUES
(49141, 0, 0, 'Greetings, $n.', 12, 0, 100, 0, 0, 0, 49305, 0, 0, 0, 'Darnell'),
(49141, 1, 0, 'The Shadow Grave is this way.  Follow me, $n.', 12, 0, 100, 1, 0, 0, 49295, 0, 0, 0, 'Darnell'),
(49141, 2, 0, 'This way!', 12, 0, 100, 1, 0, 0, 49296, 0, 0, 0, 'Darnell'),
(49141, 3, 0, 'Now, where could those supplies be?', 12, 0, 100, 1, 0, 0, 49297, 0, 0, 0, 'Darnell'),
(49141, 4, 0, 'Maybe they''re over here?', 12, 0, 100, 1, 0, 0, 49298, 0, 0, 0, 'Darnell'),
(49141, 5, 0, 'Hmm...', 12, 0, 100, 1, 0, 0, 49299, 0, 0, 0, 'Darnell'),
(49141, 6, 0, 'No, not over here.', 12, 0, 100, 1, 0, 0, 49300, 0, 0, 0, 'Darnell'),
(49141, 7, 0, 'Hey, give me a hand, $n!  I can''t find the supplies that Mordo needed!', 12, 0, 100, 1, 0, 0, 49301, 0, 0, 0, 'Darnell'),
(49141, 8, 0, 'Let''s see now... where could they be...', 12, 0, 100, 1, 0, 0, 49302, 0, 0, 0, 'Darnell'),
(49141, 9, 0, 'Nice work!  You''ve found them.  Let''s bring these back to Mordo.', 12, 0, 100, 1, 0, 0, 49303, 0, 0, 0, 'Darnell'),
(49141, 10, 0, 'I saw someone up there whose jaw fell off.  I wonder if Mordo can fix him up?', 12, 0, 100, 1, 0, 0, 49304, 0, 0, 0, 'Darnell');

-- Path into the Shadow Grave and back (TDB waypoint_path_node 393129).
DELETE FROM `waypoints` WHERE `entry` = 4914100;
INSERT INTO `waypoints` (`entry`, `pointid`, `position_x`, `position_y`, `position_z`, `point_comment`) VALUES
(4914100, 1, 1683.08, 1669.58, 135.688, 'Darnell - The Shadow Grave'),
(4914100, 2, 1673.48, 1663.25, 138.565, NULL),
(4914100, 3, 1663.54, 1662.79, 141.851, NULL),
(4914100, 4, 1644.77, 1663.09, 132.478, NULL),
(4914100, 5, 1642.88, 1668.08, 131.366, NULL),
(4914100, 6, 1642.61, 1675.93, 126.932, NULL),
(4914100, 7, 1646.88, 1677.48, 126.52, NULL),
(4914100, 8, 1657.31, 1677.94, 120.712, NULL),
(4914100, 9, 1664.17, 1662.72, 120.719, NULL),
(4914100, 10, 1657.31, 1677.94, 120.772, NULL),
(4914100, 11, 1646.88, 1677.48, 126.52, NULL),
(4914100, 12, 1642.61, 1675.93, 126.932, NULL),
(4914100, 13, 1642.88, 1668.08, 131.366, NULL),
(4914100, 14, 1644.77, 1663.09, 132.478, NULL),
(4914100, 15, 1663.54, 1662.79, 141.851, NULL),
(4914100, 16, 1673.48, 1663.25, 138.565, NULL),
(4914100, 17, 1683.08, 1669.58, 135.688, NULL);
