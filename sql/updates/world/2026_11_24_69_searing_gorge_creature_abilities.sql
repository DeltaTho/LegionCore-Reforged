-- Searing Gorge: the zone's mobs and rares fight with their abilities (casts on the sniffed timers, flee for help at 15 %, a
-- healing wave for a hurt friend, the Frigid Lieutenant's and the Twilight Idolaters' aggro lines), instead of nothing at all.
-- Legion (AI per entry read in CreatureAISelector / SmartAI and the live templates, 2026-11-20):
-- - 23 entries have AIName SmartAI and no smart_scripts row of their own (a creature with SmartAI and no rows casts nothing):
--   Margol the Rager 5833, Dark Iron Geologist 5839, Steamsmith 5840, Slaver 5844, Taskmaster 5846, Inferno Elemental 5852,
--   Heavy War Golem 5854, Magma Elemental 5855, Glassweb Spider 5856, Twilight Dark Shaman 5860, Twilight Geomancer 5862, Dark Iron
--   Marksman 8338 and Lookout 8566 (the Iron Summit siege line: nobody shoots at the player), Smoldar
--   8278, Shleipnarr 8280, Highlord Mastrogonde 8282, Slave Master Blackheart 8283, Twilight Idolater 8419, Dark Iron Watchman
--   8637, Incendosaur 9318, Overseer Maltorius 14621; Greater Lava Spider 5858 and Iron Summit Guard 47434 have only quest rows.
-- - 21 have neither AIName nor ScriptName and run AggressorAI on their creature_template_spell list from the pull (any health,
--   any range the spell allows; Thorium Brotherhood Lookouts net with 12024, the ministers' Water Walk goes up in combat), or only
--   melee where the list is empty (Tempered War Golem 5853, Faulty War Golem 8279, Frigid Lieutenant 26214): 5853, 5857, 5861,
--   8277, 8279, 8281, 14622, 26214, Gravius Grimesilt 47270 (his list's Enrage goes up at full health), 47275, 47276, 47309, 47310, 47311, 47463, 47470, 47533, 47535, 47553 (and Chambermaid
--   Pillaclencher 14636 and Twilight-Lord Arkkus 47460, whose rows scope C writes with their events).
-- What the player sees now: TDB 4.4.2 smart_scripts row by row (identical to MoP's PR-15 ports 6d8f6c15 / d9db430a / d012613c
-- except their own timers): golems trample and stomp, elementals fire-nova and flame-spray, Geologists and Excavators fireball and
-- bomb, Slavers rend and net, Taskmasters charge and shout, Steamsmiths steam-jet, the Twilight casters bolt, heal, rain fire and
-- flee at 15 %, the rares and ministers cast their sets, Rasha'krak sprays flame and leaves Rush of Flame under you.
-- Death casts: Taste of Blood 213738, The Maw Must Feed 215377 and Hunter's Rush 223971 are in these entries' Legion spell lists;
-- each has the castable-while-dead attribute, which the generic AI casts only on the killer at death: kept that way (event 6,
-- target 7, cast flags 34 TRIGGERED|AURA_NOT_PRESENT), as the Hillsbrad/Arathi/EPL ports did.
-- Ours (differences from TDB): no TDB row exists for Faulty War Golem's Lock Down at 30-60 % (MoP's row) or Rasha'krak's Rush of
-- Flame 75024 (MoP's row, spell in Legion's list); Minister Kiyuubi and Gravius say Legion's own group 1 (Kiyuubi: BroadcastText 47704, the TDB's
-- aggro line) on aggro. Left to Legion's own data: Twilight Fire Guard's Fire Shield 18968, Twilight Idolater's channel 8734,
-- Minister Finister's Scorched Earth 78904 and the Glassweb Spider's poison 3616 are template-addon auras in Legion (TDB casts
-- the first two on aggro/reset), so those TDB rows are not added. Not taken: TDB's waypoint-emote rows (Legion has no paths),
-- Searing Lava Spider's Web 4167 (not in 7.3.5), MoP's out-of-combat emotes of 47533/47535 (no source).
-- Ids: rows sit at the ids TDB/MoP give them, except where Legion or another scope holds ids: Steamsmith 9-11 and Glassweb Spider
-- 8-9 (MoP's ids; Lunk's rows of scope A take 0), Greater Lava Spider from 1 (Legion's kill-credit row 0 stays), Iron Summit Guard
-- 10-12 (Legion's gossip rows 0-4 stay), Footman 0 and 5, Excavator 0-1 and 5-6 (scope A's Dinwhisker rows take 1 / 2),
-- Maltorius 0-4 (scope C's assault rows take 10-11).
-- Generic AI -> SmartAI, what changes besides the casts above: list spells no row casts any more: Minister Kiyuubi's Water Walk
-- 88256, Rasha'krak's 75025 (the rows cast 75024), the Lookouts' Net 12024 (TDB's row casts Net 6533). The generic AI never fled
-- for these entries (no flee broadcast text), so the flee at 15 % is new on 14622 (TDB row). No spawn of these entries has a
-- guid smart_scripts row.
-- Marksman/Lookout Shoot: 6660 (MoP's spell) for the TDB's 88445, whose second effect force-casts 88444, which is not in 7.3.5
-- (spell_diff); scope B's bullet rows 10-11 (draft _29) answer either Shoot. Their death casts sit at ids 4-5.
-- Gravius 47270 keeps the aggro line the generic AI gave him (Legion's creature_text group 1, MoP 0c5ecb85's line; SmartAI
-- id 4); TDB's enrage emote (id 3, group 0) is not added (Legion's group 4 holds that emote with chatter timers).
-- Left to other scopes: Dinwhisker 47271 (A), Slave Worker 5843, Lathoric 8391, Obsidion 8400, Archduke Calcinder 47462, Chambermaid 14636,
-- Arkkus 47460, Lanie Reed / Grisha (C; their double summon is file _70).
-- Dark Iron Kidnapper 15692: file _65.
-- enum_map.py: events 0/2/4/6/9/74, actions 1/11/25, targets 1/2/5/7 mean the same in Legion; the validator's min <= max on every
-- timer pair, repeat >= 500 bump, every repeat-0 HEALTH_PCT row NOT_REPEATABLE, event 74 with target 7 has its radius 40
-- (SmartScriptMgr.cpp:720-745). spell_diff.py --area 51: 52 spells in 7.3.5, none area-restricted; 26 with 7.x base points only.
-- Legion rows overwritten: creature_template.AIName '' -> SmartAI of the 19 generic-AI entries above. No existing smart_scripts row
-- is deleted (each DELETE names only the ids inserted below; Legion's rows of 5858 id 0 and 47434 ids 0-4 stay).
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `AIName`='' AND `ScriptName`='' AND `entry` IN (5853,5857,5861,8277,8279,8281,14622,26214,47270,47275,47276,47309,47310,47311,47463,47470,47533,47535,47553);
DELETE FROM `smart_scripts` WHERE `entryorguid`=5833 AND `source_type`=0 AND `id` IN (0,1);
DELETE FROM `smart_scripts` WHERE `entryorguid`=5839 AND `source_type`=0 AND `id` IN (0,1,2,3);
DELETE FROM `smart_scripts` WHERE `entryorguid`=5840 AND `source_type`=0 AND `id` IN (9,10,11);
DELETE FROM `smart_scripts` WHERE `entryorguid`=5844 AND `source_type`=0 AND `id` IN (0,1,2,3);
DELETE FROM `smart_scripts` WHERE `entryorguid`=5846 AND `source_type`=0 AND `id` IN (0,1,2,3);
DELETE FROM `smart_scripts` WHERE `entryorguid`=5852 AND `source_type`=0 AND `id` IN (0);
DELETE FROM `smart_scripts` WHERE `entryorguid`=5853 AND `source_type`=0 AND `id` IN (0);
DELETE FROM `smart_scripts` WHERE `entryorguid`=5854 AND `source_type`=0 AND `id` IN (0,1);
DELETE FROM `smart_scripts` WHERE `entryorguid`=5855 AND `source_type`=0 AND `id` IN (0);
DELETE FROM `smart_scripts` WHERE `entryorguid`=5856 AND `source_type`=0 AND `id` IN (8,9);
DELETE FROM `smart_scripts` WHERE `entryorguid`=5857 AND `source_type`=0 AND `id` IN (0);
DELETE FROM `smart_scripts` WHERE `entryorguid`=5858 AND `source_type`=0 AND `id` IN (1,2);
DELETE FROM `smart_scripts` WHERE `entryorguid`=5860 AND `source_type`=0 AND `id` IN (0,1,2);
DELETE FROM `smart_scripts` WHERE `entryorguid`=5861 AND `source_type`=0 AND `id` IN (0);
DELETE FROM `smart_scripts` WHERE `entryorguid`=5862 AND `source_type`=0 AND `id` IN (0,1,2,3);
DELETE FROM `smart_scripts` WHERE `entryorguid`=8277 AND `source_type`=0 AND `id` IN (0);
DELETE FROM `smart_scripts` WHERE `entryorguid`=8278 AND `source_type`=0 AND `id` IN (0);
DELETE FROM `smart_scripts` WHERE `entryorguid`=8279 AND `source_type`=0 AND `id` IN (0);
DELETE FROM `smart_scripts` WHERE `entryorguid`=8280 AND `source_type`=0 AND `id` IN (0,1);
DELETE FROM `smart_scripts` WHERE `entryorguid`=8281 AND `source_type`=0 AND `id` IN (0);
DELETE FROM `smart_scripts` WHERE `entryorguid`=8282 AND `source_type`=0 AND `id` IN (0,1,2,3,4);
DELETE FROM `smart_scripts` WHERE `entryorguid`=8283 AND `source_type`=0 AND `id` IN (0,1,2,3);
DELETE FROM `smart_scripts` WHERE `entryorguid`=8338 AND `source_type`=0 AND `id` IN (0,1,2,3,4);
DELETE FROM `smart_scripts` WHERE `entryorguid`=8419 AND `source_type`=0 AND `id` IN (0,1,2,3);
DELETE FROM `smart_scripts` WHERE `entryorguid`=8566 AND `source_type`=0 AND `id` IN (0,1,2,3,4,5);
DELETE FROM `smart_scripts` WHERE `entryorguid`=8637 AND `source_type`=0 AND `id` IN (0,1,2);
DELETE FROM `smart_scripts` WHERE `entryorguid`=9318 AND `source_type`=0 AND `id` IN (0);
DELETE FROM `smart_scripts` WHERE `entryorguid`=14621 AND `source_type`=0 AND `id` IN (0,1,2,3,4);
DELETE FROM `smart_scripts` WHERE `entryorguid`=14622 AND `source_type`=0 AND `id` IN (0,1,2);
DELETE FROM `smart_scripts` WHERE `entryorguid`=26214 AND `source_type`=0 AND `id` IN (0,1);
DELETE FROM `smart_scripts` WHERE `entryorguid`=47270 AND `source_type`=0 AND `id` IN (0,1,2,4,5);
DELETE FROM `smart_scripts` WHERE `entryorguid`=47275 AND `source_type`=0 AND `id` IN (0,5);
DELETE FROM `smart_scripts` WHERE `entryorguid`=47276 AND `source_type`=0 AND `id` IN (0,1,5,6);
DELETE FROM `smart_scripts` WHERE `entryorguid`=47309 AND `source_type`=0 AND `id` IN (0,1,2,3);
DELETE FROM `smart_scripts` WHERE `entryorguid`=47310 AND `source_type`=0 AND `id` IN (0,1,2);
DELETE FROM `smart_scripts` WHERE `entryorguid`=47311 AND `source_type`=0 AND `id` IN (0,1,2);
DELETE FROM `smart_scripts` WHERE `entryorguid`=47434 AND `source_type`=0 AND `id` IN (10,11,12);
DELETE FROM `smart_scripts` WHERE `entryorguid`=47463 AND `source_type`=0 AND `id` IN (0);
DELETE FROM `smart_scripts` WHERE `entryorguid`=47470 AND `source_type`=0 AND `id` IN (0);
DELETE FROM `smart_scripts` WHERE `entryorguid`=47533 AND `source_type`=0 AND `id` IN (0);
DELETE FROM `smart_scripts` WHERE `entryorguid`=47535 AND `source_type`=0 AND `id` IN (0,1);
DELETE FROM `smart_scripts` WHERE `entryorguid`=47553 AND `source_type`=0 AND `id` IN (0,1);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(5833,0,0,0,'',9,0,100,0,0,8,16000,18000,0,11,8147,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Margol the Rager - Within 0-8 Range - Cast ''Thunderclap'' (TDB)'),
(5833,0,1,0,'',0,0,100,0,3000,3800,12000,13000,0,11,15549,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Margol the Rager - In Combat - Cast ''Chained Bolt'' (TDB)'),
(5839,0,0,0,'',0,0,100,0,2000,4500,9000,12000,0,11,9053,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Dark Iron Geologist - In Combat - Cast ''Fireball'' (TDB)'),
(5839,0,1,0,'',9,0,100,0,5,30,13000,14500,0,11,8858,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Dark Iron Geologist - Within 5-30 Range - Cast ''Bomb'' (TDB)'),
(5839,0,2,0,'',6,0,100,0,0,0,0,0,0,11,213738,34,0,0,0,0,7,0,0,0,0,0,0,0,0,'Dark Iron Geologist - On Death - Killer Gets ''Taste of Blood'' (Legion''s spell list: a death cast on the killer)'),
(5839,0,3,0,'',6,0,100,0,0,0,0,0,0,11,215377,34,0,0,0,0,7,0,0,0,0,0,0,0,0,'Dark Iron Geologist - On Death - Killer Gets ''The Maw Must Feed'' (Legion''s spell list: a death cast on the killer)'),
(5840,0,9,0,'',0,0,100,0,5000,7000,15000,20000,0,11,11983,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Dark Iron Steamsmith - In Combat - Cast ''Steam Jet'' (TDB)'),
(5840,0,10,0,'',6,0,100,0,0,0,0,0,0,11,213738,34,0,0,0,0,7,0,0,0,0,0,0,0,0,'Dark Iron Steamsmith - On Death - Killer Gets ''Taste of Blood'' (Legion''s spell list: a death cast on the killer)'),
(5840,0,11,0,'',6,0,100,0,0,0,0,0,0,11,215377,34,0,0,0,0,7,0,0,0,0,0,0,0,0,'Dark Iron Steamsmith - On Death - Killer Gets ''The Maw Must Feed'' (Legion''s spell list: a death cast on the killer)'),
(5844,0,0,0,'',0,0,100,0,2000,4500,12000,15000,0,11,11977,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Dark Iron Slaver - In Combat - Cast ''Rend'' (TDB)'),
(5844,0,1,0,'',9,0,100,0,0,20,5000,7000,0,11,6533,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Dark Iron Slaver - Within 0-20 Range - Cast ''Net'' (TDB)'),
(5844,0,2,0,'',6,0,100,0,0,0,0,0,0,11,213738,34,0,0,0,0,7,0,0,0,0,0,0,0,0,'Dark Iron Slaver - On Death - Killer Gets ''Taste of Blood'' (Legion''s spell list: a death cast on the killer)'),
(5844,0,3,0,'',6,0,100,0,0,0,0,0,0,11,215377,34,0,0,0,0,7,0,0,0,0,0,0,0,0,'Dark Iron Slaver - On Death - Killer Gets ''The Maw Must Feed'' (Legion''s spell list: a death cast on the killer)'),
(5846,0,0,0,'',4,0,100,0,0,0,0,0,0,11,22120,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Dark Iron Taskmaster - On Aggro - Cast ''Charge'' (No Repeat) (TDB)'),
(5846,0,1,0,'',0,0,100,0,5000,7000,120000,125000,0,11,32064,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Dark Iron Taskmaster - In Combat - Cast ''Battle Shout'' (TDB)'),
(5846,0,2,0,'',6,0,100,0,0,0,0,0,0,11,213738,34,0,0,0,0,7,0,0,0,0,0,0,0,0,'Dark Iron Taskmaster - On Death - Killer Gets ''Taste of Blood'' (Legion''s spell list: a death cast on the killer)'),
(5846,0,3,0,'',6,0,100,0,0,0,0,0,0,11,215377,34,0,0,0,0,7,0,0,0,0,0,0,0,0,'Dark Iron Taskmaster - On Death - Killer Gets ''The Maw Must Feed'' (Legion''s spell list: a death cast on the killer)'),
(5852,0,0,0,'',0,0,100,0,6000,9000,16500,22000,0,11,10733,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Inferno Elemental - In Combat - Cast ''Flame Spray'' (TDB)'),
(5853,0,0,0,'',0,0,100,0,5000,8000,18000,20000,0,11,84165,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Tempered War Golem - In Combat - Cast ''Flame Blast'' (TDB)'),
(5854,0,0,0,'',0,0,100,0,5000,6000,18000,20000,0,11,5568,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Heavy War Golem - In Combat - Cast ''Trample'' (TDB)'),
(5854,0,1,0,'',9,0,100,0,0,8,25000,27000,0,11,12612,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Heavy War Golem - Within 0-8 Range - Cast ''Stomp'' (TDB)'),
(5855,0,0,0,'',9,0,100,0,0,8,13600,14500,0,11,11970,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Magma Elemental - Within 0-8 Range - Cast ''Fire Nova'' (TDB)'),
(5856,0,8,0,'',9,0,100,0,0,20,8000,9000,0,11,745,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Glassweb Spider - Within 0-20 Range - Cast ''Web'' (TDB)'),
(5856,0,9,0,'',6,0,100,0,0,0,0,0,0,11,223971,34,0,0,0,0,7,0,0,0,0,0,0,0,0,'Glassweb Spider - On Death - Killer Gets ''Hunter''s Rush'' (Legion''s spell list: a death cast on the killer)'),
(5857,0,0,0,'',6,0,100,0,0,0,0,0,0,11,223971,34,0,0,0,0,7,0,0,0,0,0,0,0,0,'Searing Lava Spider - On Death - Killer Gets ''Hunter''s Rush'' (Legion''s spell list: a death cast on the killer)'),
(5858,0,1,0,'',0,0,100,0,2000,4500,9000,11000,0,11,11985,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Greater Lava Spider - In Combat - Cast ''Fireball'' (TDB)'),
(5858,0,2,0,'',6,0,100,0,0,0,0,0,0,11,223971,34,0,0,0,0,7,0,0,0,0,0,0,0,0,'Greater Lava Spider - On Death - Killer Gets ''Hunter''s Rush'' (Legion''s spell list: a death cast on the killer)'),
(5860,0,0,0,'',0,0,100,0,0,0,3400,4700,0,11,34345,64,0,0,0,0,2,0,0,0,0,0,0,0,0,'Twilight Dark Shaman - In Combat - Cast ''Lightning Bolt'' (TDB)'),
(5860,0,1,0,'',2,0,100,1,0,15,0,0,0,25,1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,'Twilight Dark Shaman - Between 0-15% Health - Flee For Assist (No Repeat) (TDB)'),
(5860,0,2,0,'',74,0,100,0,0,60,15000,18000,40,11,11986,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Twilight Dark Shaman - On Friendly Between 0-60% Health - Cast ''Healing Wave'' (TDB)'),
(5861,0,0,0,'',0,0,100,0,2000,3000,12000,13000,0,11,80561,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Twilight Fire Guard - In Combat - Cast ''Flame Edge'' (TDB)'),
(5862,0,0,0,'',0,0,100,0,0,0,3400,4700,0,11,9053,64,0,0,0,0,2,0,0,0,0,0,0,0,0,'Twilight Geomancer - In Combat - Cast ''Fireball'' (TDB)'),
(5862,0,1,0,'',2,0,100,1,0,15,0,0,0,25,1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,'Twilight Geomancer - Between 0-15% Health - Flee For Assist (No Repeat) (TDB)'),
(5862,0,2,0,'',0,0,100,0,7000,9000,22000,26000,0,11,11990,0,0,0,0,0,5,0,0,0,0,0,0,0,0,'Twilight Geomancer - In Combat - Cast ''Rain of Fire'' (TDB)'),
(5862,0,3,0,'',0,0,100,0,5000,11000,17000,19000,0,11,80117,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Twilight Geomancer - In Combat - Cast ''Earth Spike'' (TDB)'),
(8277,0,0,0,'',0,0,100,0,2000,3500,16000,18000,0,11,3583,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Rekk''tilac - In Combat - Cast ''Deadly Poison'' (TDB)'),
(8278,0,0,0,'',0,0,100,0,3500,4500,17500,19500,0,11,5213,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Smoldar - In Combat - Cast ''Molten Metal'' (TDB)'),
(8279,0,0,0,'',2,0,100,1,30,60,0,0,0,11,9576,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Faulty War Golem - Between 30-60% Health - Cast ''Lock Down'' (No Repeat) (MoP''s row; no TDB row)'),
(8280,0,0,0,'',0,0,100,0,4000,4500,12000,13000,0,11,13321,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Shleipnarr - In Combat - Cast ''Mana Burn'' (TDB)'),
(8280,0,1,0,'',0,0,100,0,7000,10000,25000,32000,0,11,7399,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Shleipnarr - In Combat - Cast ''Terrify'' (TDB)'),
(8281,0,0,0,'',0,0,100,0,3000,4500,15000,16000,0,11,11962,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Scald - In Combat - Cast ''Immolate'' (TDB)'),
(8282,0,0,0,'',0,0,100,0,0,0,3400,4700,0,11,9613,64,0,0,0,0,2,0,0,0,0,0,0,0,0,'Highlord Mastrogonde - In Combat - Cast ''Shadow Bolt'' (TDB)'),
(8282,0,1,0,'',0,0,100,0,6000,9000,25000,28000,0,11,13323,0,0,0,0,0,5,0,0,0,0,0,0,0,0,'Highlord Mastrogonde - In Combat - Cast ''Polymorph'' (TDB)'),
(8282,0,2,0,'',0,0,100,0,4000,12000,16000,22000,0,11,11639,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Highlord Mastrogonde - In Combat - Cast ''Shadow Word: Pain'' (TDB)'),
(8282,0,3,0,'',2,0,100,1,0,30,0,0,0,11,11974,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Highlord Mastrogonde - Between 0-30% Health - Cast ''Power Word: Shield'' (No Repeat) (TDB)'),
(8282,0,4,0,'',6,0,100,0,0,0,0,0,0,11,213738,34,0,0,0,0,7,0,0,0,0,0,0,0,0,'Highlord Mastrogonde - On Death - Killer Gets ''Taste of Blood'' (Legion''s spell list: a death cast on the killer)'),
(8283,0,0,0,'',0,0,100,0,0,0,2300,3900,0,11,6660,64,0,0,0,0,2,0,0,0,0,0,0,0,0,'Slave Master Blackheart - In Combat - Cast ''Shoot'' (TDB)'),
(8283,0,1,0,'',2,0,100,1,0,15,0,0,0,25,1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,'Slave Master Blackheart - Between 0-15% Health - Flee For Assist (No Repeat) (TDB)'),
(8283,0,2,0,'',9,0,100,0,0,20,8000,9000,0,11,6533,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Slave Master Blackheart - Within 0-20 Range - Cast ''Net'' (TDB)'),
(8283,0,3,0,'',6,0,100,0,0,0,0,0,0,11,213738,34,0,0,0,0,7,0,0,0,0,0,0,0,0,'Slave Master Blackheart - On Death - Killer Gets ''Taste of Blood'' (Legion''s spell list: a death cast on the killer)'),
(8338,0,0,0,'',0,0,100,0,0,0,2300,3900,0,11,6660,64,0,0,0,0,2,0,0,0,0,0,0,0,0,'Dark Iron Marksman - In Combat - Cast ''Shoot'' 6660 (TDB); 6660 for TDB 88445, whose trigger 88444 is not in 7.3.5'),
(8338,0,1,0,'',2,0,100,1,0,15,0,0,0,25,1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,'Dark Iron Marksman - Between 0-15% Health - Flee For Assist (No Repeat) (TDB)'),
(8338,0,2,0,'',9,0,100,0,0,5,15000,17000,0,11,32915,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Dark Iron Marksman - Within 0-5 Range - Cast ''Raptor Strike'' (TDB)'),
(8338,0,3,0,'',0,0,100,0,8000,11000,17000,25000,0,11,14443,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Dark Iron Marksman - In Combat - Cast ''Multi-Shot'' (TDB)'),
(8338,0,4,0,'',6,0,100,0,0,0,0,0,0,11,215377,34,0,0,0,0,7,0,0,0,0,0,0,0,0,'Dark Iron Marksman - On Death - Killer Gets ''The Maw Must Feed'' (Legion''s spell list: a death cast on the killer)'),
(8419,0,0,0,'',0,0,100,0,0,0,3400,4700,0,11,9053,64,0,0,0,0,2,0,0,0,0,0,0,0,0,'Twilight Idolater - In Combat - Cast ''Fireball'' (TDB)'),
(8419,0,1,0,'',2,0,100,1,0,15,0,0,0,25,1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,'Twilight Idolater - Between 0-15% Health - Flee For Assist (No Repeat) (TDB)'),
(8419,0,2,0,'',4,0,100,0,0,0,0,0,0,1,0,0,1,0,0,0,7,0,0,0,0,0,0,0,0,'Twilight Idolater - On Aggro - Say Line 0 (TDB)'),
(8419,0,3,0,'',0,0,100,0,6000,9000,24000,26000,0,11,11962,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Twilight Idolater - In Combat - Cast ''Immolate'' (TDB)'),
(8566,0,0,0,'',0,0,100,0,0,0,2300,3900,0,11,6660,64,0,0,0,0,2,0,0,0,0,0,0,0,0,'Dark Iron Lookout - In Combat - Cast ''Shoot'' 6660 (TDB); 6660 for TDB 88445, whose trigger 88444 is not in 7.3.5'),
(8566,0,1,0,'',2,0,100,1,0,15,0,0,0,25,1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,'Dark Iron Lookout - Between 0-15% Health - Flee For Assist (No Repeat) (TDB)'),
(8566,0,2,0,'',9,0,100,0,0,5,15000,17000,0,11,32915,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Dark Iron Lookout - Within 0-5 Range - Cast ''Raptor Strike'' (TDB)'),
(8566,0,3,0,'',0,0,100,0,8000,11000,17000,25000,0,11,14443,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Dark Iron Lookout - In Combat - Cast ''Multi-Shot'' (TDB)'),
(8566,0,4,0,'',6,0,100,0,0,0,0,0,0,11,213738,34,0,0,0,0,7,0,0,0,0,0,0,0,0,'Dark Iron Lookout - On Death - Killer Gets ''Taste of Blood'' (Legion''s spell list: a death cast on the killer)'),
(8566,0,5,0,'',6,0,100,0,0,0,0,0,0,11,215377,34,0,0,0,0,7,0,0,0,0,0,0,0,0,'Dark Iron Lookout - On Death - Killer Gets ''The Maw Must Feed'' (Legion''s spell list: a death cast on the killer)'),
(8637,0,0,0,'',9,0,100,0,0,5,11000,12000,0,11,11976,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Dark Iron Watchman - Within 0-5 Range - Cast ''Strike'' (TDB)'),
(8637,0,1,0,'',6,0,100,0,0,0,0,0,0,11,213738,34,0,0,0,0,7,0,0,0,0,0,0,0,0,'Dark Iron Watchman - On Death - Killer Gets ''Taste of Blood'' (Legion''s spell list: a death cast on the killer)'),
(8637,0,2,0,'',6,0,100,0,0,0,0,0,0,11,215377,34,0,0,0,0,7,0,0,0,0,0,0,0,0,'Dark Iron Watchman - On Death - Killer Gets ''The Maw Must Feed'' (Legion''s spell list: a death cast on the killer)'),
(9318,0,0,0,'',0,0,100,0,3000,4500,12000,16000,0,11,9573,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Incendosaur - In Combat - Cast ''Flame Breath'' (TDB)'),
(14621,0,0,0,'',0,0,100,0,0,0,3400,4700,0,11,9613,64,0,0,0,0,2,0,0,0,0,0,0,0,0,'Overseer Maltorius - In Combat - Cast ''Shadow Bolt'' (TDB)'),
(14621,0,1,0,'',0,0,100,0,6000,9000,25000,28000,0,11,13323,0,0,0,0,0,5,0,0,0,0,0,0,0,0,'Overseer Maltorius - In Combat - Cast ''Polymorph'' (TDB)'),
(14621,0,2,0,'',0,0,100,0,4000,12000,16000,22000,0,11,11639,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Overseer Maltorius - In Combat - Cast ''Shadow Word: Pain'' (TDB)'),
(14621,0,3,0,'',2,0,100,1,0,30,0,0,0,11,11974,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Overseer Maltorius - Between 0-30% Health - Cast ''Power Word: Shield'' (No Repeat) (TDB)'),
(14621,0,4,0,'',6,0,100,0,0,0,0,0,0,11,213738,34,0,0,0,0,7,0,0,0,0,0,0,0,0,'Overseer Maltorius - On Death - Killer Gets ''Taste of Blood'' (Legion''s spell list: a death cast on the killer)'),
(14622,0,0,0,'',0,0,100,0,0,0,2300,3900,0,11,6660,64,0,0,0,0,2,0,0,0,0,0,0,0,0,'Thorium Brotherhood Lookout - In Combat - Cast ''Shoot'' (TDB)'),
(14622,0,1,0,'',2,0,100,1,0,15,0,0,0,25,1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,'Thorium Brotherhood Lookout - Between 0-15% Health - Flee For Assist (No Repeat) (TDB)'),
(14622,0,2,0,'',9,0,100,0,0,20,8000,9000,0,11,6533,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Thorium Brotherhood Lookout - Within 0-20 Range - Cast ''Net'' (TDB)'),
(26214,0,0,0,'',0,0,100,0,1000,5000,10000,11000,0,11,3131,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Frigid Lieutenant - IC - Cast Frost Breath (TDB)'),
(26214,0,1,0,'',4,0,100,0,0,0,0,0,0,1,0,2000,1,0,0,0,7,0,0,0,0,0,0,0,0,'Frigid Lieutenant - On aggro - Say text 0 (TDB)'),
(47270,0,0,0,'',4,0,100,0,0,0,0,0,0,11,22120,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Gravius Grimesilt - On Aggro - Cast ''Charge'' (No Repeat) (TDB)'),
(47270,0,1,0,'',0,0,100,0,5000,7000,120000,125000,0,11,32064,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Gravius Grimesilt - In Combat - Cast ''Battle Shout'' (TDB)'),
(47270,0,2,0,'',2,0,100,1,0,30,0,0,0,11,8599,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Gravius Grimesilt - Between 0-30% Health - Cast ''Enrage'' (No Repeat) (TDB)'),
(47270,0,4,0,'',4,0,100,0,0,0,0,0,0,1,1,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Gravius Grimesilt - On Aggro - Say Line 1 (Legion''s group 1 ''GET OUT OF MY DIGSITE!'', which the generic AI said on aggro)'),
(47270,0,5,0,'',6,0,100,0,0,0,0,0,0,11,213738,34,0,0,0,0,7,0,0,0,0,0,0,0,0,'Gravius Grimesilt - On Death - Killer Gets ''Taste of Blood'' (Legion''s spell list: a death cast on the killer)'),
(47275,0,0,0,'',9,0,100,0,0,5,11000,12000,0,11,11976,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Dark Iron Footman - Within 0-5 Range - Cast ''Strike'' (TDB)'),
(47275,0,5,0,'',6,0,100,0,0,0,0,0,0,11,215377,34,0,0,0,0,7,0,0,0,0,0,0,0,0,'Dark Iron Footman - On Death - Killer Gets ''The Maw Must Feed'' (Legion''s spell list: a death cast on the killer)'),
(47276,0,0,0,'',0,0,100,0,2000,4500,9000,12000,0,11,9053,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Dark Iron Excavator - In Combat - Cast ''Fireball'' (TDB)'),
(47276,0,1,0,'',9,0,100,0,5,30,13000,14500,0,11,8858,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Dark Iron Excavator - Within 5-30 Range - Cast ''Bomb'' (TDB)'),
(47276,0,5,0,'',6,0,100,0,0,0,0,0,0,11,213738,34,0,0,0,0,7,0,0,0,0,0,0,0,0,'Dark Iron Excavator - On Death - Killer Gets ''Taste of Blood'' (Legion''s spell list: a death cast on the killer)'),
(47276,0,6,0,'',6,0,100,0,0,0,0,0,0,11,215377,34,0,0,0,0,7,0,0,0,0,0,0,0,0,'Dark Iron Excavator - On Death - Killer Gets ''The Maw Must Feed'' (Legion''s spell list: a death cast on the killer)'),
(47309,0,0,0,'',0,0,100,0,0,0,3400,4700,0,11,9672,64,0,0,0,0,2,0,0,0,0,0,0,0,0,'Minister Kiyuubi - In Combat - Cast ''Frostbolt'' (TDB)'),
(47309,0,1,0,'',9,0,100,0,0,8,13600,14500,0,11,79850,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Minister Kiyuubi - Within 0-8 Range - Cast ''Frost Nova'' (TDB)'),
(47309,0,2,0,'',0,0,100,0,5000,9000,19000,25000,0,11,49906,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Minister Kiyuubi - In Combat - Cast ''Ice Lance'' (TDB)'),
(47309,0,3,0,'',4,0,100,0,0,0,0,0,0,1,1,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Minister Kiyuubi - On Aggro - Say Line 1 (Legion''s group 1 = TDB''s aggro line, BroadcastText 47704)'),
(47310,0,0,0,'',0,0,100,0,0,0,3400,4700,0,11,9613,64,0,0,0,0,2,0,0,0,0,0,0,0,0,'Minister Letherio - In Combat - Cast ''Shadow Bolt'' (TDB)'),
(47310,0,1,0,'',0,0,100,0,7000,12000,19000,22000,0,11,18266,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Minister Letherio - In Combat - Cast ''Curse of Agony'' (TDB)'),
(47310,0,2,0,'',2,0,100,0,0,40,14000,21000,0,11,84533,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Minister Letherio - Between 0-40% Health - Cast ''Drain Life'' (TDB)'),
(47311,0,0,0,'',0,0,100,0,2000,4500,12000,13000,0,11,13878,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Minister Finister - In Combat - Cast ''Scorch'' (TDB)'),
(47311,0,1,0,'',0,0,100,0,6000,9000,17000,22000,0,11,10452,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Minister Finister - In Combat - Cast ''Flame Buffet'' (TDB)'),
(47311,0,2,0,'',0,0,100,0,3000,12000,25000,29000,0,11,78906,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Minister Finister - In Combat - Cast ''Goblin Orderly'' (TDB)'),
(47434,0,10,0,'',0,0,100,0,0,0,2300,3900,0,11,6660,64,0,0,0,0,2,0,0,0,0,0,0,0,0,'Iron Summit Guard - In Combat - Cast ''Shoot'' (TDB)'),
(47434,0,11,0,'',2,0,100,1,0,15,0,0,0,25,1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,'Iron Summit Guard - Between 0-15% Health - Flee For Assist (No Repeat) (TDB)'),
(47434,0,12,0,'',9,0,100,0,0,20,8000,9000,0,11,12024,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Iron Summit Guard - Within 0-20 Range - Cast ''Net'' (TDB)'),
(47463,0,0,0,'',0,0,100,0,6000,9000,16500,22000,0,11,10733,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Searing Flamewraith - In Combat - Cast ''Flame Spray'' (TDB)'),
(47470,0,0,0,'',0,0,100,0,0,0,2300,3900,0,11,6660,64,0,0,0,0,2,0,0,0,0,0,0,0,0,'Cauldron Defender - In Combat - Cast ''Shoot'' (TDB)'),
(47533,0,0,0,'',0,0,100,0,5000,7000,18000,20000,0,11,5115,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Dark Iron Digmaster - In Combat - Cast ''Battle Command'' (TDB)'),
(47535,0,0,0,'',0,0,100,0,2000,4500,12000,15000,0,11,11977,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Dark Blacksmith - In Combat - Cast ''Rend'' (TDB)'),
(47535,0,1,0,'',9,0,100,0,0,20,5000,7000,0,11,6533,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Dark Blacksmith - Within 0-20 Range - Cast ''Net'' (TDB)'),
(47553,0,0,0,'',0,0,100,0,6000,9000,16500,22000,0,11,10733,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Rasha''krak - In Combat - Cast ''Flame Spray'' (TDB)'),
(47553,0,1,0,'',0,0,100,0,12000,16000,12000,16000,0,11,75024,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Rasha''krak - In Combat - Cast ''Rush of Flame'' (MoP''s row; spell from Legion''s list)');
DELETE FROM `creature_text` WHERE `CreatureID`=26214 AND `GroupID`=0;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
(26214,0,0,'You will not stop the Frost Lord from entering this world, mortal. The Tidehunter''s might will crush that of Ragnaros once and for all, leaving your land a frozen paradise!',12,0,100,1,2000,0,25372,0,0,0,'Frigid Lieutenant - aggro (TDB)');
-- Twilight Idolater: the TDB's aggro group 0 has four lines (BroadcastText 4380-4383); Legion's group 0 holds one (4383, id 0,
-- kept): ids 1-3 added (Legion's group 1, 4381, untouched).
DELETE FROM `creature_text` WHERE `CreatureID`=8419 AND `GroupID`=0 AND `ID` IN (1,2,3);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
(8419,0,1,'Infidels!',12,0,100,0,0,0,4380,0,0,0,'Twilight Idolater - aggro (TDB)'),
(8419,0,2,'You dare interrupt our prayer? Execute them!',12,0,100,0,0,0,4381,0,0,0,'Twilight Idolater - aggro (TDB)'),
(8419,0,3,'You will make a fitting sacrifice to Ragnaros.',12,0,100,0,0,0,4382,0,0,0,'Twilight Idolater - aggro (TDB)');
