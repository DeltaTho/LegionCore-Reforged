-- Azshara: the Artillery Signals (item 49042) that Mortar the Point (14258) rewards call 25 s of mortar shells down on the
-- spot the player picks; the shells hurt only the Spitelash naga (and their Shipwrecker), and the kills are the player's.
-- Legion today: 67923 -> 67914 summons Mortar Barrage 35761, which has no AI, row or script: the signal is used up and
-- nothing falls; the bunny shows as a rabbit half the time (displays 328 / 27823, no TRIGGER flag).
UPDATE `creature_template` SET `ScriptName` = 'npc_azshara_mortar_barrage', `flags_extra` = `flags_extra` | 128 WHERE `entry` = 35761;
-- 67928 Mortar Damage: its TARGET_UNIT_DEST_AREA_ENTRY effect needs the entries it may hit
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 13 AND `SourceEntry` = 67928;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(13, 1, 67928, 0, 0, 31, 0, 3, 35831, 0, 0, 0, '', 'Mortar Damage - Spitelash Stormfury'),
(13, 1, 67928, 0, 1, 31, 0, 3, 35832, 0, 0, 0, '', 'Mortar Damage - Spitelash Seacaller'),
(13, 1, 67928, 0, 2, 31, 0, 3, 35833, 0, 0, 0, '', 'Mortar Damage - Spitelash Priestess'),
(13, 1, 67928, 0, 3, 31, 0, 3, 36989, 0, 0, 0, '', 'Mortar Damage - Spitelash Invader'),
(13, 1, 67928, 0, 4, 31, 0, 3, 35835, 0, 0, 0, '', 'Mortar Damage - Shipwrecker');
