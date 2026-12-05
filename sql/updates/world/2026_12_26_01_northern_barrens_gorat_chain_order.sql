-- Northern Barrens: the Mor'shan Rampart chain after Gorat's death runs in order: Dinah offers Gorat's Vengeance (13621)
-- only after To Dinah, at Once! (13620), and Got Wood? (13628) comes only after Gorat's Vengeance.
-- Legion had no previous quest on either, so both were offered before the story reached them. Nothing else names 13621 or
-- 13628 as its NextQuestID, so each needs exactly this one quest rewarded.

UPDATE `quest_template_addon` SET `PrevQuestID`=13620 WHERE `ID`=13621 AND `PrevQuestID` IN (0,13620);
UPDATE `quest_template_addon` SET `PrevQuestID`=13621 WHERE `ID`=13628 AND `PrevQuestID` IN (0,13621);
