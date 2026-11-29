-- Echo Isles, Darkspear Hold: Vol'jin's visions (Garrosh, Vol'jin, Thrall) hang in the smoke above the brazier instead of
-- standing on the floor below the firepit. Their spots are sniffed at Z 25.3-25.5; without a Flight row the core's movement
-- update puts them on the ground (Creature::UpdateMovementFlags). Ours (the TDB spawns them statically), as MoP f0d947ee
-- (user report 2026-11-24). Legion schema: no Chase column.
DELETE FROM `creature_template_movement` WHERE `CreatureId` IN (38938, 38939, 38953);
INSERT INTO `creature_template_movement` (`CreatureId`, `Ground`, `Swim`, `Flight`, `Rooted`, `Random`, `InteractionPauseTimer`) VALUES
(38938, 1, 0, 1, 0, 0, NULL),
(38939, 1, 0, 1, 0, 0, NULL),
(38953, 1, 0, 1, 0, 0, NULL);
