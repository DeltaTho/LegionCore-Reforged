-- Durotar: Sergeant Curtis (5809), the Cataclysm rare of Tiragarde Keep, is spawned upstairs in the keep.
-- Legion has his template and both TDBs' two SmartAI rows (Leaping Cleave on aggro, Ticking Time Bomb in combat) but no spawn
-- anywhere. Sourced: wiki "4.0.3a: replaced Watch Commander Zalaphil"; comment 2011-09-29 [+3] on 25173: "He's upstairs in the
-- keep. In the room with him is a Northwatch Marine patrol, and the semi-rare npc 5809 (spawntime ~1-2 hours)". Neither TDB
-- spawns him (the sniffs missed rares). OURS: the position (LoA's MoP spawn 252648, -254.191,-5094.44,41.4301, ~17 yd from
-- Legion's Palliter 80265 on the same floor) and the respawn, 5400 s from the comment's "~1-2 hours". Guid from scope C's
-- range.
DELETE FROM `creature` WHERE `guid` = 146974400;
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseMask`, `PhaseId`, `modelid`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `spawndist`, `MovementType`) VALUES
(146974400, 5809, 1, 14, 372, 1, 1, '', 0, 0, -254.191, -5094.44, 41.4301, 6.23082, 5400, 0, 0);
