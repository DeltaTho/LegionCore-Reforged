-- Eastern Plaguelands, Rayne at the Fungal Vale: the breadcrumb Cenarion Tenacity (27544, Urk Gagbaz at Crown Guard Tower)
-- and Rayne's gossip.
--
-- 1. Order. Sourced: comments 2011-01-01 [+10] and the wiki ("previous: A Strange Historian") have Urk offer 27544 only after
--    A Strange Historian (27386); comments 2011-06-09 [+2], 2011-03-13 and 2014-05-28 [+5] have Rayne give Postponing the
--    Inevitable (27420) without the breadcrumb, and the breadcrumb gone once 27420 is done. Legion had it the other way round:
--    27544 offered from the start, and 27420 locked behind it twice over (27420 PrevQuestID 27544, and 27544 NextQuestID 27420
--    puts 27544 among 27420's previous quests as well). Now 27544 follows 27386 and 27420 needs nothing. "Gone once 27420 is
--    taken or done" needs no condition row in Legion: Player::SatisfyQuestNextChain refuses a quest whose RewardNextQuest
--    (27544 -> 27420, kept) is in the log or rewarded. A 27544 already in the log can still be handed in, and Rayne offers
--    27420 from its reward window.
-- 2. Rayne 16135 had gossip_menu_id 0, so her menu 7104 (text 8358, "Rayne, where should I look for savage fronds?" -> 7152) was
--    never shown, and her conversation was missing. Sourced (both TDBs): 7104 option 0 "Hello, Rayne. What brings the Cenarion
--    Circle to the Plaguelands?" (12015) -> 7123 (npc_text 8385 = broadcast 12016) -> "Are these lands not beyond healing? They
--    look pretty beat up." (12017) -> 7124 (npc_text 8386 = broadcast 12018). The fronds option (Legion's 7104/1) is kept as it is.

UPDATE `quest_template_addon` SET `PrevQuestID` = 27386, `NextQuestID` = 0 WHERE `ID` = 27544;
UPDATE `quest_template_addon` SET `PrevQuestID` = 0 WHERE `ID` = 27420;

UPDATE `creature_template` SET `gossip_menu_id` = 7104 WHERE `entry` = 16135;
-- Her greeting text 8358 had no text in Legion (BroadcastTextID0 0): broadcast 11950 "Hello, $c. Please try not to draw too much
-- attention." as on MoP (mop_world npc_text 8358).
UPDATE `npc_text` SET `BroadcastTextID0` = 11950 WHERE `ID` = 8358 AND `BroadcastTextID0` = 0;

DELETE FROM `npc_text` WHERE `ID` IN (8385, 8386);
INSERT INTO `npc_text` (`ID`, `Probability0`, `BroadcastTextID0`, `VerifiedBuild`) VALUES
(8385, 1, 12016, 0),
(8386, 1, 12018, 0);

DELETE FROM `gossip_menu` WHERE `MenuID` IN (7123, 7124);
INSERT INTO `gossip_menu` (`MenuID`, `TextID`) VALUES
(7123, 8385),
(7124, 8386);

DELETE FROM `gossip_menu_option` WHERE (`MenuID` = 7104 AND `OptionID` = 0) OR `MenuID` = 7123;
INSERT INTO `gossip_menu_option` (`MenuID`, `OptionID`, `OptionNpc`, `OptionText`, `OptionBroadcastTextID`, `ActionMenuID`, `ActionPoiID`, `BoxCoded`, `BoxMoney`, `BoxText`, `BoxBroadcastTextID`, `VerifiedBuild`) VALUES
(7104, 0, 0, 'Hello, Rayne. What brings the Cenarion Circle to the Plaguelands?', 12015, 7123, 0, 0, 0, '', 0, 0),
(7123, 0, 0, 'Are these lands not beyond healing? They look pretty beat up.', 12017, 7124, 0, 0, 0, '', 0, 0);
