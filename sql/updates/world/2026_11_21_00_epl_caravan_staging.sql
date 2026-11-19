-- Eastern Plaguelands, Fiona's Caravan: who stands where in which quest state (the zone's staging; scope A of the Legion port).
-- Before: no spell_area gave any detection for the party, so the sniffed invisible spawns (the five caravan markers 45423,
-- Rimblat 80852, Beezil 84020, UWOW's stop-1 Gidwin and Tarenar with 65050) were never seen, the visible ones (Fiona at
-- stops 1 and 2, Tarenar at three places, the cocooned Gidwin 45428) were seen all at once, and from stop 3 on Fiona, the
-- wagon, Argus, Tarenar 45729 and the statue Gidwin did not exist: Boys Will Be Boys 27455, Northdale 27466 and every later
-- quest given or taken by the party could not be done.
-- Now (MoP's user-tested final state, built on retail's own mechanism: Generic Quest Invisibility N on each copy, the matching
-- See Quest Invis N given to the player by spell_area): in every quest state one copy of each party member is visible.
-- Windows, types and sources: internal notes A-caravan.md section 3. Statuses 1 none, 2 complete,
-- 8 incomplete, 64 rewarded; quest_end_status lists the states that still allow the aura (TC convention, port-traps 3b).
-- Stop 1 keeps Legion's wagon 388123 and horses 146733200/201; stops 2-6 get the same layout (harness model, wagon, horses as
-- plain spawns, horses at the offsets of Legion's own 45416 accessory rows). The five sniffed markers 45423 keep their
-- template aura 49414 and now show with their stop.

-- Reused Legion spawns: auras (a guid addon row replaces the template addon; Rimblat 339563 and Beezil 339554 keep theirs).
DELETE FROM `creature_addon` WHERE `guid` IN (388123,146733200,146733201,125444,146733775,126379,125763,146733494,260810,239850,146733493,239851,369622);
INSERT INTO `creature_addon` (`guid`,`path_id`,`mount`,`bytes1`,`bytes2`,`emote`,`auras`) VALUES
(388123,0,0,0,1,0,'49414'),
(146733200,0,0,0,1,0,'49414'),
(146733201,0,0,0,1,0,'49414'),
(125444,0,0,0,1,0,'49414'),
(146733775,0,0,0,1,0,'49414'),
(126379,0,0,0,1,0,'49414'),
(125763,0,0,65536,1,0,'49415'),
(146733494,0,0,65536,1,0,'82343'),
(260810,0,0,0,1,10,'60921'),
(239850,0,0,65536,1,0,'49414 79976'),
(146733493,0,0,65536,1,0,'80797 79976'),
(239851,0,0,65536,1,0,'49414 79976'),
(369622,0,0,0,1,0,'80852');
--   388123 (45400, area 2619, 49414): wagon (gossip, buffs, rides), stop 1 (Legion spawn)
--   146733200 (45433, area 2619, 49414): Preston, stop 1 (Legion spawn)
--   146733201 (45434, area 2619, 49414): Argyle, stop 1 (Legion spawn)
--   125444 (45417, area 2619, 49414): Fiona, stop 1 (Legion spawn = TDB)
--   146733775 (45417, area 2263, 49414): Fiona, stop 2 (Legion spawn, 3 yd from MoP 401102)
--   126379 (45451, area 2263, 49414): Argus, stop 2 tower top (Legion spawn = TDB)
--   125763 (45428, area 2619, 49415): Gidwin cocooned, north of the river (Legion spawn = TDB)
--   146733494 (45431, area 2619, 82343): Gidwin at the stop-1 wagon (Legion spawn, was 65050)
--   260810 (45730, area 2277, 60921): Gidwin dancing on the slaughterhouse table (Legion spawn = TDB 85649 spot; emote 10 as MoP 3129402, "dancing on the table")
--   239850 (45429, area 5446, 49414 79976): Tarenar, Marris Stead (Legion spawn = TDB)
--   146733493 (45429, area 2619, 80797 79976): Tarenar at the stop-1 wagon (Legion spawn, was 65050)
--   239851 (45429, area 2263, 49414 79976): Tarenar, Crown Guard (Legion spawn, kept where Legion has him)
--   369622 (45574, area 5448, 80852): Vex'tul at his own spot, Light's Shield (Legion spawn, on the pin)
-- UWOW's hidden stop-1 Tarenar (made for its ride, not a sniff) onto a quest_poi_points vertex of 27525 in TDB 12.1 (build
-- 26124; G-finale.md row 145), Thondroril 1915,-2649, 8 yd from the camp: height interpolated along the slope between Fiona
-- 125444 (60.7) and the wagon 388123 / its old spot (59.7 / 61.55): 60.45 (Legion corrects a spawn's height only for dead
-- flying creatures). The Crown Guard Tarenar 239851 keeps Legion's spot (a POI vertex is no spawn record, and neither TDB has
-- a Tarenar there).
UPDATE `creature` SET `position_x`=1915.0, `position_y`=-2649.0, `position_z`=60.45, `orientation`=1.11 WHERE `guid`=146733493;

-- New copies, guids 146964000-146964046.
DELETE FROM `creature_addon` WHERE `guid` BETWEEN 146964000 AND 146964046;
DELETE FROM `creature` WHERE `guid` BETWEEN 146964000 AND 146964046;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseMask`,`PhaseId`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`spawndist`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`,`npcflag`,`npcflag2`,`unit_flags`,`dynamicflags`) VALUES
(146964000,45416,0,139,2619,1,1,'',0,0,1915.03,-2641.71,59.72,5.86,300,0,0,0,0,0,0,0,0,0),
(146964001,45416,0,139,2263,1,1,'',0,0,1841.75,-3698.24,158.67,0.46,300,0,0,0,0,0,0,0,0,0),
(146964002,45400,0,139,2263,1,1,'',0,0,1841.75,-3698.24,158.66,0.46,300,0,0,0,0,0,0,0,0,0),
(146964003,45433,0,139,2263,1,1,'',0,0,1845.22,-3697.4,158.67,0.46,300,0,0,0,0,0,0,0,0,0),
(146964004,45434,0,139,2263,1,1,'',0,0,1844.51,-3695.99,158.67,0.46,300,0,0,0,0,0,0,0,0,0),
(146964005,45416,0,139,5448,1,1,'',0,0,2277.61,-4428.48,111.73,2.28,300,0,0,0,0,0,0,0,0,0),
(146964006,45400,0,139,5448,1,1,'',0,0,2277.61,-4428.48,111.72,2.28,300,0,0,0,0,0,0,0,0,0),
(146964007,45433,0,139,5448,1,1,'',0,0,2275.94,-4425.33,111.73,2.28,300,0,0,0,0,0,0,0,0,0),
(146964008,45434,0,139,5448,1,1,'',0,0,2274.75,-4426.36,111.73,2.28,300,0,0,0,0,0,0,0,0,0),
(146964009,45416,0,139,2271,1,1,'',0,0,2556.2,-4768.71,106.08,2.25,300,0,0,0,0,0,0,0,0,0),
(146964010,45400,0,139,2271,1,1,'',0,0,2556.2,-4768.71,106.07,2.25,300,0,0,0,0,0,0,0,0,0),
(146964011,45433,0,139,2271,1,1,'',0,0,2554.63,-4765.51,106.08,2.25,300,0,0,0,0,0,0,0,0,0),
(146964012,45434,0,139,2271,1,1,'',0,0,2553.4,-4766.5,106.08,2.25,300,0,0,0,0,0,0,0,0,0),
(146964013,45416,0,139,2275,1,1,'',0,0,3163.43,-4327.63,132.83,0.0,300,0,0,0,0,0,0,0,0,0),
(146964014,45400,0,139,2275,1,1,'',0,0,3163.43,-4327.63,132.82,0.0,300,0,0,0,0,0,0,0,0,0),
(146964015,45433,0,139,2275,1,1,'',0,0,3166.91,-4328.42,132.83,0.0,300,0,0,0,0,0,0,0,0,0),
(146964016,45434,0,139,2275,1,1,'',0,0,3166.91,-4326.84,132.83,0.0,300,0,0,0,0,0,0,0,0,0),
(146964017,45416,0,139,2268,1,1,'',0,0,2303.0,-5268.0,83.05,1.6,300,0,0,0,0,0,0,0,0,0),
(146964018,45400,0,139,2268,1,1,'',0,0,2303.0,-5268.0,83.04,1.6,300,0,0,0,0,0,0,0,0,0),
(146964019,45433,0,139,2268,1,1,'',0,0,2303.69,-5264.5,83.05,1.6,300,0,0,0,0,0,0,0,0,0),
(146964020,45434,0,139,2268,1,1,'',0,0,2302.11,-5264.55,83.05,1.6,300,0,0,0,0,0,0,0,0,0),
(146964021,45417,0,139,5448,1,1,'',0,0,2277.73,-4422.13,111.74,2.76,300,0,0,0,0,0,0,0,0,0),
(146964022,45417,0,139,2271,1,1,'',0,0,2559.0,-4763.0,106.31,3.9,300,0,0,0,0,0,0,0,0,0),
(146964023,45417,0,139,2275,1,1,'',0,0,3166.0,-4322.0,132.23,3.9,300,0,0,0,0,0,0,0,0,0),
(146964024,45417,0,139,2268,1,1,'',0,0,2306.0,-5273.0,82.96,1.6,300,0,0,0,0,0,0,0,0,0),
(146964025,45451,0,139,5448,1,1,'',0,0,2266.0,-4466.0,115.14,1.3,300,0,0,0,0,0,0,0,0,0),
(146964026,45451,0,139,2271,1,1,'',0,0,2559.5,-4806.0,108.93,1.6,300,0,0,0,0,0,0,0,0,0),
(146964027,45451,0,139,2275,1,1,'',0,0,3170.0,-4336.0,133.44,2.4,300,0,0,0,0,0,0,0,0,0),
(146964028,45451,0,139,2268,1,1,'',0,0,2298.0,-5276.0,81.95,0.6,300,0,0,0,0,0,0,0,0,0),
(146964029,45451,0,139,2277,1,1,'',0,0,3011.0,-3424.0,149.81,4.0,300,0,0,0,0,0,0,0,0,0),
(146964030,45431,0,139,2619,1,1,'',0,0,2736.42,-2454.52,68.78,3.18,300,0,0,0,0,0,0,0,0,0),
(146964031,45431,0,139,2263,1,1,'',0,0,1855.71,-3694.71,158.5,6.0,300,3,0,0,0,1,0,0,0,0),
(146964032,45431,0,139,2268,1,1,'',0,0,2262.44,-5308.36,81.92,0.25,300,0,0,0,0,0,0,0,0,0),
(146964033,45730,0,139,2271,1,1,'',0,0,2564.9,-4806.0,108.93,3.1,300,3,0,0,0,1,0,0,0,0),
(146964034,45730,0,139,2268,1,1,'',0,0,2294.5,-5344.5,90.85,0.4,300,0,0,0,0,0,0,0,0,0),
(146964035,45730,0,139,2268,1,1,'',0,0,2301.97,-5260.52,82.28,0.73,300,0,0,0,0,0,0,0,0,0),
(146964036,46178,0,139,2268,1,1,'',0,0,2266.0,-5304.0,82.27,4.0,300,0,0,0,0,0,0,0,0,0),
(146964037,45729,0,139,2268,1,1,'',0,0,2297.0,-5346.5,90.85,0.4,300,0,0,0,0,0,0,0,0,0),
(146964038,45729,0,139,2271,1,1,'',0,0,2543.3,-4777.6,106.79,0.6,300,0,0,0,0,0,0,0,0,0),
(146964039,45729,0,139,2275,1,1,'',0,0,3158.0,-4333.0,132.89,0.8,300,0,0,0,0,0,0,0,0,0),
(146964040,45729,0,139,2277,1,1,'',0,0,3138.5,-3397.5,140.02,0.0,300,0,0,0,0,0,0,0,0,0),
(146964041,45729,0,139,2277,1,1,'',0,0,3004.5,-3437.0,149.81,0.5,300,0,0,0,0,0,0,0,0,0),
(146964042,45574,0,139,2271,1,1,'',0,0,2564.04,-4769.21,106.63,2.25,300,0,0,0,0,0,0,0,0,0),
(146964043,45574,0,139,2275,1,1,'',0,0,3172.0,-4320.0,133.48,3.6,300,0,0,0,0,0,0,0,0,0),
(146964044,16134,0,139,2271,1,1,'',0,0,2562.0,-4772.0,106.17,3.3,300,0,0,0,0,0,0,0,0,0),
(146964045,16134,0,139,2275,1,1,'',0,0,3160.0,-4320.0,131.39,5.0,300,0,0,0,0,0,0,0,0,0),
(146964046,16134,0,139,2277,1,1,'',0,0,3001.0,-3432.0,149.81,0.2,300,0,0,0,0,0,0,0,0,0);
INSERT INTO `creature_addon` (`guid`,`path_id`,`mount`,`bytes1`,`bytes2`,`emote`,`auras`) VALUES
(146964000,0,0,0,1,0,'49414'),
(146964001,0,0,0,1,0,'49414'),
(146964002,0,0,0,1,0,'49414'),
(146964003,0,0,0,1,0,'49414'),
(146964004,0,0,0,1,0,'49414'),
(146964005,0,0,0,1,0,'49414'),
(146964006,0,0,0,1,0,'49414'),
(146964007,0,0,0,1,0,'49414'),
(146964008,0,0,0,1,0,'49414'),
(146964009,0,0,0,1,0,'49414'),
(146964010,0,0,0,1,0,'49414'),
(146964011,0,0,0,1,0,'49414'),
(146964012,0,0,0,1,0,'49414'),
(146964013,0,0,0,1,0,'49414'),
(146964014,0,0,0,1,0,'49414'),
(146964015,0,0,0,1,0,'49414'),
(146964016,0,0,0,1,0,'49414'),
(146964017,0,0,0,1,0,'49414'),
(146964018,0,0,0,1,0,'49414'),
(146964019,0,0,0,1,0,'49414'),
(146964020,0,0,0,1,0,'49414'),
(146964021,0,0,0,1,0,'49414'),
(146964022,0,0,0,1,0,'49414'),
(146964023,0,0,0,1,0,'49414'),
(146964024,0,0,0,1,0,'49414'),
(146964025,0,0,0,1,0,'49414'),
(146964026,0,0,0,1,0,'49414'),
(146964027,0,0,0,1,0,'49414'),
(146964028,0,0,0,1,0,'80797'),
(146964029,0,0,0,1,0,'60921'),
(146964030,0,0,65536,1,0,'60921'),
(146964031,0,0,65536,1,0,'49414'),
(146964032,0,0,65536,1,0,'49415'),
(146964033,0,0,0,1,0,'49415'),
(146964034,0,0,0,1,0,'60921'),
(146964035,0,0,0,1,0,'82343'),
(146964036,0,0,0,1,0,'49415'),
(146964037,0,0,0,1,0,'60921'),
(146964038,0,0,0,1,0,'60921'),
(146964039,0,0,0,1,0,'49415'),
(146964040,0,0,0,1,0,'49414'),
(146964041,0,0,0,1,0,'49415'),
(146964042,0,0,0,1,0,'80797'),
(146964043,0,0,0,1,0,'80797');
--   146964000 (45416, area 2619, 49414): harness model, stop 1 Thondroril
--   146964001 (45416, area 2263, 49414): harness model, stop 2 Crown Guard
--   146964002 (45400, area 2263, 49414): wagon (gossip, buffs, rides), stop 2
--   146964003 (45433, area 2263, 49414): Preston, stop 2
--   146964004 (45434, area 2263, 49414): Argyle, stop 2
--   146964005 (45416, area 5448, 49414): harness model, stop 3 Light's Shield
--   146964006 (45400, area 5448, 49414): wagon (gossip, buffs, rides), stop 3
--   146964007 (45433, area 5448, 49414): Preston, stop 3
--   146964008 (45434, area 5448, 49414): Argyle, stop 3
--   146964009 (45416, area 2271, 49414): harness model, stop 4 Eastwall
--   146964010 (45400, area 2271, 49414): wagon (gossip, buffs, rides), stop 4
--   146964011 (45433, area 2271, 49414): Preston, stop 4
--   146964012 (45434, area 2271, 49414): Argyle, stop 4
--   146964013 (45416, area 2275, 49414): harness model, stop 5 Northpass
--   146964014 (45400, area 2275, 49414): wagon (gossip, buffs, rides), stop 5
--   146964015 (45433, area 2275, 49414): Preston, stop 5
--   146964016 (45434, area 2275, 49414): Argyle, stop 5
--   146964017 (45416, area 2268, 49414): harness model, stop 6 Light's Hope
--   146964018 (45400, area 2268, 49414): wagon (gossip, buffs, rides), stop 6
--   146964019 (45433, area 2268, 49414): Preston, stop 6
--   146964020 (45434, area 2268, 49414): Argyle, stop 6
--   146964021 (45417, area 5448, 49414): Fiona, stop 3 (MoP 401151)
--   146964022 (45417, area 2271, 49414): Fiona, stop 4 (MoP 3128003, pin)
--   146964023 (45417, area 2275, 49414): Fiona, stop 5 (MoP 3128004, pin)
--   146964024 (45417, area 2268, 49414): Fiona, stop 6 (MoP 3128005, pin)
--   146964025 (45451, area 5448, 49414): Argus, stop 3 tower ground floor (MoP 3128006)
--   146964026 (45451, area 2271, 49414): Argus, stop 4 tower ground floor (MoP 3128007)
--   146964027 (45451, area 2275, 49414): Argus, stop 5 (MoP 3128008)
--   146964028 (45451, area 2268, 80797): Argus, stop 6, once 27527 is taken (MoP 3128009)
--   146964029 (45451, area 2277, 60921): Argus, slaughterhouse (MoP 3128021)
--   146964030 (45431, area 2619, 60921): Gidwin freed, north of the river (MoP 401100)
--   146964031 (45431, area 2263, 49414): Gidwin pacing at Crown Guard (MoP 401103)
--   146964032 (45431, area 2268, 49415): Gidwin by the statue (MoP 373696)
--   146964033 (45730, area 2271, 49415): Gidwin circling in the Eastwall tower (MoP 3128014)
--   146964034 (45730, area 2268, 60921): Gidwin in the chapel (MoP 3128019 moved 8 yd clear of the class-hall Secret Door 245526)
--   146964035 (45730, area 2268, 82343): Gidwin at the Light's Hope wagon while 27527 is in the log (MoP 369661)
--   146964036 (46178, area 2268, 49415): Tarenar by the statue (MoP 3128012; entry inferred)
--   146964037 (45729, area 2268, 60921): Tarenar in the chapel (MoP 369660 spot was on the class-hall Secret Door 245526: 8 yd off it)
--   146964038 (45729, area 2271, 60921): Tarenar at Eastwall (MoP 3128013)
--   146964039 (45729, area 2275, 49415): Tarenar at Northpass (MoP 3128018)
--   146964040 (45729, area 2277, 49414): Tarenar at the Plaguewood fork (MoP 3129400)
--   146964041 (45729, area 2277, 49415): Tarenar in the slaughterhouse (MoP 3129401)
--   146964042 (45574, area 2271, 80797): Vex'tul at Eastwall (the user's .gps on MoP, 2026_11_14_98)
--   146964043 (45574, area 2275, 80797): Vex'tul at Northpass (MoP 3128020)
--   146964044 (16134, area 2271, template aura): Rimblat at Eastwall (MoP 3128016; template 80852)
--   146964045 (16134, area 2275, template aura): Rimblat at Northpass (MoP 3128017; template 80852)
--   146964046 (16134, area 2277, template aura): Rimblat in the slaughterhouse (MoP 3128022; template 80852)

-- The detections (autocast spell_area). One row per spell and area; each window is keyed on the quests whose status opens
-- and closes it (Legion's SetQuestUpdate re-checks only rows keyed on the changed quest); a row hanging on another aura uses
-- a spell no other row in its area uses (HandleAuraSpecificMods strips the row's spell when the row stops fitting).
DELETE FROM `spell_area` WHERE `spell` IN (49416,49417,60922,84909,85077,85088,85311,85339,85355,85484,85805,85808,85810,85818,95477,102594)
  AND `area` IN (139,2263,2268,2271,2275,2277,2619,2620,5446,5448);
INSERT INTO `spell_area` (`spell`,`area`,`quest_start`,`quest_end`,`aura_spell`,`racemask`,`classmask`,`gender`,`autocast`,`quest_start_status`,`quest_end_status`) VALUES
(49416,2619,0,27373,0,0,0,2,1,64,9),          -- stop 1 Thondroril (Fiona, wagon, harness, horses, marker 45423) until Onward is complete
(49416,2620,0,27373,0,0,0,2,1,64,9),          -- stop 1 seen from the west bank (Western Plaguelands; 84893's own area)
(49416,5446,0,27372,-84902,0,0,2,1,64,11),    -- Tarenar at Marris Stead until A Gift For Fiona is rewarded, not while his 27371 follower is out
(49416,2263,27373,27448,0,0,0,2,1,66,9),      -- stop 2 Crown Guard (also Tarenar, pacing Gidwin, Argus on the tower) until The Trek Continues is complete
(49416,5448,27448,27455,0,0,0,2,1,66,11),     -- stop 3 Light's Shield (also Argus) until Boys Will Be Boys is rewarded
(49416,2271,27455,27489,0,0,0,2,1,64,9),      -- stop 4 Eastwall (also Argus) until Nobody to Blame but Myself is complete
(49416,2275,27489,27526,0,0,0,2,1,66,9),      -- stop 5 Northpass (also Argus) until Gidwin's Fate Revealed is complete
(49416,2277,27524,27526,0,0,0,2,1,74,9),      -- Tarenar at the Plaguewood fork: Blind Fury taken .. 27526 complete
(49416,2268,27526,0,0,0,0,2,1,66,0),          -- stop 6 Light's Hope, for good
(49417,2619,0,27368,0,0,0,2,1,64,11),         -- Gidwin cocooned (45428) until Just Encased is rewarded
(49417,2268,27448,27463,0,0,0,2,1,66,1),      -- statue pair: 27448 complete .. A Boyhood Dream taken (their followers take over)
(49417,2275,27489,27524,0,0,0,2,1,66,1),      -- Tarenar at Northpass: 27489 complete .. Blind Fury taken
(49417,2277,27526,27527,0,0,0,2,1,66,11),     -- Tarenar in the slaughterhouse: 27526 complete .. Journey's End rewarded
(60922,2619,27368,27369,0,0,0,2,1,64,11),     -- Gidwin freed (45431) north: 27368 rewarded .. Greasing the Wheel rewarded
(60922,2271,27466,27489,-85405,0,0,2,1,74,9), -- Tarenar at Eastwall: Northdale taken .. 27489 complete, not while his 27487 follower is out
(60922,2277,27526,27527,0,0,0,2,1,66,1),      -- table Gidwin and Argus in the slaughterhouse: 27526 complete .. Journey's End taken
(60922,2268,27527,0,0,0,0,2,1,64,0),          -- chapel pair from Journey's End rewarded, for good
(85077,2268,27465,27466,-85315,0,0,2,1,64,1), -- chapel pair, first window: Noxious Glade rewarded .. Northdale taken, and only before 27489 is complete
(84909,2271,27466,27487,49416,0,0,2,1,74,1),  -- Gidwin in the Eastwall tower: Northdale taken .. Ix'lar taken, only while the caravan is at Eastwall
(85311,2619,27369,27373,0,0,0,2,1,64,9),      -- Gidwin at the stop-1 wagon: 27369 rewarded .. Onward complete
(85339,2619,27372,27373,0,0,0,2,1,64,9),      -- Tarenar at the stop-1 wagon: 27372 rewarded .. Onward complete
(85311,2268,27527,0,0,0,0,2,1,10,0),          -- Gidwin at the Light's Hope wagon while Journey's End is in the log
(85339,2268,27527,0,0,0,0,2,1,74,0),          -- Argus at stop 6 once Journey's End is taken
(85355,2268,27457,27527,0,0,0,2,1,11,1),      -- Rimblat at Light's Hope (giver of 27456/27457) until 27457 is rewarded, Journey's End not taken
(85355,2268,27527,27457,0,0,0,2,1,74,75),     -- Rimblat with the caravan at Light's Hope once Journey's End is taken (27457 in any state)
(85805,2271,27457,0,49416,0,0,2,1,64,0),      -- Rimblat at Eastwall: recruited, and the caravan is there
(85808,2275,27457,0,49416,0,0,2,1,64,0),      -- Rimblat at Northpass: recruited, and the caravan is there
(85484,2277,27457,0,60922,0,0,2,1,64,0),      -- Rimblat in the slaughterhouse: recruited, in the table Gidwin's window
(85088,5448,27432,27449,0,0,0,2,1,64,11),     -- Vex'tul at his own spot: Zaeldarr rewarded .. Honor and Strength rewarded
(85810,139,27449,27482,0,0,0,2,1,64,11),      -- marker (type 28, worn by nobody): Vex'tul recruited .. Into the Flames rewarded
(95477,2271,27455,27489,85810,0,0,2,1,64,9),  -- Vex'tul at Eastwall while the caravan is there
(102594,2275,27489,0,85810,0,0,2,1,66,0),     -- Vex'tul at Northpass from ride 3 on
(85818,2268,27455,0,0,0,0,2,1,64,0);          -- Beezil at Light's Hope from Boys Will Be Boys rewarded
