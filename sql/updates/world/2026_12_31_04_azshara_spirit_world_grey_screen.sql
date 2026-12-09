-- Azshara, 14389-14391 (Bear's Head spirit world): "Return me to life" at Anara takes the grey screen, pacify and silence
-- of Death? 2 94606 off with Death? 69812. Legion's SPELL_AURA_LINKED removal never took it off (effect mask 9 against
-- 94606's effects 0-2); the C++ spell_azshara_death_spirit_world (zone_azshara.cpp, S-B3) removes it.
DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_azshara_death_spirit_world';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(69812, 'spell_azshara_death_spirit_world');
