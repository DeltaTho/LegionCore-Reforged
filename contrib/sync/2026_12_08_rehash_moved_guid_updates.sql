-- Run ONCE, by hand, against world_legion, with the worldserver STOPPED, before the first start of a build that contains the
-- upstream sync of 2026-12-08. NOT picked up by the updater:
--   mysql -u legion -p world_legion < contrib/sync/2026_12_08_rehash_moved_guid_updates.sql
--
-- Upstream's 2026_11_26_05_ebon_hold.sql inserts its spawns with the literal guids 146941538-146942479. Upstream's file stays as
-- upstream has it; our 456 Silverpine / Ruins of Gilneas spawns that held 146942000-146942464 moved to 146976000-146976464 instead,
-- and our Nowhere to Run troopers from 146941000-146941006 (upstream's Deadwind Pass guids) to 146941200-146941206. For that the
-- seven applied files below were edited (numbers only). The rows already in this database are moved by the new update
-- 2026_11_26_04_silverpine_spawns_make_way_for_ebon_hold.sql, and the troopers are added by 2026_12_28_01_..._troopers.sql.
--
-- An empty hash tells the updater (Updates.AllowRehash = 1, UpdateFetcher MODE_REHASH) to store the new file's hash without
-- applying it. Without this script the updater sees a changed hash and, with Updates.Redundancy = 1, applies the seven files
-- again at the next start (in name order, among the pending files). That re-apply was checked to end in the same state
-- (internal notes guid-move.md, point 7): the re-applied 2026_11_14_31/32 insert their spawns at the new
-- guids beside the old copies, the migration then drops the old copies, and the other files delete and re-insert their own
-- rows. It costs a few seconds and re-writes rows nobody changed since; this script avoids it.
-- Running it twice, or after the start, only makes the updater re-hash the same files again: harmless.

UPDATE `updates` SET `hash` = '' WHERE `name` IN (
'2026_11_14_21_silverpine_nowhere_to_run.sql',
'2026_11_14_31_silverpine_forward_command.sql',
'2026_11_14_32_silverpine_forsaken_front.sql',
'2026_11_30_45_ruins_of_gilneas_worgen_rushers_fight.sql',
'2026_11_30_46_ruins_of_gilneas_worgen_rebels_beside_vanguards.sql',
'2026_11_30_60_ruins_of_gilneas_road_vanguards_and_emberstone_arthura.sql',
'2026_12_01_00_silverpine_arthura_escort.sql');
