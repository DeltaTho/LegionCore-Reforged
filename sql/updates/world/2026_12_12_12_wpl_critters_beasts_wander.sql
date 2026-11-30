-- Western Plaguelands: the Rabbits, Squirrels, Toads and the Plague beasts (Diseased Black Bear/Wolf, Venom Mist and Plague
-- Lurkers, Black Rats) wander instead of standing frozen.
-- Cause: these spawns on map 0 had MovementType 0 / spawndist 0 (none has a creature_addon, path, formation, pool, event, linked
-- respawn or guid SmartAI). Sources, per the lesson sweep (internal notes lesson-sweep.md, W3/W4):
--  - 721 Rabbit, 1412 Squirrel, 1420 Toad: TDB 4.4.2 and 12.1 move all of them at our spots (wander 15 / 20 / 8; 10 yd
--    cap here); AzerothCore the same.
--  - 1815, 1817, 1822, 1824, 2110: TDBs static, AzerothCore moves 100% (2110 41/43). Nearest AzerothCore spawn within 25 yd
--    (min 5), else the entry's most common AzerothCore distance, capped at 10.
-- Not done: 44473-44476 (Shaggy Black Bear, Whitetail Fox, Brownfeather Hawk, Bullmastiff): only MoP moves them.
-- Rabbit 721: 10 spawns, 10 yd
UPDATE `creature` SET `MovementType`=1,`spawndist`=10 WHERE `id`=721 AND `map`=0 AND `MovementType`=0 AND `spawndist`=0 AND `guid` IN
(137374,137391,137482,137982,138030,138163,138189,138220,138234,138299);
-- Squirrel 1412: 9 spawns, 10 yd
UPDATE `creature` SET `MovementType`=1,`spawndist`=10 WHERE `id`=1412 AND `map`=0 AND `MovementType`=0 AND `spawndist`=0 AND `guid` IN
(137355,137475,137562,137563,137917,138149,138291,138298,138310);
-- Toad 1420: 3 spawns, 8 yd
UPDATE `creature` SET `MovementType`=1,`spawndist`=8 WHERE `id`=1420 AND `map`=0 AND `MovementType`=0 AND `spawndist`=0 AND `guid` IN
(130205,138327,366031);
-- Diseased Black Bear 1815: 8 spawns, 10 yd
UPDATE `creature` SET `MovementType`=1,`spawndist`=10 WHERE `id`=1815 AND `map`=0 AND `MovementType`=0 AND `spawndist`=0 AND `guid` IN
(137329,137332,137334,137358,137360,137361,137370,137376);
-- Diseased Black Bear 1815: 2 spawns, 5 yd
UPDATE `creature` SET `MovementType`=1,`spawndist`=5 WHERE `id`=1815 AND `map`=0 AND `MovementType`=0 AND `spawndist`=0 AND `guid` IN
(137338,137380);
-- Diseased Wolf 1817: 21 spawns, 10 yd
UPDATE `creature` SET `MovementType`=1,`spawndist`=10 WHERE `id`=1817 AND `map`=0 AND `MovementType`=0 AND `spawndist`=0 AND `guid` IN
(137560,137561,137659,137693,137694,138094,138137,138138,138183,138217,138314,138317,138319,138341,138344,138346,138350,138351,138370,138371,138420);
-- Diseased Wolf 1817: 1 spawns, 5 yd
UPDATE `creature` SET `MovementType`=1,`spawndist`=5 WHERE `id`=1817 AND `map`=0 AND `MovementType`=0 AND `spawndist`=0 AND `guid` IN
(137661);
-- Venom Mist Lurker 1822: 9 spawns, 10 yd
UPDATE `creature` SET `MovementType`=1,`spawndist`=10 WHERE `id`=1822 AND `map`=0 AND `MovementType`=0 AND `spawndist`=0 AND `guid` IN
(137565,137657,137698,138103,138106,138128,138178,138296,138326);
-- Plague Lurker 1824: 20 spawns, 10 yd
UPDATE `creature` SET `MovementType`=1,`spawndist`=10 WHERE `id`=1824 AND `map`=0 AND `MovementType`=0 AND `spawndist`=0 AND `guid` IN
(137556,137558,137663,138019,138104,138129,138228,138229,138266,138267,138268,138270,138297,138300,138301,138308,138309,138311,138324,138325);
-- Plague Lurker 1824: 1 spawns, 5 yd
UPDATE `creature` SET `MovementType`=1,`spawndist`=5 WHERE `id`=1824 AND `map`=0 AND `MovementType`=0 AND `spawndist`=0 AND `guid` IN
(138230);
-- Black Rat 2110: 50 spawns, 10 yd
UPDATE `creature` SET `MovementType`=1,`spawndist`=10 WHERE `id`=2110 AND `map`=0 AND `MovementType`=0 AND `spawndist`=0 AND `guid` IN
(137367,137396,137398,137529,137569,137600,137696,137697,137837,137841,137847,137900,137915,137965,137967,138093,138120,138122,138123,138124,138125,138127,138143,138174,138176,138188,138190,138216,138231,138335,138352,138353,138358,138364,138366,138376,138377,138393,138395,138419,138438,138448,138450,138451,138452,366032,366036,366037,366053,366059);
