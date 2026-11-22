-- Burning Steppes: the zone's mobs and rares fight with their abilities on the sniffed timers (Blackrock casters bolt and curse,
-- soldiers block and revenge, ogres shout as they charge in, dragonkin cleave and breathe fire, worgs bite and howl, flamekin spit and
-- enrage, Obsidian Elementals reflect spells below 40 %), instead of standing in melee or chain-casting their list from the pull.
-- Legion (templates, smart_scripts and creature_template_spell read 2026-11-20; AI per CreatureAISelector / SmartAI):
-- - 25 spawned entries have AIName SmartAI and no combat row (SmartAI ignores creature_template_spell, so they cast nothing):
--   Blackrock Soldier 7025, Sorcerer 7026, Slayer 7027, Warlock 7028, Firegut Ogre Mage 7034, Brute 7035, Thaurissan Spy 7036,
--   Firewalker 7037, Agent 7038, Black Dragonspawn 7040, Black Wyrmkin 7041, Flamescale Broodling 7049, Quarry Slave 8917, Ember Worg
--   9690, Giant Ember Worg 9697, Smolderthorn Assassin 48119, Volchan 10119, Opus 10262 (silent parrot) and the rares; War Reaver 7039,
--   the Flamekin 9776/9778/9779 and Sergeant 48201 have only Legion's death / quest rows.
-- - 9 have neither AIName nor ScriptName and run the generic AI (every list spell on a cd..2cd timer from the pull, at any health;
--   a cast-time spell without cooldown gets cooldown 0 and is chain-cast): Obsidian / Greater Obsidian Elemental 7031/7032 (their
--   Obsidian Reflection at full health), Blackrock Worg 7055, Venomous Scorpid 9691, Blackrock Whelper 47782, Smolderthorn Shaman
--   48118, Firegut Reaver 48120, Firegut Flamespeaker 48121 (whose list also holds Unmask 89596) and Blackrock Necromancer 48413.
-- - Blackrock Tracker 615 and Blackrock Summoner 4463 (one zone-46 spawn each in Blackrock Pass, 38864 / 95557; 26 more 615 in
--   Redridge) are silent SmartAI too; their TDB rows are entry-wide, so the Redridge spawns gain them as well (Redridge not yet ported).
-- What the player sees now: TDB 4.4.2 smart_scripts row by row (the rows MoP's PR-15 waves 6d8f6c15 / d9db430a / d012613c took, with
-- TDB's timers, not the PR's), the ogres' aggro lines (BroadcastText 1925-1927), the Flamekin Rager's enrage emote (38630) and Opus'
-- chatter every 55-65 s (5539-5546); all broadcast texts are in hotfixes_legion with their locales.
-- Death casts: Taste of Blood 213738 and Hunter's Rush 223971 are in these entries' Legion lists; the generic AI casts them only on the
-- killer at death, kept that way (event 6, target 7, cast flags 34), as the Hillsbrad/Arathi/EPL/SG ports did.
-- Ours (differences from TDB): Blackrock Soldier's Improved Blocking is 3248 (TDB's 48153 is Guardian Spirit in 7.3.5) and its Revenge
-- 12170 (Legion list; timers of TDB's Sergeant row); Firegut Ogre Mage's Fireball 9053 (Legion list, MoP's row; no TDB row); Gruklash's
-- Pummel 12555 (Legion list, MoP's row); Thauris Balgarr's Land Mine is 11802 (Legion list) for TDB's 339065, not in 7.3.5; Gorgon'och
-- casts Molten Armor 35915 on respawn (TDB's 35916 is the armor's damage proc on an enemy: it would hit himself).
-- Left to Legion's own data: Lightning Shield 12550 on the Smolderthorn Shaman, Molten Armor 35915 on the Ogre Mage and Revenge Trigger
-- 5301 on the Soldier are template-addon auras (TDB's spawn casts not added); TDB's Blackfathom Channeling 8734 (Sorcerer, Warlock) and the
-- ogres' "Gor'tesh dead" reaction to Firegut Fear Storm 13488 (retired 3825) not taken.
-- Not taken: Unmask 89596 rows (scope B owns the disguise), the cudgel quest rows of 7025/48119/48121/48201 (scope C, which also sets 48121 SmartAI),
-- Blackrock Invader 48432 (scope E), Goblin Flamethrower 48153 and Flame Crest Bruiser
-- 51539 (generic AI kept: their 7.x list is TDB's/MoP's cast), list spells no TDB row casts (7026 Fireball 9053 / Flamestrike 11829,
-- 8917 Lightning Bolt 12167, 7036 Poison 744 which the Poison Proc 3616 triggers).
-- Ids: 7025, 7026, 7027, 48118-48121, 48201 use 10+ (scope C holds 7025 4-6, 48119 1/2/5, 48121 1/2/7, 48201 0-2); 7039 10 (Legion's 0-3 stay),
-- 9697 0-1 (scope D's Worgsaw row holds 10), 9776/9778/9779 10+ (Legion's death row 0 stays); the rest at TDB's ids. Kodo Stomp of 48111 is scope B's.
-- enum_map.py: events 0/1/2/4/6/9/11/13/16/25/61/67, actions 1/11/25/39, targets 1/2/4/5/7 mean the same in Legion. spell_diff.py
-- --area 46: every spell in 7.3.5, none area-restricted; 33 differ in base points only (7.x scaling; 20793 / 82836 of 615 / 4463 included) and 80576 Shadowstep's effect 5 is
-- 252, which Legion runs as the same EffectTeleportUnits (SpellEffects.cpp:333).
-- Legion rows overwritten: creature_template.AIName '' -> SmartAI of the 9 generic-AI entries above. No existing smart_scripts or
-- creature_text row is deleted (each DELETE names only the ids/groups inserted below; none existed).
-- Quarry Slave 8917's rows are entry-wide: its 27 Blackrock Mountain spawns (zone 25) gain them too (TDB's own rows).
-- Dropped with the SmartAI switch: Legion's creature_action row 7055 -> 48099 (AggressorAI's attack action: an out-of-combat
-- AttackStart on the nearest Worgmistress Othana within 10 yd). Othana is the worgs' own mistress (faction 35 now, 40 with scope
-- BC's _17, the worgs 40: no valid attack target either way), TDB has no such behaviour, and BC's C++ death scene drives her
-- worgs. The creature_action row itself stays (only AggressorAI reads it).
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `AIName`='' AND `ScriptName`='' AND `entry` IN (7031,7032,7055,9691,47782,48118,48120,48121,48413);
DELETE FROM `smart_scripts` WHERE `entryorguid`=615 AND `source_type`=0 AND `id` IN (0,1,2);
DELETE FROM `smart_scripts` WHERE `entryorguid`=4463 AND `source_type`=0 AND `id` IN (0,1,2,3);
DELETE FROM `smart_scripts` WHERE `entryorguid`=7025 AND `source_type`=0 AND `id` IN (10,11,12);
DELETE FROM `smart_scripts` WHERE `entryorguid`=7026 AND `source_type`=0 AND `id` IN (10,11,12,13);
DELETE FROM `smart_scripts` WHERE `entryorguid`=7027 AND `source_type`=0 AND `id` IN (10,11);
DELETE FROM `smart_scripts` WHERE `entryorguid`=7028 AND `source_type`=0 AND `id` IN (0,1,2);
DELETE FROM `smart_scripts` WHERE `entryorguid`=7031 AND `source_type`=0 AND `id` IN (0);
DELETE FROM `smart_scripts` WHERE `entryorguid`=7032 AND `source_type`=0 AND `id` IN (0);
DELETE FROM `smart_scripts` WHERE `entryorguid`=7034 AND `source_type`=0 AND `id` IN (0,1,2);
DELETE FROM `smart_scripts` WHERE `entryorguid`=7035 AND `source_type`=0 AND `id` IN (0,1);
DELETE FROM `smart_scripts` WHERE `entryorguid`=7036 AND `source_type`=0 AND `id` IN (0,1);
DELETE FROM `smart_scripts` WHERE `entryorguid`=7037 AND `source_type`=0 AND `id` IN (0,1,2);
DELETE FROM `smart_scripts` WHERE `entryorguid`=7038 AND `source_type`=0 AND `id` IN (0,1,2);
DELETE FROM `smart_scripts` WHERE `entryorguid`=7039 AND `source_type`=0 AND `id` IN (10);
DELETE FROM `smart_scripts` WHERE `entryorguid`=7040 AND `source_type`=0 AND `id` IN (0,1);
DELETE FROM `smart_scripts` WHERE `entryorguid`=7041 AND `source_type`=0 AND `id` IN (0,1);
DELETE FROM `smart_scripts` WHERE `entryorguid`=7049 AND `source_type`=0 AND `id` IN (0);
DELETE FROM `smart_scripts` WHERE `entryorguid`=7055 AND `source_type`=0 AND `id` IN (0);
DELETE FROM `smart_scripts` WHERE `entryorguid`=8917 AND `source_type`=0 AND `id` IN (0,1,2,3);
DELETE FROM `smart_scripts` WHERE `entryorguid`=8976 AND `source_type`=0 AND `id` IN (0);
DELETE FROM `smart_scripts` WHERE `entryorguid`=8978 AND `source_type`=0 AND `id` IN (0,1,2,3);
DELETE FROM `smart_scripts` WHERE `entryorguid`=8979 AND `source_type`=0 AND `id` IN (0,1,2,3);
DELETE FROM `smart_scripts` WHERE `entryorguid`=8981 AND `source_type`=0 AND `id` IN (0,1);
DELETE FROM `smart_scripts` WHERE `entryorguid`=9604 AND `source_type`=0 AND `id` IN (0,1,2,3,4);
DELETE FROM `smart_scripts` WHERE `entryorguid`=9690 AND `source_type`=0 AND `id` IN (0);
DELETE FROM `smart_scripts` WHERE `entryorguid`=9691 AND `source_type`=0 AND `id` IN (0,1);
DELETE FROM `smart_scripts` WHERE `entryorguid`=9697 AND `source_type`=0 AND `id` IN (0,1);
DELETE FROM `smart_scripts` WHERE `entryorguid`=9776 AND `source_type`=0 AND `id` IN (10);
DELETE FROM `smart_scripts` WHERE `entryorguid`=9778 AND `source_type`=0 AND `id` IN (10);
DELETE FROM `smart_scripts` WHERE `entryorguid`=9779 AND `source_type`=0 AND `id` IN (10,11);
DELETE FROM `smart_scripts` WHERE `entryorguid`=10077 AND `source_type`=0 AND `id` IN (0);
DELETE FROM `smart_scripts` WHERE `entryorguid`=10078 AND `source_type`=0 AND `id` IN (0);
DELETE FROM `smart_scripts` WHERE `entryorguid`=10119 AND `source_type`=0 AND `id` IN (0,1,2);
DELETE FROM `smart_scripts` WHERE `entryorguid`=10262 AND `source_type`=0 AND `id` IN (0);
DELETE FROM `smart_scripts` WHERE `entryorguid`=47782 AND `source_type`=0 AND `id` IN (0,1);
DELETE FROM `smart_scripts` WHERE `entryorguid`=48118 AND `source_type`=0 AND `id` IN (10,11);
DELETE FROM `smart_scripts` WHERE `entryorguid`=48119 AND `source_type`=0 AND `id` IN (10,11);
DELETE FROM `smart_scripts` WHERE `entryorguid`=48120 AND `source_type`=0 AND `id` IN (10,11);
DELETE FROM `smart_scripts` WHERE `entryorguid`=48121 AND `source_type`=0 AND `id` IN (10,11,12,13);
DELETE FROM `smart_scripts` WHERE `entryorguid`=48201 AND `source_type`=0 AND `id` IN (10,11);
DELETE FROM `smart_scripts` WHERE `entryorguid`=48413 AND `source_type`=0 AND `id` IN (0);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(615,0,0,0,'',2,0,100,1,0,55,0,0,0,11,82836,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'Blackrock Tracker - Cast Blood Fury at 55% HP (TDB)'),
(615,0,1,0,'',0,0,100,0,5000,6000,14000,15000,0,11,11971,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Blackrock Tracker - Cast Sunder Armor (TDB)'),
(615,0,2,0,'',11,0,100,0,0,0,0,0,0,11,80676,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Blackrock Tracker - Cast Spyglass on Spawn (TDB)'),
(4463,0,0,0,'',0,0,100,0,0,0,3400,4700,0,11,20793,64,0,0,0,0,2,0,0,0,0,0,0,0,0,'Blackrock Summoner - Cast Fireball (TDB)'),
(4463,0,1,0,'',2,0,100,1,0,30,0,0,0,11,3019,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Blackrock Summoner - Cast Frenzy at 30% HP (TDB)'),
(4463,0,2,0,'',1,0,100,1,3000,5000,0,0,0,11,11939,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Blackrock Summoner - Cast Summon Imp on Spawn (TDB; only while no imp of his is within 10 yd: condition 22/3/4463)'),
(4463,0,3,0,'',2,0,100,1,0,60,0,0,0,11,184,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'Blackrock Summoner - Cast Fire Shield at 60% HP (TDB)'),
(7025,0,10,0,'',2,0,100,0,0,55,22000,25000,0,11,3248,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'Blackrock Soldier - Between 0-55% Health - Cast ''Improved Blocking'' (TDB timers; 3248 from Legion''s list: TDB''s 48153 is Guardian Spirit in 7.3.5)'),
(7025,0,11,0,'',0,0,100,0,5000,8000,12000,15000,0,11,12170,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Blackrock Soldier - In Combat - Cast ''Revenge'' (spell in Legion''s list, timers of TDB''s Sergeant row; Revenge Trigger 5301 is Legion''s addon aura)'),
(7025,0,12,0,'',6,0,100,0,0,0,0,0,0,11,213738,34,0,0,0,0,7,0,0,0,0,0,0,0,0,'Blackrock Soldier - On Death - Killer Gets ''Taste of Blood'' (Legion''s spell list: a death cast on the killer)'),
(7026,0,10,0,'',0,0,100,0,5000,6000,15000,18000,0,11,20826,0,0,0,0,0,4,0,0,0,0,0,0,0,0,'Blackrock Sorcerer - Cast Immolate (TDB)'),
(7026,0,11,0,'',0,0,100,0,0,0,3400,4700,0,11,20825,64,0,0,0,0,2,0,0,0,0,0,0,0,0,'Blackrock Sorcerer - Cast Shadow Bolt (TDB)'),
(7026,0,12,0,'',0,0,100,0,7000,9000,18000,24000,0,11,13338,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Blackrock Sorcerer - Cast Curse of Tongues (TDB)'),
(7026,0,13,0,'',6,0,100,0,0,0,0,0,0,11,213738,34,0,0,0,0,7,0,0,0,0,0,0,0,0,'Blackrock Sorcerer - On Death - Killer Gets ''Taste of Blood'' (Legion''s spell list: a death cast on the killer)'),
(7027,0,10,0,'',0,0,100,0,5000,6000,12000,13000,0,11,87081,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Blackrock Slayer - Cast Strike (TDB)'),
(7027,0,11,0,'',0,0,100,0,8000,8000,14000,18000,0,11,9080,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Blackrock Slayer - Cast Hamstring (TDB)'),
(7028,0,0,0,'',0,0,100,0,0,0,3300,5200,0,11,20825,64,0,0,0,0,2,0,0,0,0,0,0,0,0,'Blackrock Warlock - In Combat CMC - Cast ''Shadow Bolt'' (TDB)'),
(7028,0,1,0,'',0,0,100,0,2600,7300,29100,31300,0,11,13338,32,0,0,0,0,5,0,0,0,0,0,0,0,0,'Blackrock Warlock - In Combat - Cast ''Curse of Tongues'' (TDB)'),
(7028,0,2,0,'',0,0,100,0,6200,8700,5100,11000,0,11,20826,32,0,0,0,0,2,0,0,0,0,0,0,0,0,'Blackrock Warlock - In Combat - Cast ''Immolate'' (TDB)'),
(7031,0,0,0,'',2,0,100,1,0,40,0,0,0,11,9941,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'Obsidian Elemental - Cast Obsidian Reflection at 40% HP (TDB)'),
(7032,0,0,0,'',2,0,100,1,0,40,0,0,0,11,9941,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'Greater Obsidian Elemental - Cast Obsidian Reflection at 40% HP (TDB)'),
(7034,0,0,0,'',4,0,15,0,0,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Firegut Ogre Mage - Say Text on Aggro (TDB, ogre aggro lines, group 0)'),
(7034,0,1,0,'',2,0,100,1,0,40,0,0,0,11,6742,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'Firegut Ogre Mage - Cast Bloodlust at 40% HP (TDB)'),
(7034,0,2,0,'',0,0,100,0,0,0,3400,4700,0,11,9053,64,0,0,0,0,2,0,0,0,0,0,0,0,0,'Firegut Ogre Mage - In Combat - Cast ''Fireball'' (spell in Legion''s list; MoP''s row, no TDB row; Molten Armor 35915 is Legion''s addon aura)'),
(7035,0,0,0,'',4,0,15,0,0,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Firegut Brute - Say Text on Aggro (TDB, ogre aggro lines, group 0)'),
(7035,0,1,0,'',0,0,100,0,5000,5500,12000,13000,0,11,87081,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Firegut Brute - Cast Strike (TDB)'),
(7036,0,0,0,'',25,0,100,0,0,0,0,0,0,11,3616,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Thaurissan Spy - On Reset - Cast ''Poison Proc'' (TDB)'),
(7036,0,1,0,'',0,0,100,0,1300,7300,4800,6100,0,11,7159,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Thaurissan Spy - In Combat - Cast ''Backstab'' (TDB)'),
(7037,0,0,0,'',0,0,100,0,5000,5000,19000,23000,0,11,10452,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Thaurissan Firewalker - Cast Flame Buffet (TDB)'),
(7037,0,1,0,'',0,0,100,0,8000,9000,14000,16000,0,11,10733,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Thaurissan Firewalker - Cast Flame Spray (TDB)'),
(7037,0,2,0,'',6,0,100,0,0,0,0,0,0,11,213738,34,0,0,0,0,7,0,0,0,0,0,0,0,0,'Thaurissan Firewalker - On Death - Killer Gets ''Taste of Blood'' (Legion''s spell list: a death cast on the killer)'),
(7038,0,0,0,'',0,0,100,0,4000,5000,12000,13000,0,11,14873,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Thaurissan Agent - Cast Sinister Strike (TDB)'),
(7038,0,1,0,'',0,0,100,0,7000,9000,22000,25000,0,11,12540,0,0,0,0,0,5,0,0,0,0,0,0,0,0,'Thaurissan Agent - Cast Gouge (TDB)'),
(7038,0,2,0,'',2,0,100,0,0,40,15000,15000,0,11,80576,2,0,0,0,0,2,0,0,0,0,0,0,0,0,'Thaurissan Agent - Cast Shadowstep at 40% HP (TDB)'),
(7039,0,10,0,'',0,0,100,0,5000,6000,14000,15000,0,11,10966,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'War Reaver - Cast Uppercut (TDB, Legion''s death rows 0-3 stay)'),
(7040,0,0,0,'',0,0,100,0,5000,5000,12000,15000,0,11,15284,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Black Dragonspawn - Cast Cleave (TDB)'),
(7040,0,1,0,'',0,0,100,0,8000,10000,18000,22000,0,11,12054,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Black Dragonspawn - Cast Rend (TDB)'),
(7041,0,0,0,'',0,0,100,0,0,0,3400,4700,0,11,9053,64,0,0,0,0,2,0,0,0,0,0,0,0,0,'Black Wyrmkin - Cast Fireball (TDB)'),
(7041,0,1,0,'',9,0,100,0,0,8,15000,25000,0,11,11969,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Black Wyrmkin - Cast Fire Nova on Close (TDB)'),
(7049,0,0,0,'',0,0,100,0,0,0,3400,4700,0,11,13375,64,0,0,0,0,2,0,0,0,0,0,0,0,0,'Flamescale Broodling - Cast Fireball (TDB)'),
(7055,0,0,0,'',0,0,100,0,5000,7000,12000,13000,0,11,32919,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Blackrock Worg - Cast Snarl (TDB)'),
(8917,0,0,0,'',4,0,100,0,0,0,0,0,0,39,20,1,0,0,0,0,0,0,0,0,0,0,0,0,0,'Quarry Slave - On Aggro - Call For Help (TDB)'),
(8917,0,1,0,'',0,0,100,0,5000,8000,5000,8000,0,11,14516,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Quarry Slave - In Combat - Cast ''Strike'' (TDB)'),
(8917,0,2,0,'',0,0,100,0,7000,9000,13000,16000,0,11,9080,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Quarry Slave - In Combat - Cast ''Hamstring'' (TDB)'),
(8917,0,3,0,'',2,0,100,1,0,15,0,0,0,25,1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,'Quarry Slave - Between 0-15% Health - Flee For Assist (No Repeat) (TDB)'),
(8976,0,0,0,'',9,0,100,0,0,5,8000,16000,0,11,9573,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Hematos - Within 0-5 Range - Cast ''Flame Breath'' (TDB)'),
(8978,0,0,0,'',0,0,100,0,0,0,2000,4000,0,11,6660,64,0,0,0,0,2,0,0,0,0,0,0,0,0,'Thauris Balgarr - In Combat CMC - Cast ''Shoot'' (TDB)'),
(8978,0,1,0,'',9,0,100,0,0,20,11000,15000,0,11,6533,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Thauris Balgarr - Within 0-20 Range - Cast ''Net'' (TDB)'),
(8978,0,2,0,'',0,0,100,0,1000,3000,19000,23000,0,11,11802,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Thauris Balgarr - In Combat - Cast ''Dark Iron Land Mine'' (TDB, 11802 Dark Iron Land Mine from Legion''s list for TDB''s 339065, which is not in 7.3.5)'),
(8978,0,3,0,'',6,0,100,0,0,0,0,0,0,11,213738,34,0,0,0,0,7,0,0,0,0,0,0,0,0,'Thauris Balgarr - On Death - Killer Gets ''Taste of Blood'' (Legion''s spell list: a death cast on the killer)'),
(8979,0,0,0,'',2,0,100,1,0,40,0,0,0,11,8269,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'Gruklash - Cast Frenzy at 40% HP (TDB)'),
(8979,0,1,0,'',0,0,100,0,5000,8000,12000,15000,0,11,6253,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Gruklash - Cast Backhand (TDB)'),
(8979,0,2,0,'',13,0,100,0,11000,15000,0,0,0,11,12555,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Gruklash - On Victim Casting - Cast ''Pummel'' (spell in Legion''s list; MoP''s row, repeat timer in params 1-2: Legion reads VICTIM_CASTING repeats from event.minMax, the first two params)'),
(8979,0,3,0,'',6,0,100,0,0,0,0,0,0,11,213738,34,0,0,0,0,7,0,0,0,0,0,0,0,0,'Gruklash - On Death - Killer Gets ''Taste of Blood'' (Legion''s spell list: a death cast on the killer)'),
(8981,0,0,0,'',25,0,100,0,0,0,0,0,0,11,8876,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Malfunctioning Reaver - On Reset - Cast ''Thrash'' (TDB)'),
(8981,0,1,0,'',0,0,100,0,7000,11000,17000,21000,0,11,10966,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Malfunctioning Reaver - In Combat - Cast ''Uppercut'' (TDB)'),
(9604,0,0,0,'',4,0,15,0,0,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Gorgon''och - Say Text on Aggro (TDB, ogre aggro lines, group 0)'),
(9604,0,1,0,'',11,0,100,0,0,0,0,0,0,11,35915,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Gorgon''och - On Respawn - Cast ''Molten Armor'' (TDB casts 35916, Molten Armor''s damage proc on an enemy in 7.3.5; 35915 is the aura, as Legion''s 7034 addon)'),
(9604,0,2,0,'',2,0,100,1,0,40,0,0,0,11,6742,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'Gorgon''och - Cast Bloodlust at 40% HP (TDB)'),
(9604,0,3,0,'',0,0,100,0,0,0,3400,4700,0,11,9053,64,0,0,0,0,2,0,0,0,0,0,0,0,0,'Gorgon''och - Cast Fireball (TDB)'),
(9604,0,4,0,'',6,0,100,0,0,0,0,0,0,11,213738,34,0,0,0,0,7,0,0,0,0,0,0,0,0,'Gorgon''och - On Death - Killer Gets ''Taste of Blood'' (Legion''s spell list: a death cast on the killer)'),
(9690,0,0,0,'',0,0,100,0,6000,13000,17000,24000,0,11,7367,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Ember Worg - Cast Infected Bite (TDB)'),
(9691,0,0,0,'',25,0,100,0,0,0,0,0,0,11,3616,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Venomtip Scorpid - On Reset - Cast ''Poison Proc'' (TDB)'),
(9691,0,1,0,'',6,0,100,0,0,0,0,0,0,11,223971,34,0,0,0,0,7,0,0,0,0,0,0,0,0,'Venomous Scorpid - On Death - Killer Gets ''Hunter''s Rush'' (Legion''s spell list: a death cast on the killer)'),
(9697,0,0,0,'',0,0,100,0,7000,11000,16000,20000,0,11,13443,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Giant Ember Worg - Cast Rend (TDB)'),
(9697,0,1,0,'',2,0,100,0,0,55,22000,25000,0,11,3149,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'Giant Ember Worg - Cast Furious Howl at 55% HP (TDB)'),
(9776,0,10,0,'',0,0,100,0,0,0,3400,4700,0,11,15664,64,0,0,0,0,2,0,0,0,0,0,0,0,0,'Flamekin Spitter - Cast Venom Spit (TDB, Legion''s death row 0 stays)'),
(9778,0,10,0,'',0,0,100,0,0,0,3400,4700,0,11,15665,64,0,0,0,0,2,0,0,0,0,0,0,0,0,'Flamekin Torcher - Cast Fireball (TDB, Legion''s death row 0 stays)'),
(9779,0,10,11,'',2,0,100,0,0,30,120000,120000,0,11,15716,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Flamekin Rager - Between 0-30% Health - Cast ''Enrage'' (TDB, Legion''s death row 0 stays)'),
(9779,0,11,0,'',61,0,100,0,0,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Flamekin Rager - Between 0-30% Health - Say Line 0 (TDB)'),
(10077,0,0,0,'',0,0,100,0,8000,11000,13000,16000,0,11,3604,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Deathmaw - Cast Tendon Rip (TDB)'),
(10078,0,0,0,'',0,0,100,0,5000,8000,12000,15000,0,11,11962,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Terrorspark - Cast Immolate (TDB)'),
(10119,0,0,0,'',0,0,100,0,3000,3000,3000,3000,0,11,13376,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Volchan - In Combat - Cast ''Fire Shield'' (TDB)'),
(10119,0,1,0,'',0,0,100,0,8000,8000,15000,15000,0,11,15743,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Volchan - Cast Flamecrack (TDB)'),
(10119,0,2,0,'',0,0,100,0,11000,13000,9000,24000,0,11,12470,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Volchan - In Combat - Cast ''Fire Nova'' (TDB)'),
(10262,0,0,0,'',1,0,100,0,55000,65000,55000,65000,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Opus - Out of Combat - Say Line 0 (TDB)'),
(47782,0,0,0,'',2,0,100,1,0,40,0,0,0,11,82836,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'Blackrock Whelper - Cast Blood Fury at 40% HP (TDB)'),
(47782,0,1,0,'',0,0,100,0,4000,7000,13000,15000,0,11,11971,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Blackrock Whelper - Cast Sunder Armor (TDB)'),
(48118,0,10,0,'',16,0,100,0,12550,1,15000,30000,0,11,12550,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Smolderthorn Shaman - Cast Lightning Shield on Repeat (TDB, Lightning Shield 12550 is also Legion''s template-addon aura; TDB''s spawn cast not added)'),
(48118,0,11,0,'',0,0,100,0,5000,8000,12000,15000,0,11,15039,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Smolderthorn Shaman - Cast Flame Shock (TDB)'),
(48119,0,10,0,'',0,0,100,0,3900,6900,6000,9000,0,11,15582,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Smolderthorn Assassin - Casts Backstab (TDB)'),
(48119,0,11,0,'',6,0,100,0,0,0,0,0,0,11,213738,34,0,0,0,0,7,0,0,0,0,0,0,0,0,'Smolderthorn Assassin - On Death - Killer Gets ''Taste of Blood'' (Legion''s spell list: a death cast on the killer)'),
(48120,0,10,0,'',4,0,20,0,0,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Firegut Reaver - Say Text on Aggro (TDB, ogre aggro lines, group 0)'),
(48120,0,11,0,'',0,0,100,0,7000,7000,13000,17000,0,11,80182,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Firegut Reaver - Cast Uppercut (TDB)'),
(48121,0,10,0,'',4,0,20,0,0,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Firegut Flamespeaker - Say Text on Aggro (TDB, ogre aggro lines, group 0)'),
(48121,0,11,0,'',0,0,100,0,7000,8000,17000,22000,0,11,79846,0,0,0,0,0,4,0,0,0,0,0,0,0,0,'Firegut Flamespeaker - Cast Flamestrike (TDB)'),
(48121,0,12,0,'',0,0,100,0,0,0,3400,4700,0,11,9053,64,0,0,0,0,2,0,0,0,0,0,0,0,0,'Firegut Flamespeaker - Cast Fireball (TDB)'),
(48121,0,13,0,'',6,0,100,0,0,0,0,0,0,11,213738,34,0,0,0,0,7,0,0,0,0,0,0,0,0,'Firegut Flamespeaker - On Death - Killer Gets ''Taste of Blood'' (Legion''s spell list: a death cast on the killer)'),
(48201,0,10,0,'',2,0,100,0,0,55,22000,25000,0,11,3248,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'Blackrock Sergeant - Cast Improved Blocking at 55% HP (TDB)'),
(48201,0,11,0,'',0,0,100,0,5000,8000,12000,15000,0,11,12170,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Blackrock Sergeant - Cast Revenge (TDB)'),
(48413,0,0,0,'',0,0,100,0,0,0,3400,4700,0,11,9613,64,0,0,0,0,2,0,0,0,0,0,0,0,0,'Blackrock Necromancer - Cast Shadow Bolt (TDB)');
DELETE FROM `creature_text` WHERE `CreatureID` IN (7034,7035,9604,9779,10262,48120,48121) AND `GroupID`=0;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
(7034,0,0,'I''ll crush you!',12,0,100,0,0,0,1925,0,0,0,'Firegut Ogre Mage - aggro (TDB)'),
(7034,0,1,'Me smash! You die!',12,0,100,0,0,0,1926,0,0,0,'Firegut Ogre Mage - aggro (TDB)'),
(7034,0,2,'Raaar!!! Me smash $r!',12,0,100,0,0,0,1927,0,0,0,'Firegut Ogre Mage - aggro (TDB)'),
(7035,0,0,'I''ll crush you!',12,0,100,0,0,0,1925,0,0,0,'Firegut Brute - aggro (TDB)'),
(7035,0,1,'Me smash! You die!',12,0,100,0,0,0,1926,0,0,0,'Firegut Brute - aggro (TDB)'),
(7035,0,2,'Raaar!!! Me smash $r!',12,0,100,0,0,0,1927,0,0,0,'Firegut Brute - aggro (TDB)'),
(9604,0,0,'I''ll crush you!',12,0,100,0,0,0,1925,0,0,0,'Gorgon''och - aggro (TDB)'),
(9604,0,1,'Me smash! You die!',12,0,100,0,0,0,1926,0,0,0,'Gorgon''och - aggro (TDB)'),
(9604,0,2,'Raaar!!! Me smash $r!',12,0,100,0,0,0,1927,0,0,0,'Gorgon''och - aggro (TDB)'),
(48120,0,0,'I''ll crush you!',12,0,100,0,0,0,1925,0,0,0,'Firegut Reaver - aggro (TDB)'),
(48120,0,1,'Me smash! You die!',12,0,100,0,0,0,1926,0,0,0,'Firegut Reaver - aggro (TDB)'),
(48120,0,2,'Raaar!!! Me smash $r!',12,0,100,0,0,0,1927,0,0,0,'Firegut Reaver - aggro (TDB)'),
(48121,0,0,'I''ll crush you!',12,0,100,0,0,0,1925,0,0,0,'Firegut Flamespeaker - aggro (TDB)'),
(48121,0,1,'Me smash! You die!',12,0,100,0,0,0,1926,0,0,0,'Firegut Flamespeaker - aggro (TDB)'),
(48121,0,2,'Raaar!!! Me smash $r!',12,0,100,0,0,0,1927,0,0,0,'Firegut Flamespeaker - aggro (TDB)'),
(9779,0,0,'%s goes into a frenzy!',16,0,100,0,0,0,38630,0,0,0,'Flamekin Rager - enrage emote (TDB)'),
(10262,0,0,'Bijou knows where treasures are hidden.',12,0,100,0,0,0,5542,0,0,0,'Opus - out of combat (TDB)'),
(10262,0,1,'SQUAWK!! *cough* *cough* I need to quit smoking!',12,0,100,0,0,0,5539,0,0,0,'Opus - out of combat (TDB)'),
(10262,0,2,'Ask Kibler about the treasure! SQUAWK!',12,0,100,0,0,0,5540,0,0,0,'Opus - out of combat (TDB)'),
(10262,0,3,'They all go to the Spire but none ever come back... just like Bijou.',12,0,100,0,0,0,5544,0,0,0,'Opus - out of combat (TDB)'),
(10262,0,4,'Opus wants some Cuergo''s Gold... with worm.',12,0,100,0,0,0,5543,0,0,0,'Opus - out of combat (TDB)'),
(10262,0,5,'Kibler is being investigated by G.E.T.A.',12,0,100,0,0,0,5545,0,0,0,'Opus - out of combat (TDB)'),
(10262,0,6,'Bijou lost! SQUAWK! *cough*',12,0,100,0,0,0,5541,0,0,0,'Opus - out of combat (TDB)'),
(10262,0,7,'Dragons controlling orcs!? SQUAWK!',12,0,100,0,0,0,5546,0,0,0,'Opus - out of combat (TDB)');
-- Blackrock Summoner 4463: one imp at a time. Summon Imp 11939 (SummonProperties 67, Control 2 = pet category -> Spell::
-- SummonGuardian; duration -1, no expiry) makes a guardian that dies with him (Unit::setDeathState -> RemoveAllControlled) but
-- not on an evade, and Unit::SetMinion keeps an old guardian of the same entry; the OOC row is re-armed by every evade (SmartAI
-- reset), so imps would pile up. TDB 4.4.2 / 12.1.0 have the same unguarded row; the guard is ours.
-- 10 yd: his imp follows at his side; two Redridge summoners stand 19 yd apart, so a 30 yd test would let one neighbour's imp
-- block the other (a condition cannot test "his own" minion; the radius stands in for it).
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=3 AND `SourceEntry`=4463 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,3,4463,0,0,29,1,12922,10,0,1,0,'','Blackrock Summoner - Summon Imp only while no Imp Minion 12922 is within 10 yd of him');
