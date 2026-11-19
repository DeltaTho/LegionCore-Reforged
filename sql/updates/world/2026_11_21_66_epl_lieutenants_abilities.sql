-- Eastern Plaguelands, Guardians of Stratholme (27525): Omasum Blighthoof 45867 and Karthis Darkrune 45868 use all four abilities of
-- their sniffed spell lists (Omasum Bloodworm 79893, Death and Decay 79887, Death Grip 79894, Heart Strike 79885; Karthis Chains of
-- Ice 79899, Frost Strike 79895, Howling Blast 79896, Icy Touch 79897).
-- Legion runs both on the generic AI over creature_template_spell (no AIName, no ScriptName), which lacked Heart Strike and Howling
-- Blast; the generic AI casts an instant damage spell every 10-20 s and an area spell every 15-30 s (UnitAI.cpp AISpellInfo).
-- Omasum's Death Grip was a bare dummy: spell_epl_lieutenant_death_grip (zone_eastern_plaguelands_darrowshire.cpp) pulls the target.
DELETE FROM `creature_template_spell` WHERE (`entry`=45867 AND `spell`=79885) OR (`entry`=45868 AND `spell`=79896);
INSERT INTO `creature_template_spell` (`entry`,`spell`,`difficultyMask`,`Difficulties`,`comment`) VALUES
(45867,79885,0,'','@Heart Strike'),
(45868,79896,0,'','@Howling Blast');

DELETE FROM `spell_script_names` WHERE `spell_id`=79894 AND `ScriptName`='spell_epl_lieutenant_death_grip';
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES (79894,'spell_epl_lieutenant_death_grip');
