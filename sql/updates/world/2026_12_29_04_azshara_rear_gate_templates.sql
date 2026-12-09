-- Azshara, Orgrimmar Rear Gate: template values where Legion carries a UWOW base value and both TDBs agree (port-diff
-- "speeds differ from TDB", legion-lint L9). No script depends on any of them (SmartAI rows of 35095 / 35096 / 35111 read).
-- Legion rows overwritten: speed_run 0.992063 -> 1.14286 (35111 Runaway Shredder), speed_run 1 -> 1.14286 (35095 Talrendis
-- Scout), speed_walk 0.8 -> 1 (35096 Weakened Mosshoof Stag).
UPDATE `creature_template` SET `speed_run` = 1.14286 WHERE `entry` IN (35111, 35095);
UPDATE `creature_template` SET `speed_walk` = 1 WHERE `entry` = 35096;
-- Ag'tor Bloodfist, both versions: the zone's quest NPCs scale 10-60 (35086, 35087, 35195 have the row), he showed level 45.
DELETE FROM `creature_template_scaling` WHERE `Entry` IN (8576, 35194);
INSERT INTO `creature_template_scaling` (`Entry`, `LevelScalingMin`, `LevelScalingMax`, `LevelScalingDeltaMin`, `LevelScalingDeltaMax`, `LevelScalingDuration`, `VerifiedBuild`) VALUES
(8576, 10, 60, 0, 0, 0, NULL),
(35194, 10, 60, 0, 0, 0, NULL);
