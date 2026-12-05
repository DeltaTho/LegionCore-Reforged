-- Northern Barrens: Mankrik stands at the Crossroads all year, so Consumed by Hatred (899) can be started and handed in.
-- Legion: his only spawn, creature 85767 (238.936,-2967.85), is bound to Winter Veil by game_event_creature (2, 85767),
-- so outside the event (about 348 days a year) he is not in the world and 899 has no giver or ender (smoke run 1, Z1).
-- Source: TDB 12.1 and 4.4.2 have him on the same spot (guid 303748) with no game_event_creature row; mop_world 262409
-- has none. No second (Winter Veil or other) Mankrik spawn exists in Legion, so nothing replaces this one.
-- Removes exactly Legion's game_event_creature row (eventEntry 2, guid 85767).
DELETE FROM `game_event_creature` WHERE `eventEntry` = 2 AND `guid` = 85767;
