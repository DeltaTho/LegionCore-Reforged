-- Northern Barrens: Face Smash (96792), the second button of the Head Caravan Kodo 34577 (13975, ride 2) and of the Master
-- Caravan Kodo 52314 (29111, ride 4). Legion before: no spell script and no target condition, and the DB2 aims the dummy at
-- TARGET_UNIT_NEARBY_ENTRY with range 0, so the cast always failed (bad targets) and the button did nothing.
-- Now: SpellMgr.cpp retargets effect 0 of 96792 to the caster, and spell_nb_face_smash (zone_northern_barrens_s5.cpp) hits the
-- nearest visible, attackable Burning Blade raider (34594, 52338, 52386) within 10 yd with 96806's 7.3.5 damage (484 % of his
-- health) and knocks a survivor off his mount; with nobody in reach the button says "Out of range".
-- Adds one row; removes or overwrites no Legion row.
DELETE FROM `spell_script_names` WHERE `spell_id` = 96792 AND `ScriptName` = 'spell_nb_face_smash';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(96792, 'spell_nb_face_smash');
