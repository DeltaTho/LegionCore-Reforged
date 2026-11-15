-- Hillsbrad Foothills: March of the Stormpike plays its scene. Accepting it from High Warlord Cromush seats the player in the Tarren
-- Mill Camera, which flies over the four fingers of Hillsbrad while the narration names each and what the Stormpike do there, and
-- sets the player down in front of Cromush with the quest complete. Goes with npc_hillsbrad_high_warlord_cromush and
-- npc_hillsbrad_tarren_mill_camera (zone_hillsbrad_stormpike.cpp) on the shared scene camera (the ride aura 90714 is bound by
-- 2026_11_16_95).
--
-- Legion before this file: accepting March of the Stormpike completed it at once with no scene (Cromush's SmartAI row 0 made the
-- player cast Cancel Cinematic 90711; with no spell_target_position its teleport landed on the player). Replaces Legion's
-- smart_scripts 48545 id 0 (that instant completion; Cromush keeps AIName SmartAI). The camera had no vehicle.
-- Sourced: the spells (90713 -> 90714, 90711; 7.3.5 DB2 = 5.4.8), the seats of Vehicle 1343 and their CameraModes, the narration
-- (broadcast 48893-48909, frFR in hotfixes_legion). Ours (MoP 5.4.8): the camera's vehicle 1343 (no source gives the camera one;
-- an unused 7.3.5 camera vehicle whose four seats carry the scene's four CameraModes) and the end spot.
UPDATE `creature_template` SET `ScriptName`='npc_hillsbrad_high_warlord_cromush' WHERE `entry`=48545;
DELETE FROM `smart_scripts` WHERE `entryorguid`=48545 AND `source_type`=0 AND `id`=0;

UPDATE `creature_template` SET `VehicleId`=1343,`AIName`='',`ScriptName`='npc_hillsbrad_tarren_mill_camera' WHERE `entry`=48696;

-- Cancel Cinematic sets the player down in front of Cromush (ours)
DELETE FROM `spell_target_position` WHERE `id`=90711;
INSERT INTO `spell_target_position` (`id`,`target_map`,`target_position_x`,`target_position_y`,`target_position_z`,`target_orientation`) VALUES
(90711,0,-17.96,-922.06,54.88,4.7822);

-- The narration, a raid boss emote to the scene's player only (TalkToPlayer)
DELETE FROM `creature_text` WHERE `CreatureID`=48696;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
(48696,0,0,'|cFFFFFFFFSofera''s Naze, the first of the four fingers of Hillsbrad.|r',41,0,100,0,0,0,48893,0,0,0,'Tarren Mill Camera - March of the Stormpike'),
(48696,1,0,'|cFFFFFFFFThe Stormpike have enlisted the help of SI:7 operatives. This is their scouting outpost.|r',41,0,100,0,0,0,48904,0,0,0,'Tarren Mill Camera - March of the Stormpike'),
(48696,2,0,'|cFFFFFFFFCorrahn''s Dagger, the second of the four fingers of Hillsbrad.|r',41,0,100,0,0,0,48901,0,0,0,'Tarren Mill Camera - March of the Stormpike'),
(48696,3,0,'|cFFFFFFFFThe Stormpike are using this as a forward base camp for their soldiers.|r',41,0,100,0,0,0,48906,0,0,0,'Tarren Mill Camera - March of the Stormpike'),
(48696,4,0,'|cFFFFFFFFThe Headland, the third of the four fingers of Hillsbrad.|r',41,0,100,0,0,0,48902,0,0,0,'Tarren Mill Camera - March of the Stormpike'),
(48696,5,0,'|cFFFFFFFFThey train their military here, teaching them new and exciting ways to kill us.|r',41,0,100,0,0,0,48907,0,0,0,'Tarren Mill Camera - March of the Stormpike'),
(48696,6,0,'|cFFFFFFFFGavin''s Naze, the fourth and final finger of Hillsbrad.|r',41,0,100,0,0,0,48903,0,0,0,'Tarren Mill Camera - March of the Stormpike'),
(48696,7,0,'|cFFFFFFFFMost well protected of the fingers. Their terrible siege engines are assembled here.|r',41,0,100,0,0,0,48908,0,0,0,'Tarren Mill Camera - March of the Stormpike'),
(48696,8,0,'|cFFFFFFFFTogether the fingers represent the grasp of Stormpike closing upon us. They must be destroyed.|r',41,0,100,0,0,0,48909,0,0,0,'Tarren Mill Camera - March of the Stormpike');
