-- The Lost Isles, Kaja'mite Cavern (dossier L1: port table row 166, Legion-only 14021 #11 / 14233 #1).
--
-- 1. The Pygmy Witchdoctor 35838 who guards the Dead Orc Scout (comment 14233 2010-12-08 [+6] "guarded by a troll mob"; wiki
--    Miner Troubles "Pygmy") has no spawn in Legion. One spawn on TDB 12.1 390037 (TDB has two rows on the same spot: one
--    kept). He gets MoP's SmartAI (Healing Wave below 40 %, Hex, Shadow Bolt; spells checked in spell-diff.md: same effects,
--    7.3.5 base points) and yells one of the three TDB lines when pulled (BroadcastText 36348 / 36349 / 36346, one random
--    group as MoP; TDB has them as three groups with no trigger). Template addon (aura 51733) already as TDB.
-- 2. The quest text "I think they're all dead" and TDB 12.1: four dead Frightened Miners 35810 lie in the cave (addon 29266
--    Permanent Feign Death, sheathed). Legion has only the three living ones by Dampwick. Four spawns on TDB 389493, 389509,
--    390061, 390069 with their addons.
-- Phase: Legion's own cave convention, phaseMask 14 (as its living miners 190051-190053 and the Smart Mining Monkeys); TDB
-- has them in phase 170 only (LP hand-off H-2). Respawn 300 s as Legion's cave spawns.
-- Guids: L1 range 146993500-146993504. Idempotent: DELETE + INSERT on fixed guids / keys.

DELETE FROM `creature` WHERE `guid` BETWEEN 146993500 AND 146993504;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseMask`,`PhaseId`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`spawndist`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(146993500,35838,648,4720,4778,1,14,'',0,0,652.585,2973.3,1.9129,2.53073,300,0,0,1,0,0),     -- TDB 1210 390037
(146993501,35810,648,4720,4778,1,14,'',0,0,621.035,2975.26,-5.01501,4.18879,300,0,0,1,0,0),   -- TDB 1210 389493 (dead)
(146993502,35810,648,4720,4778,1,14,'',0,0,586.606,2960.26,-2.66385,4.38078,300,0,0,1,0,0),   -- TDB 1210 389509 (dead)
(146993503,35810,648,4720,4778,1,14,'',0,0,576.443,2915.89,-7.28199,0.610865,300,0,0,1,0,0),  -- TDB 1210 390061 (dead)
(146993504,35810,648,4720,4778,1,14,'',0,0,596.382,2948.25,-6.44349,2.61799,300,0,0,1,0,0);   -- TDB 1210 390069 (dead)
DELETE FROM `creature_addon` WHERE `guid` BETWEEN 146993501 AND 146993504;
INSERT INTO `creature_addon` (`guid`,`path_id`,`mount`,`bytes1`,`bytes2`,`emote`,`auras`) VALUES
(146993501,0,0,0,1,0,'29266'),
(146993502,0,0,0,1,0,'29266'),
(146993503,0,0,0,1,0,'29266'),
(146993504,0,0,0,1,0,'29266');

-- Pygmy Witchdoctor: texts and SmartAI (Legion had generic AI casting 9613 / 11986 on timers at any health, and no texts)
DELETE FROM `creature_text` WHERE `CreatureID` = 35838;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
(35838,0,0,'Taronto bosch!',14,0,100,0,0,0,36348,0,0,0,'Pygmy Witchdoctor - aggro'),
(35838,0,1,'Mkay, m''ne ta oor!',14,0,100,0,0,0,36349,0,0,0,'Pygmy Witchdoctor - aggro'),
(35838,0,2,'Eekum Bokum!',14,0,100,0,0,0,36346,0,0,0,'Pygmy Witchdoctor - aggro');
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 35838 AND `ScriptName` = '';
DELETE FROM `smart_scripts` WHERE `entryorguid` = 35838 AND `source_type` = 0 AND `id` BETWEEN 0 AND 3;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(35838,0,0,0,'',2,0,100,0,0,40,15000,20000,0,11,11986,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Pygmy Witchdoctor - Between 0-40% Health - Cast Healing Wave on self'),
(35838,0,1,0,'',0,0,100,0,6000,9000,25000,30000,0,11,18503,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Pygmy Witchdoctor - In Combat - Cast Hex'),
(35838,0,2,0,'',0,0,100,0,0,0,3400,4700,0,11,9613,64,0,0,0,0,2,0,0,0,0,0,0,0,0,'Pygmy Witchdoctor - In Combat - Cast Shadow Bolt'),
(35838,0,3,0,'',4,0,100,0,0,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Pygmy Witchdoctor - On Aggro - Yell Line 0 (random)');
