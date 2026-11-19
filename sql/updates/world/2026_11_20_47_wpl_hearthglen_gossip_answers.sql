-- Western Plaguelands: the Hearthglen NPCs of The Good People of Hearthglen (27153) answer the question, and the Hearthglen NPCs
-- greet with their own words.
-- Before (Legion):
--  * Morris Vant 45148, Outfitter Mendelev 45149, Bree Ironstock 45150, High Cleric Alphus 45151, Magus Bisp 45152 and the
--    Hearthglen Trainees 45162 use UWOW's menus 45148-45152 / 45162, which have options but no gossip_menu text row: each opened
--    on the default greeting. The 27153 options pointed at menus 44100-44103, which do not exist, and the SmartAI closed the
--    window (id 1 CLOSE_GOSSIP) on the same click: the answer was never shown (the credit was given).
-- Sourced: the sniffed menus 11934-11943 already in Legion (gossip_menu -> npc_text 16754-16763 = BroadcastText 45287-45303);
-- TDB 12.1.0 and 4.4.2 point option 0 of 11934/11936/11938/11940 at 11935/11937/11939/11941 (11934 Vant, 11936 Mendelev, 11938
-- Bree, 11940 Alphus, 11942 Bisp, 11943 the Trainees: TDB 4.4.2 gossip_menu_option texts).
-- Ours: UWOW's menu ids and options (their option texts, conditions and the SmartAI events keyed on them) stay; the menus get
-- the sniffed greeting texts, the four answer options get the sniffed answer menus, and the close-gossip rows go
-- (SmartAI::sGossipSelect runs first, then Player::OnGossipSelect sends ActionMenuID: NPCHandler.cpp HandleGossipSelectOption).
-- The answer menus have no options, so the credit (SmartAI id 0, condition 15: 27153 taken) is not given twice.
-- Legion rows replaced: gossip_menu_option 45148-45151 option 0 ActionMenuID (44101/44100/44102/44103 -> 11935/11937/11939/
-- 11941); smart_scripts 45148-45151 id 1 (close gossip) removed and id 0 link 1 -> 0.
-- Ported-From: MoP 5.4.8 f024af91 "DB/Gossip: Show the Hearthglen NPCs' answers in The Good People of Hearthglen"
UPDATE `gossip_menu_option` SET `ActionMenuID`=11935 WHERE `MenuID`=45148 AND `OptionID`=0;
UPDATE `gossip_menu_option` SET `ActionMenuID`=11937 WHERE `MenuID`=45149 AND `OptionID`=0;
UPDATE `gossip_menu_option` SET `ActionMenuID`=11939 WHERE `MenuID`=45150 AND `OptionID`=0;
UPDATE `gossip_menu_option` SET `ActionMenuID`=11941 WHERE `MenuID`=45151 AND `OptionID`=0;
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (45148,45149,45150,45151) AND `source_type`=0 AND `id`=1;
UPDATE `smart_scripts` SET `link`=0 WHERE `entryorguid` IN (45148,45149,45150,45151) AND `source_type`=0 AND `id`=0;
DELETE FROM `gossip_menu` WHERE `MenuID` IN (45148,45149,45150,45151,45152,45162);
INSERT INTO `gossip_menu` (`MenuID`,`TextID`) VALUES
(45148,16754),(45149,16756),(45150,16758),(45151,16760),(45152,16762),(45162,16763);
