-- Hillsbrad Foothills: a rider in one of the five scene cameras sees the world and is hidden from everyone else
-- (Sludge Field Camera 89149, Orkus Camera 89970, Tarren Mill Camera 90714, Aid of the Frostwolf Camera 91354, Stormpike
-- Apocalypse Camera 91609: their quest invisibility would hide every creature from the rider; the script hides the rider
-- server-side instead and refreshes the rider's sight once the scene's phase is on)
DELETE FROM `spell_script_names` WHERE `spell_id` IN (89149,89970,90714,91354,91609) AND `ScriptName`='spell_hillsbrad_scene_camera_ride';
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(89149,'spell_hillsbrad_scene_camera_ride'),
(89970,'spell_hillsbrad_scene_camera_ride'),
(90714,'spell_hillsbrad_scene_camera_ride'),
(91354,'spell_hillsbrad_scene_camera_ride'),
(91609,'spell_hillsbrad_scene_camera_ride');
