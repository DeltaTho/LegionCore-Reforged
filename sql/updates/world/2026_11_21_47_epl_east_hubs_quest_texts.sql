-- Eastern Plaguelands, Eastwall, Northpass and Terrordale quests: the progress texts Legion lacks, the turn-in emotes, and
-- Augustus calling a woman "lady".
-- Sourced: both TDBs unless noted (MoP 8de39574). 27482, 27522 progress: TDB 4.4.2 only. 27487 progress: the wiki only (neither
--   TDB has a row). 27534 emotes: TDB 4.4.2. 27535: TDB 4.4.2 "$g mister: lady;".
-- Legion today [V]: quest_request_items has no row for 27482, 27487, 27522 (the other eleven are there, VerifiedBuild 32722,
--   same texts as MoP's); every quest_offer_reward emote of these quests is 0; 27523's request emotes are 0; 27535 says
--   "mister" to everyone. Overwrites only those emote columns and 27535's RewardText, and in Legion's French row of 27535 the
--   first "monsieur" (the address; the second is the idiom "oui monsieur") becomes "$gmonsieur:madame;".
-- Not here: 27482's offer reward row (2026_11_21_42).
DELETE FROM `quest_request_items` WHERE `ID` IN (27482,27487,27522);
INSERT INTO `quest_request_items` (`ID`,`EmoteOnComplete`,`EmoteOnIncomplete`,`EmoteOnCompleteDelay`,`EmoteOnIncompleteDelay`,`CompletionText`,`VerifiedBuild`) VALUES
(27482,0,0,0,0,'Throw the body into the flames, $N.  You can do it.  You must do it.',0),
(27487,0,0,0,0,'I hope Gidwin doesn''t mind waiting.',0),
(27522,0,0,0,0,'I wish I could join you, but I''m not much for fighting.  I''ve protected Gidwin as much as I could... he needs you to protect him now, $N.',0);
UPDATE `quest_request_items` SET `EmoteOnComplete`=1,`EmoteOnIncomplete`=1 WHERE `ID`=27523;
UPDATE `quest_offer_reward` SET `Emote1`=1,`Emote2`=1 WHERE `ID` IN (27477,27523);
UPDATE `quest_offer_reward` SET `Emote1`=1 WHERE `ID` IN (27479,27481,27522,27531);
UPDATE `quest_offer_reward` SET `Emote1`=22,`Emote2`=5,`Emote3`=18 WHERE `ID`=27487;
UPDATE `quest_offer_reward` SET `Emote1`=6,`Emote2`=20 WHERE `ID`=27488;
UPDATE `quest_offer_reward` SET `Emote1`=396,`Emote2`=396 WHERE `ID`=27532;
UPDATE `quest_offer_reward` SET `Emote1`=70 WHERE `ID`=27533;
UPDATE `quest_offer_reward` SET `Emote1`=4,`Emote2`=2 WHERE `ID`=27534;
UPDATE `quest_offer_reward` SET `RewardText`='You''ve come to the right place, $g mister: lady;! No place better than Terrordale, yes siree, that''s right! The jewel of Lordaeron!' WHERE `ID`=27535;
UPDATE `quest_offer_reward_locale` SET `OfferRewardText`=REPLACE(`OfferRewardText`,'endroit, monsieur !','endroit, $gmonsieur:madame; !') WHERE `ID`=27535 AND `Locale`='frFR';
