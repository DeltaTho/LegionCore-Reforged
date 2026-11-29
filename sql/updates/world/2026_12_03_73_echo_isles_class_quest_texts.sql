-- Echo Isles class line: quest emotes, the two missing mage progress texts, "girl" for female characters in A Rough Start,
-- English reward texts for the monk set, and the monk Rise flag of its siblings.
-- Sourced: TDB 4.4.2 quest_details and quest_offer_reward Emote1-4/EmoteDelay1-4 (MoP 2026_12_08_03 parts 1-2 from the same
-- source); TDB 4.4.2 quest_request_items 24751 / 24754 (the seven other Basics and Proving Pit texts are already in Legion,
-- 2026_10_23_00); "$G boy:girl;" = TDB 4.4.2 / 12.1.0 and Wowhead 24779 2011-07-16.
-- Kept: Legion's sniffed quest_details of 24758, the hunter set (VerifiedBuild 15595) and the monk set (19116), its monk offer
-- emotes, its QuestInfoID 21 on the warrior/druid/warlock sets (= TDB 12.1.0), and its Rise flags without auto-accept
-- (2026_09_24_10: the Zuni scene starts on the click). The disabled Arts quests are not touched.
-- Monk 31160 / 31161 / 31163 showed German reward texts in the English table; the English is the text the eight sibling quests
-- carry in Legion (= mop_world, VerifiedBuild 18414). No 7.x English source for the monk wording was found (inferred).
-- 31159 had QUEST_FLAGS_OBJ_TEXT (0x40000), which its eight siblings lack; set to their 0.
DELETE FROM `quest_details` WHERE `ID` IN (24607, 24639, 24641, 24642, 24643, 24750, 24751, 24753, 24754, 24755, 24759, 24761, 24762, 24763, 24764, 24765, 24767, 24768, 24769, 24770, 24771, 24773, 24774, 24775, 24782, 24783, 24785, 24786, 24787, 26272, 26273, 26275, 26276, 26277);
INSERT INTO `quest_details` (`ID`, `Emote1`, `Emote2`, `Emote3`, `Emote4`, `EmoteDelay1`, `EmoteDelay2`, `EmoteDelay3`, `EmoteDelay4`, `VerifiedBuild`) VALUES
(24607, 1, 1, 1, 0, 0, 60, 60, 0, 0),
(24639, 1, 1, 0, 0, 0, 0, 0, 0, 0),
(24641, 1, 1, 0, 0, 0, 0, 0, 0, 0),
(24642, 1, 1, 0, 0, 0, 60, 0, 0, 0),
(24643, 0, 1, 0, 0, 0, 0, 0, 0, 0),
(24750, 1, 1, 1, 0, 0, 60, 60, 0, 0),
(24751, 1, 1, 0, 0, 0, 0, 0, 0, 0),
(24753, 1, 1, 0, 0, 0, 0, 0, 0, 0),
(24754, 1, 1, 0, 0, 0, 60, 0, 0, 0),
(24755, 0, 1, 0, 0, 0, 0, 0, 0, 0),
(24759, 1, 1, 0, 0, 0, 0, 0, 0, 0),
(24761, 1, 1, 0, 0, 0, 0, 0, 0, 0),
(24762, 1, 1, 0, 0, 0, 60, 0, 0, 0),
(24763, 0, 1, 0, 0, 0, 0, 0, 0, 0),
(24764, 1, 1, 1, 0, 0, 60, 60, 0, 0),
(24765, 1, 1, 0, 0, 0, 0, 0, 0, 0),
(24767, 1, 1, 0, 0, 0, 0, 0, 0, 0),
(24768, 1, 1, 0, 0, 0, 60, 0, 0, 0),
(24769, 0, 1, 0, 0, 0, 0, 0, 0, 0),
(24770, 1, 1, 1, 0, 0, 60, 60, 0, 0),
(24771, 1, 1, 0, 0, 0, 0, 0, 0, 0),
(24773, 1, 1, 0, 0, 0, 0, 0, 0, 0),
(24774, 1, 1, 0, 0, 0, 60, 0, 0, 0),
(24775, 0, 1, 0, 0, 0, 0, 0, 0, 0),
(24782, 1, 1, 1, 0, 0, 60, 60, 0, 0),
(24783, 1, 1, 0, 0, 0, 0, 0, 0, 0),
(24785, 1, 1, 0, 0, 0, 0, 0, 0, 0),
(24786, 1, 1, 0, 0, 0, 60, 0, 0, 0),
(24787, 0, 1, 0, 0, 0, 0, 0, 0, 0),
(26272, 1, 1, 1, 0, 0, 60, 60, 0, 0),
(26273, 1, 1, 0, 0, 0, 0, 0, 0, 0),
(26275, 1, 1, 0, 0, 0, 0, 0, 0, 0),
(26276, 1, 1, 0, 0, 0, 60, 0, 0, 0),
(26277, 0, 1, 0, 0, 0, 0, 0, 0, 0);
UPDATE `quest_offer_reward` SET `Emote1` = 6, `Emote2` = 5, `Emote3` = 0, `Emote4` = 0, `EmoteDelay1` = 0, `EmoteDelay2` = 60, `EmoteDelay3` = 0, `EmoteDelay4` = 0 WHERE `ID` = 24607;
UPDATE `quest_offer_reward` SET `Emote1` = 1, `Emote2` = 0, `Emote3` = 0, `Emote4` = 0, `EmoteDelay1` = 0, `EmoteDelay2` = 0, `EmoteDelay3` = 0, `EmoteDelay4` = 0 WHERE `ID` = 24639;
UPDATE `quest_offer_reward` SET `Emote1` = 1, `Emote2` = 0, `Emote3` = 0, `Emote4` = 0, `EmoteDelay1` = 0, `EmoteDelay2` = 0, `EmoteDelay3` = 0, `EmoteDelay4` = 0 WHERE `ID` = 24641;
UPDATE `quest_offer_reward` SET `Emote1` = 4, `Emote2` = 0, `Emote3` = 0, `Emote4` = 0, `EmoteDelay1` = 0, `EmoteDelay2` = 0, `EmoteDelay3` = 0, `EmoteDelay4` = 0 WHERE `ID` = 24642;
UPDATE `quest_offer_reward` SET `Emote1` = 6, `Emote2` = 0, `Emote3` = 0, `Emote4` = 0, `EmoteDelay1` = 0, `EmoteDelay2` = 0, `EmoteDelay3` = 0, `EmoteDelay4` = 0 WHERE `ID` = 24643;
UPDATE `quest_offer_reward` SET `Emote1` = 6, `Emote2` = 5, `Emote3` = 0, `Emote4` = 0, `EmoteDelay1` = 0, `EmoteDelay2` = 60, `EmoteDelay3` = 0, `EmoteDelay4` = 0 WHERE `ID` = 24750;
UPDATE `quest_offer_reward` SET `Emote1` = 1, `Emote2` = 0, `Emote3` = 0, `Emote4` = 0, `EmoteDelay1` = 0, `EmoteDelay2` = 0, `EmoteDelay3` = 0, `EmoteDelay4` = 0 WHERE `ID` = 24751;
UPDATE `quest_offer_reward` SET `Emote1` = 1, `Emote2` = 0, `Emote3` = 0, `Emote4` = 0, `EmoteDelay1` = 0, `EmoteDelay2` = 0, `EmoteDelay3` = 0, `EmoteDelay4` = 0 WHERE `ID` = 24753;
UPDATE `quest_offer_reward` SET `Emote1` = 4, `Emote2` = 0, `Emote3` = 0, `Emote4` = 0, `EmoteDelay1` = 0, `EmoteDelay2` = 0, `EmoteDelay3` = 0, `EmoteDelay4` = 0 WHERE `ID` = 24754;
UPDATE `quest_offer_reward` SET `Emote1` = 6, `Emote2` = 0, `Emote3` = 0, `Emote4` = 0, `EmoteDelay1` = 0, `EmoteDelay2` = 0, `EmoteDelay3` = 0, `EmoteDelay4` = 0 WHERE `ID` = 24755;
UPDATE `quest_offer_reward` SET `Emote1` = 6, `Emote2` = 5, `Emote3` = 0, `Emote4` = 0, `EmoteDelay1` = 0, `EmoteDelay2` = 60, `EmoteDelay3` = 0, `EmoteDelay4` = 0 WHERE `ID` = 24758;
UPDATE `quest_offer_reward` SET `Emote1` = 1, `Emote2` = 0, `Emote3` = 0, `Emote4` = 0, `EmoteDelay1` = 0, `EmoteDelay2` = 0, `EmoteDelay3` = 0, `EmoteDelay4` = 0 WHERE `ID` = 24759;
UPDATE `quest_offer_reward` SET `Emote1` = 1, `Emote2` = 0, `Emote3` = 0, `Emote4` = 0, `EmoteDelay1` = 0, `EmoteDelay2` = 0, `EmoteDelay3` = 0, `EmoteDelay4` = 0 WHERE `ID` = 24761;
UPDATE `quest_offer_reward` SET `Emote1` = 4, `Emote2` = 0, `Emote3` = 0, `Emote4` = 0, `EmoteDelay1` = 0, `EmoteDelay2` = 0, `EmoteDelay3` = 0, `EmoteDelay4` = 0 WHERE `ID` = 24762;
UPDATE `quest_offer_reward` SET `Emote1` = 6, `Emote2` = 0, `Emote3` = 0, `Emote4` = 0, `EmoteDelay1` = 0, `EmoteDelay2` = 0, `EmoteDelay3` = 0, `EmoteDelay4` = 0 WHERE `ID` = 24763;
UPDATE `quest_offer_reward` SET `Emote1` = 6, `Emote2` = 5, `Emote3` = 0, `Emote4` = 0, `EmoteDelay1` = 0, `EmoteDelay2` = 60, `EmoteDelay3` = 0, `EmoteDelay4` = 0 WHERE `ID` = 24764;
UPDATE `quest_offer_reward` SET `Emote1` = 1, `Emote2` = 0, `Emote3` = 0, `Emote4` = 0, `EmoteDelay1` = 0, `EmoteDelay2` = 0, `EmoteDelay3` = 0, `EmoteDelay4` = 0 WHERE `ID` = 24765;
UPDATE `quest_offer_reward` SET `Emote1` = 1, `Emote2` = 0, `Emote3` = 0, `Emote4` = 0, `EmoteDelay1` = 0, `EmoteDelay2` = 0, `EmoteDelay3` = 0, `EmoteDelay4` = 0 WHERE `ID` = 24767;
UPDATE `quest_offer_reward` SET `Emote1` = 4, `Emote2` = 0, `Emote3` = 0, `Emote4` = 0, `EmoteDelay1` = 0, `EmoteDelay2` = 0, `EmoteDelay3` = 0, `EmoteDelay4` = 0 WHERE `ID` = 24768;
UPDATE `quest_offer_reward` SET `Emote1` = 6, `Emote2` = 0, `Emote3` = 0, `Emote4` = 0, `EmoteDelay1` = 0, `EmoteDelay2` = 0, `EmoteDelay3` = 0, `EmoteDelay4` = 0 WHERE `ID` = 24769;
UPDATE `quest_offer_reward` SET `Emote1` = 6, `Emote2` = 5, `Emote3` = 0, `Emote4` = 0, `EmoteDelay1` = 0, `EmoteDelay2` = 60, `EmoteDelay3` = 0, `EmoteDelay4` = 0 WHERE `ID` = 24770;
UPDATE `quest_offer_reward` SET `Emote1` = 1, `Emote2` = 0, `Emote3` = 0, `Emote4` = 0, `EmoteDelay1` = 0, `EmoteDelay2` = 0, `EmoteDelay3` = 0, `EmoteDelay4` = 0 WHERE `ID` = 24771;
UPDATE `quest_offer_reward` SET `Emote1` = 1, `Emote2` = 0, `Emote3` = 0, `Emote4` = 0, `EmoteDelay1` = 0, `EmoteDelay2` = 0, `EmoteDelay3` = 0, `EmoteDelay4` = 0 WHERE `ID` = 24773;
UPDATE `quest_offer_reward` SET `Emote1` = 4, `Emote2` = 0, `Emote3` = 0, `Emote4` = 0, `EmoteDelay1` = 0, `EmoteDelay2` = 0, `EmoteDelay3` = 0, `EmoteDelay4` = 0 WHERE `ID` = 24774;
UPDATE `quest_offer_reward` SET `Emote1` = 6, `Emote2` = 0, `Emote3` = 0, `Emote4` = 0, `EmoteDelay1` = 0, `EmoteDelay2` = 0, `EmoteDelay3` = 0, `EmoteDelay4` = 0 WHERE `ID` = 24775;
UPDATE `quest_offer_reward` SET `Emote1` = 6, `Emote2` = 5, `Emote3` = 0, `Emote4` = 0, `EmoteDelay1` = 0, `EmoteDelay2` = 60, `EmoteDelay3` = 0, `EmoteDelay4` = 0 WHERE `ID` = 24776;
UPDATE `quest_offer_reward` SET `Emote1` = 1, `Emote2` = 0, `Emote3` = 0, `Emote4` = 0, `EmoteDelay1` = 0, `EmoteDelay2` = 0, `EmoteDelay3` = 0, `EmoteDelay4` = 0 WHERE `ID` = 24777;
UPDATE `quest_offer_reward` SET `Emote1` = 1, `Emote2` = 0, `Emote3` = 0, `Emote4` = 0, `EmoteDelay1` = 0, `EmoteDelay2` = 0, `EmoteDelay3` = 0, `EmoteDelay4` = 0 WHERE `ID` = 24779;
UPDATE `quest_offer_reward` SET `Emote1` = 4, `Emote2` = 0, `Emote3` = 0, `Emote4` = 0, `EmoteDelay1` = 0, `EmoteDelay2` = 0, `EmoteDelay3` = 0, `EmoteDelay4` = 0 WHERE `ID` = 24780;
UPDATE `quest_offer_reward` SET `Emote1` = 6, `Emote2` = 0, `Emote3` = 0, `Emote4` = 0, `EmoteDelay1` = 0, `EmoteDelay2` = 0, `EmoteDelay3` = 0, `EmoteDelay4` = 0 WHERE `ID` = 24781;
UPDATE `quest_offer_reward` SET `Emote1` = 6, `Emote2` = 5, `Emote3` = 0, `Emote4` = 0, `EmoteDelay1` = 0, `EmoteDelay2` = 60, `EmoteDelay3` = 0, `EmoteDelay4` = 0 WHERE `ID` = 24782;
UPDATE `quest_offer_reward` SET `Emote1` = 1, `Emote2` = 0, `Emote3` = 0, `Emote4` = 0, `EmoteDelay1` = 0, `EmoteDelay2` = 0, `EmoteDelay3` = 0, `EmoteDelay4` = 0 WHERE `ID` = 24783;
UPDATE `quest_offer_reward` SET `Emote1` = 1, `Emote2` = 0, `Emote3` = 0, `Emote4` = 0, `EmoteDelay1` = 0, `EmoteDelay2` = 0, `EmoteDelay3` = 0, `EmoteDelay4` = 0 WHERE `ID` = 24785;
UPDATE `quest_offer_reward` SET `Emote1` = 4, `Emote2` = 0, `Emote3` = 0, `Emote4` = 0, `EmoteDelay1` = 0, `EmoteDelay2` = 0, `EmoteDelay3` = 0, `EmoteDelay4` = 0 WHERE `ID` = 24786;
UPDATE `quest_offer_reward` SET `Emote1` = 6, `Emote2` = 0, `Emote3` = 0, `Emote4` = 0, `EmoteDelay1` = 0, `EmoteDelay2` = 0, `EmoteDelay3` = 0, `EmoteDelay4` = 0 WHERE `ID` = 24787;
UPDATE `quest_offer_reward` SET `Emote1` = 6, `Emote2` = 5, `Emote3` = 0, `Emote4` = 0, `EmoteDelay1` = 0, `EmoteDelay2` = 60, `EmoteDelay3` = 0, `EmoteDelay4` = 0 WHERE `ID` = 26272;
UPDATE `quest_offer_reward` SET `Emote1` = 1, `Emote2` = 0, `Emote3` = 0, `Emote4` = 0, `EmoteDelay1` = 0, `EmoteDelay2` = 0, `EmoteDelay3` = 0, `EmoteDelay4` = 0 WHERE `ID` = 26273;
UPDATE `quest_offer_reward` SET `Emote1` = 1, `Emote2` = 0, `Emote3` = 0, `Emote4` = 0, `EmoteDelay1` = 0, `EmoteDelay2` = 0, `EmoteDelay3` = 0, `EmoteDelay4` = 0 WHERE `ID` = 26275;
UPDATE `quest_offer_reward` SET `Emote1` = 4, `Emote2` = 0, `Emote3` = 0, `Emote4` = 0, `EmoteDelay1` = 0, `EmoteDelay2` = 0, `EmoteDelay3` = 0, `EmoteDelay4` = 0 WHERE `ID` = 26276;
UPDATE `quest_offer_reward` SET `Emote1` = 6, `Emote2` = 0, `Emote3` = 0, `Emote4` = 0, `EmoteDelay1` = 0, `EmoteDelay2` = 0, `EmoteDelay3` = 0, `EmoteDelay4` = 0 WHERE `ID` = 26277;
DELETE FROM `quest_request_items` WHERE `ID` IN (24751, 24754);
INSERT INTO `quest_request_items` (`ID`, `EmoteOnComplete`, `EmoteOnIncomplete`, `EmoteOnCompleteDelay`, `EmoteOnIncompleteDelay`, `CompletionText`, `VerifiedBuild`) VALUES
(24751, 0, 1, 0, 0, 'Power isn''t da end all of defeating ya enemy, and it most certainly isn''t tha end all of stayin'' alive. Fightin'' is about balance. Everytin'' has its time and place.', 0),
(24754, 0, 1, 0, 0, 'All trolls gotta prove demselves before we let them move past da training grounds.', 0);
UPDATE `quest_offer_reward` SET `RewardText` = 'Dese are some fine pelts, $G boy:girl;. We could make some hefty cloaks outta dese.' WHERE `ID` IN (24641, 24753, 24761, 24767, 24773, 24779, 24785, 26275, 31160);
UPDATE `quest_offer_reward` SET `RewardText` = 'Ya handle yerself quite well. Ya gonna be quite powerful some day.' WHERE `ID` = 31161;
UPDATE `quest_offer_reward` SET `RewardText` = 'Ya tha new recruit everyone''s talkin'' about, eh? Welcome ta tha Darkspear.' WHERE `ID` = 31163;
UPDATE `quest_template` SET `Flags` = 0 WHERE `ID` = 31159;
-- frFR progress texts for the two new mage rows: the same English text already has a French row on its siblings in Legion
-- (24759 "Power isn't da end all..." for the mage Basics 24751, 24642 "All trolls gotta prove demselves..." for the mage
-- Proving Pit 24754); copied from those rows.
DELETE FROM `quest_request_items_locale` WHERE `ID` IN (24751, 24754) AND `Locale` = 'frFR';
INSERT INTO `quest_request_items_locale` (`ID`, `Locale`, `CompletionText`, `VerifiedBuild`)
SELECT 24751, `Locale`, `CompletionText`, 0 FROM `quest_request_items_locale` WHERE `ID` = 24759 AND `Locale` = 'frFR';
INSERT INTO `quest_request_items_locale` (`ID`, `Locale`, `CompletionText`, `VerifiedBuild`)
SELECT 24754, `Locale`, `CompletionText`, 0 FROM `quest_request_items_locale` WHERE `ID` = 24642 AND `Locale` = 'frFR';
-- frFR reward text of the eight non-monk A Rough Start quests: "mon gars" for everyone becomes gendered, in the form
-- Legion's own frFR 31160 (monk A Rough Start) already uses ("$Gmon garçon:ma fille;").
UPDATE `quest_offer_reward_locale` SET `OfferRewardText` = REPLACE(`OfferRewardText`, 'mon gars', '$Gmon garçon:ma fille;')
WHERE `ID` IN (24641, 24753, 24761, 24767, 24773, 24779, 24785, 26275) AND `Locale` = 'frFR';
