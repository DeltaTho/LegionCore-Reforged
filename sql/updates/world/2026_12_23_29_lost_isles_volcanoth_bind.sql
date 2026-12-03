-- The Lost Isles, Lost Caldera (24958 Volcanoth!): the quest reward binds the hearthstone in the lair.
--
-- The Volcanoth! reward binds the hearthstone in the lair: RewardSpell 74103 is BIND with TargetB DEST_DB, and Legion
--    has no spell_target_position for it, so Spell::EffectBind logs "unknown teleport coordinates" and binds nothing.
--    Sourced: TDB 4.4.2 spell_target_position 74103 (648, 1176.66, 1090.84, 118.859); Wowhead "Volcanoth!: Quest Complete".
DELETE FROM `spell_target_position` WHERE `id` = 74103;
INSERT INTO `spell_target_position` (`id`, `target_map`, `target_position_x`, `target_position_y`, `target_position_z`, `target_orientation`) VALUES
(74103, 648, 1176.66, 1090.84, 118.859, 0);
