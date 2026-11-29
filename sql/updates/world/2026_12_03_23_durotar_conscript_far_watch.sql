-- Durotar: Conscript of the Horde (840, Takrin Pathseeker at Razor Hill) is one of three breadcrumbs to Kargal Battlescar at
-- Far Watch, with Preserving the Barrens (26642) and Warchief's Command: Northern Barrens! (28494).
-- Legion: 840 pointed at Crossroads Conscription (842: no starter, its ender Kargal's neighbour 3338 is a leftover), so 840 was
-- not among In Defense of Far Watch's (871) prerequisites (QuestData.cpp: a NextQuestID adds its quest to the target's
-- prevQuests; 871 had 26642 and 28494 only): Kargal's RewardNextQuest 871 at the 840 hand-in failed CanTakeQuest and a player
-- who came with 840 alone was never offered 871. All three could also be taken and handed in for three times the XP.
-- Sourced: TDB 4.4.2 (840, 26642, 28494 all NextQuestID 871 and ExclusiveGroup 840); Wowhead MoP Series lists the three as
-- alternatives. As MoP 84a574ab.
-- After this: 871 needs any one of the three rewarded (positive group: SatisfyQuestPreviousQuest returns on the first one);
-- taking one closes the other two (SatisfyQuestExclusiveGroup: none of the others may be in the log or rewarded). 26642 and
-- 28494 are Barrens/Orgrimmar quests (MoP plan R7: shipped with 840, the group does nothing otherwise); their other columns
-- are unchanged. 842 keeps PrevQuestID 840 (dead quest, nothing offers it).
UPDATE `quest_template_addon` SET `NextQuestID` = 871, `ExclusiveGroup` = 840 WHERE `ID` = 840;
UPDATE `quest_template_addon` SET `ExclusiveGroup` = 840 WHERE `ID` IN (26642, 28494);
