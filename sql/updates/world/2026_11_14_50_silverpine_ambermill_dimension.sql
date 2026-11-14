-- Silverpine Forest, Ambermill: the other dimension of Transdimensional Warfare and its aftermath
-- Everything stood in the normal world: everybody saw the Dalaran mage town of the other dimension, and nobody saw
-- Archmage Ataeric's stand, Daschla raising him or the Forsaken army in Ambermill afterwards (none of those were spawned).
-- Phase.dbc names 279, 280 and 281 "Amber Mill" (7.3.5 Phase.db2 has all three) and no sniff shows which layer had
-- which, so the assignment is ours (as on MoP, b179e298 986_29/986_77):
--   280  the mage town of the other dimension: in Ambermill from taking Chapter II until Chapter III is handed in
--   281  Archmage Ataeric's stand, the Forsaken army storming it and the Dimensional Barrier: Chapter III in progress
--   190  Daschla raising Ataeric ("Quest Zone-Specific 15", a generic phase): Chapter III completed, not handed in
--   279  the aftermath (the Forsaken army, its catapults, Daschla and the dead magi): Chapter III handed in, zone-wide
-- Transdimensional Shift (the screen effect) is given in Ambermill for the same span as phase 280.
-- The Dimensional Barrier: retail gives Detect: Quest Invis Zone 20 (85406) while Chapter III is in progress; Legion has
-- no gameobject invisibility, so the barrier takes phase 281 instead (seen from Ambermill only: ours).
-- The Ambermill Dimensional Portal keeps Legion's teleport and French text; its option is shown on Chapter II or III
-- only, with the sniffed greeting (16893) and broadcast text 45818.

-- Transdimensional Shift in Ambermill: Chapter II taken, completed or handed in (2|8|64), Chapter III not handed in (1|2|8|32)
DELETE FROM `spell_area` WHERE `spell`=85361 AND `area`=233;
INSERT INTO `spell_area` (`spell`,`area`,`quest_start`,`quest_end`,`aura_spell`,`racemask`,`classmask`,`active_event`,`gender`,`autocast`,`quest_start_status`,`quest_end_status`) VALUES
(85361,233,27513,27518,0,0,0,0,2,1,74,43);

DELETE FROM `phase_definitions` WHERE `zoneId`=130 AND `entry` IN (60,61,62,63);
INSERT INTO `phase_definitions` (`zoneId`,`entry`,`phasemask`,`phaseId`,`PreloadMapID`,`VisibleMapID`,`UiWorldMapAreaID`,`flags`,`comment`) VALUES
(130,60,0,'280',0,0,0,16,'Ambermill: the mage town of the other dimension, Chapter II taken to Chapter III handed in'),
(130,61,0,'281',0,0,0,16,'Ambermill: Archmage Ataeric''s stand and the Dimensional Barrier, Chapter III in progress'),
(130,62,0,'190',0,0,0,16,'Ambermill: Daschla raises Archmage Ataeric, Chapter III completed'),
(130,63,0,'279',0,0,0,16,'Ambermill: the aftermath, Chapter III handed in');

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=23 AND `SourceGroup`=130 AND `SourceEntry` IN (60,61,62,63);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(23,130,60,0,0,23,0,233,0,0,0,0,'','Ambermill mage town: in Ambermill'),
(23,130,60,0,0,9,0,27513,0,0,0,0,'','Ambermill mage town: Chapter II in progress'),
(23,130,60,0,1,23,0,233,0,0,0,0,'','Ambermill mage town: in Ambermill'),
(23,130,60,0,1,28,0,27513,0,0,0,0,'','Ambermill mage town: or Chapter II completed'),
(23,130,60,0,2,23,0,233,0,0,0,0,'','Ambermill mage town: in Ambermill'),
(23,130,60,0,2,8,0,27513,0,0,0,0,'','Ambermill mage town: or Chapter II handed in'),
(23,130,60,0,2,8,0,27518,0,0,1,0,'','Ambermill mage town: and Chapter III not handed in'),
(23,130,61,0,0,23,0,233,0,0,0,0,'','Ataeric''s stand: in Ambermill'),
(23,130,61,0,0,9,0,27518,0,0,0,0,'','Ataeric''s stand: Chapter III in progress'),
(23,130,62,0,0,23,0,233,0,0,0,0,'','Daschla raises Ataeric: in Ambermill'),
(23,130,62,0,0,28,0,27518,0,0,0,0,'','Daschla raises Ataeric: Chapter III completed'),
(23,130,63,0,0,8,0,27518,0,0,0,0,'','Ambermill aftermath: Chapter III handed in');

-- The mage town (54 Legion spawns, all in Ambermill) and Archmage Ataeric (254632) leave the normal world
UPDATE `creature` SET `PhaseId`='280' WHERE `map`=0 AND `areaId`=233 AND `id` IN (1888,1889,1913,1914,3577,3578);
UPDATE `creature` SET `PhaseId`='281' WHERE `map`=0 AND `areaId`=233 AND `id`=2120;
-- The Dimensional Barrier (6011)
UPDATE `gameobject` SET `PhaseId`='281' WHERE `guid`=6011 AND `id`=205541;

-- Spawns from mop_world (Legion never had them): the Spellscribe of the mage town (280); Daschla, 29 Forsaken Vanguards,
-- 4 catapults and the Archmage Target of Ataeric's stand (281; his Dimensional Beam hits the target, the spell
-- condition 13/85373 for it is added with his fight, 2026_11_14_51); Daschla and the raised Ataeric (190); the aftermath: Daschla, 29 Vanguards, 6 catapults
-- and 17 dead Ambermill Mages (279). The dead magi and the raised Ataeric don't wander (ours). The actors are passive
-- (IMMUNE_TO_PC | IMMUNE_TO_NPC, the mop_world template flags), so the Arcane Fiends, which take Ataeric's phase, leave
-- them alone. mop_world guids are listed in internal notes guidmap.txt.
DELETE FROM `creature` WHERE `guid` BETWEEN 146943000 AND 146943092 AND `guid` NOT IN (146943001,146943002);
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseMask`,`PhaseId`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`spawndist`,`MovementType`,`unit_flags`) VALUES
(146943000,1920,0,130,233,1,1,'280',0,0,-109,782.683,66.028,1.697,28800,0,0,0),
(146943003,45761,0,130,233,1,1,'281',0,0,-137.359,1089.71,69.8305,4.69494,300,0,0,33536),
(146943004,45762,0,130,233,1,1,'281',34659,0,-125.837,1101.43,63.4276,4.71239,300,0,0,33536),
(146943005,45762,0,130,233,1,1,'281',34659,0,-103.378,1094.79,64.7419,4.71239,300,0,0,33536),
(146943006,45762,0,130,233,1,1,'281',34660,0,-153.005,1094.52,59.3587,4.71239,300,0,0,33536),
(146943007,45762,0,130,233,1,1,'281',34659,0,-137.293,1096.26,64.3636,4.71239,300,0,0,33536),
(146943008,45762,0,130,233,1,1,'281',34662,0,-114.083,1095.18,63.31,4.71239,300,0,0,33536),
(146943009,45762,0,130,233,1,1,'281',34659,0,-148.102,1095.4,62.177,4.71239,300,0,0,33536),
(146943010,45762,0,130,233,1,1,'281',34662,0,-122.595,1098.76,63.1136,4.71239,300,0,0,33536),
(146943011,45762,0,130,233,1,1,'281',34659,0,-140.46,1100.1,63.9643,4.71239,300,0,0,33536),
(146943012,45762,0,130,233,1,1,'281',34661,0,-142.962,1102.08,63.5287,4.71239,300,0,0,33536),
(146943013,45762,0,130,233,1,1,'281',34659,0,-137.67,1102.27,63.82,4.71239,300,0,0,33536),
(146943014,45762,0,130,233,1,1,'281',34659,0,-116.637,1098.38,63.144,4.71239,300,0,0,33536),
(146943015,45762,0,130,233,1,1,'281',34660,0,-120.214,1101.58,63.0665,4.71239,300,0,0,33536),
(146943016,45762,0,130,233,1,1,'281',34660,0,-106.326,1098.03,64.406,4.71239,300,0,0,33536),
(146943017,45762,0,130,233,1,1,'281',34661,0,-108.314,1101.57,64.2637,4.71239,300,0,0,33536),
(146943018,45762,0,130,233,1,1,'281',34661,0,-119.767,1095.24,62.9984,4.71239,300,0,0,33536),
(146943019,45762,0,130,233,1,1,'281',34659,0,-100.231,1097.76,65.0373,4.71239,300,0,0,33536),
(146943020,45762,0,130,233,1,1,'281',34660,0,-154.193,1101.18,58.4118,4.71239,300,0,0,33536),
(146943021,45762,0,130,233,1,1,'281',34662,0,-108.668,1094.88,64.0279,4.71239,300,0,0,33536),
(146943022,45762,0,130,233,1,1,'281',34662,0,-111.16,1098.37,63.7984,4.71239,300,0,0,33536),
(146943023,45762,0,130,233,1,1,'281',34660,0,-134.701,1100.28,63.8486,4.71239,300,0,0,33536),
(146943024,45762,0,130,233,1,1,'281',34662,0,-103.238,1101.77,64.7629,4.71239,300,0,0,33536),
(146943025,45762,0,130,233,1,1,'281',34660,0,-142.085,1096.11,64.1857,4.71239,300,0,0,33536),
(146943026,45762,0,130,233,1,1,'281',34662,0,-150.767,1099.95,60.5121,4.71239,300,0,0,33536),
(146943027,45762,0,130,233,1,1,'281',34659,0,-132.174,1095.79,64.146,4.71239,300,0,0,33536),
(146943028,45762,0,130,233,1,1,'281',34662,0,-113.747,1101.58,63.6394,4.71239,300,0,0,33536),
(146943029,45762,0,130,233,1,1,'281',34662,0,-148.05,1101.93,61.8673,4.71239,300,0,0,33536),
(146943030,45762,0,130,233,1,1,'281',34661,0,-145.243,1099.93,63.1503,4.72984,300,0,0,33536),
(146943031,45762,0,130,233,1,1,'281',34662,0,-125.035,1095.4,63.829,4.71239,300,0,0,33536),
(146943032,45762,0,130,233,1,1,'281',34661,0,-132.47,1102.36,63.5818,4.71239,300,0,0,33536),
(146943033,45763,0,130,233,1,1,'281',34663,0,-94.7986,1109.39,65.1611,4.72984,300,0,0,33536),
(146943034,45763,0,130,233,1,1,'281',34663,0,-121.3,1111.29,63.5461,4.72984,300,0,0,33536),
(146943035,45763,0,130,233,1,1,'281',34663,0,-133.694,1109.81,63.1457,4.72984,300,0,0,33536),
(146943036,45763,0,130,233,1,1,'281',34663,0,-106.865,1111.84,64.6398,4.72984,300,0,0,33536),
(146943037,45764,0,130,233,1,1,'281',17188,0,-135.483,1078.66,82.4492,0,180,0,0,33587968),
(146943038,45775,0,130,233,1,1,'279',33997,0,-137.359,1089.71,69.8305,4.69494,300,0,0,33536),
(146943039,45777,0,130,233,1,1,'279',34380,0,-140.46,1100.1,63.9643,4.71239,300,3,1,33536),
(146943040,45777,0,130,233,1,1,'279',34381,0,-137.67,1102.27,63.82,4.71239,300,3,1,33536),
(146943041,45777,0,130,233,1,1,'279',34380,0,-137.293,1096.26,64.3636,4.71239,300,3,1,33536),
(146943042,45777,0,130,233,1,1,'279',34378,0,-125.837,1101.43,63.4276,4.71239,300,3,1,33536),
(146943043,45777,0,130,233,1,1,'279',34378,0,-132.174,1095.79,64.146,4.71239,300,3,1,33536),
(146943044,45777,0,130,233,1,1,'279',34379,0,-103.378,1094.79,64.7419,4.71239,300,3,1,33536),
(146943045,45777,0,130,233,1,1,'279',34381,0,-125.035,1095.4,63.829,4.71239,300,3,1,33536),
(146943046,45777,0,130,233,1,1,'279',34381,0,-120.214,1101.58,63.0665,4.71239,300,3,1,33536),
(146943047,45777,0,130,233,1,1,'279',34379,0,-148.102,1095.4,62.177,4.71239,300,3,1,33536),
(146943048,45777,0,130,233,1,1,'279',34378,0,-108.314,1101.57,64.2637,4.71239,300,3,1,33536),
(146943049,45777,0,130,233,1,1,'279',34379,0,-113.747,1101.58,63.6394,4.71239,300,3,1,33536),
(146943050,45777,0,130,233,1,1,'279',34378,0,-134.701,1100.28,63.8486,4.71239,300,3,1,33536),
(146943051,45777,0,130,233,1,1,'279',34381,0,-132.47,1102.36,63.5818,4.71239,300,3,1,33536),
(146943052,45777,0,130,233,1,1,'279',34381,0,-119.767,1095.24,62.9984,4.71239,300,3,1,33536),
(146943053,45777,0,130,233,1,1,'279',34380,0,-142.962,1102.08,63.5287,4.71239,300,3,1,33536),
(146943054,45777,0,130,233,1,1,'279',34380,0,-145.243,1099.93,63.1503,4.72984,300,3,1,33536),
(146943055,45777,0,130,233,1,1,'279',34379,0,-116.637,1098.38,63.144,4.71239,300,3,1,33536),
(146943056,45777,0,130,233,1,1,'279',34381,0,-154.193,1101.18,58.4118,4.71239,300,3,1,33536),
(146943057,45777,0,130,233,1,1,'279',34381,0,-153.005,1094.52,59.3587,4.71239,300,3,1,33536),
(146943058,45777,0,130,233,1,1,'279',34381,0,-150.767,1099.95,60.5121,4.71239,300,3,1,33536),
(146943059,45777,0,130,233,1,1,'279',34381,0,-148.05,1101.93,61.8673,4.71239,300,3,1,33536),
(146943060,45777,0,130,233,1,1,'279',34380,0,-103.238,1101.77,64.7629,4.71239,300,3,1,33536),
(146943061,45777,0,130,233,1,1,'279',34378,0,-114.083,1095.18,63.31,4.71239,300,3,1,33536),
(146943062,45777,0,130,233,1,1,'279',34380,0,-106.326,1098.03,64.406,4.71239,300,3,1,33536),
(146943063,45777,0,130,233,1,1,'279',34378,0,-111.16,1098.37,63.7984,4.71239,300,3,1,33536),
(146943064,45777,0,130,233,1,1,'279',34381,0,-108.668,1094.88,64.0279,4.71239,300,3,1,33536),
(146943065,45777,0,130,233,1,1,'279',34381,0,-142.085,1096.11,64.1857,4.71239,300,3,1,33536),
(146943066,45777,0,130,233,1,1,'279',34381,0,-122.595,1098.76,63.1136,4.71239,300,3,1,33536),
(146943067,45777,0,130,233,1,1,'279',34379,0,-100.231,1097.76,65.0373,4.71239,300,3,1,33536),
(146943068,45778,0,130,233,1,1,'279',23884,0,-94.7986,1109.39,65.1611,4.72984,300,0,0,33536),
(146943069,45778,0,130,233,1,1,'279',23884,0,-133.694,1109.81,63.1457,4.72984,300,0,0,33536),
(146943070,45778,0,130,233,1,1,'279',23884,0,-150.648,1110.01,60.5873,4.72984,300,0,0,33536),
(146943071,45778,0,130,233,1,1,'279',23884,0,-107.349,1111.78,64.618,4.72984,300,0,0,33536),
(146943072,45778,0,130,233,1,1,'279',23884,0,-121.3,1111.29,63.5461,4.72984,300,0,0,33536),
(146943073,45778,0,130,233,1,1,'279',23884,0,-163.708,1110.66,56.0246,4.72984,300,0,0,33536),
(146943074,45781,0,130,233,1,1,'279',3559,0,-147.339,1047.57,69.4433,0,300,0,0,0),
(146943075,45781,0,130,233,1,1,'279',3559,0,-135.672,1046.14,68.4204,0,300,0,0,0),
(146943076,45781,0,130,233,1,1,'279',3559,0,-118.328,1051.11,67.0916,2.53073,300,0,0,0),
(146943077,45781,0,130,233,1,1,'279',3559,0,-108.974,1067.38,65.0708,2.32129,300,0,0,0),
(146943078,45781,0,130,233,1,1,'279',3559,0,-150.668,1018.54,66.0787,1.8675,300,0,0,0),
(146943079,45781,0,130,233,1,1,'279',3559,0,-164.517,1041.3,66.6472,0.314159,300,0,0,0),
(146943080,45781,0,130,233,1,1,'279',3559,0,-135.736,1012.71,68.1215,1.0821,300,0,0,0),
(146943081,45781,0,130,233,1,1,'279',3559,0,-107.273,1012.91,65.9512,2.30383,300,0,0,0),
(146943082,45781,0,130,233,1,1,'279',3559,0,-133.481,1032.14,68.5902,2.37365,300,0,0,0),
(146943083,45781,0,130,233,1,1,'279',3559,0,-156.229,1028.33,65.7669,0.488692,300,0,0,0),
(146943084,45781,0,130,233,1,1,'279',3559,0,-113.255,1042.53,66.7658,2.9147,300,0,0,0),
(146943085,45781,0,130,233,1,1,'279',3559,0,-90.9983,1045.96,66.2845,2.68781,300,0,0,0),
(146943086,45781,0,130,233,1,1,'279',3559,0,-118.356,1033.72,67.0112,1.85005,300,0,0,0),
(146943087,45781,0,130,233,1,1,'279',3559,0,-100.063,1056.12,65.3138,4.2586,300,0,0,0),
(146943088,45781,0,130,233,1,1,'279',3559,0,-127.052,1017.18,68.2931,2.11185,300,0,0,0),
(146943089,45781,0,130,233,1,1,'279',3559,0,-150.573,1062.48,68.766,0,300,0,0,0),
(146943090,45781,0,130,233,1,1,'279',3559,0,-109.094,1025.23,65.65,2.9147,300,0,0,0),
(146943091,45802,0,130,233,1,1,'190',33997,0,-133.295,1068.49,69.3563,1.55334,300,0,0,33536),
(146943092,45803,0,130,233,1,1,'190',34678,0,-136.113,1067.97,66.3392,1.71042,300,0,0,33536);

-- Their looks: the val'kyr hover (anim tier 2 as MoP's template addons, and no gravity), the Vanguards and
-- catapults stand ready (emote 375), the magi lie dead (Permanent Feign Death 29266); weapons sheathed as on mop_world
DELETE FROM `creature_template_addon` WHERE `entry` IN (45761,45762,45763,45764,45775,45777,45778,45781,45802,45803);
INSERT INTO `creature_template_addon` (`entry`,`path_id`,`mount`,`bytes1`,`bytes2`,`emote`,`auras`) VALUES
(45761,0,0,33554432,1,0,''),
(45762,0,0,0,1,375,''),
(45763,0,0,0,1,0,''),
(45764,0,0,0,1,0,''),
(45775,0,0,33554432,1,0,''),
(45777,0,0,0,1,375,''),
(45778,0,0,0,1,375,''),
(45781,0,0,0,1,0,'29266'),
(45802,0,0,33554432,1,0,''),
(45803,0,0,0,1,0,'');
-- the Archmage Target hangs in the air in front of Ataeric (z 82) like the val'kyr (ours)
DELETE FROM `creature_template_movement` WHERE `CreatureId` IN (45761,45764,45775,45802);
INSERT INTO `creature_template_movement` (`CreatureId`,`Ground`,`Swim`,`Flight`,`Rooted`,`Random`,`InteractionPauseTimer`) VALUES
(45761,0,0,1,0,0,NULL),
(45764,0,0,1,0,0,NULL),
(45775,0,0,1,0,0,NULL),
(45802,0,0,1,0,0,NULL);
-- Legion's templates have level 1 for these actors, which it never spawned: mop_world's levels
UPDATE `creature_template` SET `minlevel`=18,`maxlevel`=18 WHERE `entry` IN (45762,45764,45777);
UPDATE `creature_template` SET `minlevel`=25,`maxlevel`=25 WHERE `entry` IN (45763,45778);
UPDATE `creature_template` SET `minlevel`=15,`maxlevel`=15 WHERE `entry`=45802;
UPDATE `creature_template` SET `minlevel`=19,`maxlevel`=19 WHERE `entry`=45803;

-- The Ambermill Dimensional Portal (menu 45752, Legion's): the sniffed greeting, the option's broadcast text, and the
-- option only for Chapter II or Chapter III in progress
DELETE FROM `gossip_menu` WHERE `MenuID`=45752 AND `TextID`=16893;
INSERT INTO `gossip_menu` (`MenuID`,`TextID`) VALUES (45752,16893);
UPDATE `gossip_menu_option` SET `OptionText`='<Use the Ambermill Dimensional Portal.>',`OptionBroadcastTextID`=45818 WHERE `MenuID`=45752 AND `OptionID`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=45752 AND `SourceEntry`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(15,45752,0,0,0,9,0,27513,0,0,0,0,'','Ambermill Dimensional Portal: Transdimensional Warfare: Chapter II in progress'),
(15,45752,0,0,1,9,0,27518,0,0,0,0,'','Ambermill Dimensional Portal: or Chapter III in progress');
