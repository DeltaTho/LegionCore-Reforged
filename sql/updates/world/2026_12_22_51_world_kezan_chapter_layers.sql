-- Kezan chapter layers on the phase model of 2026_12_22_50 (needs it): Legion's single mask-8 layer (retail 381-384) split
-- into 381/382 (bit 64), 383 heist (bit 16) and 384 after the heist (bit 32), plus the chapter-1 spawns of other chapters.
-- Scope KP; every guid below is a Legion spawn read on world_legion (entry and old mask guarded in each statement).
-- Retail per entry: TDB 12.1 = TDB 4.4.2 Kezan PhaseIds (dossier section 4). Ours: 381/382 presence where retail did not
-- sniff the area (379-382 were sniffed only at KTC HQ); Legion's own positions are kept (largely a 7.x sniff, not TDB's).
--
-- 383 only (retail), shown in 381-384 today -> 16: Hired Looters 35234 (99 mask 8 + 3 mask 4 outside the pirate fight:
-- retail 380 has none), Rebellious Trolls 35294 (43), Villa Mooks 35609 (7; the six on TDB spots that wander 10 yd in
-- both TDBs wander here too, L16), Brute Enforcers 35304 at the mine (3).
UPDATE `creature` SET `phaseMask`=16 WHERE `map`=648 AND `id`=35234 AND `phaseMask` IN (4,8) AND `guid` IN (190272,190273,190274,190275,190276,190277,190278,190279,190280,190281,190282,190283,190284,190285,190286,190287,190288,190289,190290,190291,190292,190293,190294,190295,190296,190297,190298,190299,190300,190301,190302,190303,190304,190305,190306,190307,190308,190309,190310,190311,190312,190313,190314,190315,190316,190317,190318,190319,190320,190321,190322,190323,190324,190325,190326,190327,190328,190329,190330,190331,190332,190333,190334,190335,190336,190337,190338,190339,190340,190341,190342,190343,190344,190345,190346,190347,190348,190349,190350,190351,190352,190353,190354,190355,190356,190357,190358,190359,190360,190361,190362,190363,190364,190365,190366,190367,190368,190369,190370,190371,190372,190373);
UPDATE `creature` SET `phaseMask`=16 WHERE `map`=648 AND `id`=35294 AND `phaseMask`=8 AND `guid` IN (189865,189866,189867,189868,189869,189870,189871,189872,189873,189874,189875,189876,189877,189878,189879,189880,189881,189882,189883,189884,189885,189886,189887,189888,189889,189890,189891,189892,189893,189894,189895,189896,189897,189898,189899,189900,189901,189902,189903,189904,189910,189911,189912);
UPDATE `creature` SET `phaseMask`=16 WHERE `map`=648 AND `id`=35609 AND `phaseMask`=8 AND `guid` IN (189844,189858,189860,189861,189862,189863,189864);
UPDATE `creature` SET `MovementType`=1, `spawndist`=10 WHERE `map`=648 AND `id`=35609 AND `MovementType`=0 AND `guid` IN (189858,189860,189861,189862,189863,189864);
UPDATE `creature` SET `phaseMask`=16 WHERE `map`=648 AND `id`=35304 AND `phaseMask`=8 AND `guid` IN (189907,189908,189909);

-- 384 only (retail), shown in 381-384 today -> 32: Villa Mooks 37683 at the yacht dock (14), Claims Adjuster 37602 (447 ender:
-- 447 is taken in 384, see the 447-taken arm of bit 32), Trade Prince Gallywix at the dock 189977 (Life Savings ender).
UPDATE `creature` SET `phaseMask`=32 WHERE `map`=648 AND `id`=37683 AND `phaseMask`=8 AND `guid` IN (189845,189846,189847,189848,189849,189850,189851,189852,189853,189854,189855,189856,189857,189859);
UPDATE `creature` SET `phaseMask`=32 WHERE `map`=648 AND `id`=37602 AND `phaseMask`=8 AND `guid`=189979;
UPDATE `creature` SET `phaseMask`=32 WHERE `map`=648 AND `id`=35222 AND `phaseMask`=8 AND `guid`=189977;
-- Gallywix at KTC HQ 189842 (ender of The Uninvited Guest, giver of A Bazillion Macaroons): 4|8 -> 4|64 (the party
-- chapters; retail 383 has him at the villa, 384 at the dock).
UPDATE `creature` SET `phaseMask`=68 WHERE `map`=648 AND `id`=35222 AND `phaseMask`=12 AND `guid`=189842;

-- Retail 378 (and 379-382 where sniffed), absent from 383/384 (zone-wide sniffs), shown in every chapter today: 15 -> 71
-- (1|2|4|64): Kezan Socialites 48949/48961/48962 at the villa (retail 383 has 1+1), Troll Slaves 35239 (retail 383/384 mine:
-- rebels, no slaves), Goblin Supermodels 37056/37057 (retail 383 copies lie burning, 70112: not built). Sister Goldskimmer
-- 34692 7 -> 71 (retail 380-382 too). Supermodel 189401 (mask 1) joins its two neighbours; 189402 stands on the retail
-- 37054 spot (TDB 251790/253059, 1 yd) and is 37054 there (same SmartAI, its own display 30496).
UPDATE `creature` SET `phaseMask`=71 WHERE `map`=648 AND `id` IN (48949,48961,48962) AND `phaseMask`=15 AND `guid` IN (189403,189404,189405,189426,189427,189428,189429,189452,189462,189463,189467,189482,189483,189484,189514,189515,189525,189526,189527,189528,189529,189563,189564,189587,189612,189613,189618,189619,189621,189622,189623,189624,189625);
UPDATE `creature` SET `phaseMask`=71 WHERE `map`=648 AND `id`=35239 AND `phaseMask`=15 AND `guid` IN (189455,189486,189487,189488,189535,189536,189537,189538,189539,189540,189541,189542,189543,189544,189545,189547,189550,189556);
UPDATE `creature` SET `phaseMask`=71 WHERE `map`=648 AND `id`=34692 AND `phaseMask`=7;
UPDATE `creature` SET `phaseMask`=71 WHERE `map`=648 AND `id` IN (37056,37057) AND `phaseMask` IN (1,15) AND `guid` IN (189399,189400,189401,189402);
UPDATE `creature` SET `id`=37054 WHERE `guid`=189402 AND `id`=37057;

-- Retail 379 (the party), mask 1 today (seen in chapter 1, hidden during the party): Kezan Partygoers 35185 / 35201 at KTC HQ,
-- each within 0.2-6.4 yd of a retail 379 spot -> 2. Pirate Party Crashers 35200 at mask 2 (shown at the party before the
-- pirates come; retail 379 has none) -> 4 with the other 70 of 14115.
UPDATE `creature` SET `phaseMask`=2 WHERE `map`=648 AND `id` IN (35185,35201) AND `phaseMask`=1 AND `guid` IN (189811,189812,189813,189814,189815,189816,189817,189818,189819,189820,189821,189822,189823,189824,189825,189826,189827,189828);
UPDATE `creature` SET `phaseMask`=4 WHERE `map`=648 AND `id`=35200 AND `phaseMask`=2 AND `guid` IN (190862,190870,190871,190872,190873,190874,190875,190876,190878);

-- Rebellious Trolls 35294 at mask 1 (12, guids 190413-190424): hostile (faction 14) among the Defiant Trolls of Good Help is
-- Hard to Find in chapter 1, where both TDBs have none; each stands 1-12 yd from one of Legion's 43 heist trolls. Removed.
-- No creature_addon, formation, SmartAI (guid), pool or linked_respawn row names them (checked).
DELETE FROM `creature` WHERE `map`=648 AND `id`=35294 AND `phaseMask`=1 AND `guid` IN (190413,190414,190415,190416,190417,190418,190419,190420,190421,190422,190423,190424);

-- Retail 384: the rebellion is over, 18 Rebellious Trolls lie dead in the mine (TDB 12.1 = 4.4.2 guids 253299 253300 253302 253304 253306 253307 253308 253309 253311 253312 253313 253314 253315 253317 253318 253321 253325 253326, aura 29266
-- Permanent Feign Death: dummy + stun). Added at bit 32 with IMMUNE_TO_PC|IMMUNE_TO_NPC on the spawn (template 32768 | 768):
-- faction 14 corpses that cannot be attacked or pull. Respawn 300 as Legion's living trolls.
DELETE FROM `creature_addon` WHERE `guid` BETWEEN 146993001 AND 146993018;
DELETE FROM `creature` WHERE `guid` BETWEEN 146993001 AND 146993018;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseMask`,`PhaseId`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`spawndist`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`,`npcflag`,`npcflag2`,`unit_flags`,`dynamicflags`,`AiID`,`MovementID`,`MeleeID`,`isActive`,`skipClone`,`personal_size`,`isTeemingSpawn`,`unit_flags3`) VALUES
(146993001,35294,648,4737,4765,1,32,'',0,0,-8472.53,1236.77,52.6314,2.09439,300,0,0,86,0,0,0,0,33536,0,0,0,0,0,0,0,0,0),
(146993002,35294,648,4737,4765,1,32,'',0,0,-8447.2,1246.74,57.8442,0.593412,300,0,0,86,0,0,0,0,33536,0,0,0,0,0,0,0,0,0),
(146993003,35294,648,4737,4765,1,32,'',0,0,-8433.86,1216.28,45.3094,5.37561,300,0,0,86,0,0,0,0,33536,0,0,0,0,0,0,0,0,0),
(146993004,35294,648,4737,4765,1,32,'',0,0,-8490.6,1171.18,42.0169,2.40855,300,0,0,86,0,0,0,0,33536,0,0,0,0,0,0,0,0,0),
(146993005,35294,648,4737,4765,1,32,'',0,0,-8537.51,1259.68,53.5423,1.23918,300,0,0,86,0,0,0,0,33536,0,0,0,0,0,0,0,0,0),
(146993006,35294,648,4737,4765,1,32,'',0,0,-8511.13,1241.12,54.9388,0.977384,300,0,0,86,0,0,0,0,33536,0,0,0,0,0,0,0,0,0),
(146993007,35294,648,4737,4765,1,32,'',0,0,-8516.52,1199.8,50.9217,4.18879,300,0,0,86,0,0,0,0,33536,0,0,0,0,0,0,0,0,0),
(146993008,35294,648,4737,4765,1,32,'',0,0,-8434.15,1151.52,44.0519,3.735,300,0,0,86,0,0,0,0,33536,0,0,0,0,0,0,0,0,0),
(146993009,35294,648,4737,4765,1,32,'',0,0,-8484.36,1200.91,41.9501,3.38594,300,0,0,86,0,0,0,0,33536,0,0,0,0,0,0,0,0,0),
(146993010,35294,648,4737,4765,1,32,'',0,0,-8449.68,1194.71,41.0818,2.6529,300,0,0,86,0,0,0,0,33536,0,0,0,0,0,0,0,0,0),
(146993011,35294,648,4737,4765,1,32,'',0,0,-8423.35,1174.99,41.019,5.51524,300,0,0,86,0,0,0,0,33536,0,0,0,0,0,0,0,0,0),
(146993012,35294,648,4737,4765,1,32,'',0,0,-8406.77,1157.76,39.3967,0.541052,300,0,0,86,0,0,0,0,33536,0,0,0,0,0,0,0,0,0),
(146993013,35294,648,4737,4765,1,32,'',0,0,-8468.97,1159.98,40.7717,1.0472,300,0,0,86,0,0,0,0,33536,0,0,0,0,0,0,0,0,0),
(146993014,35294,648,4737,4766,1,32,'',0,0,-8505.79,1151.67,54.2978,3.12414,300,0,0,86,0,0,0,0,33536,0,0,0,0,0,0,0,0,0),
(146993015,35294,648,4737,4766,1,32,'',0,0,-8561.19,1279,46.829,5.42797,300,0,0,86,0,0,0,0,33536,0,0,0,0,0,0,0,0,0),
(146993016,35294,648,4737,4766,1,32,'',0,0,-8598.1,1234.13,46.6273,0.785398,300,0,0,86,0,0,0,0,33536,0,0,0,0,0,0,0,0,0),
(146993017,35294,648,4737,4766,1,32,'',0,0,-8584.13,1264.43,45.3696,4.7822,300,0,0,86,0,0,0,0,33536,0,0,0,0,0,0,0,0,0),
(146993018,35294,648,4737,4766,1,32,'',0,0,-8599.46,1292.04,42.1303,5.11381,300,0,0,86,0,0,0,0,33536,0,0,0,0,0,0,0,0,0);
INSERT INTO `creature_addon` (`guid`,`path_id`,`mount`,`bytes1`,`bytes2`,`emote`,`auras`) VALUES
(146993001,0,0,0,1,0,'29266'),
(146993002,0,0,0,1,0,'29266'),
(146993003,0,0,0,1,0,'29266'),
(146993004,0,0,0,1,0,'29266'),
(146993005,0,0,0,1,0,'29266'),
(146993006,0,0,0,1,0,'29266'),
(146993007,0,0,0,1,0,'29266'),
(146993008,0,0,0,1,0,'29266'),
(146993009,0,0,0,1,0,'29266'),
(146993010,0,0,0,1,0,'29266'),
(146993011,0,0,0,1,0,'29266'),
(146993012,0,0,0,1,0,'29266'),
(146993013,0,0,0,1,0,'29266'),
(146993014,0,0,0,1,0,'29266'),
(146993015,0,0,0,1,0,'29266'),
(146993016,0,0,0,1,0,'29266'),
(146993017,0,0,0,1,0,'29266'),
(146993018,0,0,0,1,0,'29266');

-- Objects. The lootable villa decor of Waltz Right In (Maldy's Falcon 195515, The Goblin Lisa 195516, The Ultimate Bomb 195518)
-- is retail 383 -> 16. The decorative Gasbot Control Panel 202850 (retail 382) stood 3 yd from the usable one (201736) through
-- 447 -> 512 (382 alone). Purple Firework Rockets 181886 x5 at KTC HQ are retail 384 (after 447), mask 1 today -> 32.
UPDATE `gameobject` SET `phaseMask`=16 WHERE `map`=648 AND `id` IN (195515,195516,195518) AND `phaseMask`=8 AND `guid` IN (63309,63310,63311);
UPDATE `gameobject` SET `phaseMask`=512 WHERE `map`=648 AND `id`=202850 AND `phaseMask`=8 AND `guid`=63315;
UPDATE `gameobject` SET `phaseMask`=32 WHERE `map`=648 AND `id`=181886 AND `phaseMask`=1 AND `guid` BETWEEN 66207 AND 66211;
-- The five rockets are also Midsummer-only in Legion (game_event_gameobject event 1); TDB 12.1 has them in 384 with no event
-- link, so the link goes (exactly these five rows) and they show after the heist all year.
DELETE FROM `game_event_gameobject` WHERE `eventEntry`=1 AND `guid` IN (66207,66208,66209,66210,66211);

-- KB3 H-2 / H-4. The usable Gasbot Control Panel 201736 is retail 384 -> 32 (shown from 14116 today). The 447 goobers
-- (Leaky Stove 201733, Flammable Bed 201734, Defective Generator 201735) stand in retail 378 and are used in 384 -> 1|32 = 33.
-- Kaja'mite Deposits 195488 (Liberate the Kaja'mite, 30 Legion vs 17 TDB, Legion's count kept) are retail 383 -> 16.
-- Rebellious Trolls: 8 of retail 383's 23 wander 10 yd; the Legion heist troll nearest each wandering TDB spot wanders 10 yd
-- (Legion's spots are another sniff: 252834->189904 252845->189895 252846->189903 252850->189896 252852->189897 252859->189898 252860->189899 252867->189900).
UPDATE `gameobject` SET `phaseMask`=32 WHERE `map`=648 AND `id`=201736 AND `phaseMask`=8;
UPDATE `gameobject` SET `phaseMask`=33 WHERE `map`=648 AND `id` IN (201733,201734,201735) AND `phaseMask` IN (8,9);
UPDATE `gameobject` SET `phaseMask`=16 WHERE `map`=648 AND `id`=195488 AND `phaseMask`=15;
-- KB2 H-2 / H-3. First Bank of Kezan Vault doors 195449 x4 are retail 383 (The Great Bank Heist) -> 16. Candy Cane 35053 and
-- Chip Endale 35054 at KTC HQ (mask 7) -> 7|64 = 71, so KB2's "need to talk" greeting can be seen in 381/382. Ours: retail has
-- no pair in 381, and its 382 pair (TDB 252783 / 252798) stands ~50 yd away at -8377,1334; Legion's chapter-1 spot is kept.
-- Their yacht copies (384) are in 54.
UPDATE `gameobject` SET `phaseMask`=16 WHERE `map`=648 AND `id`=195449 AND `phaseMask`=15;
UPDATE `creature` SET `phaseMask`=71 WHERE `map`=648 AND `zoneId`=4737 AND `id` IN (35053,35054) AND `phaseMask`=7;
UPDATE `creature` SET `MovementType`=1, `spawndist`=10 WHERE `map`=648 AND `id`=35294 AND `MovementType`=0 AND `guid` IN (189904,189895,189903,189896,189897,189898,189899,189900);
