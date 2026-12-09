-- Azshara: the Northern Rocketway Terminus - Kalec from Turning the Tables 14391 until Fade to Black 24467 is rewarded,
-- then Azuregos until Farewell, Minnow 14392 is rewarded (MoP 2026_12_15_43/_44, 2026_12_17_85).
-- Legion today: Kalec 250502 stands there for everybody, always (a second giver of 14130 / ender of 14407); the real
-- Azuregos 36676 hangs motionless in the sky (z 206) under an invisibility nobody detects, and UWOW's copy 366760
-- stands under him for everybody with Farewell, Minnow on offer from level 15, no prerequisite.

-- 1. Farewell, Minnow: after Fade to Black, Pro-liberation and Ice Cold (Wowhead 14392, wiki; MoP's rows).
UPDATE `quest_template_addon` SET `PrevQuestID` = 24467 WHERE `ID` = 14392;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 19 AND `SourceGroup` = 0 AND `SourceEntry` = 14392;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(19,0,14392,0,0,8,0,14297,0,0,0,0,'','Farewell, Minnow requires Pro-liberation'),
(19,0,14392,0,0,8,0,14261,0,0,0,0,'','Farewell, Minnow requires Ice Cold');

-- 2. Azuregos 36676 on the ground (TDB 12.1 quest POI of 14392 and Wowhead pins: 4627 -7071), UWOW's copy removed.
DELETE FROM `creature` WHERE `guid` = 146769857 AND `id` = 366760;
DELETE FROM `creature_queststarter` WHERE `id` = 366760 AND `quest` = 14392;
UPDATE `creature` SET `position_x` = 4627.0, `position_y` = -7071.0, `position_z` = 111.4, `orientation` = 1.26 WHERE `guid` = 388321 AND `id` = 36676;
UPDATE `creature_template` SET `faction` = 2110, `speed_walk` = 2, `speed_run` = 1.71429 WHERE `entry` = 36676;   -- was 35, 1, 1.14286; TDB 12.1 = 4.4.2 = MoP
UPDATE `creature_template_addon` SET `auras` = '49415' WHERE `entry` = 36676;   -- was 65050 (type 7); 49415 is type 8, the type 69141 detects
DELETE FROM `spell_area` WHERE `spell` = 69141 AND `area` IN (2497,4814);
INSERT INTO `spell_area` (`spell`,`area`,`quest_start`,`quest_end`,`aura_spell`,`racemask`,`classmask`,`active_event`,`gender`,`autocast`,`quest_start_status`,`quest_end_status`) VALUES
(69141,2497,24467,14392,0,0,0,0,2,1,64,11),
(69141,4814,24467,14392,0,0,0,0,2,1,64,11);

-- 3. The terminus Kalec: to the spot of the quest POI of 14391 (4635 -7050) and the Wowhead pins, in phase 2271
--    (cosmetic, unused), given from 14391 taken until 24467 is rewarded, and to anyone with 24467 in the log (its lasting
--    ender once Kalecgos of Fade to Black is gone). Definition 31 of zone 16.
--    Flags 0: no server-side flag is needed, and the client keeps the phase-shift flags of the zone's definition 4 (24):
--    PhaseMgr.cpp:384-385 sends the flags of the last active definition with non-zero flags.
UPDATE `creature` SET `position_x` = 4638.5, `position_y` = -7040.0, `position_z` = 113.8, `orientation` = 3.40, `PhaseId` = '2271' WHERE `guid` = 250502 AND `id` = 35867;
DELETE FROM `phase_definitions` WHERE `zoneId` = 16 AND `entry` = 31;
INSERT INTO `phase_definitions` (`zoneId`,`entry`,`phasemask`,`phaseId`,`PreloadMapID`,`VisibleMapID`,`UiWorldMapAreaID`,`flags`,`comment`) VALUES
(16,31,0,'2271',0,0,0,0,'Azshara - Kalec at the Northern Rocketway Terminus (Turning the Tables .. Fade to Black)');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 23 AND `SourceGroup` = 16 AND `SourceEntry` = 31;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(23,16,31,0,0,9,0,14391,0,0,0,0,'','Azshara phase 2271 - Turning the Tables taken'),
(23,16,31,0,0,8,0,24467,0,0,1,0,'','Azshara phase 2271 - Fade to Black not rewarded'),
(23,16,31,0,1,28,0,14391,0,0,0,0,'','Azshara phase 2271 - Turning the Tables complete'),
(23,16,31,0,1,8,0,24467,0,0,1,0,'','Azshara phase 2271 - Fade to Black not rewarded'),
(23,16,31,0,2,8,0,14391,0,0,0,0,'','Azshara phase 2271 - Turning the Tables rewarded'),
(23,16,31,0,2,8,0,24467,0,0,1,0,'','Azshara phase 2271 - Fade to Black not rewarded'),
(23,16,31,0,3,9,0,24467,0,0,0,0,'','Azshara phase 2271 - Fade to Black taken'),
(23,16,31,0,4,28,0,24467,0,0,0,0,'','Azshara phase 2271 - Fade to Black complete');
