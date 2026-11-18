-- The Hinterlands, Lard Lost His Lunch (26212): the Vilebranch Kidnappers scale with the player like the zone's Vilebranch trolls.
-- Legion: 14748 has no creature_template_scaling row, so the three kidnappers stay level 30 while the zone's mobs scale 30-60; from
-- about level 35 they are grey and the fight (lines, Execute, flee) hardly happens.
-- Ours: the row copies the sniffed 7.x rows of the Vilebranch trolls 2639-2643, 4465 and 4466 (30-60, delta 0/+1, VerifiedBuild
-- 25996); no source has a 7.x row for 14748 itself.
-- Adds creature_template_scaling 14748 (no Legion row existed).
DELETE FROM `creature_template_scaling` WHERE `Entry`=14748;
INSERT INTO `creature_template_scaling` (`Entry`,`LevelScalingMin`,`LevelScalingMax`,`LevelScalingDeltaMin`,`LevelScalingDeltaMax`,`LevelScalingDuration`,`VerifiedBuild`) VALUES
(14748,30,60,0,1,0,0);
