-- Arathi Highlands: the Galen's Fall quest givers (Dark Ranger Alina, Galen Trollbane, Deathstalker Maudria, Goutgut, Genavie
-- Callow) talk, salute and bow when they offer, check and reward their quests.
-- Legion has the texts (with their line breaks) but no emotes: quest_details only for 26428, every quest_offer_reward emote 0,
-- and no request emotes on 26031, 26033, 26428.
-- Sourced: TDB 4.4.2 quest_details / quest_offer_reward / quest_request_items, as MoP took them (7bb07d0c, b145b47b). Emotes
-- 1, 2, 5, 15, 66, 113 and 432 exist in the 7.3.5 Emotes DB2. Only emote columns change: no text, so no locale rows.
-- Not touched: 26428's quest_details (Legion's 15,1,1 is the TDB row), 26027/26053 request emotes (Legion already 0,1),
-- 26022/26083 offer emotes (0 in the TDB too), 28572 (no starter in Legion; its offer emotes on MoP were ours).
-- Inserts quest_details for 13 quests that have no row in Legion (the DELETE removes nothing of Legion's); overwrites Legion
-- emote columns that are 0 today. Hammerfall (26084) is handed in to Gor'mul; its emotes are part of this story's port.
DELETE FROM `quest_details` WHERE `ID` IN (26022,26023,26025,26027,26029,26030,26031,26032,26033,26053,26081,26083,26084);
INSERT INTO `quest_details` (`ID`,`Emote1`,`Emote2`,`Emote3`,`Emote4`,`EmoteDelay1`,`EmoteDelay2`,`EmoteDelay3`,`EmoteDelay4`,`VerifiedBuild`) VALUES
(26022,0,1,0,0,0,0,0,0,0),  -- First Blood
(26023,1,1,0,0,0,0,0,0,0),  -- The Forsaken Trollbane
(26025,0,1,0,0,0,0,0,0,0),  -- The Traitor Orc
(26027,1,1,0,0,0,0,0,0,0),  -- Call to Arms
(26029,0,1,0,0,0,0,0,0,0),  -- The Real Threat
(26030,1,1,0,0,0,0,0,0,0),  -- Sigil of Strom
(26031,1,1,0,0,0,0,0,0,0),  -- Sigil of Thoradin
(26032,1,1,0,0,0,0,0,0,0),  -- Sigil of Arathor
(26033,1,1,0,0,0,0,0,0,0),  -- Trol'kalar
(26053,15,1,1,0,0,0,0,0,0), -- Clearing the Highlands
(26081,1,1,0,0,0,0,0,0,0),  -- Alina's Reward
(26083,0,1,0,0,0,0,0,0,0),  -- Hello Lolo
(26084,0,1,0,0,0,0,0,0,0);  -- Hammerfall
UPDATE `quest_offer_reward` SET `Emote1`=1,`Emote2`=0,`Emote3`=0,`Emote4`=0 WHERE `ID` IN (26023,26025,26030,26032,26033,26084);
UPDATE `quest_offer_reward` SET `Emote1`=66,`Emote2`=1,`Emote3`=1,`Emote4`=0 WHERE `ID`=26027;
UPDATE `quest_offer_reward` SET `Emote1`=2,`Emote2`=1,`Emote3`=0,`Emote4`=0 WHERE `ID`=26029;
UPDATE `quest_offer_reward` SET `Emote1`=1,`Emote2`=432,`Emote3`=432,`Emote4`=0 WHERE `ID`=26031;
UPDATE `quest_offer_reward` SET `Emote1`=66,`Emote2`=0,`Emote3`=0,`Emote4`=0 WHERE `ID`=26053;
UPDATE `quest_offer_reward` SET `Emote1`=113,`Emote2`=0,`Emote3`=0,`Emote4`=0 WHERE `ID`=26081;
UPDATE `quest_offer_reward` SET `Emote1`=1,`Emote2`=2,`Emote3`=1,`Emote4`=0 WHERE `ID`=26428;
UPDATE `quest_request_items` SET `EmoteOnComplete`=1,`EmoteOnIncomplete`=1 WHERE `ID` IN (26031,26033);
UPDATE `quest_request_items` SET `EmoteOnComplete`=5,`EmoteOnIncomplete`=5 WHERE `ID`=26428;
