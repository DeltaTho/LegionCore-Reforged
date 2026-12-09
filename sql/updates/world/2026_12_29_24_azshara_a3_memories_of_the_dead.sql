-- Azshara (A3): Memories of the Dead (14215). ADAPT of MoP plus what only Legion lacks.
-- Legion today: Kalytha stands visible to everybody 57 yd from the spot the sources give, nothing gives Attuned to
-- Kalytha, she and Selwyn use two hand-made menus (35567, 35595) without the sniffed texts, and the vision holds nobody
-- but Selwyn: world_legion has no spawn of the defenders, acolytes, demons or ward bunnies.
-- Sourced: MR evidence quest_14215 (ring buff, pavilion at 36.5,72.5, pacing, the battle, Selwyn in a shaft of light),
-- broadcast texts 35870, 35878-35883, 35897-35903. Ours (MoP's): how the buff is given, the vision's spawn spots (no TDB
-- has these NPCs: they were never sniffed), the ward beam, the say rhythm. Demons stay hostile to the player (MoP Q3).
-- NOT ported: MoP's creature_sparring_template rows (no such table or mechanism in Legion): A3 dossier, U-1.

DELETE FROM `spell_area` WHERE `spell` IN (67717, 67704);
INSERT INTO `spell_area` (`spell`, `area`, `quest_start`, `quest_end`, `aura_spell`, `racemask`, `classmask`, `active_event`, `gender`, `autocast`, `quest_start_status`, `quest_end_status`) VALUES
(67717, 1234, 14215, 0, 0, 0, 0, 0, 2, 1, 8, 0),
(67704, 1234, 14215, 0, 0, 0, 0, 0, 2, 0, 8, 0);

-- Factions and unit classes of the seven entries: TDB 12.1 and 4.4.2 agree (1770 / 2102 / 190; Legion had 35 on all and
-- unit class 1 on all). Not ported, because only MoP's base data has them (both TDBs: npcflag 0 and unit_flags 0 on
-- these entries): the gossip flag on Defender and Acolyte (menus 10655 / 10657 stay unused) and MoP's unit_flags
-- 32768 / 33280 / 33555200; the player-hostile demons keep both TDBs' faction 2102. Ours: Archmage Selwyn, who stands
-- among the demons of the vision, is IMMUNE_TO_NPC (512) so that they cannot kill the quest's ender.
UPDATE `creature_template` SET `faction` = 1770, `unit_class` = 1 WHERE `entry` = 35563;
UPDATE `creature_template` SET `faction` = 1770, `unit_class` = 2 WHERE `entry` = 35565;
UPDATE `creature_template` SET `faction` = 2102, `unit_class` = 1 WHERE `entry` = 35583;
UPDATE `creature_template` SET `faction` = 2102, `unit_class` = 2 WHERE `entry` = 35584;
UPDATE `creature_template` SET `faction` = 190, `unit_class` = 1 WHERE `entry` = 35585;
UPDATE `creature_template` SET `faction` = 1770, `unit_class` = 2 WHERE `entry` = 35567;
UPDATE `creature_template` SET `faction` = 1770, `unit_class` = 2, `unit_flags` = `unit_flags` | 512 WHERE `entry` = 35595;
-- Spirit of Kalytha / Archmage Selwyn: the sniffed menus 10659 (text 14770) and 10658 (text 14768)
UPDATE `creature_template` SET `gossip_menu_id` = 10659 WHERE `entry` = 35567;
UPDATE `creature_template` SET `gossip_menu_id` = 10658 WHERE `entry` = 35595;
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` IN (35563, 35565) AND `ScriptName` = '';
-- the Imp's ten rows (UWOW's caster template, Firebolt 20801) never ran: AIName was empty
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 35584 AND `ScriptName` = '';
-- the ward bunny is a trigger: its invisible display (the spawns below also name it)
UPDATE `creature_template` SET `flags_extra` = `flags_extra` | 128 WHERE `entry` = 35585;

-- auras: Kalytha Ghost Visual + Generic Quest Invisibility 1 (Attuned to Kalytha 67717 detects it), the rest as MoP
DELETE FROM `creature_template_addon` WHERE `entry` IN (35563, 35565, 35567, 35583, 35584, 35585, 35595);
INSERT INTO `creature_template_addon` (`entry`, `path_id`, `mount`, `bytes1`, `bytes2`, `emote`, `auras`) VALUES
(35563, 0, 0, 0, 1, 0, '47840'),
(35565, 0, 0, 0, 1, 0, '47840'),
(35567, 0, 0, 65536, 0, 0, '22650 49414'),
(35583, 0, 0, 0, 1, 0, '47840'),
(35584, 0, 0, 0, 1, 0, '47840'),
(35585, 0, 0, 0, 1, 0, ''),
(35595, 0, 0, 0, 1, 0, '47840 62165');
DELETE FROM `creature_template_scaling` WHERE `Entry` IN (35563, 35565, 35583, 35584);
INSERT INTO `creature_template_scaling` (`Entry`, `LevelScalingMin`, `LevelScalingMax`, `LevelScalingDeltaMin`, `LevelScalingDeltaMax`, `LevelScalingDuration`, `VerifiedBuild`) VALUES
(35563, 10, 60, 0, 0, 0, 0), (35565, 10, 60, 0, 0, 0, 0), (35583, 10, 60, 0, 0, 0, 0), (35584, 10, 60, 0, 0, 0, 0);

-- Kalytha to the pavilion (Wowhead 36.4,72.4), pacing 2 yd
UPDATE `creature` SET `position_x` = 2720.8, `position_y` = -5377.83, `position_z` = 108.15, `orientation` = 1.496, `spawndist` = 2, `MovementType` = 1 WHERE `guid` = 250494 AND `id` = 35567;

DELETE FROM `smart_scripts` WHERE `entryorguid` IN (35567, 35595) AND `source_type` = 0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(35567, 0, 0, 1, '', 62, 0, 100, 0, 10659, 0, 0, 0, 0, 11, 67704, 18, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Spirit of Kalytha - On Gossip Select - Player casts Memories of the Dead on himself'),
(35567, 0, 1, 2, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 72, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Spirit of Kalytha - Linked - Close Gossip'),
(35567, 0, 2, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Spirit of Kalytha - Linked - Whisper 35870');

INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(35595, 0, 0, 1, '', 62, 0, 100, 0, 10658, 0, 0, 0, 0, 33, 35593, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Archmage Selwyn - On Gossip Select - Quest credit 35593'),
(35595, 0, 1, 2, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 28, 67704, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Archmage Selwyn - Linked - Remove Memories of the Dead'),
(35595, 0, 2, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 72, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Archmage Selwyn - Linked - Close Gossip');

UPDATE `creature_text` SET `Text` = 'You see the world through Kalytha''s eyes...', `Type` = 42, `BroadcastTextID` = 35870 WHERE `CreatureID` = 35567 AND `GroupID` = 0 AND `ID` = 0;
-- the two hand-made menus go (no gossip_menu row, Selwyn's option misspelt and without broadcast text)
DELETE FROM `gossip_menu_option` WHERE `MenuID` IN (35567, 35595);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 15 AND `SourceGroup` IN (35567, 35595, 10658, 10659) AND `SourceEntry` = 0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(15, 10659, 0, 0, 0, 9, 0, 14215, 0, 0, 0, 0, '', 'Spirit of Kalytha: <Merge with the spirit.> while Memories of the Dead is incomplete'),
(15, 10658, 0, 0, 0, 9, 0, 14215, 0, 0, 0, 0, '', 'Archmage Selwyn: I will hide the stone, while Memories of the Dead is incomplete');

-- 12 defenders, 4 acolytes, 7 Defilers, 11 Imps, 4 ward bunnies on phase mask 4 (Memories of the Dead 67704: aura 261
-- misc 4), MoP's spots after its fix (every defender has a demon; the demons wander so that the two sides meet)
DELETE FROM `creature` WHERE `guid` BETWEEN 147001000 AND 147001037;
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseMask`, `PhaseId`, `modelid`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `spawndist`, `currentwaypoint`, `curhealth`, `curmana`, `MovementType`, `npcflag`, `npcflag2`, `unit_flags`, `dynamicflags`, `AiID`, `MovementID`, `MeleeID`, `isActive`, `skipClone`, `personal_size`, `isTeemingSpawn`, `unit_flags3`) VALUES
(147001000, 35563, 1, 16, 1234, 1, 4, '', 0, 0, 2702.03, -5461.82, 113.77, -1.334, 300, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
(147001001, 35563, 1, 16, 1234, 1, 4, '', 0, 0, 2750.49, -5405.47, 110.66, -1.633, 300, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
(147001002, 35563, 1, 16, 1234, 1, 4, '', 0, 0, 2756.91, -5369.29, 113.48, -1.022, 300, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
(147001003, 35563, 1, 16, 1234, 1, 4, '', 0, 0, 2757.2, -5349.62, 116.88, -1.275, 300, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
(147001004, 35563, 1, 16, 1234, 1, 4, '', 0, 0, 2753.96, -5282.25, 114.54, 0.717, 300, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
(147001005, 35563, 1, 16, 1234, 1, 4, '', 0, 0, 2609.25, -5477.02, 113.27, -2.992, 300, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
(147001006, 35563, 1, 16, 1234, 1, 4, '', 0, 0, 2752.72, -5390.42, 111.6, -0.934, 300, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
(147001007, 35563, 1, 16, 1234, 1, 4, '', 0, 0, 2663.82, -5452.77, 115.99, 5.027, 300, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
(147001008, 35563, 1, 16, 1234, 1, 4, '', 0, 0, 2562.35, -5480.17, 116.02, -2.296, 300, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
(147001009, 35563, 1, 16, 1234, 1, 4, '', 0, 0, 2648.81, -5471.94, 114.48, -0.777, 300, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
(147001010, 35563, 1, 16, 1234, 1, 4, '', 0, 0, 2722.6, -5403.53, 108.85, 5.742, 300, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
(147001011, 35563, 1, 16, 1234, 1, 4, '', 0, 0, 2732.62, -5426.87, 110.54, -0.057, 300, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
(147001012, 35565, 1, 16, 1234, 1, 4, '', 0, 0, 2593.11, -5452.25, 110.31, 4.206, 300, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
(147001013, 35565, 1, 16, 1234, 1, 4, '', 0, 0, 2747.1, -5328.52, 114.53, 0.576, 300, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
(147001014, 35565, 1, 16, 1234, 1, 4, '', 0, 0, 2731.77, -5379.58, 109.7, 5.76, 300, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
(147001015, 35565, 1, 16, 1234, 1, 4, '', 0, 0, 2684, -5439.58, 113.19, 5.579, 300, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
(147001016, 35583, 1, 16, 1234, 1, 4, '', 0, 0, 2751.47, -5284.56, 114.92, 0.332, 300, 3, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
(147001017, 35583, 1, 16, 1234, 1, 4, '', 0, 0, 2759.5, -5350.19, 116.47, 3.223, 300, 3, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
(147001018, 35583, 1, 16, 1234, 1, 4, '', 0, 0, 2750.77, -5401.38, 110.91, -1.641, 300, 3, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
(147001019, 35583, 1, 16, 1234, 1, 4, '', 0, 0, 2645.1, -5470.2, 114.7, -0.44, 300, 3, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
(147001020, 35583, 1, 16, 1234, 1, 4, '', 0, 0, 2702.09, -5457.73, 113.77, -1.587, 300, 3, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
(147001021, 35583, 1, 16, 1234, 1, 4, '', 0, 0, 2560.91, -5476.34, 116.27, -1.213, 300, 3, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
(147001022, 35583, 1, 16, 1234, 1, 4, '', 0, 0, 2726, -5405.6, 109.4, 2.59, 300, 3, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
(147001023, 35584, 1, 16, 1234, 1, 4, '', 0, 0, 2756.5, -5285.5, 114.9, 2.22, 300, 3, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
(147001024, 35584, 1, 16, 1234, 1, 4, '', 0, 0, 2758.25, -5353.07, 116.21, 2.618, 300, 3, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
(147001025, 35584, 1, 16, 1234, 1, 4, '', 0, 0, 2758.86, -5372.5, 113.36, 2.618, 300, 3, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
(147001026, 35584, 1, 16, 1234, 1, 4, '', 0, 0, 2750.26, -5409.12, 110.39, 2.618, 300, 3, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
(147001027, 35584, 1, 16, 1234, 1, 4, '', 0, 0, 2612.91, -5476.8, 113.31, -3.082, 300, 3, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
(147001028, 35584, 1, 16, 1234, 1, 4, '', 0, 0, 2559.91, -5482.92, 115.89, 1.239, 300, 3, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
(147001029, 35584, 1, 16, 1234, 1, 4, '', 0, 0, 2754.9, -5393.37, 111.53, 2.618, 300, 3, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
(147001030, 35584, 1, 16, 1234, 1, 4, '', 0, 0, 2651.42, -5474.5, 114.16, 2.094, 300, 3, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
(147001031, 35584, 1, 16, 1234, 1, 4, '', 0, 0, 2736.28, -5427.08, 110.41, 2.618, 300, 3, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
(147001032, 35584, 1, 16, 1234, 1, 4, '', 0, 0, 2702.89, -5465.39, 113.52, 1.763, 300, 3, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
(147001033, 35584, 1, 16, 1234, 1, 4, '', 0, 0, 2665, -5456.6, 115.9, 1.88, 300, 3, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
(147001034, 35585, 1, 16, 1234, 1, 4, '', 27823, 0, 2567.69, -5470.25, 133.18, 2.88, 300, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
(147001035, 35585, 1, 16, 1234, 1, 4, '', 27823, 0, 2706.82, -5458.95, 133.13, 2.88, 300, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
(147001036, 35585, 1, 16, 1234, 1, 4, '', 27823, 0, 2776.37, -5324.62, 128.4, 2.88, 300, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
(147001037, 35585, 1, 16, 1234, 1, 4, '', 27823, 0, 2757.63, -5389.43, 126.12, 2.88, 300, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0);

DELETE FROM `smart_scripts` WHERE `entryorguid` IN (35563, 35565) AND `source_type` = 0 AND `id` = 0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(35565, 0, 0, 0, '', 60, 0, 100, 0, 1000, 1000, 10000, 10000, 0, 11, 67734, 34, 0, 0, 0, 0, 19, 35585, 40, 0, 0, 0, 0, 0, 0, 'Mennar Acolyte - Update - Channel ward beam on nearest Shield Bunny'),
(35563, 0, 0, 0, '', 0, 0, 100, 0, 3000, 20000, 25000, 45000, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Mennar Defender - In Combat - Say');

DELETE FROM `creature_text` WHERE `CreatureID` = 35563 AND `GroupID` = 0;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextID`, `MinTimer`, `MaxTimer`, `SpellID`, `comment`) VALUES
(35563, 0, 0, 'We mustn''t allow them through!', 12, 0, 100, 0, 0, 0, 35878, 0, 0, 0, 'Mennar Defender - fighting'),
(35563, 0, 1, 'More? Where are they all coming from!?', 12, 0, 100, 0, 0, 0, 35879, 0, 0, 0, 'Mennar Defender - fighting'),
(35563, 0, 2, 'Stop them!', 12, 0, 100, 0, 0, 0, 35880, 0, 0, 0, 'Mennar Defender - fighting'),
(35563, 0, 3, 'They''re storming the walls!', 12, 0, 100, 0, 0, 0, 35881, 0, 0, 0, 'Mennar Defender - fighting'),
(35563, 0, 4, 'We''re being overrun!', 12, 0, 100, 0, 0, 0, 35882, 0, 0, 0, 'Mennar Defender - fighting'),
(35563, 0, 5, 'Hold them off - just hold them off. The Archmage has a plan.', 12, 0, 100, 0, 0, 0, 35883, 0, 0, 0, 'Mennar Defender - fighting');
