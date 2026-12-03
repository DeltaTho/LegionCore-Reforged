-- The Lost Isles, Town-In-A-Box (24937 Oomlot Dealt With / 24940 Up the Volcano): the town's Goblin Survivors quip about
-- the zombies.
--
-- What the player sees: back in the town after Oomlot (from accepting Oomlot Dealt With until Up the Volcano is handed
-- in), a Goblin Survivor he passes says one of seven zombie quips ("Bull's-eye!", "What do you think? Zombie Kill of the
-- Week?", "Have you heard of Azshara? There are no zombies there." ...).
-- Sourced: wiki Oomlot Dealt With notes (seven yells, "survivors ... laying down cover fire with some quips"); comments
-- 24937 2013-07-14 [+5], 24940 2010-12-09 [+15]; BroadcastText 38644-38648, 38651, 38652 (hotfixes_legion).
-- Legion: 38409's only text group 0 mixes the zombie quip 38646 with hurt lines and Kezan inventions; no row says it.
-- Ours (as MoP, adapted): who says them (the town's survivors, area 4870, 8 spawns in 8192), the trigger (a
-- player in line of sight within 30 yd, each survivor at most once per 45-90 s), the window. Legion's creature_text has
-- no per-row range, so MoP's personal yell becomes a say (type 12, say range): heard by players next to the survivor only.
-- Group 1 (Legion uses group 0 only); SmartAI id 3 (Legion uses 0-2).
DELETE FROM `creature_text` WHERE `CreatureID` = 38409 AND `GroupID` = 1;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextID`, `MinTimer`, `MaxTimer`, `SpellID`, `comment`) VALUES
(38409, 1, 0, 'Bull''s-eye!', 12, 0, 100, 0, 0, 0, 38644, 0, 0, 0, 'Goblin Survivor - zombie quip'),
(38409, 1, 1, 'Ooh, that''s gotta hurt!', 12, 0, 100, 0, 0, 0, 38645, 0, 0, 0, 'Goblin Survivor - zombie quip'),
(38409, 1, 2, 'What do you think? Zombie Kill of the Week?', 12, 0, 100, 0, 0, 0, 38646, 0, 0, 0, 'Goblin Survivor - zombie quip'),
(38409, 1, 3, 'Have you heard of Azshara? There are no zombies there.', 12, 0, 100, 0, 0, 0, 38647, 0, 0, 0, 'Goblin Survivor - zombie quip'),
(38409, 1, 4, 'Don''t worry. The zombies are looking for brains. You''re safe.', 12, 0, 100, 0, 0, 0, 38648, 0, 0, 0, 'Goblin Survivor - zombie quip'),
(38409, 1, 5, 'The zombies are coming.', 12, 0, 100, 0, 0, 0, 38651, 0, 0, 0, 'Goblin Survivor - zombie quip'),
(38409, 1, 6, 'That''s right. Look at the pretty flags.', 12, 0, 100, 0, 0, 0, 38652, 0, 0, 0, 'Goblin Survivor - zombie quip');
DELETE FROM `smart_scripts` WHERE `entryorguid` = 38409 AND `source_type` = 0 AND `id` = 3;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(38409, 0, 3, 0, '', 10, 0, 100, 0, 1, 30, 45000, 90000, 0, 1, 1, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Goblin Survivor - OOC LOS friendly player (town, 24937..24940) - Say Zombie Quip');
-- source 22: SourceGroup = id + 1; ConditionTarget 0 = the invoker (player), 1 = the survivor.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 22 AND `SourceGroup` = 4 AND `SourceEntry` = 38409 AND `SourceId` = 0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(22, 4, 38409, 0, 0, 23, 1, 4870, 0, 0, 0, 0, '', 'Goblin Survivor quip: survivor in the Town-In-A-Box'),
(22, 4, 38409, 0, 0, 9, 0, 24937, 0, 0, 0, 0, '', 'Goblin Survivor quip: Oomlot Dealt With in the log'),
(22, 4, 38409, 0, 1, 23, 1, 4870, 0, 0, 0, 0, '', 'Goblin Survivor quip: survivor in the Town-In-A-Box'),
(22, 4, 38409, 0, 1, 28, 0, 24937, 0, 0, 0, 0, '', 'Goblin Survivor quip: or Oomlot Dealt With complete'),
(22, 4, 38409, 0, 2, 23, 1, 4870, 0, 0, 0, 0, '', 'Goblin Survivor quip: survivor in the Town-In-A-Box'),
(22, 4, 38409, 0, 2, 8, 0, 24937, 0, 0, 0, 0, '', 'Goblin Survivor quip: or Oomlot Dealt With rewarded'),
(22, 4, 38409, 0, 2, 8, 0, 24940, 0, 0, 1, 0, '', 'Goblin Survivor quip: and Up the Volcano not rewarded');
