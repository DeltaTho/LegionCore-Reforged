-- Twilight Highlands: no Injured Razor Hill Grunt lying at Dragonmaw Port, a continent away from Razor Hill.
--
-- Legion's creature 152632 (entry 39270 Injured Razor Hill Grunt) stood on map 0, zone 4922, area 5136 at
-- (-4086.69, -6434.96, 42.187), next to two Badly / Critically Injured Soldiers (152887 / 152595). The grunt is Durotar's
-- Loss Reduction (25179) NPC: there it offered the quest and could be "rescued" for its credit, far from the quest's hub.
-- Neither TDB (4.4.2, 12.1) has a 39270 spawn anywhere but the 16 Durotar spots, which Legion already has (80068-80188), and
-- TDB 12.1 has nothing of the kind within 30 yd of this spot. Nothing else refers to this guid (creature_addon, smart_scripts,
-- formations, game_event, pool, linked_respawn, conversation, waypoint and movement tables checked).
DELETE FROM `creature` WHERE `guid` = 152632 AND `id` = 39270;
