-- Northern Barrens: the squirrel, toads, Savannah Matriarchs, schools of fish and the forest moth wander as on retail.
-- Sourced: TDB 12.1.0 and 4.4.2 (identical) have every one of these spawns on the same spot (0.0 yd from Legion's
-- position, same guid in both dumps) with random movement and this wander radius; Legion has them all static
-- (MovementType 0, spawndist 0; legion_lint L16). No path, formation, addon, guid SmartAI or event on any of them.
--   1412 Squirrel 111137 (TDB 270962): 20 yd.
--   1420 Toad 79832 / 85403 / 85406 (TDB 310086 / 304118 / 304114): 8 yd.
--   3416 Savannah Matriarch 85558 / 85560 / 85562 / 85563 / 85564 / 85569 / 85570 / 85589 / 87287 (TDB 303959 / 303957 /
--     303955 / 303954 / 303953 / 303948 / 303947 / 303927 / 302219): 15 yd.
--   6145 School of Fish 87328 / 87392 / 92570 (TDB 302178 / 302105 / 297044): 10 yd (creature_template_movement Swim 1).
--   49842 Forest Moth 86407 (TDB 303104): 10 yd (Flight 1).
-- Overwrites Legion: those 17 creature rows, MovementType 0 -> 1 and spawndist 0 -> the radius above.
UPDATE `creature` SET `MovementType` = 1, `spawndist` = 20 WHERE `guid` = 111137 AND `id` = 1412;
UPDATE `creature` SET `MovementType` = 1, `spawndist` = 8 WHERE `guid` IN (79832, 85403, 85406) AND `id` = 1420;
UPDATE `creature` SET `MovementType` = 1, `spawndist` = 15 WHERE `guid` IN (85558, 85560, 85562, 85563, 85564, 85569, 85570, 85589, 87287) AND `id` = 3416;
UPDATE `creature` SET `MovementType` = 1, `spawndist` = 10 WHERE `guid` IN (87328, 87392, 92570) AND `id` = 6145;
UPDATE `creature` SET `MovementType` = 1, `spawndist` = 10 WHERE `guid` = 86407 AND `id` = 49842;
