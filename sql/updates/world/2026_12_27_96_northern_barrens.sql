-- Northern Barrens, Ratchet: Gazlowe offers Gazlowe's Fortune (14050) only after A Most Unusual Map (14049).
-- 14050 had no previous quest, so Gazlowe offered it to every level 14 Horde character beside Club Foote and Find Baron
-- Longshore, with the text "Sink me, you were right! There's a map tattooed on the skull." before the player had ever
-- met the Baron or brought the head. 14049 is handed in to Gazlowe, who then offers 14050.
-- Order: 7.3.5 QuestLineXQuest, line 509 "Northern Barrens": 14045 (37), 14046 (38), 14049 (39), 14050 (40), 26769 (41);
-- the quest's own text; warcraft.wiki.gg progression. Both TDBs have no addon row for 14050 (silent).
-- Nothing else names 14050 as its NextQuestID, so it needs exactly 14049 rewarded. NextQuestID 26769 is kept.
-- A character who already holds or has finished 14050 is not affected (the gate is checked on accepting only).

UPDATE `quest_template_addon` SET `PrevQuestID`=14049 WHERE `ID`=14050 AND `PrevQuestID` IN (0,14049);
