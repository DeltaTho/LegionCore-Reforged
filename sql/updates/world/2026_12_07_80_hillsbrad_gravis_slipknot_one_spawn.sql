-- Hillsbrad Foothills: Gravis Slipknot 14221 is one rare again, not two.
-- Cause: world_legion had him twice, 131071 (659.842 -884.845) and 344277 (684.42 -847.68, respawn 180 s, static). 131071
-- walks AzerothCore's path 1310710 since 2026_12_07_34, and 344277 stands exactly on node 16 of it (AzerothCore node 3): the
-- sniff caught the one walking Gravis at two points of his path. TDB 4.4.2 and 12.1 have him once.
-- Do-no-harm: no row anywhere in world_legion refers to 344277 besides its creature row (every *guid* column checked:
-- creature_addon, pool_creature, game_event_creature, creature_formations, linked_respawn, smart_scripts -344277 and as
-- target, conditions); no reference in src/ (sql/base only holds the spawn itself).

DELETE FROM `creature` WHERE `guid`=344277 AND `id`=14221;
