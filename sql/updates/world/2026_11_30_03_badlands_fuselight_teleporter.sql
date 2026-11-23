-- Badlands, Fuselight-by-the-Sea: the teleporter on the hill takes the player up to Fuselight and back down.
--
-- What was wrong in Legion: areatrigger_teleport had no rows for the two client area triggers 6321 (the hill above the dock) and
-- 6322 (the east end of Lethlor Ravine), so stepping on the pad did nothing (WorldSession::HandleAreaTrigger finds no
-- AreaTriggerStruct and returns). To Fuselight Proper 27763 says "Use the Teleporter in the back of Fuselight-by-the-Sea to port up
-- the mountain"; the zone's whole chain continues up there.
-- What the player sees now: on the pad (88,32) he is put at the east end of Lethlor Ravine above Fuselight; the pad there takes him
-- back down to the dock. Targets 4-5 yd off the other trigger (no ping-pong).
-- Sourced: TDB 12.1 and 4.4.2 areatrigger_teleport 6321 'Badlands 4.x - Cliff Teleport Target' / 6322 'Badlands 4.x - Dock
--   Teleport Target'; the coordinates as mop_world (TrinityCore's world_safe_locs 3964 / 3965); AreaTrigger.db2 6321 / 6322 exist
--   in 7.3.5 (map 0, radius 1.79); Wowhead comments on 27763 (2010-11-25 [+57], 2011-01-01 [+50], 2011-05-19 [+11]).
-- Legion rows removed or overwritten: none.
-- Idempotent: DELETE + INSERT.

DELETE FROM `areatrigger_teleport` WHERE `id` IN (6321, 6322);
INSERT INTO `areatrigger_teleport` (`id`, `name`, `target_map`, `target_position_x`, `target_position_y`, `target_position_z`, `target_orientation`) VALUES
(6321, 'Badlands 4.x - Cliff Teleport Target', 0, -6547.88, -4443.24, 332.079, 0.663225),
(6322, 'Badlands 4.x - Dock Teleport Target', 0, -6519.82, -4608.52, 28.4842, 4.36332);
