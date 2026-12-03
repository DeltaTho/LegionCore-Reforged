-- The Lost Isles, 24744 The Biggest Egg Ever: the Mechachicken drops his overload when pulled and lobs Deadly Egg Barrages.
-- What the player sees: a Mechachicken shorting out (71423) stops at once when attacked; in the fight he lobs his Deadly
-- Egg Barrage (71657, 2 s cast, about 14 fire damage in 8 yd in 7.3.5 data: bp 13) every 5-8 s.
-- Legion today: 38224 row 0 (AI_INIT) installs SmartAI template 1 (caster) with 71657 every 2 s. That template's cast row
-- runs only in event phase 1, which its MANA_PCT rows set from the creature's own power (SmartScript.cpp InstallTemplate
-- ~2902-2912, MANA_PCT ~3429): 38224 is unit_class 1 (rage), so the barrage runs at most when his rage is 15 %+, and then
-- every 2 s back to back. Nothing removes the overload (template addon aura 71423 on both spawns).
-- Sourced: comments 2010-12-07 ("egg barrage ... every 5 seconds or so", "every 5-8 seconds"), 2010-12-19 ("the animation
-- of him shorting out cancels immediately when you aggro"). Port of MoP 2026_12_12_40 (L3 F04), ids renumbered.
-- Kept: Legion's row 1 (death -> The Biggest Egg Ever 201977 for 30 s at his corpse).
-- Ours: the first barrage 5-8 s into the fight. An evade reloads the template addon auras (71423 back on), as before.
DELETE FROM `smart_scripts` WHERE `entryorguid` = 38224 AND `source_type` = 0 AND `id` IN (0, 2) AND `link` = 0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(38224,0,0,0,'',0,0,100,0,5000,8000,5000,8000,0,11,71657,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Mechachicken - In Combat - Cast Deadly Egg Barrage'),
(38224,0,2,0,'',4,0,100,0,0,0,0,0,0,28,71423,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Mechachicken - On Aggro - Remove Mechachicken Overload');
