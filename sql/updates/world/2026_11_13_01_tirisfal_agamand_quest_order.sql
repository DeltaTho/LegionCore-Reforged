-- Tirisfal Glades: The Family Crypt no longer needs its breadcrumb, The Mills Overrun and Deaths in the Family follow it, and Speak with Sevren follows both
-- Coleman Farthing offered The Mills Overrun (25004) and Deaths in the Family (25029) at once, and Speak with Sevren (25005) too, though
-- it starts with "I have destroyed the remains you've given me" and hands over Devlin's Remains. Both TDBs (Cataclysm Classic 4.4.2 and
-- retail 12.1.0) have the same rows for both quests: PrevQuestID 25003 (The Family Crypt), NextQuestID 25005, ExclusiveGroup -25004.
-- In Legion's core (Player::SatisfyQuestPreviousQuest) the negative group makes 25005 wait until every quest of the group is rewarded;
-- SatisfyQuestExclusiveGroup ignores groups <= 0, so 25004 and 25029 stay available together.
-- Overwrites Legion's quest_template_addon PrevQuestID 0 -> 25003, NextQuestID 0 -> 25005, ExclusiveGroup 0 -> -25004 of 25004 and 25029.
UPDATE `quest_template_addon` SET `PrevQuestID` = 25003, `NextQuestID` = 25005, `ExclusiveGroup` = -25004 WHERE `ID` IN (25004, 25029);

-- The Family Crypt (25003) needed Head for the Mills (25031): PrevQuestID 25031, and 25031 NextQuestID 25003. Both TDBs have 25031 only
-- as a breadcrumb (BreadcrumbForQuestId 25003) and no other link, so a player who skipped it, and now also The Mills Overrun and Deaths
-- in the Family, got nothing from Coleman. 25031 keeps its RewardNextQuest 25003 (Coleman offers The Family Crypt at its turn-in).
-- Overwrites Legion's quest_template_addon 25003 PrevQuestID 25031 -> 0 and 25031 NextQuestID 25003 -> 0.
UPDATE `quest_template_addon` SET `PrevQuestID` = 0 WHERE `ID` = 25003;
UPDATE `quest_template_addon` SET `NextQuestID` = 0 WHERE `ID` = 25031;

-- The breadcrumb closes once The Family Crypt is taken or done. Legion has no BreadcrumbForQuestId, and a positive exclusive group would
-- block 25003 once 25031 is rewarded (SatisfyQuestExclusiveGroup counts rewarded quests): a quest-accept condition instead (ours, the
-- Legion form of the breadcrumb rule). Player::CanTakeQuest and the quest-giver mark both read source 19.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 19 AND `SourceGroup` = 0 AND `SourceEntry` = 25031;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(19, 0, 25031, 0, 0, 14, 0, 25003, 0, 0, 0, 0, '', 'Head for the Mills - only while The Family Crypt is neither taken nor done (breadcrumb)');
