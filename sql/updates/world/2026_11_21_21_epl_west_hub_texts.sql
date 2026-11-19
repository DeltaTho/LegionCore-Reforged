-- Eastern Plaguelands, quest texts at Terrorweb Tunnel and Light's Shield Tower, and two dead options on Betina.
--
--  * Gidwin Goldbraids (27367): the completion text read "$GTrenar? Fiona! Is that you? ..." (a $G with no ':' / ';' and the
--    name misspelt). Sourced: both TDBs and a Wowhead comment (2011-07-24 [+10]): male characters are asked "Tarenar?", female
--    ones "Fiona?". Legion's French row had the same fault ("Trenar ? Fiona ! C'est vous ?"): its own wording is kept, with
--    the name and the gender choice put right.
--  * Honor and Strength (27449) and Just a Drop in the Bucket (27454) had no progress text, so talking to Vex'tul or Betina
--    mid-quest showed an empty page. Sourced: the wiki's Progress sections; TDB 4.4.2 quest_request_items for 27454.
--  * Betina Bigglezink's menu 3651 offered "a replacement Seal / Rune of the Dawn" with nothing behind the options (OptionNpc 0,
--    no action, no script). The quests that gave them are retired; retail showed the lines only to characters who had done them
--    (NPC comments 2012). Ours (as the MoP fix): the two options go.

UPDATE `quest_offer_reward` SET `RewardText` = '$g Tarenar?: Fiona?;  Is that you?$b$bWhoever you are, would you mind helping me out of this thing?' WHERE `ID` = 27367;
UPDATE `quest_offer_reward_locale` SET `OfferRewardText` = REPLACE(`OfferRewardText`, 'Trenar ? Fiona ! C''est vous ?', '$gTarenar ?:Fiona ?; C''est vous ?') WHERE `ID` = 27367 AND `Locale` = 'frFR';

DELETE FROM `quest_request_items` WHERE `ID` IN (27449, 27454);
INSERT INTO `quest_request_items` (`ID`, `EmoteOnComplete`, `EmoteOnIncomplete`, `EmoteOnCompleteDelay`, `EmoteOnIncompleteDelay`, `CompletionText`, `VerifiedBuild`) VALUES
(27449, 0, 0, 0, 0, 'Honor means nothing.  Strength is everything.', 0),
(27454, 0, 0, 0, 0, 'The Cult of the Damned still brews plague nearby!  Destroy them!', 0);

DELETE FROM `gossip_menu_option` WHERE `MenuID` = 3651 AND `OptionID` IN (1, 2);
DELETE FROM `gossip_menu_option_locale` WHERE `MenuID` = 3651 AND `OptionID` IN (1, 2);
