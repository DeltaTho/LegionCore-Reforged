-- Azshara, quest 14249 Shear Will: Will Robotronic changes into his Ironfeather set at the turn-in (35648 -> 37151,
-- per player), says his line. Adapted from MoP (2026_12_14_77).
-- Legion's Will 35648 stood visible to everybody (no 49414) and never changed; 37151 had no spawn.

-- 1. Who sees which Will, in area 4834 Ruins of Nordressa (69949 / 69948 are castable there only, AreaGroup 2163):
--    See Quest Invis 1 (69949) until 14249 is rewarded, See Quest Invis 2 (69948) from then on (the quest's reward
--    spell 69950 force-casts 69948 once; this row keeps it over a relog and a return). quest_end_status 43 = none,
--    complete, incomplete, failed; quest_start_status 64 = rewarded (TrinityCore convention, as Legion's core reads it).
DELETE FROM `spell_area` WHERE `spell` IN (69949, 69948) AND `area` = 4834;
INSERT INTO `spell_area` (`spell`, `area`, `quest_start`, `quest_end`, `aura_spell`, `racemask`, `classmask`, `active_event`, `gender`, `autocast`, `quest_start_status`, `quest_end_status`) VALUES
(69949, 4834, 0,     14249, 0, 0, 0, 0, 2, 1, 0,  43),
(69948, 4834, 14249, 0,     0, 0, 0, 0, 2, 1, 64, 0);

-- 2. 35648 gets Generic Quest Invisibility 1 (49414, as TDB 12.1), 37151 Generic Quest Invisibility 2 (49415).
UPDATE `creature_template_addon` SET `auras` = '49414' WHERE `entry` = 35648;
DELETE FROM `creature_template_addon` WHERE `entry` = 37151;
INSERT INTO `creature_template_addon` (`entry`, `path_id`, `mount`, `bytes1`, `bytes2`, `emote`, `auras`) VALUES
(37151, 0, 0, 65536, 1, 0, '49415');

-- 3. 37151 as TDB 12.1 and 4.4.2 (npcflag 2, unit_flags 768, unit_class 8, speeds 1.14286 / 1) and its spawn on the
--    spot of 35648 (Legion guid 99374), as on MoP; no TDB has a spawn of 37151.
UPDATE `creature_template` SET `npcflag` = 2, `unit_flags` = 768, `unit_class` = 8, `speed_walk` = 1.14286, `speed_run` = 1 WHERE `entry` = 37151;
DELETE FROM `creature` WHERE `guid` = 147001500;
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseMask`, `PhaseId`, `modelid`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `spawndist`, `currentwaypoint`, `curhealth`, `curmana`, `MovementType`, `npcflag`, `npcflag2`, `unit_flags`, `dynamicflags`, `AiID`, `MovementID`, `MeleeID`, `isActive`, `skipClone`, `personal_size`, `isTeemingSpawn`, `unit_flags3`) VALUES
(147001500, 37151, 1, 16, 4834, 1, 1, '', 0, 0, 4606.85, -5973.11, 155.321, 5.58505, 120, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0);

-- 4. The two Wills scale with the zone like the three other apprentices on the platform (10-60), and so does the
--    Image of Archmage Xylem: in the 7.3.5 old world quest NPCs scale with their zone (lint L9; Legion had it fixed at 80).
DELETE FROM `creature_template_scaling` WHERE `Entry` IN (35187, 35648, 37151);
INSERT INTO `creature_template_scaling` (`Entry`, `LevelScalingMin`, `LevelScalingMax`, `LevelScalingDeltaMin`, `LevelScalingDeltaMax`, `LevelScalingDuration`, `VerifiedBuild`) VALUES
(35187, 10, 60, 0, 0, 0, 0),
(35648, 10, 60, 0, 0, 0, 0),
(37151, 10, 60, 0, 0, 0, 0);

-- 5. "Ooooh... looking sexy!" at the turn-in (wiki; BroadcastText 36940, enUS and frFR), said by the Ironfeather Will.
DELETE FROM `creature_text` WHERE `CreatureID` = 37151 AND `GroupID` = 0;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextID`, `MinTimer`, `MaxTimer`, `SpellID`, `comment`) VALUES
(37151, 0, 0, 'Ooooh... looking sexy!', 12, 0, 100, 0, 0, 0, 36940, 0, 0, 0, 'Will Robotronic (Ironfeather) - 14249 Shear Will rewarded');
DELETE FROM `creature_text_locale` WHERE `CreatureID` = 37151 AND `GroupID` = 0 AND `Locale` = 'frFR';
INSERT INTO `creature_text_locale` (`CreatureID`, `GroupID`, `ID`, `Locale`, `Text`) VALUES
(37151, 0, 0, 'frFR', CONVERT(UNHEX('57616F75682E2E2E2053757065722073657879C2A021') USING utf8mb4)); -- broadcast_text_locale 36940 frFR
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 35648 AND `ScriptName` = '';
DELETE FROM `smart_scripts` WHERE `entryorguid` = 35648 AND `source_type` = 0 AND `id` = 0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(35648, 0, 0, 0, '', 20, 0, 100, 0, 14249, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 19, 37151, 10, 0, 0, 0, 0, 0, 0, 'Will Robotronic - On Quest Shear Will Rewarded - Ironfeather Will 37151 says line 0');

-- 6. Progress text as sniffed (quest-checks T1 STRONG, TDB 12.1 and 4.4.2): "robe's", not "robes".
UPDATE `quest_request_items` SET `CompletionText` = 'My robe''s looking pretty good. Did you bring those feathers?' WHERE `ID` = 14249;
