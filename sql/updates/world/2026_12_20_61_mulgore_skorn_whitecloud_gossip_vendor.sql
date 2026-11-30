-- Mulgore: Skorn Whitecloud (3052, Camp Sungraze) opens his shop again and says "You killed Ghost Howl. You're a stud!" once The Demon
-- Scarred Cloak (770) is rewarded.
-- Before: ScriptName npc_skorn_whitecloud (zone_mulgore.cpp, the old SD2 script) answered every hello itself: it built the quest list and the
-- story option and always sent text 522, so menu 24 had no vendor option (Player::PrepareGossipMenu only builds a vendor entry from a
-- gossip_menu_option row with OptionNpc 1) and his npcflag VENDOR|REPAIR shop (8 npc_vendor rows) could not be opened; text 521 never showed.
-- Sourced: TDB 12.1 and TDB 4.4.2 menu 24: option 0 "Tell me a story, Skorn." -> menu 23, option 1 "Let me browse your goods." (vendor, broadcast
-- 2823), texts 521 / 522 chosen by conditions source 14 on quest 770 rewarded (condition type 8 QUESTREWARDED, same number in Legion), and no
-- condition on the story option (UWOW's script hid it after 770; the TDBs always show it).
-- Legion's own npc_text 521 (broadcast 2470 "You killed Ghost Howl.  You're a stud!"), 522 and 523 are already there; gossip_menu 24 held only 522.
UPDATE `creature_template` SET `ScriptName` = '' WHERE `entry` = 3052 AND `ScriptName` = 'npc_skorn_whitecloud';
DELETE FROM `gossip_menu_option` WHERE `MenuID` = 24 AND `OptionID` = 1;
INSERT INTO `gossip_menu_option` (`MenuID`, `OptionID`, `OptionNpc`, `OptionText`, `OptionBroadcastTextID`, `ActionMenuID`, `ActionPoiID`, `BoxCoded`, `BoxMoney`, `BoxText`, `BoxBroadcastTextID`, `VerifiedBuild`) VALUES
(24, 1, 1, 'Let me browse your goods.', 2823, 0, 0, 0, 0, NULL, 0, 0);
-- French, copied from the same line of Legion's own vendor menu 4324 (the project ships frFR gossip)
DELETE FROM `gossip_menu_option_locale` WHERE `MenuID` = 24 AND `OptionID` = 1;
INSERT INTO `gossip_menu_option_locale` (`MenuID`, `OptionID`, `Locale`, `OptionText`, `BoxText`)
SELECT 24, 1, `Locale`, `OptionText`, `BoxText` FROM `gossip_menu_option_locale` WHERE `MenuID` = 4324 AND `OptionID` = 0 AND `Locale` = 'frFR';
DELETE FROM `gossip_menu` WHERE `MenuID` = 24 AND `TextID` = 521;
INSERT INTO `gossip_menu` (`MenuID`, `TextID`) VALUES (24, 521);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 14 AND `SourceGroup` = 24 AND `SourceEntry` IN (521, 522);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(14, 24, 521, 0, 0, 8, 0, 770, 0, 0, 0, 0, '', 'Skorn Whitecloud - text 521 once The Demon Scarred Cloak is rewarded'),
(14, 24, 522, 0, 0, 8, 0, 770, 0, 0, 1, 0, '', 'Skorn Whitecloud - text 522 until The Demon Scarred Cloak is rewarded');
