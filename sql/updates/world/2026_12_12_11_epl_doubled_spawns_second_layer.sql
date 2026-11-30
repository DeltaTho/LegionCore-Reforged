-- Eastern Plaguelands: six more creatures that stood twice on one spot now stand once.
-- UWOW's second spawn layer (respawn 180 s) repeats a first-layer spawn (120 s) of the same entry 2.5-3 yd away, same phase
-- mask 1 and no PhaseId, so every player sees both (the lesson sweep's L16b; the earlier 2026_11_22_45 took the exact overlaps):
-- Black Rat 344374 / 126144, Plaguehound Runt 344304 / 125784, Plaguehound 344439 / 126961, Noxious Plaguebat 344499 / 127663,
-- Carrion Grub 344417 / 126718, and the Spirit Healer 145957 (600 s) / 145923 (60 s). TDB 12.1 has one spawn within 4 yd of
-- each pair. The later copy goes, the older one stays. Checked on world_legion 2026-11-30: none of the twelve guids has a
-- creature_addon, pool, game_event, formation, linked_respawn, movement override, waypoint, guid-keyed smart_scripts (own or as
-- a target) or condition row, and no src or sql file names them. 125784 already wanders and stays.
DELETE FROM `creature` WHERE `guid` IN (344374,344304,344439,344499,344417,145957) AND `id` IN (2110,8596,8597,8601,8603,6491);
