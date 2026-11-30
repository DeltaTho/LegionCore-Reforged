-- Last Rites, First Rites 24861: Chief Hawkwind speaks the eulogy on accept and credits the offering at its end; the Water
-- Pitcher at the grave credits it at once (spell_mulgore_funeral_offering, zone_mulgore.cpp: a new ScriptName, restart needed).
--
-- Legion: Chief Hawkwind 2981 has AIName '' (no ScriptName), so his one smart_scripts row (On Quest 24861 Accept -> Run Script
-- 298100) never loads (CreatureAISelector picks no SmartAI), and actionlist 298100 does not exist. His four eulogy lines sit in
-- creature_text group 3 with MinTimer/MaxTimer (UWOW timer chatter), which the core AIs never play (ReactorAI/AggressorAI::
-- AddClientVisibility return at once). The objective "Offering Placed" (quest_objectives 263191, Mulgore Offering Credit Bunny
-- 38438) has no credit path: nothing calls KilledMonsterCredit(38438), and Funeral Offering 71898 has no spell script. The quest
-- can not be completed in Legion.
-- Sourced: TDB 12.1 = TDB 4.4.2 smart_scripts 2981 id 0 (On Quest 24861 Accept -> Run Script 298100) and 298100 ids 0-4 (say 0
-- at 1 s, say 1 at +6 s, say 2 at +8 s, say 3 at +7 s, then KilledMonsterCredit 38438 to the invoker); creature_text 2981 groups
-- 0-3 = broadcast 38303 38304 38305 38306 in this order, emote talk (1); warcraft.wiki.gg and the Wowhead comment of 2010-11-25
-- quote the eulogy.
-- Ours (MoP, user-tested there): the pitcher credit. A second player accepting within the 22 s restarts the list with
-- himself as invoker (SMART_ACTION_CALL_TIMED_ACTIONLIST -> SmartScript::SetScript9 clears and reloads, SmartScript.cpp
-- ~4507-4518), so the first player loses his only credit; the pitcher (objective "Offering Placed", comments 2010-11-23 [+9]
-- "Simply use the pitcher near the funeral stand") gives every player his own.
-- Replaces Legion's creature_text 2981 rows (four rows, group 3, timer chatter that never plays) with TDB's groups 0-3; Legion's
-- smart_scripts 2981 id 0 is rewritten with the same values (TDB = Legion's row).
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 2981 AND `ScriptName` = '';
DELETE FROM `smart_scripts` WHERE `entryorguid` = 2981 AND `source_type` = 0 AND `id` = 0;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 298100 AND `source_type` = 9;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`,
 `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`,
 `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`,
 `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(2981, 0, 0, 0, 19, 0, 100, 0, 24861, 0, 0, 0, 0, 80, 298100, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Chief Hawkwind - On Quest 24861 Accept - Run Script'),
(298100, 9, 0, 0, 0, 0, 100, 0, 1000, 1000, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Chief Hawkwind - Script - Say Line 0'),
(298100, 9, 1, 0, 0, 0, 100, 0, 6000, 6000, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Chief Hawkwind - Script - Say Line 1'),
(298100, 9, 2, 0, 0, 0, 100, 0, 8000, 8000, 0, 0, 0, 1, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Chief Hawkwind - Script - Say Line 2'),
(298100, 9, 3, 0, 0, 0, 100, 0, 7000, 7000, 0, 0, 0, 1, 3, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Chief Hawkwind - Script - Say Line 3'),
(298100, 9, 4, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 33, 38438, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Chief Hawkwind - Script - Quest Credit Offering Placed');
DELETE FROM `creature_text` WHERE `CreatureID` = 2981;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextID`, `MinTimer`, `MaxTimer`, `SpellID`, `comment`) VALUES
(2981, 0, 0, 'Earth Mother, into your arms we give one of our own. She is Unaya Hawkwind, my mother, and Greatmother to us all; the wisest of our tribe.', 12, 0, 100, 1, 0, 0, 38303, 0, 0, 0, 'Chief Hawkwind - eulogy 1'),
(2981, 1, 0, 'May her spirit fly to you swiftly; may the winds carry her gently, and the grass whisper her name.', 12, 0, 100, 1, 0, 0, 38304, 0, 0, 0, 'Chief Hawkwind - eulogy 2'),
(2981, 2, 0, 'Watch over her as she has watched over us; let her look down on us with joy, through the eternal gaze of An''she and Mu''sha, until we too join her in death.', 12, 0, 100, 1, 0, 0, 38305, 0, 0, 0, 'Chief Hawkwind - eulogy 3'),
(2981, 3, 0, 'For we are all born of you, and shall all return to you.', 12, 0, 100, 1, 0, 0, 38306, 0, 0, 0, 'Chief Hawkwind - eulogy 4');
DELETE FROM `spell_script_names` WHERE `spell_id` = 71898 AND `ScriptName` = 'spell_mulgore_funeral_offering';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES (71898, 'spell_mulgore_funeral_offering');
