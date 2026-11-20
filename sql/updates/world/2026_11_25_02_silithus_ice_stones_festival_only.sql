-- Silithus, Midsummer: the Ice Stones stand only during the festival, and the Glacial Lieutenant comes only from them.
-- Legion: stones 51531-51533 (188148-188150) stand all year (no game_event_gameobject row), while every other zone's Ice Stone
-- in Legion is event 1 (188137, 188138, 188142-188147, 188151-188154: read 2026-11-20); a static Glacial Lieutenant 26215
-- (388037, event 1) stands at (-6312.41 290.729) for the whole festival. Neither TDB 12.1 nor 4.4.2 spawns a static
-- Lieutenant (26214-26216): they come only from the stones (TDB action lists 18814800-18815000). Same as the Searing Gorge
-- fix (2026_11_24_61, which removed static 388038).
-- [I] Event gating of the stones: Legion's own pattern for all other stones; TDB has no spawn of 188148-188150 to compare.
-- Legion rows removed: creature 388037 (26215) and its game_event_creature row (1, 388037). Check first: no addon/SmartAI/
-- formation/pool for 388037 (legion_impact lists only these two).
DELETE FROM `game_event_creature` WHERE `guid`=388037 AND `eventEntry`=1;
DELETE FROM `creature` WHERE `guid`=388037 AND `id`=26215;
DELETE FROM `game_event_gameobject` WHERE `guid` IN (51531,51532,51533);
INSERT INTO `game_event_gameobject` (`eventEntry`,`guid`) VALUES (1,51531),(1,51532),(1,51533);
