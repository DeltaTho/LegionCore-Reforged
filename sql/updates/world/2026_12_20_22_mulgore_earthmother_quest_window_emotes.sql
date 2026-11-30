-- Mulgore: the Earthmother chain's quest givers talk, point and bow in the quest window as on retail, and two reward texts get
-- back their stage directions: "<Mull scowls.>" (Winterhoof Cleansing) and "<Baine stares off a moment, centering himself.>"
-- (War Dance).
-- Sourced: TDB 12.1.0 quest_details (VerifiedBuild 39804) and quest_offer_reward emotes and RewardText of these quests (TDB 4.4.2
-- the same per MoP's commits). Ported from MoP (A-09) and (A-10); the 24440 text is a Legion-only finding of
-- the same kind (Legion's text dropped the line and wrote $r for "Tauren"; the quest is tauren-only, so the line reads the same).
-- Legion had no quest_details rows for these ten quests and Emote1-4 0 on all ten quest_offer_reward rows. Legion rows replaced:
-- quest_offer_reward.Emote1..4 / EmoteDelay2 of 20441 24440 24441 24456 24457 24523 24550 (all 0 now) and RewardText of 24440 and
-- 24540 (the same words minus the stage direction). The frFR quest_offer_reward_locale rows are left as they are. Idempotent.
DELETE FROM `quest_details` WHERE `ID` IN (20440, 20441, 24440, 24441, 24456, 24457, 24523, 24524, 24540, 24550);
INSERT INTO `quest_details` (`ID`, `Emote1`, `Emote2`, `Emote3`, `Emote4`, `EmoteDelay1`, `EmoteDelay2`, `EmoteDelay3`, `EmoteDelay4`, `VerifiedBuild`) VALUES
(20440, 1, 1, 0, 0, 0, 0, 0, 0, 0),
(20441, 1, 1, 0, 0, 0, 0, 0, 0, 0),
(24440, 0, 1, 0, 0, 0, 0, 0, 0, 0),
(24441, 0, 1, 0, 0, 0, 0, 0, 0, 0),
(24456, 50, 1, 50, 1, 0, 0, 0, 0, 0),
(24457, 1, 1, 0, 0, 0, 0, 0, 0, 0),
(24523, 0, 1, 0, 0, 0, 0, 0, 0, 0),
(24524, 0, 1, 0, 0, 0, 0, 0, 0, 0),
(24540, 0, 1, 0, 0, 0, 0, 0, 0, 0),
(24550, 29, 1, 0, 0, 0, 0, 0, 0, 0);
UPDATE `quest_offer_reward` SET `Emote1` = 2, `Emote2` = 0, `Emote3` = 0, `Emote4` = 0, `EmoteDelay1` = 0, `EmoteDelay2` = 0 WHERE `ID` IN (20441, 24441, 24457, 24523);
UPDATE `quest_offer_reward` SET `Emote1` = 1, `Emote2` = 2, `Emote3` = 0, `Emote4` = 0, `EmoteDelay1` = 0, `EmoteDelay2` = 1000 WHERE `ID` = 24440;
UPDATE `quest_offer_reward` SET `Emote1` = 50, `Emote2` = 50, `Emote3` = 50, `Emote4` = 1, `EmoteDelay1` = 0, `EmoteDelay2` = 0 WHERE `ID` = 24456;
UPDATE `quest_offer_reward` SET `Emote1` = 3, `Emote2` = 0, `Emote3` = 0, `Emote4` = 0, `EmoteDelay1` = 0, `EmoteDelay2` = 0 WHERE `ID` = 24550;
UPDATE `quest_offer_reward` SET `RewardText` = 'The Grimtotem...$B$B<Mull scowls.>$B$BI''d hoped to see the end of my days before Tauren attacked other Tauren senselessly on the very plains of Mulgore.  But be proud, $n.  You have done a great thing for the land, and for our people.' WHERE `ID` = 24440;
UPDATE `quest_offer_reward` SET `RewardText` = 'Welcome back, $n.$B$B<Baine stares off a moment, centering himself.>$B$BWhat was done was not for revenge, or pride. It was simply to protect Thunder Bluff, and all our people, from torment and fear. Today, Mulgore is safe once more.$B$BThe Earth Mother thanks you for all your brave deeds, $n, as do I. You have earned your reward, hero. May you be welcome in Thunder Bluff always.' WHERE `ID` = 24540;
