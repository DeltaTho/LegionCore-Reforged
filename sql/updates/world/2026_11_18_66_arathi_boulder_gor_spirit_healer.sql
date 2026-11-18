-- Arathi Highlands: the graveyard at Boulder'gor has one Spirit Healer, not two standing in each other.
-- Legion: two Spirit Healers 6491 stand 1.25 yd apart at the Boulder'gor graveyard: guid 145943 (respawn 600 s) on the TDB 4.4.2 /
-- 12.1.0 spot (-1346.91, -2046.51, 71.2412, their 259386) and guid 145926 (respawn 60 s) at (-1345.69, -2046.79, 71.1931). The zone's
-- two other healers (145934, 145944) are single and on their TDB spots.
-- Sourced: TDB 4.4.2 / 12.1.0 (one healer there). Ours: the copy off the sniffed spot is the one that goes.
-- Removes Legion rows: creature 145926 (no creature_addon, game_event, pool, formation, linked_respawn or per-guid smart_scripts rows).
DELETE FROM `creature` WHERE `guid`=145926 AND `id`=6491;
