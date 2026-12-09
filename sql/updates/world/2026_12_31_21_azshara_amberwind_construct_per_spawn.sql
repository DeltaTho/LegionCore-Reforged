-- Azshara: Lorekeeper Amberwind (14428 Amberwind's Journal) brings her Arcane Construct out after every spawn, not only
-- after the first one since the grid loaded.
--
-- What the player sees: 3-5 s after she spawns or respawns she casts Summon Arcane Construct 68990; every player who
-- comes to her finds her with the construct (Wowhead 2010-11-27: "she spawns with an arcane elemental").
-- Cause: 2026_12_30_54 made row 11 UPDATE_OOC with NOT_REPEATABLE | DONT_RESET (257). A respawn keeps the creature's
-- AI (Creature::Respawn, Creature.cpp:2876-2882 -> SmartAI::JustRespawned, SmartAI.cpp:615-625) and
-- SmartScript::OnReset (SmartScript.cpp:64-76) leaves a DONT_RESET row's runOnce set, so the row fired once per grid load.
-- Now: SMART_EVENT_RESPAWN (11) fires on the first spawn (SmartAI::InitializeAI, SmartAI.cpp:797-803, from
-- Creature::AddToWorld) and on every respawn (SmartAI::JustRespawned); it starts timed event 1 (3-5 s, once), and the
-- timed event casts 68990 on herself. The construct is her guardian and goes with her death (Unit::RemoveAllControlled).
-- Replaces smart_scripts 36594 id 11 (the UPDATE_OOC cast) and adds id 12.
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `AIName` = '' AND `ScriptName` = '' AND `entry` = 36594;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 36594 AND `source_type` = 0 AND `id` IN (11,12);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(36594,0,11,0,'',11,0,100,0,0,0,0,0,0,67,1,3000,5000,0,0,0,1,0,0,0,0,0,0,0,0,'Lorekeeper Amberwind - On Spawn and Respawn - Create Timed Event 1 (3-5 s)'),
(36594,0,12,0,'',59,0,100,0,1,0,0,0,0,11,68990,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Lorekeeper Amberwind - On Timed Event 1 - Cast Summon Arcane Construct');
