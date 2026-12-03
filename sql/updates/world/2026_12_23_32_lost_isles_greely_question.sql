-- The Lost Isles, Lost Peak (24946 Rockin' Powder): Assistant Greely's question about the rocket boots.
--
-- What the player sees: at Lost Peak, Greely greets with "I definitely did NOT sign up for this! Pygmies, zombies..."
-- (npc_text 15419; also her text at the volcano camp and later spots, everywhere but the town) and offers "Greely, why do the Super Booster Rocket Boots only work on the zombies?" (BroadcastText
-- 38722), which opens her rant (menu 11088, npc_text 15428, BroadcastText 38723).
-- Sourced: TDB 12.1 / 4.4.2 gossip_menu_option 11082/0 -> 11088, gossip_menu 11082/15419; comment npc 38124 2010-12-11
-- [+21] quotes the option and the rant for the Lost Peak Greely.
-- Legion: Greely 38124 opens menu 10966 (npc_text 15244, the Town-In-A-Box text; = TDB 12.1 creature_template_gossip,
-- one menu per entry for her five copies). Menu 11082 exists with the option but nobody opens it, and its option has
-- ActionMenuID 0. Ours: keep 10966; its Town-In-A-Box text 15244 stays in the town (area 4870, spawn 240795) only: the
-- comment npc 38124 2014-08-27 ties it to "when you first see her after opening the Town-In-A-Box", and TDB 12.1 gives
-- menu 10966/15244 to the town Greely and 11082/15419 to the Lost Peak one (L6a H-7). Her four other spawns (4899 Lost
-- Peak, 4924, 4951, 4954) get 15419. The question is limited to Lost Peak (area 4899) and to the window from Up the
-- Volcano rewarded until Rocket Boot Boost is rewarded (as MoP); 11082's own option gets its sourced ActionMenuID.
-- Player::GetGossipTextId keeps the last gossip_menu row whose conditions pass; the two text rows exclude each other.
UPDATE `gossip_menu_option` SET `ActionMenuID` = 11088 WHERE `MenuID` = 11082 AND `OptionID` = 0 AND `ActionMenuID` = 0;
DELETE FROM `gossip_menu` WHERE `MenuID` = 10966 AND `TextID` = 15419;
INSERT INTO `gossip_menu` (`MenuID`, `TextID`) VALUES (10966, 15419);
DELETE FROM `gossip_menu_option` WHERE `MenuID` = 10966 AND `OptionID` = 0;
INSERT INTO `gossip_menu_option` (`MenuID`, `OptionID`, `OptionNpc`, `OptionText`, `OptionBroadcastTextID`, `ActionMenuID`, `ActionPoiID`, `BoxCoded`, `BoxMoney`, `BoxText`, `BoxBroadcastTextID`, `VerifiedBuild`) VALUES
(10966, 0, 0, 'Greely, why do the Super Booster Rocket Boots only work on the zombies?', 38722, 11088, 0, 0, 0, '', 0, 0);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 14 AND `SourceGroup` = 10966 AND `SourceEntry` IN (15244, 15419);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 15 AND `SourceGroup` = 10966 AND `SourceEntry` = 0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(14, 10966, 15244, 0, 0, 23, 0, 4870, 0, 0, 0, 0, '', 'Assistant Greely: Town-In-A-Box text in the town'),
(14, 10966, 15419, 0, 0, 23, 0, 4870, 0, 0, 1, 0, '', 'Assistant Greely: Lost Peak text outside the town'),
(15, 10966, 0, 0, 0, 23, 0, 4899, 0, 0, 0, 0, '', 'Greely boots question: at Lost Peak'),
(15, 10966, 0, 0, 0, 8, 0, 24940, 0, 0, 0, 0, '', 'Greely boots question: after Up the Volcano'),
(15, 10966, 0, 0, 0, 8, 0, 24952, 0, 0, 1, 0, '', 'Greely boots question: until Rocket Boot Boost is rewarded');
