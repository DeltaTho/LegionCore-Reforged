-- Upstream sync 2026-12-08: re-assert our quest fixes where an upstream update file sets the same rows.
-- On the live database every upstream file of this sync applies after ours, so this file runs last and
-- puts our rows back. Values were read from world_legion before the merge. Applies twice cleanly.
-- Tirisfal, Ever So Lonely (24974): our 2026_11_13_03 / _15 / _17 over upstream 2026_11_21_12
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (1544, 39078, 38925) AND `source_type` = 0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(1544, 0, 0, 0, '', 4, 0, 100, 1, 0, 0, 0, 0, 0, 11, 12550, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, ''),
(1544, 0, 1, 0, '', 4, 0, 100, 1, 0, 0, 0, 0, 0, 11, 9532, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Lightning Bolt '),
(1544, 0, 2, 0, '', 9, 0, 100, 0, 0, 40, 9200, 11400, 0, 11, 9532, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Lightning Bolt '),
(1544, 0, 3, 4, '', 8, 0, 100, 0, 73108, 0, 0, 0, 0, 11, 73434, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Vile Fin Minor Oracle - On Spellhit Murloc Leash - Cast Summon Minor Oracle: Force Cast (triggered)'),
(1544, 0, 4, 5, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 33, 38923, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Vile Fin Minor Oracle - Linked - Kill Credit Vile Fin captured'),
(1544, 0, 5, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 41, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Vile Fin Minor Oracle - Linked - Despawn'),
(38925, 0, 0, 0, '', 1, 0, 100, 0, 3000, 3000, 3000, 3000, 0, 45, 1, 1, 0, 0, 0, 0, 11, 38923, 5, 0, 0, 0, 0, 0, 0, 'Time 3s - Set Data Target (Quest 24974)'),
(38925, 0, 1, 0, '', 1, 0, 100, 0, 3000, 3000, 3000, 3000, 0, 45, 1, 1, 0, 0, 0, 0, 11, 39078, 5, 0, 0, 0, 0, 0, 0, 'Sedrick Calston - OOC every 3s - Set Data 1 1 on Captured Vile Fin Minor Oracle within 5 yd (Quest 24974)'),
(39078, 0, 0, 1, '', 38, 0, 100, 0, 1, 1, 0, 0, 0, 33, 38887, 0, 0, 0, 0, 0, 23, 0, 0, 0, 0, 0, 0, 0, 0, 'Captured Vile Fin Minor Oracle - On Data Set 1 1 - Kill Credit Vile Fin returned (owner)'),
(39078, 0, 1, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 41, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Captured Vile Fin Minor Oracle - Linked - Despawn'),
(39078, 0, 2, 0, '', 54, 0, 100, 0, 0, 0, 0, 0, 0, 29, 3, 0, 38925, 0, 0, 0, 23, 0, 0, 0, 0, 0, 0, 0, 0, 'Captured Vile Fin Minor Oracle - On Just Summoned - Follow Summoner'),
(39078, 0, 3, 0, '', 54, 0, 100, 0, 0, 0, 0, 0, 0, 80, 3907800, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Captured Vile Fin Minor Oracle - On Just Summoned - Run Script (rope)'),
(39078, 0, 4, 0, '', 10, 0, 100, 0, 1, 40, 2000, 2000, 0, 41, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Captured Vile Fin Minor Oracle - OOC LOS of its summoner without Ever So Lonely to do - Despawn');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 17 AND `SourceGroup` = 0 AND `SourceEntry` = 73108;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(17, 0, 73108, 0, 0, 31, 1, 3, 1544, 0, 0, 0, '', 'Murloc Leash - target is a Vile Fin Minor Oracle'),
(17, 0, 73108, 0, 0, 38, 1, 30, 2, 0, 0, 0, '', 'Murloc Leash - and below 30% health'),
(17, 0, 73108, 0, 1, 31, 1, 3, 1543, 0, 0, 0, '', 'Murloc Leash - or target is a Vile Fin Puddlejumper'),
(17, 0, 73108, 0, 1, 38, 1, 30, 2, 0, 0, 0, '', 'Murloc Leash - and below 30% health');

-- Tirisfal, Escaped From Gilneas (24992): our 2026_11_13_10 (+ _08 mob abilities) over upstream 2026_11_24_40
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (1547, 1548, 1549, 38949) AND `source_type` = 0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(1547, 0, 0, 0, '', 9, 0, 100, 1, 0, 10, 0, 0, 0, 11, 82797, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Leaping Bite '),
(1547, 0, 1, 0, '', 0, 0, 100, 0, 2300, 4200, 6500, 7400, 0, 11, 113687, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Bite'),
(1547, 0, 2, 3, '', 4, 0, 100, 0, 0, 0, 0, 0, 0, 64, 1, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Decrepit Darkhound - On Aggro - Store Puller (Worgen Infiltrator)'),
(1547, 0, 3, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 80, 154700, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Decrepit Darkhound - Linked - Run Script (Worgen Infiltrator)'),
(1547, 0, 4, 0, '', 6, 0, 100, 0, 0, 0, 0, 0, 0, 80, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Decrepit Darkhound - On Death - Drop A Pending Worgen Infiltrator'),
(1548, 0, 0, 0, '', 9, 0, 100, 1, 0, 10, 0, 0, 0, 11, 82797, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Leaping Bite '),
(1548, 0, 1, 2, '', 4, 0, 100, 0, 0, 0, 0, 0, 0, 64, 1, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Cursed Darkhound - On Aggro - Store Puller (Worgen Infiltrator)'),
(1548, 0, 2, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 80, 154800, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Cursed Darkhound - Linked - Run Script (Worgen Infiltrator)'),
(1548, 0, 3, 0, '', 0, 0, 100, 0, 2300, 4200, 6500, 7400, 0, 11, 113687, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Cursed Darkhound - In Combat - Cast ''Bite'''),
(1548, 0, 4, 0, '', 6, 0, 100, 0, 0, 0, 0, 0, 0, 80, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Cursed Darkhound - On Death - Drop A Pending Worgen Infiltrator'),
(1549, 0, 0, 0, '', 9, 0, 100, 1, 0, 10, 0, 0, 0, 11, 82797, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Leaping Bite '),
(1549, 0, 3, 4, '', 8, 0, 100, 1, 32711, 0, 0, 0, 0, 75, 73304, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, ''),
(1549, 0, 4, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 37, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, ''),
(1549, 0, 5, 0, '', 0, 0, 100, 0, 2300, 4200, 6500, 7400, 0, 11, 113687, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Ravenous Darkhound - In Combat - Cast ''Bite'''),
(38949, 0, 0, 0, '', 54, 0, 100, 0, 0, 0, 0, 0, 0, 41, 8000, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Worgen Infiltrator - Just Summoned - Despawn In 8 s'),
(38949, 0, 1, 2, '', 54, 0, 100, 0, 0, 0, 0, 0, 0, 1, 0, 8000, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Worgen Infiltrator - Just Summoned - Say Line 0'),
(38949, 0, 2, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 7, 24992, 1, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Worgen Infiltrator - Linked - Add Quest ''Escaped From Gilneas'' To Summoner');
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (154700, 154800) AND `source_type` = 9;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(154700, 9, 0, 0, '', 0, 0, 100, 0, 5000, 5000, 0, 0, 0, 11, 73150, 18, 0, 0, 0, 0, 12, 1, 0, 0, 0, 0, 0, 0, 0, 'Decrepit Darkhound - Action list - Puller Casts ''Summon Worgen Infiltrator'' On Himself'),
(154800, 9, 0, 0, '', 0, 0, 100, 0, 5000, 5000, 0, 0, 0, 11, 73150, 18, 0, 0, 0, 0, 12, 1, 0, 0, 0, 0, 0, 0, 0, 'Cursed Darkhound - Action list - Puller Casts ''Summon Worgen Infiltrator'' On Himself');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 22 AND `SourceEntry` IN (1547, 1548, 38949) AND `SourceId` = 0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(22, 3, 1547, 0, 0, 14, 0, 24992, 0, 0, 0, 0, '', 'Decrepit Darkhound - Worgen Infiltrator only for a player who never had Escaped From Gilneas'),
(22, 3, 1547, 0, 0, 16, 0, 234881970, 0, 0, 0, 0, '', 'Decrepit Darkhound - Worgen Infiltrator only for a race that can take Escaped From Gilneas'),
(22, 3, 1547, 0, 0, 22, 0, 0, 0, 0, 0, 0, '', 'Decrepit Darkhound - Worgen Infiltrator only in the open world (not the DK scenario)'),
(22, 3, 1547, 0, 0, 27, 0, 5, 3, 0, 0, 0, '', 'Decrepit Darkhound - Worgen Infiltrator only from level 5 (Escaped From Gilneas MinLevel)'),
(22, 2, 1548, 0, 0, 14, 0, 24992, 0, 0, 0, 0, '', 'Cursed Darkhound - Worgen Infiltrator only for a player who never had Escaped From Gilneas'),
(22, 2, 1548, 0, 0, 16, 0, 234881970, 0, 0, 0, 0, '', 'Cursed Darkhound - Worgen Infiltrator only for a race that can take Escaped From Gilneas'),
(22, 2, 1548, 0, 0, 22, 0, 0, 0, 0, 0, 0, '', 'Cursed Darkhound - Worgen Infiltrator only in the open world (not the DK scenario)'),
(22, 2, 1548, 0, 0, 27, 0, 5, 3, 0, 0, 0, '', 'Cursed Darkhound - Worgen Infiltrator only from level 5 (Escaped From Gilneas MinLevel)'),
(22, 2, 38949, 0, 0, 14, 0, 24992, 0, 0, 0, 0, '', 'Worgen Infiltrator - say and add Escaped From Gilneas only if the summoner never had it'),
(22, 2, 38949, 0, 0, 16, 0, 234881970, 0, 0, 0, 0, '', 'Worgen Infiltrator - say and add Escaped From Gilneas only for a race that can take it'),
(22, 2, 38949, 0, 0, 27, 0, 5, 3, 0, 0, 0, '', 'Worgen Infiltrator - say and add Escaped From Gilneas only from level 5');

-- Mulgore, Last Rites, First Rites (24861): our spell_mulgore_funeral_offering over upstream 2026_11_21_71
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 13 AND `SourceEntry` = 71898;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 38438 AND `source_type` = 0;

-- Kezan, Fourth and Goal (24503 / 28414): our 2026_12_22_16 over upstream 2026_11_16_01
DELETE FROM `creature_template_addon` WHERE `entry` = 37203;
INSERT INTO `creature_template_addon` (`entry`, `path_id`, `mount`, `bytes1`, `bytes2`, `emote`, `auras`) VALUES
(37203, 0, 0, 0, 0, 0, '70086 89476');
DELETE FROM `spell_area` WHERE `spell` = 94568 AND `area` = 4737 AND `quest_start` IN (24503, 28414);

-- Lost Isles, Sassy Hardwrench 190227: Legion's own spawn, kept at Warchief's Lookout and unseen on purpose (dossier L4 H-5;
-- the Sassy at the volcano rides the static bomber), over upstream 2026_11_21_91
DELETE FROM `creature` WHERE `guid` = 190227;
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseMask`, `PhaseId`, `modelid`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `spawndist`, `currentwaypoint`, `curhealth`, `curmana`, `MovementType`, `npcflag`, `npcflag2`, `unit_flags`, `dynamicflags`, `AiID`, `MovementID`, `MeleeID`, `isActive`, `skipClone`, `personal_size`, `isTeemingSpawn`, `unit_flags3`) VALUES
(190227, 38928, 648, 4720, 4912, 1, 1, '', 0, 0, 1647.2, 2721.63, 83.1475, 5.25718, 300, 0, 0, 102, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0);

-- Eastern Plaguelands, Vex'tul (12041) and Mereldar cauldron (12044): our 2026_11_21_28 / _31 over upstream 2026_11_26_04
DELETE FROM `gossip_menu_option` WHERE `MenuID` IN (12041, 12044);
INSERT INTO `gossip_menu_option` (`MenuID`, `OptionID`, `OptionNpc`, `OptionText`, `OptionBroadcastTextID`, `ActionMenuID`, `ActionPoiID`, `BoxCoded`, `BoxMoney`, `BoxText`, `BoxBroadcastTextID`, `VerifiedBuild`) VALUES
(12041, 0, 0, 'Can I take your test again, Vex''tul?', 45710, 0, 0, 0, 0, '', 0, 0),
(12044, 0, 0, 'Do nothing.  Betina said only one drop was needed.', 45727, 0, 0, 0, 0, '', 0, 0),
(12044, 1, 0, 'Throw in an entire flask.', 45721, 0, 0, 0, 0, '', 0, 0),
(12044, 2, 0, 'Throw in all 12 flasks.', 45722, 0, 0, 0, 0, '', 0, 0);

-- Upstream spawns that double ours (no live row to restore: these guids are upstream's own and do not exist here yet)
-- Kezan, The Great Bank Heist (14122): the vault is summoned from GO 195449 (spell 67555), no static 35486 (dossier KB2 / KP row 72)
DELETE FROM `creature` WHERE `guid` BETWEEN 15187370 AND 15187372 AND `id` = 35486;
-- Lost Isles, Monkey Business (14019): ours already has 39 spawns of 34699 (16 Legion + 23 of ours, 146995708-730)
DELETE FROM `creature` WHERE `guid` BETWEEN 15147200 AND 15147229 AND `id` = 34699;
-- Lost Isles, Trading Up (24741): eggs only from the traps, no static Raptor Egg 201974 (dossier L3 row 6, MoP)
DELETE FROM `gameobject` WHERE `guid` BETWEEN 15130000 AND 15130004 AND `id` = 201974;
-- Mulgore: back to no SmartAI on the credit bunny (our spell script credits the caster)
UPDATE `creature_template` SET `AIName` = '' WHERE `entry` = 38438;

-- Soulok Stormfury, menu 9576: our 2026_11_19_73 made option 0 the stable option; drop the second one
-- that upstream 2026_11_30_02 adds
DELETE FROM `gossip_menu_option` WHERE `MenuID` = 9576 AND `OptionID` = 1 AND `OptionNpc` = 12;
DELETE FROM `gossip_menu_option_locale` WHERE `MenuID` = 9576 AND `OptionID` = 1;

-- Kezan, Rolling with my Homies (14071): the Hot Rod 34840 runs C++ npc_hot_rod (our 2026_12_24_20, AIName ''); the
-- SmartAI rows 9-11 that upstream 2026_11_26_90 / _96 add would never run
DELETE FROM `smart_scripts` WHERE `entryorguid` = 34840 AND `source_type` = 0 AND `id` IN (9, 10, 11);

-- Echo Isles: a ghost of any faction is sent to the Echo Isles graveyard (our 2026_12_03_84), not Horde only
-- (upstream 2026_11_30_01); written here so the live database and a fresh install end the same
UPDATE `game_graveyard_zone` SET `faction` = 0 WHERE `id` = 1700 AND `ghost_zone` = 6453;
