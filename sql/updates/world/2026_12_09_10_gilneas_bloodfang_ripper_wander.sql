-- Gilneas City: the Bloodfang Rippers (35505) prowl the streets instead of standing frozen.
-- Cause: all 69 city spawns (zone 4755, phases 4/12) had MovementType 0 and spawndist 0. Movement comes from the spawn row only,
-- and no creature_addon path, formation, pool or per-guid SmartAI touches any of them. The Rippers are hostile to the City
-- Guards 35504/35509, yet idle pairs 3-12 yd apart never fought (lesson sweep, L16 / L5).
-- Sources: TDB 12.1 has 103 Rippers on map 654, 67 of them MovementType 1 / wander 10; 63 of our spots match a TDB spawn
-- within 4 yd, 53 of those moving (wander 10), 10 standing in TDB too. MoP moves all of them (wander 3 or waypoint paths).
-- Change: MovementType 1 with TDB's wander (10) on the spawns that sit on a moving TDB spawn; the 6 with no TDB twin within
-- 4 yd get 5 yd. The 10 spawns on static TDB spawns stay static. 148688 and 148698 (doubled, deleted in 2026_12_09_20) are
-- left out. Checked on world_legion 2026-11-30: none of these guids has a creature_addon path/mount, formation, pool,
-- game_event, per-guid SmartAI row or movement override.

-- 35505 Bloodfang Ripper, wander 5: 6
UPDATE `creature` SET `MovementType`=1,`spawndist`=5 WHERE `id`=35505 AND `guid` IN
(148666,148667,148677,148682,148685,148703);

-- 35505 Bloodfang Ripper, wander 10: 51
UPDATE `creature` SET `MovementType`=1,`spawndist`=10 WHERE `id`=35505 AND `guid` IN
(148623,148624,148625,148626,148627,148629,148630,148631,148632,148633,148650,148652,148654,148655,148656,148657,148658,
148662,148664,148668,148669,148671,148672,148678,148679,148681,148684,148686,148687,148689,148690,148691,148692,148693,
148694,148695,148696,148697,148699,148700,148701,148702,148704,148705,148706,148707,148712,148722,148724,148735,148739);
