-- Silverpine Forest, Fenris Isle: Rise, Forsaken (27097) and No Escape (27099). Agatha is the player's guardian from Rise, Forsaken
-- until No Escape is turned in (Bond of the Val'kyr), raises the Hillsbrad Refugees the player kills, and on No Escape leads the
-- player into Fenris Keep, where the Fenris Keep Camera plays the meeting of the human leaders, then flies the player back to
-- Forsaken High Command (zone_silverpine_forest.cpp, ported from MoP / TrinityCore).
-- Once Rise, Forsaken is rewarded the keep is guarded (phase 266, TDB phase_area 172/235 and spawns): the Worgen Sentries and the
-- Fenris Keep Stalker appear; areatrigger 6230 itself belongs to phase 266 (AreaTrigger.db2), so the meeting can only start there.
-- Legion had: Sylvanas summoning the Cities in Dust Agatha (46034) on Rise, Forsaken; the refugees crediting every kill and
-- summoning one fixed trooper per entry, with or without Agatha; no vehicle on Agatha or the camera; no sentries; no phase for
-- areatrigger 6230 (so No Escape could never start); no positions for the meeting's actors.
-- Removes/replaces Legion rows: smart_scripts 44365 id 0 (accept Rise, Forsaken -> invoker casts 85870, the Cities in Dust Agatha:
-- with the bond the player would have had two), 44951 id 0 (credit when hit by Raise Forsaken, which she casts and never receives),
-- 44954 ids 0-1 and 44966 ids 0-1 (on death: cast 84001 / 84004 and Kill Credit 44953 to the killer); creature_template 44951
-- npcflag 3 -> 2, VehicleId 0 -> 1109, HoverHeight 1 -> 2.2, AIName SmartAI -> ScriptName; 44954/44966 AIName SmartAI -> ScriptName; 45003
-- VehicleId 0 -> 1070. Legion's Death Walk spell_area rows (85451) stay.

-- Bond of the Val'kyr's spell_area rows (83979 on 130/172/235/927/1338/5369, TDB) are in B's draft 2026_11_14_27, which lands
-- with this file: taking Rise, Forsaken applies the bond (Player::SetQuestUpdate autocast), turning No Escape in removes it.

-- Lady Sylvanas Windrunner: Legion's row 0 summoned the Cities in Dust Agatha (85870 -> 46034) on accepting Rise, Forsaken; the bond
-- gives the Fenris Isle Agatha (44951) instead. Her other Legion rows (The Warchief Cometh) are A1's and stay.
DELETE FROM `smart_scripts` WHERE `entryorguid` = 44365 AND `source_type` = 0 AND `id` = 0 AND `event_type` = 19 AND `action_param1` = 85870;

DELETE FROM `spell_script_names` WHERE `spell_id` IN (83979, 83993, 83997);
-- Raise Forsaken (83993) gives the raise's credit to Agatha's owner in its script, instead of its Kill Credit trigger through
-- TARGET_UNIT_MASTER (ours: whether Legion's trigger chain ends on the player is not certain; the script counts each raise once)
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(83979, 'spell_silverpine_bond_of_the_valkyr'),
(83993, 'spell_silverpine_raise_forsaken_fenris_isle'),
(83997, 'spell_silverpine_forsaken_trooper_masterscript_fenris_isle');

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 13 AND `SourceEntry` = 83978;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(13, 1, 83978, 0, 0, 31, 0, 3, 44951, 0, 0, 0, '', 'Agatha Broadcast - Target Agatha');

-- Agatha: vehicle 1109 (TDB; Legion had none, so the player could not ride her back), hovering (AnimTier 3) with Death Walk, which
-- as an area aura of her owner lets the player walk on Lordamere Lake while she is near (TDB addon). Legion's SmartAI row (credit on
-- being hit by Raise Forsaken, which she casts and never receives) goes with the AIName.
UPDATE `creature_template` SET `npcflag` = 2, `VehicleId` = 1109, `HoverHeight` = 2.2, `AIName` = '', `ScriptName` = 'npc_silverpine_agatha_fenris_isle' WHERE `entry` = 44951;
-- She also offers No Escape (both TDBs: creature_queststarter 44951/27099, npcflag 2 quest giver only): a player who closed the
-- auto-accept popup of the remote Rise, Forsaken turn-in takes it from her. Legion's npcflag 3 put a talk cursor on her with no
-- gossip menu behind it.
DELETE FROM `creature_queststarter` WHERE `id` = 44951 AND `quest` = 27099;
INSERT INTO `creature_queststarter` (`id`, `quest`) VALUES (44951, 27099);
DELETE FROM `smart_scripts` WHERE `entryorguid` = 44951 AND `source_type` = 0;
DELETE FROM `creature_template_addon` WHERE `entry` = 44951;
INSERT INTO `creature_template_addon` (`entry`, `path_id`, `mount`, `bytes1`, `bytes2`, `emote`, `auras`) VALUES
(44951, 0, 0, 50331648, 1, 0, '85451');

DELETE FROM `creature_text` WHERE `CreatureID` = 44951;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextID`, `MinTimer`, `MaxTimer`, `SpellID`, `comment`) VALUES
(44951, 0, 0, 'Death is only the beginning.', 12, 0, 100, 0, 0, 0, 45090, 0, 0, 0, 'Agatha - Broadcast'),
(44951, 0, 1, 'Different master, same insatiable thirst for power.', 12, 0, 100, 0, 0, 0, 45093, 0, 0, 0, 'Agatha - Broadcast'),
(44951, 0, 2, 'Do you feel it, $n? The darkness surrounds us.', 12, 0, 100, 0, 0, 0, 45097, 0, 0, 0, 'Agatha - Broadcast'),
(44951, 0, 3, 'I long for the frozen wastes of Northrend.', 12, 0, 100, 0, 0, 0, 45096, 0, 0, 0, 'Agatha - Broadcast'),
(44951, 0, 4, 'I sense doom in your future, $n.', 12, 0, 100, 0, 0, 0, 45094, 0, 0, 0, 'Agatha - Broadcast'),
(44951, 0, 5, 'Life is meaningless. It is in the afterlife that we are truly tested.', 12, 0, 100, 0, 0, 0, 45098, 0, 0, 0, 'Agatha - Broadcast'),
(44951, 0, 6, 'The warmth of this place sickens me.', 12, 0, 100, 0, 0, 0, 45095, 0, 0, 0, 'Agatha - Broadcast'),
(44951, 0, 7, 'Through me the Banshee Queen sees all...', 12, 0, 100, 0, 0, 0, 45099, 0, 0, 0, 'Agatha - Broadcast'),
(44951, 0, 8, 'Waste no time, $n. We mustn''t keep the Banshee Queen waiting.', 12, 0, 100, 0, 0, 0, 45092, 0, 0, 0, 'Agatha - Broadcast'),
(44951, 1, 0, 'Bow before your new master!', 14, 0, 100, 0, 0, 0, 45114, 0, 0, 0, 'Agatha - Rise, Forsaken'),
(44951, 1, 1, 'Rise and destroy our enemies!', 14, 0, 100, 0, 0, 0, 45115, 0, 0, 0, 'Agatha - Rise, Forsaken'),
(44951, 1, 2, 'Rise, $n! Become Forsaken!', 14, 0, 100, 0, 0, 0, 45091, 0, 0, 0, 'Agatha - Rise, Forsaken'),
(44951, 2, 0, 'This way, $n. We will take them by surprise.', 12, 0, 100, 1, 0, 0, 45193, 0, 0, 0, 'Agatha - No Escape'),
(44951, 3, 0, 'Run...', 12, 0, 100, 457, 0, 0, 45184, 0, 0, 0, 'Agatha - No Escape'),
(44951, 4, 0, 'RUN!', 12, 0, 100, 457, 0, 0, 45185, 0, 0, 0, 'Agatha - No Escape');

-- Agatha flies the player from Fenris Keep back to Forsaken High Command (TrinityCore path; points 0-based in the script's MovementInform)
DELETE FROM `waypoint_data` WHERE `id` = 449510;
INSERT INTO `waypoint_data` (`id`, `point`, `position_x`, `position_y`, `position_z`, `orientation`, `delay`, `delay_chance`, `move_type`, `speed`, `action`, `action_chance`, `entry`, `wpguid`) VALUES
(449510, 1, 978.75, 682.571, 74.9817, 0, 0, 0, 1, 0, 0, 100, 0, 0),
(449510, 2, 979.691, 672.536, 74.9817, 0, 0, 0, 1, 0, 0, 100, 0, 0),
(449510, 3, 984.573, 670.793, 75.4262, 0, 0, 0, 1, 0, 0, 100, 0, 0),
(449510, 4, 997.752, 671.819, 69.7039, 0, 0, 0, 1, 0, 0, 100, 0, 0),
(449510, 5, 998.248, 683.655, 70.2039, 0, 0, 0, 1, 0, 0, 100, 0, 0),
(449510, 6, 1012.42, 684.455, 65.1761, 0, 0, 0, 1, 0, 0, 100, 0, 0),
(449510, 7, 1011.69, 695.212, 60.9817, 0, 0, 0, 1, 0, 0, 100, 0, 0),
(449510, 8, 996.165, 694.927, 60.9817, 0, 0, 0, 1, 0, 0, 100, 0, 0),
(449510, 9, 995.677, 709.804, 60.9817, 0, 0, 0, 1, 0, 0, 100, 0, 0),
(449510, 10, 982.948, 711.526, 60.9817, 0, 0, 0, 1, 0, 0, 100, 0, 0),
(449510, 11, 983.938, 689.569, 60.2873, 0, 0, 0, 1, 0, 0, 100, 0, 0),
(449510, 12, 961.075, 688.958, 60.2873, 0, 0, 0, 1, 0, 0, 100, 0, 0),
(449510, 13, 933.366, 687.901, 70.0651, 0, 0, 0, 1, 0, 0, 100, 0, 0),
(449510, 14, 871.441, 700.913, 91.8428, 0, 1200, 0, 1, 0, 0, 100, 0, 0),
(449510, 15, 843.257, 730.168, 99.0837, 0, 0, 0, 1, 0, 0, 100, 0, 0),
(449510, 16, 891.191, 859.995, 99.0837, 0, 0, 0, 1, 0, 0, 100, 0, 0),
(449510, 17, 1167.72, 992.175, 99.0837, 0, 0, 0, 1, 0, 0, 100, 0, 0),
(449510, 18, 1343, 1029.57, 62.7226, 0, 0, 0, 1, 0, 0, 100, 0, 0),
(449510, 19, 1367.74, 1034.35, 54.1671, 0, 0, 0, 1, 0, 0, 100, 0, 0);

-- Hillsbrad Refugees: raised by the player's Agatha when the player kills them. Legion's rows credited every kill directly and
-- summoned one fixed trooper per entry (84001 / 84004), with or without Agatha; the quest text has Agatha raise them.
UPDATE `creature_template` SET `AIName` = '', `ScriptName` = 'npc_silverpine_hillsbrad_refugee' WHERE `entry` IN (44954, 44966);
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (44954, 44966) AND `source_type` = 0;

-- Forsaken Troopers: the raised refugees, of the refugee's own model; they speak and leave (Legion has no spawns of them)
UPDATE `creature_template` SET `AIName` = '', `ScriptName` = 'npc_silverpine_forsaken_trooper_fenris_isle' WHERE `entry` BETWEEN 44958 AND 44965;
DELETE FROM `creature_text` WHERE `CreatureID` BETWEEN 44958 AND 44965;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextID`, `MinTimer`, `MaxTimer`, `SpellID`, `comment`)
SELECT e.`entry`, 0, t.`id`, t.`txt`, 12, 0, 100, 16, 0, 0, t.`bt`, 0, 0, 0, 'Forsaken Trooper - Raised'
FROM (SELECT 44958 AS `entry` UNION SELECT 44959 UNION SELECT 44960 UNION SELECT 44961 UNION SELECT 44962 UNION SELECT 44963 UNION SELECT 44964 UNION SELECT 44965) e
JOIN (SELECT 0 AS `id`, 'I am Forsaken.' AS `txt`, 45106 AS `bt` UNION SELECT 1, 'For the glory of the Dark Lady!', 45107
      UNION SELECT 2, 'Wha... What has happened?', 45108 UNION SELECT 3, 'I am eternal... I am death.', 45109 UNION SELECT 4, 'I LIVE!', 45111) t;

-- Worgen Sentries and the Fenris Keep Stalker, phase 266 (TDB 12.1.0 spawns 395705-395710; Legion had none)
UPDATE `creature_template` SET `AIName` = '', `ScriptName` = 'npc_silverpine_worgen_sentry' WHERE `entry` = 44987;
DELETE FROM `creature_text` WHERE `CreatureID` = 44987;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextID`, `MinTimer`, `MaxTimer`, `SpellID`, `comment`) VALUES
(44987, 0, 0, 'Hurry, my lord! The enemy is upon us!', 14, 0, 100, 0, 0, 0, 45128, 0, 0, 0, 'Worgen Sentry - Death'),
(44987, 0, 1, 'They come!', 14, 0, 100, 0, 0, 0, 45127, 0, 0, 0, 'Worgen Sentry - Death');

DELETE FROM `creature` WHERE `guid` BETWEEN 146940500 AND 146940505;
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseMask`, `PhaseId`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `spawndist`, `MovementType`) VALUES
(146940500, 44987, 0, 130, 235, 1, 1, '266', 985.293, 689.312, 59.4764, 3.19127, 120, 0, 0),
(146940501, 44987, 0, 130, 235, 1, 1, '266', 979.146, 666.453, 60.9757, 6.27395, 120, 0, 2),
(146940502, 44987, 0, 130, 235, 1, 1, '266', 999.823, 712.408, 60.9755, 3.14414, 120, 0, 2),
(146940503, 44987, 0, 130, 235, 1, 1, '266', 1011.31, 695.133, 60.9755, 3.15591, 120, 0, 0),
(146940504, 44987, 0, 130, 235, 1, 1, '266', 996.279, 690.808, 69.7955, 0.163545, 120, 0, 0),
(146940505, 45032, 0, 130, 235, 1, 1, '266', 978.801, 689.085, 74.8985, 0.021992, 120, 0, 0);
DELETE FROM `creature_addon` WHERE `guid` BETWEEN 146940500 AND 146940505;
INSERT INTO `creature_addon` (`guid`, `path_id`, `mount`, `bytes1`, `bytes2`, `emote`, `auras`) VALUES
(146940500, 0, 0, 0, 1, 27, ''),
(146940501, 1469405010, 0, 0, 1, 0, ''),
(146940502, 1469405020, 0, 0, 1, 0, ''),
(146940503, 0, 0, 0, 1, 27, ''),
(146940504, 0, 0, 0, 1, 27, '');
DELETE FROM `waypoint_data` WHERE `id` IN (1469405010, 1469405020);
INSERT INTO `waypoint_data` (`id`, `point`, `position_x`, `position_y`, `position_z`, `orientation`, `delay`, `delay_chance`, `move_type`, `speed`, `action`, `action_chance`, `entry`, `wpguid`) VALUES
(1469405010, 1, 1001.85, 667.365, 60.9754, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(1469405010, 2, 979.146, 666.453, 60.9757, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(1469405020, 1, 977.275, 711.484, 60.9751, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(1469405020, 2, 999.823, 712.408, 60.9755, 0, 0, 0, 0, 0, 0, 100, 0, 0);

-- Phase 266 on Fenris Isle (172) and in Fenris Keep (235) once Rise, Forsaken is rewarded (TDB phase_area 172/235 with QUESTSTATE
-- rewarded): two ElseGroups, quest rewarded AND area (PhaseMgr accepts CONDITION_AREAID and recalculates on area change), so the
-- player's later summons elsewhere in the zone do not inherit 266. The sentries, the stalker and areatrigger 6230 are in 235. Phase id only:
-- phasemask 0, so the player's server mask stays whatever the zone's other definitions give; flags 16 as every Silverpine
-- definition (never 0x1 overwrite / 0x2 stop).
-- Only the five sentries, the stalker and areatrigger 6230 carry phase 266.
DELETE FROM `phase_definitions` WHERE `zoneId` = 130 AND `entry` = 20;
INSERT INTO `phase_definitions` (`zoneId`, `entry`, `phasemask`, `phaseId`, `PreloadMapID`, `VisibleMapID`, `UiWorldMapAreaID`, `flags`, `comment`) VALUES
(130, 20, 0, '266', 0, 0, 0, 16, 'Silverpine Forest - Fenris Keep guarded (No Escape) once Rise, Forsaken is rewarded');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 23 AND `SourceGroup` = 130 AND `SourceEntry` = 20;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(23, 130, 20, 0, 0, 8, 0, 27097, 0, 0, 0, 0, '', 'Silverpine Forest - phase 266 once Rise, Forsaken is rewarded'),
(23, 130, 20, 0, 0, 23, 0, 172, 0, 0, 0, 0, '', 'Silverpine Forest - phase 266 on Fenris Isle'),
(23, 130, 20, 0, 1, 8, 0, 27097, 0, 0, 0, 0, '', 'Silverpine Forest - phase 266 once Rise, Forsaken is rewarded'),
(23, 130, 20, 0, 1, 23, 0, 235, 0, 0, 0, 0, '', 'Silverpine Forest - phase 266 in Fenris Keep');

-- No Escape starts on entering Fenris Keep with Agatha
DELETE FROM `areatrigger_scripts` WHERE `entry` = 6230;
INSERT INTO `areatrigger_scripts` (`entry`, `ScriptName`) VALUES (6230, 'at_silverpine_no_escape');

-- The Fenris Keep Camera (vehicle 1070, TDB; Legion had none, so Summon Fenris Camera could not seat the player) and its actors
UPDATE `creature_template` SET `AIName` = '', `VehicleId` = 1070, `ScriptName` = 'npc_silverpine_fenris_keep_camera' WHERE `entry` = 45003;
UPDATE `creature_template` SET `AIName` = '', `ScriptName` = 'npc_silverpine_fenris_keep_actor' WHERE `entry` IN (44989, 44990, 44993, 44994, 44995, 44996, 44997, 45002);

-- Where Summon Fenris Actors put them (MoP/TDB rows; Legion had none and its table has no effIndex)
DELETE FROM `spell_target_position` WHERE `id` BETWEEN 84054 AND 84061;
INSERT INTO `spell_target_position` (`id`, `target_map`, `target_position_x`, `target_position_y`, `target_position_z`, `target_orientation`) VALUES
(84054, 0, 994.53, 687.74, 74.8984, 0),
(84055, 0, 994.562, 691.186, 74.8984, 0),
(84056, 0, 1002.52, 693.027, 76.1922, 0),
(84057, 0, 1002.76, 687.195, 76.1922, 0),
(84058, 0, 1002.8, 684.256, 76.1922, 0),
(84059, 0, 1000.67, 689.759, 76.1922, 0),
(84060, 0, 1002.7, 695.775, 76.1922, 0),
(84061, 0, 1004.53, 688.619, 76.1922, 0);

DELETE FROM `creature_text` WHERE `CreatureID` IN (44989, 44996);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextID`, `MinTimer`, `MaxTimer`, `SpellID`, `comment`) VALUES
(44989, 0, 0, 'The Forsaken have broken through your defenses, magistrate.', 12, 0, 100, 396, 0, 0, 45161, 0, 0, 0, 'Lord Darius Crowley - No Escape'),
(44989, 1, 0, 'You are out of time.', 12, 0, 100, 274, 0, 0, 45162, 0, 0, 0, 'Lord Darius Crowley - No Escape'),
(44989, 2, 0, 'A decision must be made!', 12, 0, 100, 5, 0, 0, 45163, 0, 0, 0, 'Lord Darius Crowley - No Escape'),
(44989, 3, 0, 'Die in battle and be raised as a servant of the Forsaken or...', 12, 0, 100, 396, 0, 0, 45164, 0, 0, 0, 'Lord Darius Crowley - No Escape'),
(44989, 4, 0, 'Drink in my blood and be reborn as worgen, immune to the depravity of the Forsaken.', 12, 0, 100, 5, 0, 0, 45165, 0, 0, 0, 'Lord Darius Crowley - No Escape'),
(44989, 5, 0, 'Help us destroy the Forsaken and retake Lordaeron for the Alliance!', 12, 0, 100, 5, 0, 0, 45166, 0, 0, 0, 'Lord Darius Crowley - No Escape'),
(44996, 0, 0, 'We would rather die than be turned into worgen, but seeing as how even death provides no relief from the atrocities of this war...', 12, 0, 100, 1, 0, 0, 45167, 0, 0, 0, 'Magistrate Henry Maleb - No Escape'),
(44996, 1, 0, 'We choose vengeance!', 12, 0, 100, 5, 0, 0, 45168, 0, 0, 0, 'Magistrate Henry Maleb - No Escape');

-- The Worgen Sentries keep Legion's fixed level 12-13 otherwise; they scale 10-60 as the zone's other hostiles (ours, 2026_11_14_73)
DELETE FROM `creature_template_scaling` WHERE `Entry` = 44987;
INSERT INTO `creature_template_scaling` (`Entry`, `LevelScalingMin`, `LevelScalingMax`, `LevelScalingDeltaMin`, `LevelScalingDeltaMax`, `LevelScalingDuration`) VALUES
(44987, 10, 60, 0, 0, 0);
