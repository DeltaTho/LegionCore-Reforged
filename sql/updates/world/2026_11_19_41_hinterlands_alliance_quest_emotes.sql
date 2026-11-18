-- The Hinterlands, Alliance: the quest givers gesture in their quest dialogs and say their "not done yet" lines. Talonaxe, Kerr
-- Ironsight, Dron Blastbrew, Doran Steelwing, Fraggar Thundermantle, Tracker Yoro, Anchorite Traska, Gilda Cloudcaller and the
-- Wildhammer Lookout talk (or point, cheer, laugh, ask) while offering, while waiting and at the turn-in; 14 quests that showed a blank
-- page while incomplete now have their incomplete text; four reward texts get back their lad/lass choice, and Quel'Danil Lodge's
-- reward ends with Traska's "By the light... they are here!".
-- Legion before: quest_details missing for 21 of these quests (the other 11 are a 6.x sniff, VerifiedBuild 19342, and stay as they are),
-- quest_offer_reward emotes 0,
-- quest_request_items missing for 14 and emotes 0 on 5; all VerifiedBuild 0 (not a sniff).
-- Sourced: TDB 4.4.2 quest_details / quest_request_items / quest_offer_reward, as MoP's b6a25841 copied them; TDB 12.1 has the same
-- reward emotes and the same 27725 reward text. Emotes 1, 4, 5, 6, 11, 25, 432 exist in the 7.3.5 Emotes DB2.
-- Locales: the 14 new incomplete texts have no _locale rows (none existed). The four changed reward texts keep their frFR rows
-- (26530's already has the $g choice; 26492/26529/27725 frFR are left as Legion has them).
-- Overwrites Legion rows (all VerifiedBuild 0): quest_request_items emotes of 26485, 26490, 26492, 26524, 26528; quest_offer_reward Emote1-4 of 20 quests (all 0) and
-- RewardText of 26492, 26529, 26530, 27725.
-- quest_details: 21 rows Legion lacks; the 11 Legion rows (VerifiedBuild 19342, a 6.x sniff) stay
DELETE FROM `quest_details` WHERE `ID` IN (26497,26498,26515,26516,26517,26518,26521,26523,26524,26525,26526,26528,26529,26530,26531,26532,26641,26643,27625,27626,27725);
INSERT INTO `quest_details` (`ID`,`Emote1`,`Emote2`,`Emote3`,`Emote4`,`EmoteDelay1`,`EmoteDelay2`,`EmoteDelay3`,`EmoteDelay4`,`VerifiedBuild`) VALUES
(26497,25,1,0,0,0,0,0,0,0),
(26498,0,1,0,0,0,0,0,0,0),
(26515,0,1,0,0,0,0,0,0,0),
(26516,0,1,0,0,0,0,0,0,0),
(26517,0,1,0,0,0,0,0,0,0),
(26518,0,1,0,0,0,0,0,0,0),
(26521,0,1,0,0,0,0,0,0,0),
(26523,0,1,0,0,0,0,0,0,0),
(26524,1,1,1,1,0,0,0,0,0),
(26525,0,1,0,0,0,0,0,0,0),
(26526,0,1,0,0,0,0,0,0,0),
(26528,1,1,0,0,0,0,0,0,0),
(26529,0,1,0,0,0,0,0,0,0),
(26530,0,1,0,0,0,0,0,0,0),
(26531,0,1,0,0,0,0,0,0,0),
(26532,0,1,0,0,0,0,0,0,0),
(26641,0,1,0,0,0,0,0,0,0),
(26643,0,1,0,0,0,0,0,0,0),
(27625,5,1,0,0,0,0,0,0,0),
(27626,1,1,0,0,0,0,0,0,0),
(27725,1,1,0,0,0,0,0,0,0);
-- quest_request_items: 14 rows Legion lacks (no _locale rows exist for them)
DELETE FROM `quest_request_items` WHERE `ID` IN (26546,26547,26462,26483,26491,26497,26498,26515,26516,26521,26525,26531,26643,27625);
INSERT INTO `quest_request_items` (`ID`,`EmoteOnComplete`,`EmoteOnIncomplete`,`EmoteOnCompleteDelay`,`EmoteOnIncompleteDelay`,`CompletionText`,`VerifiedBuild`) VALUES
(26546,0,0,0,0,'Don''t go tryin'' to give those to the gryphons inside here, now. They''ve already been fed plenty.',0),
(26547,0,25,0,0,'You be sportin'' with those wolves now.',0),
(26462,0,0,0,0,'Still here? I hope you''re not expectin'' a pot o'' tea an'' a footrub, ''cause some of us have work to do.',0),
(26483,0,0,0,0,'Don''t try and tell me you''re done already? I don''t like askin'' people to bring back heads as proof, it''s always a damn hassle.',0),
(26491,0,1,0,0,'Don''t get caught offguard. Even if one slime doesn''t seem like much, once one gets you pinned down... the others won''t be far behind.',0),
(26497,0,0,0,0,'Not afraid of a few trolls, are we?',0),
(26498,0,0,0,0,'Well, get on with it!',0),
(26515,0,0,0,0,'I ain''t seen a ruckus up there yet!',0),
(26516,0,0,0,0,'Keep at it, $glad:lass;!',0),
(26521,0,0,0,0,'I don''t see enough lights burnin'', $c. Better get goin''.',0),
(26525,0,0,0,0,'Don''t fear the horrid things, $n.',0),
(26531,0,0,0,0,'Are y''ready?',0),
(26643,0,0,0,0,'Gettin'' cold feet now? Don''t let the spiders win.',0),
(27625,0,1,0,0,'Please, you must assist the Highvale!',0);
UPDATE `quest_request_items` SET `EmoteOnComplete`=6, `EmoteOnIncomplete`=6 WHERE `ID`=26485; -- Legion 0/0
UPDATE `quest_request_items` SET `EmoteOnComplete`=1, `EmoteOnIncomplete`=1 WHERE `ID`=26490; -- Legion 0/0
UPDATE `quest_request_items` SET `EmoteOnComplete`=1, `EmoteOnIncomplete`=1 WHERE `ID`=26492; -- Legion 0/0
UPDATE `quest_request_items` SET `EmoteOnComplete`=1, `EmoteOnIncomplete`=1 WHERE `ID`=26524; -- Legion 0/0
UPDATE `quest_request_items` SET `EmoteOnComplete`=6, `EmoteOnIncomplete`=6 WHERE `ID`=26528; -- Legion 0/0
-- quest_offer_reward emotes (Legion all 0, VerifiedBuild 0)
UPDATE `quest_offer_reward` SET `Emote1`=1, `Emote2`=0, `Emote3`=0, `Emote4`=0 WHERE `ID`=26542;
UPDATE `quest_offer_reward` SET `Emote1`=1, `Emote2`=11, `Emote3`=0, `Emote4`=0 WHERE `ID`=26546;
UPDATE `quest_offer_reward` SET `Emote1`=1, `Emote2`=0, `Emote3`=0, `Emote4`=0 WHERE `ID`=26547;
UPDATE `quest_offer_reward` SET `Emote1`=4, `Emote2`=0, `Emote3`=0, `Emote4`=0 WHERE `ID`=26462;
UPDATE `quest_offer_reward` SET `Emote1`=1, `Emote2`=1, `Emote3`=0, `Emote4`=0 WHERE `ID`=26485;
UPDATE `quest_offer_reward` SET `Emote1`=1, `Emote2`=0, `Emote3`=0, `Emote4`=0 WHERE `ID`=26491;
UPDATE `quest_offer_reward` SET `Emote1`=1, `Emote2`=0, `Emote3`=0, `Emote4`=0 WHERE `ID`=26492;
UPDATE `quest_offer_reward` SET `Emote1`=1, `Emote2`=0, `Emote3`=0, `Emote4`=0 WHERE `ID`=26497;
UPDATE `quest_offer_reward` SET `Emote1`=11, `Emote2`=0, `Emote3`=0, `Emote4`=0 WHERE `ID`=26498;
UPDATE `quest_offer_reward` SET `Emote1`=4, `Emote2`=0, `Emote3`=0, `Emote4`=0 WHERE `ID`=26515;
UPDATE `quest_offer_reward` SET `Emote1`=1, `Emote2`=0, `Emote3`=0, `Emote4`=0 WHERE `ID`=26518;
UPDATE `quest_offer_reward` SET `Emote1`=11, `Emote2`=0, `Emote3`=0, `Emote4`=0 WHERE `ID`=26521;
UPDATE `quest_offer_reward` SET `Emote1`=432, `Emote2`=0, `Emote3`=0, `Emote4`=0 WHERE `ID`=26523;
UPDATE `quest_offer_reward` SET `Emote1`=1, `Emote2`=1, `Emote3`=0, `Emote4`=0 WHERE `ID`=26524;
UPDATE `quest_offer_reward` SET `Emote1`=1, `Emote2`=0, `Emote3`=0, `Emote4`=0 WHERE `ID`=26525;
UPDATE `quest_offer_reward` SET `Emote1`=1, `Emote2`=0, `Emote3`=0, `Emote4`=0 WHERE `ID`=26528;
UPDATE `quest_offer_reward` SET `Emote1`=1, `Emote2`=0, `Emote3`=0, `Emote4`=0 WHERE `ID`=26529;
UPDATE `quest_offer_reward` SET `Emote1`=432, `Emote2`=0, `Emote3`=0, `Emote4`=0 WHERE `ID`=26530;
UPDATE `quest_offer_reward` SET `Emote1`=1, `Emote2`=0, `Emote3`=0, `Emote4`=0 WHERE `ID`=27626;
UPDATE `quest_offer_reward` SET `Emote1`=1, `Emote2`=5, `Emote3`=0, `Emote4`=0 WHERE `ID`=27725;
UPDATE `quest_offer_reward` SET `RewardText` = 'Looks like it''s still good inside! Huh... is that banana bread? Still fresh!$B$BHere, $glad:lass;, take your share of goods.' WHERE `ID` = 26492;
UPDATE `quest_offer_reward` SET `RewardText` = 'There it is... only one left, $glad:lass;.' WHERE `ID` = 26529;
UPDATE `quest_offer_reward` SET `RewardText` = 'This is it, $glad:lass;! We''re ready!' WHERE `ID` = 26530;
UPDATE `quest_offer_reward` SET `RewardText` = 'Yoro sends warning of the Horde? The Highvale have been cautious of an attack for some time now. In fact, we have been--$B$B<Screams and the clash of metal break out to the south.>$B$BBy the light... they are here!' WHERE `ID` = 27725;
