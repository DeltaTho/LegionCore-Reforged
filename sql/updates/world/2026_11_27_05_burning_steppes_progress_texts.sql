-- Burning Steppes progress texts: John J. Keeshan's "I suppose you don't have what it takes..." for Burning Vengeance (28174) and
-- Gorzeeki's "Go ahead.  Kill him!" for Shadow Boxing (28182, Alliance) instead of an empty progress window.
-- Legion before [V]: no quest_request_items row for 28174 or 28182; the Horde twins 28418 / 28424 and Keeshan's other copy 28416
-- have theirs (VerifiedBuild 32750 / 25950), as do 28225 and 28227.
-- Sourced: TDB 4.4.2 and TDB 12.1.0 quest_request_items 28174 and 28182 (the same texts as Legion's 28418 / 28424), as MoP 81a598f9. The other
-- five rows of 81a598f9 (28416, 28418, 28424, 28225, 28227) exist in Legion and are not touched.
-- Legion rows: none removed or overwritten (no rows existed for these two ids).
DELETE FROM `quest_request_items` WHERE `ID` IN (28174,28182);
INSERT INTO `quest_request_items` (`ID`,`EmoteOnComplete`,`EmoteOnIncomplete`,`EmoteOnCompleteDelay`,`EmoteOnIncompleteDelay`,`CompletionText`,`VerifiedBuild`) VALUES
(28174,0,0,0,0,'I suppose you don''t have what it takes.$b$bThat''s fine.  I can fight this war myself.',0),
(28182,0,0,0,0,'Go ahead.  Kill him!',0);
