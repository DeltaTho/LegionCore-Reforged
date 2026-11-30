-- Hillsbrad Foothills, the Sludge Fields: Twinkles (47870), Johnny Awesome's dead steed, stood upright and could be selected. It
-- should hang upside down from its Invisible Mount (48009: vehicle 1294, seat 9018 with passenger pitch pi and
-- PASSENGER_NOT_SELECTABLE), legs up. Legion has the accessory (seat 0) and the spellclick (46598) that seats it, as MoP, but a
-- selectable Twinkles never sat down. What sets Legion apart from MoP, where it works, and from the Creeper Eggs, which board the
-- same way: Twinkles' template unit_flags 0x20048300 (STUNNED and PREVENT_EMOTES besides the immunities) and no Permanent Feign
-- Death. Take MoP's setup: unit_flags 0x8300 and Permanent Feign Death (29266) on the template, and only Twinkles may ride the
-- mount (a player could otherwise click the invisible mount once its seat is free).
UPDATE `creature_template` SET `unit_flags` = 33536 WHERE `entry` = 47870;
DELETE FROM `creature_template_addon` WHERE `entry` = 47870;
INSERT INTO `creature_template_addon` (`entry`, `path_id`, `mount`, `bytes1`, `bytes2`, `emote`, `auras`) VALUES
(47870, 0, 0, 0, 1, 0, '29266');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 18 AND `SourceGroup` = 48009 AND `SourceEntry` = 46598;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(18, 48009, 46598, 0, 0, 31, 0, 3, 47870, 0, 0, 0, '', 'Invisible Mount: only Twinkles may ride it');
