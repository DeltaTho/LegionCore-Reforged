-- Azshara, First Degree Mortar (14471): the Bilgewater Mortar 36768 is its own vehicle, and its shell hits naga only.
-- Legion only (no MoP commit: mop_world had both).

-- 1. VehicleId 244 -> 545. Sourced: TDB 12.1.0 and mop_world 545. Vehicle 545 (7.3.5 DB2) is the mortar: seat 6388,
--    pitch -40..+90 degrees, MissileTargetingID 392. 244 is another gun (seat 2283, pitch -30..+60, targeting 360).
UPDATE `creature_template` SET `VehicleId` = 545 WHERE `entry` = 36768 AND `VehicleId` = 244;

-- 2. 69281 Mortar Impact (1200-1600 + 27-ish damage in 15 yd, TARGET_UNIT_DEST_AREA_ENTRY) had no target conditions:
--    without them Legion takes every unit that passes SpellInfo::CheckTarget (WorldObjectSpellTargetCheck), players
--    and Enslaved Sons in the valley included. With them only the naga (and conditions ignore invisibility, which
--    2026_12_30_02 relies on). Ours, as mop_world: the quest's targets 6196 and 6193 (kill credit 6196), and the
--    valley's other Spitelash 7885 / 7886.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 13 AND `SourceEntry` = 69281;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`,
    `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`,
    `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(13, 3, 69281, 0, 0, 31, 0, 3, 6193, 0, 0, 0, '', 'Mortar Impact: Spitelash Screamer'),
(13, 3, 69281, 0, 1, 31, 0, 3, 6196, 0, 0, 0, '', 'Mortar Impact: Spitelash Myrmidon'),
(13, 3, 69281, 0, 2, 31, 0, 3, 7885, 0, 0, 0, '', 'Mortar Impact: Spitelash Battlemaster'),
(13, 3, 69281, 0, 3, 31, 0, 3, 7886, 0, 0, 0, '', 'Mortar Impact: Spitelash Enchantress');
