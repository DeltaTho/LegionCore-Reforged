-- Azshara, Orgrimmar Rear Gate: two hand-in texts as both TDBs have them (quest-checks T6, T8).
-- 25275 Report to the Labor Captain: Legion's text (VerifiedBuild 0) had lost the stage direction between the two line
-- breaks and the emotes; TDB 12.1 and 4.4.2 agree (VerifiedBuild 32305). MoP: 112e3ede (2026_11_27_75).
-- 14146 Defend the Gates!: Legion had no row, so the hand-in page was empty; TDB 12.1 (41359) and 4.4.2 (54737) agree.
-- MoP: (2026_12_14_25) block 3.
-- Legion rows overwritten: quest_offer_reward 25275 (text, Emote1-3 0 -> 5, 25, 1). Not touched: quest_offer_reward_locale
-- 25275 (one row, not compared).
UPDATE `quest_offer_reward` SET `Emote1` = 5, `Emote2` = 25, `Emote3` = 1,
    `RewardText` = '$n? The $n?!$B$B<The labor captain eyes you up and down.>$B$BThe rumors are already flying about you. I don''t know if I should be thankful or frightened that you''re here. At least we don''t have any volcanoes in Azshara!$B$BHonestly, I can''t believe you''re showing your face here... Trade Prince Gallywix has setup shop atop the mountain!'
    WHERE `ID` = 25275;
DELETE FROM `quest_offer_reward` WHERE `ID` = 14146;
INSERT INTO `quest_offer_reward` (`ID`, `Emote1`, `Emote2`, `Emote3`, `Emote4`, `EmoteDelay1`, `EmoteDelay2`, `EmoteDelay3`, `EmoteDelay4`, `RewardText`, `VerifiedBuild`) VALUES
(14146, 4, 1, 0, 0, 0, 0, 0, 0, 'Nice kills, $n - They''ve never dealt with the likes of you!', 0);
