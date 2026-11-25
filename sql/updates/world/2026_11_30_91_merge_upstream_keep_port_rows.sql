-- Merge of upstream Titans-Project/LegionCore-Reforged main (2026-11-25): keep the port's rows that upstream's SQL replaces.
-- Upstream's files apply after ours at the first start (they were never applied here), so where they rewrite a row a zone
-- port fixed on purpose, the port's row is put back. Found by applying every new upstream world update to copies of the
-- tables and diffing the rows our updates touched; everything else upstream changes there is kept.

-- Krethis the Shadowspinner 12433 (Silverpine, 2026_11_14_70_silverpine_mob_abilities): upstream's Deathknell import
-- (2026_11_22_08) puts back the sniff's Stealth 1784, the 7.3.5 player spell; the port chose 84442, the creature Stealth
-- Legion's own 7th Legion Scout uses, on respawn and on reset. Rows as they were before the merge.
DELETE FROM `smart_scripts` WHERE `entryorguid` = 12433 AND `source_type` = 0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(12433,0,0,0,'',11,0,100,0,0,0,0,0,0,11,84442,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Krethis the Shadowspinner - On Respawn - Cast ''Stealth'''),
(12433,0,1,0,'',25,0,100,0,0,0,0,0,0,11,84442,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Krethis the Shadowspinner - On Reset - Cast ''Stealth'''),
(12433,0,2,0,'',9,0,100,0,0,30,12000,14500,0,11,12023,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Krethis the Shadowspinner - Within 0-30 Range - Cast ''Web'''),
(12433,0,3,0,'',0,0,100,0,5000,6000,17000,20000,0,11,13884,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Krethis the Shadowspinner - In Combat - Cast ''Withering Poison''');

-- Skitterweb Matriarch 44906 (Silverpine, 2026_11_14_11_silverpine_skitterweb_matriarch): she runs the C++
-- npc_silverpine_skitterweb_matriarch, which already casts Summon Spiderlings 87084 and Venom Splash 79607. The Deathknell
-- import gives her SmartAI rows for the same two spells; the C++ AI is picked first (CreatureAISelector), so the rows could
-- never run. AIName back to '' and the dead rows removed, so the data says what runs.
UPDATE `creature_template` SET `AIName` = '' WHERE `entry` = 44906 AND `ScriptName` = 'npc_silverpine_skitterweb_matriarch';
DELETE FROM `smart_scripts` WHERE `entryorguid` = 44906 AND `source_type` = 0;
