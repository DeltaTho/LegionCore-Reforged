-- Gilneas City: warlocks can take Corruption (14274) and mages Frost Nova (14281) again
-- Their accept conditions held class ids (9 warlock, 8 mage) in the class-mask field, so they allowed warriors and rogues
-- (mask 1|8) and rogues (mask 8) instead. Masks as in the sniff's AllowableClasses (256, 128).
UPDATE `conditions` SET `ConditionValue1`=256 WHERE `SourceTypeOrReferenceId`=19 AND `SourceGroup`=0 AND `SourceEntry`=14274 AND `ConditionTypeOrReference`=15 AND `ConditionValue1`=9;
UPDATE `conditions` SET `ConditionValue1`=128 WHERE `SourceTypeOrReferenceId`=19 AND `SourceGroup`=0 AND `SourceEntry`=14281 AND `ConditionTypeOrReference`=15 AND `ConditionValue1`=8;
-- Corruption follows Shady Associates (14273) and Frost Nova follows Arcane Inquiries (14277), as in the sniff (TDB 4.4.2 = 12.1.0
-- quest_template_addon PrevQuestID 14273 / 14277); Legion had 0, so they were offered before the "find your trainer" quest.
UPDATE `quest_template_addon` SET `PrevQuestID`=14273 WHERE `ID`=14274 AND `PrevQuestID`=0;
UPDATE `quest_template_addon` SET `PrevQuestID`=14277 WHERE `ID`=14281 AND `PrevQuestID`=0;
