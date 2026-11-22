-- Burning Steppes: the Horde can hand in The Spoils of War at Flame Crest.
--
-- What was wrong in Legion: The Spoils of War 28456 (Horde, from Eitrigg) is handed in at the Crate of Left Over Supplies
-- 207125 (gameobject_questender), and Legion spawned that crate only at Morgan's Vigil (guid 1068): no Horde could finish it.
-- What the player sees now: the crate beside Eitrigg at Flame Crest; 28456 is handed in there.
-- Sourced: Wowhead object 207125 map pins (MoP research burning-steppes/wowhead/object_207125.html): Burning Steppes 54.8,24.4
--   = (-7497.8, -2191.9) by the 7.3.5 WorldMapArea 29 bounds; mop_world's spawn (guid 183868) is 0.3 yd from it and is taken
--   whole (position, rotation). Respawn 120 s as Legion's Morgan's Vigil crate. Horde Flame Crest is not in either TDB sniff.
-- Legion-only finding. Note: Legion's Eitrigg 48569 stands 1.7 yd from this spot (mop_world: 3 yd); his position is scope F's.
-- Legion rows removed or overwritten: none. Guid from scope D's range (25946300).
-- Idempotent: DELETE + INSERT.

DELETE FROM `gameobject` WHERE `guid` = 25946300;
INSERT INTO `gameobject` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseMask`, `PhaseId`, `position_x`, `position_y`, `position_z`, `orientation`, `rotation0`, `rotation1`, `rotation2`, `rotation3`, `spawntimesecs`, `animprogress`, `AiID`, `state`, `isActive`, `personal_size`) VALUES
(25946300, 207125, 0, 46, 251, 1, 1, '', -7498.02, -2191.64, 165.662, 2.86233, 0, 0, 0.990268, 0.139175, 120, 255, 0, 1, 0, 0);
