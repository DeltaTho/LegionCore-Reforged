-- The Hinterlands: the rares scale with the player (30-60, two levels above) instead of keeping their old fixed level 31-34
-- while every mob around them scales 30-60.
-- Legion: 7.3.x rows (VerifiedBuild 25996) scale the zone's mobs 30-60; of the rares, Old Cliff Jumper 8211 and Jalinde
-- Summerdrake 8214 have 30-60 with delta +2. Razortalon 8210, The Reak 8212, Ironback 8213, Grimungous 8215, Retherokk 8216,
-- Mith'rethis 8217, Witherheart 8218 and Zul'arek 8219 have no row.
-- Ours, not sniffed: the +2 of the two sniffed Hinterlands rares. Precedent: 2026_11_16_88 (Hillsbrad rares), 2026_11_18_65 (Arathi).
-- Insert-only: none of these entries has a row today.
DELETE FROM `creature_template_scaling` WHERE `Entry` IN (8210,8212,8213,8215,8216,8217,8218,8219);
INSERT INTO `creature_template_scaling` (`Entry`,`LevelScalingMin`,`LevelScalingMax`,`LevelScalingDeltaMin`,`LevelScalingDeltaMax`,`LevelScalingDuration`) VALUES
(8210,30,60,2,2,0),  -- Razortalon (rare)
(8212,30,60,2,2,0),  -- The Reak (rare)
(8213,30,60,2,2,0),  -- Ironback (rare)
(8215,30,60,2,2,0),  -- Grimungous (rare)
(8216,30,60,2,2,0),  -- Retherokk the Berserker (rare)
(8217,30,60,2,2,0),  -- Mith'rethis the Enchanter (rare)
(8218,30,60,2,2,0),  -- Witherheart the Stalker (rare)
(8219,30,60,2,2,0);  -- Zul'arek Hatefowler (rare)
