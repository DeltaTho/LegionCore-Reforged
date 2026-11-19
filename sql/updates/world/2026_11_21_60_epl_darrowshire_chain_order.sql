-- Eastern Plaguelands, "Rewriting the Battle of Darrowshire" (27383-27392): the chain in its order.
--
-- Sourced (MoP research, dossiers\darrowshire.md F1): the wiki chain template ("Both of the following, in either order": 27384 and
-- 27392 before 27385; "All of the following, in any order": 27387-27389 before 27390); comments 2011-07-07 on 27385, 2010-11-28 [+47]
-- and 2011-09-29 [+21] on 27387 ("Pre-Q is A Strange Historian").
-- Before: Uncle Carlin 27385 opened after either of Pamela's two quests (its prevQuests are 27392 by PrevQuestID and 27384/27392 by
-- NextQuestID, any one of which counted); Chromie offered Villains/Heroes/Marauders to anyone of level 39 without A Strange Historian;
-- any one of the three opened The Battle of Darrowshire.
-- Legion's own PrevQuestID 27392 on 27385 and 27389 on 27390 stay: with the negative groups every path needs the whole group
-- (Player::SatisfyQuestPreviousQuest). The starters were already right in Legion (27385 only Pamela, 27386 only Carlin).
UPDATE `quest_template_addon` SET `ExclusiveGroup`=-27384 WHERE `ID` IN (27384,27392);
UPDATE `quest_template_addon` SET `PrevQuestID`=27386, `ExclusiveGroup`=-27387 WHERE `ID` IN (27387,27388,27389);
