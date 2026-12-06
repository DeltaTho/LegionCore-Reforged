-- Lost Isles: Wild Clucker 38111 wandered at speed_walk 0.4 (1 yd/s) and speed_run 0.4, UWOW's own values: at that pace
-- the chicken model's walk plays so slowly that the bird seems to slide. Both TDB 4.4.2 and TDB 12.1 have the sniffed
-- speed_walk 1 / speed_run 1.14286, as have the other wild chickens on the same model (51657 Bush Chicken, 59617 Wild
-- Prairie Chicken). speed_fly stays: the fireworks flight of 24671 sets its own flight speed (npc_wild_clucker).
UPDATE `creature_template` SET `speed_walk` = 1, `speed_run` = 1.14286
WHERE `entry` = 38111;
