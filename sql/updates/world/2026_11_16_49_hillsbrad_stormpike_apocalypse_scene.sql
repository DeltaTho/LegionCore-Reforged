-- Hillsbrad Foothills: Stormpike Apocalypse can be completed and plays its scene. Accepting it from High Warlord Cromush seats the
-- player in the Stormpike Apocalypse Camera: at Gavin's Naze Lieutenant Jan Lagrave asks Magruder to defuse the pocket-nuke and
-- Magruder runs, the nuke goes off, the camera pulls back over the Headland, Corrahn's Dagger and Sofera's Naze watching each nuke go
-- off, the player is set down in front of Cromush with the quest complete, and Cromush tells them "LOK'TAR! HILLSBRAD IS OURS!".
-- Goes with npc_hillsbrad_stormpike_apocalypse_camera and npc_hillsbrad_high_warlord_cromush (zone_hillsbrad_stormpike.cpp) on the
-- shared scene camera (the ride aura 91609 is bound by 2026_11_16_95).
--
-- Legion before this file: Stormpike Apocalypse (SpecialFlags 2, no objectives) had nothing that could complete it: no script, no
-- SmartAI row, the camera without a vehicle. Its links (after both Breaking the Hand and Domination) ship with the Headland file.
-- Sourced: the spells (91608 -> 91609, 91607, 91617; 7.3.5 DB2 = 5.4.8), the actors, the seats of Vehicle 1379 and their
-- CameraModes, the lines (broadcast 49249-49252 and 49255, frFR in hotfixes_legion). Ours (MoP 5.4.8): the camera's vehicle 1379
-- (no source gives the camera one), the end spot, the yell sent to the returning player alone (a world NPC's yell reaches everyone around),
-- and Global Thermonuclear War kept to the scene's nukes and engineers (no condition in any source; it is an area spell of 15000
-- damage and a knockback).
UPDATE `creature_template` SET `VehicleId`=1379,`AIName`='',`ScriptName`='npc_hillsbrad_stormpike_apocalypse_camera' WHERE `entry`=49152;
UPDATE `creature_template` SET `AIName`='',`ScriptName`='npc_hillsbrad_scene_actor' WHERE `entry` IN (49153,49165,49166,49168,49169,49171);

-- Cancel Cinematic sets the player down in front of Cromush (ours)
DELETE FROM `spell_target_position` WHERE `id`=91607;
INSERT INTO `spell_target_position` (`id`,`target_map`,`target_position_x`,`target_position_y`,`target_position_z`,`target_orientation`) VALUES
(91607,0,-17.96,-922.06,54.88,4.7822);

-- Global Thermonuclear War 91617 (area entry, 15000 damage + knockback): only the scene's nukes and the two engineers.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=91617;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,3,91617,0,0,31,0,3,49153,0,0,0,'','Global Thermonuclear War - Goblin Pocket-Nuke'),
(13,3,91617,0,1,31,0,3,49168,0,0,0,'','Global Thermonuclear War - Goblin Pocket-Nuke'),
(13,3,91617,0,2,31,0,3,49169,0,0,0,'','Global Thermonuclear War - Goblin Pocket-Nuke'),
(13,3,91617,0,3,31,0,3,49171,0,0,0,'','Global Thermonuclear War - Goblin Pocket-Nuke'),
(13,3,91617,0,4,31,0,3,49165,0,0,0,'','Global Thermonuclear War - Magruder'),
(13,3,91617,0,5,31,0,3,49166,0,0,0,'','Global Thermonuclear War - Lieutenant Jan Lagrave');

-- Global Thermonuclear War hits only the actors of its own scene (another player's personal nukes stand on the same spots)
DELETE FROM `spell_script_names` WHERE `spell_id`=91617 AND `ScriptName`='spell_hillsbrad_global_thermonuclear_war';
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES (91617,'spell_hillsbrad_global_thermonuclear_war');

-- The scene's lines, to the scene's player only (TalkToPlayer); Cromush's groups 20-26 belong to the Southshore section
DELETE FROM `creature_text` WHERE `CreatureID` IN (49165,49166);
DELETE FROM `creature_text` WHERE `CreatureID`=48545 AND `GroupID`=10;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
(49166,0,0,'Ye can defuse it, right Magruder?!',12,0,100,0,0,0,49249,0,0,0,'Lieutenant Jan Lagrave - Stormpike Apocalypse'),
(49165,0,0,'Holy... What in the hell is this?',12,0,100,0,0,0,49250,0,0,0,'Magruder - Stormpike Apocalypse'),
(49165,1,0,'Are you kidding me? Look at all this crap! There''s like a million wires. I''m a three wire kind of guy...',12,0,100,0,0,0,49251,0,0,0,'Magruder - Stormpike Apocalypse'),
(49165,2,0,'RUN!!!!!!',14,0,100,0,0,0,49252,0,0,0,'Magruder - Stormpike Apocalypse'),
(48545,10,0,'LOK''TAR! HILLSBRAD IS OURS!',14,0,100,0,0,0,49255,0,0,0,'High Warlord Cromush - Stormpike Apocalypse (to the returning player alone)');
