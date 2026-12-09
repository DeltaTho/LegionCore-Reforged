-- hotfixes_legion. Azshara: the Gob Squad Flare 69310 has its client effects again (a 20 s flare on the ground and
-- the DUMMY the squad script hooks). Rows 71945 / 71946 replaced the DB2 rows of the same ids with "summon VO Bunny
-- 734361" at the caster; 436972-436976 "Sumon grit" .. "Sumon Ticker" are server-only spells of that stand-in
-- (no hotfix_data row: the client never had them). Goes in with world\2026_12_30_16_azshara_gob_squad.sql and the squad script.
DELETE FROM `spell_effect` WHERE `ID` IN (71945, 71946) AND `SpellID` = 69310;
DELETE FROM `spell_effect` WHERE `SpellID` BETWEEN 436972 AND 436976;
DELETE FROM `spell` WHERE `ID` BETWEEN 436972 AND 436976;
