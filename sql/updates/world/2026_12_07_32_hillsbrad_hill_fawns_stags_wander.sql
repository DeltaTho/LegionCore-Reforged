-- Hillsbrad Foothills: the Hill Fawns 48187 and Hill Stags 48184 graze and wander instead of standing frozen.
-- Cause: all 23 fawns and 15 stags had MovementType 0 / spawndist 0, no addon path, formation or pool. TDB 4.4.2 and 12.1 hold
-- the same spots, static: the sniff's positions only, the same as the Wild Horses (2026_12_05_99) and Foothill Stalkers
-- (2026_12_06_50) that the play-test showed should roam.
-- Sources: MoP (mop_world) moves every one of its 52 fawns (32 random wander, 20 on paths, e.g. 176655 with 12 nodes) and 16
-- stags (13 wander, 3 paths). Its spots differ from the sniffed ones, so its paths are not ported; the wander is. The other deer
-- of the zone, Deer 883 (72 of 74 spawns), wander 5 yd here, as the Foothill Stalkers do.
-- Change: MovementType 1, spawndist 5 for the zone's fawns and stags.
-- A Fighting Chance 28495: the fawn's SmartAI (spell hit by the wand 90679, phase 1 rows 11/12, Fawnplode on death, evade home
-- rows 9/10) has no movement action and only works in combat or from the phase-1 1 s timer, which takes over from the
-- random movement as an attack would; an evading fawn goes home to its spawn point as before. Wandering fawns (faction 974
-- "Monster, Prey") will now and then pass a wandering Foothill Stalker (973, an enemy of 974) and be attacked: the factions
-- intend it, and they respawn (check in game that the herd is not thinned too much for 28495).

UPDATE `creature` SET `MovementType`=1,`spawndist`=5 WHERE `id`=48187 AND `guid` IN
(130154,130288,130289,130290,130443,130444,130507,130509,130510,130529,130532,130602,130603,130606,130625,130691,130739,130740,
130754,130758,130850,130854,130855);

UPDATE `creature` SET `MovementType`=1,`spawndist`=5 WHERE `id`=48184 AND `guid` IN
(130153,130287,130445,130527,130530,130531,130604,130607,130608,130624,130737,130738,130756,130856,131028);
