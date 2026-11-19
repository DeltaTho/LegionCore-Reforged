-- Eastern Plaguelands, the Plaguewood: the last wandering Plaguewood Reanimator stands still and keeps its channel on the
-- Corpsebeast remains, as the other 37 do.
-- Legion: creature 126153 (45897, 2852.22 -3461.64) MovementType 1, spawndist 7.
-- Sourced (MoP e7761ae0): TDB 12.1.0 / 4.4.2 have this spawn idle (318656: MovementType 0, wander 0).
-- Legion rows overwritten: creature 126153 MovementType 1 -> 0, spawndist 7 -> 0.
UPDATE `creature` SET `MovementType`=0, `spawndist`=0 WHERE `guid`=126153 AND `id`=45897;
