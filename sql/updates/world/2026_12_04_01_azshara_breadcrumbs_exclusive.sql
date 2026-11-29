-- Durotar: Beyond Durotar (25648, Gor the Enforcer, to Ag'tor Bloodfist) is not offered to a player who has taken or
-- finished Warchief's Command: Azshara! (28496, the Warchief's Command boards, to Labor Captain Grabbit). One way only:
-- 28496 stays open after 25648, since 28496 is the only non-goblin way into Runaway Shredder! (14129; prevQuests 25275 or
-- 28496 through 28496's NextQuestID, QuestData.cpp:1152-1162) and the Labor Captain's chain after it.
--
-- Legion had nothing keeping 25648 from a player with 28496. Sourced: Wowhead 25648, 2011-05-30 [+15] "You can't get this
-- quest if you already have 'Warchief's Command: Azshara'"; 2012-04-22 [+5] "This offers the same xp and rep as quest 28496".
-- Nothing says 28496 is withheld after 25648. 25648 unlocks nothing (NextQuestID 0, no quest names it as a prerequisite).
--
-- CONDITION_SOURCE_TYPE_QUEST_ACCEPT (19) on 25648, three negated rows in ElseGroup 0 (all must hold), read in
-- ConditionMgr.cpp: CONDITION_QUESTTAKEN (9) is true only for QUEST_STATUS_INCOMPLETE, CONDITION_QUEST_COMPLETE (28) for
-- complete but not rewarded, CONDITION_QUESTREWARDED (8) for rewarded; together they cover every state of 28496 but "none"
-- (it has no timer, so it cannot be failed). Player::SatisfyQuestConditions refuses the accept, and the questgiver status
-- loop (Player.cpp:22083) checks the same QUEST_ACCEPT conditions, so Gor shows no "!" for it either: no QUEST_SHOW_MARK
-- (20) rows needed.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 19 AND `SourceGroup` = 0 AND `SourceEntry` = 25648 AND `SourceId` = 0
    AND `ElseGroup` = 0 AND `ConditionTypeOrReference` IN (8, 9, 28) AND `ConditionValue1` = 28496;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`,
    `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(19, 0, 25648, 0, 0, 9, 0, 28496, 0, 0, 1, 0, '', 'Beyond Durotar - not while Warchief''s Command: Azshara! is in progress'),
(19, 0, 25648, 0, 0, 28, 0, 28496, 0, 0, 1, 0, '', 'Beyond Durotar - not while Warchief''s Command: Azshara! is complete'),
(19, 0, 25648, 0, 0, 8, 0, 28496, 0, 0, 1, 0, '', 'Beyond Durotar - not after Warchief''s Command: Azshara! is turned in');
