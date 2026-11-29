-- Durotar, Tiragarde Keep: the five standing Northwatch Sharpshooters (39268) hold their rifles ready (73911 Rifle Ready), as
-- both TDBs (4.4.2 and 12.1.0) give those five spawns in creature_addon (TDB guids 309641 309657 309675 309745 309748).
-- Legion's spawns on exactly those spots: 80277, 80261, 80243, 80173, 80170 (matched by entry and position, all MovementType 0;
-- the ten wandering sharpshooters have no aura in the TDBs either). 73911 (dummy aura 4) is unchanged in 7.3.5. Legion had no
-- creature_addon rows for 39268; bytes2 1 as Legion's and the TDBs' template/spawn addon, so only the aura is added.
DELETE FROM `creature_addon` WHERE `guid` IN (80170, 80173, 80243, 80261, 80277);
INSERT INTO `creature_addon` (`guid`, `path_id`, `mount`, `bytes1`, `bytes2`, `emote`, `auras`) VALUES
(80170, 0, 0, 0, 1, 0, '73911'),
(80173, 0, 0, 0, 1, 0, '73911'),
(80243, 0, 0, 0, 1, 0, '73911'),
(80261, 0, 0, 0, 1, 0, '73911'),
(80277, 0, 0, 0, 1, 0, '73911');
