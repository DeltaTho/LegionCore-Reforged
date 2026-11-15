-- Hillsbrad Foothills, the Sludge Fields: the risen laborers no longer stand two to five on one spot.
-- Legion (like both TDBs, whose sniff recorded the same spawn points several times, a point seen as a farmer in one session and
-- a peasant in another) had: three Risen Hillsbrad Peasants and two Farmers on one spot (-501.1,-132.2: peasants 130753 / 131256
-- / 131257, farmers 131016 / 131258), three Peasants on another (-506.5,-135.1: 131017 / 131136 / 131255), and a Peasant and a
-- Farmer on the very same coordinates at four more spots (130861 / 131014, 131143 / 131236, 131130 / 131133, 131144 / 131372).
-- One laborer stays per spot: 130753 at the first, 131017 at the second, the lower guid at the four pairs. Left: the farmer 131015,
-- 1.02 yd from 131017, as its own spot. Checked on world_legion 2026-11-16: none of the removed or kept laborers has an addon,
-- pool, game_event, formation, linked_respawn, waypoint, guid-keyed smart_scripts or script row; 47859/47861 have no SmartAI.
-- Ours, as on MoP (b26b3eb6, one of each pair, its own guids; where the sniff has both entries on a spot the choice is arbitrary).
DELETE FROM `creature` WHERE `guid` IN (131256,131257,131136,131255,131133,131372) AND `id`=47861;
DELETE FROM `creature` WHERE `guid` IN (131258,131016,131014,131236) AND `id`=47859;
