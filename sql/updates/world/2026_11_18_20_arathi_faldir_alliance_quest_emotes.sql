-- Arathi Highlands: the Faldir's Cove, Refuge Pointe, Trelane's tower and Quae and Kinelory quest givers talk, bow, salute and
-- cheer while offering, checking and rewarding their quests; Doctor Draxlegauge, Captain Nials and Quae have a word for a
-- player who comes back before Goggle Boggle, Northfold Manor or Kinelory Strikes is done.
-- Faldir's Cove part (26050, 26051, 26052, 26628) as MoP b145b47b; 26055, 26336 and the Alliance quests are Legion-only (MoP
-- never touched them), from the same source.
-- Sourced: TDB 4.4.2 quest_details / quest_request_items / quest_offer_reward as they are (VerifiedBuild 56713/58558 sniffs).
-- 12.1.0 has the same offer rows and no quest_details, but lacks the request rows of 26050, 26093, 26116 and has
-- EmoteOnIncomplete 0 on 26035, 26036, 26037, 26110 where 4.4.2's newer sniff has 6, 1, 6, 1: 4.4.2 is used.
-- Emotes 1, 4, 5, 6, 11, 66 exist in the 7.3.5 Emotes DB2.
-- Legion had no quest_details row for any of these quests (the DELETE removes nothing of Legion's), no quest_request_items row
-- for 26050, 26093 and 26116, and emote 0 where the TDB has one. Kept from Legion: every RewardText and CompletionText already
-- present (they match the TDB but for $B/$b, $C/$c and spacing) and their frFR locale rows; only emote columns are updated.
-- The three new progress texts have no frFR row in Legion or MoP (French clients see the English text).
-- Overwrites Legion rows (emote columns only, 0 today): quest_request_items 26035, 26036, 26037, 26038, 26051, 26052, 26110;
-- quest_offer_reward 26035, 26036, 26038, 26052, 26055, 26110, 26113, 26114, 26116, 26117, 26628.
DELETE FROM `quest_details` WHERE `ID` IN (26050,26051,26052,26055,26336,26628);
INSERT INTO `quest_details` (`ID`,`Emote1`,`Emote2`,`Emote3`,`Emote4`,`EmoteDelay1`,`EmoteDelay2`,`EmoteDelay3`,`EmoteDelay4`,`VerifiedBuild`) VALUES
(26050,1,1,0,0,0,0,0,0,0),
(26051,1,1,0,0,0,0,0,0,0),
(26052,1,1,0,0,0,0,0,0,0),
(26055,1,1,1,0,0,0,0,0,0),
(26336,1,1,0,0,0,0,0,0,0),
(26628,5,1,5,0,0,0,0,0,0);

DELETE FROM `quest_request_items` WHERE `ID` = 26050;
INSERT INTO `quest_request_items` (`ID`,`EmoteOnComplete`,`EmoteOnIncomplete`,`EmoteOnCompleteDelay`,`EmoteOnIncompleteDelay`,`CompletionText`,`VerifiedBuild`) VALUES
(26050,0,5,0,0,'This is no time to talk! The goggles need to be charged with the power of the stone!',0);
UPDATE `quest_request_items` SET `EmoteOnComplete`=6, `EmoteOnIncomplete`=6 WHERE `ID`=26051;
UPDATE `quest_request_items` SET `EmoteOnComplete`=6 WHERE `ID`=26052;

UPDATE `quest_offer_reward` SET `Emote1`=11 WHERE `ID`=26052;
UPDATE `quest_offer_reward` SET `Emote1`=1 WHERE `ID`=26055;
UPDATE `quest_offer_reward` SET `Emote1`=4 WHERE `ID`=26628;

DELETE FROM `quest_details` WHERE `ID` IN (26024,26035,26036,26037,26038,26079,26093,26095,26110,26113,26114,26116,26117,26139);
INSERT INTO `quest_details` (`ID`,`Emote1`,`Emote2`,`Emote3`,`Emote4`,`EmoteDelay1`,`EmoteDelay2`,`EmoteDelay3`,`EmoteDelay4`,`VerifiedBuild`) VALUES
(26024,0,1,0,0,0,0,0,0,0),
(26035,1,1,6,0,0,0,0,0,0),
(26036,1,1,1,0,0,0,0,0,0),
(26037,6,1,1,0,0,0,0,0,0),
(26038,1,1,1,0,0,0,0,0,0),
(26079,0,1,0,0,0,0,0,0,0),
(26093,0,1,0,0,0,0,0,0,0),
(26095,0,1,0,0,0,0,0,0,0),
(26110,1,1,0,0,0,0,0,0,0),
(26113,1,1,0,0,0,0,0,0,0),
(26114,1,1,1,0,0,0,0,0,0),
(26116,6,1,0,0,0,0,0,0,0),
(26117,11,1,6,0,0,0,0,0,0),
(26139,0,1,0,0,0,0,0,0,0);

DELETE FROM `quest_request_items` WHERE `ID` IN (26093,26116);
INSERT INTO `quest_request_items` (`ID`,`EmoteOnComplete`,`EmoteOnIncomplete`,`EmoteOnCompleteDelay`,`EmoteOnIncompleteDelay`,`CompletionText`,`VerifiedBuild`) VALUES
(26093,0,0,0,0,'This is vital to the survival of Stromgarde, $n. Do not waste time.',0),
(26116,0,1,0,0,'You''d best keep with Kinelory. I trust you, but if something happens to her, I won''t be accountable for my actions.',0);
UPDATE `quest_request_items` SET `EmoteOnComplete`=6, `EmoteOnIncomplete`=6 WHERE `ID` IN (26035,26037);
UPDATE `quest_request_items` SET `EmoteOnComplete`=1, `EmoteOnIncomplete`=1 WHERE `ID` IN (26036,26110);
UPDATE `quest_request_items` SET `EmoteOnComplete`=1 WHERE `ID`=26038;

UPDATE `quest_offer_reward` SET `Emote1`=5, `Emote2`=1, `Emote3`=1 WHERE `ID` IN (26035,26036);
UPDATE `quest_offer_reward` SET `Emote1`=1, `Emote2`=1 WHERE `ID` IN (26038,26110,26114);
UPDATE `quest_offer_reward` SET `Emote1`=66, `Emote2`=1 WHERE `ID` IN (26113,26117);
UPDATE `quest_offer_reward` SET `Emote1`=2, `Emote2`=1, `Emote3`=1 WHERE `ID`=26116;
