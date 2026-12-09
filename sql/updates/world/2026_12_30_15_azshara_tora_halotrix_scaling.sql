-- Azshara: Tora Halotrix 36894 (Handling the Goods 14486) scales with the zone like its other quest givers (10-60); she
-- had no scaling row and showed level 15 to everybody (legion-lint L9). Ours: the range of the zone's other givers.
DELETE FROM `creature_template_scaling` WHERE `Entry` = 36894;
INSERT INTO `creature_template_scaling` (`Entry`,`LevelScalingMin`,`LevelScalingMax`,`LevelScalingDeltaMin`,`LevelScalingDeltaMax`,`LevelScalingDuration`,`VerifiedBuild`) VALUES
(36894, 10, 60, 0, 0, 0, NULL);
