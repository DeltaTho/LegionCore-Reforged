-- Searing Gorge: the last wandering Dark Iron Marksman stands at his sniffed post on the siege line, and the last wandering
-- Dark Iron Excavator stops among the others; both had their pose (file _66's template emotes) while walking.
-- Legion: Marksman 178850 wanders 3 yd at (-7119.6,-1400.4), 32 yd from any TDB spot; TDB 4.4.2 = 12.1.0's 22nd Marksman spot
-- 359519 (-7109.93,-1350,241.977, idle) has no Legion spawn (the other 21 are held by file _66's idled Marksmen). Excavator
-- 178605 wanders 3 yd at (-6822.8,-1600.1), 4.9 yd from TDB 359722 (held by 179036): the TDB has 12 Excavators, all idle, and
-- Legion 13.
-- Sourced: TDB 359519 (position, facing, idle) and the TDB's idle Excavators. Ours: 178605 stays where it stands, idle (the
-- 13th; the TDB has no spot for it).
-- Legion rows overwritten: creature 178850 position -> TDB 359519, MovementType 1 -> 0, spawndist 3 -> 0; creature 178605
-- MovementType 1 -> 0, spawndist 3 -> 0.
UPDATE `creature` SET `position_x`=-7109.93, `position_y`=-1350, `position_z`=241.977, `orientation`=1.49058, `MovementType`=0, `spawndist`=0 WHERE `guid`=178850 AND `id`=8338;
UPDATE `creature` SET `MovementType`=0, `spawndist`=0 WHERE `guid`=178605 AND `id`=47276;
