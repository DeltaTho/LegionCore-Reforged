-- Burning Steppes: Oralius / Kibler do not offer The Bogpaddle Bullet while the capital's breadcrumb to Bogpaddle is in the log.
--
-- What was wrong in Legion: The Bogpaddle Bullet 28569 (Alliance, Oralius 9177) / 28570 (Horde, Kibler 10260) could be held
-- together with Hero's Call: Swamp of Sorrows! 28675 / Warchief's Command: Swamp of Sorrows! 28677, two breadcrumbs to the same
-- Maliciously Delicious 27587.
-- What the player sees now: while 28675 / 28677 is in his log (taken or complete), the Bullet is not offered.
-- Already in Legion (no row needed): the Bullet closes once Maliciously Delicious is taken or done, through its RewardNextQuest
--   27587 (Player::SatisfyQuestNextChain), and Maliciously Delicious waits while a breadcrumb is in the log (SatisfyQuestPrevChain).
-- Sourced: Wowhead comments 28570 2011-11-19 [+10] and replies, 28675 2011-01-27, wiki 28675: not two breadcrumbs of one faction
--   at once; two "did both" reports keep the second open after the first is handed in (so no positive ExclusiveGroup, which
--   both TDBs have).
-- Legion translation: MoP's QUESTSTATE 47 mask 10 ("in the log") is QUESTTAKEN 9 or QUEST_COMPLETE 28 in Legion, both negated.
-- Not here (Swamp of Sorrows, hand-off): the reverse rows on 28675 / 28677, and Maliciously Delicious needing no breadcrumb
--   (Legion: 27587 PrevQuestID 28569 plus the four breadcrumbs' NextQuestID 27587).
-- Ported-From: MoP 5.4.8 d259123e (Burning Steppes rows only).
-- Legion rows removed or overwritten: none (no source-19 conditions on 28569 / 28570).
-- Idempotent: DELETE + INSERT.

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 19 AND `SourceEntry` IN (28569, 28570);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(19, 0, 28569, 0, 0,  9, 0, 28675, 0, 0, 1, 0, '', 'The Bogpaddle Bullet (A) - not while Hero''s Call: Swamp of Sorrows! is taken'),
(19, 0, 28569, 0, 0, 28, 0, 28675, 0, 0, 1, 0, '', 'The Bogpaddle Bullet (A) - not while Hero''s Call: Swamp of Sorrows! is complete'),
(19, 0, 28570, 0, 0,  9, 0, 28677, 0, 0, 1, 0, '', 'The Bogpaddle Bullet (H) - not while Warchief''s Command: Swamp of Sorrows! is taken'),
(19, 0, 28570, 0, 0, 28, 0, 28677, 0, 0, 1, 0, '', 'The Bogpaddle Bullet (H) - not while Warchief''s Command: Swamp of Sorrows! is complete');
