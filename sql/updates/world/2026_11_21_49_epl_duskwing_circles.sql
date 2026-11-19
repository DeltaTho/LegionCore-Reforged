-- Eastern Plaguelands, Duskwing, Oh How I Hate Thee... (27523): Duskwing circles high to the south-west of Northpass instead
-- of hovering on one spot.
-- Sourced: "This albino demon bat circles to the southwest of here" (quest text); "flies much higher than he used to"
--   (comment 2010-12-04 [+12]); the circle of both TDBs (path of the same spawn, 8 points at z 158.85, MoP's 175300 = TDB),
--   begun at the point beside Legion's spawn (2808.73 -4062.56 158.849, kept). Legion: MovementType 0, no path; he can fly
--   (creature_template_movement 11897 Flight 1) and his template addon has anim tier 3 (bytes1 50331648), copied into the
--   guid addon below because a guid row replaces the template addon.
-- Kept: Legion's flare row (smart_scripts 11897 id 0: on hit by 85431, attack the thrower), which brings him down.
UPDATE `creature` SET `MovementType`=2,`spawndist`=0 WHERE `guid`=126698 AND `id`=11897;
DELETE FROM `creature_addon` WHERE `guid`=126698;
INSERT INTO `creature_addon` (`guid`,`path_id`,`mount`,`bytes1`,`bytes2`,`emote`,`auras`) VALUES
(126698,1266980,0,50331648,1,0,'');
DELETE FROM `waypoint_data` WHERE `id`=1266980;
INSERT INTO `waypoint_data` (`id`,`point`,`position_x`,`position_y`,`position_z`,`orientation`,`delay`,`move_type`,`action`,`action_chance`,`wpguid`) VALUES
(1266980,1,2822.73,-4065.88,158.849,0,0,0,0,100,0),
(1266980,2,2846.44,-4090.86,158.849,0,0,0,0,100,0),
(1266980,3,2845.53,-4125.29,158.849,0,0,0,0,100,0),
(1266980,4,2820.55,-4149,158.849,0,0,0,0,100,0),
(1266980,5,2786.12,-4148.1,158.849,0,0,0,0,100,0),
(1266980,6,2762.41,-4123.12,158.849,0,0,0,0,100,0),
(1266980,7,2763.31,-4088.69,158.849,0,0,0,0,100,0),
(1266980,8,2788.3,-4064.98,158.849,0,0,0,0,100,0);
