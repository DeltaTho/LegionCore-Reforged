-- Eastern Plaguelands, Fiona's Caravan: the caravan buff the player chose last comes back when he enters the zone again.
-- DATA HALF of spell_epl_caravan_buff / player_epl_caravan_buff (zone_eastern_plaguelands_caravan.cpp): the eight buffs
-- 85612-85619 (zone-limited, AreaGroup 25) store their number in the tracking quests 27552-27554 when they are applied.
DELETE FROM `spell_script_names` WHERE `spell_id` BETWEEN 85612 AND 85619 AND `ScriptName`='spell_epl_caravan_buff';
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(85612,'spell_epl_caravan_buff'),(85613,'spell_epl_caravan_buff'),(85614,'spell_epl_caravan_buff'),(85615,'spell_epl_caravan_buff'),
(85616,'spell_epl_caravan_buff'),(85617,'spell_epl_caravan_buff'),(85618,'spell_epl_caravan_buff'),(85619,'spell_epl_caravan_buff');
