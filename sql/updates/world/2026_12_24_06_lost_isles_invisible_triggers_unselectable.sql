-- The Lost Isles: the invisible triggers can't be clicked or tabbed to. TDB 12.1 has UNIT_FLAG_NOT_SELECTABLE (0x2000000) on
-- them; Legion did not. Per spawn (a spawn's non-zero unit_flags replace the template's, ObjectMgr::ChooseCreatureFlags), so
-- the shared templates stay as they are in other zones.
-- 36177 Invisible Stalker (Quest Phase 4): 54 spawns at Vengeance Wake, targets of 68440 / 68441, which pick them by entry
-- (TARGET_CHECK_ENTRY: no selectability check). 37490 ELM Bunny Infinite: 1 spawn over Warchief's Lookout (its template's
-- 0x300 kept).
UPDATE `creature` SET `unit_flags` = 33554432 WHERE `id` = 36177 AND `map` = 648 AND `unit_flags` = 0;
UPDATE `creature` SET `unit_flags` = 33555200 WHERE `id` = 37490 AND `guid` = 242335 AND `unit_flags` = 0;
