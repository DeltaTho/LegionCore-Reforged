-- Azshara: one Azshara Sapling and one Goblin Siegeworker per spot at the Orgrimmar Rear Gate, and one Secret Lab elevator.
-- Legion: UWOW imported the rear gate once more over its base layer (guids 262xxx / 265xxx, respawn 180 s). The copies
-- with PhaseId '6691 4063 1230' (262396-262398, 262402) are dead rows no phase definition grants and are NOT touched.
-- Copies with an empty PhaseId stand in the normal world exactly on a base spawn (0.00 yd):
--   Azshara Sapling 35162: 265074 = 96921, 265073 = 96922, 262404 and 265091 = 96924, 265093 = 98124, 265072 = 98181.
--   Goblin Siegeworker 42650: 265066 = 96912 (the base spawn walks its path; the copy stands on its start).
-- Sourced: TDB 12.1.0 and 4.4.2 have one sapling / siegeworker per spot there (legion-lint L16b).
-- Kept: the base layer (96xxx / 98xxx), the PhaseId-6691 rows, and the walkers that are nobody's twin: Siegeworker
-- 265064, Siegeworker 230989 and Kor'kron Guard 230988 (paths of their own).
-- Secret Lab elevator 152614 at 2263.7 -5565.56 33.94: three rows on one spot. 102033 (phaseMask 65535, state 1, as
-- Legion's other 152614 elevators) stays; 131305 is phased (PhaseId 7554 7422 5515 2366 2284) and stays; 107840
-- (phaseMask 1, state 0, respawn 180) is a second platform in the normal world and goes. TDB 12.1.0 has one.
-- Legion rows removed: creature 262404, 265066, 265072, 265073, 265074, 265091, 265093 (none has a creature_addon row,
-- pool, formation, game event, linked respawn or guid SmartAI row), gameobject 107840 (no pool, event or guid SmartAI).
DELETE FROM `creature` WHERE `guid` IN (262404, 265072, 265073, 265074, 265091, 265093) AND `id` = 35162 AND `PhaseId` = '';
DELETE FROM `creature` WHERE `guid` = 265066 AND `id` = 42650 AND `PhaseId` = '';
DELETE FROM `gameobject` WHERE `guid` = 107840 AND `id` = 152614 AND `phaseMask` = 1 AND `PhaseId` = '';
