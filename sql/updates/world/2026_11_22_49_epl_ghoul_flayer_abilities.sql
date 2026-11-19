-- Eastern Plaguelands: Gibbering Ghouls curse their foes' tongues in a fight and Diseased Flayers rise from the ground when they
-- spawn.
-- Legion: 8531 and 8532 run the C++ mobs_ghoul_flayer (zone_eastern_plaguelands.cpp:37-61, a ScriptedAI that only summons a
-- Darrowshire Spirit when a player kills them) and cast nothing; their creature_template_spell lists (8531 13338, 8532 12541)
-- are not used by a ScriptedAI.
-- Sourced: TDB 12.1.0 = 4.4.2 smart_scripts 8531 id 1 (Curse of Tongues 12889, 6-12 s then 22-28 s) and 8532 id 2 (Birth 26047
-- on respawn); MoP cb2eb3e4 the same rows. Both spells unchanged in 7.3.5.
-- DEPENDS ON scope G: these rows run only once G's 2026_11_22_22_epl_defenders_of_darrowshire_spirits.sql (MoP 8f3ea1aa,
-- 2026_11_14_74) gives 8531 / 8532 AIName SmartAI, ScriptName '' and the spirit-summon row id 0 (file name order applies it first). This file sets AIName itself (harmless while the ScriptName stays: ScriptName
-- wins) and touches only ids 1 / 2, so the two files can land in either order.
-- Legion rows: none removed or overwritten (no smart_scripts rows for 8531 / 8532 today); creature_template.AIName '' -> SmartAI.
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (8531,8532);
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND ((`entryorguid`=8531 AND `id`=1) OR (`entryorguid`=8532 AND `id`=2));
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(8531,0,1,0,'',0,0,100,0,6000,12000,22000,28000,0,11,12889,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Gibbering Ghoul - In Combat - Cast ''Curse of Tongues'''),
(8532,0,2,0,'',11,0,100,0,0,0,0,0,0,11,26047,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Diseased Flayer - On Respawn - Cast ''Birth''');
