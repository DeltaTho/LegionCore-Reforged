-- Mulgore, 20441 Rite of Vision: after drinking the Water of Vision at Bloodhoof's tribal fire the player becomes the Wolf Spirit
-- and is carried on rails, fast, east across the plains to Camp Sungraze and set down beside Una Wildmane (the quest is already
-- complete: the drink gives the credit). Before: Legion's Wolf Spirit had VehicleId 227 (the Tamed Jormungar's player-driven
-- vehicle: seat 2227 CAN_CONTROL | CAN_ENTER_OR_EXIT), no AI and an infinite summon: the player drove a level-1 Horde wolf himself
-- (8 yd/s, attackable by every hostile on the way), and each wolf he left stayed in the world for good.
-- Sourced: Wowhead 20441 comment 2010-07-06 [+13] "you now become the vision and take wolf form to travel to ... Camp Sungraze"
-- with reply [+7] "the vision actually runs somewhat fast"; wiki "Completing the quest will transport you to Camp Sungraze".
-- Neither TDB has a vehicle, AI or path for 36834 (both VehicleId 0), so the ride itself is MoP's data (LoA repack path, MoP fix
-- for the leap), ported here: vehicle 552 (seat 6486: hidden, unselectable passenger, no control, no exit), unit_flags
-- NOT_SELECTABLE | IMMUNE_TO_NPC (MoP's; hostiles leave the wolf alone), speed_run 2.5 (MoP's; ~17.5 yd/s, ~90 s), path 36834
-- (3 points) - leap across the lake east of Bloodhoof (JUMP_TO_POS 25/25 to -1974.44,-460.366,-8.1413) - 6 s later path 3683401
-- (34 points) to Una; at its end all auras go (the rider is set down) and the wolf despawns.
-- Failsafe (ours, Legion): 180 s after the summon (the ride takes about 90 s: 1424 yd at 17.5 yd/s plus the 2 s start, the
-- leap and its 6 s) a wolf still running sets its rider down and despawns, so a ride whose movement never ends cannot keep the
-- player on the no-exit seat. UPDATE_OOC once (NOT_REPEATABLE), not FORCE_DESPAWN with a delay: WP_START's SetDespawnTime(0)
-- would cancel that (SmartAI.cpp ~962).
-- DEPENDS on the Legion core fix of SMART_ACTION_JUMP_TO_POS (SmartScript.cpp passes five floats to MotionMaster::MoveJump, which
-- binds to MoveJump(Position(x), speedXY = y, speedZ = z, ...): with y < 0 nothing jumps). Without it the wolf stands 6 s at
-- point 3 and then runs path 3683401 from there, across or around the lake (pathfinding).
-- Legion rows replaced: creature_template 36834 VehicleId 227, unit_flags 0, speed_run 1.14286, AIName '' (no rows, paths or
-- texts existed). Idempotent.
UPDATE `creature_template` SET `VehicleId` = 552, `unit_flags` = 33554944, `speed_run` = 2.5, `AIName` = 'SmartAI' WHERE `entry` = 36834;

DELETE FROM `waypoints` WHERE `entry` IN (36834, 3683401);
INSERT INTO `waypoints` (`entry`, `pointid`, `position_x`, `position_y`, `position_z`, `point_comment`) VALUES
(36834, 1, -2165.82, -453.391, -6.30818, 'Wolf Spirit - Rite of Vision, to the lake'),
(36834, 2, -2123.2, -463.33, -9.00546, 'Wolf Spirit - Rite of Vision, to the lake'),
(36834, 3, -2095.32, -463.752, -9.06677, 'Wolf Spirit - Rite of Vision, to the lake'),
(3683401,1,-1926.57,-467.439,-6.96958,'Wolf Spirit - Rite of Vision, after the leap'),
(3683401,2,-1883.69,-469.655,-7.57699,'Wolf Spirit - Rite of Vision, after the leap'),
(3683401,3,-1834.27,-474.585,-3.4593,'Wolf Spirit - Rite of Vision, after the leap'),
(3683401,4,-1799.2,-482.113,-1.46407,'Wolf Spirit - Rite of Vision, after the leap'),
(3683401,5,-1763.01,-495.903,-9.01428,'Wolf Spirit - Rite of Vision, after the leap'),
(3683401,6,-1724.07,-513.012,-12.6481,'Wolf Spirit - Rite of Vision, after the leap'),
(3683401,7,-1684.8,-527.991,-18.0926,'Wolf Spirit - Rite of Vision, after the leap'),
(3683401,8,-1641.83,-540.264,-30.8554,'Wolf Spirit - Rite of Vision, after the leap'),
(3683401,9,-1601.83,-547.174,-45.7973,'Wolf Spirit - Rite of Vision, after the leap'),
(3683401,10,-1570.57,-553.269,-49.929,'Wolf Spirit - Rite of Vision, after the leap'),
(3683401,11,-1527.8,-559.512,-56.0819,'Wolf Spirit - Rite of Vision, after the leap'),
(3683401,12,-1493.84,-563.026,-56.1672,'Wolf Spirit - Rite of Vision, after the leap'),
(3683401,13,-1446.93,-578.818,-58.4184,'Wolf Spirit - Rite of Vision, after the leap'),
(3683401,14,-1412.99,-595.302,-55.1982,'Wolf Spirit - Rite of Vision, after the leap'),
(3683401,15,-1365.9,-609.021,-60.0143,'Wolf Spirit - Rite of Vision, after the leap'),
(3683401,16,-1324.53,-620.549,-59.1654,'Wolf Spirit - Rite of Vision, after the leap'),
(3683401,17,-1288.88,-630.616,-59.474,'Wolf Spirit - Rite of Vision, after the leap'),
(3683401,18,-1256.99,-636.825,-59.1763,'Wolf Spirit - Rite of Vision, after the leap'),
(3683401,19,-1217.26,-638.394,-57.4297,'Wolf Spirit - Rite of Vision, after the leap'),
(3683401,20,-1171.93,-638.448,-58.0467,'Wolf Spirit - Rite of Vision, after the leap'),
(3683401,21,-1134.29,-639.583,-55.9974,'Wolf Spirit - Rite of Vision, after the leap'),
(3683401,22,-1092.46,-642.073,-53.2336,'Wolf Spirit - Rite of Vision, after the leap'),
(3683401,23,-1063.88,-650.43,-53.2383,'Wolf Spirit - Rite of Vision, after the leap'),
(3683401,24,-1034.05,-642.391,-55.6904,'Wolf Spirit - Rite of Vision, after the leap'),
(3683401,25,-1016.25,-624.233,-58.99,'Wolf Spirit - Rite of Vision, after the leap'),
(3683401,26,-995.998,-603.297,-58.6085,'Wolf Spirit - Rite of Vision, after the leap'),
(3683401,27,-970.778,-575.835,-56.6421,'Wolf Spirit - Rite of Vision, after the leap'),
(3683401,28,-945.002,-548.418,-53.8678,'Wolf Spirit - Rite of Vision, after the leap'),
(3683401,29,-924.691,-526.733,-47.6164,'Wolf Spirit - Rite of Vision, after the leap'),
(3683401,30,-899.311,-501.106,-36.0967,'Wolf Spirit - Rite of Vision, after the leap'),
(3683401,31,-877.137,-490.043,-33.4259,'Wolf Spirit - Rite of Vision, after the leap'),
(3683401,32,-857.128,-490.049,-31.2665,'Wolf Spirit - Rite of Vision, after the leap'),
(3683401,33,-833.062,-487.068,-29.1206,'Wolf Spirit - Rite of Vision, after the leap'),
(3683401,34,-804.26,-486.703,-32.1506,'Wolf Spirit - Rite of Vision, after the leap');

DELETE FROM `smart_scripts` WHERE `entryorguid` = 36834 AND `source_type` = 0;
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (3683400, 3683401) AND `source_type` = 9;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(36834, 0, 0, 0, '', 54, 0, 100, 0, 0, 0, 0, 0, 0, 80, 3683400, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Wolf Spirit - On Just Summoned - Run Script'),
(36834, 0, 1, 4, '', 58, 0, 100, 0, 3, 36834, 0, 0, 0, 97, 25, 25, 0, 0, 0, 0, 1, 0, 0, 0, 0, -1974.44, -460.366, -8.1413, 0, 'Wolf Spirit - On Waypoint Ended 3 of path 36834 - Jump To Pos (across the lake)'),
(36834, 0, 4, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 80, 3683401, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Wolf Spirit - Linked - Run Script (rest of the ride)'),
(36834, 0, 2, 3, '', 58, 0, 100, 0, 34, 3683401, 0, 0, 0, 28, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Wolf Spirit - On Waypoint Ended 34 of path 3683401 - Remove All Auras (sets the rider down)'),
(36834, 0, 3, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 41, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Wolf Spirit - Linked - Despawn'),
(36834, 0, 5, 6, '', 1, 0, 100, 1, 180000, 180000, 0, 0, 0, 28, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Wolf Spirit - 180 s after the summon (failsafe) - Remove All Auras (sets the rider down)'),
(36834, 0, 6, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 41, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Wolf Spirit - Linked - Despawn (failsafe)'),
(3683400, 9, 0, 0, '', 0, 0, 100, 0, 2000, 2000, 0, 0, 0, 53, 1, 36834, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Wolf Spirit - On Script - Waypoint Start (run, passive)'),
(3683401, 9, 0, 0, '', 0, 0, 100, 0, 6000, 6000, 0, 0, 0, 53, 1, 3683401, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Wolf Spirit - On Script - Waypoint Start after the leap (run, passive)');

-- The Water of Vision (69390) works only at Bloodhoof's Tribal Fire (2914, spawn at -2240.5,-401.0; the one Spell Focus 9 object in
-- the village, whose own radius is 10 yd). The spell needs only "a" focus 9, so it went off at any campfire of that focus and the
-- no-exit ride then pathfound from there to Bloodhoof (ours: the wiki and the quest text place the drink at Bloodhoof's fire).
-- Condition source 17 is checked in Spell::CheckCast before the item is used; Legion 30 = CONDITION_NEAR_GAMEOBJECT (entry, range).
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 17 AND `SourceEntry` = 69390;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(17, 0, 69390, 0, 0, 30, 0, 2914, 10, 0, 0, 0, '', 'Water of Vision (Rite of Vision) only at Bloodhoof''s Tribal Fire');
