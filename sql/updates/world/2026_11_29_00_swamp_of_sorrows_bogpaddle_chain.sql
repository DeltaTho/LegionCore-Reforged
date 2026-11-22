-- Swamp of Sorrows: Bogpaddle opens without a breadcrumb, one breadcrumb at a time, and the camp's quests in their order.
--
-- What was wrong in Legion [V world_legion, QuestData.cpp 1072-1146, Player.cpp 19972-20273]:
-- - Maliciously Delicious 27587 needed a breadcrumb rewarded: its PrevQuestID 28569 (Legion only) plus NextQuestID 27587 on
--   The Bogpaddle Bullet 28569 / 28570 and Hero's Call 28675 / Warchief's Command 28677 put the four into its prevQuests, and
--   SatisfyQuestPreviousQuest wants one of them rewarded. A player who walked or flew in never started Bogpaddle, and with it
--   Crazy Larry, the cannons and Baba Bogbrew.
-- - Warchief's Command: Swamp of Sorrows! 28677 had no giver at all; Hero's Call 28675 was missing on Ironforge's board.
-- - Hero's Call / Warchief's Command could be held together with The Bogpaddle Bullet (two breadcrumbs to one quest).
-- - Mostly Harmless 27536, Croc-Out 27656 and Tastes Like Strider 27663 were offered before Maliciously Delicious; Kill Gil
--   27598 and Can't Take It With Them 27599 to anyone who walked up to Crazy Larry; Crazy Larry 27597 after Croc-Out alone
--   (Legion's PrevQuestID 27656) and In With a Bang 27600 after Can't Take It With Them alone (PrevQuestID 27599).
-- What the player sees now: Silversnap offers Maliciously Delicious with or without a breadcrumb; a held Bullet hides the
--   capital's breadcrumb (and the Burning Steppes port's 2026_11_27_44 does the reverse); every breadcrumb closes once
--   Maliciously Delicious is taken (already so: their RewardNextQuest 27587, Player::SatisfyQuestNextChain), and Maliciously
--   Delicious waits while a breadcrumb is in the log (SatisfyQuestPrevChain: hand it in, Silversnap then offers the quest);
--   27536 / 27656 / 27663 after 27587; Crazy Larry only after BOTH 27536 and 27656; 27598 / 27599 only after Crazy Larry;
--   In With a Bang only after BOTH 27598 and 27599.
-- Sourced: wiki Template:Bogpaddle and quest boxes (27587 "previous: Bullet or Hero's Call or Warchief's Command (all
--   optional)"; 27536 / 27656 / 27663 previous = 27587; 27597 previous = 27536 and 27656; 27598 / 27599 previous = 27597;
--   27600 previous = 27598 and 27599); comments 28675 2010-12-19 (no breadcrumb, whole zone done), 28570 2011-11-19 [+10] and
--   replies, 28675 2011-01-27, 27536 2011-12-17 [+20], 27598 reply [+22]; TDB 12.1.0 and 4.4.2 gameobject_queststarter
--   (207320, 28675), (207324, 28677), (207325, 28677), as the EPL and Searing Gorge ports added theirs.
-- Ours: the encoding. Negative ExclusiveGroups (-27536, -27598) = "every member rewarded" in SatisfyQuestPreviousQuest; the
--   TDBs' positive groups would make each pair mutually exclusive. No positive group on the breadcrumbs ("did both" reports).
--   QUESTSTATE "in the log" is QUESTTAKEN 9 or QUEST_COMPLETE 28 in Legion (28569 / 28570 are complete on accept).
-- Kept from Legion: 27597's own PrevQuestID 27656 and 27600's PrevQuestID 27599 (with the groups they now mean "both");
--   the starters (Silversnap alone gives 27597, Crazy Larry alone gives 27740: MoP had to delete extra ones, Legion never had
--   them); RewardNextQuest on every link.
-- Legion rows overwritten (reason): quest_template_addon 28569 / 28570 / 28675 / 28677 NextQuestID 27587 -> 0 and 27587
--   PrevQuestID 28569 -> 0 (they made a breadcrumb mandatory); 27536 / 27656 PrevQuestID 0 -> 27587, ExclusiveGroup 0 -> -27536;
--   27598 / 27599 PrevQuestID 0 -> 27597, ExclusiveGroup 0 -> -27598; 27663 PrevQuestID 0 -> 27587. Nothing deleted
--   (no source-19 rows existed on 28675 / 28677).
-- Not here: the source-19 rows on 28569 / 28570 (Burning Steppes port, 2026_11_27_44, which deletes and re-inserts all of
--   them: this file must not add any there).
-- Ported-From: MoP 5.4.8 d259123e (Swamp of Sorrows rows).
-- Idempotent: absolute UPDATEs, DELETE + INSERT.

UPDATE `quest_template_addon` SET `NextQuestID` = 0 WHERE `ID` IN (28569, 28570, 28675, 28677);
UPDATE `quest_template_addon` SET `PrevQuestID` = 0 WHERE `ID` = 27587;

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 19 AND `SourceEntry` IN (28675, 28677);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(19, 0, 28675, 0, 0,  9, 0, 28569, 0, 0, 1, 0, '', 'Hero''s Call: Swamp of Sorrows! - not while The Bogpaddle Bullet (A) is taken'),
(19, 0, 28675, 0, 0, 28, 0, 28569, 0, 0, 1, 0, '', 'Hero''s Call: Swamp of Sorrows! - not while The Bogpaddle Bullet (A) is complete'),
(19, 0, 28677, 0, 0,  9, 0, 28570, 0, 0, 1, 0, '', 'Warchief''s Command: Swamp of Sorrows! - not while The Bogpaddle Bullet (H) is taken'),
(19, 0, 28677, 0, 0, 28, 0, 28570, 0, 0, 1, 0, '', 'Warchief''s Command: Swamp of Sorrows! - not while The Bogpaddle Bullet (H) is complete');

DELETE FROM `gameobject_queststarter` WHERE (`id`, `quest`) IN ((207320, 28675), (207324, 28677), (207325, 28677));
INSERT INTO `gameobject_queststarter` (`id`, `quest`) VALUES
(207320, 28675),
(207324, 28677),
(207325, 28677);

UPDATE `quest_template_addon` SET `PrevQuestID` = 27587, `ExclusiveGroup` = -27536 WHERE `ID` IN (27536, 27656);
UPDATE `quest_template_addon` SET `PrevQuestID` = 27587 WHERE `ID` = 27663;
UPDATE `quest_template_addon` SET `PrevQuestID` = 27597, `ExclusiveGroup` = -27598 WHERE `ID` IN (27598, 27599);
