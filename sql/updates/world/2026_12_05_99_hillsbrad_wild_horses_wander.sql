-- Hillsbrad Foothills: the Wild Horses (48180, ambient beasts, no quest) graze and wander instead of standing still, and the
-- herd at Darrow Hill no longer stands as one block of 8.
-- Cause: Legion's 84 spawns are the retail sniff as TrinityCore ships it, unchanged: TDB 12.1 (guids 323106-323113) and the
-- Cataclysm TDB 4.4.2 hold the same 84 rows with MovementType 0 and wander_distance 0 (80 of ours had spawndist 0 and
-- MovementType 0). At Darrow Hill, guids 130435-130442 sit in a 12 x 6 yd block (-302..-290, -591..-586), all facing
-- 0.11-0.13: a herd sniffed mid-gallop, kept as 8 static spawns, with no path, formation or addon in either TDB.
-- Our MoP core (mop_world, 4 spawns of 48180) has them wandering: 160098, 217739 and 217748 with wander_distance 3 and
-- MovementType 1. Legion's 4 already-wandering spawns (130031, 130049, 130175, 130229) use spawndist 7.
-- No creature_template_movement, creature_movement_override, addon, formation, pool or SmartAI touches 48180.
-- Fix: the 8 Darrow Hill spawns spread over the open field around their old spot (up to about 45 yd away; z from the 5.4.8
-- terrain map, no vmap object above it, clear of the 2385 group at -302,-543), and every Wild Horse wanders 7 yd.
UPDATE `creature` SET `position_x`=-296.00,`position_y`=-588.50,`position_z`=58.56,`orientation`=0.13 WHERE `guid`=130435 AND `id`=48180;
UPDATE `creature` SET `position_x`=-274.00,`position_y`=-578.50,`position_z`=58.39,`orientation`=1.20 WHERE `guid`=130436 AND `id`=48180;
UPDATE `creature` SET `position_x`=-314.00,`position_y`=-564.50,`position_z`=54.11,`orientation`=2.60 WHERE `guid`=130437 AND `id`=48180;
UPDATE `creature` SET `position_x`=-326.00,`position_y`=-600.50,`position_z`=55.83,`orientation`=3.90 WHERE `guid`=130438 AND `id`=48180;
UPDATE `creature` SET `position_x`=-288.00,`position_y`=-618.50,`position_z`=58.89,`orientation`=5.10 WHERE `guid`=130439 AND `id`=48180;
UPDATE `creature` SET `position_x`=-260.00,`position_y`=-608.50,`position_z`=59.90,`orientation`=0.70 WHERE `guid`=130440 AND `id`=48180;
UPDATE `creature` SET `position_x`=-250.00,`position_y`=-570.50,`position_z`=59.73,`orientation`=4.40 WHERE `guid`=130441 AND `id`=48180;
UPDATE `creature` SET `position_x`=-340.00,`position_y`=-570.50,`position_z`=53.74,`orientation`=2.00 WHERE `guid`=130442 AND `id`=48180;
UPDATE `creature` SET `spawndist`=7,`MovementType`=1 WHERE `id`=48180;
