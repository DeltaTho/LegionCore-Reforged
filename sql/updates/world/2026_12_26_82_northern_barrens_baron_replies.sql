-- Northern Barrens, The Baron's Demands (14046): Baron Longshore's gossip in the stockade south of Ratchet.
-- What the player sees: the Baron greets by quest state - "What're ye starin' at, <race>? Come ta torment the condemned?"
-- (14623) before, "<The Baron lifts his manacles.> Come on then, <class>. Do ye trust me?" (14624) while The Baron's Demands is
-- in the log, "Well? Don't ye have heads ta roll an' treasure ta dig up?" (14625) once it is complete or rewarded.
-- "Never, you two-timing dog!" opens his reply "Suit yerself, mate. Me an' the treasure can both be buried." and the quest
-- goes on; breaking the manacles gives the credit and "Har! Pleasure doin' business with ye, <name>." as before.
-- Sourced (both TDBs): option 0 -> menu 10568 with BT 35054 (also Wowhead 14046 comment 2010-12-01 [+37]), option 1's BT
-- 35051, the freed line's BT 35052 with emote 11 and sound 6923 (creature_text 3467/0). The greetings' BT 35048 / 35049 / 35053.
-- Ours (as MoP's 2026_11_29_43): npc_text 14626 for the reply (free; TDB's 530005 is its own custom id), the greeting
-- conditions (Legion's menu had none, and the last text whose conditions hold is shown, Player::GetGossipTextId, so 14625
-- "heads ta roll" showed in every state).
-- Removes Legion's smart_scripts 3467 id 0 (close gossip on "Never", so no reply showed); overwrites creature_text 3467/0
-- (BT 0, emote 0, no sound, a backtick for the apostrophe) and option 1's text and BT 0. Keeps Legion's ids 1-4 (the freed
-- line, kill credit 34769, event credit 14046, close) and the options' QUESTTAKEN 14046 conditions. The frFR rows are in
-- the locale tables, keyed apart and untouched here: creature_text_locale 3467/0/0 (the freed line) and
-- gossip_menu_option_locale 10567/0-1 (the option texts; option 1's frFR text stays as Legion had it).

-- "Never" opens the reply
UPDATE `gossip_menu_option` SET `ActionMenuID` = 10568 WHERE `MenuID` = 10567 AND `OptionID` = 0;
UPDATE `gossip_menu_option` SET `OptionText` = '<Break Longshore''s manacles and free him.>', `OptionBroadcastTextID` = 35051 WHERE `MenuID` = 10567 AND `OptionID` = 1;
DELETE FROM `npc_text` WHERE `ID` = 14626;
INSERT INTO `npc_text` (`ID`, `Probability0`, `Probability1`, `Probability2`, `Probability3`, `Probability4`, `Probability5`, `Probability6`, `Probability7`, `BroadcastTextID0`, `BroadcastTextID1`, `BroadcastTextID2`, `BroadcastTextID3`, `BroadcastTextID4`, `BroadcastTextID5`, `BroadcastTextID6`, `BroadcastTextID7`, `VerifiedBuild`) VALUES
(14626, 1, 0, 0, 0, 0, 0, 0, 0, 35054, 0, 0, 0, 0, 0, 0, 0, 0);
DELETE FROM `gossip_menu` WHERE `MenuID` = 10568;
INSERT INTO `gossip_menu` (`MenuID`, `TextID`) VALUES (10568, 14626);
DELETE FROM `smart_scripts` WHERE `entryorguid` = 3467 AND `source_type` = 0 AND `id` = 0 AND `event_type` = 62 AND `action_type` = 72;

-- Greeting by quest state (14623 stays the unconditioned default)
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 14 AND `SourceGroup` = 10567 AND `SourceEntry` IN (14623, 14624, 14625);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(14, 10567, 14624, 0, 0, 9, 0, 14046, 0, 0, 0, 0, '', 'Baron Longshore - "Do ye trust me?" while The Baron''s Demands is in progress'),
(14, 10567, 14625, 0, 0, 28, 0, 14046, 0, 0, 0, 0, '', 'Baron Longshore - "heads ta roll" once The Baron''s Demands is complete'),
(14, 10567, 14625, 0, 1, 8, 0, 14046, 0, 0, 0, 0, '', 'Baron Longshore - "heads ta roll" once The Baron''s Demands is rewarded');

-- The freed line with its broadcast text, emote and sound
DELETE FROM `creature_text` WHERE `CreatureID` = 3467 AND `GroupID` = 0;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextID`, `MinTimer`, `MaxTimer`, `SpellID`, `comment`) VALUES
(3467, 0, 0, 'Har! Pleasure doin'' business with ye, $n.', 12, 0, 100, 11, 0, 6923, 35052, 0, 0, 0, 'Baron Longshore - freed (The Baron''s Demands)');
