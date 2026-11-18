-- Arathi Highlands, Hammerfall and the Myzrael chain: the quest givers gesture in their quest dialogs. Gor'mul, Drum Fel, Doctor
-- Gregory Victor, Zaruk, Skuerto and the stones' quests play the talk emote while the quest is offered (once or twice, three times
-- for Crush the Witherbark), and at the turn-in Gor'mul talks and works his hands (432, Raising Spirits; talks on Guile of the
-- Raptor), Drum Fel talks and laughs (Crush the Witherbark), the doctor talks and bows (Triage), Zaruk and Skuerto shake their heads
-- (274) at Myzrael's Tale.
-- Legion before: no quest_details rows for these quests (26909 has one, a 4.3.4 sniff, kept as it is) and reward emotes 0. Legion's
-- texts already carry the $B breaks, the <stage directions>, "Arathi Highlands" in 26912's log, "everywhere" in 26341 and 26429's
-- incomplete text, so no text or locale changes.
-- Sourced: TDB 4.4.2 quest_details (VerifiedBuild 56713/59069) and quest_offer_reward emotes; TDB 12.1 has the same reward emotes.
-- Emote columns only; Legion's reward texts stay. (26084's emotes belong with the Galen's Fall story port.)
-- Overwrites Legion's quest_offer_reward Emote1-4 of 26107, 26108, 26429, 6622, 26911 and 26346 (all 0, VerifiedBuild 0, not a
-- sniff); inserts 13 quest_details rows (no Legion rows existed for them).
DELETE FROM `quest_details` WHERE `ID` IN (6622,26107,26108,26429,26430,26039,26041,26042,26341,26911,26346,26912,26049);
INSERT INTO `quest_details` (`ID`,`Emote1`,`Emote2`,`Emote3`,`Emote4`,`EmoteDelay1`,`EmoteDelay2`,`EmoteDelay3`,`EmoteDelay4`,`VerifiedBuild`) VALUES
(6622,0,1,0,0,0,0,0,0,0),
(26107,0,1,0,0,0,0,0,0,0),
(26108,0,1,0,0,0,0,0,0,0),
(26429,1,1,1,0,0,0,0,0,0),
(26430,1,1,0,0,0,0,0,0,0),
(26039,0,1,0,0,0,0,0,0,0),
(26041,0,1,0,0,0,0,0,0,0),
(26042,0,1,0,0,0,0,0,0,0),
(26341,1,1,0,0,0,0,0,0,0),
(26911,0,1,0,0,0,0,0,0,0),
(26346,0,1,0,0,0,0,0,0,0),
(26912,0,1,0,0,0,0,0,0,0),
(26049,0,1,0,0,0,0,0,0,0);
UPDATE `quest_offer_reward` SET `Emote1` = 1, `Emote2` = 432, `Emote3` = 432, `Emote4` = 0 WHERE `ID` = 26107;
UPDATE `quest_offer_reward` SET `Emote1` = 1, `Emote2` = 0, `Emote3` = 0, `Emote4` = 0 WHERE `ID` = 26108;
UPDATE `quest_offer_reward` SET `Emote1` = 1, `Emote2` = 11, `Emote3` = 0, `Emote4` = 0 WHERE `ID` = 26429;
UPDATE `quest_offer_reward` SET `Emote1` = 1, `Emote2` = 2, `Emote3` = 0, `Emote4` = 0 WHERE `ID` = 6622;
UPDATE `quest_offer_reward` SET `Emote1` = 274, `Emote2` = 0, `Emote3` = 0, `Emote4` = 0 WHERE `ID` IN (26911,26346);
