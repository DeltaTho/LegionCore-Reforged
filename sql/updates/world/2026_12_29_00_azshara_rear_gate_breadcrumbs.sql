-- Azshara, Orgrimmar Rear Gate: Runaway Shredder! (14129) is offered to a Horde character who walks up to Labor Captain
-- Grabbit; the board quest (28496) and the goblin report (25275) stay breadcrumbs to it, not requirements.
-- MoP: (2026_12_14_21), final state, reduced to what 7.3.5 itself supports.
--
-- Legion before this file (verified 2026-12-09): 14129 PrevQuestID 25275 and 28496 / 25275 NextQuestID 14129, so 14129 needed
-- 25275 or 28496 rewarded (QuestData.cpp:1140-1162, Player::SatisfyQuestPreviousQuest): a non-goblin who came through Beyond
-- Durotar, or straight from Durotar, got nothing from Grabbit until he fetched the board quest in Orgrimmar.
-- Sourced: 7.3.5 quest line 500 starts at 14129 and omits both breadcrumbs (F2 dossier); both TDBs give 14129 no
-- previous quest. The two exclusion rules below are ported on the user's/orchestrator's ruling (ExclusiveGroup and accept
-- conditions are not sniffable, so the TDBs' silence is no evidence that 7.3.5 differs; no source shows 7.3.5 behaving
-- otherwise): 25648 and the board quest 28496 exclude each other both ways (Legion had the 25648 half), and 28496 goes
-- away once 14117/14118/14127 are started. Wowhead 28496 2012-02-12 [+3], 25648 2011-05-30 [+15], 28496 2012-09-04 [+6].
--
-- Legion mechanism (no BreadcrumbForQuestId column): RewardNextQuest 14129 on 25275 / 28496 stays, which is Legion's own
-- breadcrumb rule: Player::SatisfyQuestNextChain stops offering them once 14129 is taken or done, and
-- Player::SatisfyQuestPrevChain holds 14129 back while one of them is in the log (both are handed in to Grabbit himself).
-- Legion rows overwritten: quest_template_addon 14129 PrevQuestID 25275 -> 0; 25275 and 28496 NextQuestID 14129 -> 0.
-- Kept: 25275 PrevQuestID 25267, ExclusiveGroup 25275 on 25275 / 28496, the three source-19 rows on 25648 (not touched).
-- Added: source-19 rows on 28496 (no Legion rows existed): the mirror of the three on 25648, and three QUEST_NONE rows.
UPDATE `quest_template_addon` SET `PrevQuestID` = 0 WHERE `ID` = 14129 AND `PrevQuestID` = 25275;
UPDATE `quest_template_addon` SET `NextQuestID` = 0 WHERE `ID` IN (25275, 28496) AND `NextQuestID` = 14129;

-- Reverse half of the exclusion: no 28496 after 25648 (taken, complete or rewarded), the mirror of Legion's three rows on
-- 25648 (ElseGroup 0, negated 8 / 9 / 28), and no 28496 once one of Ag'tor's quests is started (CONDITION_QUEST_NONE 14:
-- status NONE only, so abandoning brings it back). Nothing depends on 28496 any more, so this hides a pointer, never a chain.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 19 AND `SourceGroup` = 0 AND `SourceEntry` = 28496 AND `SourceId` = 0
    AND `ElseGroup` = 0 AND ((`ConditionTypeOrReference` IN (8, 9, 28) AND `ConditionValue1` = 25648)
    OR (`ConditionTypeOrReference` = 14 AND `ConditionValue1` IN (14117, 14118, 14127)));
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`,
    `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(19, 0, 28496, 0, 0, 8, 0, 25648, 0, 0, 1, 0, '', 'Warchief''s Command: Azshara! - Beyond Durotar not rewarded'),
(19, 0, 28496, 0, 0, 9, 0, 25648, 0, 0, 1, 0, '', 'Warchief''s Command: Azshara! - Beyond Durotar not taken'),
(19, 0, 28496, 0, 0, 28, 0, 25648, 0, 0, 1, 0, '', 'Warchief''s Command: Azshara! - Beyond Durotar not complete'),
(19, 0, 28496, 0, 0, 14, 0, 14117, 0, 0, 0, 0, '', 'Warchief''s Command: Azshara! - The Eyes of Ashenvale not started'),
(19, 0, 28496, 0, 0, 14, 0, 14118, 0, 0, 0, 0, '', 'Warchief''s Command: Azshara! - Venison for the Troops not started'),
(19, 0, 28496, 0, 0, 14, 0, 14127, 0, 0, 0, 0, '', 'Warchief''s Command: Azshara! - Return of the Highborne? (orders) not started');
