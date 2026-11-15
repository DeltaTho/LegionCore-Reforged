-- Arathi Highlands: Horde players can take First Blood (26022) at Galen's Fall without having carried a Warchief's Command
-- breadcrumb, so the Galen's Fall chain can be started at all.
-- Legion: 26022 has PrevQuestID 28572, and both Warchief's Command: Arathi Highlands! quests (28572 from the capital boards,
-- 28619 from the Hillsbrad boards) point NextQuestID at it, so First Blood needs one of them rewarded (QuestData.cpp builds its
-- prerequisites from PrevQuestID and every NextQuestID naming it; Player::SatisfyQuestPreviousQuest). Neither breadcrumb has a
-- starter in Legion (gameobject_queststarter has no row for 28572 or 28619), so First Blood was never offered.
-- As MoP's data has it (26022 without a prerequisite, NextQuestID 0 on both breadcrumbs; no MoP fix changed it, and its audit
-- left "First Blood may be blocked" open for Arathi). Ours in Legion: a breadcrumb is optional by design. Kept from Legion:
-- RewardNextQuest 26022 on both breadcrumbs, so a breadcrumb is still refused once First Blood is taken
-- (Player::SatisfyQuestNextChain). Legion has ExclusiveGroup 0 on both (MoP: 28572); the Tarren Mill section's file sets that.
UPDATE `quest_template_addon` SET `PrevQuestID`=0 WHERE `ID`=26022;
UPDATE `quest_template_addon` SET `NextQuestID`=0 WHERE `ID` IN (28572,28619);
