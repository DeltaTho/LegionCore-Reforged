-- Northern Barrens: the two Dave's Industrial Light and Magic Bunnies at Grol'dom Farm stay invisible.
-- Legion before: template 34346 lists displays 328 (model 114, a visible creature) and 20024 (model 1731, no geometry) with no
-- TRIGGER flag, and spawns 85763 (268.8, -3048.3) and 85782 (195.8, -2848.1) have modelid 0, so Legion's random display choice
-- (no model probabilities) drew the visible model on about half of the spawns (legion_lint L11).
-- Now: both spawns use display 20024, as MoP's spawns of the entry at the same spots (262346, 262682: modelid 20024).
-- Overwrites creature 85763 / 85782 modelid 0 -> 20024. The entry's other 26 spawns (Azshara 20, Southern Barrens 5, Darkshore
-- 1) are their zones' business and are left as they are.
UPDATE `creature` SET `modelid`=20024 WHERE `guid` IN (85763,85782) AND `id`=34346;
