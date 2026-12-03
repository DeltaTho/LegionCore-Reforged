-- Kezan KTC HQ: the Micro Mechachicken stands in the KTC Headquarters (KB2 H-5, owned by KA1).
--
-- Micro Mechachicken 48519: not spawned in Legion [V]. TDB 12.1 has 4 copies on one spot in phase 378 (251741, 252136,
--    252231, 252239: sniff duplicates); MoP one (228942, phaseMask 1). One spawn, phaseMask 1 (378 = bit 1 per KP), template
--    auras 71423 (dummy) + 89125 (MOD_SCALE 120) as TDB 12.1 / MoP. Guid from KA1's range 146992000-146992199.
UPDATE `creature_template_addon` SET `auras` = '71423 89125' WHERE `entry` = 48519;
DELETE FROM `creature` WHERE `guid` = 146992000;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseMask`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`spawndist`,`MovementType`) VALUES
(146992000, 48519, 648, 4737, 4765, 1, 1, -8406.93, 1356.2, 104.863, 1.53589, 120, 0, 0);
