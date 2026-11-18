-- Arathi Highlands: Kinelory takes her bear form on the sniff's timing, and the Vengeful Surges of Goggle Boggle cast Frost Nova
-- as well as their Splash.
-- Legion before: neither 2713 Kinelory nor 2776 Vengeful Surge has an AIName or ScriptName, so the generic AI casts their
-- creature_template_spell rows on a cd..2cd timer (UnitAI::FillAISpellInfo): Kinelory's Bear Form 4948 from 5-10 s into a
-- fight and again every 5-10 s; the Surges' Splash 78542 every 15-30 s (UWOW's row; neither TDB has a creature_template_spell
-- row for 2776, MoP's template lists Frost Nova), and no Frost Nova.
-- Sourced: TDB 4.4.2 smart_scripts as they are (TDB 12.1.0 has the same rows): Bear Form 1-3 s in, then every 30-38 s; Frost Nova
-- 1.4-7.3 s in, then every 25.6-32.3 s; the Surge attacks the Professor when summoned (npc_professor_phizzlethorpe also calls
-- AttackStart on it: harmless). Spells exist in 7.3.5 with their area unrestricted (spell_diff.py, area 45: base points scaled
-- only). Enums checked by name in Legion's SmartScriptMgr.h (events 0/54, actions 11/49, targets 1/2/19).
-- With SmartAI the creature_template_spell rows are ignored (kept, not deleted). Legion's Splash on the Surges is kept as a
-- SmartAI row (do no harm: UWOW's 7.x list, and no 7.x source says otherwise; the TDBs and MoP are 4.x/5.x evidence only), on
-- the generic AI's own cadence for it: cd..2cd with cd 15 s (UnitAI::FillAISpellInfo: area-targeting spell), first cast
-- scheduled at EnterCombat, target the victim (AggressorAI DoCast). The timer is Legion's, not a sniff's.
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` IN (2713,2776) AND `ScriptName` = '';
DELETE FROM `smart_scripts` WHERE `source_type` = 0 AND `entryorguid` IN (2713,2776);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(2713,0,0,0,'',0,0,100,0,1000,3000,30000,38000,0,11,4948,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Kinelory - In Combat - Cast ''Kinelory''s Bear Form'''),
(2776,0,0,0,'',0,0,100,0,1400,7300,25600,32300,0,11,14907,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Vengeful Surge - In Combat - Cast ''Frost Nova'''),
(2776,0,1,0,'',54,0,100,0,0,0,0,0,0,49,0,0,0,0,0,0,19,2768,0,0,0,0,0,0,0,'Vengeful Surge - Just Summoned - Start Attacking'),
(2776,0,2,0,'',0,0,100,0,15000,30000,15000,30000,0,11,78542,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Vengeful Surge - In Combat - Cast ''Splash'' (Legion creature_template_spell, generic AI cadence)');
