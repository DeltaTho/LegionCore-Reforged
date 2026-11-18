-- The Hinterlands, Lard Lost His Lunch (26212): the Vilebranch Kidnappers that Lard's Picnic Basket brings each shout one of their
-- own lines when they attack, Execute a player who drops below 20 % health and flee for help once at low health.
-- Legion: event 8605 (basket 179910) summons three 14748 (TIMED_OR_DEAD, 600 s; the corpse stays lootable, 19034 at 100 %);
-- smart_scripts 14748 id 0 (on summon, attack a player within 25 yd) and id 1 (on aggro, 40 % chance, say group 0 = "Dinner is
-- served!", BroadcastText 20813, a generic line). No Execute, no flee.
-- Sourced: TDB 4.4.2 and 12.1.0 smart_scripts 14748 ids 0-2 (Execute 7160 on the victim, no repeat; flee for assist at 0-15 %
-- health, no repeat; say group 0 on aggro, every time) and creature_text group 0 = BroadcastText 10003-10005 (in hotfixes_legion
-- with their frFR locales), as MoP 5df56c1f; Wowhead npc 14748 comments: "Touching it spawned 3 of these kidnappers who attacked
-- saying 'The High Priestess will feast on your bones'", "They'll use execute on you if you have low health".
-- Ours: only the Execute's timing. The TDB casts it once at the start of combat, but 7160 needs its target below 20 % health
-- (SpellAuraRestrictions TargetAuraState 2, checked for creature casters in SpellInfo::CheckTarget) and the no-repeat flag is
-- spent before the cast, so that row never casts in Legion: here it is cast when the victim is at 0-19 %, every 10-15 s.
-- Legion numbers: event 2 HEALTH_PCT, 4 AGGRO, 12 TARGET_HEALTH_PCT; action 1 TALK, 11 CAST, 25 FLEE_FOR_ASSIST (param1 = with
-- emote); target 0 NONE, 1 SELF, 2 VICTIM (enum_map.py; parameters read in SmartScript.cpp).
-- Kept from Legion: id 0 (the summoned kidnappers go for the player; the TDB's id 0 is the Execute, so Legion's attack row keeps
-- id 0 and the TDB rows take ids 1-3).
-- Overwrites Legion rows: smart_scripts 14748 id 1 (40 % aggro line -> every aggro, TDB) and creature_text 14748 group 0 ("Dinner is
-- served!", 20813 -> the TDB's three lines). Adds smart_scripts 14748 ids 2-3.
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=14748;
DELETE FROM `smart_scripts` WHERE `entryorguid`=14748 AND `source_type`=0 AND `id` IN (1,2,3);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(14748,0,1,0,'',4,0,100,0,0,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Vilebranch Kidnapper - On Aggro - Say Line 0'),
(14748,0,2,0,'',12,0,100,0,0,19,10000,15000,0,11,7160,1,0,0,0,0,2,0,0,0,0,0,0,0,0,'Vilebranch Kidnapper - Victim at 0-19% Health - Cast Execute'),
(14748,0,3,0,'',2,0,100,1,0,15,0,0,0,25,1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,'Vilebranch Kidnapper - Between 0-15% Health - Flee For Assist (No Repeat)');
DELETE FROM `creature_text` WHERE `CreatureID`=14748 AND `GroupID`=0;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
(14748,0,0,'Another fool falls for the trap!',12,0,100,0,0,0,10003,0,0,0,'Vilebranch Kidnapper'),
(14748,0,1,'Dinner has arrived!',12,0,100,0,0,0,10004,0,0,0,'Vilebranch Kidnapper'),
(14748,0,2,'The High Priestess will feast on your bones!',12,0,100,0,0,0,10005,0,0,0,'Vilebranch Kidnapper');
