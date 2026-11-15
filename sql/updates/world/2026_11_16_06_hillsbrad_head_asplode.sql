-- Hillsbrad Foothills, the Sludge Fields: Do the Right Thing (28189). Smashing a Human Seedling with the Shovel (89089, an
-- instakill that ignores IMMUNE_TO_PC through SPELL_ATTR8 0x80000000) also gives the shoveler Head Asplode 89142 ("You might want
-- to rethink your definition of 'right.'", 10 s; Spell.dbc tooltip, Wowhead comments "bash some heads to get the best buff
-- ever"). No TDB scripts it; applying it on the Shovel hit is ours (MoP 2026_11_03_30). Legion runs the entry script of 47872
-- (ids 0-3, the spellclick rescue): this adds id 4 and keeps 0-3.
DELETE FROM `smart_scripts` WHERE `entryorguid`=47872 AND `source_type`=0 AND `id`=4;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(47872,0,4,0,8,0,100,0,89089,0,0,0,75,89142,0,0,0,0,0,7,0,0,0,0,0,0,0,'Human Seedling - On Spellhit ''Shovel'' - Add Aura ''Head Asplode'' to Invoker');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=47872;
