-- Azshara: Makrinni Scrabblers and Scalebeard cast their spells in a fight.
-- Legion's SmartAI ignores creature_template_spell (only the generic AI of a template with no AIName casts that list), so the
-- Makrinni Scrabbler, which runs SmartAI for one row of its own, casts nothing in a fight although its spells are known
-- (creature_template.spell1-2) and MoP casts them (6d8f6c15, PR 15 abilities wave 1). The rows added take free ids; timings
-- as MoP's rows, cast flags 0. No row is deleted or overwritten.
-- Not here on purpose: Legashi 6200 / 6201 / 6202 (scope A4's file 2026_12_29_30, quest 14226) and Enslaved Son of Arkkoroc
-- 36868 (scope C1's file 2026_12_30_04).

-- Makrinni Scrabbler 6370 (id 1 is left alone: Legion's say-at-15 % row today, rewritten as the TDB flee row by scope A2's
-- file 2026_12_29_10)
DELETE FROM `smart_scripts` WHERE `source_type` = 0 AND `entryorguid` = 6370 AND `id` IN (2, 3, 4);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(6370,0,2,0,'',4,0,100,0,0,0,0,0,0,11,12548,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Makrinni Scrabbler - On Aggro - Cast ''Frost Shock'''),
(6370,0,3,0,'',0,0,100,0,2100,2300,6100,6300,0,11,20822,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Makrinni Scrabbler - In Combat - Cast ''Frostbolt'''),
(6370,0,4,0,'',2,0,100,1,0,20,0,0,0,11,11642,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Makrinni Scrabbler - Between 0-20% Health - Cast ''Heal'' (No Repeat)');

-- Scalebeard 13896 (rare, no AIName: the generic AI casts creature_template_spell; Fatal Bite 7938 sat only in spell1)
DELETE FROM `creature_template_spell` WHERE `entry` = 13896 AND `spell` = 7938;
INSERT INTO `creature_template_spell` (`entry`,`spell`,`difficultyMask`,`Difficulties`,`comment`) VALUES
(13896,7938,0,'','@Fatal Bite');
