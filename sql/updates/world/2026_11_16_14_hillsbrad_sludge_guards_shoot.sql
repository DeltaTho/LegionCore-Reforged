-- Hillsbrad Foothills, the Sludge Fields: the Sludge Guards shoot. The camp's guards 47786 (34, holding the lines against the
-- risen until Burnside Must Fall) had no AI and no spells and the finale's guards 48083 (Stillwater's, A Blight Upon the Land)
-- had SmartAI with only Blight Spray: both only fought in melee although they carry guns. MoP's rows (987 import, from the
-- Cataclysm data): Shoot 6660 every 2.3-3.9 s at the victim, closing in when out of range (cast flag 64, COMBAT_MOVE in both
-- cores). 6660 exists in 7.3.5 with no area limit (base points scaled). Added as 47786 id 0 (AIName SmartAI) and 48083 id 7 after
-- Legion's ids 0-6, which stay.
-- Not added: 47871, the dead guards lying in the fields (Legion: stand state dead, stunned and feigning death): they never fight.
DELETE FROM `smart_scripts` WHERE `entryorguid`=47786 AND `source_type`=0 AND `id`=0;
DELETE FROM `smart_scripts` WHERE `entryorguid`=48083 AND `source_type`=0 AND `id`=7;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(47786,0,0,0,0,0,100,0,0,0,2300,3900,11,6660,64,0,0,0,0,2,0,0,0,0,0,0,0,'Sludge Guard - In Combat - Cast Shoot'),
(48083,0,7,0,0,0,100,0,0,0,2300,3900,11,6660,64,0,0,0,0,2,0,0,0,0,0,0,0,'Sludge Guard - In Combat - Cast Shoot');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (47786,48083) AND `ScriptName`='';
