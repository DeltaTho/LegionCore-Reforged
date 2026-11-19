-- Eastern Plaguelands, Tyr's Hand: the five named Scarlets of The Commander, The Wrathcaster, The Huntsman, The Assassin and
-- Like Rats (46092-46096) belong to the Scarlet Crusade, fight with their abilities and speak; Rohan the Assassin waits in
-- stealth until attacked.
-- Before (Legion): 46092-46095 faction 14 (both TDBs: 67), no AIName and no rows, so the generic AI cast their
-- creature_template_spell lists at random (Rohan's list holds Stealth 34189: he could vanish mid-fight) and nobody spoke;
-- Rohan 240076 wandered 5 yd (spawndist 5, MovementType 1) on the bell-tower platform, unstealthed and aggressive.
-- Valdelmar 46096 (faction 67 already) had no AIName either.
-- Sourced: faction 67 (both TDBs); the abilities and timers (both TDBs' rows, identical in 4.4.2 and 12.1, for 46092, 46095,
-- 46096; MoP's rows for Mataus 46093 and Leopold 46094, whose spells are Legion's own creature_template_spell lists of them,
-- Black Arrow 80003 kept from MoP/Wowhead); the aggro lines broadcast_text 50339 (Marjhan, say), 50345 (Mataus, say), 50344
-- (Leopold, yell), 50341 (Rohan, yell), 50348 (Valdelmar, yell), all in hotfixes_legion broadcast_text (7.3.5); Rohan
-- crouches stealthed on the bell tower and "won't attack till you do, even if you run straight through him" (Wowhead
-- comments 2010-12-30 [+42], 2011-01-09 [+19], 2010-12-20 [+4]).
-- Ours (as MoP, user-tested): Rohan's Backstab row (IS_BEHIND_TARGET 3.9-6.9 s; both TDBs cast it on an in-combat timer) and
-- how Rohan waits. Passive at rest (SmartAI::MoveInLineOfSight starts nothing for a passive
-- creature); the first hostile act engages him: in Legion Unit::CombatStart -> SetInCombatWith -> SetInCombatState calls
-- AI()->EnterCombat(enemy) whatever the react state (Unit.cpp ~14894-14965; melee, spell hits, pets alike), and on that he
-- yells, turns aggressive and attacks whoever engaged him. Evade (JustReachedHome) and respawn run SmartScript::OnReset, so
-- he is passive again; rows 0 and 1 put the Stealth back. MoP's row 9 (On Damaged -> aggressive) worked around LoA's
-- CombatManager, which put him in combat without telling the AI on a damage-first opener; Legion has no such path, so it
-- is not ported. Rohan stops wandering (a tower platform; Leopold already stands still in Legion).
-- Legion rows changed: creature_template 46092-46095 faction 14 -> 67; AIName '' -> SmartAI on 46092-46096 (replaces the
-- generic AI's random use of the same spells); creature 240076 spawndist 5 / MovementType 1 -> 0 / 0. No Legion
-- smart_scripts or creature_text row existed for these entries.
-- Ported-From: MoP 5.4.8 8912330e "DB/Creature: Named Scarlets of Tyr's Hand speak, and Rohan waits"
-- Ported-From: MoP 5.4.8 7e2f4c5e "DB/Creature: Let Rohan the Assassin fight back when he is hit" (analysed; its row 9 is not needed in Legion)

UPDATE `creature_template` SET `faction` = 67 WHERE `entry` IN (46092, 46093, 46094, 46095);
UPDATE `creature_template` SET `AIName` = 'SmartAI', `ScriptName` = '' WHERE `entry` IN (46092, 46093, 46094, 46095, 46096);

DELETE FROM `creature_text` WHERE `CreatureID` IN (46092, 46093, 46094, 46095, 46096) AND `GroupID` = 0;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextID`, `MinTimer`, `MaxTimer`, `SpellID`, `comment`) VALUES
(46092, 0, 0, 'I will kill you, or I will die trying.', 12, 0, 100, 0, 0, 0, 50339, 0, 0, 0, 'Scarlet Commander Marjhan - aggro'),
(46093, 0, 0, 'Your pain is my release.', 12, 0, 100, 0, 0, 0, 50345, 0, 0, 0, 'Mataus the Wrathcaster - aggro'),
(46094, 0, 0, 'I''ll fill your corpses with arrows!', 14, 0, 100, 0, 0, 0, 50344, 0, 0, 0, 'Huntsman Leopold - aggro'),
(46095, 0, 0, 'Die!', 14, 0, 100, 0, 0, 0, 50341, 0, 0, 0, 'Rohan the Assassin - aggro'),
(46096, 0, 0, 'The Scarlet Crusade is not over! Undeath is merely a setback!', 14, 0, 100, 0, 0, 0, 50348, 0, 0, 0, 'Crusader Lord Valdelmar - aggro');

DELETE FROM `smart_scripts` WHERE `entryorguid` IN (46092, 46093, 46094, 46095, 46096) AND `source_type` = 0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(46092,0,0,0,'',0,0,100,0,5000,8000,14000,15000,0,11,79970,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Scarlet Commander Marjhan - In Combat - Cast Divine Storm'),
(46092,0,1,0,'',9,0,100,0,0,40,15000,25000,0,11,79971,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Scarlet Commander Marjhan - Within 0-40 Range - Cast Hammer of Wrath'),
(46092,0,2,0,'',4,0,100,0,0,0,0,0,0,11,79976,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Scarlet Commander Marjhan - On Aggro - Cast Retribution Aura'),
(46092,0,3,0,'',4,0,100,0,0,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Scarlet Commander Marjhan - On Aggro - Say Line 0'),
(46093,0,0,0,'',0,0,100,0,0,0,2300,3900,0,11,18266,64,0,0,0,0,2,0,0,0,0,0,0,0,0,'Mataus the Wrathcaster - In Combat - Cast Curse of Agony'),
(46093,0,1,0,'',0,0,100,0,4000,7000,12000,16000,0,11,17173,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Mataus the Wrathcaster - In Combat - Cast Drain Life'),
(46093,0,2,0,'',0,0,100,0,5000,8000,12000,16000,0,11,9613,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Mataus the Wrathcaster - In Combat - Cast Shadow Bolt'),
(46093,0,3,0,'',9,0,100,0,0,5,10000,14000,0,11,85800,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Mataus the Wrathcaster - Within 0-5 Range - Cast Shadowflame'),
(46093,0,4,0,'',4,0,100,0,0,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Mataus the Wrathcaster - On Aggro - Say Line 0'),
(46094,0,0,0,'',0,0,100,0,5000,8000,12000,16000,0,11,80003,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Huntsman Leopold - In Combat - Cast Black Arrow'),
(46094,0,1,0,'',0,0,100,0,6000,9000,15000,20000,0,11,79721,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Huntsman Leopold - In Combat - Cast Explosive Shot'),
(46094,0,2,0,'',0,0,100,0,0,0,2300,3900,0,11,6660,64,0,0,0,0,2,0,0,0,0,0,0,0,0,'Huntsman Leopold - In Combat - Cast Shoot'),
(46094,0,3,0,'',0,0,100,0,6000,9000,15000,20000,0,11,80004,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Huntsman Leopold - In Combat - Cast Snake Trap'),
(46094,0,4,0,'',4,0,100,0,0,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Huntsman Leopold - On Aggro - Say Line 0'),
(46095,0,0,0,'',11,0,100,0,0,0,0,0,0,11,34189,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Rohan the Assassin - On Respawn - Cast Stealth'),
(46095,0,1,0,'',7,0,100,0,0,0,0,0,0,11,34189,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Rohan the Assassin - On Evade - Cast Stealth'),
(46095,0,2,0,'',67,0,100,0,3900,6900,0,0,0,11,37685,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Rohan the Assassin - Behind Target - Cast Backstab'),
(46095,0,3,0,'',0,0,100,0,0,0,3500,4100,0,11,90783,64,0,0,0,0,2,0,0,0,0,0,0,0,0,'Rohan the Assassin - In Combat - Cast Deadly Throw'),
(46095,0,4,0,'',0,0,100,0,5000,8000,17000,19000,0,11,30478,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Rohan the Assassin - In Combat - Cast Hemorrhage'),
(46095,0,5,6,'',4,0,100,0,0,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Rohan the Assassin - On Aggro - Say Line 0'),
(46095,0,6,7,'',61,0,100,0,0,0,0,0,0,8,2,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Rohan the Assassin - On Aggro (Link) - Set React Aggressive'),
(46095,0,7,0,'',61,0,100,0,0,0,0,0,0,49,0,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Rohan the Assassin - On Aggro (Link) - Attack Start Invoker'),
(46095,0,8,0,'',25,0,100,0,0,0,0,0,0,8,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Rohan the Assassin - On Reset - Set React Passive'),
(46096,0,0,0,'',4,0,100,0,0,0,0,0,0,11,17232,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Crusader Lord Valdelmar - On Aggro - Cast Devotion Aura'),
(46096,0,1,0,'',0,0,100,0,5000,8000,12000,15000,0,11,15284,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Crusader Lord Valdelmar - In Combat - Cast Cleave'),
(46096,0,2,0,'',9,0,100,0,0,5,15000,25000,0,11,13005,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Crusader Lord Valdelmar - Within 0-5 Range - Cast Hammer of Justice'),
(46096,0,3,0,'',0,0,100,0,12000,12000,24000,27000,0,11,14517,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Crusader Lord Valdelmar - In Combat - Cast Crusader Strike'),
(46096,0,4,0,'',4,0,100,0,0,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Crusader Lord Valdelmar - On Aggro - Say Line 0');

UPDATE `creature` SET `spawndist` = 0, `MovementType` = 0 WHERE `guid` = 240076 AND `id` = 46095;
