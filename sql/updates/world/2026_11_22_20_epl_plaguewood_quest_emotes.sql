-- Eastern Plaguelands, the Plaguewood and the finale (27525, 27526, 27527, 27528, 27529, 27530, 27539, 27551): the quest givers
-- bow, talk, point or salute when the reward window opens.
--
-- Legion before: Emote1-3 = 0 on all eight quest_offer_reward rows (VerifiedBuild 0, not sniffed).
-- Sourced: TDB 4.4.2 quest_offer_reward Emote1-3 (as MoP 75a96ef4).
-- Not ported: MoP's DELETE + INSERT of quest_request_items 27525/27528/27529/27530. Legion already has the same four progress texts
--   (sniffed, VerifiedBuild 32722; 27529's EmoteOnIncomplete 5 too) and two more (27539, 27551) MoP lacks.
-- Overwrites quest_offer_reward Emote1-3 (0) of the eight quests.

UPDATE `quest_offer_reward` SET `Emote1`=5, `Emote2`=0, `Emote3`=0 WHERE `ID` IN (27525,27551);
UPDATE `quest_offer_reward` SET `Emote1`=5, `Emote2`=24, `Emote3`=0 WHERE `ID`=27526;
UPDATE `quest_offer_reward` SET `Emote1`=2, `Emote2`=1, `Emote3`=4 WHERE `ID`=27527;
UPDATE `quest_offer_reward` SET `Emote1`=397, `Emote2`=0, `Emote3`=0 WHERE `ID`=27528;
UPDATE `quest_offer_reward` SET `Emote1`=1, `Emote2`=0, `Emote3`=0 WHERE `ID`=27529;
UPDATE `quest_offer_reward` SET `Emote1`=113, `Emote2`=0, `Emote3`=0 WHERE `ID`=27530;
UPDATE `quest_offer_reward` SET `Emote1`=66, `Emote2`=0, `Emote3`=0 WHERE `ID`=27539;
