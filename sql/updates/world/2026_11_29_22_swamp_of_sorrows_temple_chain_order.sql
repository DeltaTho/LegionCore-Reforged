-- Swamp of Sorrows: Pool of Tears without the breadcrumb, and To Marshtide Watch / To Stonard only after the temple story.
--
-- To Marshtide Watch / To Stonard (27870 / 27871) follow Blessing of the Green Dragonflight (27914) (wiki "previous";
-- Wowhead 27914 comment 2010-12-26 [+6]): Legion's PrevQuestID 0 let Itharius offer them at the first visit.
--
-- Pool of Tears (27694) is offered to players who never met Baba Bogbrew (Wowhead 27869 2010-12-02 [+3], 27914 2011-10-10
-- [+7], 27691 2012-03-09): its PrevQuestID 27869 and 27869's NextQuestID 27694 (which adds 27869 to 27694's previous quests,
-- QuestData.cpp) go. The breadcrumb The Dragon and the Temple (27869) still closes once Pool of Tears is taken or done, and
-- Pool of Tears waits while the breadcrumb is in the log, through 27869's RewardNextQuest 27694 (Player::
-- SatisfyQuestNextChain / SatisfyQuestPrevChain); MoP needed a QUESTSTATE condition for this, Legion does not.
--
-- Both TDBs (12.1, 4.4.2) have the values overwritten here (27694 PrevQuestID 27869; no addon row, i.e. PrevQuestID 0, for
-- 27870 / 27871), but sniffs do not capture prerequisites: the cited Wowhead comments decide.
--
-- Overwrites (Legion values): quest_template_addon 27870 / 27871 PrevQuestID 0, 27694 PrevQuestID 27869, 27869 NextQuestID
-- 27694. Idempotent: absolute UPDATEs.

UPDATE `quest_template_addon` SET `PrevQuestID` = 27914 WHERE `ID` IN (27870, 27871);
UPDATE `quest_template_addon` SET `PrevQuestID` = 0 WHERE `ID` = 27694;
UPDATE `quest_template_addon` SET `NextQuestID` = 0 WHERE `ID` = 27869;
