-- Eastern Plaguelands, Tyr's Hand: the Scarlet garrison fights with its abilities again, and its healers heal their friends.
-- Before (Legion): the six Scarlet entries 9447-9452 (121 spawns, the whole town) have AIName SmartAI and not one
-- smart_scripts row. A SmartAI creature without rows casts nothing (port-traps 5, Hillsbrad/Hinterlands): Warders,
-- Praetorians, Clerics, Curates, Archmages and Enchanters only swing. (MoP had rows for all six; its fix feffebb3 rebuilt
-- the three healers' friendly heals on event 14 because LoA's event 74 refused the TDB form.)
-- Sourced: both TDBs' rows (4.4.2 and 12.1 identical) for every entry, including the friendly heals in the TDB form: event
-- FRIENDLY_HEALTH_PCT (74) with target ACTION_INVOKER, which Legion runs since 8e7d3493 (2026-11-18, Hinterlands: validator
-- accepts target 7 with a radius, the event selects the most wounded friend in combat within the radius and makes it the
-- invoker); Wowhead comments (9447 "heal themselves and comrades", 9449 "Clerics heal ... Mind Blast", 9451 "Frost Armor,
-- Fireball, Counterspell", 9452 "Sleep"). MoP's extra rows are kept where Legion's own spell lists of the entry carry the
-- spell: Archmage Cone of Cold 15244 and Counterspell 15122, Enchanter Sleep 20989 (Legion's creature_template spell2 and
-- Wowhead's ability; MoP cast 15970). The Archmage's Frost Armor 18100 is already on Legion's template addon (aura), so MoP's
-- out-of-combat cast is not needed. The Curate's Dispel Magic 17201 is kept by the same rule (Legion's creature_template_spell
-- list of 9450; 23859 in its spell3), in Legion's FRIENDLY_IS_CC form (event 15: radius, repeat) instead of MoP's radius-0 row.
-- Not taken from MoP: the flee-for-assist rows, the event-14 rebuild (the TDB form works in Legion now).
-- Ours: the Cone of Cold, Counterspell and Sleep timers (MoP's); the Dispel Magic radius 30 and 15-20 s repeat.
-- Legion rows changed: none removed or overwritten (no smart_scripts row existed for 9447-9452; AIName stays SmartAI).
-- Ported-From: MoP 5.4.8 feffebb3 "DB/Creature: Scarlet healers of Tyr's Hand heal their friends"
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (9447, 9448, 9449, 9450, 9451, 9452) AND `source_type` = 0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(9447,0,0,0,'',9,0,100,0,0,5,14000,16000,0,11,14518,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Scarlet Warder - Within 0-5 Range - Cast Crusader Strike'),
(9447,0,1,0,'',2,0,100,1,0,40,0,0,0,11,15493,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'Scarlet Warder - Between 0-40% Health - Cast Holy Light (No Repeat)'),
(9447,0,2,0,'',74,0,100,0,0,40,15000,18000,40,11,15493,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Scarlet Warder - On Friendly Between 0-40% Health - Cast Holy Light'),
(9448,0,0,0,'',9,0,100,0,0,5,14000,17000,0,11,17143,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Scarlet Praetorian - Within 0-5 Range - Cast Holy Strike'),
(9448,0,1,0,'',0,0,100,0,5000,7000,12000,19000,0,11,79964,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Scarlet Praetorian - In Combat - Cast Exorcism'),
(9449,0,0,0,'',0,0,100,0,0,0,3400,4700,0,11,15587,64,0,0,0,0,2,0,0,0,0,0,0,0,0,'Scarlet Cleric - In Combat - Cast Mind Blast'),
(9449,0,1,0,'',74,0,100,0,0,50,15000,18000,40,11,15586,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Scarlet Cleric - On Friendly Between 0-50% Health - Cast Heal'),
(9449,0,2,0,'',2,0,100,0,0,40,22000,25000,0,11,15586,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'Scarlet Cleric - Between 0-40% Health - Cast Heal'),
(9450,0,0,0,'',0,0,100,0,0,0,3400,4700,0,11,25054,64,0,0,0,0,2,0,0,0,0,0,0,0,0,'Scarlet Curate - In Combat - Cast Holy Smite'),
(9450,0,1,0,'',74,0,100,0,0,40,15000,18000,40,11,25058,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Scarlet Curate - On Friendly Between 0-40% Health - Cast Renew'),
(9450,0,2,0,'',2,0,100,0,0,40,22000,25000,0,11,25058,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'Scarlet Curate - Between 0-40% Health - Cast Renew'),
(9450,0,3,0,'',15,0,100,0,30,15000,20000,0,0,11,17201,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Scarlet Curate - Friendly Crowd Controlled within 30 yd - Cast Dispel Magic'),
(9451,0,0,0,'',0,0,100,0,0,0,3400,4700,0,11,15242,64,0,0,0,0,2,0,0,0,0,0,0,0,0,'Scarlet Archmage - In Combat - Cast Fireball'),
(9451,0,1,0,'',0,0,100,0,8000,11000,16000,21000,0,11,15244,1,0,0,0,0,1,0,0,0,0,0,0,0,0,'Scarlet Archmage - In Combat - Cast Cone of Cold'),
(9451,0,2,0,'',13,0,100,1,0,0,0,0,0,11,15122,1,0,0,0,0,7,0,0,0,0,0,0,0,0,'Scarlet Archmage - Victim Casting - Cast Counterspell (No Repeat)'),
(9452,0,0,0,'',0,0,100,0,0,0,3400,4700,0,11,25055,64,0,0,0,0,2,0,0,0,0,0,0,0,0,'Scarlet Enchanter - In Combat - Cast Arcane Bolt'),
(9452,0,1,0,'',9,0,100,0,0,8,15000,25000,0,11,11975,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Scarlet Enchanter - Within 0-8 Range - Cast Arcane Explosion'),
(9452,0,2,0,'',0,0,100,0,7000,10000,18000,22000,0,11,20989,1,0,0,0,0,6,0,0,0,0,0,0,0,0,'Scarlet Enchanter - In Combat - Cast Sleep');
