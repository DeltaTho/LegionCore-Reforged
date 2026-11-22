-- Burning Steppes: five named quest targets fight with their sniffed abilities on TDB's timers: Ner'gosh the Shadow bolts behind his
-- demon armor, Whelptamer Akumi shoots, rapid-shoots and calls her whelps at 55 %, Terromath the Seared lashes, Minyoth breathes fire
-- and buffets, Tugnar Goremaw charges and whirls his blade.
-- Legion (read 2026-11-20): 47805, 48287, 48288, 48289, 48291 have neither AIName nor ScriptName and run the generic AI on their
-- creature_template_spell lists (cd..2cd from the pull at any health; Ner'gosh chain-casts Shadow Bolt with cooldown 0, Akumi calls her
-- whelps at full health).
-- Sourced: TDB 4.4.2 smart_scripts row by row (= MoP's PR-15 wave-1 rows 6d8f6c15 with TDB's timers). Every list spell is cast by a row
-- below except Tugnar's 91295 (the second Whirling Blade id, triggered).
-- Not here: Voodooist Timan 48100 and Gorlop 9176 (scope B gives them C++), Xi'lun 48312 / Neeralak 48314 / Thorg'izog 48316 (keep the
-- generic AI: their lists hold TDB's spells and scope D's _39 has Thorg'izog's combat line played by AggressorAI), Magma Lord Kolob 48156
-- (scope C's Trial by Magma event). These five are quest targets of scope A: if A writes combat rows for one, that entry's rows here go.
-- enum_map.py: events 0/1/2/4, action 11, targets 1/2/4/7 mean the same in Legion. spell_diff.py: all in 7.3.5, base points only.
-- Legion rows overwritten: creature_template.AIName '' -> SmartAI of the five entries. No smart_scripts row is deleted (none existed).
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `AIName`='' AND `ScriptName`='' AND `entry` IN (47805,48287,48288,48289,48291);
DELETE FROM `smart_scripts` WHERE `entryorguid`=47805 AND `source_type`=0 AND `id` IN (0,1);
DELETE FROM `smart_scripts` WHERE `entryorguid`=48287 AND `source_type`=0 AND `id` IN (0,1,2);
DELETE FROM `smart_scripts` WHERE `entryorguid`=48288 AND `source_type`=0 AND `id` IN (0);
DELETE FROM `smart_scripts` WHERE `entryorguid`=48289 AND `source_type`=0 AND `id` IN (0,1);
DELETE FROM `smart_scripts` WHERE `entryorguid`=48291 AND `source_type`=0 AND `id` IN (0,1);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(47805,0,0,0,'',0,0,100,0,0,0,3400,4700,0,11,9613,64,0,0,0,0,2,0,0,0,0,0,0,0,0,'Ner''gosh the Shadow - Cast Shadow Bolt (TDB)'),
(47805,0,1,0,'',1,0,100,0,500,1000,600000,600000,0,11,79934,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Ner''gosh the Shadow - Cast Demon Armor on Spawn (TDB, Demon Armor 79934 is also Legion''s template-addon aura)'),
(48287,0,0,0,'',0,0,100,0,0,0,2300,3900,0,11,74613,64,0,0,0,0,2,0,0,0,0,0,0,0,0,'Whelptamer Akumi - Cast Shoot (TDB)'),
(48287,0,1,0,'',0,0,100,0,7000,8000,14000,15000,0,11,83014,0,0,0,0,0,4,0,0,0,0,0,0,0,0,'Whelptamer Akumi - Cast Rapid Shot (TDB)'),
(48287,0,2,0,'',2,0,100,1,0,55,0,0,0,11,91297,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'Whelptamer Akumi - Cast Summon Whelps at 55% HP (TDB)'),
(48288,0,0,0,'',0,0,100,0,6500,8000,18000,19500,0,11,18543,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Terromath the Seared - Cast Flame Lash (TDB)'),
(48289,0,0,0,'',0,0,100,0,7000,8000,17000,18000,0,11,8873,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Minyoth - Cast Flame Breath (TDB)'),
(48289,0,1,0,'',0,0,100,0,5000,5500,12000,13500,0,11,32914,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Minyoth - Cast Wing Buffet (TDB)'),
(48291,0,0,0,'',4,0,100,0,0,0,0,0,0,11,22120,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Tugnar Goremaw - Cast Charge on Aggro (TDB)'),
(48291,0,1,0,'',0,0,100,0,8000,8000,17000,22000,0,11,91294,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Tugnar Goremaw - Cast Whirling Blade (TDB)');
