-- Hillsbrad Foothills: the Crushridge ogres, yetis, creepers, Daggerspine nagas, Syndicate Spies, the Argus Shadow Mages, the
-- Stormpike Battleguards and the zone's rares fight with their abilities instead of melee only.
-- Legion: these 24 spawned templates have AIName SmartAI, no smart_scripts rows (entry or guid) and a creature_template_spell
-- list, so they cast nothing (SmartAI ignores the list). Their ogres and rares also lost their aggro lines (no creature_text).
-- Sourced: MoP's rows for these entries (pre-ledger base data from TDB 4.4.2 / AzerothCore, no MoP fix: no trailer), taken
-- spell by spell where Legion's creature_template_spell list (a 7.x sniff where it carries 7.x spells) has the spell; texts
-- by BroadcastTextID 1925-1927, 1191 (frFR in hotfixes broadcast_text_locale). Differences from MoP:
-- - Dropped, not in Legion's sniffed lists: Mug'thol's and Glommus's Demoralizing Shout 13730, Targ's Berserker Stance 7366 and
--   Thunderclap 8147, the Argus Shadow Mage's transform 4063 and its line (TDB 4.4.2 has Shadow Bolt only).
-- - Added from Legion's lists: Taste of Blood 213738 on Crushridge Ogre 2252, Brute 2253, Skhowl 2452 and Lo'Grosh 2453 (on
--   themselves, every 5-10 s, the generic AI's cadence, ours, as on Torn Fin Oracle in _85).
-- - Crushridge Warmonger 2287: TDB 4.4.2's Frenzy at 30% (own health) with MoP's frenzy emote; MoP's row cast it on a
--   friendly-health event at a target type with no parameters, and its call for help at 50% had no repeat and no one-shot flag
--   (it would fire every update): both left out.
-- - Ours: aggro lines without the one-shot flag (Legion resets events only at respawn; aggro fires once a fight anyway); the
--   Syndicate Spy's Sneak and Glommus's Battle Shout cast only when the aura is missing (32), the Spy's checked out of combat
--   every 30 s so it restealths after an evade; the Forest Creeper's second, phase-6 copy of its row dropped.
-- - Ok'rok Icetouch 121200 (a 7.x rare, no MoP or TDB rows): Frostbolt like the zone's casters, Bloodlust every 30-35 s, and
--   "Ice Block" 241722 (in 7.3.5 a 3 s interruptible cast whose only effect is a 5 s stun on its target: a crowd control on his
--   enemy, not a self-shield) on his victim after 8-12 s, then every 25-30 s. Not left to the generic AI, which would cast that
--   stun on a 5-10 s timer.
-- The one-shot rows (the Spy's flee, the Warmonger's Frenzy) stay used up after an evade until respawn unless the core change
-- JustReachedHome -> OnReset is taken.
-- Event 0 UPDATE_IC, 1 UPDATE_OOC (first min/max, repeat min/max), 2 HEALTH_PCT (min %, max %, repeat), 4 AGGRO, 9 RANGE (min,
-- max yd, repeat), 61 LINK; action 1 TALK (group), 11 CAST (flags 1 INTERRUPT_PREVIOUS, 32 AURA_NOT_PRESENT, 64 COMBAT_MOVE),
-- 25 FLEE_FOR_ASSIST (1 = with emote); targets 1 SELF, 2 VICTIM, 7 ACTION_INVOKER.
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (2242,2250,2251,2252,2253,2254,2255,2256,2257,2258,2287,2318,2349,2350,2368,2370,2417,2420,2421,2422,2452,2453,14284,121200) AND `ScriptName`='';
DELETE FROM `creature_text` WHERE `CreatureID` IN (2252,2253,2254,2255,2287,2417,2420,2422);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
(2252,0,0,'I''ll crush you!',12,0,50,0,0,0,1925,0,0,0,'Crushridge Ogre - aggro'),
(2252,0,1,'Me smash! You die!',12,0,50,0,0,0,1926,0,0,0,'Crushridge Ogre - aggro'),
(2252,0,2,'Raaar!!! Me smash $r!',12,0,50,0,0,0,1927,0,0,0,'Crushridge Ogre - aggro'),
(2253,0,0,'I''ll crush you!',12,0,50,0,0,0,1925,0,0,0,'Crushridge Brute - aggro'),
(2253,0,1,'Me smash! You die!',12,0,50,0,0,0,1926,0,0,0,'Crushridge Brute - aggro'),
(2253,0,2,'Raaar!!! Me smash $r!',12,0,50,0,0,0,1927,0,0,0,'Crushridge Brute - aggro'),
(2254,0,0,'I''ll crush you!',12,0,50,0,0,0,1925,0,0,0,'Crushridge Mauler - aggro'),
(2254,0,1,'Me smash! You die!',12,0,50,0,0,0,1926,0,0,0,'Crushridge Mauler - aggro'),
(2254,0,2,'Raaar!!! Me smash $r!',12,0,50,0,0,0,1927,0,0,0,'Crushridge Mauler - aggro'),
(2255,0,0,'I''ll crush you!',12,0,50,0,0,0,1925,0,0,0,'Crushridge Mage - aggro'),
(2255,0,1,'Me smash! You die!',12,0,50,0,0,0,1926,0,0,0,'Crushridge Mage - aggro'),
(2255,0,2,'Raaar!!! Me smash $r!',12,0,50,0,0,0,1927,0,0,0,'Crushridge Mage - aggro'),
(2287,0,0,'I''ll crush you!',12,0,50,0,0,0,1925,0,0,0,'Crushridge Warmonger - aggro'),
(2287,0,1,'Me smash! You die!',12,0,50,0,0,0,1926,0,0,0,'Crushridge Warmonger - aggro'),
(2287,0,2,'Raaar!!! Me smash $r!',12,0,50,0,0,0,1927,0,0,0,'Crushridge Warmonger - aggro'),
(2287,1,0,'%s goes into a frenzy!',16,0,100,0,0,0,1191,0,0,0,'Crushridge Warmonger - frenzy emote'),
(2417,0,0,'Raaar!!! Me smash $r!',12,0,100,0,0,0,1927,0,0,0,'Grel''borg the Miser - aggro'),
(2417,0,1,'Me smash! You die!',12,0,100,0,0,0,1926,0,0,0,'Grel''borg the Miser - aggro'),
(2417,0,2,'I''ll crush you!',12,0,100,0,0,0,1925,0,0,0,'Grel''borg the Miser - aggro'),
(2420,0,0,'Raaar!!! Me smash $r!',12,0,100,0,0,0,1927,0,0,0,'Targ - aggro'),
(2420,0,1,'Me smash! You die!',12,0,100,0,0,0,1926,0,0,0,'Targ - aggro'),
(2420,0,2,'I''ll crush you!',12,0,100,0,0,0,1925,0,0,0,'Targ - aggro'),
(2422,0,0,'Raaar!!! Me smash $r!',12,0,100,0,0,0,1927,0,0,0,'Glommus - aggro'),
(2422,0,1,'Me smash! You die!',12,0,100,0,0,0,1926,0,0,0,'Glommus - aggro'),
(2422,0,2,'I''ll crush you!',12,0,100,0,0,0,1925,0,0,0,'Glommus - aggro');
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid` IN (2242,2250,2251,2252,2253,2254,2255,2256,2257,2258,2287,2318,2349,2350,2368,2370,2417,2420,2421,2422,2452,2453,14284,121200);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(2242,0,0,0,'',1,0,100,0,1000,1000,30000,30000,0,11,22766,32,0,0,0,0,1,0,0,0,0,0,0,0,0,'Syndicate Spy - Out of Combat - Cast Sneak (Aura Not Present)'),
(2242,0,1,0,'',9,0,100,0,0,5,1800,9800,0,11,7159,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Syndicate Spy - Within 0-5 Range - Cast Backstab'),
(2242,0,2,0,'',2,0,100,1,0,15,0,0,0,25,1,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Syndicate Spy - Between 0-15% Health - Flee For Assist (No Repeat)'),
(2250,0,0,0,'',0,0,100,0,1400,10800,10800,21800,0,11,3131,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Mountain Yeti - In Combat - Cast Frost Breath'),
(2251,0,0,0,'',0,0,100,0,1500,7800,10800,20500,0,11,3131,1,0,0,0,0,2,0,0,0,0,0,0,0,0,'Giant Yeti - In Combat - Cast Frost Breath'),
(2252,0,0,0,'',4,0,10,0,0,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Crushridge Ogre - On Aggro - Say Line 0'),
(2252,0,1,0,'',0,0,100,0,5000,10000,5000,10000,0,11,213738,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Crushridge Ogre - In Combat - Cast Taste of Blood'),
(2253,0,0,0,'',4,0,10,0,0,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Crushridge Brute - On Aggro - Say Line 0'),
(2253,0,1,0,'',0,0,100,0,5000,10000,5000,10000,0,11,213738,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Crushridge Brute - In Combat - Cast Taste of Blood'),
(2254,0,0,0,'',4,0,10,0,0,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Crushridge Mauler - On Aggro - Say Line 0'),
(2254,0,1,0,'',0,0,100,0,4100,9300,10200,17900,0,11,11976,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Crushridge Mauler - In Combat - Cast Strike'),
(2254,0,2,0,'',0,0,100,0,7400,15800,7600,18700,0,11,6253,1,0,0,0,0,2,0,0,0,0,0,0,0,0,'Crushridge Mauler - In Combat - Cast Backhand'),
(2255,0,0,0,'',4,0,10,0,0,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Crushridge Mage - On Aggro - Say Line 0'),
(2255,0,1,0,'',0,0,100,0,0,0,3500,4800,0,11,9672,64,0,0,0,0,2,0,0,0,0,0,0,0,0,'Crushridge Mage - In Combat - Cast Frostbolt'),
(2255,0,2,0,'',0,0,100,0,5300,7400,11300,21200,0,11,6742,1,0,0,0,0,1,0,0,0,0,0,0,0,0,'Crushridge Mage - In Combat - Cast Bloodlust'),
(2256,0,0,0,'',0,0,100,0,6000,9900,18000,24200,0,11,9791,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Crushridge Enforcer - In Combat - Cast Head Crack'),
(2257,0,0,0,'',0,0,100,0,4200,12000,3900,20300,0,11,11976,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Mug''thol - In Combat - Cast Strike'),
(2258,0,0,0,'',0,0,100,0,5200,7300,6000,25700,0,11,6524,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Maggarrak - In Combat - Cast Ground Tremor'),
(2258,0,1,0,'',0,0,100,0,6400,18500,5900,28500,0,11,5568,1,0,0,0,0,1,0,0,0,0,0,0,0,0,'Maggarrak - In Combat - Cast Trample'),
(2287,0,0,0,'',4,0,10,0,0,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Crushridge Warmonger - On Aggro - Say Line 0'),
(2287,0,1,2,'',2,0,100,1,0,30,0,0,0,11,8269,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Crushridge Warmonger - Between 0-30% Health - Cast Frenzy (No Repeat)'),
(2287,0,2,0,'',61,0,100,0,0,0,0,0,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Crushridge Warmonger - Linked - Say Line 1 (frenzy emote)'),
(2318,0,0,0,'',0,0,100,0,0,0,3500,4900,0,11,20816,64,0,0,0,0,2,0,0,0,0,0,0,0,0,'Argus Shadow Mage - In Combat - Cast Shadow Bolt'),
(2349,0,0,0,'',0,0,100,0,16400,30200,5200,36300,0,11,3396,32,0,0,0,0,2,0,0,0,0,0,0,0,0,'Domesticated Creeper - In Combat - Cast Corrosive Poison'),
(2350,0,0,0,'',0,0,100,0,7800,15700,48300,66300,0,11,3396,32,0,0,0,0,2,0,0,0,0,0,0,0,0,'Forest Creeper - In Combat - Cast Corrosive Poison'),
(2368,0,0,0,'',0,0,100,0,1000,1000,180000,180000,0,11,7164,1,0,0,0,0,1,0,0,0,0,0,0,0,0,'Daggerspine Shorestalker - In Combat - Cast Defensive Stance'),
(2368,0,1,0,'',9,0,100,0,0,5,9000,13000,0,11,12555,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Daggerspine Shorestalker - Within 0-5 Range - Cast Pummel'),
(2370,0,0,0,'',0,0,100,0,5000,9000,12000,16000,0,11,3589,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Daggerspine Screamer - In Combat - Cast Deafening Screech'),
(2417,0,0,0,'',4,0,10,0,0,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Grel''borg the Miser - On Aggro - Say Line 0'),
(2417,0,1,0,'',0,0,100,0,3400,6500,29900,38100,0,11,6742,1,0,0,0,0,1,0,0,0,0,0,0,0,0,'Grel''borg the Miser - In Combat - Cast Bloodlust'),
(2417,0,2,0,'',0,0,100,0,2000,2000,36000,36000,0,11,4979,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Grel''borg the Miser - In Combat - Cast Quick Flame Ward'),
(2417,0,3,0,'',0,0,100,0,10500,19400,10800,23500,0,11,11990,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Grel''borg the Miser - In Combat - Cast Rain of Fire'),
(2420,0,0,0,'',4,0,10,0,0,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Targ - On Aggro - Say Line 0'),
(2420,0,1,0,'',0,0,100,0,4000,16500,6000,19600,0,11,15496,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Targ - In Combat - Cast Cleave'),
(2421,0,0,0,'',0,0,100,0,7900,13900,11800,26000,0,11,8379,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Muckrake - In Combat - Cast Disarm'),
(2421,0,1,0,'',0,0,100,0,13200,16200,6400,15700,0,11,12555,1,0,0,0,0,2,0,0,0,0,0,0,0,0,'Muckrake - In Combat - Cast Pummel'),
(2422,0,0,0,'',4,0,10,0,0,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Glommus - On Aggro - Say Line 0'),
(2422,0,1,0,'',0,0,100,0,500,1500,1100,9800,0,11,9128,33,0,0,0,0,1,0,0,0,0,0,0,0,0,'Glommus - In Combat - Cast Battle Shout (Aura Not Present)'),
(2422,0,2,0,'',0,0,100,0,6800,8800,9600,32800,0,11,11428,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Glommus - In Combat - Cast Knockdown'),
(2452,0,0,0,'',0,0,100,0,3000,5000,32000,38000,0,11,15971,1,0,0,0,0,1,0,0,0,0,0,0,0,0,'Skhowl - In Combat - Cast Demoralizing Roar'),
(2452,0,1,0,'',0,0,100,0,6000,8000,9000,12000,0,11,6253,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Skhowl - In Combat - Cast Backhand'),
(2452,0,2,0,'',2,0,100,0,0,50,19000,23000,0,11,16508,1,0,0,0,0,2,0,0,0,0,0,0,0,0,'Skhowl - Between 0-50% Health - Cast Intimidating Roar'),
(2452,0,3,0,'',0,0,100,0,5000,10000,5000,10000,0,11,213738,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Skhowl - In Combat - Cast Taste of Blood'),
(2453,0,0,0,'',0,0,100,0,3000,5000,30000,35000,0,11,6742,1,0,0,0,0,1,0,0,0,0,0,0,0,0,'Lo''Grosh - In Combat - Cast Bloodlust'),
(2453,0,1,0,'',0,0,100,0,1000,3000,35000,38000,0,11,2601,1,0,0,0,0,1,0,0,0,0,0,0,0,0,'Lo''Grosh - In Combat - Cast Fire Shield III'),
(2453,0,2,0,'',0,0,100,0,5000,8000,18000,22000,0,11,8814,1,0,0,0,0,2,0,0,0,0,0,0,0,0,'Lo''Grosh - In Combat - Cast Flame Spike'),
(2453,0,3,0,'',0,0,100,0,5000,10000,5000,10000,0,11,213738,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Lo''Grosh - In Combat - Cast Taste of Blood'),
(14284,0,0,0,'',4,0,100,0,0,0,0,0,0,11,22120,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Stormpike Battleguard - On Aggro - Cast Charge'),
(14284,0,1,0,'',0,0,100,0,4000,6000,10000,14000,0,11,3248,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Stormpike Battleguard - In Combat - Cast Improved Blocking'),
(14284,0,2,0,'',0,0,100,0,7000,10000,20000,25000,0,11,16509,1,0,0,0,0,2,0,0,0,0,0,0,0,0,'Stormpike Battleguard - In Combat - Cast Rend'),
(14284,0,3,0,'',0,0,100,0,3000,5000,5000,7000,0,11,22591,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Stormpike Battleguard - In Combat - Cast Strike'),
(121200,0,0,0,'',0,0,100,0,0,0,3400,4700,0,11,20822,64,0,0,0,0,2,0,0,0,0,0,0,0,0,'Ok''rok Icetouch - In Combat - Cast Frostbolt'),
(121200,0,1,0,'',0,0,100,0,2000,4000,30000,35000,0,11,6742,1,0,0,0,0,1,0,0,0,0,0,0,0,0,'Ok''rok Icetouch - In Combat - Cast Bloodlust'),
(121200,0,2,0,'',0,0,100,0,8000,12000,25000,30000,0,11,241722,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Ok''rok Icetouch - In Combat - Cast Ice Block');
