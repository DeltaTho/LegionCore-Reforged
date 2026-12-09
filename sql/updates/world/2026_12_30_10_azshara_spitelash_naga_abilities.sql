-- Azshara, Ruins of Eldarath (Extermination 14480): the Spitelash Enchantress and Battlemaster use their abilities.
-- Both templates had SmartAI rows and an empty AIName, so nothing ever ran (dormant SmartAI).
--
-- Spitelash Enchantress 7886: channels Arcane Missiles 34446 (5 s, one bolt 34447 a second), flees for help at 15 %
-- health and slows a victim within 20 yd. Sourced: TDB 12.1 and 4.4.2 rows 7886/0/0-2 (MoP ledger 160).
-- The 15 rows it replaces (ids 0-14) are an old EventAI conversion that never ran: they cast the single triggered bolt
-- 34447, flee only after running out of mana (the 15 % health row is tied to event phase 2) and call a creature_text
-- group that does not exist. Ours: Slow runs in every event phase (the TDB row asks for phase 1, which nothing sets).
DELETE FROM `smart_scripts` WHERE `entryorguid` = 7886 AND `source_type` = 0 AND `id` BETWEEN 0 AND 14;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(7886,0,0,0,'',0,0,100,0,0,0,3400,4700,0,11,34446,64,0,0,0,0,2,0,0,0,0,0,0,0,0,'Spitelash Enchantress - In Combat - Cast ''Arcane Missiles'''),
(7886,0,1,0,'',2,0,100,1,0,15,0,0,0,25,1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,'Spitelash Enchantress - Between 0-15% Health - Flee For Assist (No Repeat)'),
(7886,0,2,0,'',9,0,100,0,0,20,9000,13000,0,11,38663,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Spitelash Enchantress - Within 0-20 Range - Cast ''Slow''');

-- Spitelash Battlemaster 7885: Charge 22120 on aggro, Throw 38556 at 5-35 yd (Legion's own two rows, same as both TDBs).
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` IN (7885, 7886) AND `AIName` = '' AND `ScriptName` = '';

-- Both run at the speed of both TDBs (1.14286); 1 was the imported base value no sniff has.
UPDATE `creature_template` SET `speed_run` = 1.14286 WHERE `entry` IN (7885, 7886) AND `speed_run` = 1;

-- Taste of Blood 213738 and The Maw Must Feed 215377 (Legion-era spells) in their generic-AI spell lists are import
-- residue: neither TDB nor any source gives them to a Spitelash naga. AggressorAI read this table while the
-- templates had no AIName; SmartAI does not. Charge, Throw and Slow stay listed.
DELETE FROM `creature_template_spell` WHERE `entry` IN (7885, 7886) AND `spell` IN (213738, 215377);
