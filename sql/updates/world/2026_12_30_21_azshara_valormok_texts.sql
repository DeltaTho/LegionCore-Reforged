-- Azshara (Legion port, scope C3): two missing progress texts and the line Legion's 14462 hand-in text lost.
-- MoP (2026_12_16_61) part 2. Its quest_poi part is not needed: Legion's rows already hold those values.
-- 24433 already has its sniffed text (VerifiedBuild 32305). 24430 / 24434: wiki "Progress" sections (no sniffed row in either TDB).
-- Locales checked 2026-12-09: no frFR row for 24430 / 24434 (no French source for the new texts); frFR 14462 exists (VerifiedBuild 0) with the same missing emote line and is left as it is (no French source).
DELETE FROM `quest_request_items` WHERE `ID` IN (24430, 24434);
INSERT INTO `quest_request_items` (`ID`,`EmoteOnComplete`,`EmoteOnIncomplete`,`EmoteOnCompleteDelay`,`EmoteOnIncompleteDelay`,`CompletionText`,`VerifiedBuild`) VALUES
(24430,0,0,0,0,'More bombs. More bombs!',0),
(24434,0,0,0,0,'If Andorel''s instructions are to be believed, it should be easy to refocus the stone''s energies.',0);
-- quest-checks T3 (STRONG, TDB 12.1 = 4.4.2, build 32305): the whole sniffed text, with the emote line Legion's row lacks.
UPDATE `quest_offer_reward` SET `RewardText` = 'You''re just in time, $c. I''m about to launch a lightning-strike precision assassination. Let''s see...$B$BExplosives? Check.$BPneumatic grapplestabber? Check.$BPortable parachute? Check.$BCrippling nerve toxin?$B$B<Sharpshiv licks one of her blades.>$B$BCheck. Let''s do this thing.'
WHERE `ID` = 14462;
