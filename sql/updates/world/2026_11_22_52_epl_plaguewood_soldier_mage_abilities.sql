-- Eastern Plaguelands, the Plaguewood: Scourge Soldiers strike and Cursed Mages cast Arcane Bolt.
-- Legion: 8523 and 8524 have AIName SmartAI and no combat rows, so they melee only (SmartAI ignores creature_template_spell:
-- 8523 Strike 11976, 8524 Arcane Bolt 20829 / Tainted Mind 16567). Scope G's 2026_11_22_23 gives 8524 its row id 1 (Tainted
-- Mind on death); this file adds id 0 only and does not touch id 1.
-- Sourced: TDB 12.1.0 = 4.4.2 smart_scripts 8523 id 0 (Strike, 5-8 s then 12-15 s, victim) and 8524 id 0 (Arcane Bolt, 2-4 s,
-- victim, cast flag 64 COMBAT_MOVE). Both spells exist in 7.3.5 (spell_diff: Arcane Bolt base points only). Ours: nothing.
-- Not here: Cannibal Ghoul 8530 (scope G owns its rows 0 / 1): neither TDB nor mop_world has a combat row for it; its only
-- listed spell, Health Funnel 16569, is a channel that heals an ally from its own health (no sourced timer or target), so it
-- is left to melee.
-- Legion rows: none removed (no rows with these keys today); AIName is already SmartAI on both.
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `id`=0 AND `entryorguid` IN (8523,8524);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(8523,0,0,0,'',0,0,100,0,5000,8000,12000,15000,0,11,11976,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Scourge Soldier - In Combat - Cast ''Strike'''),
(8524,0,0,0,'',0,0,100,0,0,0,2000,4000,0,11,20829,64,0,0,0,0,2,0,0,0,0,0,0,0,0,'Cursed Mage - In Combat - Cast ''Arcane Bolt''');
