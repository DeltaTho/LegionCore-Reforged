-- Tirisfal Glades: 12 creatures that stood twice on one spot now stand once, in the Deathknell start area (zone 6454) and Brill.
-- The 7.x layer (guids 344105-344138, respawn 180 s) left a second copy next to a spawn of the older layer (120 s) of the same
-- entry, and the Wretched Ghoul pair is two older-layer spawns 0.8 yd apart. TDB 12.1 has one spawn at each spot.
--  - 1501 Mindless Zombie 344111 (2.6 yd from 134026), 344124 (0.5 yd) and 344126 (1.9 yd) from 134018, 344137 (0.9 yd from
--    134030): the older ones stand on the TDB spawn (0.0 yd); the zombie 134010 on TDB's second spawn near 134018 stays.
--  - 1502 Wretched Ghoul 134209 (0.8 yd from 134210; 134210 stands exactly on TDB's spawn, 134209 does not).
--  - 1512 Duskbat 344138 (1.6 yd from 133958).
--  - 41200 Generic Bunny - PRK 344109, 344105, 344121, 344107 and 50373 Deathknell Grave Target 344125, 344120: each exactly (0.0 yd)
--    on the older twin 134014, 134015, 134031, 134072, 134019, 134027 and on TDB's single spawn; the second copy doubled the
--    visual and the Churning Dirt aura.
-- Checked on world_legion 2026-11-30: none of the 12 removed guids nor their 11 kept twins has a creature_addon, pool, game_event,
-- formation, linked_respawn, movement override, guid-keyed smart_scripts (own or as a target), condition or waypoint-script row;
-- no src or sql file names them; all are MovementType 0 / spawndist 0 with one phase. The bunnies and targets are reached by entry
-- (areatrigger/aura targets), so their twins carry the same function.
DELETE FROM `creature` WHERE `guid` IN (344111,344124,344126,344137) AND `id`=1501;
DELETE FROM `creature` WHERE `guid`=134209 AND `id`=1502;
DELETE FROM `creature` WHERE `guid`=344138 AND `id`=1512;
DELETE FROM `creature` WHERE `guid` IN (344109,344105,344121,344107) AND `id`=41200;
DELETE FROM `creature` WHERE `guid` IN (344125,344120) AND `id`=50373;
