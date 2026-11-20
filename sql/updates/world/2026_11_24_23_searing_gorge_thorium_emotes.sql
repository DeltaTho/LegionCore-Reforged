-- Searing Gorge: the Thorium Point and Iron Summit quest givers gesture on the hand-in pages.
-- Legion's texts already match TDB 12.1 [V, R\tmp\B\texts.py against MoP 6fa903a0]; only the emotes differ. The rows changed here
-- are UWOW's unverified ones (VerifiedBuild 0, every emote 0, 7737's EmoteOnComplete 1 aside). Legion's 4.3.4-sniffed quest_details
-- rows (VerifiedBuild 15595) stay as they are, and so does Mouton's 28514 hand-in (sniffed, VerifiedBuild 19342).
-- Sourced: TDB 12.1.0 quest_offer_reward / quest_request_items (MoP 6fa903a0); 7737 / 13662 as both TDBs (Emote1 5 on the reward
-- page, 1 / 1 on the request page).
-- Replaces: quest_offer_reward emotes 0 of 27976 27977 27980 27981 27986 28028 28030 28032 28035 28099 28515 7737 13662 and
-- quest_request_items emotes 0 of 27977 / 13662 and 7737's EmoteOnIncomplete 0 (all VerifiedBuild 0).
UPDATE `quest_offer_reward` SET `Emote1`=1, `Emote2`=21 WHERE `ID` IN (27976,27977);
UPDATE `quest_offer_reward` SET `Emote1`=1 WHERE `ID` IN (27980,27986,28515);
UPDATE `quest_offer_reward` SET `Emote1`=5, `Emote2`=18 WHERE `ID`=27981;
UPDATE `quest_offer_reward` SET `Emote1`=6 WHERE `ID`=28099;
UPDATE `quest_offer_reward` SET `Emote1`=1, `Emote2`=66 WHERE `ID`=28028;
UPDATE `quest_offer_reward` SET `Emote1`=2 WHERE `ID`=28030;
UPDATE `quest_offer_reward` SET `Emote1`=4, `Emote2`=5, `Emote3`=273, `EmoteDelay3`=2000 WHERE `ID`=28032;
UPDATE `quest_offer_reward` SET `Emote1`=2, `Emote2`=1, `Emote3`=1, `Emote4`=4 WHERE `ID`=28035;
UPDATE `quest_offer_reward` SET `Emote1`=5 WHERE `ID` IN (7737,13662);
UPDATE `quest_request_items` SET `EmoteOnComplete`=1, `EmoteOnIncomplete`=1 WHERE `ID` IN (27977,7737,13662);
