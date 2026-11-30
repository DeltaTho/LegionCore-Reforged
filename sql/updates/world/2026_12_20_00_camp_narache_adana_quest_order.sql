-- Camp Narache: Adana Thunderhorn's four quests and Rite of Honor in the TDB order.
--
-- Legion (UWOW): 14455 Stop the Thorncallers NextQuestID 14461, 14456 Rite of Courage NextQuestID 14459, 14459 The Battleboars
-- PrevQuestID 14456, 14461 Feed of Evil PrevQuestID 14455, 14460 Rite of Honor PrevQuestID 14461, no ExclusiveGroup anywhere.
-- In this core (QuestData.cpp ~1141-1161 and Player::SatisfyQuestPreviousQuest) any one rewarded quest of a quest's prevQuests
-- list opens it, so Adana offers The Battleboars after Rite of Courage alone, Feed of Evil after Stop the Thorncallers alone and
-- Rite of Honor after either The Battleboars or Feed of Evil. Rite of Honor taken that way closes the other one for good
-- (Player::SatisfyQuestNextChain: its RewardNextQuest 14460 is started), so a player can skip The Battleboars or Feed of Evil.
-- Sourced: TDB 4.4.2 and TDB 12.1 quest_template_addon (identical): 14455/14456 PrevQuestID 14458, NextQuestID 14459,
-- ExclusiveGroup -14455; 14459/14461 NextQuestID 14460, ExclusiveGroup -14459. warcraft.wiki.gg: The Battleboars and Feed of
-- Evil follow both rites, Rite of Honor follows both of those. A negative ExclusiveGroup on a rewarded previous quest demands the
-- whole group rewarded (Player::SatisfyQuestPreviousQuest), so 14459 and 14461 now need 14455 and 14456, and 14460 needs 14459
-- and 14461. Kept from Legion: 14459 PrevQuestID 14456, 14461 PrevQuestID 14455 (MoP's own addition from the wiki, which TDB
-- lacks), 14460 PrevQuestID 14461, 14456 NextQuestID 14459; Legion's RewardNextQuest windows already equal both TDBs.
-- Overwrites: quest_template_addon 14455 NextQuestID 14461 -> 14459; ExclusiveGroup 0 -> -14455 on 14455/14456 and
-- 0 -> -14459 on 14459/14461.
UPDATE `quest_template_addon` SET `PrevQuestID` = 14458, `NextQuestID` = 14459, `ExclusiveGroup` = -14455 WHERE `ID` IN (14455, 14456);
UPDATE `quest_template_addon` SET `NextQuestID` = 14460, `ExclusiveGroup` = -14459 WHERE `ID` IN (14459, 14461);
