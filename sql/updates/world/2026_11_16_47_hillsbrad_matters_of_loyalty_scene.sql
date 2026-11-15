-- Hillsbrad Foothills: Matters of Loyalty plays its scene. Accepting it from Voggah Deathgrip seats the player in the Aid of the
-- Frostwolf Camera: Captain Galvangar pushes Drek'Thar in his wheelchair out of the Alterac Valley tunnel, Drek'Thar refuses the
-- Forsaken the Frostwolf clan's aid, and the player is set down in front of Voggah with the quest complete. Goes with
-- npc_hillsbrad_voggah_deathgrip, npc_hillsbrad_aid_of_the_frostwolf_camera, npc_hillsbrad_drekthar_wheelchair and
-- npc_hillsbrad_cloned_image (zone_hillsbrad_stormpike.cpp) on the shared scene camera (zone_hillsbrad_scene.cpp; the ride aura
-- 91354 is bound by 2026_11_16_95).
--
-- Legion before this file: accepting Matters of Loyalty completed it at once with no scene (Voggah's SmartAI row 0 made the player
-- cast Cancel Cinematic 91358, whose QUEST_COMPLETE did the rest; with no spell_target_position its teleport landed on the player).
-- Replaces Legion's smart_scripts 13817 id 0 (that instant completion; Voggah keeps AIName SmartAI). The camera and actors had no
-- vehicle (VehicleId 0 seats nobody).
-- Sourced: the spells and summon properties (91356 -> 91354 + 90717, 91358; 7.3.5 DB2 = 5.4.8), the vehicles of Galvangar 1367 and
-- the wheelchair 1363 (5.4.8 world data; their seats in the 7.3.5 DB2), Drek'Thar's lines (broadcast 49089-49100, frFR in
-- hotfixes_legion). Ours (MoP 5.4.8): the camera's vehicle 1368 (no source gives the camera one), the end spot, the wheels.
UPDATE `creature_template` SET `ScriptName`='npc_hillsbrad_voggah_deathgrip' WHERE `entry`=13817;
DELETE FROM `smart_scripts` WHERE `entryorguid`=13817 AND `source_type`=0 AND `id`=0;

UPDATE `creature_template` SET `VehicleId`=1368,`AIName`='',`ScriptName`='npc_hillsbrad_aid_of_the_frostwolf_camera' WHERE `entry`=48986;
UPDATE `creature_template` SET `VehicleId`=1367,`AIName`='',`ScriptName`='npc_hillsbrad_scene_actor' WHERE `entry`=48980;
UPDATE `creature_template` SET `VehicleId`=1363,`AIName`='',`ScriptName`='npc_hillsbrad_drekthar_wheelchair' WHERE `entry`=48971;
UPDATE `creature_template` SET `AIName`='',`ScriptName`='npc_hillsbrad_scene_actor' WHERE `entry` IN (48969,48970);
UPDATE `creature_template` SET `AIName`='',`ScriptName`='npc_hillsbrad_cloned_image' WHERE `entry`=48700;

-- Cancel Cinematic sets the player down in front of Voggah (ours). Legion's spell_target_position has no effIndex.
DELETE FROM `spell_target_position` WHERE `id`=91358;
INSERT INTO `spell_target_position` (`id`,`target_map`,`target_position_x`,`target_position_y`,`target_position_z`,`target_orientation`) VALUES
(91358,0,371.14,-1000.64,109.35,4.7298);

-- Drek'Thar's lines, to the scene's player only (TalkToPlayer)
DELETE FROM `creature_text` WHERE `CreatureID`=48969;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
(48969,0,0,'So you have come seeking our aid?',12,0,100,0,0,0,49089,0,0,0,'Drek''Thar - Matters of Loyalty'),
(48969,1,0,'%s coughs.',16,0,100,0,0,0,49090,0,0,0,'Drek''Thar - Matters of Loyalty'),
(48969,2,0,'I... *cough* I have been alive for a very long time. In that time I have seen and done terrible things.',12,0,100,0,0,0,49091,0,0,0,'Drek''Thar - Matters of Loyalty'),
(48969,3,0,'Things that still keep me awake at night.',12,0,100,0,0,0,49092,0,0,0,'Drek''Thar - Matters of Loyalty'),
(48969,4,0,'But these terrible things that I have done and the people that I have harmed - I know them... I face them... and I feel remorse for them.',12,0,100,0,0,0,49093,0,0,0,'Drek''Thar - Matters of Loyalty'),
(48969,5,0,'But the Forsaken. *cough* What do they feel?',12,0,100,0,0,0,49094,0,0,0,'Drek''Thar - Matters of Loyalty'),
(48969,6,0,'They ravage the land and destroy everything that they touch. How many lives have been lost to their vile poisons?',12,0,100,0,0,0,49095,0,0,0,'Drek''Thar - Matters of Loyalty'),
(48969,7,0,'How many innocents have fallen before the Forsaken war machine?',12,0,100,0,0,0,49096,0,0,0,'Drek''Thar - Matters of Loyalty'),
(48969,8,0,'Countless... countless lives... *cough*',12,0,100,0,0,0,49097,0,0,0,'Drek''Thar - Matters of Loyalty'),
(48969,9,0,'Yes... I have done terrible things, but nothing could ever be as terrible as lending aid to the Forsaken.',12,0,100,0,0,0,49098,0,0,0,'Drek''Thar - Matters of Loyalty'),
(48969,10,0,'You go back to that spineless orc who would not come see me and you tell him that the Frostwolf clan will not aid the Forsaken. Not now, not ever!',12,0,100,0,0,0,49099,0,0,0,'Drek''Thar - Matters of Loyalty'),
(48969,11,0,'BEGONE!',14,0,100,0,0,0,49100,0,0,0,'Drek''Thar - Matters of Loyalty');
