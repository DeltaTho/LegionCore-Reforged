-- Azshara: Bear's Head - a fall from the plateau does no harm (Safe Fall 82655 for everybody in Bear's Head 1224, cast
-- again by spell_azshara_bears_head_safe_fall when it runs out or is clicked off there).
-- Legion had no spell_area row for 82655: only 68744's trigger (Ambitious Reach) gave it, for ten minutes.
-- Xylem's Tower is area 8495 in 7.3.5 (a WMO area) and outside the spell's AreaGroup 2103: no row there, the cast would fail.
DELETE FROM `spell_area` WHERE `spell` = 82655 AND `area` = 1224;
INSERT INTO `spell_area` (`spell`,`area`,`quest_start`,`quest_end`,`aura_spell`,`racemask`,`classmask`,`active_event`,`gender`,`autocast`,`quest_start_status`,`quest_end_status`) VALUES
(82655,1224,0,0,0,0,0,0,2,1,0,0);
DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_azshara_bears_head_safe_fall';
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(82655,'spell_azshara_bears_head_safe_fall');
