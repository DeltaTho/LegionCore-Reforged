-- Hillsbrad Foothills, the Sludge Fields: No One Here Gets Out Alive (28192) plays its camera tour. Legion's Warden Stillwater
-- (47781 SmartAI ids 0-1) said "There's trouble at the Sludge Fields..." himself and completed the quest on accept: no tour.
-- Now accepting casts Summon Sludge Fields Camera 89144 on the player (npc_hillsbrad_warden_stillwater_sludge); the camera 47928
-- (npc_hillsbrad_sludge_fields_camera, on the shared scene camera) seats the player (ride 89149, phase 326, already bound to
-- spell_hillsbrad_scene_camera_ride by 2026_11_16_95), shows the line to the rider only (BroadcastText 48139, frFR in
-- broadcast_text_locale), flies once round the fields and back, and Teleport to Sludge Fields Lab 89148 sets the player down in
-- front of Stillwater and completes the quest (its QUEST_COMPLETE effect). If the camera cannot come, the quest is completed at
-- once; a player whose tour was cut off gets it again from Stillwater's gossip.
-- Sourced: the spells (7.3.5 DB2 = 5.4.8), the camera start and end spot (TDB 4.4.2 spell_target_position 89144/89148), the line.
-- Ours: the path and timings (MoP 2026_10_28_44, f270499c, 65e8e19a); the end orientation (MoP's).
-- The camera had VehicleId 0, so 89144's vehicle summon could not seat anyone; Vehicle 1292 is 5.4.8's (one seat, 9016; in the
-- 7.3.5 DB2). 89144 (ImplicitTarget 17) and 89148 (effect 252, TargetB 17) are DEST_DB and had no spell_target_position: the camera
-- would come on the player and the end teleport would land the player where the camera let go. No movement row: the scene base
-- keeps the camera aloft itself.
-- Removes Legion rows: smart_scripts 47781 ids 0-1 (the accept line and credit; the camera says the line now). Legion's
-- creature_text 47781 group 0 and its frFR row stay (unused).
UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_hillsbrad_warden_stillwater_sludge' WHERE `entry`=47781;
DELETE FROM `smart_scripts` WHERE `entryorguid`=47781 AND `source_type`=0 AND `id` IN (0,1);

UPDATE `creature_template` SET `VehicleId`=1292, `AIName`='', `ScriptName`='npc_hillsbrad_sludge_fields_camera' WHERE `entry`=47928;
DELETE FROM `creature_text` WHERE `CreatureID`=47928 AND `GroupID`=0;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
(47928,0,0,'|cFFFFFFFFThere''s trouble at the Sludge Fields...|r',42,0,100,0,0,0,48139,0,0,0,'Sludge Fields Camera - No One Here Gets Out Alive (boss whisper to the rider)');

DELETE FROM `spell_target_position` WHERE `id` IN (89144,89148);
INSERT INTO `spell_target_position` (`id`,`target_map`,`target_position_x`,`target_position_y`,`target_position_z`,`target_orientation`) VALUES
(89144,0,-500.871,84.7197,56.0459,0),
(89148,0,-500.871,84.7197,56.0459,1.50011);
