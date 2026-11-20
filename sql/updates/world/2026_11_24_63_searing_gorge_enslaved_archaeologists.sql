-- Searing Gorge, the Slag Pit dig: six Enslaved Archaeologists at their six posts instead of a pile of ten at the dig.
-- Legion: 16 spawns of 8402: four stand on TDB posts (178854, 179140, 179141, 179143), ten stand within 5 yd of each other at
-- the dig around (-6460,-1251) (the TDB's commuters caught there by the sniff; seven same-entry pairs under 2 yd), and two more
-- (179039, 179138) stand off any post. No quest names 8402; none of them has an addon, pool, event, formation, linked respawn,
-- guid SmartAI row or condition.
-- Sourced: TDB 4.4.2 = 12.1.0 have six (359533-359538), each on a home post. Their SmartAI commute to the dig with emote 69
-- (TDB 8402 rows 6-35 on paths 2876264x-2876304x) is not ported: Legion has no path or action list for them and they keep
-- Legion's wander at their posts (ours, as MoP 82a01ba1 left them idle at home).
-- Legion rows removed: creature 178855 178856 178857 178858 178865 179038 179045 179047 179049 179050 (the pile at the dig).
-- Overwritten: creature 179138 and 179039 position -> TDB posts 359534 and 359535 (they had no post).
DELETE FROM `creature` WHERE `id`=8402 AND `guid` IN (178855,178856,178857,178858,178865,179038,179045,179047,179049,179050);
UPDATE `creature` SET `position_x`=-6422.56, `position_y`=-1234.26, `position_z`=180.939, `orientation`=3.61864 WHERE `guid`=179138 AND `id`=8402;
UPDATE `creature` SET `position_x`=-6432.58, `position_y`=-1215.31, `position_z`=180.799, `orientation`=4.07113 WHERE `guid`=179039 AND `id`=8402;
