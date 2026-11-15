-- Hillsbrad Foothills, Welcome to the Machine (28096) also opens after Empire of Dirt (27746), the last quest of the Silverpine
-- chain, handed in to High Executor Darthalia at Southpoint Gate. Legion opened it only after Warchief's Command (28089 or 28571,
-- whose NextQuestID is 28096): a player who came from Silverpine without taking Cromush's breadcrumb was offered nothing by
-- Darthalia. warcraft.wiki.gg (Welcome to the Machine): "Empire of Dirt or Warchief's Command"; MoP 986_68.
-- NextQuestID adds 27746 to 28096's previous quests as an alternative (QuestData.cpp, prevQuests; Player::SatisfyQuestPreviousQuest
-- accepts any rewarded positive one), so 28089/28571 still open it. Overwrites Legion's NextQuestID 0 (= TDB 4.4.2).
UPDATE `quest_template_addon` SET `NextQuestID`=28096 WHERE `ID`=27746;
