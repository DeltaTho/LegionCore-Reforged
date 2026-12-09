-- Azshara, 24479 The Trial of Shadow: Soul Consumption 68242 (the Shadow Rune's kill) takes its 7.3.5 targets again, an area of
-- 2 yd round the rune (DEST_CASTER / UNIT_DEST_AREA_ENTRY, SpellEffect 71352 of the DB2), which the trial's script narrows to
-- the Weeping Souls on the rune (world 2026_12_29_54, zone_azshara.cpp). UWOW's row retargeted it to the unit target (25):
-- a hand edit (VerifiedBuild 0) the client never received (no hotfix_data row for 71352), so no cache id change is needed.
-- A spell_effect row here overwrites the DB2 record of the same ID (DB2DatabaseLoader "Attempt to overwrite existing data");
-- without it the DB2 record stands.
DELETE FROM `spell_effect` WHERE `ID` = 71352 AND `SpellID` = 68242;
