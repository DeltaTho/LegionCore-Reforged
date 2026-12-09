-- Azshara: Lorekeeper Amberwind (36594) brings out one Arcane Construct per life, not two.
-- SmartAI::InitializeAI fires SMART_EVENT_RESPAWN also when the grid loads her dead (respawn time still stored),
-- so row 11 queued its timed event and JustRespawned queued a second one: two 68990 casts, two constructs.
-- Row 11 now runs only while she is alive (CONDITION_ALIVE 36 on the creature itself, ConditionTarget 1:
-- the RESPAWN event has no invoker, so target 0 would always fail). SmartAI conditions: SourceGroup = event id + 1.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=12 AND `SourceEntry`=36594 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,12,36594,0,0,36,1,0,0,0,0,0,'','Lorekeeper Amberwind - respawn summon timer only while she is alive');
