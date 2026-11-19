-- Western Plaguelands, Hearthglen and Redpine Dell: Shadril leaves its Acid Cloud on its killer as it dies (Drudges... <Sigh>
-- 27157), and Moldfang uses its Pierce Armor (Unusual Behavior... Even For Gnolls 27152).
-- Before (Legion):
--  * Shadril 45156 has no AIName/ScriptName, so the generic AI cast its three creature_template_spell spells (Pierce Armor 86070,
--    Acid Cloud 86071, Leech Poison 86072) at random during the fight; 86071 is not castable-while-dead (SpellMisc attributes 0
--    0x80000), so the death cloud of the sources never happened.
--  * Moldfang 45155 has AIName SmartAI and no smart_scripts row: a SmartAI creature without rows casts nothing, so its Pierce
--    Armor (creature_template_spell 86070) was never used.
-- Sourced: both TDBs' death cast of 86071 on Shadril, Wowhead MoP Classic npc 45156 abilities (Pierce Armor, Acid Cloud, Leech
-- Poison) and npc 45155 (Pierce Armor); TDB 4.4.2 Moldfang SmartAI (Pierce Armor in combat 5-8 s, then 12-15 s).
-- Ours: Shadril's death cast targets the killer (SMART_EVENT_DEATH's invoker; triggered, flags 2), Leech Poison at 6-10 s then
-- every 15-20 s, Pierce Armor at 5-8 s then 12-15 s (one row: MoP's file kept two Pierce Armor rows from two imports).
-- Legion rows changed: creature_template 45156 AIName '' -> SmartAI (its generic casting is replaced by the three rows below);
-- 45155 gets its first smart_scripts row. No Legion smart_scripts row existed for either.
-- Ported-From: MoP 5.4.8 db6e0c30 "DB/SmartAI: Let Shadril cast Acid Cloud and Leech Poison in Drudges... <Sigh>"
UPDATE `creature_template` SET `AIName`='SmartAI', `ScriptName`='' WHERE `entry`=45156;
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (45155,45156) AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(45155,0,0,0,'',0,0,100,0,5000,8000,12000,15000,0,11,86070,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Moldfang - In Combat - Cast Pierce Armor'),
(45156,0,0,0,'',0,0,100,0,5000,8000,12000,15000,0,11,86070,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Shadril - In Combat - Cast Pierce Armor'),
(45156,0,1,0,'',6,0,100,0,0,0,0,0,0,11,86071,2,0,0,0,0,7,0,0,0,0,0,0,0,0,'Shadril - On Death - Cast Acid Cloud on Killer'),
(45156,0,2,0,'',0,0,100,0,6000,10000,15000,20000,0,11,86072,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Shadril - In Combat - Cast Leech Poison');
