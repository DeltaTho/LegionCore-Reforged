-- Hillsbrad Foothills: the rares Gravis Slipknot 14221 and Cranky Benj 14223 walk their paths instead of standing still.
-- Cause: both stood still (MovementType 0, spawndist 0, no creature_addon, no waypoint_data).
--
-- Gravis Slipknot 14221 (131071 at 659.842 -884.845):
--  - TDB 4.4.2 and 12.1 have him once, MovementType 2 (a path). AzerothCore has the path: 86756, path 867560, 21 nodes, walk,
--    30 s at node 15 (708.3 -976.6, the far end) and at node 20/21 (his spawn spot, 717.657 -846.403, facing 3.35103).
--  - Our spawn is exactly AzerothCore node 7, and our second spawn 344277 (684.42 -847.68, 7.x layer, respawn 180 s) is exactly
--    node 3: the sniff caught him twice on that path. The path is on the ground of the 5.4.8 terrain map (every node within
--    0.2 yd, no vmap surface above it).
--  - Change: 131071 MovementType 2, path 1310710 = AzerothCore 867560, renumbered to start at AzerothCore node 8 (the one after
--    his spot, so he walks on from where he stands; his spot is node 20); AzerothCore's nodes 20 and 21 (same spot, the second
--    with the facing and the 30 s pause) merged into one. bytes2 1 as in the template addon (a guid addon replaces it).
--  - Not changed: 344277, the second Gravis. TDB 12.1 has one Gravis; two would walk the same path. Whether to remove it is
--    a spawn decision (a doubled rare), outside this movement fix: left as it is, standing at node 3.
--
-- Cranky Benj 14223 (130020 at -377.672 -1076.66, a turtle in the shallows, 1 yd of water):
--  - TDB 12.1 static; AzerothCore's path (905110) is on his pre-4.0 spot in Alterac, 1500 yd away, so it does not apply.
--  - MoP (mop_world) 302626, 7 yd from ours, MovementType 2 on path 302626: nodes 1-3 within 1.5 yd of each other at
--    -366.6 -1085.0, node 4 and 5 both at -390.7 -1067.0: a walk back and forth along 30 yd of shore, our spot on the line.
--  - Change: 130020 MovementType 2, path 1300200 = MoP's two ends (its 1.5 yd steps and the doubled end dropped: a zero-length
--    leg); the path repeats, so he paces between them. bytes2 1 as in the template addon.

UPDATE `creature` SET `MovementType`=2,`spawndist`=0 WHERE `guid`=131071 AND `id`=14221;
UPDATE `creature` SET `MovementType`=2,`spawndist`=0 WHERE `guid`=130020 AND `id`=14223;
DELETE FROM `creature_addon` WHERE `guid` IN (131071,130020);
INSERT INTO `creature_addon` (`guid`,`path_id`,`mount`,`bytes1`,`bytes2`,`emote`,`auras`) VALUES
(131071,1310710,0,0,1,0,NULL),
(130020,1300200,0,0,1,0,NULL);
DELETE FROM `waypoint_data` WHERE `id` IN (1310710,1300200);
INSERT INTO `waypoint_data` (`id`,`point`,`position_x`,`position_y`,`position_z`,`orientation`,`delay`,`move_type`,`action`,`action_chance`,`wpguid`) VALUES
(1310710,1,666.729,-899.79,164.624,0,0,0,0,100,0),
(1310710,2,669.022,-904.201,164.414,0,0,0,0,100,0),
(1310710,3,667.229,-921.961,164.414,0,0,0,0,100,0),
(1310710,4,666.778,-939.546,164.85,0,0,0,0,100,0),
(1310710,5,673.587,-950.274,164.35,0,0,0,0,100,0),
(1310710,6,684.347,-959.261,164.35,0,0,0,0,100,0),
(1310710,7,698.708,-966.321,164.653,0,0,0,0,100,0),
(1310710,8,708.321,-976.576,165.562,0,30000,0,0,100,0), -- AC 15: 30 s at the far end
(1310710,9,700.121,-957.096,164.68,0,0,0,0,100,0),
(1310710,10,715.224,-933.369,164.344,0,0,0,0,100,0),
(1310710,11,716.543,-899.917,166.366,0,0,0,0,100,0),
(1310710,12,715.204,-866.595,161.66,0,0,0,0,100,0),
(1310710,13,717.657,-846.403,160.754,3.35103,30000,0,0,100,0), -- AC 20+21: 30 s at AzerothCore's spawn spot
(1310710,14,710.176,-847.23,158.978,0,0,0,0,100,0),
(1310710,15,700.134,-853.063,158.516,0,0,0,0,100,0),
(1310710,16,684.42,-847.68,158.498,0,0,0,0,100,0),
(1310710,17,666.937,-858.739,158.498,0,0,0,0,100,0),
(1310710,18,663.885,-866.644,158.499,0,0,0,0,100,0),
(1310710,19,662.637,-879.389,158.291,0,0,0,0,100,0),
(1310710,20,659.842,-884.845,158.617,0,0,0,0,100,0),
(1300200,1,-390.707,-1066.99,33.6912,0,0,0,0,100,0),
(1300200,2,-366.576,-1085.02,33.8268,0,0,0,0,100,0);
