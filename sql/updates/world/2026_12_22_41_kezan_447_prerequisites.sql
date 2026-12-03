-- Kezan: 447 (14125) is offered only once all four heist quests are handed in (Robbing Hoods 14121, The Great Bank Heist 14122,
-- Waltz Right In 14123, Liberate the Kaja'mite 14124).
--
-- Legion: 14121/14122 ExclusiveGroup 0, 14123/14124 -14123, 14125 PrevQuestID 14124. Player::SatisfyQuestPreviousQuest
-- (Player.cpp:20148) walks 14125's prevQuests (its PrevQuestID plus every quest whose NextQuestID is 14125) and returns true on the
-- first rewarded one whose group is >= 0: Sassy offers 447 as soon as Robbing Hoods or the Bank Heist alone is handed in.
-- Sourced: TDB 4.4.2 and 12.1 quest_template_addon: 14121-14124 ExclusiveGroup -14124, NextQuestID 14125; 14125 PrevQuestID 0
-- (MoP has the same grouping under -14121). Ours: nothing.
-- NOTE for the orchestrator: 14121-14123 are scope KB2's quests; this file owns the four rows so that one file sets the group.
UPDATE `quest_template_addon` SET `ExclusiveGroup`=-14124 WHERE `ID` IN (14121,14122,14123,14124);
UPDATE `quest_template_addon` SET `PrevQuestID`=0 WHERE `ID`=14125;
