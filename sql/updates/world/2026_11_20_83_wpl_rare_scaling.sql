-- Western Plaguelands: the zone's rares scale with the player (35-60, two levels above) like the mobs around them.
-- Legion: Scarlet Interrogator 1838, Scarlet High Clerist 1839, Lord Maldazzar 1848, Scarlet Smith 1885 and Parasitus 51029
-- have no creature_template_scaling row and stay at level 36-38 while the zone's mobs scale 35-60 (7.3.x rows, VerifiedBuild
-- 25996); Foulmane 1847 and Dreadwhisper 1849 have 35-60 with delta 0 in unsniffed rows (VerifiedBuild NULL).
-- Sourced: the zone's 35-60 range; the +2: world_legion's scaling rows of rares and rare elites (wdb Classification 2/4,
-- template maxlevel <= 60, LevelScalingMax <= 60): sniffed (VerifiedBuild > 0) 202 at +2, 3 at +1, 1 at +3, 1 at 0-1;
-- unsniffed 94 at 0 and 11 at +2 (earlier ports). Precedent: 2026_11_16_88 (Hillsbrad),
-- 2026_11_18_65 (Arathi), 2026_11_19_64 (Hinterlands). Ours: the exact values for these seven, none of them sniffed.
-- Legion rows overwritten: creature_template_scaling LevelScalingDeltaMin/Max 0 -> 2 of 1847 and 1849 (unsniffed, against
-- the sniffed pattern above). The five new rows are insert-only (no row today).
DELETE FROM `creature_template_scaling` WHERE `Entry` IN (1838,1839,1848,1885,51029);
INSERT INTO `creature_template_scaling` (`Entry`,`LevelScalingMin`,`LevelScalingMax`,`LevelScalingDeltaMin`,`LevelScalingDeltaMax`,`LevelScalingDuration`) VALUES
(1838,35,60,2,2,0),  -- Scarlet Interrogator (rare)
(1839,35,60,2,2,0),  -- Scarlet High Clerist (rare)
(1848,35,60,2,2,0),  -- Lord Maldazzar (rare)
(1885,35,60,2,2,0),  -- Scarlet Smith (rare)
(51029,35,60,2,2,0); -- Parasitus (rare)
UPDATE `creature_template_scaling` SET `LevelScalingDeltaMin`=2, `LevelScalingDeltaMax`=2 WHERE `Entry` IN (1847,1849) AND `LevelScalingMin`=35 AND `LevelScalingMax`=60;
