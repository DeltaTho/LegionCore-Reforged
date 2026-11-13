-- Tirisfal Glades: Ever So Lonely - the Murloc Leash captures a Vile Fin even while it casts, and Minor Oracles can be captured too
-- Vile Fin Puddlejumper (1543): its capture cast (Summon Puddlejumper: Force Cast, 73110) was not triggered, so it could fail while the
-- murloc was casting, while the linked kill credit and despawn still ran: "Vile Fin captured" with no captured murloc to bring back.
-- Overwrites Legion's smart_scripts 1543/0/0 action_param2 0 -> 2 (SMARTCAST_TRIGGERED; TDB 4.4.2's cast is triggered too).
UPDATE `smart_scripts` SET `action_param2` = 2 WHERE `entryorguid` = 1543 AND `source_type` = 0 AND `id` = 0 AND `action_type` = 11 AND `action_param1` = 73110;

-- Vile Fin Minor Oracle (1544): TDB 4.4.2 lets the leash capture it as well (Summon Minor Oracle: Force Cast, 73434, which summons the
-- Captured Vile Fin Minor Oracle, 39078; both in 7.3.5 with the same effects), but Legion gave it no reaction to the leash. Same rows as
-- Legion's Puddlejumper ones; Legion's ids 0-2 (Lightning Shield, Lightning Bolt) stay.
DELETE FROM `smart_scripts` WHERE `entryorguid` = 1544 AND `source_type` = 0 AND `id` IN (3, 4, 5);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(1544, 0, 3, 4, '', 8, 0, 100, 0, 73108, 0, 0, 0, 0, 11, 73434, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Vile Fin Minor Oracle - On Spellhit Murloc Leash - Cast Summon Minor Oracle: Force Cast (triggered)'),
(1544, 0, 4, 5, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 33, 38923, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Vile Fin Minor Oracle - Linked - Kill Credit Vile Fin captured'),
(1544, 0, 5, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 41, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Vile Fin Minor Oracle - Linked - Despawn');

-- Captured Vile Fin Minor Oracle (39078): as Legion's Captured Puddlejumper (38923): follows its captor, and once Sedrick Calston (38925)
-- marks it, credits "Vile Fin returned" (38887) to its owner and goes. It had no AI.
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 39078 AND `ScriptName` = '';
DELETE FROM `smart_scripts` WHERE `entryorguid` = 39078 AND `source_type` = 0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(39078, 0, 0, 1, '', 38, 0, 100, 0, 1, 1, 0, 0, 0, 33, 38887, 0, 0, 0, 0, 0, 23, 0, 0, 0, 0, 0, 0, 0, 0, 'Captured Vile Fin Minor Oracle - On Data Set 1 1 - Kill Credit Vile Fin returned (owner)'),
(39078, 0, 1, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 41, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Captured Vile Fin Minor Oracle - Linked - Despawn'),
(39078, 0, 2, 0, '', 54, 0, 100, 0, 0, 0, 0, 0, 0, 29, 3, 0, 38925, 0, 0, 0, 23, 0, 0, 0, 0, 0, 0, 0, 0, 'Captured Vile Fin Minor Oracle - On Just Summoned - Follow Summoner');

-- Sedrick Calston (38925): also marks a captured Oracle within 5 yards (Quest 24974). Legion's id 0 (Puddlejumper) stays.
DELETE FROM `smart_scripts` WHERE `entryorguid` = 38925 AND `source_type` = 0 AND `id` = 1;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(38925, 0, 1, 0, '', 1, 0, 100, 0, 3000, 3000, 3000, 3000, 0, 45, 1, 1, 0, 0, 0, 0, 11, 39078, 5, 0, 0, 0, 0, 0, 0, 'Sedrick Calston - OOC every 3s - Set Data 1 1 on Captured Vile Fin Minor Oracle within 5 yd (Quest 24974)');

-- The Murloc Leash (73108) had no conditions, and its 7.3.5 data (target 25, no restrictions) does not limit it: it could be used on
-- anything at any health. TDB 4.4.2 and 12.1.0 allow it only on a Vile Fin Minor Oracle (ElseGroup 0) or a Vile Fin Puddlejumper
-- (ElseGroup 1) below 30% health. Same numbers in Legion (source 17 SPELL; 31 OBJECT_ENTRY: TypeID 3 = unit, entry; 38 HP_PCT: 30,
-- COMP_TYPE_LOW 2); Spell::CheckCast puts the explicit target in ConditionTarget 1.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 17 AND `SourceGroup` = 0 AND `SourceEntry` = 73108;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(17, 0, 73108, 0, 0, 31, 1, 3, 1544, 0, 0, 0, '', 'Murloc Leash - target is a Vile Fin Minor Oracle'),
(17, 0, 73108, 0, 0, 38, 1, 30, 2, 0, 0, 0, '', 'Murloc Leash - and below 30% health'),
(17, 0, 73108, 0, 1, 31, 1, 3, 1543, 0, 0, 0, '', 'Murloc Leash - or target is a Vile Fin Puddlejumper'),
(17, 0, 73108, 0, 1, 38, 1, 30, 2, 0, 0, 0, '', 'Murloc Leash - and below 30% health');
