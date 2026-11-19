-- Western Plaguelands, Felstone Field: the plagued Alliance Laborers, the Forsaken Troopers and the Opengut Behemoth scale with the
-- player like the rest of the zone.
-- Before (Legion): 45047, 45085 and 45098 had no creature_template_scaling row, so they stayed at their template levels 34-36 while
-- the zone's mobs scale 35-60 (the working laborers 44433, the Northridge spiders 44284, the recruits 44437, Gory 45212, the
-- trainees 45162: rows of VerifiedBuild 25996). From about level 45 the When Death is Not Enough kills and the Behemoth were grey
-- and gave no experience.
-- Sourced: the zone's sniffed rows (7.3.5, VerifiedBuild 25996). Ours: the values per entry, copied from their sniffed siblings:
-- 45047 as the working laborer 44433 (delta -1..0), the troopers and the Behemoth as the zone's ordinary mobs (delta 0..1).
-- VerifiedBuild 0. No Legion row removed (none existed).
DELETE FROM `creature_template_scaling` WHERE `Entry` IN (45047,45085,45098);
INSERT INTO `creature_template_scaling` (`Entry`,`LevelScalingMin`,`LevelScalingMax`,`LevelScalingDeltaMin`,`LevelScalingDeltaMax`,`LevelScalingDuration`,`VerifiedBuild`) VALUES
(45047,35,60,-1,0,0,0),
(45085,35,60,0,1,0,0),
(45098,35,60,0,1,0,0);
