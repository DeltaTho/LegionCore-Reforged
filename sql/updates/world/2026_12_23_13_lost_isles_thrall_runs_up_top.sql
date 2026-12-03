-- The Lost Isles, 14326 Meet Me Up Top: Thrall runs up top.
-- On accepting 14326 in the captain's cabin of the Vengeance Wake the player casts 69079 "Summon The Warchief"
-- (quest_start_scripts, Legion's own): a Thrall 36622 appears beside him (personal summon, 30 s), says "I will see you up
-- top, <name>. Thank you again for my freedom!", runs out and up to the deck and is gone where the deck Thrall 36161 stands.
-- Was: 36622 had one row, RESPAWN -> talk to players within 30 yd, and stood still until his 30 s ran out.
-- The accept's SetQuestUpdate (Player.cpp ~19381) puts the player in mask 1024 (68421, spell_mmut_phase_controller) before
-- the queued start script summons Thrall (ScriptsStart, ~19439), so the summon inherits 1024; the phase row below only pins
-- it there (harmless if already 1024).
-- Sourced: wiki Meet Me Up Top ("Thrall runs up top"); 69079 (36622, 30 s); TDB 12.1 36161 at 980.924, 3823.16, 11.2704.
-- Ours: the run to the deck Thrall's spot by path finding and the despawn on arrival.
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 36622 AND `ScriptName` = '';
DELETE FROM `smart_scripts` WHERE `entryorguid` = 36622 AND `source_type` = 0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(36622,0,0,0,'',54,0,100,0,0,0,0,0,0,1,0,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Thrall - On Just Summoned - Say Line 0 to the summoner'),
(36622,0,1,0,'',54,0,100,0,0,0,0,0,0,44,1024,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Thrall - On Just Summoned - Set Phase Mask 1024 (the summoner''s phase once Meet Me Up Top is taken)'),
(36622,0,2,0,'',54,0,100,0,0,0,0,0,0,59,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Thrall - On Just Summoned - Set Run'),
(36622,0,3,0,'',54,0,100,0,0,0,0,0,0,69,1,0,0,0,0,0,8,0,0,0,0,980.924,3823.16,11.2704,0,'Thrall - On Just Summoned - Run up to the deck'),
(36622,0,4,0,'',34,0,100,0,8,1,0,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Thrall - On Reached the deck - Despawn');
