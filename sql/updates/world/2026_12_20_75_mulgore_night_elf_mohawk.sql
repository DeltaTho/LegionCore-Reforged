-- Mulgore: the night elf camp on the plain west of Camp Narache (-2950,205) - Night Elf Mohawk, a Mighty Frostsaber, a tent and a
-- stool, up all year - is gone.
-- Legion today: 31111 (167368), 36778 (167371), tent 201388 (50469), stool 182077 (50878) with no game event, the only spawns of
-- either creature anywhere in world_legion; 31111's SmartAI also uses id 0 twice (legion_lint L21).
-- Sourced: neither TDB 12.1 nor TDB 4.4.2 spawns 31111 / 36778 / 201388 / 182077 anywhere; in MoP they were game event 73
-- "Night Elf Mohawk" (a Wrath-era one-off) and MoP removed the Mulgore camp.
-- Ours: the delete (the entry's SmartAI rows stay: nothing spawns 31111 after this, so L21 has no effect in the world).
-- Rechecked 2026-11-30: no addon, pool, game event, formation or guid SmartAI row ties to these spawns.
DELETE FROM `creature` WHERE `guid` IN (167368,167371) AND `id` IN (31111,36778);
DELETE FROM `gameobject` WHERE `guid` IN (50469,50878) AND `id` IN (201388,182077);
