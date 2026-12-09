-- Azshara: the three single-spawn elite kill objectives are back sooner.
--
-- What the player sees: Lord Kassarus (Head of the Snake 14484) stands again two and a half minutes after his death
-- instead of seven, Lady Silisthra and Lady Vesthra (Sisters of the Sea 14295) after two and a half minutes instead of
-- four (about a minute and a half when looted at once).
-- The core adds the corpse time to the spawn time (Creature::setDeathState), and an elite's corpse lies 120 s in the open
-- world (Creature::Create). Legion has no SET_CORPSE_DELAY action, so only the spawn time is changed.
-- Ours: the numbers (no source gives a respawn time). Legion's own guids, checked by entry and position 2026-12-08.
UPDATE `creature` SET `spawntimesecs` = 30 WHERE (`guid` = 250489 AND `id` = 36822) OR (`guid` = 98786 AND `id` = 35880)
  OR (`guid` = 98782 AND `id` = 35881);
