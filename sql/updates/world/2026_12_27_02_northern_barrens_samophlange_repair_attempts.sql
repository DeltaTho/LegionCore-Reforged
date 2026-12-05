-- Northern Barrens: Sputtervalve (Samophlange 29024) and Wenikee Boltbucket (Nugget Slugs 29027) try to fix the samophlange
-- when the quest is handed in, and break it.
-- Legion: neither NPC has an AI or texts, so both hand-ins pass in silence.
-- Sourced (TDB 4.4.2 and 12.1, actionlists 344200 / 931600 on the old quest ids 902 / 3922; texts BroadcastText 4727 4728
-- 1610 4730): "Ok, let's take a look at this thing...", a samophlange appears, he works at it, Break Samophlange 13727,
-- "Oh, darn..."; Wenikee: "Ok, let's get started.", the samophlange, she turns to it and works 4 s, Break Samophlange,
-- turns back, "... oops.". Steps and timings as the TDB lists.
-- Ours: the samophlange is summoned (Samophlange 162024, 2 yd in front of the NPC, 13 s / 7 s as TDB's respawn durations):
-- TDB "respawns the closest 162024", but no 162024 is spawned in either TDB or in Legion. Break Samophlange's dummy targets
-- that object (condition 13/1/13727 OBJECT_ENTRY GO 162024, added by 2026_12_27_07), so it plays on the summoned one. Sputtervalve also ends
-- by walking to his spot and calling Brak and Nozzlepot home (both no-ops when they are there): if a 29024 hand-in cuts into
-- the Read the Manual scene (2026_12_27_03, same NPC, CALL_TIMED_ACTIONLIST restarts), nobody is left standing in the camp.
-- frFR: every text carries its BroadcastTextID, whose frFR text the core sends.

DELETE FROM `creature_text` WHERE (`CreatureID` = 3442 AND `GroupID` IN (0, 1)) OR (`CreatureID` = 9316 AND `GroupID` IN (0, 1));
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextID`, `MinTimer`, `MaxTimer`, `SpellID`, `comment`) VALUES
(3442, 0, 0, 'Ok, let''s take a look at this thing...', 12, 0, 100, 1, 0, 0, 4727, 0, 0, 0, 'Sputtervalve - Samophlange (29024) rewarded'),
(3442, 1, 0, 'Oh, darn...', 12, 0, 100, 1, 0, 0, 4728, 0, 0, 0, 'Sputtervalve - Samophlange (29024) rewarded'),
(9316, 0, 0, 'Ok, let''s get started.', 12, 0, 100, 1, 0, 0, 1610, 0, 0, 0, 'Wenikee Boltbucket - Nugget Slugs (29027) rewarded'),
(9316, 1, 0, '... oops.', 12, 0, 100, 1, 0, 0, 4730, 0, 0, 0, 'Wenikee Boltbucket - Nugget Slugs (29027) rewarded');

UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` IN (3442, 9316) AND `ScriptName` = '';
DELETE FROM `smart_scripts` WHERE (`source_type` = 0 AND ((`entryorguid` = 3442 AND `id` IN (0, 3)) OR (`entryorguid` = 9316 AND `id` = 0)))
  OR (`source_type` = 9 AND `entryorguid` IN (344200, 931600));
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(3442, 0, 0, 0, '', 20, 0, 100, 0, 29024, 0, 0, 0, 0, 80, 344200, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Sputtervalve - On Quest ''Samophlange'' Rewarded - Run Script'),
(3442, 0, 3, 0, '', 34, 0, 100, 0, 8, 2, 0, 0, 0, 66, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0, 0, 0, 0, 5.11381, 'Sputtervalve - On Reached Point 2 (his spot) - Set Orientation'),
(344200, 9, 0, 0, '', 0, 0, 100, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Sputtervalve - On Script - Say Line 0'),
(344200, 9, 1, 0, '', 0, 0, 100, 0, 1000, 1000, 0, 0, 0, 50, 162024, 13, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0.78, -1.84, 0, 0, 'Sputtervalve - On Script - Summon Samophlange in front of him (13 s)'),
(344200, 9, 2, 0, '', 0, 0, 100, 0, 1000, 1000, 0, 0, 0, 17, 173, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Sputtervalve - On Script - Set Emote State Work'),
(344200, 9, 3, 0, '', 0, 0, 100, 0, 6000, 6000, 0, 0, 0, 11, 13727, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Sputtervalve - On Script - Cast Break Samophlange'),
(344200, 9, 4, 0, '', 0, 0, 100, 0, 1000, 1000, 0, 0, 0, 17, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Sputtervalve - On Script - Set Emote State None'),
(344200, 9, 5, 0, '', 0, 0, 100, 0, 1000, 1000, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Sputtervalve - On Script - Say Line 1'),
(344200, 9, 6, 0, '', 0, 0, 100, 0, 0, 0, 0, 0, 0, 45, 0, 2, 0, 0, 0, 0, 19, 34674, 40, 0, 0, 0, 0, 0, 0, 'Sputtervalve - On Script - Set Data 0 2 (Brak Blusterpipe goes to his spot)'),
(344200, 9, 7, 0, '', 0, 0, 100, 0, 0, 0, 0, 0, 0, 45, 0, 2, 0, 0, 0, 0, 19, 34698, 40, 0, 0, 0, 0, 0, 0, 'Sputtervalve - On Script - Set Data 0 2 (Nozzlepot goes to his spot)'),
(344200, 9, 8, 0, '', 0, 0, 100, 0, 0, 0, 0, 0, 0, 69, 2, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0, 1140.92, -3376.76, 92.5417, 0, 'Sputtervalve - On Script - Move To His Spot (point 2)'),
(9316, 0, 0, 0, '', 20, 0, 100, 0, 29027, 0, 0, 0, 0, 80, 931600, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Wenikee Boltbucket - On Quest ''Nugget Slugs'' Rewarded - Run Script'),
(931600, 9, 0, 0, '', 0, 0, 100, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Wenikee Boltbucket - On Script - Say Line 0'),
(931600, 9, 1, 0, '', 0, 0, 100, 0, 0, 0, 0, 0, 0, 50, 162024, 7, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1.50, 1.33, 0, 0, 'Wenikee Boltbucket - On Script - Summon Samophlange beside her (7 s)'),
(931600, 9, 2, 0, '', 0, 0, 100, 0, 1000, 1000, 0, 0, 0, 66, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0, 0, 0, 0, 0.725311, 'Wenikee Boltbucket - On Script - Face The Samophlange'),
(931600, 9, 3, 0, '', 0, 0, 100, 0, 1000, 1000, 0, 0, 0, 17, 173, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Wenikee Boltbucket - On Script - Set Emote State Work'),
(931600, 9, 4, 0, '', 0, 0, 100, 0, 4000, 4000, 0, 0, 0, 17, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Wenikee Boltbucket - On Script - Set Emote State None'),
(931600, 9, 5, 0, '', 0, 0, 100, 0, 1000, 1000, 0, 0, 0, 11, 13727, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Wenikee Boltbucket - On Script - Cast Break Samophlange'),
(931600, 9, 6, 0, '', 0, 0, 100, 0, 1000, 1000, 0, 0, 0, 66, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0, 0, 0, 0, 2.72271, 'Wenikee Boltbucket - On Script - Face Her Spot''s Direction'),
(931600, 9, 7, 0, '', 0, 0, 100, 0, 1000, 1000, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Wenikee Boltbucket - On Script - Say Line 1');
