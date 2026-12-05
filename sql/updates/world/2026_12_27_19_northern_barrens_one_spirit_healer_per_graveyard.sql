-- Northern Barrens: one Spirit Healer at the Ratchet graveyard and one at the eastern graveyard (803,-2541), not two each.
-- Legion has two spawn layers of Spirit Healer 6491 here (respawn 60 s and 600 s); at two graveyards both layers stand,
-- 5-12 yd apart, so a dead player saw two angels. TDB 12.1.0 and 4.4.2 have one at each (7 in the zone against Legion's 9).
--   Ratchet: 145997 (-1073,-3479,63.0) is exactly TDB 259412 (and AzerothCore 40569) and stays; 146046 (-1084.74,-3478.63,
--     63.7) is 11.7 yd from it, in no source, and goes.
--   East (803,-2541): 146045 (803.93,-2540.83,91.7) is 1.4 yd from TDB 259432 and stays; 146089 (798.81,-2541.37,91.7) is 3.8 yd
--     from it (AzerothCore 100119's spot) and goes.
-- Removes Legion creature 146046 and 146089 (entry 6491). Neither has an addon, formation, pool, event, linked respawn,
-- guid SmartAI or C++ reference (checked); graveyards are not tied to spawns.
DELETE FROM `creature` WHERE `guid` IN (146046, 146089) AND `id` = 6491;
