-- Hillsbrad Foothills, Azurelode Mine: the Domesticated Mine Creepers leave the webbed humans alone, and fight the freed ones.
-- Cause: the Hillsbrad Miners 2269, Sentries 2270 and Foremen 2503 (56 spawns, all in zone 267, none without the web) are
-- webbed by Paralytic Poison 87969/87972/87973 from their creature_template_addon (a stun that breaks on damage or a spell
-- hit), with unit_flags 294912 and no IMMUNE_TO_NPC. Their faction 12 and the creepers' 68 are hostile in the 7.3.5
-- FactionTemplate, and every creeper idles 8-17 yd from a human, inside its aggro range: a creeper that moves attacks the
-- nearest web and frees it, which empties the mine of the webs Deep Mine Rescue (28156) needs Dumass to cut.
-- Now spell_hillsbrad_paralytic_poison gives a webbed human UNIT_FLAG_IMMUNE_TO_NPC while any of the three poisons is on and
-- takes it away with the last one, so a freed human is a normal target again; Dumass clears it on the human he goes for.
-- MoP: 2269 has IMMUNE_TO_NPC in its template (unit_flags 33280).
DELETE FROM `spell_script_names` WHERE `spell_id` IN (87969,87972,87973) AND `ScriptName`='spell_hillsbrad_paralytic_poison';
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(87969,'spell_hillsbrad_paralytic_poison'),
(87972,'spell_hillsbrad_paralytic_poison'),
(87973,'spell_hillsbrad_paralytic_poison');
