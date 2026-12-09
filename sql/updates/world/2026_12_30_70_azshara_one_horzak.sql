-- Azshara: one Horzak Zignibble at the Orgrimmar Rocketway Exchange instead of two.
--
-- What the player sees: a single Horzak. Legion had two unphased spawns 21 yd apart (201881 at 2954.7 -4998.5 and
-- 250493 at 2948.4 -4977.7), both offering his quests. TDB 12.1 and MoP have one, at 2945.5 -4980.3: 250493 is the one
-- 4 yd from it and stays. 201881 has no addon, guid script, pool, formation or event row (checked 2026-12-08).
DELETE FROM `creature_addon` WHERE `guid` = 201881;
DELETE FROM `creature` WHERE `guid` = 201881 AND `id` = 35091;
