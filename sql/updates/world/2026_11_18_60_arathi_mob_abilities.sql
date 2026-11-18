-- Arathi Highlands: the zone's ogres, trolls, kobolds, Syndicate, Stromgarde and Dabyrie humans, nagas, exiles, creepers, buzzards,
-- Hammerfall and Refuge Pointe guards and rares fight with their abilities on the sniffed timers, and the ogres shout on aggro.
-- Part 1 - Legion: 49 spawned templates of zone 45 have AIName SmartAI and no smart_scripts rows (by entry or guid), so they cast
-- nothing (SmartAI ignores creature_template_spell). Seven more (2559, 2581, 2582, 2618, 2621, 2760, 2773) have no AI and run the
-- generic AI, which casts its list on a cd..2cd timer at any moment (Rushing Charge mid-fight, Shield Bash with nothing to interrupt).
-- Sourced: TrinityCore SmartAI of TDB 12.1.0 (the same rows in TDB 4.4.2), taken spell by spell where Legion's creature_template_spell
-- list (7.x data) has the spell or there is no list. Differences, ours:
-- - Rushing Charge (Highland Strider), Encasing Webs (Plains/Giant Plains Creeper), Impaling Pull (Or'Kalar): TDB targets the caster;
--   Legion lets a caster aim an enemy spell at itself (it would charge, web or pull itself), so they target the victim.
-- - Boulderfist Shaman 2570: TDB's heal-a-friend row (friendly-health event with an invoker target) is dropped; the self heal stays;
--   its aggro line is said by itself (TDB: by the invoker, which could make an attacking creature the speaker).
-- - Stromgarde Troll Hunter 2583 (and 2584/2585 below): TDB's death cast 8894 Stromgarde Death is not in 7.3.5.
-- - Syndicate Highwayman 2586 and Prowler 2588: Sneak 22766 out of combat when missing. TDB has no Sneak row (its rows start at id 2),
--   but Legion's 7.x lists carry Sneak and its template addons the stealth visual (bytes1 0x20000); MoP has the same row.
-- - Rumbling Exile 2592: Hardened out of combat when missing, in place of TDB's respawn event.
-- - Ruul Onestone 2602: Legion's list has Lava Burst 79886 and Lava Gout 82641, not TDB's Frostbolt: Lava Burst as his nuke, Lava Gout
--   every 15-20 s. Hammerfall Grunt 2619: Sunder Armor as Legion's list's 11971 (TDB 15572). Rutherford Twing 15126: no Battle Shout
--   in Legion's list; Backhand 6253 (in the list) with MoP's timers. Hammerfall Guardian 2621: TDB's Shoot kept (ranged weapon).
-- - Burning/Cresting Exile 2760/2761: TDB's despawn when hit by the charms' banish spells 4130/4131 (Cresting/Thundering Charm drops).
-- - Legion's 7.x lists' death casts, used as the generic AI would (AggressorAI::JustDied: on the killer, only when the killer lacks
--   the aura): Taste of Blood 213738 on 2588/2590/2591, The Maw Must Feed 215377 on 2570 (not in TDB).
-- Aggro lines: BroadcastTextID 1925-1927 as TDB (the client localizes them; Hillsbrad's ogres use the same ids).
-- Part 2 - Legion's own rows for Stromgarde Defender 2584, Kovork 2603, Molok 2604, Zalas 2605, Commander Amaren 2608, Refuge Pointe
-- Defender 10696, Samuel Hawke 15127, Defiler Elite 15128 and League of Arathor Elite 15130 are an EventAI conversion: their casts
-- have target NONE (the last invoker; nothing sets one on these mobs except an aggro row, so Kovork, Molok, Zalas, Amaren, the
-- Stromgarde Defenders and the Elites never cast them at all), timed rows carry NOT_REPEATABLE, and Kovork's Frenzy row is at 50-50%. Replaced by TDB's
-- rows (Kovork Frenzy 0-30% once; Molok Backhand; Zalas Wither Touch, Chains of Ice, Polymorph, Enrage 40%, Shadow Bolt Volley; Amaren
-- Battle Shout; Defenders Shoot, Defensive Stance on aggro, Shield Bash on a casting victim; Elites/Samuel Hawke Cleave). Ours: Samuel
-- Hawke's Backhand, Whirlwind and Mortal Strike and the Elites' Shield Bash (Legion's spells and timers, now aimed at the victim and
-- repeating); Samuel Hawke's Charge on aggro is kept as it was (it already hits the attacker).
-- Event 0 UPDATE_IC, 1 UPDATE_OOC, 2 HEALTH_PCT, 4 AGGRO, 8 SPELLHIT, 9 RANGE, 13 VICTIM_CASTING; action 1 TALK, 11 CAST (flags 2 TRIGGERED,
-- 32 AURA_NOT_PRESENT, 64 COMBAT_MOVE), 25 FLEE_FOR_ASSIST, 41 FORCE_DESPAWN; targets 1 SELF, 2 VICTIM, 4 HOSTILE_LAST_AGGRO,
-- 5 HOSTILE_RANDOM, 7 INVOKER (SmartScriptMgr.h).
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (2552,2553,2554,2555,2556,2557,2558,2559,2560,2561,2562,2563,2564,2565,2566,2567,2569,2570,2571,2572,2573,2574,2579,2580,2581,2582,2583,2586,2587,2588,2589,2590,2591,2592,2595,2596,2597,2599,2600,2602,2611,2612,2618,2619,2621,2733,2760,2761,2762,2773,2783,2793,4479,4480,4481,15126) AND `ScriptName`='';
DELETE FROM `creature_text` WHERE `CreatureID` IN (2562,2564,2566,2567,2569,2570,2571,2602);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
(2562,0,0,'I''ll crush you!',12,0,100,0,0,0,1925,0,0,0,'Boulderfist Ogre - aggro'),
(2562,0,1,'Me smash! You die!',12,0,100,0,0,0,1926,0,0,0,'Boulderfist Ogre - aggro'),
(2562,0,2,'Raaar!!! Me smash $r!',12,0,100,0,0,0,1927,0,0,0,'Boulderfist Ogre - aggro'),
(2564,0,0,'I''ll crush you!',12,0,100,0,0,0,1925,0,0,0,'Boulderfist Enforcer - aggro'),
(2564,0,1,'Me smash! You die!',12,0,100,0,0,0,1926,0,0,0,'Boulderfist Enforcer - aggro'),
(2564,0,2,'Raaar!!! Me smash $r!',12,0,100,0,0,0,1927,0,0,0,'Boulderfist Enforcer - aggro'),
(2566,0,0,'I''ll crush you!',12,0,100,0,0,0,1925,0,0,0,'Boulderfist Brute - aggro'),
(2566,0,1,'Me smash! You die!',12,0,100,0,0,0,1926,0,0,0,'Boulderfist Brute - aggro'),
(2566,0,2,'Raaar!!! Me smash $r!',12,0,100,0,0,0,1927,0,0,0,'Boulderfist Brute - aggro'),
(2567,0,0,'I''ll crush you!',12,0,100,0,0,0,1925,0,0,0,'Boulderfist Magus - aggro'),
(2567,0,1,'Me smash! You die!',12,0,100,0,0,0,1926,0,0,0,'Boulderfist Magus - aggro'),
(2567,0,2,'Raaar!!! Me smash $r!',12,0,100,0,0,0,1927,0,0,0,'Boulderfist Magus - aggro'),
(2569,0,0,'I''ll crush you!',12,0,100,0,0,0,1925,0,0,0,'Boulderfist Mauler - aggro'),
(2569,0,1,'Me smash! You die!',12,0,100,0,0,0,1926,0,0,0,'Boulderfist Mauler - aggro'),
(2569,0,2,'Raaar!!! Me smash $r!',12,0,100,0,0,0,1927,0,0,0,'Boulderfist Mauler - aggro'),
(2570,0,0,'I''ll crush you!',12,0,100,0,0,0,1925,0,0,0,'Boulderfist Shaman - aggro'),
(2570,0,1,'Me smash! You die!',12,0,100,0,0,0,1926,0,0,0,'Boulderfist Shaman - aggro'),
(2570,0,2,'Raaar!!! Me smash $r!',12,0,100,0,0,0,1927,0,0,0,'Boulderfist Shaman - aggro'),
(2571,0,0,'I''ll crush you!',12,0,100,0,0,0,1925,0,0,0,'Boulderfist Lord - aggro'),
(2571,0,1,'Me smash! You die!',12,0,100,0,0,0,1926,0,0,0,'Boulderfist Lord - aggro'),
(2571,0,2,'Raaar!!! Me smash $r!',12,0,100,0,0,0,1927,0,0,0,'Boulderfist Lord - aggro'),
(2602,0,0,'I''ll crush you!',12,0,100,0,0,0,1925,0,0,0,'Ruul Onestone - aggro'),
(2602,0,1,'Me smash! You die!',12,0,100,0,0,0,1926,0,0,0,'Ruul Onestone - aggro'),
(2602,0,2,'Raaar!!! Me smash $r!',12,0,100,0,0,0,1927,0,0,0,'Ruul Onestone - aggro');
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid` IN (2552,2553,2554,2555,2556,2557,2558,2559,2560,2561,2562,2563,2564,2565,2566,2567,2569,2570,2571,2572,2573,2574,2579,2580,2581,2582,2583,2586,2587,2588,2589,2590,2591,2592,2595,2596,2597,2599,2600,2602,2611,2612,2618,2619,2621,2733,2760,2761,2762,2773,2783,2793,4479,4480,4481,15126);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(2552,0,0,0,'',0,0,100,0,5000,5000,20000,25000,0,11,4974,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Witherbark Troll - In Combat - Cast Wither Touch'),
(2553,0,0,0,'',1,0,100,1,3000,5000,0,0,0,11,11939,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Witherbark Shadowcaster - Out of Combat - Cast Summon Imp (No Repeat)'),
(2553,0,1,0,'',0,0,100,0,0,0,3400,4700,0,11,9613,64,0,0,0,0,2,0,0,0,0,0,0,0,0,'Witherbark Shadowcaster - In Combat - Cast Shadow Bolt'),
(2554,0,0,0,'',0,0,100,0,5000,5000,20000,25000,0,11,4974,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Witherbark Axe Thrower - In Combat - Cast Wither Touch'),
(2555,0,0,0,'',0,0,100,0,5000,8000,25000,37000,0,11,39591,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Witherbark Witch Doctor - In Combat - Cast Searing Totem'),
(2555,0,1,0,'',2,0,100,1,0,40,0,0,0,11,5605,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'Witherbark Witch Doctor - Between 0-40% Health - Cast Healing Ward (No Repeat)'),
(2556,0,0,0,'',0,0,100,0,5000,5000,20000,25000,0,11,4974,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Witherbark Headhunter - In Combat - Cast Wither Touch'),
(2556,0,1,0,'',0,0,100,0,7000,8000,14000,15000,0,11,6533,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Witherbark Headhunter - In Combat - Cast Net'),
(2557,0,0,0,'',0,0,100,0,5000,6000,19000,27000,0,11,6726,0,0,0,0,0,4,0,0,0,0,0,0,0,0,'Witherbark Shadow Hunter - In Combat - Cast Silence'),
(2558,0,0,0,'',0,0,100,0,5000,5000,20000,25000,0,11,4974,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Witherbark Berserker - In Combat - Cast Wither Touch'),
(2558,0,1,0,'',2,0,100,1,0,30,0,0,0,11,3019,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Witherbark Berserker - Between 0-30% Health - Cast Frenzy (No Repeat)'),
(2559,0,0,0,'',0,0,100,0,4000,6000,12000,15000,0,11,13445,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Highland Strider - In Combat - Cast Rend'),
(2559,0,1,0,'',4,0,100,0,0,0,0,0,0,11,6268,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Highland Strider - On Aggro - Cast Rushing Charge'),
(2560,0,0,0,'',0,0,100,0,5000,8000,15000,15000,0,11,83366,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Highland Thrasher - In Combat - Cast Howling Screech'),
(2561,0,0,0,'',0,0,100,0,7000,8000,14000,16000,0,11,3393,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Highland Fleshstalker - In Combat - Cast Consume Flesh'),
(2562,0,0,0,'',4,0,20,0,0,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Boulderfist Ogre - On Aggro - Say Line 0'),
(2562,0,1,0,'',2,0,100,0,0,60,22000,25000,0,11,4955,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Boulderfist Ogre - Between 0-60% Health - Cast Fist of Stone'),
(2563,0,0,0,'',0,0,100,0,5000,6000,14000,15000,0,11,744,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Plains Creeper - In Combat - Cast Poison'),
(2563,0,1,0,'',9,0,100,0,8,20,15000,25000,0,11,4962,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Plains Creeper - Within 8-20 Range - Cast Encasing Webs'),
(2564,0,0,0,'',4,0,20,0,0,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Boulderfist Enforcer - On Aggro - Say Line 0'),
(2564,0,1,0,'',2,0,100,0,0,60,22000,25000,0,11,4955,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Boulderfist Enforcer - Between 0-60% Health - Cast Fist of Stone'),
(2565,0,0,0,'',0,0,100,0,5000,6000,14000,15000,0,11,744,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Giant Plains Creeper - In Combat - Cast Poison'),
(2565,0,1,0,'',9,0,100,0,8,20,15000,25000,0,11,4962,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Giant Plains Creeper - Within 8-20 Range - Cast Encasing Webs'),
(2566,0,0,0,'',4,0,20,0,0,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Boulderfist Brute - On Aggro - Say Line 0'),
(2566,0,1,0,'',2,0,100,0,0,60,22000,25000,0,11,4955,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Boulderfist Brute - Between 0-60% Health - Cast Fist of Stone'),
(2566,0,2,0,'',9,0,100,0,0,8,15000,25000,0,11,84709,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Boulderfist Brute - Within 0-8 Range - Cast Stomp'),
(2567,0,0,0,'',4,0,20,0,0,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Boulderfist Magus - On Aggro - Say Line 0'),
(2567,0,1,0,'',0,0,100,0,0,0,3400,4700,0,11,20822,64,0,0,0,0,2,0,0,0,0,0,0,0,0,'Boulderfist Magus - In Combat - Cast Frostbolt'),
(2567,0,2,0,'',9,0,100,0,0,8,15000,25000,0,11,11831,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Boulderfist Magus - Within 0-8 Range - Cast Frost Nova'),
(2569,0,0,0,'',4,0,20,0,0,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Boulderfist Mauler - On Aggro - Say Line 0'),
(2569,0,1,0,'',2,0,100,0,0,60,22000,25000,0,11,4955,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'Boulderfist Mauler - Between 0-60% Health - Cast Fist of Stone'),
(2570,0,0,0,'',4,0,20,0,0,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Boulderfist Shaman - On Aggro - Say Line 0'),
(2570,0,1,0,'',0,0,100,0,0,0,3400,4700,0,11,9532,64,0,0,0,0,2,0,0,0,0,0,0,0,0,'Boulderfist Shaman - In Combat - Cast Lightning Bolt'),
(2570,0,2,0,'',2,0,100,0,0,40,22000,25000,0,11,11986,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'Boulderfist Shaman - Between 0-40% Health - Cast Healing Wave'),
(2570,0,3,0,'',6,0,100,0,0,0,0,0,0,11,215377,34,0,0,0,0,7,0,0,0,0,0,0,0,0,'Boulderfist Shaman - On Death - Cast The Maw Must Feed on Killer (Aura Not Present)'),
(2571,0,0,0,'',4,0,20,0,0,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Boulderfist Lord - On Aggro - Say Line 0'),
(2571,0,1,0,'',2,0,100,0,0,60,22000,25000,0,11,4955,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'Boulderfist Lord - Between 0-60% Health - Cast Fist of Stone'),
(2571,0,2,0,'',4,0,100,0,0,0,0,0,0,11,8258,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Boulderfist Lord - On Aggro - Cast Devotion Aura'),
(2572,0,0,0,'',0,0,100,0,5000,6000,12000,13000,0,11,11976,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Drywhisker Kobold - In Combat - Cast Strike'),
(2573,0,0,0,'',0,0,100,0,0,0,3400,4700,0,11,20822,64,0,0,0,0,2,0,0,0,0,0,0,0,0,'Drywhisker Surveyor - In Combat - Cast Frostbolt'),
(2574,0,0,0,'',0,0,100,0,5000,8000,12000,15000,0,11,82617,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Drywhisker Digger - In Combat - Cast Heave'),
(2579,0,0,0,'',0,0,100,0,5000,8000,12000,15000,0,11,8139,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Mesa Buzzard - In Combat - Cast Fevered Fatigue'),
(2580,0,0,0,'',0,0,100,0,9600,15400,39100,65100,0,11,8139,32,0,0,0,0,2,0,0,0,0,0,0,0,0,'Elder Mesa Buzzard - In Combat - Cast Fevered Fatigue (Aura Not Present)'),
(2581,0,0,0,'',13,0,100,0,5000,8000,0,0,0,11,82800,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Dabyrie Militia - Victim Casting - Cast Shield Bash'),
(2582,0,0,0,'',0,0,100,0,8000,8000,22000,23000,0,11,80382,0,0,0,0,0,4,0,0,0,0,0,0,0,0,'Dabyrie Laborer - In Combat - Cast Dirt Toss'),
(2582,0,1,0,'',0,0,100,0,5000,5000,12000,12500,0,11,6016,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Dabyrie Laborer - In Combat - Cast Pierce Armor'),
(2583,0,0,0,'',2,0,100,0,0,50,12000,18000,0,11,17137,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Stromgarde Troll Hunter - Between 0-50% Health - Cast Flash Heal'),
(2586,0,0,0,'',1,0,100,0,1000,1000,30000,30000,0,11,22766,32,0,0,0,0,1,0,0,0,0,0,0,0,0,'Syndicate Highwayman - Out of Combat - Cast Sneak (Aura Not Present)'),
(2586,0,1,0,'',0,0,100,0,3900,6900,6000,9000,0,11,37685,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Syndicate Highwayman - In Combat - Cast Backstab'),
(2587,0,0,0,'',0,0,100,0,0,0,2300,3900,0,11,6660,64,0,0,0,0,2,0,0,0,0,0,0,0,0,'Syndicate Pathstalker - In Combat - Cast Shoot'),
(2587,0,1,0,'',2,0,100,1,0,15,0,0,0,25,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,'Syndicate Pathstalker - Between 0-15% Health - Flee For Assist (No Repeat)'),
(2588,0,0,0,'',1,0,100,0,1000,1000,30000,30000,0,11,22766,32,0,0,0,0,1,0,0,0,0,0,0,0,0,'Syndicate Prowler - Out of Combat - Cast Sneak (Aura Not Present)'),
(2588,0,1,0,'',0,0,100,0,5000,8000,12000,15000,0,11,14873,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Syndicate Prowler - In Combat - Cast Sinister Strike'),
(2588,0,2,0,'',0,0,100,0,9000,11000,18000,25000,0,11,6713,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Syndicate Prowler - In Combat - Cast Disarm'),
(2588,0,3,0,'',6,0,100,0,0,0,0,0,0,11,213738,34,0,0,0,0,7,0,0,0,0,0,0,0,0,'Syndicate Prowler - On Death - Cast Taste of Blood on Killer (Aura Not Present)'),
(2589,0,0,0,'',2,0,100,1,0,15,0,0,0,25,1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,'Syndicate Mercenary - Between 0-15% Health - Flee For Assist (No Repeat)'),
(2590,0,0,0,'',0,0,100,0,0,0,3400,4700,0,11,9613,64,0,0,0,0,2,0,0,0,0,0,0,0,0,'Syndicate Conjuror - In Combat - Cast Shadow Bolt'),
(2590,0,1,0,'',2,0,100,1,0,15,0,0,0,25,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,'Syndicate Conjuror - Between 0-15% Health - Flee For Assist (No Repeat)'),
(2590,0,2,0,'',6,0,100,0,0,0,0,0,0,11,213738,34,0,0,0,0,7,0,0,0,0,0,0,0,0,'Syndicate Conjuror - On Death - Cast Taste of Blood on Killer (Aura Not Present)'),
(2591,0,0,0,'',0,0,100,0,0,0,3400,4700,0,11,9672,64,0,0,0,0,2,0,0,0,0,0,0,0,0,'Syndicate Magus - In Combat - Cast Frostbolt'),
(2591,0,1,0,'',2,0,100,1,0,15,0,0,0,25,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,'Syndicate Magus - Between 0-15% Health - Flee For Assist (No Repeat)'),
(2591,0,2,0,'',0,0,100,0,8000,8000,18000,25000,0,11,8364,0,0,0,0,0,4,0,0,0,0,0,0,0,0,'Syndicate Magus - In Combat - Cast Blizzard'),
(2591,0,3,0,'',6,0,100,0,0,0,0,0,0,11,213738,34,0,0,0,0,7,0,0,0,0,0,0,0,0,'Syndicate Magus - On Death - Cast Taste of Blood on Killer (Aura Not Present)'),
(2592,0,0,0,'',1,0,100,0,1000,1000,30000,30000,0,11,82839,32,0,0,0,0,1,0,0,0,0,0,0,0,0,'Rumbling Exile - Out of Combat - Cast Hardened (Aura Not Present)'),
(2592,0,1,0,'',0,0,100,0,5000,8000,12000,15000,0,11,82841,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Rumbling Exile - In Combat - Cast Rock Bash'),
(2595,0,0,0,'',4,0,100,0,0,0,0,0,0,11,76892,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Daggerspine Raider - On Aggro - Cast Serpentine Lunge'),
(2595,0,1,0,'',0,0,100,0,7000,8000,14000,15000,0,11,6533,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Daggerspine Raider - In Combat - Cast Net'),
(2596,0,0,0,'',0,0,100,0,0,0,3400,4700,0,11,9532,64,0,0,0,0,2,0,0,0,0,0,0,0,0,'Daggerspine Sorceress - In Combat - Cast Lightning Bolt'),
(2596,0,1,0,'',2,0,100,1,0,15,0,0,0,25,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,'Daggerspine Sorceress - Between 0-15% Health - Flee For Assist (No Repeat)'),
(2597,0,0,0,'',4,0,100,0,0,0,0,0,0,11,32064,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Lord Falconcrest - On Aggro - Cast Battle Shout'),
(2597,0,1,0,'',0,0,100,0,5000,8000,18000,22000,0,11,6713,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Lord Falconcrest - In Combat - Cast Disarm'),
(2599,0,0,0,'',0,0,100,0,5000,8000,12000,15000,0,11,80182,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Otto - In Combat - Cast Uppercut'),
(2600,0,0,0,'',0,0,100,0,5000,8000,28000,38000,0,11,14515,0,0,0,0,0,4,0,0,0,0,0,0,0,0,'Singer - In Combat - Cast Dominate Mind'),
(2602,0,0,0,'',4,0,20,0,0,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Ruul Onestone - On Aggro - Say Line 0'),
(2602,0,1,0,'',2,0,100,1,0,25,0,0,0,11,6742,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Ruul Onestone - Between 0-25% Health - Cast Bloodlust (No Repeat)'),
(2602,0,2,0,'',0,0,100,0,0,0,3400,4700,0,11,79886,64,0,0,0,0,2,0,0,0,0,0,0,0,0,'Ruul Onestone - In Combat - Cast Lava Burst'),
(2602,0,3,0,'',0,0,100,0,8000,12000,15000,20000,0,11,82641,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Ruul Onestone - In Combat - Cast Lava Gout'),
(2611,0,0,0,'',0,0,100,0,12400,16200,23500,31400,0,11,6524,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Fozruk - In Combat - Cast Ground Tremor'),
(2611,0,1,0,'',0,0,100,0,5400,8600,10700,20900,0,11,5568,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Fozruk - In Combat - Cast Trample'),
(2612,0,0,0,'',0,0,100,0,5000,8000,12000,15000,0,11,13953,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Lieutenant Valorcall - In Combat - Cast Holy Strike'),
(2618,0,0,0,'',0,0,100,0,5000,8000,12000,15000,0,11,15572,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Hammerfall Peon - In Combat - Cast Sunder Armor'),
(2619,0,0,0,'',0,0,100,0,5000,8000,12000,15000,0,11,11971,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Hammerfall Grunt - In Combat - Cast Sunder Armor'),
(2619,0,1,0,'',2,0,100,1,0,40,0,0,0,11,82836,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'Hammerfall Grunt - Between 0-40% Health - Cast Blood Fury (No Repeat)'),
(2621,0,0,0,'',0,0,100,0,0,0,2000,4000,0,11,6660,64,0,0,0,0,2,0,0,0,0,0,0,0,0,'Hammerfall Guardian - In Combat - Cast Shoot'),
(2621,0,1,0,'',9,0,100,0,0,5,11000,14000,0,11,12169,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Hammerfall Guardian - Within 0-5 Range - Cast Shield Block'),
(2621,0,2,0,'',0,0,100,0,5000,9000,8000,13000,0,11,12170,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Hammerfall Guardian - In Combat - Cast Revenge'),
(2733,0,0,0,'',2,0,100,1,0,40,0,0,0,11,54633,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'Apothecary Jorell - Between 0-40% Health - Cast Drink Healing Potion (No Repeat)'),
(2733,0,1,0,'',0,0,100,0,5000,8000,15000,15000,0,11,84713,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Apothecary Jorell - In Combat - Cast Toxic Potion'),
(2760,0,0,0,'',8,0,100,0,4130,0,0,0,0,41,500,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Burning Exile - On Spellhit ''Banish Burning Exile'' - Despawn'),
(2761,0,0,0,'',1,0,100,1,1000,1000,1800000,1800000,0,11,12544,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Cresting Exile - Out of Combat - Cast Frost Armor (No Repeat)'),
(2761,0,1,0,'',8,0,100,0,4131,0,0,0,0,41,500,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Cresting Exile - On Spellhit ''Banish Cresting Exile'' - Despawn'),
(2762,0,0,0,'',0,0,100,0,0,0,3400,4700,0,11,9532,64,0,0,0,0,2,0,0,0,0,0,0,0,0,'Thundering Exile - In Combat - Cast Lightning Bolt'),
(2762,0,1,0,'',9,0,100,0,0,20,14000,17000,0,11,11824,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Thundering Exile - Within 0-20 Range - Cast Shock'),
(2773,0,0,0,'',9,0,100,0,10,40,15000,25000,0,11,92072,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Or''Kalar - Within 10-40 Range - Cast Impaling Pull'),
(2773,0,1,0,'',9,0,100,0,0,8,15000,25000,0,11,84709,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Or''Kalar - Within 0-8 Range - Cast Stomp'),
(2783,0,0,0,'',0,0,100,0,0,0,3400,4700,0,11,9613,64,0,0,0,0,2,0,0,0,0,0,0,0,0,'Marez Cowl - In Combat - Cast Shadow Bolt'),
(2793,0,0,0,'',0,0,100,0,0,0,3400,4700,0,11,9672,64,0,0,0,0,2,0,0,0,0,0,0,0,0,'Kor''gresh Coldrage - In Combat - Cast Frostbolt'),
(2793,0,1,0,'',0,0,100,0,8000,8000,25000,26000,0,11,4320,0,0,0,0,0,4,0,0,0,0,0,0,0,0,'Kor''gresh Coldrage - In Combat - Cast Trelane''s Freezing Touch'),
(4479,0,0,0,'',0,0,100,0,2000,3200,9000,9100,0,11,3391,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Fardel Dabyrie - In Combat - Cast Thrash'),
(4479,0,1,0,'',0,0,100,0,5000,5000,12000,15000,0,11,3583,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Fardel Dabyrie - In Combat - Cast Deadly Poison'),
(4480,0,0,0,'',0,0,100,0,5000,8000,18000,22000,0,11,8379,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Kenata Dabyrie - In Combat - Cast Disarm'),
(4481,0,0,0,'',4,0,100,0,0,0,0,0,0,11,7164,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Marcel Dabyrie - On Aggro - Cast Defensive Stance'),
(4481,0,1,0,'',13,0,100,0,5000,8000,0,0,0,11,11972,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Marcel Dabyrie - Victim Casting - Cast Shield Bash'),
(15126,0,0,0,'',0,0,100,0,10000,10000,22000,24000,0,11,17207,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Rutherford Twing - In Combat - Cast Whirlwind'),
(15126,0,1,0,'',0,0,100,0,3000,6000,14000,18000,0,11,6253,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Rutherford Twing - In Combat - Cast Backhand');
-- Part 2: the zone's own Legion rows that never fire or fire wrong (exactly these ids are replaced; every other row is kept).
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND ((`entryorguid`=2584 AND `id` IN (0,1)) OR (`entryorguid`=2603 AND `id`=0) OR
  (`entryorguid`=2604 AND `id`=0) OR (`entryorguid`=2605 AND `id` IN (0,1,2,3,4)) OR (`entryorguid`=2608 AND `id`=0) OR
  (`entryorguid`=10696 AND `id` IN (0,1,2)) OR (`entryorguid`=15127 AND `id` IN (1,2,3,4)) OR (`entryorguid`=15128 AND `id` IN (0,1)) OR
  (`entryorguid`=15130 AND `id` IN (0,1)));
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(2584,0,0,0,'',4,0,100,0,0,0,0,0,0,11,7164,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Stromgarde Defender - On Aggro - Cast Defensive Stance'),
(2584,0,1,0,'',13,0,100,0,5000,8000,0,0,0,11,11972,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Stromgarde Defender - Victim Casting - Cast Shield Bash'),
(2603,0,0,0,'',2,0,100,1,0,30,0,0,0,11,8269,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Kovork - Between 0-30% Health - Cast Frenzy (No Repeat)'),
(2604,0,0,0,'',0,0,100,0,5000,6000,14000,16000,0,11,6253,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Molok the Crusher - In Combat - Cast Backhand'),
(2605,0,0,0,'',0,0,100,0,5000,5000,20000,25000,0,11,4974,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Zalas Witherbark - In Combat - Cast Wither Touch'),
(2605,0,1,0,'',0,0,100,0,2000,2000,14000,16000,0,11,512,0,0,0,0,0,4,0,0,0,0,0,0,0,0,'Zalas Witherbark - In Combat - Cast Chains of Ice'),
(2605,0,2,0,'',0,0,100,0,10000,12000,28000,32000,0,11,851,0,0,0,0,0,5,0,0,0,0,0,0,0,0,'Zalas Witherbark - In Combat - Cast Polymorph: Sheep'),
(2605,0,3,0,'',2,0,100,1,0,40,0,0,0,11,8599,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'Zalas Witherbark - Between 0-40% Health - Cast Enrage (No Repeat)'),
(2605,0,4,0,'',0,0,100,0,3000,5000,12000,13000,0,11,9081,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Zalas Witherbark - In Combat - Cast Shadow Bolt Volley'),
(2608,0,0,0,'',0,0,100,0,1000,3000,20000,35000,0,11,9128,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Commander Amaren - In Combat - Cast Battle Shout'),
(10696,0,0,0,'',0,0,100,0,0,0,2300,3900,0,11,6660,64,0,0,0,0,2,0,0,0,0,0,0,0,0,'Refuge Pointe Defender - In Combat - Cast Shoot'),
(10696,0,1,0,'',4,0,100,0,0,0,0,0,0,11,7164,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Refuge Pointe Defender - On Aggro - Cast Defensive Stance'),
(10696,0,2,0,'',13,0,100,0,5000,8000,0,0,0,11,11972,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Refuge Pointe Defender - Victim Casting - Cast Shield Bash'),
(15127,0,1,0,'',0,0,100,0,3000,6000,14000,18000,0,11,6253,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Samuel Hawke - In Combat - Cast Backhand'),
(15127,0,2,0,'',0,0,100,0,5000,7000,7000,9000,0,11,17207,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Samuel Hawke - In Combat - Cast Whirlwind'),
(15127,0,3,0,'',0,0,100,0,5000,8000,12000,15000,0,11,15284,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Samuel Hawke - In Combat - Cast Cleave'),
(15127,0,4,0,'',0,0,100,0,8000,10000,12000,15000,0,11,15708,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Samuel Hawke - In Combat - Cast Mortal Strike'),
(15128,0,0,0,'',0,0,100,0,5000,8000,12000,15000,0,11,15496,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Defiler Elite - In Combat - Cast Cleave'),
(15128,0,1,0,'',0,0,100,0,6000,11000,19000,25000,0,11,11972,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Defiler Elite - In Combat - Cast Shield Bash'),
(15130,0,0,0,'',0,0,100,0,5000,8000,12000,15000,0,11,15496,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'League of Arathor Elite - In Combat - Cast Cleave'),
(15130,0,1,0,'',0,0,100,0,6000,11000,19000,25000,0,11,11972,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'League of Arathor Elite - In Combat - Cast Shield Bash');
-- Stromgarde Soldier 2585: its friendly-health Vengeance row had no repeat timer (re-cast every update); once per fight, as MoP.
UPDATE `smart_scripts` SET `event_flags`=1 WHERE `entryorguid`=2585 AND `source_type`=0 AND `id`=0 AND `event_type`=14 AND `action_param1`=8602;
