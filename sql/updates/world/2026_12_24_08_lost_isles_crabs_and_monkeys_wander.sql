-- The Lost Isles: Strand Crabs, a Small Frog and the cave's Smart Mining Monkeys move about. Every Lost Isles spawn of
-- 6827 / 13321 / 35812 stood still (MovementType 0). Each spawn within 6 yd of a TDB 12.1 spawn of its entry that wanders
-- (MovementType 1, 10 yd) gets the same; the others stay still, as most TDB crabs do (264 of 390). Kezan's crabs are KP's.
UPDATE `creature` SET `MovementType` = 1, `spawndist` = 10 WHERE `id` = 6827 AND `MovementType` = 0 AND `guid` IN (240834, 240835, 240836, 240982, 241017, 241061, 241319, 241320, 241327, 241705, 241710, 242373, 242374, 242376, 242377, 242378, 242928, 242946, 243026, 243099);
UPDATE `creature` SET `MovementType` = 1, `spawndist` = 10 WHERE `id` = 13321 AND `MovementType` = 0 AND `guid` IN (240943);
UPDATE `creature` SET `MovementType` = 1, `spawndist` = 10 WHERE `id` = 35812 AND `guid` IN (190211,190212,190218);
