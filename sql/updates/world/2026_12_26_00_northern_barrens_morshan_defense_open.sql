-- Northern Barrens: Mor'shan Defense (13612) is offered to every Horde player who reaches Kadrak at the Mor'shan Rampart,
-- however he got there (on foot, by Kulg's "To The Ramparts!" or from the Warchief's Command board).
-- Legion loads PrevQuestID and every other quest's NextQuestID into one any-of list: 13612 needed the disabled 6541, the
-- board quest 28493 or Thork's retired 28876 rewarded, so a player arriving on foot or by Kulg's 13866 was never offered it.
-- The breadcrumbs keep closing once 13612 is taken (their RewardNextQuest 13612, Player::SatisfyQuestNextChain), and
-- 13612 waits while one of them is still in the log, as a breadcrumb should; 13866 gets the same RewardNextQuest.
-- Thork no longer offers 28876 (removed in 4.1); Kadrak still takes it from players who carry it.

-- 13612: no required previous quest (was the disabled 6541).
UPDATE `quest_template_addon` SET `PrevQuestID`=0 WHERE `ID`=13612 AND `PrevQuestID` IN (0,6541);
-- 28493 / 28876 no longer make 13612 require them (RewardNextQuest 13612 stays: they close once 13612 is taken).
UPDATE `quest_template_addon` SET `NextQuestID`=0 WHERE `ID` IN (28493,28876) AND `NextQuestID` IN (0,13612);
-- 13866 To The Ramparts!: Kadrak offers 13612 at its turn-in; Kulg stops offering 13866 once 13612 is taken.
UPDATE `quest_template` SET `RewardNextQuest`=13612 WHERE `ID`=13866 AND `RewardNextQuest` IN (0,13612);
-- 28876: Thork no longer offers it.
DELETE FROM `creature_queststarter` WHERE `id`=3429 AND `quest`=28876;
