-- Kezan: Kaja'Cola (25473) is offered only after both Good Help is Hard to Find (14069) and Trouble in the Mines (14075)
-- are handed in (KA1 row 51; MoP).
-- Legion: 25473's prevQuests are {14075 (PrevQuestID), 14069 and 14075 (their NextQuestID 25473)}, all with ExclusiveGroup 0,
-- so Player::SatisfyQuestPreviousQuest returns true at the first rewarded one (Player.cpp ~20160: ExclusiveGroup >= 0) and
-- 14069's RewardNextQuest offers 25473 at once: 14075 can be skipped.
-- Sourced: TDB 4.4.2 and TDB 12.1.0: ExclusiveGroup -14069 on 14069 and 14075 (each-from-all). The follow-up offer after a
-- turn-in is checked with CanTakeQuest (QuestHandler.cpp ~494), so 25473 comes after the second of the two.
-- Kept: Legion's PrevQuestID 14075 on 25473 (same requirement).
UPDATE `quest_template_addon` SET `ExclusiveGroup` = -14069 WHERE `ID` IN (14069, 14075);
