-- Silverpine Forest: Iterating Upon Success (26998) - Bat Handler Maggotbreath lends a Forsaken Bat that flies the player to
-- Lordamere Lake, where Blight Concoction kills the Vile Fin, and back to Forsaken High Command.
-- Legion: Maggotbreath had no gossip menu (gossip_menu_id 0, npcflag 8192 only: a click opened the flight map), so his
-- "I need to take a bat" option (menu 11892) was never shown, and the Forsaken Bat had no VehicleId, script or action bar:
-- neither the bat credit nor a murloc kill could be had. The quest could not be completed.
-- Sourced (MoP, TrinityCore's scripts; TDB 4.4.2 44821 VehicleId 1051, ScriptName npc_silverpine_forsaken_bat): option
-- while the quest is in progress -> Maggotbreath speaks, Summon Forsaken Bat 83584 (SummonProperties 161 control vehicle) seats
-- the player; boarding gives the 44825 credit; the bat flies to the lake, circles it with Blight Concoction 83573 and Go Home
-- 83594 on the bar, and flies home when the 50 murlocs are slain or Go Home is used. Blight Concoction 83575 hits Vile Fin Oracles
-- and Tidehunters only (Tidehunters give Oracle credit through KillCredit1 1908 in Legion's creature_template_wdb).
-- 83575's effect is DAMAGE_FROM_MAX_HEALTH_PCT 175 % in 7.3.5 (school damage 875 in 5.4.8): it still kills a murloc outright.
-- The bat's flight is C++ (npc_silverpine_forsaken_bat, spell_silverpine_go_home in zone_silverpine_forest.cpp); Maggotbreath is
-- SmartAI here. Overwrites: creature_template 44825 gossip_menu_id 0 -> 11892, npcflag 8192 -> 8193, AIName '' -> SmartAI;
-- 44821 VehicleId 0 -> 1051, ScriptName '' -> npc_silverpine_forsaken_bat; gossip_menu_option 11892/1 OptionNpc 0 -> 2 (TaxiNode:
-- with the menu attached, "Show me where I can fly" must open the flight map itself).

UPDATE `creature_template` SET `gossip_menu_id` = 11892, `npcflag` = 8193, `AIName` = 'SmartAI', `ScriptName` = '' WHERE `entry` = 44825;
UPDATE `creature_template` SET `VehicleId` = 1051, `AIName` = '', `ScriptName` = 'npc_silverpine_forsaken_bat' WHERE `entry` = 44821;
UPDATE `gossip_menu_option` SET `OptionNpc` = 2 WHERE `MenuID` = 11892 AND `OptionID` = 1;

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 15 AND `SourceGroup` = 11892 AND `SourceEntry` = 0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(15, 11892, 0, 0, 0, 9, 0, 26998, 0, 0, 0, 0, '', 'Bat Handler Maggotbreath - Show bat option while Iterating Upon Success is in progress');

-- Maggotbreath: option 0 -> say, the player casts Summon Forsaken Bat on themselves, close the gossip
DELETE FROM `smart_scripts` WHERE `entryorguid` = 44825 AND `source_type` = 0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(44825, 0, 0, 1, '', 62, 0, 100, 0, 11892, 0, 0, 0, 0, 72, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Bat Handler Maggotbreath - On gossip option 0 - Close gossip'),
(44825, 0, 1, 2, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Bat Handler Maggotbreath - Linked - Say 0 to the player'),
(44825, 0, 2, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 85, 83584, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Bat Handler Maggotbreath - Linked - Player casts Summon Forsaken Bat');
-- only for a player on the quest (the event row's own condition; linked rows follow it; a seated player cannot open the menu)
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 22 AND `SourceGroup` = 1 AND `SourceEntry` = 44825 AND `SourceId` = 0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(22, 1, 44825, 0, 0, 9, 0, 26998, 0, 0, 0, 0, '', 'Bat Handler Maggotbreath - bat only while Iterating Upon Success is in progress');

-- Blight Concoction only hits the Vile Fin Oracles and Tidehunters
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 13 AND `SourceEntry` = 83575;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(13, 1, 83575, 0, 1, 31, 0, 3, 1908, 0, 0, 0, '', 'Blight Concoction - Target Vile Fin Oracle'),
(13, 1, 83575, 0, 2, 31, 0, 3, 1768, 0, 0, 0, '', 'Blight Concoction - Target Vile Fin Tidehunter');

DELETE FROM `spell_script_names` WHERE `spell_id` = 83594;
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES (83594, 'spell_silverpine_go_home');

-- Texts follow their broadcast texts (Legion sends the broadcast text when BroadcastTextID is set)
DELETE FROM `creature_text` WHERE `CreatureID` IN (44825, 44821);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextID`, `comment`) VALUES
(44825, 0, 0, 'You better bring that bat back in one piece, $n!', 12, 0, 100, 25, 0, 0, 44906, 'Bat Handler Maggotbreath - Iterating Upon Success'),
(44821, 0, 0, 'Eliminate all murlocs by using the Blight Concoction!$B$B|r|TInterface\\Icons\\INV_ALCHEMY_POTION_05.BLP:24|t', 42, 0, 100, 0, 0, 0, 44902, 'Forsaken Bat to Player'),
(44821, 1, 0, 'Returning to Forsaken High Command!$B$B|r|TInterface\\Icons\\ACHIEVEMENT_ZONE_SILVERPINE_01.BLP:24|t', 42, 0, 100, 0, 0, 0, 44903, 'Forsaken Bat to Player');

-- The bat's three flights (MoP / TrinityCore waypoint paths 448210-448212: to Lordamere Lake, around it, home), flown at
-- run move type; the script sets its speeds. Point numbers start at 1 (Legion's loader orders by point; MovementInform passes the
-- 0-based index the script checks).
DELETE FROM `waypoint_data` WHERE `id` IN (448210, 448211, 448212);
INSERT INTO `waypoint_data` (`id`, `point`, `position_x`, `position_y`, `position_z`, `orientation`, `delay`, `delay_chance`, `move_type`, `speed`, `action`, `action_chance`, `entry`, `wpguid`) VALUES
(448210, 1, 1374.36, 1029.12, 67.8815, 0, 0, 0, 1, 0, 0, 100, 0, 0),
(448210, 2, 1289.08, 1013.22, 67.8815, 0, 0, 0, 1, 0, 0, 100, 0, 0),
(448210, 3, 1224, 997.236, 59.9371, 0, 0, 0, 1, 0, 0, 100, 0, 0),
(448210, 4, 1178.72, 957.238, 47.2426, 0, 0, 0, 1, 0, 0, 100, 0, 0),
(448210, 5, 1156.5, 852.318, 42.7704, 0, 0, 0, 1, 0, 0, 100, 0, 0),
(448210, 6, 1158.1, 725.983, 42.7704, 0, 0, 0, 1, 0, 0, 100, 0, 0),
(448210, 7, 1187.67, 575.212, 46.7704, 0, 0, 0, 1, 0, 0, 100, 0, 0),
(448210, 8, 1202.33, 472.97, 65.4648, 0, 0, 0, 1, 0, 0, 100, 0, 0),
(448211, 1, 1214.8, 414.792, 61.0968, 0, 0, 0, 1, 0, 0, 100, 0, 0),
(448211, 2, 1221.35, 323.231, 61.0968, 0, 0, 0, 1, 0, 0, 100, 0, 0),
(448211, 3, 1189.93, 281.372, 61.0968, 0, 0, 0, 1, 0, 0, 100, 0, 0),
(448211, 4, 1100.24, 212.868, 61.0968, 0, 0, 0, 1, 0, 0, 100, 0, 0),
(448211, 5, 1015.84, 188.21, 63.0412, 0, 0, 0, 1, 0, 0, 100, 0, 0),
(448211, 6, 939.417, 163.743, 61.0968, 0, 0, 0, 1, 0, 0, 100, 0, 0),
(448211, 7, 874.302, 114.092, 61.0968, 0, 0, 0, 1, 0, 0, 100, 0, 0),
(448211, 8, 831.491, 59.3177, 56.5968, 0, 0, 0, 1, 0, 0, 100, 0, 0),
(448211, 9, 770.872, 70.7726, 56.5968, 0, 0, 0, 1, 0, 0, 100, 0, 0),
(448211, 10, 759.814, 109.738, 56.5968, 0, 0, 0, 1, 0, 0, 100, 0, 0),
(448211, 11, 803.745, 181.882, 56.5968, 0, 0, 0, 1, 0, 0, 100, 0, 0),
(448211, 12, 840.674, 202.097, 56.5968, 0, 0, 0, 1, 0, 0, 100, 0, 0),
(448211, 13, 846.651, 232.344, 56.5968, 0, 0, 0, 1, 0, 0, 100, 0, 0),
(448211, 14, 805.031, 261.606, 59.9579, 0, 0, 0, 1, 0, 0, 100, 0, 0),
(448211, 15, 759.528, 265.283, 59.9579, 0, 0, 0, 1, 0, 0, 100, 0, 0),
(448211, 16, 693.755, 282.512, 59.9579, 0, 0, 0, 1, 0, 0, 100, 0, 0),
(448211, 17, 658.036, 357.233, 59.9579, 0, 0, 0, 1, 0, 0, 100, 0, 0),
(448211, 18, 639.776, 433.974, 59.9579, 0, 0, 0, 1, 0, 0, 100, 0, 0),
(448211, 19, 676.128, 470.752, 59.9579, 0, 0, 0, 1, 0, 0, 100, 0, 0),
(448211, 20, 706.495, 454.023, 59.9579, 0, 0, 0, 1, 0, 0, 100, 0, 0),
(448211, 21, 713.505, 380.88, 59.9579, 0, 0, 0, 1, 0, 0, 100, 0, 0),
(448211, 22, 726.146, 352.188, 59.9579, 0, 0, 0, 1, 0, 0, 100, 0, 0),
(448211, 23, 758.299, 321.101, 59.9579, 0, 0, 0, 1, 0, 0, 100, 0, 0),
(448211, 24, 797.684, 295.753, 58.1801, 0, 0, 0, 1, 0, 0, 100, 0, 0),
(448211, 25, 882.036, 252.597, 52.1245, 0, 0, 0, 1, 0, 0, 100, 0, 0),
(448211, 26, 929.667, 225.609, 52.1245, 0, 0, 0, 1, 0, 0, 100, 0, 0),
(448211, 27, 987.259, 219.582, 52.1245, 0, 0, 0, 1, 0, 0, 100, 0, 0),
(448211, 28, 1030.56, 276.193, 52.1245, 0, 0, 0, 1, 0, 0, 100, 0, 0),
(448211, 29, 1058.35, 308.229, 49.3745, 0, 0, 0, 1, 0, 0, 100, 0, 0),
(448211, 30, 1121.81, 372.755, 56.4579, 0, 0, 0, 1, 0, 0, 100, 0, 0),
(448211, 31, 1167.09, 438.865, 58.4857, 0, 0, 0, 1, 0, 0, 100, 0, 0),
(448211, 32, 1197.37, 451.757, 64.569, 0, 0, 0, 1, 0, 0, 100, 0, 0),
(448212, 1, 931.068, 352.101, 81.027, 0, 0, 0, 1, 0, 0, 100, 0, 0),
(448212, 2, 952.535, 571.493, 108.303, 0, 0, 0, 1, 0, 0, 100, 0, 0),
(448212, 3, 970.028, 664.392, 110.83, 0, 0, 0, 1, 0, 0, 100, 0, 0),
(448212, 4, 1031.97, 754.155, 111.441, 0, 0, 0, 1, 0, 0, 100, 0, 0),
(448212, 5, 1234.44, 880.16, 97.9414, 0, 0, 0, 1, 0, 0, 100, 0, 0),
(448212, 6, 1345.66, 970.281, 75.1914, 0, 0, 0, 1, 0, 0, 100, 0, 0),
(448212, 7, 1415.9, 1018.08, 55.3025, 0, 0, 0, 1, 0, 0, 100, 0, 0);
