-- Burning Steppes, Assault on Dreadmaul Rock (28320 A / 28454 H) and Glory Amidst Chaos (28321 A / 28455 H): the Blackrock Invaders
-- 48432 shoot, and the ones that cower start no fight.
-- Before: 48432 had no AIName; the generic AI cast creature_template_spell 6660 Shoot, and every invader pulled on sight.
-- Sourced: Shoot in combat on the victim every 2.3-3.9 s (TDB 4.4.2 smart_scripts 48432 id 0, as MoP's row 0).
-- Ours (the user's ruling of 2026-11-20 on MoP; retail pulled with all of them): an invader that wears 78087 Cosmetic - Cower (the 160
-- cowering spawns of 2026_11_27_53, per-spawn addon) is set DEFENSIVE on its first out-of-combat update after each spawn / reset: it
-- fights back when hit but starts nothing (Legion calls MoveInLineOfSight only for AGGRESSIVE creatures, GridNotifiers.cpp:33).
-- The fighting invaders (no 78087) stay aggressive.
-- SmartAI ignores creature_template_spell, so Shoot moves into row 0; the creature_template_spell row stays (harmless).
UPDATE `creature_template` SET `AIName`='SmartAI', `ScriptName`='' WHERE `entry`=48432;
DELETE FROM `smart_scripts` WHERE `entryorguid`=48432 AND `source_type`=0 AND `id` IN (0,1);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(48432,0,0,0,0,0,100,0,0,0,2300,3900,0,11,6660,64,0,0,0,0,2,0,0,0,0,0,0,0,0,'Blackrock Invader - In Combat - Cast Shoot'),
(48432,0,1,0,1,0,100,1,0,0,0,0,0,8,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Blackrock Invader - Out of Combat (No Repeat) - Set React State Defensive (only the cowering ones: condition)');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=2 AND `SourceEntry`=48432 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,2,48432,0,0,1,1,78087,0,0,0,0,'','Blackrock Invader - set defensive only while it wears Cosmetic - Cower (Upper Body) Anim Kit');
