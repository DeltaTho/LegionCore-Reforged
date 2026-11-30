-- Badlands: the Barricade 2749 (2 spawns) and the Enthralled Siren 46366 (6 spawns) had no SmartAI in Legion; MoP gives each one
-- row set. Event 2 HEALTH_PCT, action 11 CAST, action 25 FLEE_FOR_ASSIST, action 1 TALK and target 1 SELF have the same names and
-- numbers in both cores' SmartScriptMgr.h. Lock Down 9576 exists in 7.3.5 (immobilise, +30% physical damage, unchanged).
-- Neither entry has a ScriptName, a creature_template_spell row, or any other smart_scripts row (checked 2026-11-30).
-- 2749: casts Lock Down on itself once, between 5 and 30 % health (not repeatable).
-- 46366: at 15 % health it flees and says its flee line (creature_text 0, "%s attempts to run away in fear!", broadcast text 1150,
--        the standard flee emote; Legion had no creature_text for it).
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` IN (2749, 46366) AND `ScriptName` = '';
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (2749, 46366) AND `source_type` = 0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(2749, 0, 0, 0, '', 2, 0, 100, 1, 5, 30, 0, 0, 0, 11, 9576, 32, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Barricade - Between 5-30% Health - Cast ''Lock Down'' (No Repeat)'),
(46366, 0, 0, 0, '', 2, 0, 100, 1, 0, 15, 0, 0, 0, 25, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Enthralled Siren - Between 0-15% Health - Flee For Assist (No Repeat)'),
(46366, 0, 1, 0, '', 2, 0, 100, 1, 0, 15, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Enthralled Siren - Between 0-15% Health - Say Text (No Repeat)');
DELETE FROM `creature_text` WHERE `CreatureID` = 46366 AND `GroupID` = 0;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextID`, `MinTimer`, `MaxTimer`, `SpellID`, `comment`) VALUES
(46366, 0, 0, '%s attempts to run away in fear!', 16, 0, 100, 0, 0, 0, 1150, 0, 0, 0, 'Enthralled Siren - Combat Flee');
