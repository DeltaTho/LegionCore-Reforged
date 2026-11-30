-- Mulgore: Ghost Howl (3056) shows "Ghost Howl becomes enraged!" when his Enrage fires at 30% health.
-- Before: Legion's SmartAI 3056 id 2 casts Enrage 8599 at 0-30% but its id 3 (the emote) and the creature_text line were missing
-- (88 other creatures in Legion carry this same line, group 0 type 16, broadcast 10677).
-- Sourced: TDB 12.1 smart_scripts 3056 id 3 (HEALTH_PCT 0-30, no repeat, TALK group 0, self) and creature_text 3056 group 0 "%s becomes enraged!"
-- type 16 broadcast 10677; MoP has both (abilities pass). Legion's TALK is action 1 as in MoP.
DELETE FROM `smart_scripts` WHERE `entryorguid` = 3056 AND `source_type` = 0 AND `id` = 3;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(3056, 0, 3, 0, '', 2, 0, 100, 1, 0, 30, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Ghost Howl - Between 0-30% Health - Say Line 0 (No Repeat)');
DELETE FROM `creature_text` WHERE `CreatureID` = 3056 AND `GroupID` = 0;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextID`, `MinTimer`, `MaxTimer`, `SpellID`, `comment`) VALUES
(3056, 0, 0, '%s becomes enraged!', 16, 0, 100, 0, 0, 0, 10677, 0, 0, 0, 'Ghost Howl - Enrage');
