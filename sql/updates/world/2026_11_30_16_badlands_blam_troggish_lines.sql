-- Badlands: Dr. Hieronymus Blam 46664 speaks at the Troggish Troubles 27789 hand-in.
--
-- He says "I suppose we'll just have to throw these away... WAIT!  I think I'm having an idea." and 5 s later "Yes,
-- definitely an idea." Before this he had no AI at all (no AIName, no ScriptName) and his three lines sat in creature_text
-- group 3 with sniff-timestamp timers (MinTimer 295406 / 300312 / 2214469), which no core AI plays (ReactorAI /
-- AggressorAI::AddClientVisibility return at once), so he never spoke.
-- Sourced: the texts (wiki 27789 "On complete"; BroadcastText 46805, 46806, 47050). Ours (as MoP 838545fc): the 5 s gap, the
--   trigger on reward. Group 2 "Hey, look!  It's flying!" is for the Return to Blam scene (scope C), which says it from its own
--   script; no row here triggers it.
-- Legion's group-3 rows stay (unused, harmless). The cave copy of Blam (250455) shares the entry and these rows; it never sees
-- 27789 handed in.
-- Ported-From: MoP 5.4.8 838545fc "DB/Creature: Give Dr. Hieronymus Blam his one script and text set"

UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 46664 AND `ScriptName` = '';

DELETE FROM `creature_text` WHERE `CreatureID` = 46664 AND `GroupID` IN (0, 1, 2);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextID`, `MinTimer`, `MaxTimer`, `SpellID`, `comment`) VALUES
(46664, 0, 0, 'I suppose we''ll just have to throw these away... WAIT!  I think I''m having an idea.', 12, 0, 100, 0, 0, 0, 46805, 0, 0, 0, 'Dr. Hieronymus Blam - Troggish Troubles rewarded'),
(46664, 1, 0, 'Yes, definitely an idea.', 12, 0, 100, 0, 0, 0, 46806, 0, 0, 0, 'Dr. Hieronymus Blam - Troggish Troubles rewarded, 5 s later'),
(46664, 2, 0, 'Hey, look!  It''s flying!', 12, 0, 100, 0, 0, 0, 47050, 0, 0, 0, 'Dr. Hieronymus Blam - Return to Blam (said by the scope C scene)');

DELETE FROM `smart_scripts` WHERE (`entryorguid` = 46664 AND `source_type` = 0 AND `id` = 0) OR (`entryorguid` = 4666400 AND `source_type` = 9 AND `id` IN (0, 1));
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(46664, 0, 0, 0, '', 20, 0, 100, 0, 27789, 0, 0, 0, 0, 80, 4666400, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Dr. Hieronymus Blam - On Troggish Troubles rewarded - Run Script'),
(4666400, 9, 0, 0, '', 0, 0, 100, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Dr. Hieronymus Blam - Script - Say Line 0'),
(4666400, 9, 1, 0, '', 0, 0, 100, 0, 5000, 5000, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Dr. Hieronymus Blam - Script - Say Line 1');
