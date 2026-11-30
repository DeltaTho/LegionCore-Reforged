-- Tirisfal Glades: Mindless Zombie 134010 loses a stale formation and wanders like the other Mindless Zombies.
-- Cause: creature_formations held two rows (leader 134010, members 132335 and 132368). Those members are creatures 37666 and
-- 37662 on map 631 (Icecrown Citadel), 3000+ yd from the zombie on map 0; a leader that can never gather its members. Nothing else
-- uses them: no other formation row, creature_addon, pool, SmartAI or C++ reference to either guid. 132335 and 132368 stay as
-- spawns; only the two formation rows go.
-- 134010 then gets what 2026_12_10_10 gave the other Mindless Zombies: TDB 12.1 has a Mindless Zombie 6.7 yd away with
-- MovementType 1 / wander_distance 10 (4.4.2 too; MoP moves them as well).
DELETE FROM `creature_formations` WHERE `leaderGUID`=134010 AND `memberGUID` IN (132335,132368);
UPDATE `creature` SET `MovementType`=1,`spawndist`=10 WHERE `id`=1501 AND `guid`=134010;
