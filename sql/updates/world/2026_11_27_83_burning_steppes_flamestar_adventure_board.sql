-- Burning Steppes: the Adventure Board at Flamestar Post stands all year (Adventurers Wanted: Blackrock Depths 28069 for the Horde),
-- not only during Winter Veil.
-- Legion: gameobject 101 (207303, -8071.5,-999.0) is the board; game_event_gameobject (eventEntry 2 Winter Veil, guid 101) ties it
-- to Winter Veil. A guid collision: every other Winter Veil object of the zone is a decoration (187235 x6), and the board is in no
-- event in TDB 12.1.0 (212219, same spot) or on MoP. The Alliance board 207304 (Morgan's Vigil, 28068) is in no event.
-- Legion rows removed: game_event_gameobject (2, 101). No other gameobject has guid 101 (primary key).
DELETE FROM `game_event_gameobject` WHERE `eventEntry`=2 AND `guid`=101;
