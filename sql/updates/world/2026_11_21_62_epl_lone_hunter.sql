-- Eastern Plaguelands, I'm Not Supposed to Tell You This (27392): The Lone Hunter lies "dead" with Joseph's blade in its head, gets
-- up to fight and lies down again at home.
--
-- Sourced: comments OLD 2010-10-22 [+60], 2010-11-24, 2012-11-25 ("appearing dead", "just lying down", leaps up when you come
-- close); both TDBs' template addon "84910 81238" (Joseph's Hunting Blade, Cosmetic - State Dead) and their SmartAI rows 0-2
-- (Carnivorous Bite, Tendon Rip, Blood Howl on close; TDB 12.1 re-read). The spawn (126626: static, 120 s, TDB position) was already
-- right in Legion.
-- Before (Legion): no addon (no blade, no pose) and no AIName, so the generic AI cast the three list spells and Legion's own
-- smart_scripts rows 45450 0-2 (other timers, Blood Howl on a timer instead of on close, no source) were never loaded. They are
-- replaced here by the TDB rows.
-- Ours: rows 3-5. 81238 has no aura interrupt flags, so the pose is taken off on aggro and on evade (an evade reloads the addon at
-- once and he would glide home lying down) and put back on reaching home.
DELETE FROM `creature_template_addon` WHERE `entry`=45450;
INSERT INTO `creature_template_addon` (`entry`,`path_id`,`mount`,`bytes1`,`bytes2`,`emote`,`auras`) VALUES
(45450,0,0,0,1,0,'84910 81238');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=45450;
DELETE FROM `smart_scripts` WHERE `entryorguid`=45450 AND `source_type`=0 AND `id` IN (0,1,2,3,4,5);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(45450,0,0,0,'',0,0,100,0,5000,8000,15000,17000,0,11,32901,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'The Lone Hunter - In Combat - Cast Carnivorous Bite (TDB)'),
(45450,0,1,0,'',0,0,100,0,4000,4000,12000,12000,0,11,3604,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'The Lone Hunter - In Combat - Cast Tendon Rip (TDB)'),
(45450,0,2,0,'',9,0,100,0,0,8,15000,25000,0,11,3264,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'The Lone Hunter - Within 0-8 Range - Cast Blood Howl (TDB)'),
(45450,0,3,0,'',4,0,100,0,0,0,0,0,0,28,81238,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'The Lone Hunter - On Aggro - Remove Aura Cosmetic - State Dead (ours)'),
(45450,0,4,0,'',7,0,100,0,0,0,0,0,0,28,81238,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'The Lone Hunter - On Evade - Remove Aura Cosmetic - State Dead (ours)'),
(45450,0,5,0,'',21,0,100,0,0,0,0,0,0,75,81238,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'The Lone Hunter - On Reached Home - Add Aura Cosmetic - State Dead (ours)');
