-- Hillsbrad Foothills, Eastpoint Tower and Durnholde: the quest givers emote on the quest and reward windows.
-- Sourced: TDB 4.4.2 quest_details and quest_offer_reward (TDB 12.1.0 has the same offer rows). Legion had no quest_details rows
-- for these nine quests and every offer emote at 0. Extinction 28634's request text and emote are already Legion's: not touched.
DELETE FROM `quest_details` WHERE `ID` IN (28620,28634,28635,28636,28643,28644,28645,28646,28647);
INSERT INTO `quest_details` (`ID`,`Emote1`,`Emote2`,`Emote3`,`Emote4`,`EmoteDelay1`,`EmoteDelay2`,`EmoteDelay3`,`EmoteDelay4`,`VerifiedBuild`) VALUES
(28620,1,1,1,0,0,0,0,0,0),(28634,1,1,273,5,0,0,0,0,0),(28635,1,1,6,0,0,0,0,0,0),(28636,1,1,1,273,0,0,0,0,0),(28643,1,1,0,0,0,0,0,0,0),
(28644,1,1,0,0,0,0,0,0,0),(28645,0,1,0,0,0,0,0,0,0),(28646,0,1,0,0,0,0,0,0,0),(28647,0,1,0,0,0,0,0,0,0);
UPDATE `quest_offer_reward` SET `Emote1`=6,`Emote2`=25,`Emote3`=1 WHERE `ID`=28620;
UPDATE `quest_offer_reward` SET `Emote1`=1,`Emote2`=1 WHERE `ID`=28634;
UPDATE `quest_offer_reward` SET `Emote1`=6,`Emote2`=1 WHERE `ID`=28635;
UPDATE `quest_offer_reward` SET `Emote1`=1,`Emote2`=1,`Emote3`=273 WHERE `ID`=28636;
UPDATE `quest_offer_reward` SET `Emote1`=1,`Emote2`=4 WHERE `ID`=28647;
