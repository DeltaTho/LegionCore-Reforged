-- Kezan (KA2, MoP ledger 54): Megs' spare Keys to the Hot Rod (28607) can be had again, only without the keys.
--
-- Legion: 28607 is one-time (SpecialFlags 0) and offered with the keys in the bags. A player who loses the keys after
-- using it once can never drive the Hot Rod again (14121 Robbing Hoods needs it).
-- Sourced: Wowhead 28607 2011-11-16 [+3] and reply ("[Repeatable] quest", taken after deleting the keys).
-- Ours: offered only without item 46856 in bags or bank (CONDITION_ITEM, value3 1 = bank too, negated). MoP's second
-- condition (QUESTSTATE 47, which Legion does not have) is replaced by Legion's own PrevQuestID 14071 (rewarded), kept.
UPDATE `quest_template_addon` SET `SpecialFlags` = `SpecialFlags` | 1 WHERE `ID` = 28607;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 19 AND `SourceGroup` = 0 AND `SourceEntry` = 28607 AND `SourceId` = 0
  AND `ElseGroup` = 0 AND `ConditionTypeOrReference` = 2 AND `ConditionValue1` = 46856;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(19, 0, 28607, 0, 0, 2, 0, 46856, 1, 1, 1, 0, '', 'The Keys to the Hot Rod: only without Keys to the Hot Rod (bags or bank)');
