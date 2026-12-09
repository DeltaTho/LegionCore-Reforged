-- Azshara: Survey the Lakeshore (14202). The Goblin Surveyor leaves with Escorting a Surveyor (hand-in, abandon, leaving
-- Lake Mennar), and a marker's survey credits only the player whose surveyor surveyed it (zone_azshara.cpp, S-A3e).
-- Legion had no script on these spells: North / West / East Survey Complete credited every player within their radius.
DELETE FROM `spell_script_names` WHERE `spell_id` IN (67570, 67585, 67586, 67587);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(67570, 'spell_azshara_escorting_a_surveyor'),
(67585, 'spell_azshara_survey_complete'),
(67586, 'spell_azshara_survey_complete'),
(67587, 'spell_azshara_survey_complete');
