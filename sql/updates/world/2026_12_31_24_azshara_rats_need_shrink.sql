-- Azshara: only a shrunk player can ride a Rocketway Rat (14388 Azsharite Experiment Number Two).
--
-- What the player sees: a Rocketway Rat 36437 shows its click only while the player is Shrunkified 68710 (and has the
-- quest, or has it complete); full size he cannot mount it. Sources: rats only after the shrink (wiki; a comment of
-- 2013-02-01, walk W10 W3). The click flag is re-sent when the shrink lands or ends by spell_azshara_shrunkified.
-- Rows: adds conditions 18/36437/68726 CONDITION_AURA (1) 68710 effect 0 on the clicker (target 0) to both ElseGroups
-- of 2026_12_29_91 (0: 14388 taken, 1: 14388 complete); adds spell_script_names 68710.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 18 AND `SourceGroup` = 36437 AND `SourceEntry` = 68726 AND `ConditionTypeOrReference` = 1 AND `ConditionValue1` = 68710;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(18,36437,68726,0,0,1,0,68710,0,0,0,0,'','Rocketway Rat spellclick - clicker is Shrunkified (quest in progress)'),
(18,36437,68726,0,1,1,0,68710,0,0,0,0,'','Rocketway Rat spellclick - clicker is Shrunkified (quest complete)');
DELETE FROM `spell_script_names` WHERE `spell_id` = 68710 AND `ScriptName` = 'spell_azshara_shrunkified';
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES (68710,'spell_azshara_shrunkified');
