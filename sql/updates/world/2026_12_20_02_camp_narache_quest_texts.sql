-- Camp Narache: the givers talk while the quest text shows, and the progress window has its line.
--
-- (a) quest_details. Legion has rows for 14449 (talk) and, with no emote, 14459 14460 14461 23733 24861 (VerifiedBuild 15595, a
-- 4.3.4 sniff); the other six chain quests have none. Sourced: TDB 12.1 quest_details on all twelve (VerifiedBuild 39804/41079,
-- later sniffs; = TDB 4.4.2): Emote1 0 / Emote2 talk (1); 14449 talk/talk; 24215 point (25)/talk. Overwrites Legion's 15595 rows
-- of 14459 14460 14461 23733 24861 (0/0 -> 0/1) and 14449's Emote2 0 -> 1 (Emote1 talk kept).
-- (b) quest_request_items. Legion has none for 14452 14455 14459 14461 24852 24861, so an ender spoken to before the quest is
-- done opens an empty progress window (PlayerMenu::SendQuestGiverRequestItems sends the packet for an incomplete quest with
-- whatever text there is). Sourced: TDB 4.4.2 quest_request_items; Wowhead MoP Classic shows the same lines on 14452 14455 24852
-- 24861, the wiki on 14459 14461. 14456 and 14460 (Legion's own rows, = TDB 12.1, with frFR) are not touched. No frFR text is
-- known for the six new lines (quest_request_items_locale has none): a French client shows them in English.
DELETE FROM `quest_details` WHERE `ID` IN (14449, 14452, 14455, 14456, 14458, 14459, 14460, 14461, 23733, 24215, 24852, 24861);
INSERT INTO `quest_details` (`ID`, `Emote1`, `Emote2`, `Emote3`, `Emote4`, `EmoteDelay1`, `EmoteDelay2`, `EmoteDelay3`, `EmoteDelay4`, `VerifiedBuild`) VALUES
(14449, 1, 1, 0, 0, 0, 0, 0, 0, 0),
(14452, 0, 1, 0, 0, 0, 0, 0, 0, 0),
(14455, 0, 1, 0, 0, 0, 0, 0, 0, 0),
(14456, 0, 1, 0, 0, 0, 0, 0, 0, 0),
(14458, 0, 1, 0, 0, 0, 0, 0, 0, 0),
(14459, 0, 1, 0, 0, 0, 0, 0, 0, 0),
(14460, 0, 1, 0, 0, 0, 0, 0, 0, 0),
(14461, 0, 1, 0, 0, 0, 0, 0, 0, 0),
(23733, 0, 1, 0, 0, 0, 0, 0, 0, 0),
(24215, 25, 1, 0, 0, 0, 0, 0, 0, 0),
(24852, 0, 1, 0, 0, 0, 0, 0, 0, 0),
(24861, 0, 1, 0, 0, 0, 0, 0, 0, 0);
-- (c) quest_offer_reward 24215 Emote1 0 -> 1 (talk): TDB 12.1 = TDB 4.4.2 (re-read from the dumps), Legion has 0/0/0/0.
UPDATE `quest_offer_reward` SET `Emote1` = 1 WHERE `ID` = 24215 AND `Emote1` = 0;
DELETE FROM `quest_request_items` WHERE `ID` IN (14452, 14455, 14459, 14461, 24852, 24861);
INSERT INTO `quest_request_items` (`ID`, `EmoteOnComplete`, `EmoteOnIncomplete`, `EmoteOnCompleteDelay`, `EmoteOnIncompleteDelay`, `CompletionText`, `VerifiedBuild`) VALUES
(14452, 0, 0, 0, 0, 'Get in there, $n! We won''t let any past. I want you in the midst of them, scattering them left and right!', 0),
(14455, 0, 0, 0, 0, 'The roots still thrive.  You must stop as many of the thorncallers as you can.', 0),
(14459, 0, 0, 0, 0, 'I can still see many of them from here, $n.  More should fall.', 0),
(14461, 0, 0, 0, 0, 'Have all the troughs been burned?', 0),
(24852, 0, 0, 0, 0, 'Not enough have returned, $n. Return and free more of our people. Be brave!', 0),
(24861, 0, 6, 0, 0, 'Do not be shy, $n. I am honored to have you lay the final offering.', 0);
