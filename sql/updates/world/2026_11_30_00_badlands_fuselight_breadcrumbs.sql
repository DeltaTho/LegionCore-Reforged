-- Badlands: Fuselight, Ho! and Easily Swayed no longer need the breadcrumbs before them.
--
-- What was wrong in Legion: QuestDataStore::LoadQuests adds every PrevQuestID and every quest whose NextQuestID points at a
-- quest to that quest's prevQuests, and Player::SatisfyQuestPreviousQuest wants one of them rewarded. Fuselight, Ho! 27762 had
-- PrevQuestID 28579 and both board quests (Hero's Call 28579 / Warchief's Command 28580) carried NextQuestID 27762, so Gek
-- offered it only to a player who had handed in a board quest (the Horde's 28580 had no starter at all). To Fuselight Proper 27763
-- carried NextQuestID 27774 and Easily Swayed 27774 PrevQuestID 27763, so the zone's main chain (27774 -> 27764 ...) was locked
-- behind 27762 and its rocket at Light's Hope: a player who flew or walked in got nothing from Dolph.
-- What the player sees now: Gek offers Fuselight, Ho! from level 44 with or without a board quest; Dolph offers Easily Swayed to
-- anyone who reaches Fuselight. With a board quest in the log, handing it in at Gek still offers 27762 at once
-- (RewardNextQuest), 27762 still offers 27763 and 27763 still offers 27774.
-- Sourced: wiki 27762 "previous = Hero's Call or Warchief's Command (both optional)"; Wowhead comments 2011-03-12 [+5],
--   2013-10-21 [+1] (27762 without a board quest), 2011-12-09 [+15] and its repeats on 28579 / 28580 (Easily Swayed without any
--   prerequisite); MoP dossier fuselight F-CHAIN-1.
-- Not needed in Legion (MoP added accept conditions for it): a breadcrumb closes by itself once its target was taken, because
--   Player::SatisfyQuestNextChain refuses a quest whose RewardNextQuest (28579/28580 -> 27762, 27763 -> 27774) is in the log or
--   rewarded; an abandoned target brings it back.
-- Ported-From: MoP 5.4.8 6e1848c4 "DB/Quest: Make the Badlands board quests and To Fuselight Proper optional"
-- Legion rows overwritten: quest_template_addon 28579.NextQuestID 27762 -> 0, 28580.NextQuestID 27762 -> 0,
--   27763.NextQuestID 27774 -> 0, 27762.PrevQuestID 28579 -> 0, 27774.PrevQuestID 27763 -> 0 (the links above; nothing else
--   reads them). 27763 keeps PrevQuestID 27762 (offered by Eddie after the rocket, as on MoP); 27762.NextQuestID 27763 stays.
-- Idempotent: absolute UPDATEs.

UPDATE `quest_template_addon` SET `NextQuestID` = 0 WHERE `ID` IN (28579, 28580, 27763);
UPDATE `quest_template_addon` SET `PrevQuestID` = 0 WHERE `ID` IN (27762, 27774);
