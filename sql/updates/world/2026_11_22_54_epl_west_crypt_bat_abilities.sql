-- Eastern Plaguelands: the Lake Mereldar elementals, Corin's Crossing's Vile Tutors and Dark Summoners, Zaeldarr the Outcast,
-- the crypt fiends of Thondroril / Terrorweb, the plaguebats and the Infected Mossflayers risen from the Shallow Graves fight
-- with their abilities.
-- Legion: all have AIName SmartAI and no smart_scripts row of their own (scope B's 2026_11_21_30 adds only ids 10-12 on
-- 8519-8522: sample spell-hit, Shrink, Flow of Gratitude on death), so they melee only; SmartAI ignores creature_template_spell.
-- Sourced: TDB 12.1.0 = 4.4.2 smart_scripts for every entry, ids kept (8551 has no id 2 in the TDB). Left out of the TDB rows:
-- 8519-8522 id 2 "Flow of Gratitude on Aggro" (B casts 85873 on death instead, its quest design). MoP (mop_world) has rows for
-- 8548 (the same four), 8551 (other timers: Summon Zombie in combat, flee) and 12250 (Cleave / Knockdown on other timers): the
-- TDB's are taken. Infected Mossflayer 12261: the TDB's Infected Wound plus MoP's Wither Touch 4974 and Knockdown 11428 (the
-- MoP research's sources name all three; Legion's list has only 3427). Plaguebat 8601: no row in either TDB or MoP (its list's
-- Slowing Poison 7992 has no sourced timer): left to melee.
-- Every spell exists in 7.3.5 (spell_diff); self-targeted ones are auras on self, area spells around the caster (6605, 64140) or
-- summons (16590, 17169). FRIENDLY_MISSING_BUFF passes the friend as the invoker (target 7).
-- Legion rows: none removed or overwritten (no rows with these keys; AIName already SmartAI on all).
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND ((`entryorguid`=8519 AND `id` IN (0,1)) OR (`entryorguid`=8520 AND `id` IN (0,1)) OR (`entryorguid`=8521 AND `id` IN (0,1)) OR (`entryorguid`=8522 AND `id` IN (0,1)) OR (`entryorguid`=8548 AND `id` IN (0,1,2,3)) OR (`entryorguid`=8551 AND `id` IN (0,1,3,4)) OR (`entryorguid`=8555 AND `id` IN (0)) OR (`entryorguid`=8556 AND `id` IN (0,1)) OR (`entryorguid`=8557 AND `id` IN (0)) OR (`entryorguid`=8558 AND `id` IN (0)) OR (`entryorguid`=8600 AND `id` IN (0)) OR (`entryorguid`=8602 AND `id` IN (0)) OR (`entryorguid`=12250 AND `id` IN (0,1)) OR (`entryorguid`=12261 AND `id` IN (0,1,2)));
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(8519,0,0,0,'',0,0,100,0,5000,8000,24000,25000,0,11,16555,0,0,0,0,0,5,0,0,0,0,0,0,0,0,'Blighted Surge - In Combat - Cast ''Drowning Death'''),
(8519,0,1,0,'',0,0,100,0,0,0,3400,4700,0,11,16554,64,0,0,0,0,2,0,0,0,0,0,0,0,0,'Blighted Surge - In Combat - Cast ''Toxic Bolt'''),
(8520,0,0,0,'',0,0,100,0,5000,8000,24000,25000,0,11,16555,0,0,0,0,0,5,0,0,0,0,0,0,0,0,'Plague Ravager - In Combat - Cast ''Drowning Death'''),
(8520,0,1,0,'',0,0,100,0,5000,8000,12000,15000,0,11,14099,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Plague Ravager - In Combat - Cast ''Mighty Blow'''),
(8521,0,0,0,'',0,0,100,0,5000,8000,24000,25000,0,11,16555,0,0,0,0,0,5,0,0,0,0,0,0,0,0,'Blighted Horror - In Combat - Cast ''Drowning Death'''),
(8521,0,1,0,'',0,0,100,0,12000,14000,30000,35000,0,11,12542,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Blighted Horror - In Combat - Cast ''Fear'''),
(8522,0,0,0,'',0,0,100,0,5000,8000,24000,25000,0,11,16555,0,0,0,0,0,5,0,0,0,0,0,0,0,0,'Plague Monstrosity - In Combat - Cast ''Drowning Death'''),
(8522,0,1,0,'',0,0,100,0,5000,8000,12000,15000,0,11,14099,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Plague Monstrosity - In Combat - Cast ''Mighty Blow'''),
(8548,0,0,0,'',0,0,100,0,5000,8000,30000,35000,0,11,12040,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Vile Tutor - In Combat - Cast ''Shadow Shield'''),
(8548,0,1,0,'',4,0,100,0,0,0,0,0,0,11,16587,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Vile Tutor - On Aggro - Cast ''Dark Whispers'''),
(8548,0,2,0,'',16,0,100,0,16587,40,22000,25000,0,11,16587,2,0,0,0,0,7,0,0,0,0,0,0,0,0,'Vile Tutor - On Friendly Missing Buff - Cast ''Dark Whispers'''),
(8548,0,3,0,'',2,0,100,1,0,15,0,0,0,25,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,'Vile Tutor - Between 0-15% Health - Flee For Assist (No Repeat)'),
(8551,0,0,0,'',0,0,100,0,0,0,3400,4700,0,11,20829,64,0,0,0,0,2,0,0,0,0,0,0,0,0,'Dark Summoner - In Combat - Cast ''Arcane Bolt'''),
(8551,0,1,0,'',4,0,100,0,0,0,0,0,0,11,16590,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'Dark Summoner - On Aggro - Cast ''Summon Zombie'''),
(8551,0,3,0,'',1,0,100,1,1000,1000,1000,1000,0,11,51733,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'Dark Summoner - Out of Combat - Cast ''Shadow Channelling'' (No Repeat)'),
(8551,0,4,0,'',7,0,100,0,0,0,0,0,0,11,51733,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'Dark Summoner - On Evade - Cast ''Shadow Channelling'''),
(8555,0,0,0,'',0,0,100,0,8000,8000,25000,28000,0,11,31600,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Crypt Stalker - In Combat - Cast ''Crypt Scarabs'''),
(8556,0,0,0,'',0,0,100,0,5000,5000,18000,19000,0,11,744,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Crypt Walker - In Combat - Cast ''Poison'''),
(8556,0,1,0,'',9,0,100,0,0,30,15000,25000,0,11,745,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Crypt Walker - Within 0-30 Range - Cast ''Web'''),
(8557,0,0,0,'',2,0,100,0,0,55,22000,25000,0,11,17169,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'Crypt Horror - Between 0-55% Health - Cast ''Summon Carrion Scarab'''),
(8558,0,0,0,'',2,0,100,1,0,15,0,0,0,11,17170,2,0,0,0,0,2,0,0,0,0,0,0,0,0,'Crypt Slayer - Between 0-15% Health - Cast ''Fatal Sting'' (No Repeat)'),
(8600,0,0,0,'',9,0,100,0,0,5,25000,25000,0,11,6605,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Plaguebat - Within 0-5 Range - Cast ''Terrifying Screech'''),
(8602,0,0,0,'',0,0,100,0,8000,8000,17000,19000,0,11,64140,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Monstrous Plaguebat - In Combat - Cast ''Sonic Burst'''),
(12250,0,0,0,'',0,0,100,0,5000,8000,12000,15000,0,11,40504,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Zaeldarr the Outcast - In Combat - Cast ''Cleave'''),
(12250,0,1,0,'',9,0,100,0,0,5,18000,25000,0,11,19128,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Zaeldarr the Outcast - Within 0-5 Range - Cast ''Knockdown'''),
(12261,0,0,0,'',0,0,100,0,5000,8000,22000,25000,0,11,3427,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Infected Mossflayer - In Combat - Cast ''Infected Wound'''),
(12261,0,1,0,'',0,0,100,0,4000,6000,9000,12000,0,11,4974,32,0,0,0,0,2,0,0,0,0,0,0,0,0,'Infected Mossflayer - In Combat - Cast ''Wither Touch'' (MoP)'),
(12261,0,2,0,'',9,0,100,0,0,5,6000,9000,0,11,11428,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Infected Mossflayer - Within 0-5 Range - Cast ''Knockdown'' (MoP)');
