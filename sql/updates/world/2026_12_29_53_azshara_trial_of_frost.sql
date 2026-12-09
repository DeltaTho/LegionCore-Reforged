-- Azshara: 24478 The Trial of Frost. The orbs give Essence of Ice (20 complete it, 60 s refreshed per orb), three Eyes of Frost
-- sweep their Frostburn streams (a hit costs a stack), frost runes fling the player over them, chilled ground slows, Henny walks
-- among the orbs, and the Image whispers the five instruction lines on arrival. Ported from MoP 5.4.8; the trial's C++
-- is in zone_azshara.cpp (block S-B2b). Replaces UWOW's shortcut (an orb gave the quest at once) and its hand-placed field.
-- 1. Traps cast their retail spells again (TDB 12.1 = 5.4.8). UWOW's 329662 summoned a bunny that gave the quest credit at the first orb; 329610 was a Leap Back.
UPDATE `gameobject_template` SET `Data3` = 68189 WHERE `entry` = 195651 AND `Data3` = 329662;
UPDATE `gameobject_template` SET `Data3` = 66746 WHERE `entry` = 195345 AND `Data3` = 329610;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 734362 AND `source_type` = 0 AND `id` IN (0,1,2);

-- 2. Orbs and runes: UWOW's hand-placed sets make way for MoP's sniffed 16 + 12; back after 30 s / 10 s (ours, as MoP).
-- 22 hand-placed orbs
DELETE FROM `gameobject` WHERE `id` = 195651 AND `guid` IN (663034,663035,663036,663037,663038,663039,663040,663041,663042,663043,663044,663045,663046,663047,663048,663049,663050,663051,663052,25663045,25663046,25663047);
-- 15 hand-placed runes
DELETE FROM `gameobject` WHERE `id` = 195345 AND `guid` IN (663053,663054,663055,25663033,25663034,25663035,25663036,25663037,25663038,25663039,25663040,25663041,25663042,25663043,25663044);
DELETE FROM `gameobject` WHERE `guid` BETWEEN 25960515 AND 25960530;
INSERT INTO `gameobject` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`rotation0`,`rotation1`,`rotation2`,`rotation3`,`spawntimesecs`,`animprogress`,`state`) VALUES
(25960515,195651,1,16,5333,1,1,'',4616.01,-6800.03,212.737,0,0,0,0,1,30,255,1) /* MoP 183695 */,
(25960516,195651,1,16,5333,1,1,'',4626.62,-6747.79,215.106,0,0,0,0,1,30,255,1) /* MoP 183696 */,
(25960517,195651,1,16,5333,1,1,'',4622.4,-6756.13,215.605,0,0,0,0,1,30,255,1) /* MoP 183697 */,
(25960518,195651,1,16,5333,1,1,'',4636.37,-6793.63,215.486,0,0,0,0,1,30,255,1) /* MoP 183698 */,
(25960519,195651,1,16,5333,1,1,'',4647.9,-6801.84,217.378,0,0,0,0,1,30,255,1) /* MoP 183699 */,
(25960520,195651,1,16,5333,1,1,'',4625.48,-6794.37,213.838,0,0,0,0,1,30,255,1) /* MoP 183701 */,
(25960521,195651,1,16,5333,1,1,'',4628.51,-6781.2,214.61,0,0,0,0,1,30,255,1) /* MoP 183705 */,
(25960522,195651,1,16,5333,1,1,'',4646.12,-6770.93,215.579,0,0,0,0,1,30,255,1) /* MoP 183707 */,
(25960523,195651,1,16,5333,1,1,'',4629.75,-6768.83,214.613,0,0,0,0,1,30,255,1) /* MoP 183709 */,
(25960524,195651,1,16,5333,1,1,'',4608.77,-6760.55,214.25,0,0,0,0,1,30,255,1) /* MoP 183710 */,
(25960525,195651,1,16,5333,1,1,'',4638.5,-6778.81,215.027,0,0,0,0,1,30,255,1) /* MoP 183711 */,
(25960526,195651,1,16,5333,1,1,'',4614.19,-6774.07,215.494,0,0,0,0,1,30,255,1) /* MoP 183712 */,
(25960527,195651,1,16,5333,1,1,'',4654.13,-6780.61,216.779,0,0,0,0,1,30,255,1) /* MoP 183713 */,
(25960528,195651,1,16,5333,1,1,'',4639.21,-6763.13,215.842,0,0,0,0,1,30,255,1) /* MoP 183714 */,
(25960529,195651,1,16,5333,1,1,'',4654.44,-6792.75,219.087,0,0,0,0,1,30,255,1) /* MoP 183715 */,
(25960530,195651,1,16,5333,1,1,'',4611.72,-6785.22,213.566,0,0,0,0,1,30,255,1) /* MoP 183716 */;
DELETE FROM `gameobject` WHERE `guid` BETWEEN 25960531 AND 25960542;
INSERT INTO `gameobject` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`rotation0`,`rotation1`,`rotation2`,`rotation3`,`spawntimesecs`,`animprogress`,`state`) VALUES
(25960531,195345,1,16,5333,1,1,'',4654.07,-6774.75,215.667,0,0,0,0,1,10,255,1) /* MoP 183689 */,
(25960532,195345,1,16,5333,1,1,'',4624.28,-6801.71,213.955,0,0,0,0,1,10,255,1) /* MoP 183690 */,
(25960533,195345,1,16,5333,1,1,'',4637.82,-6801.42,216.216,0,0,0,0,1,10,255,1) /* MoP 183691 */,
(25960534,195345,1,16,5333,1,1,'',4606.78,-6766.15,214.264,0,0,0,0,1,10,255,1) /* MoP 183692 */,
(25960535,195345,1,16,5333,1,1,'',4634.93,-6757.87,214.921,0,0,0,0,1,10,255,1) /* MoP 183693 */,
(25960536,195345,1,16,5333,1,1,'',4618.09,-6757.04,215.433,0,0,0,0,1,10,255,1) /* MoP 183694 */,
(25960537,195345,1,16,5333,1,1,'',4640.52,-6771.97,214.739,0,0,0,0,1,10,255,1) /* MoP 183700 */,
(25960538,195345,1,16,5333,1,1,'',4635.67,-6784.81,215.465,0,0,0,0,1,10,255,1) /* MoP 183702 */,
(25960539,195345,1,16,5333,1,1,'',4631.09,-6772.93,214.569,0,0,0,0,1,10,255,1) /* MoP 183703 */,
(25960540,195345,1,16,5333,1,1,'',4614.26,-6792.39,212.929,0,0,0,0,1,10,255,1) /* MoP 183704 */,
(25960541,195345,1,16,5333,1,1,'',4650.46,-6788.63,218.314,0,0,0,0,1,10,255,1) /* MoP 183706 */,
(25960542,195345,1,16,5333,1,1,'',4619.61,-6774.81,215.288,0,0,0,0,1,10,255,1) /* MoP 183708 */;

-- 3. Eye of Frost: UWOW had made it a level 25-30 mob breathing 47842 in combat. Flags and speed as TDB 4.4.2 and 12.1, Rotate 360 (the stream), scripted.
DELETE FROM `smart_scripts` WHERE `entryorguid` = 35064 AND `source_type` = 0 AND `id` IN (0,1,2);
DELETE FROM `smart_scripts` WHERE `entryorguid` = 3506400 AND `source_type` = 9 AND `id` IN (0,1,2,3,4);
UPDATE `creature_template` SET `unit_flags` = 33554944, `unit_flags2` = 2080, `speed_walk` = 1, `speed_run` = 1, `AIName` = '', `ScriptName` = 'npc_azshara_eye_of_frost' WHERE `entry` = 35064;
DELETE FROM `creature_template_addon` WHERE `entry` = 35064;
INSERT INTO `creature_template_addon` (`entry`,`path_id`,`mount`,`bytes1`,`bytes2`,`emote`,`auras`) VALUES (35064,0,0,0,1,0,'66730');

-- 4. Beam bunnies (none spawned in Legion): MoP's two sniffed circles and the third (a copy, ours), at a run.
UPDATE `creature_template` SET `speed_run` = 1.14286, `unit_flags3` = 1 WHERE `entry` = 35065;
UPDATE `creature_template_addon` SET `auras` = '69032' WHERE `entry` = 35065;
DELETE FROM `creature` WHERE `guid` BETWEEN 147002530 AND 147002532;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseMask`,`PhaseId`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`spawndist`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(147002530,35065,1,16,5333,1,1,'',27823,0,4619.51,-6775.47,215.174,3.48165,300,0,0,0,0,2) /* MoP 245234 */,
(147002531,35065,1,16,5333,1,1,'',27823,0,4641.76,-6797.25,216.972,5.94452,300,0,0,0,0,2) /* MoP 245235 */,
(147002532,35065,1,16,5333,1,1,'',27823,0,4633.99,-6758.94,215.34,0,300,0,0,0,0,2) /* MoP 4101950 */;
DELETE FROM `creature_addon` WHERE `guid` IN (147002530,147002531,147002532);
INSERT INTO `creature_addon` (`guid`,`path_id`,`mount`,`bytes1`,`bytes2`,`emote`,`auras`) VALUES
(147002530,147002530,0,0,1,0,'69036'),
(147002531,147002531,0,0,0,0,'69032'),
(147002532,147002532,0,0,1,0,'69033');
DELETE FROM `waypoint_data` WHERE `id` = 147002530;
INSERT INTO `waypoint_data` (`id`,`point`,`position_x`,`position_y`,`position_z`,`orientation`,`delay`,`delay_chance`,`move_type`,`speed`,`action`,`action_chance`,`entry`,`wpguid`) VALUES
(147002530,1,4610.23,-6793.12,212.709,0,0,100,1,0,0,100,0,0),
(147002530,2,4610.55,-6793.71,212.655,0,0,100,1,0,0,100,0,0),
(147002530,3,4614.63,-6797.84,212.768,0,0,100,1,0,0,100,0,0),
(147002530,4,4620.83,-6800.13,213.346,0,0,100,1,0,0,100,0,0),
(147002530,5,4627.1,-6798.15,214.25,0,0,100,1,0,0,100,0,0),
(147002530,6,4631.41,-6793.77,214.301,0,0,100,1,0,0,100,0,0),
(147002530,7,4633.34,-6787.54,214.889,0,0,100,1,0,0,100,0,0),
(147002530,8,4631.21,-6781.37,214.862,0,0,100,1,0,0,100,0,0),
(147002530,9,4627.14,-6777.04,214.762,0,0,100,1,0,0,100,0,0),
(147002530,10,4620.93,-6774.96,215.182,0,0,100,1,0,0,100,0,0),
(147002530,11,4614.75,-6777.15,215.148,0,0,100,1,0,0,100,0,0),
(147002530,12,4610.54,-6781.32,214.13,0,0,100,1,0,0,100,0,0),
(147002530,13,4608.33,-6787.44,213.04,0,0,100,1,0,0,100,0,0);
DELETE FROM `waypoint_data` WHERE `id` = 147002531;
INSERT INTO `waypoint_data` (`id`,`point`,`position_x`,`position_y`,`position_z`,`orientation`,`delay`,`delay_chance`,`move_type`,`speed`,`action`,`action_chance`,`entry`,`wpguid`) VALUES
(147002531,1,4654.69,-6779.74,216.435,0,0,100,1,0,0,100,0,0),
(147002531,2,4654.23,-6779.1,216.335,0,0,100,1,0,0,100,0,0),
(147002531,3,4650.09,-6774.95,216.102,0,0,100,1,0,0,100,0,0),
(147002531,4,4643.76,-6772.9,215.184,0,0,100,1,0,0,100,0,0),
(147002531,5,4637.61,-6775.24,214.387,0,0,100,1,0,0,100,0,0),
(147002531,6,4633.4,-6779.23,214.914,0,0,100,1,0,0,100,0,0),
(147002531,7,4631.47,-6785.44,214.755,0,0,100,1,0,0,100,0,0),
(147002531,8,4633.42,-6791.8,214.714,0,0,100,1,0,0,100,0,0),
(147002531,9,4637.56,-6795.76,216.036,0,0,100,1,0,0,100,0,0),
(147002531,10,4643.84,-6797.98,217.434,0,0,100,1,0,0,100,0,0),
(147002531,11,4650.07,-6795.96,218.585,0,0,100,1,0,0,100,0,0),
(147002531,12,4654.22,-6791.69,219.156,0,0,100,1,0,0,100,0,0),
(147002531,13,4656.28,-6785.63,218.131,0,0,100,1,0,0,100,0,0);
DELETE FROM `waypoint_data` WHERE `id` = 147002532;
INSERT INTO `waypoint_data` (`id`,`point`,`position_x`,`position_y`,`position_z`,`orientation`,`delay`,`delay_chance`,`move_type`,`speed`,`action`,`action_chance`,`entry`,`wpguid`) VALUES
(147002532,1,4633.99,-6758.94,215.34,0,0,100,1,0,0,100,0,0),
(147002532,2,4633.53,-6758.3,215.24,0,0,100,1,0,0,100,0,0),
(147002532,3,4629.39,-6754.15,215.2,0,0,100,1,0,0,100,0,0),
(147002532,4,4623.06,-6752.1,215.71,0,0,100,1,0,0,100,0,0),
(147002532,5,4616.91,-6754.44,215.26,0,0,100,1,0,0,100,0,0),
(147002532,6,4612.7,-6758.43,214.85,0,0,100,1,0,0,100,0,0),
(147002532,7,4610.77,-6764.64,215.12,0,0,100,1,0,0,100,0,0),
(147002532,8,4612.72,-6771,215.66,0,0,100,1,0,0,100,0,0),
(147002532,9,4616.86,-6774.96,215.49,0,0,100,1,0,0,100,0,0),
(147002532,10,4623.14,-6777.18,214.88,0,0,100,1,0,0,100,0,0),
(147002532,11,4629.37,-6775.16,214.65,0,0,100,1,0,0,100,0,0),
(147002532,12,4633.52,-6770.89,214.6,0,0,100,1,0,0,100,0,0),
(147002532,13,4635.58,-6764.83,215.73,0,0,100,1,0,0,100,0,0);

-- 5. Henny walks her round among the orbs (MoP path 311487, 59 points; Legion has her standing).
UPDATE `creature` SET `MovementType` = 2 WHERE `guid` = 770438 AND `id` = 36364;
DELETE FROM `creature_addon` WHERE `guid` = 770438;
INSERT INTO `creature_addon` (`guid`,`path_id`,`mount`,`bytes1`,`bytes2`,`emote`,`auras`) VALUES (770438,770438,0,0,1,0,'');
DELETE FROM `waypoint_data` WHERE `id` = 770438;
INSERT INTO `waypoint_data` (`id`,`point`,`position_x`,`position_y`,`position_z`,`orientation`,`delay`,`delay_chance`,`move_type`,`speed`,`action`,`action_chance`,`entry`,`wpguid`) VALUES
(770438,1,4645.34,-6792.93,217.646,0,0,100,0,0,0,100,0,0),
(770438,2,4646.17,-6792.38,217.646,0,0,100,0,0,0,100,0,0),
(770438,3,4650.25,-6789.23,218.331,0,0,100,0,0,0,100,0,0),
(770438,4,4652.73,-6782.73,217.398,0,0,100,0,0,0,100,0,0),
(770438,5,4650.35,-6775.16,216.109,0,0,100,0,0,0,100,0,0),
(770438,6,4644.47,-6774.04,215.38,0,0,100,0,0,0,100,0,0),
(770438,7,4636.52,-6775.6,214.435,0,0,100,0,0,0,100,0,0),
(770438,8,4626.06,-6775.4,214.793,0,0,100,0,0,0,100,0,0),
(770438,9,4616.43,-6779.09,214.969,0,0,100,0,0,0,100,0,0),
(770438,10,4611.63,-6785.52,213.526,0,0,100,0,0,0,100,0,0),
(770438,11,4608.32,-6790.79,212.869,0,0,100,0,0,0,100,0,0),
(770438,12,4614.03,-6792.63,212.892,0,0,100,0,0,0,100,0,0),
(770438,13,4620.25,-6795.45,213.406,0,0,100,0,0,0,100,0,0),
(770438,14,4626.44,-6797.73,214.165,0,0,100,0,0,0,100,0,0),
(770438,15,4632.26,-6796.83,214.876,0,0,100,0,0,0,100,0,0),
(770438,16,4638.45,-6796.47,216.289,0,0,100,0,0,0,100,0,0),
(770438,17,4645.73,-6795.66,217.73,0,0,100,0,0,0,100,0,0),
(770438,18,4651.63,-6791.86,218.785,0,0,100,0,0,0,100,0,0),
(770438,19,4653.81,-6787.61,218.623,0,0,100,0,0,0,100,0,0),
(770438,20,4654.4,-6779.15,216.294,0,0,100,0,0,0,100,0,0),
(770438,21,4649.1,-6775.96,216.192,0,0,100,0,0,0,100,0,0),
(770438,22,4644.75,-6769.65,215.494,0,0,100,0,0,0,100,0,0),
(770438,23,4639.52,-6766.04,215.747,0,0,100,0,0,0,100,0,0),
(770438,24,4635.12,-6763.54,215.769,0,0,100,0,0,0,100,0,0),
(770438,25,4630.86,-6757.71,215.247,0,0,100,0,0,0,100,0,0),
(770438,26,4625.17,-6751.4,215.596,0,0,100,0,0,0,100,0,0),
(770438,27,4619.21,-6750.94,215.315,0,0,100,0,0,0,100,0,0),
(770438,28,4614.79,-6754.02,214.768,0,0,100,0,0,0,100,0,0),
(770438,29,4610.37,-6761.84,214.776,0,0,100,0,0,0,100,0,0),
(770438,30,4609.57,-6769.35,214.988,0,0,100,0,0,0,100,0,0),
(770438,31,4612.81,-6774.23,215.379,0,0,100,0,0,0,100,0,0),
(770438,32,4618.56,-6775.69,215.31,0,0,100,0,0,0,100,0,0),
(770438,33,4617.18,-6780.17,214.819,0,0,100,0,0,0,100,0,0),
(770438,34,4614.03,-6783.79,213.971,0,0,100,0,0,0,100,0,0),
(770438,35,4613.68,-6790.12,213.166,0,0,100,0,0,0,100,0,0),
(770438,36,4616.98,-6796.07,212.842,0,0,100,0,0,0,100,0,0),
(770438,37,4623.13,-6797.69,213.884,0,0,100,0,0,0,100,0,0),
(770438,38,4629.8,-6796.97,214.389,0,0,100,0,0,0,100,0,0),
(770438,39,4633.92,-6792.05,214.832,0,0,100,0,0,0,100,0,0),
(770438,40,4635.27,-6785.66,215.38,0,0,100,0,0,0,100,0,0),
(770438,41,4632.25,-6779.67,214.872,0,0,100,0,0,0,100,0,0),
(770438,42,4626.94,-6776.66,214.767,0,0,100,0,0,0,100,0,0),
(770438,43,4620.85,-6774.47,215.196,0,0,100,0,0,0,100,0,0),
(770438,44,4626.83,-6774.59,214.728,0,0,100,0,0,0,100,0,0),
(770438,45,4632.07,-6767.38,215.028,0,0,100,0,0,0,100,0,0),
(770438,46,4632.04,-6760.79,215.416,0,0,100,0,0,0,100,0,0),
(770438,47,4627.67,-6753,215.357,0,0,100,0,0,0,100,0,0),
(770438,48,4620.81,-6751.65,215.58,0,0,100,0,0,0,100,0,0),
(770438,49,4615.81,-6752.95,214.921,0,0,100,0,0,0,100,0,0),
(770438,50,4612.11,-6761.93,215.096,0,0,100,0,0,0,100,0,0),
(770438,51,4612.13,-6768.33,215.48,0,0,100,0,0,0,100,0,0),
(770438,52,4614.59,-6772.26,215.656,0,0,100,0,0,0,100,0,0),
(770438,53,4619.86,-6774.62,215.275,0,0,100,0,0,0,100,0,0),
(770438,54,4627.19,-6779.19,214.71,0,0,100,0,0,0,100,0,0),
(770438,55,4631.82,-6784.87,214.831,0,0,100,0,0,0,100,0,0),
(770438,56,4637.97,-6790.44,215.653,0,0,100,0,0,0,100,0,0),
(770438,57,4644.51,-6793.07,217.26,0,0,100,0,0,0,100,0,0),
(770438,58,4650.25,-6789.23,218.331,0,0,100,0,0,0,100,0,0),
(770438,59,4652.73,-6782.73,217.398,0,0,100,0,0,0,100,0,0);

-- 6. Frost Burst Bunny 35076 (summoned by a rune, 4 s): faction as TDB 4.4.2 and 12.1, scripted.
UPDATE `creature_template` SET `faction` = 14, `ScriptName` = 'npc_azshara_frost_burst_bunny' WHERE `entry` = 35076;

-- 7. Implicit targets.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 13 AND `SourceEntry` IN (66764,69025,69026,66743);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,66764,0,0,31,0,3,35064,0,0,0,'','Eye of Frost Beam Dummy 01 - Eye of Frost'),
(13,1,69025,0,0,31,0,3,35064,0,0,0,'','Eye of Frost Beam Dummy 02 - Eye of Frost'),
(13,1,69026,0,0,31,0,3,35064,0,0,0,'','Eye of Frost Beam Dummy 03 - Eye of Frost'),
(13,1,66743,0,0,31,0,4,0,0,0,0,'','Frost Burst knockback - players');

-- 8. Scripts.
DELETE FROM `spell_script_names` WHERE `spell_id` IN (66731,66764,68189,68653,69025,69026,69888) AND `ScriptName` IN ('spell_azshara_cancel_frost_credit','spell_azshara_essence_of_ice','spell_azshara_eye_of_frost_beam','spell_azshara_frostburn','spell_azshara_trial_arrival','spell_azshara_trial_stack_credit');
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(68189,'spell_azshara_trial_stack_credit'),
(68189,'spell_azshara_essence_of_ice'),
(66731,'spell_azshara_frostburn'),
(69888,'spell_azshara_cancel_frost_credit'),
(68653,'spell_azshara_trial_arrival'),
(66764,'spell_azshara_eye_of_frost_beam'),
(69025,'spell_azshara_eye_of_frost_beam'),
(69026,'spell_azshara_eye_of_frost_beam');

-- 9. The frost platform's Image: the five instruction lines (its one line was 'HaHaHa', said by nothing).
DELETE FROM `creature_text` WHERE `CreatureID` = 36336 AND `GroupID` BETWEEN 0 AND 4;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
(36336,0,0,'Spread across the plateau are frost orbs that will grant you stacks of Essence of Ice if you approach them.',42,0,100,0,0,0,50222,0,0,0,'Image of Archmage Xylem - Trial of Frost instructions'),
(36336,1,0,'Avoid the rotating frost burn effects, or you will take damage and lose a stack of Essence of Ice.',42,0,100,0,0,0,50223,0,0,0,'Image of Archmage Xylem - Trial of Frost instructions'),
(36336,2,0,'The frost runes on the ground will fling you into the air if you touch them, which can be a boon or an inconvenience.',42,0,100,0,0,0,50224,0,0,0,'Image of Archmage Xylem - Trial of Frost instructions'),
(36336,3,0,'Do not stray too close to the chilled ground or you will find moving significantly more strenuous.',42,0,100,0,0,0,50225,0,0,0,'Image of Archmage Xylem - Trial of Frost instructions'),
(36336,4,0,'Be nimble, think ahead, and give dangers a wide berth, and gather 20 stacks of Essence of Ice to complete this trial.',42,0,100,0,0,0,50226,0,0,0,'Image of Archmage Xylem - Trial of Frost instructions');
-- Legion's French copy of the old 'HaHaHa' line (group 0 now carries broadcast text 50222, whose frFR text the client is sent).
DELETE FROM `creature_text_locale` WHERE `CreatureID` = 36336 AND `GroupID` = 0 AND `ID` = 0 AND `Locale` = 'frFR';
