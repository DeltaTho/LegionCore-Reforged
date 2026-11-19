-- Eastern Plaguelands, Traveling Companions (27381) at Crown Guard Tower: the conversations the quest is made of.
--
-- The wiki ("Conversation with ...") lists five people asked "Are you interested in joining our caravan? We're headed to Light's
-- Hope Chapel." (broadcast 45662): Argus Highbeacon says yes on a condition, the other four decline.
--
-- 1. Argus Highbeacon 45451 talked through a menu of UWOW's own, 45451 (no greeting text, the question without its broadcast
--    text): the credit came, the window closed, his answer never showed, and since his menu had no vendor option this armour
--    vendor (npcflag 4227, six npc_vendor rows) could neither sell nor repair. His sniffed menu 12034 (texts 16864 "Yes,
--    traveler?" / 16963, option 2 "Could you repair my gear, Argus?") was in the data, unused.
--    Now (sourced, both TDBs): Argus uses 12034; option 0 the question -> 12030 (npc_text 16862 = broadcast 45663 "Well, I am
--    headed in that direction ... help me clear the roads, and yes, I'll join your group."), shown while 27381 is in the log
--    and incomplete (as Legion's own condition on the old option). The SmartAI credit row now listens to 12034 option 0 and the
--    linked close-gossip row goes: Player::OnGossipSelect then sends 12030 after the credit (NPCHandler.cpp
--    HandleGossipSelectOption). Replaced Legion rows: gossip_menu_option 45451/0 and its frFR locale row, conditions 15/45451/0,
--    smart_scripts 45451 ids 0-1 (credit kept, re-keyed; close gossip dropped). Option 2 (repair) is kept as Legion has it.
-- 2. Urk Gagbaz 45500 (menu 12033): "Ugh! No, I could never. Afraid of horses." (broadcast 45666). Sourced: both TDBs, 12033/0
--    -> 12028 -> npc_text 16860; all missing in Legion.
-- 3. Carlin Redpath 11063 (menu 3864): option 2 -> 12026 (npc_text 16858 = broadcast 45665 "I've spent far too long in that
--    town ..."; menu 12026 is in Legion). Sourced: both TDBs. Carlin's SmartAI answers option 0 only (the Annals).
-- 4. Chromie 10667 (menu 2911): "No thanks! Maybe sometime in the future. Or the past. Not today." (broadcast 45667). Sourced:
--    both TDBs, 2911/0 -> 12027 -> npc_text 16859.
-- 5. Janice Myers 44232 (flight master, menu 12032): broadcast 45668 "I'm sorry, I can't. I've been tasked to watch this
--    hippogryph post ...". Sourced: the wiki's conversation and the broadcast text. Neither TDB has her option, menu or text.
--    Ours: option 0 (her flight option is 1), menu 12029 / npc_text 16861: the gap in the retail id run of this quest's answers.
--    The four refusals show only while 27381 is in the log and incomplete (ours, as Argus' option).
-- 6. Argus' greeting: 12034 has two sniffed texts, neither conditioned, so "It's good to have traveling companions" (16963)
--    always showed. Ours (MoP's fix): "Yes, traveler?" until Rough Roads 27382 (after which he agrees to come) is rewarded.

-- 1. Argus
UPDATE `creature_template` SET `gossip_menu_id` = 12034 WHERE `entry` = 45451;

DELETE FROM `gossip_menu_option` WHERE (`MenuID` = 12034 AND `OptionID` = 0) OR (`MenuID` = 45451 AND `OptionID` = 0);
DELETE FROM `gossip_menu_option_locale` WHERE `MenuID` = 45451 AND `OptionID` = 0;
INSERT INTO `gossip_menu_option` (`MenuID`, `OptionID`, `OptionNpc`, `OptionText`, `OptionBroadcastTextID`, `ActionMenuID`, `ActionPoiID`, `BoxCoded`, `BoxMoney`, `BoxText`, `BoxBroadcastTextID`, `VerifiedBuild`) VALUES
(12034, 0, 0, 'Are you interested in joining our caravan?  We''re headed to Light''s Hope Chapel.', 45662, 12030, 0, 0, 0, '', 0, 0);

DELETE FROM `smart_scripts` WHERE `entryorguid` = 45451 AND `source_type` = 0 AND `id` IN (0, 1);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(45451, 0, 0, 0, '', 62, 0, 100, 0, 12034, 0, 0, 0, 0, 33, 45501, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Argus Highbeacon - On Gossip Option 0 Selected - Quest Credit Traveling Companions (answer menu 12030 follows)');
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 45451;

-- 2. Urk
DELETE FROM `npc_text` WHERE `ID` = 16860;
INSERT INTO `npc_text` (`ID`, `Probability0`, `BroadcastTextID0`, `VerifiedBuild`) VALUES (16860, 1, 45666, 0);
DELETE FROM `gossip_menu` WHERE `MenuID` = 12028;
INSERT INTO `gossip_menu` (`MenuID`, `TextID`) VALUES (12028, 16860);
DELETE FROM `gossip_menu_option` WHERE `MenuID` = 12033 AND `OptionID` = 0;
INSERT INTO `gossip_menu_option` (`MenuID`, `OptionID`, `OptionNpc`, `OptionText`, `OptionBroadcastTextID`, `ActionMenuID`, `ActionPoiID`, `BoxCoded`, `BoxMoney`, `BoxText`, `BoxBroadcastTextID`, `VerifiedBuild`) VALUES
(12033, 0, 0, 'Are you interested in joining our caravan?  We''re headed to Light''s Hope Chapel.', 45662, 12028, 0, 0, 0, '', 0, 0);

-- 3. Carlin
DELETE FROM `gossip_menu_option` WHERE `MenuID` = 3864 AND `OptionID` = 2;
INSERT INTO `gossip_menu_option` (`MenuID`, `OptionID`, `OptionNpc`, `OptionText`, `OptionBroadcastTextID`, `ActionMenuID`, `ActionPoiID`, `BoxCoded`, `BoxMoney`, `BoxText`, `BoxBroadcastTextID`, `VerifiedBuild`) VALUES
(3864, 2, 0, 'Are you interested in joining our caravan?  We''re headed to Light''s Hope Chapel.', 45662, 12026, 0, 0, 0, '', 0, 0);

-- 4. Chromie
DELETE FROM `npc_text` WHERE `ID` = 16859;
INSERT INTO `npc_text` (`ID`, `Probability0`, `BroadcastTextID0`, `VerifiedBuild`) VALUES (16859, 1, 45667, 0);
DELETE FROM `gossip_menu` WHERE `MenuID` = 12027;
INSERT INTO `gossip_menu` (`MenuID`, `TextID`) VALUES (12027, 16859);
DELETE FROM `gossip_menu_option` WHERE `MenuID` = 2911 AND `OptionID` = 0;
INSERT INTO `gossip_menu_option` (`MenuID`, `OptionID`, `OptionNpc`, `OptionText`, `OptionBroadcastTextID`, `ActionMenuID`, `ActionPoiID`, `BoxCoded`, `BoxMoney`, `BoxText`, `BoxBroadcastTextID`, `VerifiedBuild`) VALUES
(2911, 0, 0, 'Are you interested in joining our caravan?  We''re headed to Light''s Hope Chapel.', 45662, 12027, 0, 0, 0, '', 0, 0);

-- 5. Janice
DELETE FROM `npc_text` WHERE `ID` = 16861;
INSERT INTO `npc_text` (`ID`, `Probability0`, `BroadcastTextID0`, `VerifiedBuild`) VALUES (16861, 1, 45668, 0);
DELETE FROM `gossip_menu` WHERE `MenuID` = 12029;
INSERT INTO `gossip_menu` (`MenuID`, `TextID`) VALUES (12029, 16861);
DELETE FROM `gossip_menu_option` WHERE `MenuID` = 12032 AND `OptionID` = 0;
INSERT INTO `gossip_menu_option` (`MenuID`, `OptionID`, `OptionNpc`, `OptionText`, `OptionBroadcastTextID`, `ActionMenuID`, `ActionPoiID`, `BoxCoded`, `BoxMoney`, `BoxText`, `BoxBroadcastTextID`, `VerifiedBuild`) VALUES
(12032, 0, 0, 'Are you interested in joining our caravan?  We''re headed to Light''s Hope Chapel.', 45662, 12029, 0, 0, 0, '', 0, 0);

-- Options only while Traveling Companions is in the log, incomplete (Argus' and the four refusals); UWOW's 45451 condition goes
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 15 AND ((`SourceGroup` = 45451 AND `SourceEntry` = 0) OR (`SourceGroup` = 12034 AND `SourceEntry` = 0) OR (`SourceGroup` = 12033 AND `SourceEntry` = 0) OR (`SourceGroup` = 3864 AND `SourceEntry` = 2) OR (`SourceGroup` = 2911 AND `SourceEntry` = 0) OR (`SourceGroup` = 12032 AND `SourceEntry` = 0));
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(15, 12034, 0, 0, 0, 9, 0, 27381, 0, 0, 0, 0, '', 'Argus Highbeacon - caravan question while Traveling Companions is in the log'),
(15, 12033, 0, 0, 0, 9, 0, 27381, 0, 0, 0, 0, '', 'Urk Gagbaz - caravan question while Traveling Companions is in the log'),
(15, 3864, 2, 0, 0, 9, 0, 27381, 0, 0, 0, 0, '', 'Carlin Redpath - caravan question while Traveling Companions is in the log'),
(15, 2911, 0, 0, 0, 9, 0, 27381, 0, 0, 0, 0, '', 'Chromie - caravan question while Traveling Companions is in the log'),
(15, 12032, 0, 0, 0, 9, 0, 27381, 0, 0, 0, 0, '', 'Janice Myers - caravan question while Traveling Companions is in the log');

-- 6. Argus' greeting by quest state
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 14 AND `SourceGroup` = 12034 AND `SourceEntry` IN (16864, 16963);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(14, 12034, 16864, 0, 0, 8, 0, 27382, 0, 0, 1, 0, '', 'Argus Highbeacon - "Yes, traveler?" until Rough Roads is rewarded'),
(14, 12034, 16963, 0, 0, 8, 0, 27382, 0, 0, 0, 0, '', 'Argus Highbeacon - "It''s good to have traveling companions" once Rough Roads is rewarded');
