-- Badlands, Agmond's End / Tomb of the Watchers: the titan chain is offered in story order, Ancient Protectors needs both
-- Games, and the Horde Games / Ancient Protectors get their completion texts.
--
-- What the player sees:
-- * Dustwind Dig 27791 (Alliance) is offered by Dr. Blam only after Troggish Troubles 27789, as Bloodwatcher Point 27881 (Horde)
--   already is in Legion (its PrevQuestID is 27789). Sourced: Wowhead comments citing a blue and a GM (27789 2010-11-30 reply,
--   27891 2011-02-02, 27794 2010-12-07); MoP ruling R2. Ported-From e90f41f7.
-- * The Warden's Pawn 27796 / The Sentinel's Pawn 27797 (Alliance, Lead Prospector Durdin) come after All's Fair in Love, War,
--   and Archaeology 27792, as the Horde Pawns 27883 / 27884 already come after 27882 in Legion. Sourced: wiki infoboxes
--   (previous = 27792 / 27882); comment 27796 2014-04-14 "not initially available from Durdin". Ported-From 4d6ea0aa.
-- * Into the Dragon's Mouth 27826 (Alliance) is offered only after Return to Blam 27794, as New Kargath 27889 (Horde) already is
--   in Legion (PrevQuestID 27888, and 27888's NextQuestID 27889). Sourced: wiki infoboxes; comment 27794 2010-11-30 (Blam gives it
--   after the egg). SHIP ONLY WITH THE TOMB FIXES (Games, golems, Trove spawn): until they land, 27794 cannot be reached.
--   Ported-From 497d9944.
-- * Ancient Protectors 27793 / 27887 needs BOTH Games: a negative ExclusiveGroup on the two Games of each faction
--   (Player::SatisfyQuestPreviousQuest: a rewarded previous quest of a negative group needs every member of the group rewarded;
--   the other faction's members are skipped by the race check). Legion had ExclusiveGroup 0, so one Game was enough. Legion's
--   own Flags on the Games (1900544, log hand-in) and on Ancient Protectors (589824) stay; Legion has no slab enders for them
--   (nothing to delete). Ported-From 684d06e1.
-- * The Warden's Game 27885, The Sentinel's Game 27886, Ancient Protectors 27887 (Horde) had no completion text: they get the
--   Alliance copies' text (TDB 12.1.0 quest_offer_reward has the same text for both factions), English and frFR copied from
--   Legion's own rows of 27693 / 27709 / 27793. Ported-From 71101848.
-- Legion rows overwritten: quest_template_addon PrevQuestID 0 of 27791, 27796, 27797, 27826 and ExclusiveGroup 0 of 27693,
--   27709, 27885, 27886 (the faults above). Nothing is deleted except this file's own rows on re-apply.

UPDATE `quest_template_addon` SET `PrevQuestID` = 27789 WHERE `ID` = 27791;
UPDATE `quest_template_addon` SET `PrevQuestID` = 27792 WHERE `ID` IN (27796, 27797);
UPDATE `quest_template_addon` SET `PrevQuestID` = 27794 WHERE `ID` = 27826;

UPDATE `quest_template_addon` SET `ExclusiveGroup` = -27693 WHERE `ID` IN (27693, 27709);
UPDATE `quest_template_addon` SET `ExclusiveGroup` = -27885 WHERE `ID` IN (27885, 27886);

DELETE FROM `quest_offer_reward` WHERE `ID` IN (27885, 27886, 27887);
INSERT INTO `quest_offer_reward` (`ID`, `Emote1`, `Emote2`, `Emote3`, `Emote4`, `EmoteDelay1`, `EmoteDelay2`, `EmoteDelay3`, `EmoteDelay4`, `RewardText`, `VerifiedBuild`)
SELECT 27885, `Emote1`, `Emote2`, `Emote3`, `Emote4`, `EmoteDelay1`, `EmoteDelay2`, `EmoteDelay3`, `EmoteDelay4`, `RewardText`, 0 FROM `quest_offer_reward` WHERE `ID` = 27693;
INSERT INTO `quest_offer_reward` (`ID`, `Emote1`, `Emote2`, `Emote3`, `Emote4`, `EmoteDelay1`, `EmoteDelay2`, `EmoteDelay3`, `EmoteDelay4`, `RewardText`, `VerifiedBuild`)
SELECT 27886, `Emote1`, `Emote2`, `Emote3`, `Emote4`, `EmoteDelay1`, `EmoteDelay2`, `EmoteDelay3`, `EmoteDelay4`, `RewardText`, 0 FROM `quest_offer_reward` WHERE `ID` = 27709;
INSERT INTO `quest_offer_reward` (`ID`, `Emote1`, `Emote2`, `Emote3`, `Emote4`, `EmoteDelay1`, `EmoteDelay2`, `EmoteDelay3`, `EmoteDelay4`, `RewardText`, `VerifiedBuild`)
SELECT 27887, `Emote1`, `Emote2`, `Emote3`, `Emote4`, `EmoteDelay1`, `EmoteDelay2`, `EmoteDelay3`, `EmoteDelay4`, `RewardText`, 0 FROM `quest_offer_reward` WHERE `ID` = 27793;

DELETE FROM `quest_offer_reward_locale` WHERE `ID` IN (27885, 27886, 27887);
INSERT INTO `quest_offer_reward_locale` (`ID`, `Locale`, `OfferRewardText`, `VerifiedBuild`)
SELECT 27885, `Locale`, `OfferRewardText`, 0 FROM `quest_offer_reward_locale` WHERE `ID` = 27693;
INSERT INTO `quest_offer_reward_locale` (`ID`, `Locale`, `OfferRewardText`, `VerifiedBuild`)
SELECT 27886, `Locale`, `OfferRewardText`, 0 FROM `quest_offer_reward_locale` WHERE `ID` = 27709;
INSERT INTO `quest_offer_reward_locale` (`ID`, `Locale`, `OfferRewardText`, `VerifiedBuild`)
SELECT 27887, `Locale`, `OfferRewardText`, 0 FROM `quest_offer_reward_locale` WHERE `ID` = 27793;
