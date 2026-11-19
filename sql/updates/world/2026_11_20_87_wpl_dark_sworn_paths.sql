-- Western Plaguelands: the Dark-Sworn warlocks and enforcers at Caer Darrow walk their short paths instead of standing still.
-- Legion: spawns 370393-370397 (Dark-Sworn Warlock 109601 x2, Dark-Sworn Enforcer 109603 x3, phase 6937, Legion's warlock
-- class content) have MovementType 2 but no creature_addon row, so no path_id: WaypointMovementGenerator::LoadPath reads the
-- path from the addon only and finds path 0. Their paths exist in waypoint_data under each spawn's guid (4-8 points from the
-- spawn spot), Legion's own convention (8035 of 9666 creature_addon path_ids equal the guid).
-- Sourced: Legion's own waypoint_data 370393-370397; TDB has no spawn of these 7.x entries. Ours: linking them; bytes and auras
-- as their creature_template_addon (all 0).
-- Legion rows: none removed or overwritten (no creature_addon row exists for these guids).
DELETE FROM `creature_addon` WHERE `guid` IN (370393,370394,370395,370396,370397);
INSERT INTO `creature_addon` (`guid`,`path_id`,`mount`,`bytes1`,`bytes2`,`emote`,`auras`) VALUES
(370393,370393,0,0,0,0,''),
(370394,370394,0,0,0,0,''),
(370395,370395,0,0,0,0,''),
(370396,370396,0,0,0,0,''),
(370397,370397,0,0,0,0,'');
