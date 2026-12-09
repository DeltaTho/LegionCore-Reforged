-- Azshara, quest 14345 Wash Out: unblock Wash Out (remove obsolete PrevQuestID 14133), Ergll drinks/speaks and puts
-- the player on Gurgll the Tracking Turtle (36531), who carries him to Sorata Firespinner in the Ruins of Nordressa.
-- Ships with npc_azshara_gurgll (event brief in B1-sea-shrine-ergll-and-xylem-intro.md).
-- Adapted from MoP (2026_12_15_04_world.sql) for Legion 7.3.5:
--   - CRITICAL Legion-only fix 1: quest 14345 had PrevQuestID = 14133 (obsolete UNAVAILABLE quest with no starter),
--     blocking Wash Out and the rest of the chain. Clears 14345.PrevQuestID and joins 14324 to ExclusiveGroup -14131
--     pointing to 14345 (A2 hand-off H-2 adds 14131 and 14132 to group -14131).
--   - CRITICAL Legion-only fix 2: 36531 Gurgll had VehicleId = 0 in world_legion, causing 68911 SUMMON_CATEGORY_VEHICLE
--     to drop seating (SpellEffects.cpp:4030). Sets VehicleId = 526 (seat 6066, verified in 7.3.5 DB2).
--   - Restores 35142 Ergll npcflag = 3 (clears stray bit 0x8 UNK2) and unit_flags = 768 (0x300 IMMUNE_TO_PC|NPC, both TDBs).

-- 1. Unblock 14345 Wash Out and link 14324 -> 14345 in group -14131.
UPDATE `quest_template_addon` SET `PrevQuestID` = 0 WHERE `ID` = 14345;
UPDATE `quest_template_addon` SET `NextQuestID` = 14345, `ExclusiveGroup` = -14131 WHERE `ID` = 14324;

-- 2. Ergll 35142 and Gurgll 36531 texts (BroadcastTextID 36484, 36485, 36502 verified in hotfixes_legion + frFR locale).
DELETE FROM `creature_text` WHERE (`CreatureID` = 35142 AND `GroupID` IN (0, 1)) OR (`CreatureID` = 36531 AND `GroupID` = 0);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextID`, `MinTimer`, `MaxTimer`, `SpellID`, `comment`) VALUES
(35142, 0, 0, '%s takes a drink of his brew and jitters uncontrollably for a few moments.', 16, 0, 100, 0, 0, 0, 36484, 0, 0, 0, 'Ergll - Wash Out accepted'),
(35142, 1, 0, 'That''s the stuff! All awake now. Tasty!', 12, 0, 100, 0, 0, 0, 36485, 0, 0, 0, 'Ergll - Wash Out accepted'),
(36531, 0, 0, '%s makes a heavy snort as he sniffs and nibbles at Sorata''s clothes.', 16, 0, 100, 0, 0, 0, 36502, 0, 0, 0, 'Gurgll the Tracking Turtle - arrival at Sorata');

-- 3. Ergll 35142 SmartAI (ids 0-2 only) and TDB-matched flags.
UPDATE `creature_template` SET `AIName` = 'SmartAI', `npcflag` = 3, `unit_flags` = 768 WHERE `entry` = 35142;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 35142 AND `source_type` = 0 AND `id` IN (0, 1, 2);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`,
 `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`,
 `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`,
 `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(35142, 0, 0, 1, '', 19, 0, 100, 0, 14345, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Ergll - On Quest Wash Out Accepted - Emote (drinks his brew)'),
(35142, 0, 1, 2, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Ergll - Linked - Say That''s the stuff'),
(35142, 0, 2, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 11, 69943, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Ergll - Linked - Cast Forcecast Summon Gurgll on Invoker');

-- 4. Gurgll 36531: VehicleId 526, speed 12 yd/s (1.71429), ride script, and 94-point roundabout path in `waypoints`.
UPDATE `creature_template` SET `VehicleId` = 526, `ScriptName` = 'npc_azshara_gurgll', `speed_run` = 1.71429 WHERE `entry` = 36531;
DELETE FROM `waypoints` WHERE `entry` = 36531;
INSERT INTO `waypoints` (`entry`, `pointid`, `position_x`, `position_y`, `position_z`, `point_comment`) VALUES
(36531, 1, 4045.47, -7271.37, 4.04, 'Gurgll the Tracking Turtle - Wash Out ride'),
(36531, 2, 4038.35, -7290.49, -1.00, 'Gurgll the Tracking Turtle - Wash Out ride (waterline)'),
(36531, 3, 4034.91, -7299.71, -1.00, 'Gurgll the Tracking Turtle - Wash Out ride (swimming)'),
(36531, 4, 4011.99, -7318.03, -1.00, 'Gurgll the Tracking Turtle - Wash Out ride (swimming)'),
(36531, 5, 3999.65, -7345.31, -1.00, 'Gurgll the Tracking Turtle - Wash Out ride (swimming)'),
(36531, 6, 3988.66, -7373.19, -1.00, 'Gurgll the Tracking Turtle - Wash Out ride (swimming)'),
(36531, 7, 3978.00, -7401.21, -1.00, 'Gurgll the Tracking Turtle - Wash Out ride (swimming)'),
(36531, 8, 3968.30, -7429.56, -1.00, 'Gurgll the Tracking Turtle - Wash Out ride (swimming)'),
(36531, 9, 3959.88, -7458.34, -1.00, 'Gurgll the Tracking Turtle - Wash Out ride (swimming)'),
(36531, 10, 3952.78, -7487.39, -1.00, 'Gurgll the Tracking Turtle - Wash Out ride (swimming)'),
(36531, 11, 3952.00, -7517.35, -1.00, 'Gurgll the Tracking Turtle - Wash Out ride (swimming)'),
(36531, 12, 3958.64, -7546.17, -1.00, 'Gurgll the Tracking Turtle - Wash Out ride (swimming)'),
(36531, 13, 3978.65, -7568.11, -1.00, 'Gurgll the Tracking Turtle - Wash Out ride (swimming)'),
(36531, 14, 4005.35, -7581.58, -1.00, 'Gurgll the Tracking Turtle - Wash Out ride (swimming)'),
(36531, 15, 4032.94, -7593.24, -1.00, 'Gurgll the Tracking Turtle - Wash Out ride (swimming)'),
(36531, 16, 4058.95, -7608.15, -1.00, 'Gurgll the Tracking Turtle - Wash Out ride (swimming)'),
(36531, 17, 4087.65, -7615.97, -1.00, 'Gurgll the Tracking Turtle - Wash Out ride (swimming)'),
(36531, 18, 4117.65, -7615.85, -1.00, 'Gurgll the Tracking Turtle - Wash Out ride (swimming)'),
(36531, 19, 4145.19, -7604.95, -1.00, 'Gurgll the Tracking Turtle - Wash Out ride (swimming)'),
(36531, 20, 4167.28, -7584.72, -1.00, 'Gurgll the Tracking Turtle - Wash Out ride (swimming)'),
(36531, 21, 4188.50, -7563.50, -1.00, 'Gurgll the Tracking Turtle - Wash Out ride (swimming)'),
(36531, 22, 4209.71, -7542.29, -1.00, 'Gurgll the Tracking Turtle - Wash Out ride (swimming)'),
(36531, 23, 4230.59, -7520.76, -1.00, 'Gurgll the Tracking Turtle - Wash Out ride (swimming)'),
(36531, 24, 4249.02, -7497.10, -1.00, 'Gurgll the Tracking Turtle - Wash Out ride (swimming)'),
(36531, 25, 4267.42, -7473.44, -1.00, 'Gurgll the Tracking Turtle - Wash Out ride (swimming)'),
(36531, 26, 4287.82, -7451.46, -1.00, 'Gurgll the Tracking Turtle - Wash Out ride (swimming)'),
(36531, 27, 4296.00, -7440.00, -1.00, 'Gurgll the Tracking Turtle - Wash Out ride (swimming)'),
(36531, 28, 4292.23, -7427.45, -1.00, 'Gurgll the Tracking Turtle - Wash Out ride (waterline)'),
(36531, 29, 4288.53, -7415.10, 2.64, 'Gurgll the Tracking Turtle - Wash Out ride'),
(36531, 30, 4292.62, -7387.54, 8.68, 'Gurgll the Tracking Turtle - Wash Out ride'),
(36531, 31, 4289.00, -7359.68, 8.22, 'Gurgll the Tracking Turtle - Wash Out ride'),
(36531, 32, 4275.61, -7326.20, 7.59, 'Gurgll the Tracking Turtle - Wash Out ride'),
(36531, 33, 4269.80, -7299.17, 10.06, 'Gurgll the Tracking Turtle - Wash Out ride'),
(36531, 34, 4274.00, -7278.00, 13.92, 'Gurgll the Tracking Turtle - Wash Out ride'),
(36531, 35, 4280.00, -7250.00, 19.59, 'Gurgll the Tracking Turtle - Wash Out ride'),
(36531, 36, 4283.54, -7220.40, 22.52, 'Gurgll the Tracking Turtle - Wash Out ride'),
(36531, 37, 4270.78, -7195.62, 26.58, 'Gurgll the Tracking Turtle - Wash Out ride'),
(36531, 38, 4256.85, -7171.69, 31.33, 'Gurgll the Tracking Turtle - Wash Out ride'),
(36531, 39, 4253.53, -7144.07, 37.89, 'Gurgll the Tracking Turtle - Wash Out ride'),
(36531, 40, 4256.00, -7116.28, 43.33, 'Gurgll the Tracking Turtle - Wash Out ride'),
(36531, 41, 4261.48, -7088.96, 46.69, 'Gurgll the Tracking Turtle - Wash Out ride'),
(36531, 42, 4275.89, -7065.04, 50.51, 'Gurgll the Tracking Turtle - Wash Out ride'),
(36531, 43, 4291.69, -7042.01, 54.78, 'Gurgll the Tracking Turtle - Wash Out ride'),
(36531, 44, 4302.67, -7016.32, 62.64, 'Gurgll the Tracking Turtle - Wash Out ride'),
(36531, 45, 4311.62, -6989.80, 66.81, 'Gurgll the Tracking Turtle - Wash Out ride'),
(36531, 46, 4322.72, -6964.13, 70.74, 'Gurgll the Tracking Turtle - Wash Out ride'),
(36531, 47, 4334.43, -6938.74, 73.27, 'Gurgll the Tracking Turtle - Wash Out ride'),
(36531, 48, 4347.17, -6913.85, 78.80, 'Gurgll the Tracking Turtle - Wash Out ride'),
(36531, 49, 4359.86, -6888.71, 83.52, 'Gurgll the Tracking Turtle - Wash Out ride'),
(36531, 50, 4371.25, -6862.03, 88.09, 'Gurgll the Tracking Turtle - Wash Out ride'),
(36531, 51, 4376.57, -6836.14, 88.98, 'Gurgll the Tracking Turtle - Wash Out ride'),
(36531, 52, 4409.62, -6820.99, 93.50, 'Gurgll the Tracking Turtle - Wash Out ride'),
(36531, 53, 4421.03, -6795.53, 94.78, 'Gurgll the Tracking Turtle - Wash Out ride'),
(36531, 54, 4424.00, -6767.73, 95.62, 'Gurgll the Tracking Turtle - Wash Out ride'),
(36531, 55, 4424.00, -6739.73, 94.69, 'Gurgll the Tracking Turtle - Wash Out ride'),
(36531, 56, 4426.17, -6711.89, 95.05, 'Gurgll the Tracking Turtle - Wash Out ride'),
(36531, 57, 4430.43, -6684.21, 99.09, 'Gurgll the Tracking Turtle - Wash Out ride'),
(36531, 58, 4432.00, -6656.32, 99.43, 'Gurgll the Tracking Turtle - Wash Out ride'),
(36531, 59, 4434.95, -6628.54, 99.65, 'Gurgll the Tracking Turtle - Wash Out ride'),
(36531, 60, 4441.25, -6601.26, 102.86, 'Gurgll the Tracking Turtle - Wash Out ride'),
(36531, 61, 4446.07, -6573.69, 103.96, 'Gurgll the Tracking Turtle - Wash Out ride'),
(36531, 62, 4452.37, -6546.41, 106.14, 'Gurgll the Tracking Turtle - Wash Out ride'),
(36531, 63, 4458.83, -6519.19, 111.52, 'Gurgll the Tracking Turtle - Wash Out ride'),
(36531, 64, 4471.98, -6494.69, 117.50, 'Gurgll the Tracking Turtle - Wash Out ride'),
(36531, 65, 4482.68, -6461.98, 125.69, 'Gurgll the Tracking Turtle - Wash Out ride'),
(36531, 66, 4497.60, -6453.90, 120.97, 'Gurgll the Tracking Turtle - Wash Out ride'),
(36531, 67, 4508.22, -6428.25, 122.26, 'Gurgll the Tracking Turtle - Wash Out ride'),
(36531, 68, 4522.60, -6404.40, 123.84, 'Gurgll the Tracking Turtle - Wash Out ride'),
(36531, 69, 4540.80, -6383.10, 125.09, 'Gurgll the Tracking Turtle - Wash Out ride'),
(36531, 70, 4551.60, -6357.70, 124.94, 'Gurgll the Tracking Turtle - Wash Out ride'),
(36531, 71, 4550.80, -6329.80, 118.37, 'Gurgll the Tracking Turtle - Wash Out ride'),
(36531, 72, 4550.90, -6301.90, 113.26, 'Gurgll the Tracking Turtle - Wash Out ride'),
(36531, 73, 4544.30, -6274.90, 108.95, 'Gurgll the Tracking Turtle - Wash Out ride'),
(36531, 74, 4533.50, -6249.10, 101.92, 'Gurgll the Tracking Turtle - Wash Out ride'),
(36531, 75, 4530.00, -6221.50, 98.95, 'Gurgll the Tracking Turtle - Wash Out ride'),
(36531, 76, 4513.00, -6206.00, 98.26, 'Gurgll the Tracking Turtle - Wash Out ride'),
(36531, 77, 4496.00, -6192.63, 95.56, 'Gurgll the Tracking Turtle - Wash Out ride'),
(36531, 78, 4496.00, -6164.63, 94.96, 'Gurgll the Tracking Turtle - Wash Out ride'),
(36531, 79, 4492.75, -6136.85, 96.11, 'Gurgll the Tracking Turtle - Wash Out ride'),
(36531, 80, 4488.70, -6109.15, 97.25, 'Gurgll the Tracking Turtle - Wash Out ride'),
(36531, 81, 4478.93, -6075.29, 95.61, 'Gurgll the Tracking Turtle - Wash Out ride'),
(36531, 82, 4479.11, -6051.77, 95.39, 'Gurgll the Tracking Turtle - Wash Out ride'),
(36531, 83, 4486.86, -6025.22, 98.87, 'Gurgll the Tracking Turtle - Wash Out ride'),
(36531, 84, 4483.30, -5997.46, 98.52, 'Gurgll the Tracking Turtle - Wash Out ride'),
(36531, 85, 4480.43, -5969.63, 98.91, 'Gurgll the Tracking Turtle - Wash Out ride'),
(36531, 86, 4480.00, -5941.65, 100.86, 'Gurgll the Tracking Turtle - Wash Out ride'),
(36531, 87, 4480.00, -5913.65, 101.18, 'Gurgll the Tracking Turtle - Wash Out ride'),
(36531, 88, 4478.29, -5885.71, 103.25, 'Gurgll the Tracking Turtle - Wash Out ride'),
(36531, 89, 4476.14, -5857.79, 104.61, 'Gurgll the Tracking Turtle - Wash Out ride'),
(36531, 90, 4476.00, -5829.80, 104.87, 'Gurgll the Tracking Turtle - Wash Out ride'),
(36531, 91, 4476.00, -5801.80, 105.02, 'Gurgll the Tracking Turtle - Wash Out ride'),
(36531, 92, 4472.80, -5774.12, 105.26, 'Gurgll the Tracking Turtle - Wash Out ride'),
(36531, 93, 4463.80, -5747.66, 105.64, 'Gurgll the Tracking Turtle - Wash Out ride'),
(36531, 94, 4457.48, -5731.72, 106.23, 'Gurgll the Tracking Turtle - Wash Out ride (4 yd short of Sorata Firespinner)');
