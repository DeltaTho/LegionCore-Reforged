-- Hillsbrad Foothills: the quest givers of Tarren Mill, Cromush, Voggah and Melisara gesture as they give and take their quests.
-- Legion has the 7.x texts (stage directions included) but every emote 0 and no quest_details rows for these quests.
-- Sourced: the emotes, TDB 4.4.2 = TDB 12.1.0 (as MoP 5.4.8 1004879f, 04e754bb, ab422147). The texts stay as Legion has them, except
-- 28489's reward text, which ends in a stray line break in Legion as in both TDBs; dropping it is ours (MoP did the same).
DELETE FROM `quest_details` WHERE `ID` IN (28484,28485,28487,28489,28495,28538,28566,28603,28604,28605);
INSERT INTO `quest_details` (`ID`,`Emote1`,`Emote2`,`Emote3`,`Emote4`,`EmoteDelay1`,`EmoteDelay2`,`EmoteDelay3`,`EmoteDelay4`,`VerifiedBuild`) VALUES
(28484,274,1,1,0,0,0,0,0,0),
(28485,1,1,5,1,0,0,0,0,0),
(28487,24,1,6,273,0,0,0,0,0),
(28489,6,1,1,273,0,0,0,0,0),
(28495,5,1,1,0,0,0,0,0,0),
(28538,1,1,1,0,0,0,0,0,0),
(28566,0,1,0,0,0,0,0,0,0),
(28603,0,1,0,0,0,0,0,0,0),
(28604,1,1,0,0,0,0,0,0,0),
(28605,0,1,0,0,0,0,0,0,0);

UPDATE `quest_offer_reward` SET `Emote1`=24,`Emote2`=274,`Emote3`=6,`Emote4`=0 WHERE `ID`=28484;
UPDATE `quest_offer_reward` SET `Emote1`=273,`Emote2`=4,`Emote3`=1,`Emote4`=0 WHERE `ID`=28485;
UPDATE `quest_offer_reward` SET `Emote1`=66,`Emote2`=1,`Emote3`=0,`Emote4`=0 WHERE `ID`=28487;
UPDATE `quest_offer_reward` SET `Emote1`=4,`Emote2`=1,`Emote3`=25,`Emote4`=0,
  `RewardText`='That''s a hefty load you''re carrying. It should keep my customers satisfied for the time being.$B$BHere is your pay, as promised.' WHERE `ID`=28489;
UPDATE `quest_offer_reward` SET `Emote1`=5,`Emote2`=20,`Emote3`=274,`Emote4`=1 WHERE `ID`=28495;
UPDATE `quest_offer_reward` SET `Emote1`=66,`Emote2`=1,`Emote3`=5,`Emote4`=0 WHERE `ID`=28619;
UPDATE `quest_offer_reward` SET `Emote1`=6,`Emote2`=1,`Emote3`=0,`Emote4`=0 WHERE `ID`=28587;
UPDATE `quest_offer_reward` SET `Emote1`=5,`Emote2`=274,`Emote3`=16,`Emote4`=15 WHERE `ID`=28600;
UPDATE `quest_offer_reward` SET `Emote1`=273,`Emote2`=15,`Emote3`=0,`Emote4`=0 WHERE `ID`=28506;
UPDATE `quest_offer_reward` SET `Emote1`=5,`Emote2`=0,`Emote3`=0,`Emote4`=0 WHERE `ID`=28556;
UPDATE `quest_offer_reward` SET `Emote1`=1,`Emote2`=273,`Emote3`=1,`Emote4`=5 WHERE `ID`=28616;
UPDATE `quest_offer_reward` SET `Emote1`=1 WHERE `ID`=28605;

UPDATE `quest_request_items` SET `EmoteOnComplete`=25,`EmoteOnIncomplete`=25 WHERE `ID`=28484;
UPDATE `quest_request_items` SET `EmoteOnComplete`=5,`EmoteOnIncomplete`=5 WHERE `ID` IN (28485,28489);
UPDATE `quest_request_items` SET `EmoteOnComplete`=6,`EmoteOnIncomplete`=6 WHERE `ID`=28487;
