-- Hillsbrad Foothills: the Hill Fawn 48187 (23 spawns) scales with the zone (15-60) instead of keeping level 10-12. When the
-- player's wand blesses one (90679) it turns faction 14 and attacks the nearest creature (its SmartAI 0-4), then explodes on death
-- (Fawnplode 90686): at a fixed 10-12 it fought scaled creatures that meet it at 15 at least and hit with level-11 damage, and it
-- showed gray to every player of the zone.
-- Cause: no creature_template_scaling row, so Creature::SelectLevel keeps the template level (see 2026_12_05_20).
-- Source: TDB 12.1.0 creature_template_difficulty gives 48187 ContentTuningID 11, Hillsbrad's own (the tuning of 116 of the zone's
-- scaled templates, 113 of them 15-60 in Legion), delta 0/0. Its sibling Hill Stag 48184 is sniffed 15-60, delta -1/0 (VerifiedBuild
-- 25996). Not sniffed for 7.3.5: the range is the zone's. Insert-only.
DELETE FROM `creature_template_scaling` WHERE `Entry`=48187;
INSERT INTO `creature_template_scaling` (`Entry`,`LevelScalingMin`,`LevelScalingMax`,`LevelScalingDeltaMin`,`LevelScalingDeltaMax`,`LevelScalingDuration`) VALUES
(48187,15,60,0,0,0); -- Hill Fawn
