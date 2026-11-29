-- Durotar, the Dranosh'ar Blockade: who offers what at Gor the Enforcer's hut.
-- Legion (UWOW data) had the order MoP had before its fixes: The Wolf and The Kodo (25205) and Thunder Down Under (25236) needed
-- The Dranosh'ar Blockade (25196) rewarded, so a player who reached the blockade without Razor Hill's chain found Gor and Shin
-- with nothing to offer; Ignoring the Warnings (25206) followed Thunder Down Under instead of The Wolf and The Kodo; Beyond
-- Durotar (25648) needed Skull Rock (25262, PrevQuestID and 25262's NextQuestID), which is handed in to Margoz, after which
-- nothing brings the player back to Gor, so Beyond Durotar was in practice never offered.
-- Sourced: TDB 4.4.2 and 12.1.0 (25205 no addon row, 25236 PrevQuestID 0, 25206 PrevQuestID 25205); Wowhead 25206 comments
-- 2012-01-26 [+2] and reply [+2] ("Thunder Down Under is not a pre-requisite", "25205 is only pre-req"); warcraft.wiki.gg Beyond
-- Durotar infobox "previous = Ignoring the Warnings" (both TDBs have no prerequisite for 25648; the wiki is taken where they have 0).
-- Legion's quest code fills a quest's previous-quest list from its PrevQuestID and from every quest whose NextQuestID names it
-- (QuestData.cpp ~1149/1161), so 25262's NextQuestID is cleared too.
-- Unchanged: Fizzled 25260 keeps PrevQuestID 25196; 25275 keeps PrevQuestID 25267 (Legion, as both TDBs).
-- Ported-From: MoP 5.4.8 a9fbd61a, ecd053b2, c29492b4.
UPDATE `quest_template_addon` SET `PrevQuestID` = 0 WHERE `ID` IN (25205, 25236);
UPDATE `quest_template_addon` SET `PrevQuestID` = 25205 WHERE `ID` = 25206;
UPDATE `quest_template_addon` SET `PrevQuestID` = 25206 WHERE `ID` = 25648;
UPDATE `quest_template_addon` SET `NextQuestID` = 0 WHERE `ID` = 25262;
