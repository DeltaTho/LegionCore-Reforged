-- Azshara, 14130 Friends Come In All Colors: Kalec 35867 helps the player across the bay.
-- Dossier A2-mountainfoot-and-kalec-crossing, port-table row 83 (MoP).
--
-- What the player sees: on accepting the quest Kalec says "You'll find Ergll to the northeast. This should help you
-- get across the bay more quickly." and the player can walk (or ride) on water for five minutes. Abandoning and
-- retaking the quest gives it again; a bystander gets nothing. Before: no line and a swim.
--
-- Sourced: Wowhead 2010-11-23 [+6] ("Kalec tells you ... and casts a 5-minute Water Walking effect on you ... works
-- while mounted too") and its reply [+2]; the line is broadcast text 50057 (hotfixes_legion, with frFR).
-- Ours (as on MoP): the spell. No TDB or sniff names it; 93395 Water Walking has the same effect, target and 300 s
-- in 7.3.5 as in 5.4.8 (spell_diff.py: no difference, no area limit).
-- Legion already has Kalec as the only starter (no Ergll starter to remove) and AIName SmartAI with no entry rows.
-- The entry rows also serve his two other spawns (250502, 146769131): the accept event fires only at the Kalec the
-- quest is taken from, and spawn 146769131 runs its own guid script instead.
-- Idempotent: DELETE + INSERT.
DELETE FROM `creature_text` WHERE `CreatureID` = 35867 AND `GroupID` = 0;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
(35867,0,0,'You''ll find Ergll to the northeast. This should help you get across the bay more quickly.',12,0,100,0,0,0,50057,0,0,0,'Kalec - on accepting 14130');

DELETE FROM `smart_scripts` WHERE `entryorguid` = 35867 AND `source_type` = 0 AND `id` IN (0, 1);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(35867,0,0,1,'',19,0,100,0,14130,0,0,0,0,1,0,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Kalec - On Quest 14130 Accepted - Say Line 0'),
(35867,0,1,0,'',61,0,100,0,0,0,0,0,0,11,93395,2,0,0,0,0,7,0,0,0,0,0,0,0,0,'Kalec - Linked - Cast Water Walking (5 min) on Invoker');
