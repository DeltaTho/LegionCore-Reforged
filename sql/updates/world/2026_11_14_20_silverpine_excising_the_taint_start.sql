-- Silverpine Forest, Excising the Taint (27181): a Bloodfang Stalker gives it only after Honor the Dead is turned in.
-- Legion's own SmartAI on the Bloodfang Stalker (45195 id 0: on death, OFFER_QUEST 27181 with directAdd 1, the quest's starter in
-- both TDBs) adds the quest to its killer. Its conditions (Legion's three rows: not taken, not complete, not rewarded) stay;
-- directAdd skips every CanTakeQuest check, so the quest's PrevQuestID (Honor the Dead, 27180, as in both TDBs) was never
-- asked: a stalker killed while collecting the insignias gave the next quest early. One condition is added.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 22 AND `SourceGroup` = 1 AND `SourceEntry` = 45195 AND `SourceId` = 0
    AND `ElseGroup` = 0 AND `ConditionTypeOrReference` = 8 AND `ConditionTarget` = 0 AND `ConditionValue1` = 27180;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(22, 1, 45195, 0, 0, 8, 0, 27180, 0, 0, 0, 0, '', 'Bloodfang Stalker - Give Excising the Taint only once Honor the Dead is turned in');
