-- Northern Barrens: Kreenig Snarlsnout yells "Come and face me! *snort* I can smell your <race> stench from here." when a
-- hostile player comes within 40 yd in his sight, at most every two minutes.
-- Sourced: Wowhead 2012-02-22 [+4]; BroadcastText 44319 (yell, frFR in hotfixes). Ours: the trigger (TDB 12.1 fires it on
-- data 1 1 from a setter nobody knows), as MoP.
-- Kreenig had AIName '', no SmartAI rows, no creature_template_spell and no texts, so switching SmartAI on removes nothing.
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 3438 AND `AIName` = '' AND `ScriptName` = '';

DELETE FROM `creature_text` WHERE `CreatureID` = 3438 AND `GroupID` = 0;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextID`, `MinTimer`, `MaxTimer`, `SpellID`, `comment`) VALUES
(3438, 0, 0, 'Come and face me! *snort* I can smell your $r stench from here.', 14, 0, 100, 0, 0, 0, 44319, 0, 0, 0, 'Kreenig Snarlsnout - hostile player in sight');

DELETE FROM `smart_scripts` WHERE `entryorguid` = 3438 AND `source_type` = 0 AND `id` = 0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(3438, 0, 0, 0, '', 10, 0, 100, 0, 0, 40, 120000, 120000, 0, 1, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Kreenig Snarlsnout - OOC LOS hostile player 40 yd - Yell Line 0');

-- Legion's OOC_LOS has no player-only parameter: the invoker must be a player (CONDITION_TYPE_MASK 32, TYPEMASK_PLAYER 0x10).
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 22 AND `SourceGroup` = 1 AND `SourceEntry` = 3438 AND `SourceId` = 0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(22, 1, 3438, 0, 0, 32, 0, 16, 0, 0, 0, 0, '', 'Kreenig Snarlsnout - yell only for players');
