-- Kezan: Do it Yourself (14070) - the four deadbeats give up at 20 % instead of dying, credit everyone who fought them,
-- say their aggro and surrender lines, and use their abilities (KA1 row 59; MoP on top of MoP's older surrender set).
--
-- Legion: 34835 has only On Aggro say 0 and On Death say 1; 34876/34877/34878 only On Death say 0 (their surrender line
-- stored as group 0). They fight to the death, cast nothing (AIName SmartAI, so creature_template_spell is not used) and the
-- quest is credited by the normal kill. Objective text: "<name> beaten down".
-- Sourced: TDB 4.4.2 / 12.1.0 SmartAI of all four (On Aggro say 0; 0-20 % health: quest credit to the threat list, faction 35,
-- say 1, stop attacking; OOC 5 s: faction 7; On Reset: start attacking; Frankie Throw Gears 75775, Jack Knockback 75986,
-- Sudsy Frostbolt 9672 + Bubble Blast 75761); wiki Do it Yourself ("beat down", the four lines); Wowhead 2010-12-10 [+6].
-- Legion runtime: CALL_KILLEDMONSTER (SmartScript.cpp ~1157) credits the loot recipient's group when the deadbeat is tapped
-- (it always is here), so the threat-list target is only the fallback. SmartAI resets NOT_REPEATABLE rows after an evade
-- (e547df76), so the surrender and the faction restore work on every fight. Enum numbers checked by name in
-- SmartScriptMgr.h (events 0/1/2/4/25/61, actions 1/2/11/20/33, targets 1/2/24 are the same in Legion).
-- Damage casts (U-1, user ruling 2026-12-03: keep the casts, damage in line with level 1-5 creatures). In 7.3.5 Frostbolt 9672
-- (272-322), Throw Gears 75775 (133-162) and Bubble Blast 75761 (183-212) are flat (SpellEffect Coefficient 0, no
-- SpellScaling) and Legion applies no level scale (Creature::GetSpellDamageScale is 1 unless m_spellBaseLevel is set). A
-- level-3 goblin has 12 sta x HpPerSta 15 = 180 health. So the three are cast with SMART_ACTION_CAST_CUSTOM (210: spell,
-- flags, damageMin, damageMax, bp1, bp2; SmartScript.cpp ~725): per-row base points, nothing changes for other casters
-- (9672 is cast by ~40 other entries, 75775 also by 6606; 75761 only here). Custom base points are locked
-- (Unit::CastCustomSpell -> SetSpellValue(mod, v, lock = v != 0); CalcValue returns them as is) and pass CalcBaseValue
-- (v - 1 when the effect has DieSides), so the hit is the given value minus 1:
--   Throw Gears: damage is effect 1 -> bp1 = 16 -> 15 per hit.  Bubble Blast: effect 1 -> bp1 = 21 -> 20 per hit.
--   Frostbolt: damage is effect 0 -> damageMin/Max 10-13 -> 9-12 per hit (effect 1, the -50 % slow, keeps its own value).
-- Benchmark (world_legion SmartAI casts of level 1-6 creatures, 7.3.5 DB2): Weak Frostbolt 6949 11 (Frostmane Novice L4),
-- Throw Priceless Artifact 69897 10-14 (Rockjaw Scavenger L2), Poison Spitter 68208 13-17, Freezya 68209 22-28 (L5),
-- Envenom 73672 22-28 (Clattering Scorpid L5), Kezan's own Fizz/Evol sparring 69608 14-22 / 69607 12-16. A level-3 goblin
-- takes 12 Throw Gears, 9 Bubble Blasts or 15-20 Frostbolts; with 3-4 melee per 2 s a 30 s fight costs ~110-130 of 180.
-- Timers are TDB 4.4.2 / 12.1. Frostbolt's TDB flag 64 (COMBAT_MOVE) is not read by CAST_CUSTOM: Sudsy closes to melee
-- and casts there. Jack's Knockback 75986 (knock back, no damage) uses the plain cast.
-- Also from TDB 4.4.2 / 12.1.0 (not in MoP's set): Frankie's and Jack's gossip-hello emotes (id 7) and Jack's Acidic Sweat
-- 76136 out of combat (id 9; a proc aura whose 76137 tick is 2 in 7.3.5, 5 in 5.4.8: spell_diff.py).
-- Texts: group 0 = aggro (BT 48863 / 48866 / 48865 / 48864), group 1 = surrender (35127 / 35129 / 35132 / 35136).
-- Removed Legion rows: smart_scripts 34835 id 0-1, 34876/34877/34878 id 0 (replaced by the set below, the aggro and
-- surrender lines kept); creature_text 34876/34877/34878 group 0 (moved to group 1).
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (34835,34876,34877,34878) AND `source_type` = 0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(34835,0,0,0,'',4,0,100,1,0,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Bruno Flameretardant - On Aggro - Say Line 0 (No Repeat)'),
(34835,0,1,2,'',2,0,100,1,0,20,0,0,0,33,34835,0,0,0,0,0,24,0,0,0,0,0,0,0,0,'Bruno Flameretardant - Between 0-20% Health - Quest Credit (threat list) (No Repeat)'),
(34835,0,2,3,'',61,0,100,1,0,0,0,0,0,2,35,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Bruno Flameretardant - Between 0-20% Health - Set Faction 35 (No Repeat)'),
(34835,0,3,4,'',61,0,100,1,0,0,0,0,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Bruno Flameretardant - Between 0-20% Health - Say Line 1 (No Repeat)'),
(34835,0,4,0,'',61,0,100,1,0,0,0,0,0,20,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Bruno Flameretardant - Between 0-20% Health - Stop Attacking (No Repeat)'),
(34835,0,5,0,'',1,0,100,1,5000,5000,0,0,0,2,7,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Bruno Flameretardant - Out of Combat - Set Faction 7 (No Repeat)'),
(34835,0,6,0,'',25,0,100,0,0,0,0,0,0,20,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Bruno Flameretardant - On Reset - Start Attacking'),
(34876,0,0,0,'',4,0,100,1,0,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Frankie Gearslipper - On Aggro - Say Line 0 (No Repeat)'),
(34876,0,1,2,'',2,0,100,1,0,20,0,0,0,33,34876,0,0,0,0,0,24,0,0,0,0,0,0,0,0,'Frankie Gearslipper - Between 0-20% Health - Quest Credit (threat list) (No Repeat)'),
(34876,0,2,3,'',61,0,100,1,0,0,0,0,0,2,35,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Frankie Gearslipper - Between 0-20% Health - Set Faction 35 (No Repeat)'),
(34876,0,3,4,'',61,0,100,1,0,0,0,0,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Frankie Gearslipper - Between 0-20% Health - Say Line 1 (No Repeat)'),
(34876,0,4,0,'',61,0,100,1,0,0,0,0,0,20,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Frankie Gearslipper - Between 0-20% Health - Stop Attacking (No Repeat)'),
(34876,0,5,0,'',1,0,100,1,5000,5000,0,0,0,2,7,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Frankie Gearslipper - Out of Combat - Set Faction 7 (No Repeat)'),
(34876,0,6,0,'',25,0,100,0,0,0,0,0,0,20,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Frankie Gearslipper - On Reset - Start Attacking'),
(34877,0,0,0,'',4,0,100,1,0,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Jack the Hammer - On Aggro - Say Line 0 (No Repeat)'),
(34877,0,1,2,'',2,0,100,1,0,20,0,0,0,33,34877,0,0,0,0,0,24,0,0,0,0,0,0,0,0,'Jack the Hammer - Between 0-20% Health - Quest Credit (threat list) (No Repeat)'),
(34877,0,2,3,'',61,0,100,1,0,0,0,0,0,2,35,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Jack the Hammer - Between 0-20% Health - Set Faction 35 (No Repeat)'),
(34877,0,3,4,'',61,0,100,1,0,0,0,0,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Jack the Hammer - Between 0-20% Health - Say Line 1 (No Repeat)'),
(34877,0,4,0,'',61,0,100,1,0,0,0,0,0,20,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Jack the Hammer - Between 0-20% Health - Stop Attacking (No Repeat)'),
(34877,0,5,0,'',1,0,100,1,5000,5000,0,0,0,2,7,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Jack the Hammer - Out of Combat - Set Faction 7 (No Repeat)'),
(34877,0,6,0,'',25,0,100,0,0,0,0,0,0,20,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Jack the Hammer - On Reset - Start Attacking'),
(34878,0,0,0,'',4,0,100,1,0,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Sudsy Magee - On Aggro - Say Line 0 (No Repeat)'),
(34878,0,1,2,'',2,0,100,1,0,20,0,0,0,33,34878,0,0,0,0,0,24,0,0,0,0,0,0,0,0,'Sudsy Magee - Between 0-20% Health - Quest Credit (threat list) (No Repeat)'),
(34878,0,2,3,'',61,0,100,1,0,0,0,0,0,2,35,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Sudsy Magee - Between 0-20% Health - Set Faction 35 (No Repeat)'),
(34878,0,3,4,'',61,0,100,1,0,0,0,0,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Sudsy Magee - Between 0-20% Health - Say Line 1 (No Repeat)'),
(34878,0,4,0,'',61,0,100,1,0,0,0,0,0,20,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Sudsy Magee - Between 0-20% Health - Stop Attacking (No Repeat)'),
(34878,0,5,0,'',1,0,100,1,5000,5000,0,0,0,2,7,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Sudsy Magee - Out of Combat - Set Faction 7 (No Repeat)'),
(34878,0,6,0,'',25,0,100,0,0,0,0,0,0,20,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Sudsy Magee - On Reset - Start Attacking'),
(34877,0,8,0,'',0,0,100,0,5000,7700,12300,16700,0,11,75986,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Jack the Hammer - In Combat - Cast Knockback'),
(34876,0,8,0,'',0,0,100,0,2000,3000,7000,9000,0,210,75775,0,0,0,16,0,2,0,0,0,0,0,0,0,0,'Frankie Gearslipper - In Combat - Cast Throw Gears (custom: 15 damage)'),
(34878,0,7,0,'',0,0,100,0,0,0,3400,4700,0,210,9672,0,10,13,0,0,2,0,0,0,0,0,0,0,0,'Sudsy Magee - In Combat - Cast Frostbolt (custom: 9-12 damage)'),
(34878,0,8,0,'',0,0,100,0,9800,11000,17600,25400,0,210,75761,0,0,0,21,0,2,0,0,0,0,0,0,0,0,'Sudsy Magee - In Combat - Cast Bubble Blast (custom: 20 damage)'),
(34876,0,7,0,'',64,0,100,0,0,0,0,0,0,10,1,3,5,6,0,0,1,0,0,0,0,0,0,0,0,'Frankie Gearslipper - On Gossip Hello - Play Random Emote (1, 3, 5, 6)'),
(34877,0,7,0,'',64,0,100,0,0,0,0,0,0,10,1,3,5,6,0,0,1,0,0,0,0,0,0,0,0,'Jack the Hammer - On Gossip Hello - Play Random Emote (1, 3, 5, 6)'),
(34877,0,9,0,'',1,0,100,1,500,1000,0,0,0,11,76136,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Jack the Hammer - Out of Combat - Cast Acidic Sweat (No Repeat)');
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` IN (34835,34876,34877,34878) AND `ScriptName` = '';
DELETE FROM `creature_text` WHERE `CreatureID` IN (34876,34877,34878);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextID`, `MinTimer`, `MaxTimer`, `SpellID`, `comment`) VALUES
(34876, 0, 0, 'Oh no you didn''t!', 12, 0, 100, 0, 0, 0, 48866, 0, 0, 0, 'Frankie Gearslipper - aggro (14070)'),
(34876, 1, 0, 'What? Fine, fine... I''ll pay my protection moolah to your goons!', 12, 0, 100, 0, 0, 0, 35129, 0, 0, 0, 'Frankie Gearslipper - gives up (14070)'),
(34877, 0, 0, '<Jack grunts something about the hammer being his weapon... you think.>', 12, 0, 100, 0, 0, 0, 48865, 0, 0, 0, 'Jack the Hammer - aggro (14070)'),
(34877, 1, 0, '%s grunts and gives up, clearly beaten.', 16, 0, 100, 0, 0, 0, 35132, 0, 0, 0, 'Jack the Hammer - gives up (14070)'),
(34878, 0, 0, 'I''m tryin'' to run a business here!', 12, 0, 100, 0, 0, 0, 48864, 0, 0, 0, 'Sudsy Magee - aggro (14070)'),
(34878, 1, 0, 'Not the face, not the face!', 12, 0, 100, 0, 0, 0, 35136, 0, 0, 0, 'Sudsy Magee - gives up (14070)');
