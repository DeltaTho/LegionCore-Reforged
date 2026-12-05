-- Northern Barrens: Verog the Dervish (851) follows Flushing Out Verog (14072), and Regthar Deathgate no longer takes Kolkar
-- Leaders (850) or Verog the Dervish (851): Barak's head goes to Telar Highstrider, Verog's to Shoe, as their completion
-- logs say.
-- Legion's 851 needed 850 or 14072 (PrevQuestID 850 plus 14072's NextQuestID 851), so 14072 could be skipped.

UPDATE `quest_template_addon` SET `PrevQuestID`=14072 WHERE `ID`=851 AND `PrevQuestID` IN (850,14072);
DELETE FROM `creature_questender` WHERE `id`=3389 AND `quest` IN (850,851);
