-- Western Plaguelands, Felstone Field: the Alliance farm until High Executor Derrington plagues it in Lower the Boom, then the
-- plagued farm and the val'kyr's practice ground (When Death is Not Enough 26937, Combat Training 26938).
-- Before: one layer for everyone. The 26 working Alliance Laborers 44433 and the four drum credits of Who Needs Cauldrons? stood
-- among the 19 Forsaken Troopers 45085 and the Opengut Behemoth 45098 of Combat Training, visible to both factions from the start
-- (faction 68 troopers and 2202 laborers are hostile to each other), and there were no plagued laborers 45047 at all.
-- Sourced: Phase DB2 262 "Felstone Field - Alliance-Held" / 263 "Felstone Field - Val'kyr Practice" (the two states); Lower the
-- Boom 26936's reward ("Felstone is cleared and the bombs are set ... IN 3... 2.... 1...") and a 2010 Wowhead comment ("Turning in
-- this quest changes the phase of the Felstone Field area ... big plague clouds all over. The farmers mostly just cower");
-- When Death is Not Enough: "it was I who ordered the plaguing of Felstone Field. We need this area for practice" (kill the
-- plagued Alliance Laborers 45047, template auras Green Radiation 68571 + Cower 78087 for the val'kyr to raise); Combat Training
-- (the troopers and the Behemoth). Generic Quest Invisibility 4 82343 on the troopers and See Quest Invis 4 84190 (area group
-- 2717 = Felstone 199 in 7.3.5) from the MoP data: only a Combat Training player sees and mobilizes them, and the plagued
-- laborers (who do not detect them) are not killed by them.
-- Ours (Legion model, scope A's zone stage model R\dossiers\A-andorhal-first.md section 0): two zone-28 phase definitions keyed on
-- quest state, phasemask 0 (server mask stays 1), Phase ids 262 (Alliance-held) and 263 (val'kyr practice) as in Phase DB2
-- 7.3.5, flags 16; the spawns get creature.PhaseId. Entries 30/31 partition every player: the Alliance always sees the farm.
-- A phased creature sees only creatures sharing its id: 45085 and 45047 (both 263) see each other, and 82343 keeps them apart. The 21 plagued laborers stand on the MoP (LoA) spots, 300 s, 3 yd wander.
-- Legion rows changed: creature.PhaseId '' -> '262' for the 26 laborers 44433 and the 4 credits 44622-44625 in area 199, '' ->
-- '263' for the 19 troopers 45085 and the Behemoth 45098 (no other column, no addon or event row refers to them). Legion's own
-- SmartAI on 44433 (credit 45089 + a 30 s Forsaken Trooper 45241 on death) stays; it is not seen by a 26937 player any more.
-- Ported-From: MoP 5.4.8 c2f7fac2 "DB/Phasing: Plague Felstone Field once Lower the Boom is turned in"
DELETE FROM `phase_definitions` WHERE `zoneId`=28 AND `entry` IN (30,31);
INSERT INTO `phase_definitions` (`zoneId`,`entry`,`phasemask`,`phaseId`,`PreloadMapID`,`VisibleMapID`,`UiWorldMapAreaID`,`flags`,`comment`) VALUES
(28,30,0,'262',0,0,0,16,'Felstone Field - Alliance-Held (until Lower the Boom)'),
(28,31,0,'263',0,0,0,16,'Felstone Field - Val''kyr Practice (from Lower the Boom)');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=23 AND `SourceGroup`=28 AND `SourceEntry` IN (30,31);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(23,28,30,0,0,8,0,26936,0,0,1,0,'','Felstone Field Alliance-Held: Lower the Boom not rewarded'),
(23,28,30,0,0,14,0,26979,0,0,0,0,'','Felstone Field Alliance-Held: Strange New Faces not taken'),
(23,28,30,0,0,14,0,26937,0,0,0,0,'','Felstone Field Alliance-Held: When Death is Not Enough not taken'),
(23,28,30,0,0,14,0,26938,0,0,0,0,'','Felstone Field Alliance-Held: Combat Training (H) not taken'),
(23,28,31,0,0,8,0,26936,0,0,0,0,'','Felstone Field Val''kyr Practice: Lower the Boom rewarded'),
(23,28,31,0,1,14,0,26979,0,0,1,0,'','Felstone Field Val''kyr Practice: Strange New Faces taken'),
(23,28,31,0,2,14,0,26937,0,0,1,0,'','Felstone Field Val''kyr Practice: When Death is Not Enough taken'),
(23,28,31,0,3,14,0,26938,0,0,1,0,'','Felstone Field Val''kyr Practice: Combat Training (H) taken');
UPDATE `creature` SET `PhaseId`='262' WHERE `map`=0 AND `areaId`=199 AND `id` IN (44433,44622,44623,44624,44625);
UPDATE `creature` SET `PhaseId`='263' WHERE `map`=0 AND `areaId`=199 AND `id` IN (45085,45098);
-- Trooper 388127 had MovementType 2 with no path (creature_addon none, waypoint_data none): it stands like its 18 siblings.
UPDATE `creature` SET `MovementType`=0 WHERE `guid`=388127 AND `id`=45085;
DELETE FROM `creature` WHERE `guid` BETWEEN 146962800 AND 146962820;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseMask`,`PhaseId`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`spawndist`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(146962800,45047,0,28,199,1,1,'263',0,0,1727.03,-1114.51,62.6609,1.29052,300,3,0,1,0,1),
(146962801,45047,0,28,199,1,1,'263',0,0,1677.82,-1173.16,59.5698,4.24384,300,3,0,1,0,1),
(146962802,45047,0,28,199,1,1,'263',0,0,1674.48,-1190.1,59.9448,0.00994003,300,3,0,1,0,1),
(146962803,45047,0,28,199,1,1,'263',0,0,1714.69,-1197.36,59.821,3.02376,300,3,0,1,0,1),
(146962804,45047,0,28,199,1,1,'263',0,0,1731.28,-1174.57,59.5602,1.71779,300,3,0,1,0,1),
(146962805,45047,0,28,199,1,1,'263',0,0,1802.76,-1167.55,59.7775,2.79862,300,3,0,1,0,1),
(146962806,45047,0,28,199,1,1,'263',0,0,1761.26,-1158.82,59.7966,5.93519,300,3,0,1,0,1),
(146962807,45047,0,28,199,1,1,'263',0,0,1728.41,-1140.24,61.1476,1.99267,300,3,0,1,0,1),
(146962808,45047,0,28,199,1,1,'263',0,0,1751.19,-1209.04,59.526,2.41192,300,3,0,1,0,1),
(146962809,45047,0,28,199,1,1,'263',0,0,1803.99,-1188.83,59.6525,3.25616,300,3,0,1,0,1),
(146962810,45047,0,28,199,1,1,'263',0,0,1754.7,-1242.55,59.6959,4.6812,300,3,0,1,0,1),
(146962811,45047,0,28,199,1,1,'263',0,0,1812.1,-1228.14,60.4145,4.86252,300,3,0,1,0,1),
(146962812,45047,0,28,199,1,1,'263',0,0,1802.8,-1239.16,60.2912,1.7381,300,3,0,1,0,1),
(146962813,45047,0,28,199,1,1,'263',0,0,1794.39,-1224.42,59.5123,1.20743,300,3,0,1,0,1),
(146962814,45047,0,28,199,1,1,'263',0,0,1813.31,-1231.42,60.4022,4.29899,300,3,0,1,0,1),
(146962815,45047,0,28,199,1,1,'263',0,0,1784.81,-1219.54,59.526,0.327896,300,3,0,1,0,1),
(146962816,45047,0,28,199,1,1,'263',0,0,1733.1,-1242.92,61.1325,1.69343,300,3,0,1,0,1),
(146962817,45047,0,28,199,1,1,'263',0,0,1805.55,-1214.71,60.4197,2.21633,300,3,0,1,0,1),
(146962818,45047,0,28,199,1,1,'263',0,0,1770.7,-1242.94,60.0578,5.94493,300,3,0,1,0,1),
(146962819,45047,0,28,199,1,1,'263',0,0,1770.85,-1204.97,59.526,3.33759,300,3,0,1,0,1),
(146962820,45047,0,28,199,1,1,'263',0,0,1801.81,-1207.05,59.5483,3.63993,300,3,0,1,0,1);
DELETE FROM `creature_template_addon` WHERE `entry`=45047;
INSERT INTO `creature_template_addon` (`entry`,`path_id`,`mount`,`bytes1`,`bytes2`,`emote`,`auras`) VALUES
(45047,0,0,0,1,0,'68571 78087');
DELETE FROM `creature_template_addon` WHERE `entry`=45085;
INSERT INTO `creature_template_addon` (`entry`,`path_id`,`mount`,`bytes1`,`bytes2`,`emote`,`auras`) VALUES
(45085,0,0,0,1,0,'82343');
DELETE FROM `spell_area` WHERE `spell`=84190 AND `area`=199;
INSERT INTO `spell_area` (`spell`,`area`,`quest_start`,`quest_end`,`aura_spell`,`racemask`,`classmask`,`active_event`,`gender`,`autocast`,`quest_start_status`,`quest_end_status`) VALUES
(84190,199,26937,26938,0,0,0,0,2,1,64,11);
