-- The Hinterlands, Revantusk Village: the quest givers gesture in their quest dialogs (offer, incomplete and reward).
-- Legion: no quest_details row for these quests (26225's sniffed row, VerifiedBuild 15595, all 0, is kept and not touched);
-- quest_request_items emotes 0 on 26210, 26212, 26268, 26283 (VerifiedBuild 0); quest_offer_reward Emote1-4 all 0 (VerifiedBuild 0).
-- Legion's incomplete texts (26211, 26223, 26224, 26238, 26240, 26263, 26267: VerifiedBuild 32638, same text and emotes as the
-- TDB) and every text stay as they are: emote columns only, so no locale change.
-- Sourced: TDB 4.4.2 quest_details / quest_request_items / quest_offer_reward emotes (TDB 12.1 has the same reward emotes), as
-- MoP b6a25841 took them. 26430 is in Arathi's 2026_11_18_44; 28574 is left out (no starter in 7.3.5). 26432's offer (Elder
-- Torntusk) is here; its turn-in emote at Primal Torntusk is in 2026_11_19_22 (Jintha'Alor).
-- Overwrites Legion rows: quest_request_items EmoteOnComplete/EmoteOnIncomplete of 26210, 26212, 26268, 26283 (0 -> TDB);
-- quest_offer_reward Emote1-4 of 836, 26210, 26211, 26212, 26223, 26224, 26240, 26267, 26268 (0 -> TDB).
DELETE FROM `quest_details` WHERE `ID` IN (836,26210,26211,26212,26223,26224,26238,26240,26263,26267,26268,26283,26432);
INSERT INTO `quest_details` (`ID`,`Emote1`,`Emote2`,`Emote3`,`Emote4`,`EmoteDelay1`,`EmoteDelay2`,`EmoteDelay3`,`EmoteDelay4`,`VerifiedBuild`) VALUES
(836,0,1,0,0,0,0,0,0,0),
(26210,1,1,1,0,0,0,0,0,0),
(26211,1,1,1,5,0,0,0,0,0),
(26212,0,1,0,0,0,0,0,0,0),
(26223,1,1,5,0,0,0,0,0,0),
(26224,1,1,1,0,0,0,0,0,0),
(26238,0,1,0,0,0,0,0,0,0),
(26240,0,1,0,0,0,0,0,0,0),
(26263,0,1,0,0,0,0,0,0,0),
(26267,1,1,0,0,0,0,0,0,0),
(26268,1,1,0,0,0,0,0,0,0),
(26283,1,1,0,0,0,0,0,0,0),
(26432,0,1,0,0,0,0,0,0,0);
UPDATE `quest_request_items` SET `EmoteOnComplete`=6,`EmoteOnIncomplete`=6 WHERE `ID`=26210;
UPDATE `quest_request_items` SET `EmoteOnComplete`=1,`EmoteOnIncomplete`=1 WHERE `ID` IN (26212,26268,26283);
UPDATE `quest_offer_reward` SET `Emote1`=4,`Emote2`=0,`Emote3`=0,`Emote4`=0 WHERE `ID`=836;
UPDATE `quest_offer_reward` SET `Emote1`=5,`Emote2`=1,`Emote3`=0,`Emote4`=0 WHERE `ID`=26210;
UPDATE `quest_offer_reward` SET `Emote1`=1,`Emote2`=1,`Emote3`=0,`Emote4`=0 WHERE `ID` IN (26211,26212);
UPDATE `quest_offer_reward` SET `Emote1`=66,`Emote2`=0,`Emote3`=0,`Emote4`=0 WHERE `ID`=26223;
UPDATE `quest_offer_reward` SET `Emote1`=1,`Emote2`=0,`Emote3`=0,`Emote4`=0 WHERE `ID` IN (26224,26267,26268);
UPDATE `quest_offer_reward` SET `Emote1`=4,`Emote2`=0,`Emote3`=0,`Emote4`=0 WHERE `ID`=26240;
