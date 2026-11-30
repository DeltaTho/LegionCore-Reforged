-- Mulgore, Kyle's Gone Missing! (11129): one Kyle the Frenzied runs his sniffed loop round Bloodhoof Village.
-- Legion had four Kyles (93748 / 94002 / 94211 / 94281 = the four spots of TDB 12.1.0 and 4.4.2, a moving dog caught by
-- four sniffs), two wandering 7 yd and two standing. Both TDBs start path 188929 on every one of them from SmartAI and
-- respawn only 294149 (= 94281) after a feeding; MoP has one; Wowhead 2007-06-21 [+90] "runs fast in a wide circle past
-- the mailbox, the bonfire, Mull Thunderhorn". Kept: 94281 (TDB 294149). Path: TDB 188929 (36 running points, both TDBs),
-- started at node 8, the one after the spawn spot (between nodes 7 and 8). The event script is npc_kyle_frenzied (C++).
-- The texts are Legion's creature_text 23616 groups 0-2 (broadcast texts 22068-22070): CreatureTextMgr reads the texts of the
-- guid's entry (23616) even after UpdateEntry(23622), and the sender name follows the current entry ("Kyle the Friendly").
-- Removes Legion: creature 93748, 94002, 94211 (23616 duplicates; no addon, pool, formation, event or guid SmartAI rows).
-- Overwrites Legion: creature 94281 MovementType 1 / spawndist 7 -> 2 / 0. Adds a guid creature_addon for 94281 (path; it
-- replaces the template addon, so the template's bytes2 1 is repeated).
DELETE FROM `creature` WHERE `guid` IN (93748,94002,94211) AND `id`=23616;
UPDATE `creature` SET `MovementType`=2, `spawndist`=0 WHERE `guid`=94281 AND `id`=23616;
DELETE FROM `creature_addon` WHERE `guid`=94281;
INSERT INTO `creature_addon` (`guid`,`path_id`,`mount`,`bytes1`,`bytes2`,`emote`,`auras`) VALUES (94281,94281,0,0,1,0,NULL);
DELETE FROM `waypoint_data` WHERE `id`=94281;
INSERT INTO `waypoint_data` (`id`,`point`,`position_x`,`position_y`,`position_z`,`orientation`,`delay`,`delay_chance`,`move_type`,`speed`,`action`,`action_chance`,`entry`,`wpguid`) VALUES
(94281,1,-2367.83,-425.967,-9.38671,0,0,0,1,0,0,100,0,0), -- TDB 188929 node 8
(94281,2,-2355.15,-413.835,-9.75652,0,0,0,1,0,0,100,0,0), -- TDB 188929 node 9
(94281,3,-2345.39,-403.032,-8.87064,0,0,0,1,0,0,100,0,0), -- TDB 188929 node 10
(94281,4,-2338.73,-387.213,-7.97681,0,0,0,1,0,0,100,0,0), -- TDB 188929 node 11
(94281,5,-2330.27,-374.08,-8.37519,0,0,0,1,0,0,100,0,0), -- TDB 188929 node 12
(94281,6,-2314.64,-365.663,-9.41672,0,0,0,1,0,0,100,0,0), -- TDB 188929 node 13
(94281,7,-2295.45,-360.874,-9.42468,0,0,0,1,0,0,100,0,0), -- TDB 188929 node 14
(94281,8,-2279.85,-357.148,-9.42468,0,0,0,1,0,0,100,0,0), -- TDB 188929 node 15
(94281,9,-2263.83,-363.376,-9.42468,0,0,0,1,0,0,100,0,0), -- TDB 188929 node 16
(94281,10,-2248.52,-370.238,-9.42468,0,0,0,1,0,0,100,0,0), -- TDB 188929 node 17
(94281,11,-2226.43,-386.156,-9.42468,0,0,0,1,0,0,100,0,0), -- TDB 188929 node 18
(94281,12,-2232.14,-416.578,-9.42205,0,0,0,1,0,0,100,0,0), -- TDB 188929 node 19
(94281,13,-2247.29,-439.615,-9.42475,0,0,0,1,0,0,100,0,0), -- TDB 188929 node 20
(94281,14,-2252.91,-448.416,-9.09973,0,0,0,1,0,0,100,0,0), -- TDB 188929 node 21
(94281,15,-2257.71,-455.921,-8.15442,0,0,0,1,0,0,100,0,0), -- TDB 188929 node 22
(94281,16,-2271.66,-475.713,-7.80418,0,0,0,1,0,0,100,0,0), -- TDB 188929 node 23
(94281,17,-2293.85,-483.264,-7.86093,0,0,0,1,0,0,100,0,0), -- TDB 188929 node 24
(94281,18,-2302.71,-490.694,-7.92982,0,0,0,1,0,0,100,0,0), -- TDB 188929 node 25
(94281,19,-2306.74,-494.585,-8.44247,0,0,0,1,0,0,100,0,0), -- TDB 188929 node 26
(94281,20,-2324.17,-516.494,-9.32393,0,0,0,1,0,0,100,0,0), -- TDB 188929 node 27
(94281,21,-2340.11,-535.209,-9.2326,0,0,0,1,0,0,100,0,0), -- TDB 188929 node 28
(94281,22,-2357.69,-538.25,-9.158,0,0,0,1,0,0,100,0,0), -- TDB 188929 node 29
(94281,23,-2372.68,-528.41,-9.15687,0,0,0,1,0,0,100,0,0), -- TDB 188929 node 30
(94281,24,-2391.28,-518.477,-8.4459,0,0,0,1,0,0,100,0,0), -- TDB 188929 node 31
(94281,25,-2404.81,-514.866,-7.4283,0,0,0,1,0,0,100,0,0), -- TDB 188929 node 32
(94281,26,-2418.06,-510.431,-6.09458,0,0,0,1,0,0,100,0,0), -- TDB 188929 node 33
(94281,27,-2431.22,-505.672,-6.06301,0,0,0,1,0,0,100,0,0), -- TDB 188929 node 34
(94281,28,-2443.9,-499.738,-7.60161,0,0,0,1,0,0,100,0,0), -- TDB 188929 node 35
(94281,29,-2462.4,-488.247,-9.27003,0,0,0,1,0,0,100,0,0), -- TDB 188929 node 36
(94281,30,-2454.94,-482.136,-8.97948,0,0,0,1,0,0,100,0,0), -- TDB 188929 node 1
(94281,31,-2445.34,-476.395,-8.92086,0,0,0,1,0,0,100,0,0), -- TDB 188929 node 2
(94281,32,-2433.79,-468.785,-9.20522,0,0,0,1,0,0,100,0,0), -- TDB 188929 node 3
(94281,33,-2422.01,-460.858,-9.1759,0,0,0,1,0,0,100,0,0), -- TDB 188929 node 4
(94281,34,-2407.47,-451.07,-8.70993,0,0,0,1,0,0,100,0,0), -- TDB 188929 node 5
(94281,35,-2395.98,-443.42,-8.42222,0,0,0,1,0,0,100,0,0), -- TDB 188929 node 6
(94281,36,-2383.8,-436.212,-8.78844,0,0,0,1,0,0,100,0,0); -- TDB 188929 node 7
