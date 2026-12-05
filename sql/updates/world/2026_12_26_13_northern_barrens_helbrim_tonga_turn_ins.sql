-- Northern Barrens: Apothecary Helbrim renders the spores on the Fungal Spores (848) turn-in, and Tonga Runetotem inspects
-- the snapjaw shells on the Altered Beings (880) turn-in, line by line.
--
-- Sourced: TDB 12.1.0 smart_scripts 3390 / 339000 and 3448 / 344800 and their creature_text (broadcast texts 1076, 1077,
-- 1085, 1087, 1088, 1089, all in 7.3.5 hotfixes_legion.broadcast_text, so the client localizes them: no locale rows).
-- MoP f7c6ab13 carries the same rows. Legion had no smart_scripts and no creature_text for either NPC (3390's AIName was
-- already SmartAI with no rows; 3448's AIName was empty): nothing of Legion's is replaced. Helbrim's spawn 87128 faces
-- 6.23082, the facing his script returns to. Tonga keeps his gossip menu 4043 and quest flags.
-- Helbrim: turns to his instruments, "<places the spores...>" after 2 s, turns to the player and thanks
-- him by name 4 s later, faces home after 3 s. TDB's questgiver-flag toggle around the list (339000 rows 0 and 5) is left out:
-- 848's RewardNextQuest 13998 opens Helbrim's In Fungus We Trust window at the turn-in, and accepting it needs his
-- questgiver flag (HandleQuestGiverAcceptQuest -> GetNPCIfCanInteractWith), so the toggle would close the window (review W1). Tonga: emote, then "Hm..." and "Strange. Very
-- strange..." (Orcish, as the broadcast texts), then "$n. These shells tell me much..." 5 / 4 / 4 s apart.
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` IN (3390, 3448) AND `ScriptName` = '';

DELETE FROM `creature_text` WHERE `CreatureID` IN (3390, 3448);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextID`, `MinTimer`, `MaxTimer`, `SpellID`, `comment`) VALUES
(3390, 0, 0, '%s places the spores within his alchemical instruments...', 16, 0, 100, 0, 0, 0, 1076, 0, 0, 0, 'Apothecary Helbrim - Fungal Spores (848) rewarded'),
(3390, 1, 0, 'Ah, good.  These spores have rendered nicely.  Thank you, $n.', 12, 0, 100, 0, 0, 0, 1077, 0, 0, 0, 'Apothecary Helbrim - Fungal Spores (848) rewarded'),
(3448, 0, 0, '%s inspects the snapjaw shells...', 16, 0, 100, 0, 0, 0, 1085, 0, 0, 0, 'Tonga Runetotem - Altered Beings (880) rewarded'),
(3448, 1, 0, 'Hm...', 12, 1, 100, 0, 0, 0, 1087, 0, 0, 0, 'Tonga Runetotem - Altered Beings (880) rewarded'),
(3448, 2, 0, 'Strange.  Very strange...', 12, 1, 100, 0, 0, 0, 1088, 0, 0, 0, 'Tonga Runetotem - Altered Beings (880) rewarded'),
(3448, 3, 0, '$n. These shells tell me much, but I fear many more questions are now raised...', 12, 0, 100, 1, 0, 0, 1089, 0, 0, 0, 'Tonga Runetotem - Altered Beings (880) rewarded');

DELETE FROM `smart_scripts` WHERE (`entryorguid` IN (3390, 3448) AND `source_type` = 0) OR (`entryorguid` IN (339000, 344800) AND `source_type` = 9);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(3390,0,0,1,'',20,0,100,0,848,0,0,0,0,80,339000,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'Apothecary Helbrim - On Quest ''Fungal Spores'' Rewarded - Run Script'),
(3390,0,1,0,'',61,0,100,0,0,0,0,0,0,64,1,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Apothecary Helbrim - Linked - Store Invoker'),
(339000,9,0,0,'',0,0,100,0,0,0,0,0,0,66,0,0,0,0,0,0,8,0,0,0,0,0,0,0,4.72937,'Apothecary Helbrim - On Script - Face His Instruments'),
(339000,9,1,0,'',0,0,100,0,2000,2000,0,0,0,1,0,4000,0,0,0,0,1,0,0,0,0,0,0,0,0,'Apothecary Helbrim - On Script - Say Line 0'),
(339000,9,2,0,'',0,0,100,0,4000,4000,0,0,0,66,0,0,0,0,0,0,12,1,0,0,0,0,0,0,0,'Apothecary Helbrim - On Script - Face Stored Player'),
(339000,9,3,0,'',0,0,100,0,0,0,0,0,0,1,1,6000,0,0,0,0,12,1,0,0,0,0,0,0,0,'Apothecary Helbrim - On Script - Say Line 1'),
(339000,9,4,0,'',0,0,100,0,3000,3000,0,0,0,66,0,0,0,0,0,0,8,0,0,0,0,0,0,0,6.23082,'Apothecary Helbrim - On Script - Face Home'),
(3448,0,0,0,'',20,0,100,0,880,0,0,0,0,80,344800,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'Tonga Runetotem - On Quest ''Altered Beings'' Rewarded - Run Script'),
(344800,9,0,0,'',0,0,100,0,0,0,0,0,0,1,0,5000,0,0,0,0,1,0,0,0,0,0,0,0,0,'Tonga Runetotem - On Script - Say Line 0'),
(344800,9,1,0,'',0,0,100,0,5000,5000,0,0,0,1,1,4000,0,0,0,0,1,0,0,0,0,0,0,0,0,'Tonga Runetotem - On Script - Say Line 1'),
(344800,9,2,0,'',0,0,100,0,4000,4000,0,0,0,1,2,4000,0,0,0,0,1,0,0,0,0,0,0,0,0,'Tonga Runetotem - On Script - Say Line 2'),
(344800,9,3,0,'',0,0,100,0,4000,4000,0,0,0,1,3,4000,0,0,0,0,1,0,0,0,0,0,0,0,0,'Tonga Runetotem - On Script - Say Line 3');
