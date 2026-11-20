-- Searing Gorge: the miners, marksmen, channelers, ministers, guards and the innkeeper that stand on one spot in the sniff stop
-- wandering about it and take their sniffed poses (mining, rifle ready, kneeling); the Slag Pit's Digmasters and Blacksmiths stand
-- one per spot instead of two or three in one another.
-- Legion: 1007 of the zone's 1124 spawns wander (MovementType 1, 3-7 yd) and none has a path. 73 of them sit within 0.5 yd of a
-- TDB 4.4.2 = 12.1.0 spawn of the same entry that the sniff has idle (MovementType 0, wander 0): Dark Iron Geologists and
-- Excavators at their digging spots, the Dark Iron Marksmen of the Iron Summit siege line, the Twilight Idolaters channeling,
-- Rendan's Attendants, Overseer Maltorius, Twilight-Lord Arkkus, Archduke Calcinder, Minister Finister, an Iron Summit Guard and
-- Velma Rockslide the innkeeper (wandering 7 yd behind her counter); Ministers Kiyuubi and Letherio wander too (8 and 12.6 yd from
-- their TDB spots; Kiyuubi idle there, Letherio on a short talk path).
-- The Slag Pit workshop: the TDB stacks a Dark Iron Digmaster 47533 and a Dark Blacksmith 47535 on each of eight spots (one
-- spawn point, two candidate entries); Legion spawns both, and a third Digmaster 1.7 yd from one spot (178969).
-- Sourced: the idle spots (TDB). Ours (MoP e802e6c3's choices): Kiyuubi and Letherio idle where they stand (Letherio's TDB path
-- and talk emotes are not ported: Legion has no path for him); one creature per workshop spot, Digmaster and Blacksmith on
-- alternate spots (4 / 4). Not here: Thorium Brotherhood Lookouts 14622 (scope B, MoP row 50), Scald 179145 (file _62).
-- Rendan's Attendants 47438 dance at their corners again: TDB 4.4.2 creature_template_addon 47438 has emote 10 (dance), Legion 0
-- (MoP's template has 10 too). Legion rows overwritten: creature_template_addon 47438 emote 0 -> 10, 47276 emote 0 -> 233,
-- 8338 emote 0 -> 214; creature.MovementType 1 -> 0
-- and spawndist -> 0 of the 73 guids below.
-- Removed: creature 178969 179102 179129 179048 (47533) and 179107 178971 179125 179120 (47535): the second and third creature on
-- a workshop spot (none has an addon, pool, event, formation, linked respawn, guid SmartAI row or condition).
DELETE FROM `creature` WHERE (`guid`,`id`) IN ((178969,47533),(179102,47533),(179129,47533),(179048,47533),(179107,47535),(178971,47535),(179125,47535),(179120,47535));
UPDATE `creature` SET `MovementType`=0, `spawndist`=0 WHERE `id`=5839 AND `guid` IN (178595,178652,178807,178847,178868,178883,178886,178893,178895,178900,178955);  -- Dark Iron Geologist x11
UPDATE `creature` SET `MovementType`=0, `spawndist`=0 WHERE `id`=5861 AND `guid` IN (178699,178705,178726);  -- Twilight Fire Guard x3
UPDATE `creature` SET `MovementType`=0, `spawndist`=0 WHERE `id`=5862 AND `guid` IN (178715);  -- Twilight Geomancer x1
UPDATE `creature` SET `MovementType`=0, `spawndist`=0 WHERE `id`=8338 AND `guid` IN (178264,178613,178700,178701,178707,178714,178716,178730,178736,178740,178749,178750,178777,178778,178780,178786,178810,178833,178836,178839,178864);  -- Dark Iron Marksman x21
UPDATE `creature` SET `MovementType`=0, `spawndist`=0 WHERE `id`=8419 AND `guid` IN (178849,178853,178859,178891);  -- Twilight Idolater x4
UPDATE `creature` SET `MovementType`=0, `spawndist`=0 WHERE `id`=14621 AND `guid` IN (178674);  -- Overseer Maltorius x1
UPDATE `creature` SET `MovementType`=0, `spawndist`=0 WHERE `id`=47275 AND `guid` IN (178617);  -- Dark Iron Footman x1
UPDATE `creature` SET `MovementType`=0, `spawndist`=0 WHERE `id`=47276 AND `guid` IN (178133,178149,178151,178152,178153,178154,178604,178609,178612,178950,178965,179036);  -- Dark Iron Excavator x12
UPDATE `creature` SET `MovementType`=0, `spawndist`=0 WHERE `id`=47309 AND `guid` IN (178903);  -- Minister Kiyuubi x1
UPDATE `creature` SET `MovementType`=0, `spawndist`=0 WHERE `id`=47310 AND `guid` IN (178916);  -- Minister Letherio x1
UPDATE `creature` SET `MovementType`=0, `spawndist`=0 WHERE `id`=47311 AND `guid` IN (178863);  -- Minister Finister x1
UPDATE `creature` SET `MovementType`=0, `spawndist`=0 WHERE `id`=47434 AND `guid` IN (178279);  -- Iron Summit Guard x1
UPDATE `creature` SET `MovementType`=0, `spawndist`=0 WHERE `id`=47438 AND `guid` IN (178163,178171,178173,178175);  -- Rendan's Attendant x4
UPDATE `creature` SET `MovementType`=0, `spawndist`=0 WHERE `id`=47460 AND `guid` IN (178675);  -- Twilight-Lord Arkkus x1
UPDATE `creature` SET `MovementType`=0, `spawndist`=0 WHERE `id`=47462 AND `guid` IN (178745);  -- Archduke Calcinder x1
UPDATE `creature` SET `MovementType`=0, `spawndist`=0 WHERE `id`=47533 AND `guid` IN (178683,178751,178960,179054);  -- Dark Iron Digmaster x4
UPDATE `creature` SET `MovementType`=0, `spawndist`=0 WHERE `id`=47535 AND `guid` IN (178684,178885,178958,178976);  -- Dark Blacksmith x4
UPDATE `creature` SET `MovementType`=0, `spawndist`=0 WHERE `id`=47942 AND `guid` IN (178165);  -- Velma Rockslide x1
UPDATE `creature_template_addon` SET `emote`=10 WHERE `entry`=47438;
-- The poses (TDB 4.4.2 = 12.1.0, MoP the same): Excavators mine (template emote 233) and Marksmen hold their rifles ready
-- (template emote 214); ten Geologists mine on their TDB spots (guid addons 359003-359008, 359010-359013 emote 233; the
-- eleventh idled Geologist 178847 stands on TDB 359014, which has no pose); three Twilight Fire Guards and a Geomancer
-- kneel by the Firewatch Ridge stones (TDB 359444-359446, 359481: StandState 8). A guid addon replaces the template
-- addon, so the Fire Guards keep Legion's template aura Fire Shield 18968 and every row keeps the template's bytes2.
UPDATE `creature_template_addon` SET `emote`=233 WHERE `entry`=47276;
UPDATE `creature_template_addon` SET `emote`=214 WHERE `entry`=8338;
DELETE FROM `creature_addon` WHERE `guid` IN (178595,178652,178807,178868,178883,178886,178893,178895,178900,178955,178699,178705,178726,178715);
INSERT INTO `creature_addon` (`guid`,`path_id`,`mount`,`bytes1`,`bytes2`,`emote`,`auras`) VALUES
(178595,0,0,0,1,233,''),(178652,0,0,0,1,233,''),(178807,0,0,0,1,233,''),(178868,0,0,0,1,233,''),(178883,0,0,0,1,233,''),
(178886,0,0,0,1,233,''),(178893,0,0,0,1,233,''),(178895,0,0,0,1,233,''),(178900,0,0,0,1,233,''),(178955,0,0,0,1,233,''),
(178699,0,0,8,1,0,'18968'),(178705,0,0,8,1,0,'18968'),(178726,0,0,8,1,0,'18968'),
(178715,0,0,8,1,0,'');
