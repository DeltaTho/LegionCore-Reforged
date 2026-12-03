-- The Lost Isles: the three Thralls of Precious Cargo / Meet Me Up Top / Warchief's Revenge / Farewell, For Now, Thrall's runner,
-- Gallywix's Up, Up & Away! summon and the two orc hunters of Weed Whacker scale with the zone (5-20) like its other quest NPCs
-- (legion_lint L9; 7.3.5 old-world quest NPCs scale with their zone, retail sniffs b52c927c). They showed their template level.
-- Also the escape-pod Gallywix 35649 and Goblin Survivors 34748 (summoned, template 1 / 4) and the beach Gallywix 36403 (190050,
-- template 88), as Sassy 36425 and Gizmo 36600 beside them (5-20, VerifiedBuild 27481 / 27602).
DELETE FROM `creature_template_scaling` WHERE `Entry` IN (36145,36161,36188,36622,36513,35918,35649,34748,36403);
INSERT INTO `creature_template_scaling` (`Entry`,`LevelScalingMin`,`LevelScalingMax`,`LevelScalingDeltaMin`,`LevelScalingDeltaMax`,`LevelScalingDuration`,`VerifiedBuild`) VALUES
(36145,5,20,0,0,0,0),
(36161,5,20,0,0,0,0),
(36188,5,20,0,0,0,0),
(36622,5,20,0,0,0,0),
(36513,5,20,0,0,0,0),
(35649,5,20,0,0,0,0),
(34748,5,20,0,0,0,0),
(36403,5,20,0,0,0,0),
(35918,5,20,0,0,0,0);
