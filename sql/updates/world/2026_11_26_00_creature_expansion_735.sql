-- HealthScalingExpansion the 7.3.5 sniff gives these four creatures explicitly; world_legion has -1 ("current expansion").
-- Sourced: TrinityCore 7.3.5 sql/old/7/world/19061_2019_07_15/2018_05_26_22_world.sql (build 26365) sets
-- creature_template HealthScalingExpansion 6 for the Call of the Scarab colossi 117489-117491 and 3 for Earthwatcher
-- Waveguard 41896. For the colossi (level 113) 6 gives the same stats as -1 under the core rule. 41896 (friendly, two
-- spawns in Kelp'thar Forest and Shimmering Expanse) has a sniffed creature_template_scaling row 80-90 (build 27326), so
-- it scales between 80 and 90 and takes the Cataclysm column there: NpcTotalHpExp3 equals Exp6 except at 86-88 (within
-- 3%) and the damage tables differ only from 90 up, so in play the change is almost invisible.
-- Legion rows overwritten: creature_template HealthScalingExpansion -1 of these four entries (only while still -1).
UPDATE `creature_template` SET `HealthScalingExpansion`=6 WHERE `entry` IN (117489,117490,117491) AND `HealthScalingExpansion`=-1; -- Colossus of Zora / Regal / Ashi
UPDATE `creature_template` SET `HealthScalingExpansion`=3 WHERE `entry`=41896 AND `HealthScalingExpansion`=-1; -- Earthwatcher Waveguard
