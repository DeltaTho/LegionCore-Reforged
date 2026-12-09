-- Azshara, 14134 The Captain's Logs: the lumber pile the Reprogrammed Shredder gathers from goes away (script
-- spell_azshara_gather_lumber) and comes back after its respawn time.
-- 66795 Gather Lumber effect 1 (ACTIVATE_OBJECT, target 40 GAMEOBJECT_NEARBY_ENTRY) had no type 13 condition, so it
-- hit no object. SourceGroup 2 = effect 1; the pile is gameobject 195361 Azshara Lumber Pile.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=2 AND `SourceEntry`=66795 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,2,66795,0,0,31,0,5,195361,0,0,0,'','Gather Lumber - effect 1 opens the Azshara Lumber Pile');

DELETE FROM `spell_script_names` WHERE `spell_id`=66795 AND `ScriptName`='spell_azshara_gather_lumber';
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(66795,'spell_azshara_gather_lumber');
