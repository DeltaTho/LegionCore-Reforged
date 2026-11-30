-- Badlands: 8 Beetles, Gold Beetles and Black Rats that stood on a second copy (1.0-3.0 yd) now stand once.
-- Pairs (the kept older guid is 0.0 yd from the TDB 12.1 spawn, the later 123xxx copy is 1.0-3.0 yd off it):
--   Beetle 15475: 95826 / 123761 (3.0 yd), 95857 / 123772 (1.0), 95891 / 123730 + 123731 (stack of three, 1.2-2.5);
--   Gold Beetle 32258: 95854 / 123770 (2.1), 95881 / 123734 (1.8); Black Rat 2110: 95781 / 123796 (1.0), 95799 / 123756 (2.6).
-- Checked on world_legion 2026-11-30: none of the 8 removed guids has a creature_addon, pool, game_event, formation,
-- linked_respawn, movement override, waypoint, guid-keyed smart_scripts (own or as target) or condition row; all MovementType 0,
-- area 1517. The marginal Uldaman pairs 123769 / 123777 / 123778 stay (2026_11_30_81 left them on purpose).
DELETE FROM `creature` WHERE `guid` IN (123761,123772,123730,123731) AND `id`=15475;
DELETE FROM `creature` WHERE `guid` IN (123770,123734) AND `id`=32258;
DELETE FROM `creature` WHERE `guid` IN (123796,123756) AND `id`=2110;
