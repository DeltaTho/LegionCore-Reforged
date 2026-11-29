-- Durotar: Gail Nozzywig (39423) flirts with men and is rude to women. Her completion text for Exploiting the Situation
-- (25176) and her progress and completion texts for Shipwreck Searching (25178) had only the male half; her emotes were
-- missing. Sourced: both TDBs (4.4.2 and 12.1.0) verbatim, texts and emotes (offer reward Emote1 1, request items 25/25);
-- comments 2010-11-27 [+29], 2012-08-23 [+11], 2010-12-31 quote the female lines.
-- 25176's progress text (quest_request_items) is already gendered in Legion: only its emotes change. Only the enUS columns
-- change; the frFR rows (quest_offer_reward_locale, quest_request_items_locale) are left as they are (no sourced French
-- female line).
UPDATE `quest_offer_reward` SET `Emote1` = 1, `RewardText` = '$G You brought me my treasure!  What a sweetheart!: About time you showed up.  Don''t even think about stealing that treasure... it''s worthless here in Kalimdor, anyhow.;' WHERE `ID` = 25176;
UPDATE `quest_offer_reward` SET `Emote1` = 1, `RewardText` = '$g You really know how to treat a girl, you know that?  If you ever need anything...: Well, I suppose you''re not completely useless.  Now stay away from my men!;' WHERE `ID` = 25178;
UPDATE `quest_request_items` SET `EmoteOnComplete` = 25, `EmoteOnIncomplete` = 25 WHERE `ID` = 25176;
UPDATE `quest_request_items` SET `EmoteOnComplete` = 25, `EmoteOnIncomplete` = 25, `CompletionText` = '$g Has my knight in shining armor returned?: Well?;' WHERE `ID` = 25178;
