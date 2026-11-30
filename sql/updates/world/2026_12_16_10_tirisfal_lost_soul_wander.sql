-- Tirisfal Glades: the three Lost Souls (1531) drift about instead of standing frozen.
-- Cause: the three spawns (134622, 134806, 134810) have MovementType 0 and spawndist 0. No creature_addon path, formation, pool or
-- game event touches them, and the entry's only SmartAI row (id 0, event 9 = range, cast 7713) does not move the creature.
-- Source: TDB 12.1 has three Lost Soul spawns, all MovementType 1 / wander_distance 10, each exactly on one of ours (0.0 yd).
-- Change: MovementType 1, spawndist 10.
UPDATE `creature` SET `MovementType`=1,`spawndist`=10 WHERE `id`=1531 AND `guid` IN (134622,134806,134810);
