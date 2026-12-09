-- Azshara (A3): southern coast creatures, Legion-only (no C++).
-- Spitelash Invader 36989: seventeen SmartAI rows (Throw 38556, Net 31290, UWOW's ranged template) never ran: AIName was
-- empty. TDB 12.1 and MoP: SmartAI.
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 36989 AND `ScriptName` = '';
-- Shipwrecker 35835 (the Seacallers' summon): faction 74 in TDB 12.1 and MoP, 35 here
UPDATE `creature_template` SET `faction` = 74 WHERE `entry` = 35835 AND `faction` = 35;
-- Torg Twocrush 35657, quest giver without a scaling row: he scales with the zone like its other quest NPCs
DELETE FROM `creature_template_scaling` WHERE `Entry` = 35657;
INSERT INTO `creature_template_scaling` (`Entry`, `LevelScalingMin`, `LevelScalingMax`, `LevelScalingDeltaMin`, `LevelScalingDeltaMax`, `LevelScalingDuration`, `VerifiedBuild`) VALUES
(35657, 10, 60, 0, 0, 0, 0);
-- Sable Drake 36640: speeds of TDB 12.1 and 4.4.2 (Legion had the base values 1 / 1)
UPDATE `creature_template` SET `speed_walk` = 1.2, `speed_run` = 0.857143 WHERE `entry` = 36640;
