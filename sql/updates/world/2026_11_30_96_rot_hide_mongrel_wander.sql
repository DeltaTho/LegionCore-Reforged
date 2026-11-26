-- Rot Hide Mongrel (1675), Garren's Haunt, Tirisfal Glades: wander radius 10 -> 3, as in the MoP data (mop_world, from
-- the retail sniff: all 23 random-moving spawns at wander_distance 3). Legion kept the Cataclysm TDB value of 10, and the
-- mongrels around Maggot Eye's farmhouse (e.g. guid 135137, spawned beside the house at 2903.1, 379.3, 31.4) picked
-- random points that the navmesh links onto the house roof, so they walked up the roof and back down (reported in game).
UPDATE `creature` SET `spawndist` = 3 WHERE `id` = 1675 AND `map` = 0 AND `MovementType` = 1 AND `spawndist` = 10;
