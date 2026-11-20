-- Searing Gorge: the Thorium Brotherhood Lookouts hold their posts, and the Dark Iron Bullets crates come back after two minutes.
-- Legion before [V]: the six Lookouts 14622 (178306-178311; two on the tower tops at z 324.6 / 326.9) wandered 3 yd; the 14 crates
-- 206659 respawned after 300 s. Already as the sources in Legion (no change): Lookout faction 2364, Gavan Crunchore's Jeweler's Kit
-- 20815 and Virtuoso Inking Set 39505, no item 10000 on Margol.
-- Sourced: both TDBs (Lookouts idle; crates 120 s), MoP 76351490.
-- Replaces: creature 178306-178311 MovementType 1 / spawndist 3 (-> 0 / 0); gameobject 206659 spawntimesecs 300 (-> 120).
UPDATE `creature` SET `MovementType`=0, `spawndist`=0 WHERE `id`=14622 AND `guid` IN (178306,178307,178308,178309,178310,178311);
UPDATE `gameobject` SET `spawntimesecs`=120 WHERE `id`=206659 AND `map`=0 AND `zoneId`=51;
