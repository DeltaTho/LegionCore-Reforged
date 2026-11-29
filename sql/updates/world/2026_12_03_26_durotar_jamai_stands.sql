-- Durotar: Jamai (50004, Sen'jin Village trainer) stands at his post instead of wandering 7 yd.
-- Sourced: both TDBs (4.4.2 and 12.1.0, TDB guid 309589) spawn him at -790.064,-4908.5,19.6062 o 0.802851 with MovementType 0
-- and no wander; Legion's spawn 80328 is on that exact spot with MovementType 1, spawndist 7 (no creature_addon, no path).
-- As MoP 9a78ab0a (the Jamai part; Harroc 6607, Yelnagi Blackarm 6787 and Kraka 40949 already stand still on the TDB spots
-- in Legion). Matched by Legion guid and entry.
UPDATE `creature` SET `MovementType` = 0, `spawndist` = 0 WHERE `guid` = 80328 AND `id` = 50004;
