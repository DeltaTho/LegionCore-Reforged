-- The Lost Isles: one Thrall in the vale. A second Thrall 36145 (guid 190664, 721 3774, area 4785) stood in phase 170 on
-- no TDB spot (TDB 12.1: one 36145, in the ship's cabin, 172); the cabin Thrall 190106 (mask 6) serves 14242 / 14326.
-- Deleted: no addon, formation, pool, event, linked respawn, SmartAI or script names guid 190664 (mask 1 would still show
-- him to a player with no phase aura, the layer 2026_12_24_11 removes).
DELETE FROM `creature` WHERE `guid` = 190664 AND `id` = 36145 AND `map` = 648;
