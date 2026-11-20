-- Searing Gorge: each of the seven rares is up once, at one of its spots, instead of two to six copies at a time; the three
-- rares with no scaling row scale with the player like the rest of the zone (40-60, two levels above).
-- Legion: every rare spawn of the zone is unpooled, although world_legion has empty pool templates for five of them (pool_template
-- 1051 Faulty War Golem, 1052 Highlord Mastrogonde, 1053 Rekk'tilac, 1054 Scald, 1055 Slave Master Blackheart; max 1, no
-- pool_creature, pool_pool or pool_gameobject row). Up at once: Rekk'tilac 8277 x6, Faulty War Golem 8279 x6, Slave Master
-- Blackheart 8283 x4, Scald 8281 x3, Highlord Mastrogonde 8282 x3, Smoldar 8278 x2, Shleipnarr 8280 x2 (an old layer with
-- phaseMask 65535 plus one copy each in the newer band, the layout MoP's 82a01ba1 found; there the old layer was pooled).
-- Respawn: all 26 spawns already have 28800 s, the user's 8 h rule for rares: nothing to change.
-- Scaling: 8277, 8278, 8281, 8282 have sniffed rows 40-60 delta +2 (VerifiedBuild 25996), the zone's mobs 40-60; 8279, 8280 and
-- 8283 have none and stay at template level 47-50. Ours: the same values for those three (precedent WPL 2026_11_20_83, EPL
-- 2026_11_22_47).
-- Sourced: the spots (Legion's own; TDB 4.4.2/12.1.0 has Rekk'tilac near 178069/179147 and Scald on 179145, idle). Ours: one
-- pool per rare, every spot equally likely; Scald's TDB spot 179145 idle (TDB MovementType 0) instead of wandering 3 yd.
-- Unlike MoP, nothing is deleted: Rekk'tilac's 179147 (4.6 yd from 178069, MoP deleted its counterpart) joins the pool instead.
-- MoP's placeholder (pool 152: a Twilight Fire Guard at Mastrogonde's spot) is not copied: Legion's Fire Guard 178086 stays a
-- plain spawn.
-- Legion rows overwritten: creature 179145 MovementType 1 -> 0, spawndist 3 -> 0. New: pool_creature rows for 1051-1055
-- (Legion's own empty templates) and pools 700170 / 700171 (scope D's reservation); creature_template_scaling 8279/8280/8283.
DELETE FROM `pool_creature` WHERE `guid` IN (178069,178072,178075,178076,178083,179147,178070,178071,178073,178074,178087,178564,
  178079,178081,179218,178077,178080,179145,178085,178088,178090,179146,178084,179219,178089,179106);
DELETE FROM `pool_template` WHERE `entry` IN (700170,700171);
INSERT INTO `pool_template` (`entry`,`max_limit`,`description`) VALUES
(700170,1,'Smoldar (8278)'),
(700171,1,'Shleipnarr (8280)');
INSERT INTO `pool_creature` (`guid`,`pool_entry`,`chance`,`description`) VALUES
(178069,1053,0,'Rekk''tilac (8277)'),(178072,1053,0,'Rekk''tilac (8277)'),(178075,1053,0,'Rekk''tilac (8277)'),
(178076,1053,0,'Rekk''tilac (8277)'),(178083,1053,0,'Rekk''tilac (8277)'),(179147,1053,0,'Rekk''tilac (8277)'),
(178084,700170,0,'Smoldar (8278)'),(179219,700170,0,'Smoldar (8278)'),
(178070,1051,0,'Faulty War Golem (8279)'),(178071,1051,0,'Faulty War Golem (8279)'),(178073,1051,0,'Faulty War Golem (8279)'),
(178074,1051,0,'Faulty War Golem (8279)'),(178087,1051,0,'Faulty War Golem (8279)'),(178564,1051,0,'Faulty War Golem (8279)'),
(178089,700171,0,'Shleipnarr (8280)'),(179106,700171,0,'Shleipnarr (8280)'),
(178077,1054,0,'Scald (8281)'),(178080,1054,0,'Scald (8281)'),(179145,1054,0,'Scald (8281)'),
(178079,1052,0,'Highlord Mastrogonde (8282)'),(178081,1052,0,'Highlord Mastrogonde (8282)'),(179218,1052,0,'Highlord Mastrogonde (8282)'),
(178085,1055,0,'Slave Master Blackheart (8283)'),(178088,1055,0,'Slave Master Blackheart (8283)'),(178090,1055,0,'Slave Master Blackheart (8283)'),
(179146,1055,0,'Slave Master Blackheart (8283)');
UPDATE `creature` SET `MovementType`=0, `spawndist`=0 WHERE `guid`=179145 AND `id`=8281;
DELETE FROM `creature_template_scaling` WHERE `Entry` IN (8279,8280,8283);
INSERT INTO `creature_template_scaling` (`Entry`,`LevelScalingMin`,`LevelScalingMax`,`LevelScalingDeltaMin`,`LevelScalingDeltaMax`,`LevelScalingDuration`) VALUES
(8279,40,60,2,2,0),  -- Faulty War Golem (rare)
(8280,40,60,2,2,0),  -- Shleipnarr (rare)
(8283,40,60,2,2,0);  -- Slave Master Blackheart (rare)
