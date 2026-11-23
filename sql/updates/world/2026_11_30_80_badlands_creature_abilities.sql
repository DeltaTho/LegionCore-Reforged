-- Badlands: the zone's mobs fight with their abilities instead of melee only, or a spell list fired from the pull at any health:
-- Dustbelcher Maulers mash and Shamans bolt and heal hurt ogres; the Instructors and Trainees bolt, the Instructors bloodlust at
-- 25 %; Butchers cleave and Merchants uppercut; the Shadowforge dwarves of Angor Fortress and the Uldaman approach sunder, bolt,
-- nova, kick, whirlwind, shout, put on Demon Armor, sleep a non-tank and flee at 15 %; Scalding and Raging Whelps bolt, Scorched
-- Guardians breathe flame; coyotes snarl, thrash and spread rabies; buzzards infect; Ridge Stalker Patriarchs enrage at 30 %; the
-- Darkflight Soldiers charge and whirlwind, Flameblades enrage at 30 %, Shadowspeakers curse; New Kargath Grunts sunder and
-- Blood Fury at 40 %; Fuselight Bruisers net; Rock Elementals and Rumbler tremor and trample; Ambassador Infernus and General
-- Jirakka nova close up; Nyxondra (46861) breathes, buffets and roars; Moldarr conflagrates; Moltanus boulders and quakes; the
-- Obsidian Golem reflects spells in combat only.
-- Legion (templates, smart_scripts, creature_template_spell, creature_text read 2026-11-22; AI per CreatureAISelector / SmartAI):
-- - 19 spawned templates have AIName SmartAI and no usable smart_scripts row, so they cast nothing although their 7.x lists hold
--   the spells: 2717, 2718, 2725, 2726, 2728, 2730, 2739, 2740, 2742, 2743, 2745, 2752, 2830, 2831, 4844, 4846, 4851, 4856, and
--   Shadowforge Ruffian 4845, whose only row (Kick) carries Difficulties '1,3' and never loads on a continent (SmartScript.cpp
--   ~4117-4130).
-- - 22 spawned templates run the generic AggressorAI on their list (no AIName): every list spell on a cd..2cd timer from the
--   pull at any health (Enrage, Bloodlust and Blood Fury at full health; nets and novas whatever the range).
-- Sourced: TDB 12.1.0 smart_scripts row by row (timers, chances and targets as they are) for all but Shadowforge Chanter 2742,
--   which neither TDB scripts: MoP's base rows (TDB 4.4.2 / AzerothCore: Sleep 15970, the one spell of its Legion list, on a
--   random non-tank; flee at 15 %). Aggro lines: TDB creature_text, BroadcastTextID 1925-1927 (frFR in hotfixes
--   broadcast_text_locale). Dustbelcher Merchant 46929 keeps Legion's own line (group 1, BroadcastTextID 120850).
-- Legion's better parts kept: the death casts of Legion's 7.x lists (Taste of Blood 213738 on 2740, 4844, 4845; The Maw Must
--   Feed 215377 on 4844) as death casts on the killer. Shadowforge Digger 4846's list has Taste of Blood with Difficulties '1,3'
--   (Uldaman only), so the Digger gets none in the open world (port-traps 5, Arathi; as BS, SG and EPL did).
-- Ours: Elder Crag Coyote 2729's second Snarl row (a TDB duplicate of row 0 on another timer) is left out. The Dustbelcher
--   Shaman's heal is TDB's FRIENDLY_HEALTH_PCT row (0-50 %, 40 yd, every 18-24 s), which Legion runs since 8e7d3493: MoP's
--   event-14 stand-in for a LoA fault is not ported.
-- Enums by name, same numbers in Legion (enum_map.py: 0 to translate): events UPDATE_IC 0, UPDATE_OOC 1, HEALTH_PCT 2, AGGRO 4,
--   DEATH 6, RANGE 9, VICTIM_CASTING 13, RESET 25, LINK 61, FRIENDLY_HEALTH_PCT 74; actions TALK 1, SOUND 4, PLAY_EMOTE 5, CAST 11,
--   FLEE_FOR_ASSIST 25; targets SELF 1, VICTIM 2, HOSTILE_LAST_AGGRO 4, HOSTILE_RANDOM 5, HOSTILE_RANDOM_NOT_TOP 6,
--   ACTION_INVOKER 7; cast flags TRIGGERED 0x02, AURA_NOT_PRESENT 0x20, COMBAT_MOVE 0x40; event flag NOT_REPEATABLE 0x01.
-- Spells: spell_diff.py --area 3, 49 spells, all in 7.3.5, none area-restricted, none hotfixed; 20 with 7.x base points only
--   (Enrage 18501 is a 30 % damage-done aura in 7.3.5: still an enrage).
-- Obsidian Golem 4872: its template aura Obsidian Reflection 9941 goes (both TDBs: no aura; the row casts it after 6-8 s).
-- Legion rows overwritten or removed: creature_template.AIName '' -> 'SmartAI' for the 22 generic-AI templates (no ScriptName;
--   their creature_template_spell lists stay and are no longer read: every list spell is cast by a row, except the second ids of
--   the same abilities, Whirlwind 15576 / 15578, Fireball 87527, Thrash 3391); smart_scripts 4845 id 0 (the Difficulties '1,3'
--   Kick that never loaded; TDB's Kick replaces it); creature_template_addon 4872 auras '9941' -> NULL. No other smart_scripts row
--   of these entries exists in Legion. creature_text: 2717, 2718, 4851, 46693, 46695 and 46928 have no row
--   (4851's linked Say Line 0 gets TDB's '%s goes into a frenzy!', BroadcastTextID 38630).
-- Ownership (Badlands port ruling R4): this file owns the source-0 rows id 0-49 of these 41 entries; other sections add ids >= 50
--   and never delete entry-wide, so the DELETE here stops at id 49 and a replay cannot remove their rows.
-- Not here: Ridge Stalker 2731 (Legion's template stealth aura 22766, no TDB rows), the templates with no TDB rows that Legion's
--   generic AI already serves (Ridge Huntress 2732, Dustbelcher Initiate 46694), Kalaran 46859 (scope E), the unspawned rares.
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (92,2717,2718,2725,2726,2728,2729,2730,2734,2739,2740,2742,2743,2745,2752,2829,2830,2831,4844,4845,4846,4851,4856,4872,46693,46695,46772,46773,46860,46861,46914,46915,46916,46917,46918,46928,46929,46938,47073,48075,52021) AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid` IN (92,2717,2718,2725,2726,2728,2729,2730,2734,2739,2740,2742,2743,2745,2752,2829,2830,2831,4844,4845,4846,4851,4856,4872,46693,46695,46772,46773,46860,46861,46914,46915,46916,46917,46918,46928,46929,46938,47073,48075,52021) AND `id`<50;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(92,0,0,0,'',0,0,100,0,8000,8000,22000,27000,0,11,6524,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Rock Elemental - Cast Ground Tremor'),
(92,0,1,0,'',9,0,100,0,0,8,15000,25000,0,11,5568,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Rock Elemental - Cast Trample on Close'),
(2717,0,0,0,'',4,0,15,0,0,0,0,0,0,1,0,0,1,0,0,0,7,0,0,0,0,0,0,0,0,'Dustbelcher Mauler - Say Text on Aggro'),
(2717,0,1,0,'',9,0,100,0,0,5,17000,27000,0,11,90208,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Dustbelcher Mauler - Cast Mauler Mash on Close'),
(2718,0,0,0,'',4,0,20,0,0,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Dustbelcher Shaman - Say Text on Aggro'),
(2718,0,1,0,'',0,0,100,0,0,0,3400,4700,0,11,9532,64,0,0,0,0,2,0,0,0,0,0,0,0,0,'Dustbelcher Shaman - Cast Lightning Bolt'),
(2718,0,2,0,'',74,0,100,0,0,50,18000,24000,40,11,11986,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Dustbelcher Shaman - On Friendly Between 0-50% Health - Cast ''Healing Wave'''),
(2725,0,0,0,'',0,0,100,0,0,0,3400,4700,0,11,34083,64,0,0,0,0,2,0,0,0,0,0,0,0,0,'Scalding Whelp - Cast Fireball'),
(2726,0,0,0,'',0,0,100,0,5000,8000,17000,20000,0,11,8873,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Scorched Guardian - Cast Flame Breath'),
(2728,0,0,1,'',1,0,100,0,30000,600000,120000,600000,0,4,1018,0,1,0,0,0,1,0,0,0,0,0,0,0,0,'Feral Crag Coyote - Out of Combat - Play Sound 1018'),
(2728,0,1,0,'',61,0,100,0,0,0,0,0,0,5,393,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Feral Crag Coyote - Out of Combat - Play Emote 393'),
(2728,0,2,0,'',25,0,100,0,0,0,0,0,0,11,8876,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Feral Crag Coyote - On Reset - Cast Thrash'),
(2729,0,0,0,'',0,0,100,0,5000,8000,12000,15000,0,11,32919,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Elder Crag Coyote - Cast Snarl'),
(2730,0,0,1,'',1,0,100,0,30000,600000,120000,600000,0,4,1018,0,1,0,0,0,1,0,0,0,0,0,0,0,0,'Rabid Crag Coyote - Out of Combat - Play Sound 1018'),
(2730,0,1,0,'',61,0,100,0,0,0,0,0,0,5,393,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Rabid Crag Coyote - Out of Combat - Play Emote 393'),
(2730,0,2,0,'',0,0,100,0,4000,12000,16000,19000,0,11,3427,32,0,0,0,0,2,0,0,0,0,0,0,0,0,'Rabid Crag Coyote - In Combat - Cast Infected Wound'),
(2730,0,3,0,'',0,0,100,0,4000,12000,10000,18000,0,11,3150,32,0,0,0,0,5,0,0,0,0,0,0,0,0,'Rabid Crag Coyote - In Combat - Cast Rabies'),
(2734,0,0,0,'',2,0,100,1,0,30,0,0,0,11,18501,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Ridge Stalker Patriarch - Cast Enrage at 30% HP'),
(2734,0,1,0,'',0,0,100,0,4000,7000,12000,13000,0,11,36590,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Ridge Stalker Patriarch - Cast Rip'),
(2739,0,0,0,'',0,0,100,0,5000,5000,12000,13000,0,11,76622,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Shadowforge Tunneler - Cast Sunder Armor'),
(2740,0,0,0,'',0,0,100,0,0,0,3400,4700,0,11,9613,64,0,0,0,0,2,0,0,0,0,0,0,0,0,'Shadowforge Darkweaver - Cast Shadow Bolt'),
(2740,0,1,0,'',2,0,100,1,0,15,0,0,0,25,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,'Shadowforge Darkweaver - Flee at 15% HP'),
(2740,0,2,0,'',1,0,100,0,500,1000,600000,600000,0,11,79934,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Shadowforge Darkweaver - Cast Demon Armor on Spawn'),
(2742,0,2,0,'',0,0,100,1,8000,10000,18000,24000,0,11,15970,1,0,0,0,0,6,0,0,0,0,0,0,0,0,'Shadowforge Chanter - In Combat - Cast ''Sleep'''),
(2742,0,3,0,'',2,0,100,1,0,15,0,0,0,25,1,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Shadowforge Chanter - Between 0-15% Health - Flee For Assist'),
(2743,0,0,0,'',4,0,100,0,0,0,0,0,0,11,32064,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Shadowforge Warrior - Cast Battle Shout on Aggro'),
(2743,0,1,0,'',0,0,100,0,7000,10000,12000,15000,0,11,17207,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Shadowforge Warrior - In Combat - Cast Whirlwind'),
(2745,0,0,0,'',9,0,100,0,0,8,15000,25000,0,11,11970,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Ambassador Infernus - Cast Fire Nova on Close'),
(2752,0,0,0,'',0,0,100,0,5000,9000,11000,16000,0,11,6524,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Rumbler - In Combat - Cast Ground Tremor'),
(2752,0,1,0,'',0,0,100,0,7000,11000,14000,19000,0,11,5568,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Rumbler - In Combat - Cast Trample'),
(2829,0,0,0,'',0,0,100,0,5000,9000,16000,24000,0,11,3427,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Starving Buzzard - In Combat - Cast Infected Wound'),
(2830,0,0,0,'',0,0,100,0,5000,9000,16000,24000,0,11,3427,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Parched Buzzard - In Combat - Cast Infected Wound'),
(2831,0,0,0,'',0,0,100,0,5000,9000,16000,24000,0,11,3427,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Giant Buzzard - In Combat - Cast Infected Wound'),
(4844,0,0,0,'',0,0,100,0,0,0,3400,4700,0,11,9053,64,0,0,0,0,2,0,0,0,0,0,0,0,0,'Shadowforge Surveyor - Cast Fireball'),
(4844,0,1,0,'',2,0,100,1,0,15,0,0,0,25,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,'Shadowforge Surveyor - Flee at 15% HP'),
(4844,0,2,0,'',9,0,100,0,0,8,18000,22000,0,11,11831,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Shadowforge Surveyor - Within 0-8 Range - Cast Frost Nova'),
(4845,0,0,0,'',13,0,100,0,5000,8000,0,0,0,11,11978,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Shadowforge Ruffian - Cast Kick on Player Spell Cast'),
(4846,0,0,0,'',0,0,100,0,5000,5000,12000,13000,0,11,11971,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Shadowforge Digger - Cast Sunder Armor'),
(4851,0,0,1,'',2,0,100,0,0,50,120000,120000,0,11,8599,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Stonevault Rockchewer - Between 0-50% Health - Cast ''Enrage'' (Normal Dungeon)'),
(4851,0,1,0,'',61,0,100,0,0,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Stonevault Rockchewer - Between 0-50% Health - Say Line 0 (Normal Dungeon)'),
(4856,0,0,0,'',9,0,100,0,0,20,15000,25000,0,11,6533,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Stonevault Cave Hunter - Cast Net on Close'),
(4872,0,0,0,'',0,0,100,0,6000,8000,14000,18000,0,11,9941,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Obsidian Golem - Cast Obsidian Reflection'),
(46693,0,0,0,'',4,0,20,0,0,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Dustbelcher Instructor - Say Text on Aggro'),
(46693,0,1,0,'',0,0,100,0,0,0,3400,4700,0,11,20822,64,0,0,0,0,2,0,0,0,0,0,0,0,0,'Dustbelcher Instructor - Cast Frostbolt'),
(46693,0,2,0,'',2,0,100,1,0,25,0,0,0,11,6742,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Dustbelcher Instructor - Cast Bloodlust at 25% HP'),
(46695,0,0,0,'',4,0,20,0,0,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Dustbelcher Trainee - Say Text on Aggro'),
(46695,0,1,0,'',0,0,100,0,0,0,3400,4700,0,11,9053,64,0,0,0,0,2,0,0,0,0,0,0,0,0,'Dustbelcher Trainee - Cast Fireball'),
(46772,0,0,0,'',0,0,100,0,0,0,3500,4100,0,11,7978,64,0,0,0,0,2,0,0,0,0,0,0,0,0,'Reliquary Excavator - Cast Throw Dynamite'),
(46773,0,0,0,'',0,0,100,0,0,0,3500,4100,0,11,7978,64,0,0,0,0,2,0,0,0,0,0,0,0,0,'Explorers'' League Excavator - Cast Throw Dynamite'),
(46773,0,1,0,'',2,0,100,1,0,15,0,0,0,25,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,'Explorers'' League Excavator - Flee at 15% HP'),
(46860,0,0,0,'',9,0,100,0,0,8,15000,25000,0,11,90255,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'General Jirakka - Cast Fire Nova on Close'),
(46860,0,1,0,'',0,0,100,0,5000,8000,12000,14000,0,11,10452,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'General Jirakka - Cast Flame Buffet'),
(46861,0,0,0,'',0,0,100,0,8000,8000,17000,18000,0,11,51219,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Nyxondra - Cast Flame Breath'),
(46861,0,1,0,'',0,0,100,0,5000,8000,12000,14000,0,11,10452,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Nyxondra - Cast Flame Buffet'),
(46861,0,2,0,'',0,0,100,0,12000,12000,27000,33000,0,11,36922,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Nyxondra - Cast Bellowing Roar'),
(46914,0,0,0,'',0,0,100,0,0,0,3400,4700,0,11,11985,64,0,0,0,0,2,0,0,0,0,0,0,0,0,'Raging Whelp - Cast Fireball'),
(46915,0,0,0,'',4,0,100,0,0,0,0,0,0,11,22120,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Darkflight Soldier - Cast Charge on Aggro'),
(46915,0,1,0,'',0,0,100,0,8500,10000,22000,24000,0,11,49807,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Darkflight Soldier - Cast Whirlwind'),
(46916,0,0,0,'',0,0,100,0,0,0,3400,4700,0,11,11985,64,0,0,0,0,2,0,0,0,0,0,0,0,0,'Nyxondra''s Broodling - Cast Fireball'),
(46917,0,0,0,'',2,0,100,1,0,30,0,0,0,11,8599,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Darkflight Flameblade - Cast Enrage at 30% HP'),
(46917,0,1,0,'',0,0,100,0,4000,5000,18000,24000,0,11,38793,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Darkflight Flameblade - Cast Flameblade'),
(46918,0,0,0,'',0,0,100,0,0,0,3400,4700,0,11,9613,64,0,0,0,0,2,0,0,0,0,0,0,0,0,'Darkflight Shadowspeaker - Cast Shadow Bolt'),
(46918,0,1,0,'',0,0,100,0,8000,8000,17000,20000,0,11,18266,0,0,0,0,0,4,0,0,0,0,0,0,0,0,'Darkflight Shadowspeaker - Cast Curse of Agony'),
(46928,0,0,0,'',4,0,20,0,0,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Dustbelcher Butcher - Say Text on Aggro'),
(46928,0,1,0,'',9,0,100,0,0,5,12000,13000,0,11,15496,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Dustbelcher Butcher - Cast Cleave on Close'),
(46929,0,0,0,'',4,0,20,0,0,0,0,0,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Dustbelcher Merchant - Say Text on Aggro'),
(46929,0,1,0,'',9,0,100,0,0,5,14500,19500,0,11,80182,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Dustbelcher Merchant - Cast Uppercut on Close'),
(46938,0,0,0,'',0,0,100,0,7000,9000,17000,22000,0,11,90257,0,0,0,0,0,4,0,0,0,0,0,0,0,0,'Moldarr - Cast Conflagration'),
(47073,0,0,0,'',0,0,100,0,5000,8000,12000,15000,0,11,11971,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'New Kargath Grunt - Cast Sunder Armor'),
(47073,0,1,0,'',2,0,100,1,0,40,0,0,0,11,82836,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'New Kargath Grunt - Cast Blood Fury at 40% HP'),
(48075,0,0,0,'',9,0,100,0,0,20,15000,25000,0,11,12024,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Fuselight Bruiser - Cast Net on Close'),
(52021,0,0,0,'',0,0,100,0,5000,8000,12000,15000,0,11,81147,0,0,0,0,0,4,0,0,0,0,0,0,0,0,'Moltanus - Cast Boulder'),
(52021,0,1,0,'',0,0,100,0,8000,12000,18500,24000,0,11,85855,0,0,0,0,0,4,0,0,0,0,0,0,0,0,'Moltanus - Cast Quake'),
(2740,0,3,0,'',6,0,100,0,0,0,0,0,0,11,213738,34,0,0,0,0,7,0,0,0,0,0,0,0,0,'Shadowforge Darkweaver - On Death - Killer Gets ''Taste of Blood'' (Legion''s spell list: a death cast on the killer)'),
(4844,0,3,0,'',6,0,100,0,0,0,0,0,0,11,213738,34,0,0,0,0,7,0,0,0,0,0,0,0,0,'Shadowforge Surveyor - On Death - Killer Gets ''Taste of Blood'' (Legion''s spell list: a death cast on the killer)'),
(4844,0,4,0,'',6,0,100,0,0,0,0,0,0,11,215377,34,0,0,0,0,7,0,0,0,0,0,0,0,0,'Shadowforge Surveyor - On Death - Killer Gets ''The Maw Must Feed'' (Legion''s spell list: a death cast on the killer)'),
(4845,0,1,0,'',6,0,100,0,0,0,0,0,0,11,213738,34,0,0,0,0,7,0,0,0,0,0,0,0,0,'Shadowforge Ruffian - On Death - Killer Gets ''Taste of Blood'' (Legion''s spell list: a death cast on the killer)');
DELETE FROM `creature_text` WHERE `CreatureID` IN (2717,2718,4851,46693,46695,46928) AND `GroupID`=0;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
(2717,0,0,'I''ll crush you!',12,0,100,0,0,0,1925,0,0,0,'Dustbelcher Mauler - aggro'),
(2717,0,1,'Me smash! You die!',12,0,100,0,0,0,1926,0,0,0,'Dustbelcher Mauler - aggro'),
(2717,0,2,'Raaar!!! Me smash $r!',12,0,100,0,0,0,1927,0,0,0,'Dustbelcher Mauler - aggro'),
(2718,0,0,'I''ll crush you!',12,0,100,0,0,0,1925,0,0,0,'Dustbelcher Shaman - aggro'),
(2718,0,1,'Me smash! You die!',12,0,100,0,0,0,1926,0,0,0,'Dustbelcher Shaman - aggro'),
(2718,0,2,'Raaar!!! Me smash $r!',12,0,100,0,0,0,1927,0,0,0,'Dustbelcher Shaman - aggro'),
(4851,0,0,'%s goes into a frenzy!',16,0,100,0,0,0,38630,0,0,0,'Stonevault Rockchewer - enrage'),
(46693,0,0,'I''ll crush you!',12,0,100,0,0,0,1925,0,0,0,'Dustbelcher Instructor - aggro'),
(46693,0,1,'Me smash! You die!',12,0,100,0,0,0,1926,0,0,0,'Dustbelcher Instructor - aggro'),
(46693,0,2,'Raaar!!! Me smash $r!',12,0,100,0,0,0,1927,0,0,0,'Dustbelcher Instructor - aggro'),
(46695,0,0,'I''ll crush you!',12,0,100,0,0,0,1925,0,0,0,'Dustbelcher Trainee - aggro'),
(46695,0,1,'Me smash! You die!',12,0,100,0,0,0,1926,0,0,0,'Dustbelcher Trainee - aggro'),
(46695,0,2,'Raaar!!! Me smash $r!',12,0,100,0,0,0,1927,0,0,0,'Dustbelcher Trainee - aggro'),
(46928,0,0,'I''ll crush you!',12,0,100,0,0,0,1925,0,0,0,'Dustbelcher Butcher - aggro'),
(46928,0,1,'Me smash! You die!',12,0,100,0,0,0,1926,0,0,0,'Dustbelcher Butcher - aggro'),
(46928,0,2,'Raaar!!! Me smash $r!',12,0,100,0,0,0,1927,0,0,0,'Dustbelcher Butcher - aggro');
UPDATE `creature_template_addon` SET `auras`=NULL WHERE `entry`=4872 AND `auras`='9941';
