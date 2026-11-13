-- Tirisfal Glades: five Balnir Snapdragons and a Copper Vein sit on the ground
-- Five of the six Balnir Snapdragons (102985) at Balnir Farmstead float 0.8-1.3 yd above the terrain, and a Copper Vein (1731) in the
-- cave north of Brill 0.8 yd. Legion spawn matched to MoP spawn by entry and the same xy; z as MoP's ground fix (828f9397) measured
-- against the 5.4.8 terrain and WMO floors, which Cataclysm-revamped Tirisfal shares. The sixth snapdragon (39980) stays, as on MoP.
UPDATE `gameobject` SET `position_z` = 34.68 WHERE `guid` = 39984 AND `id` = 102985; -- MoP 162680
UPDATE `gameobject` SET `position_z` = 34.60 WHERE `guid` = 39983 AND `id` = 102985; -- MoP 162682
UPDATE `gameobject` SET `position_z` = 34.55 WHERE `guid` = 39985 AND `id` = 102985; -- MoP 162683
UPDATE `gameobject` SET `position_z` = 34.62 WHERE `guid` = 39982 AND `id` = 102985; -- MoP 162684
UPDATE `gameobject` SET `position_z` = 34.54 WHERE `guid` = 39981 AND `id` = 102985; -- MoP 162685
UPDATE `gameobject` SET `position_z` = -9.31 WHERE `guid` = 39419 AND `id` = 1731; -- MoP 162734
