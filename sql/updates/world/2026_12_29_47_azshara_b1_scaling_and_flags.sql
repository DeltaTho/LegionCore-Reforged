-- Azshara, scope B1, Legion-only:
--   - L9: Torg Twocrush 35657 (level 15, faction 1074, the Sisters of the Sea giver at the Orgrimmar Rear Gate camp)
--     gets the zone's scaling row (10..60) like the other zone-level quest NPCs of the scope (Ergll, Sorata, Teemo).
--     (Ergll, Sorata and Teemo already have creature_template_scaling 10..60 in world_legion.)
--     Not added here for Kalec 35867 (83) or the Image 36334 (85): fixed high-level story NPCs that nothing can attack
--     and no script turns hostile. The Image 35187's scaling (10..60) is section S-A4's (2026_12_29_32), not this file's.
--   - TDB 12.1 and 4.4.2: Image of Archmage Xylem 36334 unit_flags 512 (IMMUNE_TO_NPC); Legion had 0.

DELETE FROM `creature_template_scaling` WHERE `Entry` = 35657;
INSERT INTO `creature_template_scaling` (`Entry`, `LevelScalingMin`, `LevelScalingMax`, `LevelScalingDeltaMin`, `LevelScalingDeltaMax`, `LevelScalingDuration`, `VerifiedBuild`) VALUES
(35657, 10, 60, 0, 0, 0, 0);

UPDATE `creature_template` SET `unit_flags` = 512 WHERE `entry` = 36334;
