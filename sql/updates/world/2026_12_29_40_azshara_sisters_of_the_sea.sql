-- Azshara, quest 14295 Sisters of the Sea: disabling a power stone de-elites its sister.
-- Ships with npc_azshara_sea_sister (event brief in B1-sea-shrine-ergll-and-xylem-intro.md).
-- Adapted from MoP (2026_12_15_00_world.sql) for Legion 7.3.5:
--   - Keeps all 25+17 existing Legion combat SmartAI rows on 35880 / 35881 intact.
--   - Removes permanent Empowered/Shield auras (46933, 68255 / 68266, 68268) from creature_template_addon so disabling
--     the stone actually drops them (keeps 15507 Lightning Shield on 35880).
--   - Puts the power-stone scream/hiss emotes in creature_text GroupID 1 (BroadcastTextID 36101 / 36098) to avoid
--     colliding with Legion's 15%-HP flee TALK group 0 on 35880 id 20 and 35881 id 13.
--   - Puts KillCredit1 in creature_template_wdb (Legion's creature_template has no KillCredit) and adds
--     creature_template_scaling (10..60, the zone's range) for the normal twins 35883 / 35884 so a weakened sister
--     stays scaled to the player's level.
--   - HpMulti is NOT touched: Legion's wdb rows (VerifiedBuild 22566) give 35880 = 3, 35881 = 5, twins 1.5; the twins
--     are already well under either elite. TDB's 5 / 5 / 2 are 4.4.2 and 12.1 values, not 7.x.
--   - The sisters' side of the exchange (signal the stone and raise the shield a moment after spawn / on becoming whole,
--     drop the shield and emote text group 1 on the stone's "data set 0 1") is done by the script, not by SmartAI rows:
--     Legion fires SMART_EVENT_RESPAWN once at grid load (SmartAI.cpp:802), when the stone may not exist yet, and
--     ids 0-25 / 0-17 of the sisters are UWOW's combat rows.
--   - Wires Power Stones 35892 / 35968 SmartAI and source-18 spellclick conditions (Legion already has npc_spellclick_spells
--     rows 35892/68259 and 35968/68262 with add_npc_flag = 1).

-- 1. Weakened normal twins 35883 (Lady Vesthra) and 35884 (Lady Silisthra): keep unspawned (UpdateEntry targets only).
--    speed_run 1 as the elite sisters, so the entry change does not change her pace (Creature::InitEntry sets it).
UPDATE `creature_template` SET `minlevel` = 13, `maxlevel` = 13, `faction` = 74, `unit_class` = 2, `unit_flags` = 32768, `speed_run` = 1,
  `lootid` = 35880, `pickpocketloot` = 35880, `mingold` = 49, `maxgold` = 49, `ScriptName` = 'npc_azshara_sea_sister'
  WHERE `entry` = 35884;
UPDATE `creature_template` SET `minlevel` = 13, `maxlevel` = 13, `faction` = 74, `unit_class` = 2, `unit_flags` = 32768, `speed_run` = 1,
  `lootid` = 35881, `pickpocketloot` = 35881, `mingold` = 49, `maxgold` = 49, `ScriptName` = 'npc_azshara_sea_sister'
  WHERE `entry` = 35883;

UPDATE `creature_template_wdb` SET `KillCredit1` = 35880 WHERE `Entry` = 35884;
UPDATE `creature_template_wdb` SET `KillCredit1` = 35881 WHERE `Entry` = 35883;

DELETE FROM `creature_template_scaling` WHERE `Entry` IN (35883, 35884);
INSERT INTO `creature_template_scaling` (`Entry`, `LevelScalingMin`, `LevelScalingMax`, `LevelScalingDeltaMin`, `LevelScalingDeltaMax`, `LevelScalingDuration`, `VerifiedBuild`) VALUES
(35883, 10, 60, 0, 0, 0, 0),
(35884, 10, 60, 0, 0, 0, 0);

-- 2. Elite sisters 35880 / 35881: attach SmartAI-derived script, drop static shield/empowered template auras.
UPDATE `creature_template` SET `AIName` = 'SmartAI', `ScriptName` = 'npc_azshara_sea_sister' WHERE `entry` IN (35880, 35881);
UPDATE `creature_template_addon` SET `auras` = '15507' WHERE `entry` = 35880;
UPDATE `creature_template_addon` SET `auras` = '' WHERE `entry` = 35881;

DELETE FROM `creature_text` WHERE `CreatureID` IN (35880, 35881) AND `GroupID` = 1;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextID`, `MinTimer`, `MaxTimer`, `SpellID`, `comment`) VALUES
(35880, 1, 0, '%s emits a piercing scream as her power dissipates!', 16, 0, 100, 0, 0, 0, 36101, 0, 0, 0, 'Lady Silisthra - power stone disabled'),
(35881, 1, 0, '%s hisses with horror and rage!', 16, 0, 100, 0, 0, 0, 36098, 0, 0, 0, 'Lady Vesthra - power stone disabled');

-- 3. Power Stones 35892 / 35968: SmartAI channel + spellclick disable, CANNOT_TURN, quest 14295 spellclick gate.
UPDATE `creature_template` SET `AIName` = 'SmartAI', `unit_flags2` = 34816 WHERE `entry` IN (35892, 35968);

DELETE FROM `smart_scripts` WHERE `entryorguid` IN (35892, 35968) AND `source_type` = 0 AND `id` IN (0, 1, 2);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`,
 `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`,
 `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`,
 `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(35892, 0, 0, 0, '', 38, 0, 100, 0, 0, 1, 0, 0, 0, 11, 68255, 2, 0, 0, 0, 0, 19, 35880, 30, 0, 0, 0, 0, 0, 0, 'Silisthra''s Power Stone - On Data Set 0 1 - Cast Empowered'),
(35892, 0, 1, 2, '', 73, 0, 100, 0, 0, 0, 0, 0, 0, 92, 0, 68255, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Silisthra''s Power Stone - On Spellclick - Interrupt Empowered'),
(35892, 0, 2, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 45, 0, 1, 0, 0, 0, 0, 19, 35880, 30, 0, 0, 0, 0, 0, 0, 'Silisthra''s Power Stone - Linked - Set Data 0 1 on Lady Silisthra'),
(35968, 0, 0, 0, '', 38, 0, 100, 0, 0, 1, 0, 0, 0, 11, 68266, 2, 0, 0, 0, 0, 19, 35881, 30, 0, 0, 0, 0, 0, 0, 'Vesthra''s Power Stone - On Data Set 0 1 - Cast Empowered'),
(35968, 0, 1, 2, '', 73, 0, 100, 0, 0, 0, 0, 0, 0, 92, 0, 68266, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Vesthra''s Power Stone - On Spellclick - Interrupt Empowered'),
(35968, 0, 2, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 45, 0, 1, 0, 0, 0, 0, 19, 35881, 30, 0, 0, 0, 0, 0, 0, 'Vesthra''s Power Stone - Linked - Set Data 0 1 on Lady Vesthra');

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 18 AND ((`SourceGroup` = 35892 AND `SourceEntry` = 68259) OR (`SourceGroup` = 35968 AND `SourceEntry` = 68262));
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`,
 `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(18, 35892, 68259, 0, 0, 9, 0, 14295, 0, 0, 0, 0, '', 'Silisthra''s Power Stone - spellclick requires quest 14295 in progress'),
(18, 35968, 68262, 0, 0, 9, 0, 14295, 0, 0, 0, 0, '', 'Vesthra''s Power Stone - spellclick requires quest 14295 in progress');
