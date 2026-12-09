-- Azshara, Secret Lab: Static-Charged Hippogryphs (14322 Bad Science! Bad!) move at their sniffed speed.
-- UWOW's base has speed_walk 1 / speed_run 1 for 36147, TDB 4.4.2 and TDB 12.1 both have 1.2 / 1.42857.
UPDATE `creature_template` SET `speed_walk` = 1.2, `speed_run` = 1.42857 WHERE `entry` = 36147 AND `speed_walk` = 1 AND `speed_run` = 1;
