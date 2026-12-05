-- Northern Barrens: two Grol'dom Grunts hold their posts at the farm and one paces between two spots, as on retail.
-- Sourced: TDB 12.1.0 and 4.4.2 (identical): 85741 (TDB 303774) and 85748 (TDB 303767) stand on Legion's exact spots
-- (MovementType 0); 85749 sits exactly on node 2 of TDB path 24301280 (two nodes, walk, no delays), which it paces.
-- Legion before: 85741 / 85748 / 85743 wandered 7 yd, 85749 stood. 85743 keeps its 7 yd wander (TDB gives it a 35-node
-- sniffed shuffle within 10 yd of its spot, path 24301760: the wander is the same thing; ours, not ported).
-- 85749's path starts at TDB node 1, the node after its spawn spot. Path id 85749 (= guid, Legion convention) is free.
-- The guid creature_addon replaces the template addon, so the template's bytes2 257 is repeated.
-- Overwrites Legion: creature 85741 / 85748 MovementType 1 / spawndist 7 -> 0 / 0; 85749 MovementType 0 -> 2. Adds a guid
-- creature_addon (85749) and waypoint_data 85749. No formation, pool, event or guid SmartAI on these guids; S8 touches none.
UPDATE `creature` SET `MovementType` = 0, `spawndist` = 0 WHERE `guid` IN (85741, 85748) AND `id` = 34504;
UPDATE `creature` SET `MovementType` = 2, `spawndist` = 0 WHERE `guid` = 85749 AND `id` = 34504;
DELETE FROM `creature_addon` WHERE `guid` = 85749;
INSERT INTO `creature_addon` (`guid`, `path_id`, `mount`, `bytes1`, `bytes2`, `emote`, `auras`) VALUES (85749, 85749, 0, 0, 257, 0, NULL);
DELETE FROM `waypoint_data` WHERE `id` = 85749;
INSERT INTO `waypoint_data` (`id`, `point`, `position_x`, `position_y`, `position_z`, `orientation`, `delay`, `delay_chance`, `move_type`, `speed`, `action`, `action_chance`, `entry`, `wpguid`) VALUES
(85749, 1, 205.273, -3050.23, 91.9519, 0, 0, 0, 0, 0, 0, 100, 0, 0), -- TDB 24301280 node 1
(85749, 2, 202.491, -3040.96, 91.7917, 0, 0, 0, 0, 0, 0, 100, 0, 0); -- TDB 24301280 node 2 (the spawn spot)
