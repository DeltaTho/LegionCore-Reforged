-- The Hinterlands, Jintha'Alor and Shadra'Alor (Horde): Primal Torntusk, Eliza Darkgrin, Kotonga, Apothecary Surlis, Darkcleric
-- Marnal and the Deathstalker Lookout talk while they offer their quests, and gesture when they take them back (Torntusk laughs at
-- Death to the Vilebranch, cheers at Ongo'longo's Revenge and waves at The Fall of Jintha'Alor; Eliza works with her hands at All
-- That Skitters; Kotonga laughs at Faces of Evil; Marnal works, laughs and nods at The Shell of Shadra).
-- Legion before: no quest_details rows for these quests, reward emotes 0, and Dark Vessels / The Eye of Shadra had no
-- incomplete emotes. Texts unchanged (Legion's quest_request_items texts already exist for all of them).
-- Sourced: TDB 4.4.2 quest_details, quest_offer_reward and quest_request_items emotes (MoP b6a25841, same values).
-- Kept: Legion's quest_details row of 26382 (all 0, VerifiedBuild 15595, a 4.0.6 sniff); 26432's offer emote is here (its ender
-- Primal Torntusk is in Jintha'Alor), its quest_details row belongs with Elder Torntusk's side (scope A).
-- Overwrites Legion's quest_offer_reward Emote1-4 (all 0, VerifiedBuild 0) of 26306, 26307, 26309, 26310, 26357, 26366, 26367,
-- 26381, 26406, 26418, 26432 and quest_request_items emotes (0, VerifiedBuild 0) of 26309, 26381; inserts 18 quest_details rows.
DELETE FROM `quest_details` WHERE `ID` IN (26306,26307,26308,26309,26310,26357,26363,26366,26367,26368,26369,26381,26384,26387,26406,26418,26419,26558);
INSERT INTO `quest_details` (`ID`,`Emote1`,`Emote2`,`Emote3`,`Emote4`,`EmoteDelay1`,`EmoteDelay2`,`EmoteDelay3`,`EmoteDelay4`,`VerifiedBuild`) VALUES
(26306,25,1,0,0,0,0,0,0,0),
(26307,0,1,0,0,0,0,0,0,0),
(26308,0,1,0,0,0,0,0,0,0),
(26309,1,1,1,1,0,0,0,0,0),
(26310,0,1,0,0,0,0,0,0,0),
(26357,0,1,0,0,0,0,0,0,0),
(26363,0,1,0,0,0,0,0,0,0),
(26366,0,1,0,0,0,0,0,0,0),
(26367,0,1,0,0,0,0,0,0,0),
(26368,1,1,0,0,0,0,0,0,0),
(26369,0,1,0,0,0,0,0,0,0),
(26381,1,1,0,0,0,0,0,0,0),
(26384,0,1,0,0,0,0,0,0,0),
(26387,0,1,0,0,0,0,0,0,0),
(26406,1,1,0,0,0,0,0,0,0),
(26418,0,1,0,0,0,0,0,0,0),
(26419,0,1,0,0,0,0,0,0,0),
(26558,0,1,0,0,0,0,0,0,0);
UPDATE `quest_request_items` SET `EmoteOnComplete`=1,`EmoteOnIncomplete`=1 WHERE `ID`=26309;
UPDATE `quest_request_items` SET `EmoteOnComplete`=6,`EmoteOnIncomplete`=6 WHERE `ID`=26381;
UPDATE `quest_offer_reward` SET `Emote1`=1,`Emote2`=0,`Emote3`=0,`Emote4`=0 WHERE `ID` IN (26306,26366,26381,26406);
UPDATE `quest_offer_reward` SET `Emote1`=11,`Emote2`=0,`Emote3`=0,`Emote4`=0 WHERE `ID` IN (26307,26357);
UPDATE `quest_offer_reward` SET `Emote1`=1,`Emote2`=1,`Emote3`=0,`Emote4`=0 WHERE `ID`=26309;
UPDATE `quest_offer_reward` SET `Emote1`=432,`Emote2`=0,`Emote3`=0,`Emote4`=0 WHERE `ID`=26310;
UPDATE `quest_offer_reward` SET `Emote1`=4,`Emote2`=0,`Emote3`=0,`Emote4`=0 WHERE `ID`=26367;
UPDATE `quest_offer_reward` SET `Emote1`=432,`Emote2`=11,`Emote3`=273,`Emote4`=0 WHERE `ID`=26418;
UPDATE `quest_offer_reward` SET `Emote1`=3,`Emote2`=0,`Emote3`=0,`Emote4`=0 WHERE `ID`=26432;
