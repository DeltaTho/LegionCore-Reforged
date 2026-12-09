-- Azshara: Sergeant Zelks and Tora Halotrix offer the Eldarath quests once Field Promotion 24448 is done.
-- Extermination 14480, Head of the Snake 14484, Ticker Required 14485 and Handling the Goods 14486 had no
-- prerequisite at all and were offered to anybody who walked up. They open together and in parallel
-- (Wowhead: sephyre 2012-03-17/18, lehearts "Field Promotion MUST BE completed ... Tork, Zelks and Tora"; 7.3.5
-- QuestLineXQuest line 500 orders 24448 before the five Eldarath quests). Both TDBs leave PrevQuestID 0.
-- Still Beating Heart 14487 and Shore Leave 24449 (the capstone that needs all five) belong to other sections.
UPDATE `quest_template_addon` SET `PrevQuestID` = 24448 WHERE `ID` IN (14480, 14484, 14485, 14486) AND `PrevQuestID` = 0;
