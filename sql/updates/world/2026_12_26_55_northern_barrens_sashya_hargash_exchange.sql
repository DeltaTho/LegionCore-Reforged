-- Northern Barrens, Who's Shroomin' Who? (13999): handing Helbrim's research to Sashya in the Broken Keel tavern
-- (Ratchet) plays Hargash's challenge: "Hold it!" ... and Sashya mutters angrily to herself.
-- Sourced: the seven lines and their order (Wowhead 13999 comments 2010-11-24 [+30] and 2011-03-07 [+20]); broadcast texts
-- 34921-34925 (Hargash), 34926-34928 (Sashya). Neither TDB has a script for either NPC.
-- Ours: the delays (1-6 s), the place of the closing emote, the 35 s cooldown (a second hand-in during the scene gets none).
-- Sashya's existing rows (ids 0-1, list 3465100, text group 0) belonged to Club Foote (14034) and are removed by 2026_12_26_86; this file uses id 10,
-- list 3465110 and text groups 10-12 to keep clear of them. Hargash keeps his template; he speaks as the talk target of
-- Sashya's list, so $C / $r are the player who handed in.

DELETE FROM `creature_text` WHERE `CreatureID` = 34656 AND `GroupID` IN (0, 1, 2, 3, 4);
DELETE FROM `creature_text` WHERE `CreatureID` = 34651 AND `GroupID` IN (10, 11, 12);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextID`, `MinTimer`, `MaxTimer`, `SpellID`, `comment`) VALUES
(34656, 0, 0, 'Hold it!', 12, 0, 100, 0, 0, 0, 34921, 0, 0, 0, 'Hargash - quest 13999 rewarded'),
(34656, 1, 0, 'What are you two conspiring? Hand me that package.', 12, 0, 100, 0, 0, 0, 34922, 0, 0, 0, 'Hargash - quest 13999 rewarded'),
(34656, 2, 0, 'We''ve seen the results of your ''research'' before. I''ll deliver this package to Orgrimmar for study.', 12, 0, 100, 0, 0, 0, 34925, 0, 0, 0, 'Hargash - quest 13999 rewarded'),
(34656, 3, 0, '$C, you should know the Warchief doesn''t trust the undead. Have you heard what happened at the Wrathgate?', 12, 0, 100, 0, 0, 0, 34923, 0, 0, 0, 'Hargash - quest 13999 rewarded'),
(34656, 4, 0, 'You should do well to consider where your loyalties lie, $r.', 12, 0, 100, 0, 0, 0, 34924, 0, 0, 0, 'Hargash - quest 13999 rewarded'),
(34651, 10, 0, 'What, this? This is nothing. Just some ... wildlife research.', 12, 0, 100, 0, 0, 0, 34926, 0, 0, 0, 'Sashya - quest 13999 rewarded'),
(34651, 11, 0, 'Nonsense! You''re overreacting. Have you been watching me this whole time?', 12, 0, 100, 0, 0, 0, 34927, 0, 0, 0, 'Sashya - quest 13999 rewarded'),
(34651, 12, 0, '%s mutters angrily to herself.', 16, 0, 100, 0, 0, 0, 34928, 0, 0, 0, 'Sashya - quest 13999 rewarded');

DELETE FROM `smart_scripts` WHERE `entryorguid` = 34651 AND `source_type` = 0 AND `id` = 10;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 3465110 AND `source_type` = 9;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(34651, 0, 10, 0, '', 20, 0, 100, 0, 13999, 35000, 35000, 0, 0, 80, 3465110, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Sashya - On Quest ''Who''s Shroomin'' Who?'' Rewarded - Run Script'),
(3465110, 9, 0, 0, '', 0, 0, 100, 0, 1000, 1000, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 19, 34656, 30, 0, 0, 0, 0, 0, 0, 'Sashya - On Script - Hargash Says Line 0'),
(3465110, 9, 1, 0, '', 0, 0, 100, 0, 3000, 3000, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 19, 34656, 30, 0, 0, 0, 0, 0, 0, 'Sashya - On Script - Hargash Says Line 1'),
(3465110, 9, 2, 0, '', 0, 0, 100, 0, 4000, 4000, 0, 0, 0, 1, 10, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Sashya - On Script - Say Line 10'),
(3465110, 9, 3, 0, '', 0, 0, 100, 0, 4000, 4000, 0, 0, 0, 1, 2, 0, 0, 0, 0, 0, 19, 34656, 30, 0, 0, 0, 0, 0, 0, 'Sashya - On Script - Hargash Says Line 2'),
(3465110, 9, 4, 0, '', 0, 0, 100, 0, 5000, 5000, 0, 0, 0, 1, 11, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Sashya - On Script - Say Line 11'),
(3465110, 9, 5, 0, '', 0, 0, 100, 0, 5000, 5000, 0, 0, 0, 1, 3, 0, 0, 0, 0, 0, 19, 34656, 30, 0, 0, 0, 0, 0, 0, 'Sashya - On Script - Hargash Says Line 3'),
(3465110, 9, 6, 0, '', 0, 0, 100, 0, 6000, 6000, 0, 0, 0, 1, 4, 0, 0, 0, 0, 0, 19, 34656, 30, 0, 0, 0, 0, 0, 0, 'Sashya - On Script - Hargash Says Line 4'),
(3465110, 9, 7, 0, '', 0, 0, 100, 0, 4000, 4000, 0, 0, 0, 1, 12, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Sashya - On Script - Emote Line 12');
