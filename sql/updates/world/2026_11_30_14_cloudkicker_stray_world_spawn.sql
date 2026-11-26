-- Sky-Captain Cloudkicker (25077) <The Thundercaller>, captain of the Orgrimmar - Undercity zeppelin: remove the stray world
-- copy hanging in the air over Tirisfal Glades (guid 134824, map 0, 1983.77, 597.584, 139.287; seen in game with .npc info).
-- He is a transport passenger: Legion already spawns him aboard The Thundercaller (gameobject 164871, transport map 591) as
-- guid 11800047 at -19.6886, -8.17058, -14.3765, the same row as TDB 12.1.0 / TDB 4.4.2 (guid 142787) and mop_world
-- (guid 149070). None of those has a map-0 spawn, and none of the other Thundercaller crew has a world copy, so 134824 is
-- a leftover from the base DB (a passenger written down at world coordinates). Nothing else references the guid.
DELETE FROM `creature_addon` WHERE `guid` = 134824;
DELETE FROM `creature` WHERE `guid` = 134824 AND `id` = 25077 AND `map` = 0;
