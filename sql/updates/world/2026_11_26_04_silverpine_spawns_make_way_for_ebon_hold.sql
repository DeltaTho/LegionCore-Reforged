-- Silverpine Forest (zone 130) and Ruins of Gilneas (zone 4706): our 456 spawns move from 146942000-146942464 to 146976000-146976464
-- Upstream's 2026_11_26_05_ebon_hold inserts the death knight start (map 609) with the literal guids 146941538-146942479, and
-- plain INSERTs. Our Forsaken Forward Command, Forsaken Front, Worgen Rusher, Worgen Rebel, Forsaken Vanguard and Emberstone
-- Arthura spawns (2026_11_14_31, 2026_11_14_32, 2026_11_30_45, 2026_11_30_46, 2026_11_30_60) took 146942000-146942464 from the
-- same base MAX(guid). Upstream's file stays as upstream has it; ours move by +34000, to 146976000-146976464, and so do their
-- path ids (path id = guid, 97 paths). Those five files (and the comment of 2026_12_01_00) now insert at the new guids directly.
-- This file moves the rows a database already holds at the old guids. It must sort before 2026_11_26_05_ebon_hold.sql (the
-- updater applies pending files in std::string order of the file name: "..._04_silverpine..." < "..._05_ebon_hold...").
-- Only our rows can match: map 0, zone 130 or 4706, one of our 38 entries, a guid in 146942000-146942464 (Ebon Hold is map 609).
-- On world_legion the old range held exactly these 456 creature rows, 216 creature_addon rows (97 with a path) and 1284
-- waypoint_data rows (the 97 paths), and no row in any other table (creature_formations, pool_creature, game_event_*,
-- linked_respawn, creature_movement_override, smart_scripts -guid or guid targets, conditions, waypoint_data_script,
-- waypoint_scripts, characters_legion); the new range held nothing anywhere.
--
-- Walk-through
-- * Live database (2026_11_14_31/32, 2026_11_30_45/46/60 applied at the old guids; contrib/sync/2026_12_08_rehash_moved_guid_updates
--   run, so the edited files are only re-hashed): step 1 finds no new-guid twins and deletes nothing; step 2 moves the 1284
--   path points, the 216 addons and the 456 spawns. Then 2026_11_26_05_ebon_hold inserts its 334 spawns into a free
--   146941538-146942479.
-- * Live database without the re-hash: the updater re-applies the edited 2026_11_14_31 and _32 before this file (name order),
--   which insert their 362 spawns again at the new guids beside the old copies. Step 1 deletes those old copies (with their
--   addons and paths); step 2 moves the rest (the rows of 2026_11_30_45/46/60, re-applied only after Ebon Hold, which delete
--   and re-insert them at the new guids). Same end state.
-- * Fresh database (every file in name order): 2026_11_14_31/32 have inserted at the new guids already and 2026_11_30_45/46/60
--   come later; nothing of ours is at the old guids, so both steps change nothing.
-- * A second run (or the updater's re-apply after an edit): nothing left at the old guids; no-op.

-- 1) Old copies whose new guid is already taken by the same spawn (only when an edited file was re-applied before this file)
DELETE w FROM `waypoint_data` w
JOIN `creature_addon` a ON a.`path_id` = w.`id`
JOIN `creature` o ON o.`guid` = a.`guid`
JOIN `creature` n ON n.`guid` = o.`guid` + 34000 AND n.`id` = o.`id`
WHERE w.`id` BETWEEN 146942000 AND 146942464 AND o.`guid` BETWEEN 146942000 AND 146942464 AND o.`map` = 0 AND o.`zoneId` IN (130, 4706)
  AND o.`id` IN (45280,45282,45292,45301,45313,45314,45345,45374,45375,45376,45425,45479,45484,45532,45533,45534,45535,45539,45541,45576,45577,45578,45583,45584,45585,45593,45598,45599,45622,45623,45624,45625,45627,45633,45634,46483,46598,51192);
DELETE a FROM `creature_addon` a
JOIN `creature` o ON o.`guid` = a.`guid`
JOIN `creature` n ON n.`guid` = o.`guid` + 34000 AND n.`id` = o.`id`
WHERE o.`guid` BETWEEN 146942000 AND 146942464 AND o.`map` = 0 AND o.`zoneId` IN (130, 4706)
  AND o.`id` IN (45280,45282,45292,45301,45313,45314,45345,45374,45375,45376,45425,45479,45484,45532,45533,45534,45535,45539,45541,45576,45577,45578,45583,45584,45585,45593,45598,45599,45622,45623,45624,45625,45627,45633,45634,46483,46598,51192);
DELETE o FROM `creature` o
JOIN `creature` n ON n.`guid` = o.`guid` + 34000 AND n.`id` = o.`id`
WHERE o.`guid` BETWEEN 146942000 AND 146942464 AND o.`map` = 0 AND o.`zoneId` IN (130, 4706)
  AND o.`id` IN (45280,45282,45292,45301,45313,45314,45345,45374,45375,45376,45425,45479,45484,45532,45533,45534,45535,45539,45541,45576,45577,45578,45583,45584,45585,45593,45598,45599,45622,45623,45624,45625,45627,45633,45634,46483,46598,51192);

-- 2) The rest moves by +34000: paths first (found through the addons), then the addons (through the spawns), then the spawns
UPDATE `waypoint_data` SET `id` = `id` + 34000
WHERE `id` BETWEEN 146942000 AND 146942464 AND `id` IN (SELECT a.`path_id` FROM `creature_addon` a JOIN `creature` o ON o.`guid` = a.`guid`
  WHERE o.`guid` BETWEEN 146942000 AND 146942464 AND o.`map` = 0 AND o.`zoneId` IN (130, 4706)
  AND o.`id` IN (45280,45282,45292,45301,45313,45314,45345,45374,45375,45376,45425,45479,45484,45532,45533,45534,45535,45539,45541,45576,45577,45578,45583,45584,45585,45593,45598,45599,45622,45623,45624,45625,45627,45633,45634,46483,46598,51192));
UPDATE `creature_addon` SET `path_id` = IF(`path_id` BETWEEN 146942000 AND 146942464, `path_id` + 34000, `path_id`), `guid` = `guid` + 34000
WHERE `guid` IN (SELECT o.`guid` FROM `creature` o
  WHERE o.`guid` BETWEEN 146942000 AND 146942464 AND o.`map` = 0 AND o.`zoneId` IN (130, 4706)
  AND o.`id` IN (45280,45282,45292,45301,45313,45314,45345,45374,45375,45376,45425,45479,45484,45532,45533,45534,45535,45539,45541,45576,45577,45578,45583,45584,45585,45593,45598,45599,45622,45623,45624,45625,45627,45633,45634,46483,46598,51192));
UPDATE `creature` SET `guid` = `guid` + 34000
WHERE `guid` BETWEEN 146942000 AND 146942464 AND `map` = 0 AND `zoneId` IN (130, 4706)
  AND `id` IN (45280,45282,45292,45301,45313,45314,45345,45374,45375,45376,45425,45479,45484,45532,45533,45534,45535,45539,45541,45576,45577,45578,45583,45584,45585,45593,45598,45599,45622,45623,45624,45625,45627,45633,45634,46483,46598,51192);
