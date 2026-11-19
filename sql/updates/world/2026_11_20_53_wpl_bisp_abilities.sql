-- Western Plaguelands, Hearthglen: Magus Bisp fights with his spells in Bagging Bisp (27154).
-- Before (Legion): Bisp 45152 has AIName SmartAI with four rows (faction on spawn, gossip -> faction 14, emote, attack) and no combat
-- rows: a SmartAI creature casts nothing else, so his creature_template_spell list (Arcane Blast 79868, Slow 79880, Arcane Explosion
-- 22938) was never used.
-- Sourced: TDB 12.1.0 (= 4.4.2) SmartAI of 45152 (Slow 5-8 s then 12-15 s; Arcane Blast every 3.4-4.7 s, cast flag 64 = combat
-- move; Arcane Explosion within 8 yd every 15-25 s), taken over from scope E's draft 2026_11_20_81 (E does not land it).
-- Ours: none. Legion's rows 0-3 are kept; the three rows are added as ids 4-6. No Legion row removed or changed.
-- LEGION-ONLY (scope E's ability audit).
DELETE FROM `smart_scripts` WHERE `entryorguid`=45152 AND `source_type`=0 AND `id` IN (4,5,6);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(45152,0,4,0,'',0,0,100,0,5000,8000,12000,15000,0,11,79880,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Magus Bisp - In Combat - Cast Slow'),
(45152,0,5,0,'',0,0,100,0,0,0,3400,4700,0,11,79868,64,0,0,0,0,2,0,0,0,0,0,0,0,0,'Magus Bisp - In Combat - Cast Arcane Blast'),
(45152,0,6,0,'',9,0,100,0,0,8,15000,25000,0,11,22938,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Magus Bisp - Within 0-8 yd - Cast Arcane Explosion');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=45152;
