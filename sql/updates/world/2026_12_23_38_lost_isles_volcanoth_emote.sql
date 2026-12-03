-- The Lost Isles, Lost Caldera (24958 Volcanoth!): Volcanoth's boss emote as the fight starts.
--
-- Volcanoth's boss emote as the fight starts: "Stay out of the way of Volcanoth's breath!" (TDB 12.1 / 4.4.2
--    creature_text 38855/0, type 41 boss emote, BroadcastText 38847). Legion has no text for him. Ours: the aggro row
--    (as MoP's 202). Legion's rows 0-2 stay.
DELETE FROM `creature_text` WHERE `CreatureID` = 38855;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextID`, `MinTimer`, `MaxTimer`, `SpellID`, `comment`) VALUES
(38855, 0, 0, 'Stay out of the way of Volcanoth''s breath!', 41, 0, 100, 0, 0, 0, 38847, 0, 0, 0, 'Volcanoth - aggro');
DELETE FROM `smart_scripts` WHERE `entryorguid` = 38855 AND `source_type` = 0 AND `id` = 3;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(38855, 0, 3, 0, '', 4, 0, 100, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Volcanoth - On Aggro - Boss Emote Line 0');
