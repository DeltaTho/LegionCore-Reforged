-- Swamp of Sorrows: Hr'nglth the Lost (The Darkest Depths, 27757) speaks every time he is attacked.
--
-- Sourced: "Hear the call... serve him... join ussssssssssss..." on aggro (BroadcastText 46416; wiki quest_27757 Notes "On
-- aggro"; Wowhead comments 2011-02-23 [+6], 2013-08-06 [+8]). Legion has the line as creature_text group 1, which the generic
-- AggressorAI plays for a non-elite on 25 % of pulls only (CombatAI.cpp AggressorAI::EnterCombat). He has no
-- creature_template_spell rows, so SmartAI takes no ability from him. Legion's text row stays (group 1, not MoP's 0).
--
-- Overwrites (Legion value): creature_template 46371 AIName ''. Adds: smart_scripts 46371 id 0 (Legion has none).
-- Idempotent: DELETE + INSERT of that one row.

UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 46371;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 46371 AND `source_type` = 0 AND `id` = 0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(46371, 0, 0, 0, '', 4, 0, 100, 0, 0, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Hr''nglth the Lost - On Aggro - Say Line 1');
