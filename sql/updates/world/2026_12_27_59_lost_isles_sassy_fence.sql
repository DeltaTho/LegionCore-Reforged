-- Lost Isles, Wild Overlook: Sassy Hardwrench 36425 (spawn 190086, phase 1024) stood on the fence piece 196421
-- (849.60, 2755.44), 2.9 yd from her sniffed spot. Both TDB 4.4.2 and TDB 12.1 (guid 391434) have her at
-- 848.488, 2756.92, 116.628, about 1.4 yd in front of the fence line. Orientation is kept (not in our TDB extract).
UPDATE `creature` SET `position_x` = 848.488, `position_y` = 2756.92, `position_z` = 116.628
WHERE `guid` = 190086 AND `id` = 36425;
