-- Northern Barrens: the Deviates and Biletoads in the hollow outside the Wailing Caverns really use their abilities.
-- Follow-up to 2026_12_27_20 (review W1): with the stale guid scripts gone these spawns ran their entry rows, but those rows
-- have Difficulties '1,3' (instance normal / heroic), and SmartScript::FillScript drops a row whose list lacks the map's
-- difficulty: map 1 is DIFFICULTY_NONE (0), so they still cast nothing. The rows also carry event flag 0x2
-- (DIFFICULTY_0_DEPRECATED), which the loader rejects once Difficulties is empty (SmartScriptMgr.cpp ~463), so both go.
--   3632 Deviate Creeper (10 spawns), 3633 Deviate Slayer (12), 3634 Deviate Stalker (5), 3638 Devouring Ectoplasm (9):
--   every spawn is map 1, zone 17 (the hollow); none spawns in the Wailing Caverns instance. Their id 0 gets Difficulties ''
--   and event_flags without 0x2 (3632 2 -> 0, 3633 2 -> 0, 3634 3 -> 1, 3638 3 -> 1). Spells, timers and targets stay
--   Legion's (TDB 12.1 has the same 3632 Infected Wound and 3633 Fatal Bite rows with Difficulties '').
--   3835 Biletoad also spawns in Sholazar Basin (34) and the Wailing Caverns (10): its entry row is not widened. Its 11 map-1
--   spawns (all in the hollow, area 6511) get a guid copy of the entry row (on death cast Bile Infection 10251 on self,
--   cast flags 3) with Difficulties '' and flag 1.
-- Overwrites Legion smart_scripts 3632/3633/3634/3638 id 0 (Difficulties, event_flags). Adds guid rows for 3835 spawns
-- 86971, 86972, 86978, 86984, 86991, 87002, 87003, 87013, 87019, 87024, 87030 (none had a guid script after _20).
UPDATE `smart_scripts` SET `Difficulties` = '', `event_flags` = `event_flags` & ~0x1E WHERE `entryorguid` IN (3632, 3633, 3634, 3638) AND `source_type` = 0 AND `id` = 0;
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (-86971, -86972, -86978, -86984, -86991, -87002, -87003, -87013, -87019, -87024, -87030) AND `source_type` = 0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(-86971, 0, 0, 0, '', 6, 0, 100, 1, 0, 0, 0, 0, 0, 11, 10251, 3, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Biletoad (hollow) - On Death - Cast Bile Infection'),
(-86972, 0, 0, 0, '', 6, 0, 100, 1, 0, 0, 0, 0, 0, 11, 10251, 3, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Biletoad (hollow) - On Death - Cast Bile Infection'),
(-86978, 0, 0, 0, '', 6, 0, 100, 1, 0, 0, 0, 0, 0, 11, 10251, 3, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Biletoad (hollow) - On Death - Cast Bile Infection'),
(-86984, 0, 0, 0, '', 6, 0, 100, 1, 0, 0, 0, 0, 0, 11, 10251, 3, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Biletoad (hollow) - On Death - Cast Bile Infection'),
(-86991, 0, 0, 0, '', 6, 0, 100, 1, 0, 0, 0, 0, 0, 11, 10251, 3, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Biletoad (hollow) - On Death - Cast Bile Infection'),
(-87002, 0, 0, 0, '', 6, 0, 100, 1, 0, 0, 0, 0, 0, 11, 10251, 3, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Biletoad (hollow) - On Death - Cast Bile Infection'),
(-87003, 0, 0, 0, '', 6, 0, 100, 1, 0, 0, 0, 0, 0, 11, 10251, 3, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Biletoad (hollow) - On Death - Cast Bile Infection'),
(-87013, 0, 0, 0, '', 6, 0, 100, 1, 0, 0, 0, 0, 0, 11, 10251, 3, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Biletoad (hollow) - On Death - Cast Bile Infection'),
(-87019, 0, 0, 0, '', 6, 0, 100, 1, 0, 0, 0, 0, 0, 11, 10251, 3, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Biletoad (hollow) - On Death - Cast Bile Infection'),
(-87024, 0, 0, 0, '', 6, 0, 100, 1, 0, 0, 0, 0, 0, 11, 10251, 3, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Biletoad (hollow) - On Death - Cast Bile Infection'),
(-87030, 0, 0, 0, '', 6, 0, 100, 1, 0, 0, 0, 0, 0, 11, 10251, 3, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Biletoad (hollow) - On Death - Cast Bile Infection');
