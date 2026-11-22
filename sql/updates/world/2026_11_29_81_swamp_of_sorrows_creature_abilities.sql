-- Swamp of Sorrows: the Lost Ones of Fallow Sanctuary, the Sorrow Spinners and the zone's rares fight with their abilities (Lost One
-- Hunters shoot and poison, Muckdwellers spread Plague Cloud, Seers drop Earthgrab Totems and a Healing Ward when hurt, Spinners
-- web and poison, Molt Thorn's Thorn Volley, Jade's Acid Breath, the Cook's Immolate and Knockdown, Gilmorian's strikes and gouge
-- and his flight at 15 %, the Chieftain's and Fingat's enrage, Forktongue's Dreamwatchers at 55 %) instead of standing in melee.
-- Legion (templates, smart_scripts and creature_template_spell read 2026-11-22; AI per CreatureAISelector / SmartAI):
-- - Lost One Hunter 759 (11 spawns), Muckdweller 760 (12), Seer 761 (8), Sorrow Spinner 858 (23), Molt Thorn 14448, Jade 1063,
--   Lost One Cook 1106, Fingat 14446 and Gilmorian 14447 have AIName SmartAI and no smart_scripts row: SmartAI ignores
--   creature_template_spell, so they cast nothing although their 7.x lists hold these spells (759 6660/8806, 760 3256,
--   761 4971/8376, 858 744/745, 14448 21748, 1063 12533, 1106 11428/11962, 14447 13579, 14446 3391/8599).
-- - Lost One Chieftain 763 has no AI and no list (melee only); Dreamwatcher Forktongue 5348 runs the generic AI on his list
--   (15114 Summon Illusionary Dreamwatchers cast from the pull at full health).
-- - Misty Grell 46950 (Firebolt), Purespring Elemental 46953 (Water Bolt, Water Spout), Shifting Mireglob 46997 (Poison Bolt,
--   Poison Shock) and Duskfang 47053 run the generic AI on their 7.x lists: from the pull at any health, and the cast-time bolts with
--   no cooldown get cooldown 0 (UnitAI.cpp ~200-227), so the casters chain-cast them. Harborage Guardian 47370 has no AI and no list.
--   (Hand-off H-1 from scope D: the Harborage / Splinterspear mobs.)
-- What the player sees now: TDB 4.4.2 smart_scripts row by row (TrinityCore's Cataclysm rows, the casts MoP's mobs use), with
-- TDB's timers. Every spell exists in 7.3.5 with the same effects (only damage values scaled: spell_diff 2026-11-22).
-- Enums by name, same numbers in Legion: events UPDATE_IC 0, HEALTH_PCT 2, RANGE 9, RESET 25; actions CAST 11, FLEE_FOR_ASSIST 25;
-- targets SELF 1, VICTIM 2, HOSTILE_RANDOM 5; cast flags TRIGGERED 0x02, COMBAT_MOVE 0x40; event flag NOT_REPEATABLE 0x01.
-- Ours: none for the rows (TDB rows as they are). The rares' spawns are in _80. Forktongue's Illusionary Dreamwatchers 9705
-- (15114 summons them through SummonProperties 1761: they take his faction but no level) are level 1-1 in Legion with no scaling
-- row: they get the zone's 40-60 scaling, delta 0 (TDB 12.1.0 creature_template_difficulty 9705 delta 0/0; mop_world level 55).
-- Also overwritten/new: creature_template_scaling 9705 (no row existed).
-- Legion rows overwritten: creature_template.AIName '' -> 'SmartAI' for 763, 5348, 46950, 46953, 46997, 47053, 47370 (no ScriptName;
-- their creature_template_spell lists stay, SmartAI no longer reads them; none holds a death cast). No smart_scripts row of these
-- entries exists in Legion (the DELETE removes nothing today; it keeps the file idempotent).
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (759,760,761,763,858,1063,1106,5348,14446,14447,14448,46950,46953,46997,47053,47370) AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid` IN (759,760,761,763,858,1063,1106,5348,14446,14447,14448,46950,46953,46997,47053,47370);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(759,0,0,0,'',0,0,100,0,0,0,2300,3900,0,11,6660,64,0,0,0,0,2,0,0,0,0,0,0,0,0,'Lost One Hunter - In Combat - Cast Shoot'),
(759,0,1,0,'',9,0,100,0,5,30,35000,45000,0,11,8806,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Lost One Hunter - Within 5-30 Range - Cast Poisoned Shot'),
(760,0,0,0,'',0,0,100,0,5000,6000,19000,27000,0,11,3256,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Lost One Muckdweller - In Combat - Cast Plague Cloud'),
(761,0,0,0,'',0,0,100,0,5000,8000,25000,37000,0,11,8376,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Lost One Seer - In Combat - Cast Earthgrab Totem'),
(761,0,1,0,'',2,0,100,1,0,40,0,0,0,11,4971,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'Lost One Seer - Between 0-40% Health - Cast Healing Ward (No Repeat)'),
(763,0,0,0,'',2,0,100,1,0,30,0,0,0,11,8599,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Lost One Chieftain - Between 0-30% Health - Cast Enrage (No Repeat)'),
(858,0,0,0,'',9,0,100,0,0,30,15000,25000,0,11,745,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Sorrow Spinner - Within 0-30 Range - Cast Web'),
(858,0,1,0,'',0,0,100,0,5000,5000,17000,19000,0,11,744,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Sorrow Spinner - In Combat - Cast Poison'),
(1063,0,0,0,'',0,0,100,0,5000,8000,12000,15000,0,11,12533,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Jade - In Combat - Cast Acid Breath'),
(1106,0,0,0,'',0,0,100,0,5000,6000,18000,22000,0,11,11962,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Lost One Cook - In Combat - Cast Immolate'),
(1106,0,1,0,'',0,0,100,0,10000,12000,12000,25000,0,11,11428,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Lost One Cook - In Combat - Cast Knockdown'),
(5348,0,0,0,'',2,0,100,1,0,55,0,0,0,11,15114,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Dreamwatcher Forktongue - Between 0-55% Health - Cast Summon Illusionary Dreamwatchers (No Repeat)'),
(14446,0,0,0,'',2,0,100,1,0,30,0,0,0,11,8599,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Fingat - Between 0-30% Health - Cast Enrage (No Repeat)'),
(14446,0,1,0,'',25,0,100,0,0,0,0,0,0,11,12787,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Fingat - On Reset - Cast Thrash'),
(14447,0,0,0,'',0,0,100,0,3000,5000,5000,8000,0,11,19472,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Gilmorian - In Combat - Cast Sinister Strike'),
(14447,0,1,0,'',0,0,100,0,7000,11000,9000,13000,0,11,13579,0,0,0,0,0,5,0,0,0,0,0,0,0,0,'Gilmorian - In Combat - Cast Gouge'),
(14447,0,2,0,'',2,0,100,1,0,15,0,0,0,25,1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,'Gilmorian - Between 0-15% Health - Flee For Assist (No Repeat)'),
(14448,0,0,0,'',0,0,100,0,8000,8000,25000,28000,0,11,21748,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Molt Thorn - In Combat - Cast Thorn Volley'),
(46950,0,0,0,'',0,0,100,0,0,0,3400,4700,0,11,36227,64,0,0,0,0,2,0,0,0,0,0,0,0,0,'Misty Grell - In Combat - Cast Firebolt'),
(46953,0,0,0,'',0,0,100,0,0,0,3400,4700,0,11,32011,64,0,0,0,0,2,0,0,0,0,0,0,0,0,'Purespring Elemental - In Combat - Cast Water Bolt'),
(46953,0,1,0,'',0,0,100,0,7000,8000,12000,15000,0,11,39207,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Purespring Elemental - In Combat - Cast Water Spout'),
(46997,0,0,0,'',0,0,100,0,0,0,3400,4700,0,11,21067,64,0,0,0,0,2,0,0,0,0,0,0,0,0,'Shifting Mireglob - In Combat - Cast Poison Bolt'),
(46997,0,1,0,'',9,0,100,0,0,5,15000,20000,0,11,22595,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Shifting Mireglob - Within 0-5 Range - Cast Poison Shock'),
(47053,0,0,0,'',4,0,100,0,0,0,0,0,0,11,75002,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Duskfang - On Aggro - Cast Leaping Rush'),
(47053,0,1,0,'',0,0,100,0,5000,8000,18000,20000,0,11,31289,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Duskfang - In Combat - Cast Claw'),
(47053,0,2,0,'',0,0,100,0,12000,14000,25000,28000,0,11,75930,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Duskfang - In Combat - Cast Mangle'),
(47370,0,0,0,'',0,0,100,0,0,0,2300,3900,0,11,95826,64,0,0,0,0,2,0,0,0,0,0,0,0,0,'Harborage Guardian - In Combat - Cast Shoot');
DELETE FROM `creature_template_scaling` WHERE `Entry`=9705;
INSERT INTO `creature_template_scaling` (`Entry`,`LevelScalingMin`,`LevelScalingMax`,`LevelScalingDeltaMin`,`LevelScalingDeltaMax`,`LevelScalingDuration`,`VerifiedBuild`) VALUES
(9705,40,60,0,0,0,0);
