-- Hillsbrad Foothills: mobs that fought with melee only now cast their spells.
-- Syndicate Wizard 2319, Dun Garok Mountaineer 2344, Dalaran Summoner 2358, Daggerspine Shorehunter 2369, Torn Fin Oracle 2376 and
-- Crushridge Plunderer 2416 have AIName SmartAI in Legion but no smart_scripts rows, so SmartAI cast nothing and their
-- creature_template_spell lists were never used; Ro'Bark 14278 and Big Samras 14280 have no AI and no spells. Hillsbrad Miner
-- 2269 and Sentry 2270 (captured-human kill credit), Torn Fin Muckdweller 2374 and Coastrunner 2375 (a death data call) and High
-- Executor Darthalia 2215 (her timed lines) have Legion SmartAI that only does that work (ids 0-2), so their casts never ran;
-- Hillsbrad Foreman 2503 has AIName SmartAI and no rows at all. Their casts are added as ids 20 and up; Legion's rows stay.
-- Torn Fin Tidehunter 2377 has AIName SmartAI and no rows: AIName is cleared so the generic AI casts its sniffed list (Taste of
-- Blood) and flees for help at 15%, as Legion's other mobs of the zone do.
-- Sourced: MoP's final rows (987 waves and d012613c, after TDB 4.4.2 / AzerothCore), spells checked in the 7.3.5 DB2 (all exist,
-- none area-limited). Legion's own creature_template_spell lists (a 7.x sniff where they carry 7.x spells) win where they differ:
-- Torn Fin Oracle 2376 also casts Taste of Blood 213738 (its list), and Hillsbrad Miner 2269 casts Sunder Armor 11971 (its list)
-- instead of the TDB's Defensive Stance 7164, a stance a creature shows nothing of. Not in Legion's lists but kept from MoP: the
-- Wizard's Frost Armor, the Mountaineer's Holy Strike and Devotion Aura, the Shorehunter's Throw and Pummel, the Plunderer's
-- spells, Darthalia's, the Sentry's and Foreman's shouts. No sniffed timers exist for these mobs; Taste of Blood and Sunder
-- Armor take the generic AI's cadence (ours). Ours: Frost Armor (30 min) and Devotion Aura (4 min) are cast out of combat
-- whenever missing, checked every 30 s (MoP: Frost Armor every 30 min, Devotion Aura only on reset), so they come back after an
-- expiry or an evade. Left out: Crushridge Plunderer's aggro line (Legion has no creature_text for 2416). Insert-only for
-- smart_scripts.
-- The one-shot rows (flee for help, the Summoner's water elemental) stay used up after an evade until the mob respawns: Legion's
-- SmartAI resets its events only at (re)spawn (SmartAI::EnterEvadeMode / JustReachedHome do not call OnReset), pending the core
-- decision on JustReachedHome -> OnReset.
-- Event 0 UPDATE_IC, 1 UPDATE_OOC (first min/max, repeat min/max), 2 HEALTH_PCT (min %, max %), 4 AGGRO, 9 RANGE (min, max yd,
-- repeat min/max); action 11 CAST (cast flags 1 INTERRUPT_PREVIOUS, 2 TRIGGERED, 32 AURA_NOT_PRESENT, 64 COMBAT_MOVE),
-- 25 FLEE_FOR_ASSIST (1 = with emote); targets 0 NONE, 1 SELF, 2 VICTIM, 4 HOSTILE_LAST_AGGRO, 7 ACTION_INVOKER.
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (14278,14280) AND `ScriptName`='';
UPDATE `creature_template` SET `AIName`='' WHERE `entry`=2377 AND `AIName`='SmartAI' AND `ScriptName`='' AND NOT EXISTS (SELECT 1 FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid`=2377);
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid` IN (2319,2344,2358,2369,2376,2416,14278,14280);
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid` IN (2215,2269,2270,2374,2375,2503) AND `id` BETWEEN 20 AND 29;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(2319,0,0,0,'',1,0,100,0,1000,1000,30000,30000,0,11,12544,33,0,0,0,0,1,0,0,0,0,0,0,0,0,'Syndicate Wizard - Out of Combat - Cast Frost Armor (Aura Not Present)'),
(2319,0,1,0,'',0,0,100,0,0,0,3400,4700,0,11,20815,64,0,0,0,0,2,0,0,0,0,0,0,0,0,'Syndicate Wizard - In Combat - Cast Fireball'),
(2319,0,2,0,'',2,0,100,1,0,15,0,0,0,25,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,'Syndicate Wizard - Between 0-15% Health - Flee For Assist (No Repeat)'),
(2319,0,3,0,'',0,0,100,0,5000,8000,20000,22000,0,11,13323,0,0,0,0,0,4,0,0,0,0,0,0,0,0,'Syndicate Wizard - In Combat - Cast Polymorph'),
(2344,0,0,0,'',9,0,100,0,0,5,9000,15000,0,11,13953,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Dun Garok Mountaineer - Within 0-5 Range - Cast Holy Strike'),
(2344,0,1,0,'',2,0,100,1,0,30,0,0,0,25,1,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Dun Garok Mountaineer - Between 0-30% Health - Flee For Assist (No Repeat)'),
(2344,0,2,0,'',1,0,100,0,1000,1000,30000,30000,0,11,8258,33,0,0,0,0,1,0,0,0,0,0,0,0,0,'Dun Garok Mountaineer - Out of Combat - Cast Devotion Aura (Aura Not Present)'),
(2358,0,0,0,'',0,0,100,0,0,0,3400,4700,0,11,79858,64,0,0,0,0,2,0,0,0,0,0,0,0,0,'Dalaran Summoner - In Combat - Cast Frostbolt'),
(2358,0,1,0,'',2,0,100,1,0,15,0,0,0,25,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,'Dalaran Summoner - Between 0-15% Health - Flee For Assist (No Repeat)'),
(2358,0,2,0,'',2,0,100,1,0,40,0,0,0,11,87179,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'Dalaran Summoner - Between 0-40% Health - Cast Summon Water Elemental (No Repeat)'),
(2369,0,0,0,'',0,0,100,0,0,0,2200,3800,0,11,10277,64,0,0,0,0,2,0,0,0,0,0,0,0,0,'Daggerspine Shorehunter - In Combat - Cast Throw'),
(2369,0,1,0,'',2,0,100,1,0,15,0,0,0,25,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Daggerspine Shorehunter - Between 0-15% Health - Flee For Assist (No Repeat)'),
(2369,0,2,0,'',0,0,100,0,5000,8000,12000,15000,0,11,12555,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Daggerspine Shorehunter - In Combat - Cast Pummel'),
(2376,0,0,0,'',0,0,100,0,0,0,3400,4700,0,11,9532,64,0,0,0,0,2,0,0,0,0,0,0,0,0,'Torn Fin Oracle - In Combat - Cast Lightning Bolt'),
(2376,0,1,0,'',2,0,100,1,0,15,0,0,0,25,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,'Torn Fin Oracle - Between 0-15% Health - Flee For Assist (No Repeat)'),
(2376,0,2,0,'',0,0,100,0,5000,10000,5000,10000,0,11,213738,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Torn Fin Oracle - In Combat - Cast Taste of Blood'),
(2416,0,0,0,'',0,0,100,0,1800,3900,7900,16200,0,11,15496,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Crushridge Plunderer - In Combat - Cast Cleave'),
(2416,0,1,0,'',0,0,100,0,0,0,3500,4100,0,11,9143,64,0,0,0,0,2,0,0,0,0,0,0,0,0,'Crushridge Plunderer - In Combat - Cast Bomb'),
(14278,0,0,0,'',0,0,100,0,2400,4100,10800,13700,0,11,48288,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Ro''Bark - In Combat - Cast Mace Smash'),
(14280,0,0,0,'',0,0,100,0,2700,3400,8600,11400,0,11,31279,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Big Samras - In Combat - Cast Swipe'),
(2215,0,20,0,'',0,0,100,0,1000,3000,15000,20000,0,11,23511,1,0,0,0,0,1,0,0,0,0,0,0,0,0,'High Executor Darthalia - In Combat - Cast Demoralizing Shout'),
(2215,0,21,0,'',9,0,100,0,0,5,12000,15000,0,11,9080,1,0,0,0,0,2,0,0,0,0,0,0,0,0,'High Executor Darthalia - Within 0-5 Range - Cast Hamstring'),
(2215,0,22,0,'',9,0,100,0,0,5,9000,12000,0,11,15496,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'High Executor Darthalia - Within 0-5 Range - Cast Cleave'),
(2215,0,23,0,'',0,0,100,0,20000,30000,30000,45000,0,11,19134,1,0,0,0,0,1,0,0,0,0,0,0,0,0,'High Executor Darthalia - In Combat - Cast Frightening Shout'),
(2269,0,20,0,'',0,0,100,0,5000,8000,10000,15000,0,11,11971,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Hillsbrad Miner - In Combat - Cast Sunder Armor'),
(2269,0,21,0,'',2,0,100,1,0,30,0,0,0,25,1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,'Hillsbrad Miner - Between 0-30% Health - Flee For Assist (No Repeat)'),
(2270,0,20,0,'',0,0,100,0,3000,5000,120000,125000,0,11,32064,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Hillsbrad Sentry - In Combat - Cast Battle Shout'),
(2270,0,21,0,'',4,0,100,1,0,0,0,0,0,11,22120,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Hillsbrad Sentry - On Aggro - Cast Charge'),
(2270,0,22,0,'',2,0,100,1,0,15,0,0,0,25,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,'Hillsbrad Sentry - Between 0-15% Health - Flee For Assist (No Repeat)'),
(2374,0,20,0,'',9,0,100,0,0,5,8000,12000,0,11,3427,32,0,0,0,0,2,0,0,0,0,0,0,0,0,'Torn Fin Muckdweller - Within 0-5 Range - Cast Infected Wound'),
(2374,0,21,0,'',2,0,100,1,0,15,0,0,0,25,1,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Torn Fin Muckdweller - Between 0-15% Health - Flee For Assist (No Repeat)'),
(2375,0,20,0,'',0,0,100,0,0,0,2300,3900,0,11,10277,64,0,0,0,0,2,0,0,0,0,0,0,0,0,'Torn Fin Coastrunner - In Combat - Cast Throw'),
(2375,0,21,0,'',2,0,100,1,0,15,0,0,0,25,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Torn Fin Coastrunner - Between 0-15% Health - Flee For Assist (No Repeat)'),
(2503,0,20,0,'',0,0,100,0,1000,3000,11000,15000,0,11,5115,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Hillsbrad Foreman - In Combat - Cast Battle Command'),
(2503,0,21,0,'',2,0,100,1,0,10,0,0,0,25,1,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Hillsbrad Foreman - Between 0-10% Health - Flee For Assist (No Repeat)');
