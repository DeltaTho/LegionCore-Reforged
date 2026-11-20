-- Searing Gorge: the Slag Pit quest givers gesture on the reward screens.
--
-- Legion before this file: the reward texts of 28052-28064 were already the retail texts (same wording as TDB 12.1.0), but
-- every quest_offer_reward row carried emotes 0 (VerifiedBuild 0, not sniffed). The quest_details emotes are Legion's 4.3.4
-- sniff (VerifiedBuild 15595) and stay as they are; only the reward emotes are set, from TDB 12.1.0 (retail) as the MoP pass
-- did (MoP cf0c83f2).
-- Legion rows overwritten: quest_offer_reward Emote1..Emote3 of 28054, 28055, 28056, 28057, 28060 (0 -> the TDB values).
-- Idempotent: absolute UPDATEs.

UPDATE `quest_offer_reward` SET `Emote1` = 273 WHERE `ID` = 28054;
UPDATE `quest_offer_reward` SET `Emote1` = 6,   `Emote2` = 1 WHERE `ID` = 28055;
UPDATE `quest_offer_reward` SET `Emote1` = 1,   `Emote2` = 5 WHERE `ID` = 28056;
UPDATE `quest_offer_reward` SET `Emote1` = 6,   `Emote2` = 1 WHERE `ID` = 28057;
UPDATE `quest_offer_reward` SET `Emote1` = 273, `Emote2` = 1, `Emote3` = 1 WHERE `ID` = 28060;
