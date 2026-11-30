-- Mulgore: the Grimtotem at the three wells of the Earthmother chain (Stragglers at Winterhoof, Vagabonds and Defilers at
-- Thunderhorn) scale with the zone (4-20) like the zone's other mobs instead of fighting at their fixed levels 5-7.
-- Legion today: 36825 / 36827 / 36828 (13 / 10 / 6 spawns, all hostile, SmartAI) have no creature_template_scaling row while 67 of
-- the zone's 137 spawned entries do; legion_lint L9 skipped the zone (share 49 % < 50 %).
-- Sourced: port-traps section 4 (7.3.5 old-world mobs scale with their zone; retail sniffs b52c927c); the range 4-20 is Legion's
-- own on every scaled Mulgore mob (Prairie Wolf 2958, Orno Grimtotem 36931 ...). Same pattern as scope D's 2026_12_20_73.
-- Nothing of Legion's is removed (no rows existed). Idempotent.
DELETE FROM `creature_template_scaling` WHERE `Entry` IN (36825, 36827, 36828);
INSERT INTO `creature_template_scaling` (`Entry`, `LevelScalingMin`, `LevelScalingMax`, `LevelScalingDeltaMin`, `LevelScalingDeltaMax`, `LevelScalingDuration`) VALUES
(36825, 4, 20, 0, 0, 0), (36827, 4, 20, 0, 0, 0), (36828, 4, 20, 0, 0, 0);
