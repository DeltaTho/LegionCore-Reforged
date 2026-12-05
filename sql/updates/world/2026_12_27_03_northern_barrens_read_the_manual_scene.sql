-- Northern Barrens: Read the Manual (14006) - Sputtervalve's samophlange scene after the hand-in.
-- Legion: Sputtervalve, Brak and Nozzlepot have no reward scene and none of its seven lines exists as creature_text.
-- Sourced: the order, speakers and texts (Wowhead 14006 comment 2010-11-25 [+26]; BroadcastText 34947 34948 34961 34962
-- 34964 34965 34963 in that order); the wiki's staging: "Sputtervalve runs to the center of camp, places the samophlange in
-- front of him and starts hammering away at it with a wrench. Brak Blusterpipe runs up to watch", Nozzlepot comes, "the
-- samophlange explodes (again), knocking back the three goblins".
-- Ours (as MoP 5.4.8 96631049, play-test sheet Q50): the spots (centre of camp between the three), the timings, the 15 s he
-- stays after the reward (the 29094 pop-up needs him in interaction range), the placed object (Samophlange 162024, same model
-- 2911 as the orphan 79948 Summon Samophlange's Induction Samophlange 204091, which is a lootable Azshara quest chest and is not
-- used), the explosion (Cosmetic - Explosion 60081 + Billowing Smoke Cloud 78608), the knock-back (Knockback Self 5, 66033, cast
-- by each goblin on himself: pushed back about 10 yd), the walks home. Brak and Nozzlepot keep their quests and menus while
-- they walk. A second hand-in during the scene restarts it (a second samophlange for its own 19 s); a Samophlange (29024)
-- hand-in during it ends it with everyone walking home (2026_12_27_02).
-- Legion's ids: Sputtervalve 3442 0 / 3 and list 344200 (2026_12_27_02), Brak 34674 0-3 (2026_12_27_01); Nozzlepot 34698 has
-- AIName SmartAI and no rows. Text groups: Sputtervalve 0-1 and Wenikee are taken by 2026_12_27_02; Brak 0 by _01.
-- frFR: every text carries its BroadcastTextID, whose frFR text the core sends.

DELETE FROM `creature_text` WHERE (`CreatureID` = 3442 AND `GroupID` IN (2, 3, 4, 5)) OR (`CreatureID` = 34674 AND `GroupID` = 1) OR (`CreatureID` = 34698 AND `GroupID` IN (0, 1));
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextID`, `MinTimer`, `MaxTimer`, `SpellID`, `comment`) VALUES
(3442, 2, 0, 'Let''s get this samophlange operational!', 12, 0, 100, 0, 0, 0, 34947, 0, 0, 0, 'Sputtervalve - Read the Manual rewarded'),
(3442, 3, 0, 'All I have to do is resequence the oscillating coolant pressure valves...', 12, 0, 100, 0, 0, 0, 34948, 0, 0, 0, 'Sputtervalve - Read the Manual rewarded'),
(3442, 4, 0, 'No idea. But it''s doing it perfectly!', 12, 0, 100, 0, 0, 0, 34962, 0, 0, 0, 'Sputtervalve - Read the Manual rewarded'),
(3442, 5, 0, 'Right away, Noz.', 12, 0, 100, 0, 0, 0, 34963, 0, 0, 0, 'Sputtervalve - Read the Manual rewarded'),
(34674, 1, 0, 'It''s beautiful! ...have we figured out what it does yet?', 12, 0, 100, 0, 0, 0, 34961, 0, 0, 0, 'Brak Blusterpipe - Read the Manual rewarded'),
(34698, 0, 0, 'Is that a working samophlange? Throttle it up! MAX POWER!', 12, 0, 100, 0, 0, 0, 34964, 0, 0, 0, 'Nozzlepot - Read the Manual rewarded'),
(34698, 1, 0, 'Sputtervalve you''re a genius! I''ll take 30.', 12, 0, 100, 0, 0, 0, 34965, 0, 0, 0, 'Nozzlepot - Read the Manual rewarded');

UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` IN (3442, 34674, 34698) AND `ScriptName` = '';
DELETE FROM `smart_scripts` WHERE (`source_type` = 0 AND ((`entryorguid` = 3442 AND `id` IN (1, 2)) OR (`entryorguid` = 34674 AND `id` IN (4, 5, 6, 7, 8, 9)) OR (`entryorguid` = 34698 AND `id` IN (0, 1, 2, 3, 4, 5))))
  OR (`source_type` = 9 AND `entryorguid` IN (344201, 344202));
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(3442, 0, 1, 0, '', 20, 0, 100, 0, 14006, 0, 0, 0, 0, 80, 344201, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Sputtervalve - On Quest ''Read the Manual'' Rewarded - Run Script'),
(3442, 0, 2, 0, '', 34, 0, 100, 0, 8, 1, 0, 0, 0, 80, 344202, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Sputtervalve - On Reached Point 1 (centre of camp) - Run Script'),
(344201, 9, 0, 0, '', 0, 0, 100, 0, 0, 0, 0, 0, 0, 1, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Sputtervalve - On Script - Say Line 2'),
(344201, 9, 1, 0, '', 0, 0, 100, 0, 15000, 15000, 0, 0, 0, 59, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Sputtervalve - On Script - Set Run On'),
(344201, 9, 2, 0, '', 0, 0, 100, 0, 0, 0, 0, 0, 0, 69, 1, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0, 1150.6, -3386.2, 91.79, 0, 'Sputtervalve - On Script - Move To Centre Of Camp (point 1)'),
(344202, 9, 0, 0, '', 0, 0, 100, 0, 0, 0, 0, 0, 0, 66, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0, 0, 0, 0, 5.64, 'Sputtervalve - On Script - Face The Samophlange Spot'),
(344202, 9, 1, 0, '', 0, 0, 100, 0, 0, 0, 0, 0, 0, 50, 162024, 19, 0, 0, 0, 0, 8, 0, 0, 0, 0, 1153.0, -3388.0, 91.72, 2.5, 'Sputtervalve - On Script - Place Samophlange (19 s, gone with the explosion)'),
(344202, 9, 2, 0, '', 0, 0, 100, 0, 1000, 1000, 0, 0, 0, 1, 3, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Sputtervalve - On Script - Say Line 3'),
(344202, 9, 3, 0, '', 0, 0, 100, 0, 0, 0, 0, 0, 0, 17, 173, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Sputtervalve - On Script - Set Emote State Work'),
(344202, 9, 4, 0, '', 0, 0, 100, 0, 1000, 1000, 0, 0, 0, 45, 0, 1, 0, 0, 0, 0, 19, 34674, 40, 0, 0, 0, 0, 0, 0, 'Sputtervalve - On Script - Set Data 0 1 (Brak runs up)'),
(344202, 9, 5, 0, '', 0, 0, 100, 0, 4000, 4000, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 19, 34674, 40, 0, 0, 0, 0, 0, 0, 'Sputtervalve - On Script - Say Line 1 (Brak Blusterpipe)'),
(344202, 9, 6, 0, '', 0, 0, 100, 0, 5000, 5000, 0, 0, 0, 1, 4, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Sputtervalve - On Script - Say Line 4'),
(344202, 9, 7, 0, '', 0, 0, 100, 0, 1000, 1000, 0, 0, 0, 45, 0, 1, 0, 0, 0, 0, 19, 34698, 40, 0, 0, 0, 0, 0, 0, 'Sputtervalve - On Script - Set Data 0 1 (Nozzlepot runs up)'),
(344202, 9, 8, 0, '', 0, 0, 100, 0, 4000, 4000, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 19, 34698, 40, 0, 0, 0, 0, 0, 0, 'Sputtervalve - On Script - Say Line 0 (Nozzlepot)'),
(344202, 9, 9, 0, '', 0, 0, 100, 0, 3000, 3000, 0, 0, 0, 17, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Sputtervalve - On Script - Set Emote State None'),
(344202, 9, 10, 0, '', 0, 0, 100, 0, 0, 0, 0, 0, 0, 11, 60081, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Sputtervalve - On Script - Cast Cosmetic - Explosion'),
(344202, 9, 11, 0, '', 0, 0, 100, 0, 0, 0, 0, 0, 0, 11, 78608, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Sputtervalve - On Script - Cast Billowing Smoke Cloud'),
(344202, 9, 12, 0, '', 0, 0, 100, 0, 0, 0, 0, 0, 0, 11, 66033, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Sputtervalve - On Script - Cast Knockback Self 5'),
(344202, 9, 13, 0, '', 0, 0, 100, 0, 0, 0, 0, 0, 0, 86, 66033, 2, 19, 34674, 40, 0, 19, 34674, 40, 0, 0, 0, 0, 0, 0, 'Sputtervalve - On Script - Cross Cast Knockback Self 5 (Brak Blusterpipe)'),
(344202, 9, 14, 0, '', 0, 0, 100, 0, 0, 0, 0, 0, 0, 86, 66033, 2, 19, 34698, 40, 0, 19, 34698, 40, 0, 0, 0, 0, 0, 0, 'Sputtervalve - On Script - Cross Cast Knockback Self 5 (Nozzlepot)'),
(344202, 9, 15, 0, '', 0, 0, 100, 0, 3000, 3000, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 19, 34698, 40, 0, 0, 0, 0, 0, 0, 'Sputtervalve - On Script - Say Line 1 (Nozzlepot)'),
(344202, 9, 16, 0, '', 0, 0, 100, 0, 4000, 4000, 0, 0, 0, 1, 5, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Sputtervalve - On Script - Say Line 5'),
(344202, 9, 17, 0, '', 0, 0, 100, 0, 3000, 3000, 0, 0, 0, 45, 0, 2, 0, 0, 0, 0, 19, 34674, 40, 0, 0, 0, 0, 0, 0, 'Sputtervalve - On Script - Set Data 0 2 (Brak goes back)'),
(344202, 9, 18, 0, '', 0, 0, 100, 0, 0, 0, 0, 0, 0, 45, 0, 2, 0, 0, 0, 0, 19, 34698, 40, 0, 0, 0, 0, 0, 0, 'Sputtervalve - On Script - Set Data 0 2 (Nozzlepot goes back)'),
(344202, 9, 19, 0, '', 0, 0, 100, 0, 0, 0, 0, 0, 0, 59, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Sputtervalve - On Script - Set Run Off'),
(344202, 9, 20, 0, '', 0, 0, 100, 0, 0, 0, 0, 0, 0, 69, 2, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0, 1140.92, -3376.76, 92.5417, 0, 'Sputtervalve - On Script - Move Home (point 2)'),
(34674, 0, 4, 5, '', 38, 0, 100, 0, 0, 1, 0, 0, 0, 59, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Brak Blusterpipe - On Data Set 0 1 - Set Run On'),
(34674, 0, 5, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 69, 1, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0, 1155.4, -3390.2, 91.68, 0, 'Brak Blusterpipe - Linked - Move To The Samophlange (point 1)'),
(34674, 0, 6, 0, '', 34, 0, 100, 0, 8, 1, 0, 0, 0, 66, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0, 0, 0, 0, 2.4, 'Brak Blusterpipe - On Reached Point 1 - Face The Samophlange'),
(34674, 0, 7, 8, '', 38, 0, 100, 0, 0, 2, 0, 0, 0, 59, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Brak Blusterpipe - On Data Set 0 2 - Set Run Off'),
(34674, 0, 8, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 69, 2, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0, 1160.38, -3398.65, 91.7917, 0, 'Brak Blusterpipe - Linked - Move Home (point 2)'),
(34674, 0, 9, 0, '', 34, 0, 100, 0, 8, 2, 0, 0, 0, 66, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0, 0, 0, 0, 2.86234, 'Brak Blusterpipe - On Reached Point 2 - Set Orientation'),
(34698, 0, 0, 1, '', 38, 0, 100, 0, 0, 1, 0, 0, 0, 59, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Nozzlepot - On Data Set 0 1 - Set Run On'),
(34698, 0, 1, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 69, 1, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0, 1155.6, -3385.9, 91.7, 0, 'Nozzlepot - Linked - Move To The Samophlange (point 1)'),
(34698, 0, 2, 0, '', 34, 0, 100, 0, 8, 1, 0, 0, 0, 66, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0, 0, 0, 0, 3.821, 'Nozzlepot - On Reached Point 1 - Face The Samophlange'),
(34698, 0, 3, 4, '', 38, 0, 100, 0, 0, 2, 0, 0, 0, 59, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Nozzlepot - On Data Set 0 2 - Set Run Off'),
(34698, 0, 4, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 69, 2, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0, 1168.59, -3389.09, 91.6667, 0, 'Nozzlepot - Linked - Move Home (point 2)'),
(34698, 0, 5, 0, '', 34, 0, 100, 0, 8, 2, 0, 0, 0, 66, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0, 0, 0, 0, 3.89208, 'Nozzlepot - On Reached Point 2 - Set Orientation');
