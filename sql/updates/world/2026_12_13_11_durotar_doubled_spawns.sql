-- Durotar / Echo Isles: 5 creatures that stood twice on one spot now stand once, so a pull no longer brings two.
-- TDB 12.1 has one spawn at each of these spots; the kept twin stands exactly on it (0.0 yd).
--  - 80867 Docile Island Boar, 1.7 yd from 81244 (TDB 308655 at 81244's spot, wander 0)
--  - 80990 Spitescale Wavethrasher, 1.8 yd from 80988 (TDB has one, 3.8 yd from 80988 and 4.5 yd from 80990)
--  - 340488 and 340528 Mature Swine (spawntime 180, the later layer), 2.5 / 3.0 yd from 79424 / 79940 (TDB 310501 / 309978)
--  - 96909 Orgrimmar Grunt (static), 1.8 yd from 264496, the pathing one (TDB 304139 is the pathing spawn)
-- Checked on world_legion 2026-11-30: none of the five has a creature_addon, pool, formation, linked_respawn, movement
-- override, waypoint or guid-keyed smart_scripts row (own or as a target), nor a mention in src or sql updates. The two swine
-- carry a Brewfest (event 24) membership row each, which goes with them; the kept twins are not in any event.

DELETE FROM `game_event_creature` WHERE `eventEntry`=24 AND `guid` IN (340488,340528);
DELETE FROM `creature` WHERE (`guid`=80867 AND `id`=38141) OR (`guid`=80990 AND `id`=38300) OR (`guid`=340488 AND `id`=42504)
OR (`guid`=340528 AND `id`=42504) OR (`guid`=96909 AND `id`=3296);
