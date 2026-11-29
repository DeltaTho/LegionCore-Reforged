-- Durotar, Sen'jin Village: Riding On (25171) only after both Purge the Valley (25168) and The War of Northwatch Aggression (25169),
-- which are taken side by side after Breaking the Chain (25167).
-- Legion before: 25168 NextQuestID 25171, 25169 NextQuestID 0, no group: 25171 needed only 25168.
-- Sourced: Wowhead 25171 2011-05-24 [+8]; both TDBs (group -25168). Ours (MoP 3db99489): both point at 25171 rather than the TDBs'
-- 25168 -> 25169, because Legion's SatisfyQuestPreviousQuest (Player.cpp:20148) stops at the first rewarded prevQuests entry and,
-- for a negative group, demands every other member rewarded: 25168 in 25169's list would make 25169 demand itself. With these rows
-- 25171's list is {25168, 25168, 25169} (both needed), 25169's stays {25167}.
UPDATE `quest_template_addon` SET `NextQuestID` = 25171, `ExclusiveGroup` = -25168 WHERE `ID` IN (25168, 25169);
