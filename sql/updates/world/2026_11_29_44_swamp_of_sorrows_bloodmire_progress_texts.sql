-- Swamp of Sorrows, Joanna Blueheart's battle quests: progress texts and emotes.
--
-- What was wrong in Legion: six of Joanna's quests have no quest_request_items row (no progress text when a player talks to
-- her before finishing), and Cutting Supply 27851 has emotes 0 / 0. Ruag's six Horde quests already have their sniffed rows
-- (VerifiedBuild 32750, the same texts as TDB 4.4.2): kept untouched.
--
-- Sourced: TDB 4.4.2 quest_request_items (texts, EmoteOnComplete, EmoteOnIncomplete) for 27795, 27821, 27822, 27843, 27845,
-- 27849, and the emotes 25 / 25 of 27851 (MoP cd591c67 carried the same).
-- No frFR rows are added (Legion has a frFR row for 27851 only); the new rows have no BroadcastText id in this table.
-- Overwrites quest_request_items 27851 EmoteOnComplete / EmoteOnIncomplete 0 / 0 -> 25 / 25.

DELETE FROM `quest_request_items` WHERE `ID` IN (27795,27821,27822,27843,27845,27849);
INSERT INTO `quest_request_items` (`ID`,`EmoteOnComplete`,`EmoteOnIncomplete`,`EmoteOnCompleteDelay`,`EmoteOnIncompleteDelay`,`CompletionText`,`VerifiedBuild`) VALUES
(27795,0,25,0,0,'There''s still too many out there. Those knights need help.',0),
(27821,0,25,0,0,'I''m pretty sure you still have some slaying to do.',0),
(27822,0,0,0,0,'Have you taken care of those peons?',0),
(27843,0,0,0,0,'Is there a problem, $n?',0),
(27845,0,0,0,0,'It''s a grim task, I know. But one worth doing.',0),
(27849,0,25,0,0,'Remember what I said, $n. Surgical.',0);
UPDATE `quest_request_items` SET `EmoteOnComplete`=25, `EmoteOnIncomplete`=25 WHERE `ID`=27851;
