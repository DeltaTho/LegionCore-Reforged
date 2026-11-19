-- Eastern Plaguelands: the zone's rares come back 8 hours after a kill, not after two to five minutes, and scale with the
-- player like the mobs around them (40-60, two levels above).
-- Legion: rare spawns (creature_template_wdb Classification 4) of zone 139, each once and unpooled: Foreman Jerris 1843 (127281),
-- Duggan Wildhammer 10817 (126404; its doubled copy 344380 goes in scope C's 2026_11_21_48), Baron Bloodbane 10819 (126365), Hed'mush the
-- Rotting 10821 (127894), Zul'Brin Warpbranch 10823 (127455), Gish the Unmoving 10825 (344336), Lord Darkscythe 10826 (126479),
-- Fene-mal 50813 (11752531), at 120 / 180 / 300 s: the generic timers of ordinary mobs. Foreman Marcrid 1844 (190938) already
-- has 28800.
-- Respawn: 8 h (28800 s), the user's ruling for rares (Hinterlands 2026_11_19_63, Western Plaguelands 2026_11_20_85). No
-- measured value exists (a sniff cannot measure it); MoP's mop_world has 28800 on every EPL rare it spawns. Ours: the value.
-- Scaling: Legion's zone 139 mobs scale 40-60 (163 rows); the two sniffed rare rows of the zone (VerifiedBuild 25996: Baron
-- Bloodbane 10819, Death-Hunter Hawkspear 10824) are 40-60 with delta +2, as 202 sniffed rare rows world-wide (WPL _83).
-- 1843, 10817, 10821, 10823, 10825, 10826 and 50813 have no scaling row and stay at their template level 41-43; Marcrid 1844
-- has an unsniffed 40-60 / 0 row. Ours: the exact values, after the sniffed pattern.
-- Legion rows overwritten: creature.spawntimesecs of 127281, 126404, 126365, 127894, 127455, 344336, 126479, 11752531 (120 /
-- 180 / 300 -> 28800); creature_template_scaling 1844 delta 0/0 -> 2/2. New rows: creature_template_scaling for 1843, 10817,
-- 10821, 10823, 10825, 10826, 50813 (none today).
UPDATE `creature` SET `spawntimesecs`=28800 WHERE (`guid`,`id`) IN ((127281,1843),(126404,10817),(126365,10819),(127894,10821),(127455,10823),(344336,10825),(126479,10826),(11752531,50813));
DELETE FROM `creature_template_scaling` WHERE `Entry` IN (1843,10817,10821,10823,10825,10826,50813);
INSERT INTO `creature_template_scaling` (`Entry`,`LevelScalingMin`,`LevelScalingMax`,`LevelScalingDeltaMin`,`LevelScalingDeltaMax`,`LevelScalingDuration`) VALUES
(1843,40,60,2,2,0),   -- Foreman Jerris
(10817,40,60,2,2,0),  -- Duggan Wildhammer
(10821,40,60,2,2,0),  -- Hed'mush the Rotting
(10823,40,60,2,2,0),  -- Zul'Brin Warpbranch
(10825,40,60,2,2,0),  -- Gish the Unmoving
(10826,40,60,2,2,0),  -- Lord Darkscythe
(50813,40,60,2,2,0);  -- Fene-mal
UPDATE `creature_template_scaling` SET `LevelScalingDeltaMin`=2, `LevelScalingDeltaMax`=2 WHERE `Entry`=1844 AND `LevelScalingMin`=40 AND `LevelScalingMax`=60;
