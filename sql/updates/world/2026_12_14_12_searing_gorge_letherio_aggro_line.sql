-- Searing Gorge: Minister Letherio 47310 says his aggro line. MoP: On Aggro - Say text 0 "Only pain awaits you!" (BroadcastText
-- 47705); Legion had no creature_text for him and no aggro row (Kiyuubi's equivalent row 3 is already in 2026_11_24_69).
-- Minister Finister 47311 has no aggro row and no text in MoP: nothing to port. Event 4 (AGGRO), action 1 (TALK) and target 7
-- (INVOKER) mean the same in both cores. BroadcastText 47705 is not in the 7.3.5 DB2, so the text goes out as plain text
-- (BroadcastTextID 0). Row id 3 is free (0-2 are his casts); AIName is already SmartAI and ScriptName empty.
DELETE FROM `creature_text` WHERE `CreatureID` = 47310;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextID`, `MinTimer`, `MaxTimer`, `SpellID`, `comment`) VALUES
(47310, 0, 0, 'Only pain awaits you!', 12, 0, 100, 0, 0, 0, 0, 0, 0, 0, 'Minister Letherio');
DELETE FROM `smart_scripts` WHERE `entryorguid` = 47310 AND `source_type` = 0 AND `id` = 3;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(47310, 0, 3, 0, '', 4, 0, 100, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Minister Letherio - On Aggro - Say Line 0 (MoP)');
