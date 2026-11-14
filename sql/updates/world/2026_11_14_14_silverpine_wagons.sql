-- Silverpine Forest wagons: the Horde Hauler carries Forsaken Troopers from the Tirisfal border south, stopping at Forsaken High
-- Command and before the Sepulcher ("ALL ABOARD!"), puts its riders off at the Forsaken Front and leaves; the Horde Coffin Hauler
-- carries coffins north into Tirisfal. A bunny at the start of each line sends a wagon every minute; players may ride the Horde
-- Hauler (Ride Horde Hauler). Ported from MoP (b179e298 986_18).
-- Legion's 62 spawns of the wagons, drivers, ettins, troopers and coffins are snapshots of moving wagons standing still (as on MoP);
-- they go, the wagons are summoned instead. Removed Legion spawns (zone 130, no creature_addon or formation rows): Horde Hauler 44731
-- 128346 128606 129092 129605 134595 344034; Horde Engineer 44734 128365 128607 129093 129616 134596; Subdued Forest Ettin 44737
-- 128347 128605 129094 129606 134597; Forsaken Troopers 44732 128367 128370 128609 128612 129096 129099 129618 129619 134599 134602
-- and 44733 128366 128368 128369 128608 128610 128611 129095 129097 129098 129617 129620 129621 134598 134600 134601; Horde Coffin
-- Hauler 44764 128308 128646 134899 135486 344036; Coffins 44766 128649-128651 134901-134903 135488-135490; Horde Engineer 46559
-- 128647 134900 135487; Subdued Forest Ettin 46560 128309 128648 134898 135485. Legion's vehicle_template_accessory rows for 44731/44764 (same seats as MoP's, with
-- sniffed offsets) stay and now install: the wagons get their vehicles (Legion: 44731 had 200, a one-seat vehicle; 44764 none;
-- TDB 1048/1049). Translation: MoP event_flags 65537 (NOT_REPEATABLE | LoA DONT_RESET 0x10000) is Legion 257 (0x1 | 0x100): Legion
-- skips any row above 0x1FF (SmartScriptMgr.cpp:461).
UPDATE `creature_template` SET `AIName` = 'SmartAI', `ScriptName` = '' WHERE `entry` IN (44731, 44734, 44764, 44732, 44733, 44737, 44766, 46559, 46560);
UPDATE `creature_template` SET `VehicleId` = 1048 WHERE `entry` = 44731;
UPDATE `creature_template` SET `VehicleId` = 1049 WHERE `entry` = 44764;

DELETE FROM `creature` WHERE `id` IN (44731, 44732, 44733, 44734, 44737, 44764, 44766, 46559, 46560) AND `map` = 0 AND `zoneId` = 130;

-- Wagon spawners (General Purpose Bunny JMF; per-spawn SmartAI replaces the entry's): Tirisfal border and the Forsaken Front
DELETE FROM `creature` WHERE `guid` IN (146940506, 146940507);
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseMask`, `PhaseId`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `spawndist`, `MovementType`) VALUES
(146940506, 45979, 0, 85, 85, 1, 1, '', 1542.8, 583.1, 45.0, 2.42, 120, 0, 0),
(146940507, 45979, 0, 130, 5387, 1, 1, '', -151.7, 1236.8, 52.4, 6.0, 120, 0, 0);

-- Players board with Ride Horde Hauler only (TDB). Legion's Ride Vehicle Hardcoded spellclicks let players take any seat;
-- the accessories board without spellclick (Vehicle::InstallAccessory -> EnterVehicle)
DELETE FROM `npc_spellclick_spells` WHERE `npc_entry` IN (44731, 44764) AND `spell_id` = 46598;

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 22 AND `SourceEntry` = 44731 AND `SourceGroup` = 11 AND `SourceId` = 0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(22, 11, 44731, 0, 0, 31, 0, 4, 0, 0, 0, 0, '', 'Horde Hauler - Passenger Boarded - Only for players');

-- Horde Engineer: Legion's group 3 (44797 "Last stop: The Forsaken Front!") stays; the other three lines join it
DELETE FROM `creature_text` WHERE `CreatureID` = 44734 AND `GroupID` IN (0, 1, 2);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextID`, `MinTimer`, `MaxTimer`, `SpellID`, `comment`) VALUES
(44734, 0, 0, 'ALL ABOARD! Next stop: The Sepulcher.', 14, 1, 100, 0, 0, 0, 44796, 0, 0, 0, 'Horde Engineer - Forsaken High Command'),
(44734, 1, 0, 'Final stop, the Forsaken Front! EVERYBODY OUT!', 12, 1, 100, 0, 0, 0, 44788, 0, 0, 0, 'Horde Engineer - The Forsaken Front'),
(44734, 2, 0, 'This is a one way trip, kid, and you definitely don''t want to be comin'' back on the other wagon.', 12, 1, 100, 0, 0, 0, 44790, 0, 0, 0, 'Horde Engineer - Player boards');

DELETE FROM `waypoints` WHERE `entry` IN (4473100, 4476400);
INSERT INTO `waypoints` (`entry`, `pointid`, `position_x`, `position_y`, `position_z`, `point_comment`) VALUES
(4473100, 1, 1500.1, 620.6, 47.4, 'Horde Hauler - Tirisfal to the Forsaken Front'),
(4473100, 2, 1459.9, 647.9, 47.4, 'Horde Hauler - Tirisfal to the Forsaken Front'),
(4473100, 3, 1415.5, 710.0, 47.2, 'Horde Hauler - Tirisfal to the Forsaken Front'),
(4473100, 4, 1384.8, 784.0, 47.1, 'Horde Hauler - Tirisfal to the Forsaken Front'),
(4473100, 5, 1356.3, 860.5, 52.1, 'Horde Hauler - Tirisfal to the Forsaken Front'),
(4473100, 6, 1341.7, 936.3, 54.7, 'Horde Hauler - Tirisfal to the Forsaken Front'),
(4473100, 7, 1337.6, 959.3, 54.6, 'Horde Hauler - Tirisfal to the Forsaken Front'),
(4473100, 8, 1332.6, 998.1, 54.7, 'Horde Hauler - Tirisfal to the Forsaken Front'),
(4473100, 9, 1237.0, 1115.0, 52.3, 'Horde Hauler - Tirisfal to the Forsaken Front'),
(4473100, 10, 1215.2, 1141.0, 50.5, 'Horde Hauler - Tirisfal to the Forsaken Front'),
(4473100, 11, 1193.2, 1156.8, 49.3, 'Horde Hauler - Tirisfal to the Forsaken Front'),
(4473100, 12, 1179.0, 1166.9, 49.0, 'Horde Hauler - Tirisfal to the Forsaken Front'),
(4473100, 13, 1162.9, 1176.9, 48.5, 'Horde Hauler - Tirisfal to the Forsaken Front'),
(4473100, 14, 1143.1, 1189.0, 48.0, 'Horde Hauler - Tirisfal to the Forsaken Front'),
(4473100, 15, 1098.9, 1207.3, 47.9, 'Horde Hauler - Tirisfal to the Forsaken Front'),
(4473100, 16, 1066.3, 1241.4, 46.3, 'Horde Hauler - Tirisfal to the Forsaken Front'),
(4473100, 17, 1053.2, 1254.0, 46.2, 'Horde Hauler - Tirisfal to the Forsaken Front'),
(4473100, 18, 1042.0, 1274.3, 46.6, 'Horde Hauler - Tirisfal to the Forsaken Front'),
(4473100, 19, 1001.4, 1292.8, 47.5, 'Horde Hauler - Tirisfal to the Forsaken Front'),
(4473100, 20, 959.2, 1319.8, 47.7, 'Horde Hauler - Tirisfal to the Forsaken Front'),
(4473100, 21, 914.7, 1350.7, 48.2, 'Horde Hauler - Tirisfal to the Forsaken Front'),
(4473100, 22, 880.6, 1358.5, 52.1, 'Horde Hauler - Tirisfal to the Forsaken Front'),
(4473100, 23, 861.4, 1359.9, 55.1, 'Horde Hauler - Tirisfal to the Forsaken Front'),
(4473100, 24, 840.6, 1360.7, 55.7, 'Horde Hauler - Tirisfal to the Forsaken Front'),
(4473100, 25, 793.0, 1361.0, 62.9, 'Horde Hauler - Tirisfal to the Forsaken Front'),
(4473100, 26, 722.8, 1353.6, 75.1, 'Horde Hauler - Tirisfal to the Forsaken Front'),
(4473100, 27, 677.7, 1319.8, 80.4, 'Horde Hauler - Tirisfal to the Forsaken Front'),
(4473100, 28, 668.6, 1314.2, 81.5, 'Horde Hauler - Tirisfal to the Forsaken Front'),
(4473100, 29, 657.5, 1307.4, 83.3, 'Horde Hauler - Tirisfal to the Forsaken Front'),
(4473100, 30, 646.8, 1303.2, 84.9, 'Horde Hauler - Tirisfal to the Forsaken Front'),
(4473100, 31, 633.5, 1298.2, 86.2, 'Horde Hauler - Tirisfal to the Forsaken Front'),
(4473100, 32, 446.5, 1226.6, 87.9, 'Horde Hauler - Tirisfal to the Forsaken Front'),
(4473100, 33, 406.4, 1233.8, 83.7, 'Horde Hauler - Tirisfal to the Forsaken Front'),
(4473100, 34, 384.7, 1235.9, 82.4, 'Horde Hauler - Tirisfal to the Forsaken Front'),
(4473100, 35, 362.5, 1240.6, 81.7, 'Horde Hauler - Tirisfal to the Forsaken Front'),
(4473100, 36, 354.0, 1242.6, 81.5, 'Horde Hauler - Tirisfal to the Forsaken Front'),
(4473100, 37, 293.0, 1259.0, 79.6, 'Horde Hauler - Tirisfal to the Forsaken Front'),
(4473100, 38, 241.5, 1270.5, 77.2, 'Horde Hauler - Tirisfal to the Forsaken Front'),
(4473100, 39, 203.1, 1259.1, 73.3, 'Horde Hauler - Tirisfal to the Forsaken Front'),
(4473100, 40, 188.0, 1259.0, 72.8, 'Horde Hauler - Tirisfal to the Forsaken Front'),
(4473100, 41, 177.6, 1256.2, 71.8, 'Horde Hauler - Tirisfal to the Forsaken Front'),
(4473100, 42, 165.1, 1252.8, 71.0, 'Horde Hauler - Tirisfal to the Forsaken Front'),
(4473100, 43, 149.7, 1248.0, 70.9, 'Horde Hauler - Tirisfal to the Forsaken Front'),
(4473100, 44, 129.4, 1241.8, 70.8, 'Horde Hauler - Tirisfal to the Forsaken Front'),
(4473100, 45, 42.9, 1212.0, 65.8, 'Horde Hauler - Tirisfal to the Forsaken Front'),
(4473100, 46, 1.9, 1199.6, 64.7, 'Horde Hauler - Tirisfal to the Forsaken Front'),
(4473100, 47, -113.5, 1214.2, 58.5, 'Horde Hauler - Tirisfal to the Forsaken Front'),
(4473100, 48, -187.4, 1210.9, 56.1, 'Horde Hauler - Tirisfal to the Forsaken Front'),
(4476400, 1, -101.4, 1217.5, 58.3, 'Horde Coffin Hauler - Forsaken Front to Tirisfal'),
(4476400, 2, 1.9, 1199.6, 64.7, 'Horde Coffin Hauler - Forsaken Front to Tirisfal'),
(4476400, 3, 42.9, 1212.0, 65.8, 'Horde Coffin Hauler - Forsaken Front to Tirisfal'),
(4476400, 4, 129.4, 1241.8, 70.8, 'Horde Coffin Hauler - Forsaken Front to Tirisfal'),
(4476400, 5, 149.7, 1248.0, 70.9, 'Horde Coffin Hauler - Forsaken Front to Tirisfal'),
(4476400, 6, 165.1, 1252.8, 71.0, 'Horde Coffin Hauler - Forsaken Front to Tirisfal'),
(4476400, 7, 177.6, 1256.2, 71.8, 'Horde Coffin Hauler - Forsaken Front to Tirisfal'),
(4476400, 8, 188.0, 1259.0, 72.8, 'Horde Coffin Hauler - Forsaken Front to Tirisfal'),
(4476400, 9, 203.1, 1259.1, 73.3, 'Horde Coffin Hauler - Forsaken Front to Tirisfal'),
(4476400, 10, 241.5, 1270.5, 77.2, 'Horde Coffin Hauler - Forsaken Front to Tirisfal'),
(4476400, 11, 293.0, 1259.0, 79.6, 'Horde Coffin Hauler - Forsaken Front to Tirisfal'),
(4476400, 12, 354.0, 1242.6, 81.5, 'Horde Coffin Hauler - Forsaken Front to Tirisfal'),
(4476400, 13, 362.5, 1240.6, 81.7, 'Horde Coffin Hauler - Forsaken Front to Tirisfal'),
(4476400, 14, 384.7, 1235.9, 82.4, 'Horde Coffin Hauler - Forsaken Front to Tirisfal'),
(4476400, 15, 406.4, 1233.8, 83.7, 'Horde Coffin Hauler - Forsaken Front to Tirisfal'),
(4476400, 16, 446.5, 1226.6, 87.9, 'Horde Coffin Hauler - Forsaken Front to Tirisfal'),
(4476400, 17, 633.5, 1298.2, 86.2, 'Horde Coffin Hauler - Forsaken Front to Tirisfal'),
(4476400, 18, 646.8, 1303.2, 84.9, 'Horde Coffin Hauler - Forsaken Front to Tirisfal'),
(4476400, 19, 657.5, 1307.4, 83.3, 'Horde Coffin Hauler - Forsaken Front to Tirisfal'),
(4476400, 20, 668.6, 1314.2, 81.5, 'Horde Coffin Hauler - Forsaken Front to Tirisfal'),
(4476400, 21, 677.7, 1319.8, 80.4, 'Horde Coffin Hauler - Forsaken Front to Tirisfal'),
(4476400, 22, 722.8, 1353.6, 75.1, 'Horde Coffin Hauler - Forsaken Front to Tirisfal'),
(4476400, 23, 793.0, 1361.0, 62.9, 'Horde Coffin Hauler - Forsaken Front to Tirisfal'),
(4476400, 24, 840.6, 1360.7, 55.7, 'Horde Coffin Hauler - Forsaken Front to Tirisfal'),
(4476400, 25, 861.4, 1359.9, 55.1, 'Horde Coffin Hauler - Forsaken Front to Tirisfal'),
(4476400, 26, 880.6, 1358.5, 52.1, 'Horde Coffin Hauler - Forsaken Front to Tirisfal'),
(4476400, 27, 914.7, 1350.7, 48.2, 'Horde Coffin Hauler - Forsaken Front to Tirisfal'),
(4476400, 28, 959.2, 1319.8, 47.7, 'Horde Coffin Hauler - Forsaken Front to Tirisfal'),
(4476400, 29, 1001.4, 1292.8, 47.5, 'Horde Coffin Hauler - Forsaken Front to Tirisfal'),
(4476400, 30, 1042.0, 1274.3, 46.6, 'Horde Coffin Hauler - Forsaken Front to Tirisfal'),
(4476400, 31, 1053.2, 1254.0, 46.2, 'Horde Coffin Hauler - Forsaken Front to Tirisfal'),
(4476400, 32, 1066.3, 1241.4, 46.3, 'Horde Coffin Hauler - Forsaken Front to Tirisfal'),
(4476400, 33, 1098.9, 1207.3, 47.9, 'Horde Coffin Hauler - Forsaken Front to Tirisfal'),
(4476400, 34, 1143.1, 1189.0, 48.0, 'Horde Coffin Hauler - Forsaken Front to Tirisfal'),
(4476400, 35, 1162.9, 1176.9, 48.5, 'Horde Coffin Hauler - Forsaken Front to Tirisfal'),
(4476400, 36, 1179.0, 1166.9, 49.0, 'Horde Coffin Hauler - Forsaken Front to Tirisfal'),
(4476400, 37, 1193.2, 1156.8, 49.3, 'Horde Coffin Hauler - Forsaken Front to Tirisfal'),
(4476400, 38, 1215.2, 1141.0, 50.5, 'Horde Coffin Hauler - Forsaken Front to Tirisfal'),
(4476400, 39, 1237.0, 1115.0, 52.3, 'Horde Coffin Hauler - Forsaken Front to Tirisfal'),
(4476400, 40, 1332.6, 998.1, 54.7, 'Horde Coffin Hauler - Forsaken Front to Tirisfal'),
(4476400, 41, 1337.6, 959.3, 54.6, 'Horde Coffin Hauler - Forsaken Front to Tirisfal'),
(4476400, 42, 1341.7, 936.3, 54.7, 'Horde Coffin Hauler - Forsaken Front to Tirisfal'),
(4476400, 43, 1356.3, 860.5, 52.1, 'Horde Coffin Hauler - Forsaken Front to Tirisfal'),
(4476400, 44, 1384.8, 784.0, 47.1, 'Horde Coffin Hauler - Forsaken Front to Tirisfal'),
(4476400, 45, 1415.5, 710.0, 47.2, 'Horde Coffin Hauler - Forsaken Front to Tirisfal'),
(4476400, 46, 1459.9, 647.9, 47.4, 'Horde Coffin Hauler - Forsaken Front to Tirisfal'),
(4476400, 47, 1500.1, 620.6, 47.4, 'Horde Coffin Hauler - Forsaken Front to Tirisfal'),
(4476400, 48, 1542.8, 583.1, 45.0, 'Horde Coffin Hauler - Forsaken Front to Tirisfal');

DELETE FROM `smart_scripts` WHERE `entryorguid` IN (44731, 44732, 44733, 44734, 44737, 44764, 44766, 46559, 46560, -146940506, -146940507) AND `source_type` = 0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(-146940506, 0, 0, 0, '', 1, 0, 100, 1, 1000, 1000, 0, 0, 0, 48, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'General Purpose Bunny JMF - Out of Combat - Set Active'),
(-146940506, 0, 1, 0, '', 1, 0, 100, 0, 2000, 2000, 60000, 60000, 0, 12, 44731, 8, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'General Purpose Bunny JMF - Out of Combat - Summon Horde Hauler'),
(-146940507, 0, 0, 0, '', 1, 0, 100, 1, 1000, 1000, 0, 0, 0, 48, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'General Purpose Bunny JMF - Out of Combat - Set Active'),
(-146940507, 0, 1, 0, '', 1, 0, 100, 0, 2000, 2000, 60000, 60000, 0, 12, 44764, 8, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'General Purpose Bunny JMF - Out of Combat - Summon Horde Coffin Hauler'),
(44731, 0, 0, 1, '', 1, 0, 100, 257, 1000, 1000, 0, 0, 0, 48, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Horde Hauler - Out of Combat - Set Active'),
(44731, 0, 1, 12, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 53, 1, 4473100, 0, 0, 1000, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Horde Hauler - Linked - Start Waypoint'),
(44731, 0, 2, 3, '', 40, 0, 100, 0, 7, 4473100, 0, 0, 0, 45, 1, 0, 0, 0, 0, 0, 19, 44734, 5, 0, 0, 0, 0, 0, 0, 'Horde Hauler - On Waypoint 7 Reached - Set Data 1 0 (Horde Engineer) (Forsaken High Command)'),
(44731, 0, 3, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 54, 20000, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Horde Hauler - Linked - Pause Waypoint'),
(44731, 0, 4, 5, '', 40, 0, 100, 0, 31, 4473100, 0, 0, 0, 45, 1, 1, 0, 0, 0, 0, 19, 44734, 5, 0, 0, 0, 0, 0, 0, 'Horde Hauler - On Waypoint 31 Reached - Set Data 1 1 (Horde Engineer) (The Sepulcher)'),
(44731, 0, 5, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 54, 20000, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Horde Hauler - Linked - Pause Waypoint'),
(44731, 0, 6, 7, '', 40, 0, 100, 0, 47, 4473100, 0, 0, 0, 45, 1, 2, 0, 0, 0, 0, 19, 44734, 5, 0, 0, 0, 0, 0, 0, 'Horde Hauler - On Waypoint 47 Reached - Set Data 1 2 (Horde Engineer) (The Forsaken Front)'),
(44731, 0, 7, 8, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 28, 86807, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Horde Hauler - Linked - Remove Aura ''Ride Horde Hauler'''),
(44731, 0, 8, 9, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 83, 16777216, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Horde Hauler - Linked - Remove Npc Flag Spellclick'),
(44731, 0, 9, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 54, 5000, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Horde Hauler - Linked - Pause Waypoint'),
(44731, 0, 10, 0, '', 27, 0, 100, 0, 0, 0, 0, 0, 0, 45, 1, 3, 0, 0, 0, 0, 19, 44734, 5, 0, 0, 0, 0, 0, 0, 'Horde Hauler - On Passenger Boarded - Set Data 1 3 (Horde Engineer)'),
(44731, 0, 11, 0, '', 40, 0, 100, 0, 1, 4473100, 0, 0, 0, 54, 20000, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Horde Hauler - On Waypoint 1 Reached - Pause Waypoint (Tirisfal border)'),
(44731, 0, 12, 13, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Horde Hauler - Linked - Set Reactstate Passive'),
(44731, 0, 13, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 117, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Horde Hauler - Linked - Disable Evade'),
(44731, 0, 14, 15, '', 40, 0, 100, 0, 48, 4473100, 0, 0, 0, 45, 2, 1, 0, 0, 0, 0, 9, 44734, 0, 15, 0, 0, 0, 0, 0, 'Horde Hauler - On Waypoint 48 Reached - Set Data 2 1 (Horde Engineer)'),
(44731, 0, 15, 16, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 45, 2, 1, 0, 0, 0, 0, 9, 44737, 0, 15, 0, 0, 0, 0, 0, 'Horde Hauler - Linked - Set Data 2 1 (Subdued Forest Ettin)'),
(44731, 0, 16, 17, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 45, 2, 1, 0, 0, 0, 0, 9, 44733, 0, 15, 0, 0, 0, 0, 0, 'Horde Hauler - Linked - Set Data 2 1 (Forsaken Trooper)'),
(44731, 0, 17, 18, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 45, 2, 1, 0, 0, 0, 0, 9, 44732, 0, 15, 0, 0, 0, 0, 0, 'Horde Hauler - Linked - Set Data 2 1 (Forsaken Trooper)'),
(44731, 0, 18, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 41, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Horde Hauler - Linked - Despawn'),
(44734, 0, 0, 0, '', 38, 0, 100, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Horde Engineer - On Data Set 1 0 - Say Line 0'),
(44734, 0, 1, 0, '', 38, 0, 100, 0, 1, 1, 0, 0, 0, 1, 3, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Horde Engineer - On Data Set 1 1 - Say Line 3'),
(44734, 0, 2, 0, '', 38, 0, 100, 0, 1, 2, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Horde Engineer - On Data Set 1 2 - Say Line 1'),
(44734, 0, 3, 0, '', 38, 0, 100, 0, 1, 3, 0, 0, 0, 1, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Horde Engineer - On Data Set 1 3 - Say Line 2'),
(44734, 0, 4, 0, '', 38, 0, 100, 0, 2, 1, 0, 0, 0, 41, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Horde Engineer - On Data Set 2 1 - Despawn'),
(44732, 0, 0, 0, '', 38, 0, 100, 0, 2, 1, 0, 0, 0, 41, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Forsaken Trooper - On Data Set 2 1 - Despawn'),
(44733, 0, 0, 0, '', 38, 0, 100, 0, 2, 1, 0, 0, 0, 41, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Forsaken Trooper - On Data Set 2 1 - Despawn'),
(44737, 0, 0, 0, '', 38, 0, 100, 0, 2, 1, 0, 0, 0, 41, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Subdued Forest Ettin - On Data Set 2 1 - Despawn'),
(44766, 0, 0, 0, '', 38, 0, 100, 0, 2, 1, 0, 0, 0, 41, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Coffins - On Data Set 2 1 - Despawn'),
(46559, 0, 0, 0, '', 38, 0, 100, 0, 2, 1, 0, 0, 0, 41, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Horde Engineer - On Data Set 2 1 - Despawn'),
(46560, 0, 0, 0, '', 38, 0, 100, 0, 2, 1, 0, 0, 0, 41, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Subdued Forest Ettin - On Data Set 2 1 - Despawn'),
(44764, 0, 0, 1, '', 1, 0, 100, 257, 1000, 1000, 0, 0, 0, 48, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Horde Coffin Hauler - Out of Combat - Set Active'),
(44764, 0, 1, 2, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 53, 1, 4476400, 0, 0, 1000, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Horde Coffin Hauler - Linked - Start Waypoint'),
(44764, 0, 2, 3, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Horde Coffin Hauler - Linked - Set Reactstate Passive'),
(44764, 0, 3, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 117, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Horde Coffin Hauler - Linked - Disable Evade'),
(44764, 0, 4, 5, '', 40, 0, 100, 0, 48, 4476400, 0, 0, 0, 45, 2, 1, 0, 0, 0, 0, 9, 46559, 0, 15, 0, 0, 0, 0, 0, 'Horde Coffin Hauler - On Waypoint 48 Reached - Set Data 2 1 (Horde Engineer)'),
(44764, 0, 5, 6, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 45, 2, 1, 0, 0, 0, 0, 9, 46560, 0, 15, 0, 0, 0, 0, 0, 'Horde Coffin Hauler - Linked - Set Data 2 1 (Subdued Forest Ettin)'),
(44764, 0, 6, 7, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 45, 2, 1, 0, 0, 0, 0, 9, 44766, 0, 15, 0, 0, 0, 0, 0, 'Horde Coffin Hauler - Linked - Set Data 2 1 (Coffins)'),
(44764, 0, 7, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 41, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Horde Coffin Hauler - Linked - Despawn');
