-- Burning Steppes: each delivered package appears beside its Blackrock commander, not at the player's feet.
--
-- What was wrong in Legion: the deliveries' reward spells 90374 Summon Slider Cider-Marinated Meat, 90375 Summon Clear Glass Orb
-- and 90376 Summon Bag of Sleeping Flamekin summon their personal object (effect 171, objects 207159 / 207161 / 207160, 60 s)
-- at TARGET_DEST_DB (17), and Legion had no spell_target_position rows for them, so the object appeared where the player stood
-- (Spell::EffectSummonObject uses the caster's spot when the spell has no destination).
-- What the player sees now: Thorg'izog's meat on the ground beside him in Firegut Furnace, Neeralak's bag in the Skull Warren,
-- Xi'lun's orb atop Dreadmaul Rock, for a minute.
-- Sourced: TDB 12.1 and TDB 4.4.2 spell_target_position (identical positions; orientation NULL there, mop_world's taken).
-- Legion-only finding (no MoP commit: mop_world always had these rows).
-- Legion rows removed or overwritten: none (no rows for these ids).
-- Idempotent: DELETE + INSERT.

DELETE FROM `spell_target_position` WHERE `id` IN (90374, 90375, 90376);
INSERT INTO `spell_target_position` (`id`, `target_map`, `target_position_x`, `target_position_y`, `target_position_z`, `target_orientation`) VALUES
(90374, 0, -7836.91, -2565.55, 125.519, 2.0357),
(90375, 0, -7878.03, -2661.36, 222.49, 2.4583),
(90376, 0, -7984.35, -2669.51, 158.621, 5.77269);
