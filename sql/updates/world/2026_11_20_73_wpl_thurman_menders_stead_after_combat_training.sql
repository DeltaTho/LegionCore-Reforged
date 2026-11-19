-- Western Plaguelands: Thurman Grant offers The Menders' Stead 27233 (Alliance breadcrumb) after Combat Training 27174, not from
-- the first visit.
--  * Legion: 27233 had PrevQuestID 0, so every Thurman Grant 45165 offered it at once, before the Chillwind Camp quests (Alliance
--    Andorhal walk M2). Both TDBs and mop_world have 0 too, with no condition.
--  * Sourced: Wowhead (27233, 2011-12-31): "Complete the quests in chillwind camp to unlock this one"; the wiki's chain puts it
--    right after Combat Training 27174 (Thurman starts and ends 27174 too). Ours: expressing it as PrevQuestID 27174.
--  * ExclusiveGroup 26952 (2026_11_20_60, one Menders' Stead breadcrumb per character) and NextQuestID 26999 are unchanged.
--  * Legion row overwritten: quest_template_addon 27233 PrevQuestID 0.
UPDATE `quest_template_addon` SET `PrevQuestID` = 27174 WHERE `ID` = 27233;
