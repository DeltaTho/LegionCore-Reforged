-- Arathi Highlands: Captain Nials at Refuge Pointe offers Northfold Manor (26093) to any Alliance player who reaches him, so his
-- chain (Northfold Manor -> Stromgarde Badges) is open without the Wetlands breadcrumb. The Alliance twin of
-- 2026_11_16_89 (First Blood).
-- Legion: 26093 has PrevQuestID 26139 (Into Arathi, the end of the Wetlands chain from Thargas at Dun Modr), and both 26139 and
-- 28573 (Hero's Call: Arathi Highlands!) point NextQuestID at it, so Northfold Manor needs one of them rewarded (QuestData.cpp
-- builds its prerequisites from PrevQuestID and every NextQuestID naming it; Player::SatisfyQuestPreviousQuest). 28573 has no
-- starter in Legion, so only a player who did the Wetlands chain could get Northfold Manor and Stromgarde Badges.
-- Sources: warcraft.wiki.gg Northfold Manor: "Previous: none", with the breadcrumbs listed as leading to it. The TDBs gate it:
-- 4.4.2 and 12.1.0 give Into Arathi NextQuestID 26093 (ExclusiveGroup 26139), which in TrinityCore too makes 26139 a
-- prerequisite. The gate is dropped deliberately (ours): 28573 cannot be started in Legion, and the same ruling opened First
-- Blood (2026_11_16_89, d5e6f13a).
-- Kept from Legion: RewardNextQuest 26093 on both breadcrumbs (a breadcrumb is refused once Northfold Manor is taken or done,
-- Player::SatisfyQuestNextChain; one already held can still be handed in to Nials, who then offers Northfold Manor), Into
-- Arathi's own prerequisite 26128, and 26093 -> 26095.
-- Overwrites Legion rows: quest_template_addon 26093 PrevQuestID 26139 -> 0; 26139 and 28573 NextQuestID 26093 -> 0.
UPDATE `quest_template_addon` SET `PrevQuestID`=0 WHERE `ID`=26093;
UPDATE `quest_template_addon` SET `NextQuestID`=0 WHERE `ID` IN (26139,28573);
