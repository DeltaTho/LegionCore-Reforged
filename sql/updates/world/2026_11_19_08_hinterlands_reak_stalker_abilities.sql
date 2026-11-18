-- The Hinterlands: The Reak (Skulk Rock rare) and the Silvermane Stalkers (Stalking the Stalkers 26223) cast their abilities.
-- Legion: both have AIName SmartAI and no smart_scripts rows, so they only melee (SmartAI ignores their creature_template_spell
-- lists: 8212 Black Sludge 7279 + Putrid Breath 21062, 2926 Infected Bite 7367).
-- Sourced: TDB 12.1.0 and 4.4.2 smart_scripts 8212 ids 0-1 and 2926 id 0 (identical, timers as there); as MoP 6d8f6c15 took them. Legion numbers: event 0
-- UPDATE_IC (initial min/max, repeat min/max), action 11 CAST, target 2 VICTIM, as TDB. 7279/7367 unchanged in 7.3.5; 21062's
-- second effect lowers Intellect in 7.3.5 where 5.4.8 lowered Spirit (aura 137 stat mask, misc B 8 vs 16): the 7.3.5 data, harmless.
-- Adds smart_scripts 8212 ids 0-1 and 2926 id 0 (none existed). AIName is already SmartAI on both.
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (8212,2926) AND `source_type`=0 AND `id` IN (0,1);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(8212,0,0,0,'',0,0,100,0,6000,8000,18000,24000,0,11,7279,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'The Reak - In Combat - Cast Black Sludge'),
(8212,0,1,0,'',0,0,100,0,4000,6000,28000,32000,0,11,21062,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'The Reak - In Combat - Cast Putrid Breath'),
(2926,0,0,0,'',0,0,100,0,4000,5000,17000,19000,0,11,7367,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Silvermane Stalker - In Combat - Cast Infected Bite');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (8212,2926);
