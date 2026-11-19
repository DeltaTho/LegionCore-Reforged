-- Western Plaguelands, Val'kyr Incursion 27201, Brother Against Brother 27202 and Aradne 27204 (Alliance): Thurman Grant's
-- minutemen fight beside the player in Andorhal, one of them with a pet bar.
-- Legion before: the player fought alone; nothing used the Farmers' Militia aura 84480 or its minuteman summons.
-- Sourced: quest texts ("bring some of these minutemen with you", "take some of my minutemen with you", "Bring some of Grant's men
-- with you"); Wowhead (2010-12-02) on 27202 "You get several farmers/militia to help you. They come complete with a pet bar", on
-- 27204 "you get several militia just like with the previous quest"; 7.3.5 DB2 84480 "Farmers' Militia" (dummy aura, as Combat
-- Training 84460) beside the minuteman summons 84452 (pet) and 84456-84458.
-- Ours (as MoP b7f658ea): 84480 runs scope C's Combat Training companion script (spell_wpl_combat_training_minutemen,
-- zone_wpl_felstone_hearthglen.cpp: four minutemen 45231-45234, the first as a pet, summoned directly, defensive, assisting the
-- player), granted in Andorhal (area 193) while one of the three quests is in the log. 27201 and 27202 are held together: each row
-- names the other as quest_end with every status but available/unavailable (107), because this core re-checks only the spell_area
-- rows keyed on the quest that changed, so handing one in would otherwise drop the militia of the other.
-- Inserts spell_script_names 84480 and spell_area 84480 (area 193) x3; nothing existed, nothing is removed.
DELETE FROM `spell_script_names` WHERE `spell_id`=84480 AND `ScriptName`='spell_wpl_combat_training_minutemen';
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES (84480,'spell_wpl_combat_training_minutemen');

DELETE FROM `spell_area` WHERE `spell`=84480 AND `area`=193;
INSERT INTO `spell_area` (`spell`,`area`,`quest_start`,`quest_end`,`aura_spell`,`racemask`,`classmask`,`active_event`,`gender`,`autocast`,`quest_start_status`,`quest_end_status`) VALUES
(84480,193,27201,27202,0,0,0,0,2,1,10,107),
(84480,193,27202,27201,0,0,0,0,2,1,10,107),
(84480,193,27204,0,0,0,0,0,2,1,10,0);
