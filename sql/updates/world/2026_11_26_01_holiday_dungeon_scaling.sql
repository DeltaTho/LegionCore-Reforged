-- Midsummer (Ahune, The Slave Pens) and Brewfest (Coren Direbrew, Blackrock Depths): the holiday bosses and their adds have
-- HealthScalingExpansion -1 and no creature_template_scaling row. Under the current-expansion rule they would be level
-- 100-112 with Legion health (Ahune 41.6M) for the level-20 groups the dungeon finder sends.
-- Sourced: LFGDungeons 286 (The Frost Lord Ahune) and 287 (Coren Direbrew) are MinLevel 20 / MaxLevel 110 in 7.3.5.26972,
-- like 285 (The Headless Horseman: rows 20-110 exist for its family) and 288 (The Crown Chemical Co.: Apothecaries
-- 36272/36296/36565 sniffed 20-110, delta 2, build 25996). Range sourced; the deltas are inferred from those rows
-- (+2 for the bosses, 0 for their adds).
-- Legion rows overwritten or removed: none (no creature_template_scaling row exists for these entries).
DELETE FROM `creature_template_scaling` WHERE `Entry` IN (25740,25865,25755,25756,25757,23872,26764,26822,26776,23795);
INSERT INTO `creature_template_scaling` (`Entry`,`LevelScalingMin`,`LevelScalingMax`,`LevelScalingDeltaMin`,`LevelScalingDeltaMax`,`LevelScalingDuration`,`VerifiedBuild`) VALUES
(25740,20,110,2,2,0,0), -- Ahune
(25865,20,110,2,2,0,0), -- Frozen Core
(25755,20,110,0,0,0,0), -- Ahunite Hailstone
(25756,20,110,0,0,0,0), -- Ahunite Coldwave
(25757,20,110,0,0,0,0), -- Ahunite Frostwind
(23872,20,110,2,2,0,0), -- Coren Direbrew
(26764,20,110,0,0,0,0), -- Ilsa Direbrew
(26822,20,110,0,0,0,0), -- Ursula Direbrew
(26776,20,110,0,0,0,0), -- Direbrew Minion
(23795,20,110,0,0,0,0); -- Dark Iron Antagonist
