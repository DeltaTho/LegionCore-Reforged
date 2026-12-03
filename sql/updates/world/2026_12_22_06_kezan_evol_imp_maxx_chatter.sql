-- Kezan KTC HQ: Evol Fingers keeps his imp and Maxx Avalanche heckles the sparring pair (KA1 row 63).
--
-- Evol Fingers (34696) summons his Imp Minion once out of combat (TDB 4.4.2 / 12.1.0: 11939 Summon Imp, no repeat,
--    3-5 s; Wowhead 2010-12-12 [+9]). Legion: no row. 11939 (SummonProperties 67) summons 12922 Imp Minion, which has its own
--    SmartAI (bolt rows on aggro). Maxx Avalanche (34695) already bolts Fizz Lighter in Legion (id 1, guid 189806 = 34689):
--    kept. Maxx's chatter (TDB id 2 OOC say 0 every 5-7.5 min; BT 36779 / 36785) is missing in Legion: added.
DELETE FROM `smart_scripts` WHERE `entryorguid` = 34696 AND `source_type` = 0 AND `id` = 1;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 34695 AND `source_type` = 0 AND `id` = 2;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(34696,0,1,0,'',1,0,100,1,3000,5000,0,0,0,11,11939,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Evol Fingers - Out of Combat - Cast Summon Imp (No Repeat)'),
(34695,0,2,0,'',1,0,100,0,10000,60000,300000,450000,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Maxx Avalanche - Out of Combat - Say Line 0');
DELETE FROM `creature_text` WHERE `CreatureID` = 34695 AND `GroupID` = 0;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextID`, `MinTimer`, `MaxTimer`, `SpellID`, `comment`) VALUES
(34695, 0, 0, 'Would one of you hurry up and finish off the other? Some of us are trying to make some moolah here!', 12, 0, 50, 1, 0, 0, 36779, 0, 0, 0, 'Maxx Avalanche - at Fizz and Evol'),
(34695, 0, 1, 'How did the two of you ever make it to the executive level?', 12, 0, 50, 1, 0, 0, 36785, 0, 0, 0, 'Maxx Avalanche - at Fizz and Evol');
