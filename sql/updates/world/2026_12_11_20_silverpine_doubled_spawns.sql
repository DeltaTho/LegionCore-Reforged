-- Silverpine Forest: 17 creatures that stood twice on one spot now stand once (lesson sweep, L16b).
-- Each later copy (7.x layer, guids from 344004, respawn 180 s) is 0.00-2.98 yd from an older twin (respawn 120 s) of the same entry
-- and phase, where TDB 12.1 has one spawn within 4 yd; the older twin stays, the later copy goes. Deleted: Toad 344016 (keep 128896),
-- Ferocious Grizzled Bear 344045 (129185), Lake Frenzies 344004, 344013, 344027, 344030, 344031, 344032, 344033 (128643, 128645,
-- 128731, 128991, 129112, 129111, 129110), Forsaken Trooper 344077 (129446), Worgen Renegades 344047, 344054, 344064, 344076, 344090
-- (129289, 129290, 129366, 129372, 129531), Hillsbrad Refugees 344028 (128985) and 344029 (128988).
-- Checked on world_legion 2026-11-30: no deleted guid has a creature_addon, pool, game_event, formation, linked_respawn, movement
-- override, guid-keyed smart_scripts (own or as target) or condition row; no src or sql file names them.
DELETE FROM `creature` WHERE `guid` IN (344016) AND `id`=1420;
DELETE FROM `creature` WHERE `guid` IN (344045) AND `id`=1778;
DELETE FROM `creature` WHERE `guid` IN (344004,344013,344027,344030,344031,344032,344033) AND `id`=6033;
DELETE FROM `creature` WHERE `guid` IN (344077) AND `id`=44791;
DELETE FROM `creature` WHERE `guid` IN (344047,344054,344064,344076,344090) AND `id`=44793;
DELETE FROM `creature` WHERE `guid` IN (344028) AND `id`=44954;
DELETE FROM `creature` WHERE `guid` IN (344029) AND `id`=44966;
