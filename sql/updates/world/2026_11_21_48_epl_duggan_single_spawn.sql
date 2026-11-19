-- Eastern Plaguelands: Duggan Wildhammer (10817), a rare, is no longer up twice on one spot near Crown Guard Tower.
-- Legion has two spawns of him 1 yd apart (126404 at 2038.0 -3740.19, respawn 120 s; 344380 at 2038.81 -3740.8, respawn
-- 180 s: UWOW's second spawn layer, port-traps section 5 "Hillsbrad"), neither pooled, no addon, event or formation.
-- Sourced: MoP 84c255d0 (a rare is up once at a time; both TDBs spawn him once there). The other three rares of that commit
--   need nothing in Legion (Zul'Brin and Darkscythe have one spawn each; factions 16 / 21 / 16 are already as both TDBs).
-- Removes: creature 344380 (the later-layer copy) and any creature_addon row of it (none today).
DELETE FROM `creature_addon` WHERE `guid`=344380;
DELETE FROM `creature` WHERE `guid`=344380 AND `id`=10817;
