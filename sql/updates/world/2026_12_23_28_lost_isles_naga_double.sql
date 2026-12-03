-- The Lost Isles, 24858 / 24859 / 24864 naga ruins: a Vashj'elan Siren stands inside a Vashj'elan Warrior.
-- What the player sees: two naga on one point in the ruins west of the Town-In-A-Box (544.2 1908.8 12.9); one pull
-- brings both.
-- Legion today: Warrior 38359 guid 240987 and Siren 38360 guid 241052 on the same coordinates and orientation, both
-- phaseMask 2048, both wander 5 yd. No addon, formation, pool, linked respawn, game event or guid SmartAI on either (V).
-- TDB 12.1.0 has no spawn of either entry within 22 yd of the point (nearest: Warrior 392693 at 22.6 yd, phase 180) and 34
-- Sirens in phase 180; Legion has 35 Sirens at 2048. Removing the Siren copy gives 34, as TDB; the Warrior stays.
-- No naga hatchling stands within 30 yd of the point (V), so npc_naga_hatchling's 25 yd Siren guard check is not affected.
-- Idempotent: delete by guid AND id AND position.
DELETE FROM `creature` WHERE `guid` = 241052 AND `id` = 38360 AND `map` = 648 AND `phaseMask` = 2048
  AND ABS(`position_x` - 544.233) < 0.01 AND ABS(`position_y` - 1908.75) < 0.01;
DELETE FROM `creature_addon` WHERE `guid` = 241052 AND NOT EXISTS (SELECT 1 FROM (SELECT `guid` FROM `creature` WHERE `guid` = 241052) AS c);
