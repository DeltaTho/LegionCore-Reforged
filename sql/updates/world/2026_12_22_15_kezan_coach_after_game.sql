-- Kezan (KA2, MoP ledger 86): after the game the Coach greets with the "bad feeling" line; hand-in emotes of
-- Coach Crosscheck (24567 Report for Tryouts, ender 37106) and Sassy (24520 Give Sassy the News, ender 34668).
--
-- Legion: Coach Crosscheck's menu 10884 has only text 15121 (BroadcastText 36979, the game-time line), also after
-- Deathwing; npc_text 17551 does not exist. quest_offer_reward 24567 / 24520 have no emotes.
-- Sourced: TDB 4.4.2 and 12.1.0 gossip_menu 10884 = 15121 + 17551, 17551 = BroadcastText 49190 ("I got a very bad feeling
-- about this, $n ... the Trade Prince's Town-In-A-Box"), conditioned on the game being won (MoP: 24503 or 28414 rewarded;
-- Legion's chain only reaches 24503, 28414 kept for completeness); TDB quest_offer_reward 24567 Emote1 5, 24520 Emote1 5 /
-- Emote2 273, EmoteDelay2 1000. Player::GetGossipTextId keeps the last text of the menu whose conditions hold.
DELETE FROM `npc_text` WHERE `ID` = 17551;
INSERT INTO `npc_text` (`ID`, `Probability0`, `Probability1`, `Probability2`, `Probability3`, `Probability4`, `Probability5`, `Probability6`, `Probability7`, `BroadcastTextID0`, `BroadcastTextID1`, `BroadcastTextID2`, `BroadcastTextID3`, `BroadcastTextID4`, `BroadcastTextID5`, `BroadcastTextID6`, `BroadcastTextID7`, `VerifiedBuild`) VALUES
(17551, 1, 0, 0, 0, 0, 0, 0, 0, 49190, 0, 0, 0, 0, 0, 0, 0, 0);
DELETE FROM `gossip_menu` WHERE `MenuID` = 10884 AND `TextID` = 17551;
INSERT INTO `gossip_menu` (`MenuID`, `TextID`) VALUES (10884, 17551);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 14 AND `SourceGroup` = 10884 AND `SourceEntry` = 17551;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(14, 10884, 17551, 0, 0, 8, 0, 24503, 0, 0, 0, 0, '', 'Coach Crosscheck: after the game (Fourth and Goal 24503 rewarded)'),
(14, 10884, 17551, 0, 1, 8, 0, 28414, 0, 0, 0, 0, '', 'Coach Crosscheck: after the game (Fourth and Goal 28414 rewarded)');
UPDATE `quest_offer_reward` SET `Emote1` = 5 WHERE `ID` = 24567;
UPDATE `quest_offer_reward` SET `Emote1` = 5, `Emote2` = 273, `EmoteDelay2` = 1000 WHERE `ID` = 24520;
