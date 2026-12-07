-- Lost Isles: a goblin kept 68327 "Infrared = Infradead: Heat Signature Aura - Humanoid (80%)" for good, glowing through
-- every later session. 68327 is not only a creature aura: 67852 (the phase 171 aura of spell_area 4720, quests 14237
-- Forward Movement to 14326 Meet Me Up Top) has two effects in the 7.3.5 DB2, the phase aura and FORCE_CAST 68327 on the
-- caster, so that players in that phase show up in each other's Infrared Heat Focals (69303). 68327 has no duration and
-- nothing tied it to 67852: when 14326 was handed in 67852 went, 68327 stayed, and as an own-cast permanent aura it was
-- saved to character_aura and loaded again at every login.
-- A spell_area row makes 68327 depend on 67852 (our own choice of mechanism; the pairing is the DB2's):
--   * Aura::HandleAuraSpecificMods removes it when 67852 goes and casts it when 67852 comes (autocast);
--   * Player::UpdateAreaDependentAuras removes it from a player without 67852 or outside the Lost Isles, at every
--     zone/area update and so at login: an aura already saved on a character drops by itself;
--   * Aura::CanBeSaved no longer saves it (auras with spell_area rows are not saved); 67852 is not saved either and
--     brings it back at login for a player still in the phase.
-- Creatures are not affected: their 68327 comes from creature(_template)_addon by AddAura, which checks no location,
-- and all 249 spawns that carry it stand in zone 4720, where the row fits a caster that is not a player.
DELETE FROM `spell_area` WHERE `spell` = 68327 AND `area` = 4720;
INSERT INTO `spell_area` (`spell`, `area`, `quest_start`, `quest_end`, `aura_spell`, `racemask`, `classmask`, `active_event`, `gender`, `autocast`, `quest_start_status`, `quest_end_status`) VALUES
(68327, 4720, 0, 0, 67852, 0, 0, 0, 2, 1, 64, 11);
