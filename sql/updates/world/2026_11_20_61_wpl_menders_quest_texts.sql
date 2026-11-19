-- Western Plaguelands, the Menders' Stead quests: their emotes, the Alliance Menders' Stead welcome and Zen'Kiki's request text.
--  * Sourced: quest_details emotes of TDB 4.4.2 (TDB 12.1.0 has no quest_details rows for these quests), quest_offer_reward
--    emotes of both TDBs (as MoP's 2026_11_10_58): Legion had no quest_details row for
--    26952, 26955, 27017, 27053, 27054, 27055, 27057 and zero emotes on six reward pages (VerifiedBuild 0). Legion rows with other
--    non-zero emotes (26957, 27011-27013 details) are left alone.
--  * The Menders' Stead 27175: Legion's reward text was a back-translation ("|3-6($c)", "the Silver Avangard and the Druids of the
--    Kenaria Circle"); it gets the text of its two sister breadcrumbs 26952 / 27233, which both TDBs give all three.
--  * Zen'Kiki, the Druid 26953: "$g brother: sister;" (spaces inside the gender macro) -> "$gbrother:sister;" as both TDBs.
-- Ported-From: MoP 5.4.8 cd059a7e (DB/Quest: Restore the Western Plaguelands quest emotes and texts)
DELETE FROM `quest_details` WHERE `ID` IN (26952, 26955, 27017, 27053, 27054, 27055, 27057);
INSERT INTO `quest_details` (`ID`,`Emote1`,`Emote2`,`Emote3`,`Emote4`,`EmoteDelay1`,`EmoteDelay2`,`EmoteDelay3`,`EmoteDelay4`,`VerifiedBuild`) VALUES
(26952,1,1,1,0,0,0,0,0,0),
(26955,396,1,0,0,0,0,0,0,0),
(27017,1,1,1,0,0,0,0,0,0),
(27053,5,1,1,1,0,0,0,0,0),
(27054,1,1,1,0,0,0,0,0,0),
(27055,0,1,0,0,0,0,0,0,0),
(27057,0,1,0,0,0,0,0,0,0);

UPDATE `quest_offer_reward` SET `Emote1` = 1, `Emote2` = 0, `Emote3` = 0 WHERE `ID` = 26952;
UPDATE `quest_offer_reward` SET `Emote1` = 1, `Emote2` = 1, `Emote3` = 2 WHERE `ID` = 26955;
UPDATE `quest_offer_reward` SET `Emote1` = 1, `Emote2` = 274 WHERE `ID` = 26957;
UPDATE `quest_offer_reward` SET `Emote1` = 1 WHERE `ID` = 27054;
UPDATE `quest_offer_reward` SET `Emote1` = 2, `Emote2` = 1, `Emote3` = 4 WHERE `ID` = 27055;
UPDATE `quest_offer_reward` SET `Emote1` = 1, `Emote2` = 1 WHERE `ID` = 27057;

UPDATE `quest_offer_reward` SET `RewardText` = 'Welcome, $C. As you can see, our camp is a joint expedition between Argent Crusade members and Cenarion Circle druids, but we welcome all who wish to help heal the land.' WHERE `ID` = 27175;
UPDATE `quest_request_items` SET `CompletionText` = 'Zen''Kiki needs a... a big $gbrother:sister;, like you, to help him gain some confidence.' WHERE `ID` = 26953;
