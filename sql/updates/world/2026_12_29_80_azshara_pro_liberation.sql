-- Azshara, Pro-liberation (14297): offered after Turning the Tables (14391), and the Ironwrought Keys drop again.
-- 1. 7.3.5 QuestLineXQuest line 500 orders 14391 (73) -> 14297 (74) -> 14261 (75); Wowhead 2011-05-21. Legion's addon
--    row had PrevQuestID 0, so Jellix offered the quest to any level 15 character.
UPDATE `quest_template_addon` SET `PrevQuestID` = 14391 WHERE `ID` = 14297;

-- 2. The Ironwrought Key 49533 never dropped. It is a quest-required drop (creature_loot_template 36636/36637/36639,
--    QuestRequired 1) that no objective names (the objective is the credit 36722 x4), so Player::HasQuestForItem lets
--    it drop only through quest_template.ItemDrop, which UWOW zeroed. TDB 4.4.2 and TDB 12.1 both have ItemDrop1 49533
--    x4. Without a key no Twilight Cage (lock 1822 = item 49533) opens and the quest cannot be done.
UPDATE `quest_template` SET `ItemDrop1` = 49533, `ItemDropQuantity1` = 4 WHERE `ID` = 14297;
