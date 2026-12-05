-- Northern Barrens: the Whipshanks greet with their own words.
-- Legion before: Rocco Whipshank 52220 (menu 52220) had no gossip_menu row, so his window showed the default greeting; Balgor
-- Whipshank 52309, captive on Dreadmist Peak, had no menu and no gossip flag (a bare quest window); Nagala Whipshank 52207 (menu
-- 12754) always showed her supply-route text 17901, also while Mor'shan Caravan Delivery (29111) waited for her ride; the npc_text
-- rows 17889 / 17898 / 17900 did not exist; the two ride options had no BroadcastText.
-- Now (sourced: the wiki's gossip of 29109 / 29110 / 29111 and their BroadcastTexts, as MoP cf43f632c):
--   * Rocco: "$n, glad to see you're still in one piece! I saw a rocket fly by earlier..." (npc_text 17889, BroadcastText 50941);
--   * Balgor at the peak: "They're planning to sacrifice me! ..." (npc_text 17898, BroadcastText 50993) under menu 12751, the
--     menu id MoP gives him (the TDBs have npcflag 3 but no menu row for him), with the gossip flag added (npcflag 3, MoP and TDB);
--   * Nagala: "I can hear the howls of the Burning Blade as we speak..." (npc_text 17900, BroadcastText 51216) while 29111 is in
--     the log and incomplete, her supply-route text 17901 otherwise (ours: the text window; Player::GetGossipTextId keeps the last
--     matching row, so the two rows exclude each other);
--   * "I'm ready. Let's go!" and "I'm ready to ride." carry BroadcastText 50940 / 50996 (frFR comes from broadcast_text_locale).
-- Overwrites Legion's creature_template 52309 gossip_menu_id 0 -> 12751 and npcflag 2 -> 3, gossip_menu_option 52220/0 and 12754/0
-- OptionBroadcastTextID 0 -> 50940 / 50996. Adds npc_text 17889, 17898, 17900, gossip_menu rows and two source-14 conditions.
-- Keeps npc_text 17901 and Nagala's menu row 12754/17901.
DELETE FROM `npc_text` WHERE `ID` IN (17889,17898,17900);
INSERT INTO `npc_text` (`ID`,`Probability0`,`Probability1`,`Probability2`,`Probability3`,`Probability4`,`Probability5`,`Probability6`,`Probability7`,`BroadcastTextID0`,`BroadcastTextID1`,`BroadcastTextID2`,`BroadcastTextID3`,`BroadcastTextID4`,`BroadcastTextID5`,`BroadcastTextID6`,`BroadcastTextID7`,`VerifiedBuild`) VALUES
(17889,1,0,0,0,0,0,0,0,50941,0,0,0,0,0,0,0,0),
(17898,1,0,0,0,0,0,0,0,50993,0,0,0,0,0,0,0,0),
(17900,1,0,0,0,0,0,0,0,51216,0,0,0,0,0,0,0,0);

DELETE FROM `gossip_menu` WHERE (`MenuID`=52220 AND `TextID`=17889) OR (`MenuID`=12751 AND `TextID`=17898) OR (`MenuID`=12754 AND `TextID`=17900);
INSERT INTO `gossip_menu` (`MenuID`,`TextID`) VALUES
(52220,17889),
(12751,17898),
(12754,17900);

UPDATE `creature_template` SET `gossip_menu_id`=12751, `npcflag`=3 WHERE `entry`=52309;

UPDATE `gossip_menu_option` SET `OptionBroadcastTextID`=50940 WHERE `MenuID`=52220 AND `OptionID`=0;
UPDATE `gossip_menu_option` SET `OptionBroadcastTextID`=50996 WHERE `MenuID`=12754 AND `OptionID`=0;

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=14 AND `SourceGroup`=12754 AND `SourceEntry` IN (17900,17901);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(14,12754,17900,0,0,9,0,29111,0,0,0,0,'','Nagala Whipshank: ride text while Mor''shan Caravan Delivery is incomplete in the log'),
(14,12754,17901,0,0,9,0,29111,0,0,1,0,'','Nagala Whipshank: supply-route text otherwise');
