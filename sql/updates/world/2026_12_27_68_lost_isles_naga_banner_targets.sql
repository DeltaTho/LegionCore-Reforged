-- The Lost Isles, 24858 "Bilgewater Cartel Represent": six of the 37 Naga Banners 202133 (mask 2048) had no spell target.
-- The banner casts 71855 (force cast) -> the player casts 71857 "Bilgewater Cartel Banner": summon object 202134 at
-- TARGET_DEST_NEARBY_ENTRY (46), range 10 yd, conditions 13/1/71857 = creature 23837 ELM General Purpose Bunny.
-- 31 banners have a 23837 on their own point (0.0 yd, +0.0833 z, the banner's orientation, mask 2048); banners
-- 101348, 101368, 101372, 101384, 101387 and 101390 have none within 47 yd, so 71857 fails with "no target" there.
-- Each gets a bunny exactly like the other 31. New creature guids 25952540-25952545 (free in world_legion). Inserts only.
DELETE FROM `creature` WHERE `guid` BETWEEN 25952540 AND 25952545 AND `id` = 23837;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseMask`,`PhaseId`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`spawndist`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(25952540,23837,648,4720,4876,1,2048,'',0,0,461.196,2142.25,3.45864,1.83259,120,0,0,1,0,0), -- banner 101348
(25952541,23837,648,4720,4876,1,2048,'',0,0,328.458,2078.52,0.97569,1.39626,120,0,0,1,0,0), -- banner 101368
(25952542,23837,648,4720,4876,1,2048,'',0,0,397.04,2177.71,9.70942,2.09439,120,0,0,1,0,0),  -- banner 101372
(25952543,23837,648,4720,4876,1,2048,'',0,0,209.781,2088.03,7.48429,1.29154,120,0,0,1,0,0), -- banner 101384
(25952544,23837,648,4720,4876,1,2048,'',0,0,232.267,1780.39,9.76327,5.25344,120,0,0,1,0,0), -- banner 101387
(25952545,23837,648,4720,4876,1,2048,'',0,0,187.16,2186.07,9.82734,1.39626,120,0,0,1,0,0);  -- banner 101390
