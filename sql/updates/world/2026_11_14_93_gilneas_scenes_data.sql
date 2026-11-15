-- Gilneas: the Dark Scout ambushes the player on Losing Your Tail, and Lord Hewell lends a horse for Flank the Forsaken.
-- Adapted from the fork's smoke-tested #439 files I_38c50133_2026_10_04_35/40 (Dark Scout) and _37/_42 (Hewell).
-- SmartAI numbers checked with enum_map.py (unchanged in Legion); columns in Legion's schema.

-- 1. Losing Your Tail (24616): the road trigger 35374 (Legion guid 149086, the fork's 219500 spot) springs the Freezing Trap;
--    the Dark Scout exists only as the trap's summon (70795), so Legion's static scout goes.
DELETE FROM `creature` WHERE `guid` = 149392 AND `id` = 37953;
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` IN (35374, 37953) AND `ScriptName` = '';
DELETE FROM `smart_scripts` WHERE (`entryorguid` = -149086 OR `entryorguid` = 37953) AND `source_type` = 0;

INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(-149086, 0, 0, 0, '', 10, 0, 100, 0, 1, 25, 5000, 5000, 1, 85, 70794, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Losing Your Tail trap trigger - OOC LOS player (quest 24616 taken, no scout near) - Invoker Cast Freezing Trap Effect'),
(37953, 0, 0, 1, '', 54, 0, 100, 0, 0, 0, 0, 0, 0, 59, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Dark Scout - On Just Summoned - Set Run'),
(37953, 0, 1, 2, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Dark Scout - On Just Summoned - Say Line 1 (Such easy prey)'),
(37953, 0, 2, 3, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 1, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Dark Scout - On Just Summoned - Boss Emote Line 2 (use the talisman)'),
(37953, 0, 3, 11, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 18, 898, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Dark Scout - On Just Summoned - Set Unit Flags (non attackable, immune)'),
(37953, 0, 4, 0, '', 60, 1, 100, 1, 3500, 3500, 0, 0, 0, 11, 70796, 0, 0, 0, 0, 0, 23, 0, 0, 0, 0, 0, 0, 0, 0, 'Dark Scout - 3.5 s after summon, still in phase 1 (not freed by the talisman) - Cast Aimed Shot on summoner'),
(37953, 0, 5, 6, '', 8, 0, 100, 1, 70797, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Dark Scout - On Spellhit Belysra''s Talisman - Say Line 0 (How did you--?!)'),
(37953, 0, 6, 7, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 92, 0, 70796, 1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Dark Scout - On Spellhit Belysra''s Talisman - Interrupt Aimed Shot'),
(37953, 0, 7, 8, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 19, 898, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Dark Scout - On Spellhit Belysra''s Talisman - Remove Unit Flags'),
(37953, 0, 8, 9, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 28, 70794, 0, 0, 0, 0, 0, 23, 0, 0, 0, 0, 0, 0, 0, 0, 'Dark Scout - On Spellhit Belysra''s Talisman - Free summoner from Freezing Trap'),
(37953, 0, 9, 12, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 49, 0, 0, 0, 0, 0, 0, 23, 0, 0, 0, 0, 0, 0, 0, 0, 'Dark Scout - On Spellhit Belysra''s Talisman - Attack summoner'),
(37953, 0, 10, 0, '', 7, 0, 100, 0, 0, 0, 0, 0, 0, 41, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Dark Scout - On Evade - Despawn'),
(37953, 0, 11, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 22, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Dark Scout - On Just Summoned - Set Event Phase 1 (trap holds)'),
(37953, 0, 12, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 22, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Dark Scout - On Spellhit Belysra''s Talisman - Set Event Phase 2 (no Aimed Shot after the talisman)');

DELETE FROM `conditions` WHERE (`SourceTypeOrReferenceId` = 22 AND `SourceEntry` = -149086) OR (`SourceTypeOrReferenceId` = 13 AND `SourceEntry` = 70797);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(22, 1, -149086, 0, 0, 9, 0, 24616, 0, 0, 0, 0, '', 'Losing Your Tail trap - invoker has quest 24616 taken'),
(22, 1, -149086, 0, 0, 29, 0, 37953, 30, 0, 1, 0, '', 'Losing Your Tail trap - no Dark Scout within 30 yd of the invoker'),
(22, 1, -149086, 0, 0, 1, 0, 70794, 0, 0, 1, 0, '', 'Losing Your Tail trap - invoker not already trapped'),
(13, 2, 70797, 0, 0, 31, 0, 3, 37953, 0, 0, 0, '', 'Belysra''s Talisman effect 1 - targets Dark Scout');

DELETE FROM `creature_text` WHERE `CreatureID` = 37953;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextID`, `comment`) VALUES
(37953, 0, 0, 'How did you--?!  It doesn''t matter -- I don''t need a trap to defeat you!', 12, 0, 100, 0, 0, 0, 37673, 'Dark Scout - Losing Your Tail'),
(37953, 1, 0, 'Such easy prey.  Sylvanas will be most pleased!', 12, 0, 100, 0, 0, 0, 37672, 'Dark Scout - Losing Your Tail'),
(37953, 2, 0, 'Use Belysra''s Talisman to escape before the Dark Scout shoots you!', 42, 0, 100, 0, 0, 0, 37674, 'Dark Scout - Losing Your Tail');
-- Legion's frFR row of the boss emote (group 3 id 1 of the old bag) follows the emote to its new key.
UPDATE `creature_text_locale` SET `GroupID` = 2, `ID` = 0 WHERE `CreatureID` = 37953 AND `GroupID` = 3 AND `ID` = 1 AND `Locale` = 'frFR';

-- 2. Flank the Forsaken (24677): "I need a horse." at Lord Hewell seats the player on a Stout Mountain Horse (72772,
--    SummonProperties 161 = vehicle). The horse 38765 (template, VehicleId, ScriptName npc_stout_mountain_horse) is the
--    Duskhaven coder's; its AI picks whichever of its paths 38765/387650 starts nearest the horse. The option keeps OptionNpc 0 (None,
--    Legion GossipDef.h; MoP's 1 is Vendor here and would need the vendor npcflag).
UPDATE `creature_template` SET `gossip_menu_id` = 11079, `npcflag` = `npcflag` | 1, `AIName` = 'SmartAI' WHERE `entry` = 38764 AND `ScriptName` = '';
DELETE FROM `smart_scripts` WHERE `entryorguid` = 38764 AND `source_type` = 0;

INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(38764, 0, 0, 1, '', 62, 0, 100, 0, 11079, 0, 0, 0, 0, 72, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Lord Hewell - On Gossip Select - Close Gossip'),
(38764, 0, 1, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 85, 72772, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Lord Hewell - On Gossip Select - Invoker Cast Summon Stout Mountain Horse');

DELETE FROM `waypoints` WHERE `entry` = 387650;
INSERT INTO `waypoints` (`entry`, `pointid`, `position_x`, `position_y`, `position_z`, `point_comment`) VALUES
(387650, 1, -2043.51, 971.751, 70.0641, 'Stout Mountain Horse - 24677 Hewell to Livery Outpost'),
(387650, 2, -2051.27, 960.127, 70.0962, 'Stout Mountain Horse - 24677 Hewell to Livery Outpost'),
(387650, 3, -2054.27, 951.06, 70.0172, 'Stout Mountain Horse - 24677 Hewell to Livery Outpost'),
(387650, 4, -2049.76, 945.173, 69.9058, 'Stout Mountain Horse - 24677 Hewell to Livery Outpost'),
(387650, 5, -2037.85, 942.373, 68.8608, 'Stout Mountain Horse - 24677 Hewell to Livery Outpost'),
(387650, 6, -2024.34, 938.771, 65.8467, 'Stout Mountain Horse - 24677 Hewell to Livery Outpost'),
(387650, 7, -2010.33, 929.75, 61.5077, 'Stout Mountain Horse - 24677 Hewell to Livery Outpost'),
(387650, 8, -2002.81, 920.062, 58.8925, 'Stout Mountain Horse - 24677 Hewell to Livery Outpost'),
(387650, 9, -1995.87, 902.164, 57.1566, 'Stout Mountain Horse - 24677 Hewell to Livery Outpost'),
(387650, 10, -1991.55, 891.491, 57.8934, 'Stout Mountain Horse - 24677 Hewell to Livery Outpost'),
(387650, 11, -1980.98, 871.16, 63.5979, 'Stout Mountain Horse - 24677 Hewell to Livery Outpost'),
(387650, 12, -1972.82, 863.64, 64.4, 'Stout Mountain Horse - 24677 Hewell to Livery Outpost'),
(387650, 13, -1946.91, 857.269, 65.3255, 'Stout Mountain Horse - 24677 Hewell to Livery Outpost'),
(387650, 14, -1933.24, 857.888, 69.4688, 'Stout Mountain Horse - 24677 Hewell to Livery Outpost'),
(387650, 15, -1912.38, 860.041, 75.408, 'Stout Mountain Horse - 24677 Hewell to Livery Outpost'),
(387650, 16, -1895.56, 863.66, 80.0938, 'Stout Mountain Horse - 24677 Hewell to Livery Outpost'),
(387650, 17, -1885.44, 872.751, 81.9168, 'Stout Mountain Horse - 24677 Hewell to Livery Outpost'),
(387650, 18, -1878.03, 896.832, 81.101, 'Stout Mountain Horse - 24677 Hewell to Livery Outpost'),
(387650, 19, -1876.78, 907.252, 80.0149, 'Stout Mountain Horse - 24677 Hewell to Livery Outpost'),
(387650, 20, -1875.41, 938.711, 78.4323, 'Stout Mountain Horse - 24677 Hewell to Livery Outpost'),
(387650, 21, -1876.2, 953.704, 77.6575, 'Stout Mountain Horse - 24677 Hewell to Livery Outpost'),
(387650, 22, -1881.51, 969.001, 76.7696, 'Stout Mountain Horse - 24677 Hewell to Livery Outpost'),
(387650, 23, -1887.66, 982.358, 75.8184, 'Stout Mountain Horse - 24677 Hewell to Livery Outpost'),
(387650, 24, -1882.21, 998.779, 72.8388, 'Stout Mountain Horse - 24677 Hewell to Livery Outpost'),
(387650, 25, -1880.43, 1015.48, 68.6976, 'Stout Mountain Horse - 24677 Hewell to Livery Outpost'),
(387650, 26, -1875, 1034.73, 63.7603, 'Stout Mountain Horse - 24677 Hewell to Livery Outpost'),
(387650, 27, -1866, 1049.49, 60.2971, 'Stout Mountain Horse - 24677 Hewell to Livery Outpost'),
(387650, 28, -1860.66, 1058.53, 58.0102, 'Stout Mountain Horse - 24677 Hewell to Livery Outpost'),
(387650, 29, -1853.13, 1077.48, 52.8661, 'Stout Mountain Horse - 24677 Hewell to Livery Outpost'),
(387650, 30, -1850.45, 1098.29, 47.5895, 'Stout Mountain Horse - 24677 Hewell to Livery Outpost'),
(387650, 31, -1845.46, 1119.29, 42.0725, 'Stout Mountain Horse - 24677 Hewell to Livery Outpost'),
(387650, 32, -1846.62, 1140.24, 37.3987, 'Stout Mountain Horse - 24677 Hewell to Livery Outpost'),
(387650, 33, -1849.3, 1161.06, 33.307, 'Stout Mountain Horse - 24677 Hewell to Livery Outpost'),
(387650, 34, -1855.24, 1191.97, 26.7668, 'Stout Mountain Horse - 24677 Hewell to Livery Outpost'),
(387650, 35, -1858.99, 1211.97, 23.4134, 'Stout Mountain Horse - 24677 Hewell to Livery Outpost'),
(387650, 36, -1857.08, 1224.13, 22.2441, 'Stout Mountain Horse - 24677 Hewell to Livery Outpost'),
(387650, 37, -1855.33, 1224.98, 22.1217, 'Stout Mountain Horse - 24677 Hewell to Livery Outpost'),
(387650, 38, -1832.74, 1203.03, 19.7035, 'Stout Mountain Horse - 24677 Hewell to Livery Outpost'),
(387650, 39, -1816.36, 1189.94, 19.7795, 'Stout Mountain Horse - 24677 Hewell to Livery Outpost'),
(387650, 40, -1798.55, 1178.88, 20.755, 'Stout Mountain Horse - 24677 Hewell to Livery Outpost'),
(387650, 41, -1783.45, 1171.8, 21.8187, 'Stout Mountain Horse - 24677 Hewell to Livery Outpost'),
(387650, 42, -1763.66, 1164.79, 24.3709, 'Stout Mountain Horse - 24677 Hewell to Livery Outpost'),
(387650, 43, -1745.48, 1158.22, 26.9495, 'Stout Mountain Horse - 24677 Hewell to Livery Outpost'),
(387650, 44, -1731.23, 1150.99, 27.2255, 'Stout Mountain Horse - 24677 Hewell to Livery Outpost'),
(387650, 45, -1711.28, 1144.5, 25.9203, 'Stout Mountain Horse - 24677 Hewell to Livery Outpost'),
(387650, 46, -1698.47, 1140.45, 25.6273, 'Stout Mountain Horse - 24677 Hewell to Livery Outpost'),
(387650, 47, -1680.45, 1129.74, 26.0414, 'Stout Mountain Horse - 24677 Hewell to Livery Outpost'),
(387650, 48, -1666.59, 1122.15, 27.1156, 'Stout Mountain Horse - 24677 Hewell to Livery Outpost'),
(387650, 49, -1657.23, 1117.41, 27.7283, 'Stout Mountain Horse - 24677 Hewell to Livery Outpost'),
(387650, 50, -1639.72, 1112.05, 29.1036, 'Stout Mountain Horse - 24677 Hewell to Livery Outpost'),
(387650, 51, -1629.23, 1112.32, 29.1893, 'Stout Mountain Horse - 24677 Hewell to Livery Outpost'),
(387650, 52, -1608.44, 1114.89, 30.087, 'Stout Mountain Horse - 24677 Hewell to Livery Outpost'),
(387650, 53, -1598.07, 1116.51, 30.225, 'Stout Mountain Horse - 24677 Hewell to Livery Outpost'),
(387650, 54, -1577.25, 1119.26, 30.3166, 'Stout Mountain Horse - 24677 Hewell to Livery Outpost'),
(387650, 55, -1564.35, 1120.15, 30.241, 'Stout Mountain Horse - 24677 Hewell to Livery Outpost'),
(387650, 56, -1542.24, 1117.42, 30.2171, 'Stout Mountain Horse - 24677 Hewell to Livery Outpost'),
(387650, 57, -1532.27, 1111.27, 30.0303, 'Stout Mountain Horse - 24677 Hewell to Livery Outpost'),
(387650, 58, -1521.59, 1101.39, 29.4908, 'Stout Mountain Horse - 24677 Hewell to Livery Outpost'),
(387650, 59, -1505.32, 1089.47, 29.0793, 'Stout Mountain Horse - 24677 Hewell to Livery Outpost'),
(387650, 60, -1489.19, 1083.18, 29.6792, 'Stout Mountain Horse - 24677 Hewell to Livery Outpost'),
(387650, 61, -1473.93, 1081.27, 29.7116, 'Stout Mountain Horse - 24677 Hewell to Livery Outpost'),
(387650, 62, -1460.47, 1081.21, 29.2542, 'Stout Mountain Horse - 24677 Hewell to Livery Outpost'),
(387650, 63, -1440.07, 1082.5, 29.0997, 'Stout Mountain Horse - 24677 Hewell to Livery Outpost'),
(387650, 64, -1419.61, 1087.15, 28.8834, 'Stout Mountain Horse - 24677 Hewell to Livery Outpost'),
(387650, 65, -1400.19, 1095.03, 29.7621, 'Stout Mountain Horse - 24677 Hewell to Livery Outpost'),
(387650, 66, -1390.87, 1099.86, 29.9771, 'Stout Mountain Horse - 24677 Hewell to Livery Outpost'),
(387650, 67, -1372.74, 1110.42, 30.4781, 'Stout Mountain Horse - 24677 Hewell to Livery Outpost'),
(387650, 68, -1355.68, 1116.74, 31.9977, 'Stout Mountain Horse - 24677 Hewell to Livery Outpost'),
(387650, 69, -1336.96, 1119.93, 34.6389, 'Stout Mountain Horse - 24677 Hewell to Livery Outpost'),
(387650, 70, -1319.93, 1124.14, 36.7613, 'Stout Mountain Horse - 24677 Hewell to Livery Outpost'),
(387650, 71, -1315.68, 1131.31, 37.1873, 'Stout Mountain Horse - 24677 Hewell to Livery Outpost'),
(387650, 72, -1320.67, 1135.37, 36.9177, 'Stout Mountain Horse - 24677 Hewell to Livery Outpost'),
(387650, 73, -1334.59, 1151.08, 36.0186, 'Stout Mountain Horse - 24677 Hewell to Livery Outpost'),
(387650, 74, -1347.96, 1167.27, 34.7997, 'Stout Mountain Horse - 24677 Hewell to Livery Outpost'),
(387650, 75, -1361.64, 1183.2, 34.8543, 'Stout Mountain Horse - 24677 Hewell to Livery Outpost'),
(387650, 76, -1383.54, 1209.61, 35.5577, 'Stout Mountain Horse - 24677 Hewell to Livery Outpost');

