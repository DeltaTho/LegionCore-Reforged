-- Azshara, Sorata Firespinner 36210: the Bilgewater Harbor copy (guid 146770052, 3544.2 -6309.58) appears only from
-- Farewell, Minnow 14392. Until then only the Ruins of Nordressa copy (guid 99277) ends Wash Out 14345 and gives
-- Dressed to Impress 14340.
-- Adapted from MoP (2026_12_15_05_world.sql: phase_area 16/127 + condition type 47) to Legion's model
-- (gate ruling consistency.md 4.6):
--   - an id-only definition: phase_definitions 16/20 carries PhaseId 2272 and no phasemask. A mask-carrying zone
--     definition would stop an aura phase mask (69812, the spirit world; the vision aura of 261) from replacing the
--     player's mask.
--   - PhaseId 2272, not MoP's 127: Phase.db2 2272 has Flags 0x14, i.e. the cosmetic bit 0x10
--     (PHASE_ENTRY_FLAG_COSMETIC, DBCEnums.h:1285). A player whose phases are all cosmetic counts as unphased for his
--     summons (Object.cpp:3994-4011), so the id does not hide what he summons from other players; 127 (Flags 0) would.
--     2272 is used by no creature, gameobject, phase_definitions or spell_phase row (2270 / 2271 are scope B3's).
--   - the harbor copy goes from mask 65535 to mask 1 with PhaseId '2272': seen only by players who carry 2272.
--   - active while 14392 is in the log (incomplete, or complete: it has no objectives, so it is complete from accept)
--     and after it is rewarded, for good. Condition type 47 (MoP QUESTSTATE) does not exist in Legion: QUESTTAKEN 9 /
--     QUEST_COMPLETE 28 / QUESTREWARDED 8 in three ElseGroups.
--   - flags 16 as Legion's other id-only definitions of the zone.
--   - the spawn is matched by Legion's guid AND entry (MoP's guid 572204 is no Legion spawn).

UPDATE `creature` SET `phaseMask` = 1, `PhaseId` = '2272' WHERE `guid` = 146770052 AND `id` = 36210;

DELETE FROM `phase_definitions` WHERE `zoneId` = 16 AND `entry` = 20;
INSERT INTO `phase_definitions` (`zoneId`, `entry`, `phasemask`, `phaseId`, `PreloadMapID`, `VisibleMapID`, `UiWorldMapAreaID`, `flags`, `comment`) VALUES
(16, 20, 0, '2272', 0, 0, 0, 16, 'Azshara - Sorata Firespinner in Bilgewater Harbor (phase 2272) from Farewell, Minnow 14392 taken');

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 23 AND `SourceGroup` = 16 AND `SourceEntry` = 20;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`,
 `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(23, 16, 20, 0, 0, 9, 0, 14392, 0, 0, 0, 0, '', 'Azshara phase 20 (Sorata in the harbor) - Farewell, Minnow in progress'),
(23, 16, 20, 0, 1, 28, 0, 14392, 0, 0, 0, 0, '', 'Azshara phase 20 (Sorata in the harbor) - Farewell, Minnow complete'),
(23, 16, 20, 0, 2, 8, 0, 14392, 0, 0, 0, 0, '', 'Azshara phase 20 (Sorata in the harbor) - Farewell, Minnow rewarded');
