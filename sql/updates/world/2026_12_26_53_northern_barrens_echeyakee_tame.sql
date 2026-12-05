-- Northern Barrens, Echeyakee (881): taming Echeyakee counts as conquering him (spell_northern_barrens_tame_echeyakee in
-- zone_northern_barrens_s6.cpp, on 13481 Tame Beast, the effect spell of 1515).
-- Sourced: the quest log text "Slay or subdue him"; Wowhead 881 comments 2010-11-24 [+47], 2011-01-04, 2011-03-05,
-- 2011-05-26, 2011-06-04 (mixed). Ours: the hook. To make it kill only, delete this row.
DELETE FROM `spell_script_names` WHERE `spell_id` = 13481 AND `ScriptName` = 'spell_northern_barrens_tame_echeyakee';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES (13481, 'spell_northern_barrens_tame_echeyakee');
