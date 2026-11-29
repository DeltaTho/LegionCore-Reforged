-- Hillsbrad Foothills, Glorious Harvest (28114): the Creeper Eggs 47203 ride the Infested Bear 47204 again (the user's choice,
-- 2026-11-29). Spawned on the bears' backs (2026_11_29_98) they could not keep up with a moving bear (2026_11_29_99 sent them
-- along with jitter, and some were never found). Seated, they move with the bear; the hotfixed seats (hotfixes 2026_12_05_10)
-- stand them upright on its back.

-- The 280 spawned eggs and their movement row go (2026_11_29_98 / _99).
DELETE FROM `creature` WHERE `guid` BETWEEN 146980000 AND 146980279 AND `id`=47203;
DELETE FROM `creature_template_movement` WHERE `CreatureId`=47203;

-- The bear's eight eggs as accessories again, as Legion had them before 2026_11_29_98 (minion: unsummoned with the corpse).
DELETE FROM `vehicle_template_accessory` WHERE `EntryOrAura`=47204;
INSERT INTO `vehicle_template_accessory` (`EntryOrAura`, `accessory_entry`, `seat_id`, `offsetX`, `offsetY`, `offsetZ`, `offsetO`, `minion`, `description`, `summontype`, `summontimer`) VALUES
(47204, 47203, 0, 0, 0, 0, 0, 1, 'Infested Bear', 6, 30000),
(47204, 47203, 1, 0, 0, 0, 0, 1, 'Infested Bear', 6, 30000),
(47204, 47203, 2, 0, 0, 0, 0, 1, 'Infested Bear', 6, 30000),
(47204, 47203, 3, 0, 0, 0, 0, 1, 'Infested Bear', 6, 30000),
(47204, 47203, 4, 0, 0, 0, 0, 1, 'Infested Bear', 6, 30000),
(47204, 47203, 5, 0, 0, 0, 0, 1, 'Infested Bear', 6, 30000),
(47204, 47203, 6, 0, 0, 0, 0, 1, 'Infested Bear', 6, 30000),
(47204, 47203, 7, 0, 0, 0, 0, 1, 'Infested Bear', 6, 30000);

-- They board with Creeper Egg 87978, which lasts through death (SPELL_ATTR3_DEATH_PERSISTENT), so they stay on a dead bear and
-- can still be harvested (as 2026_11_29_96). Friendly clickers only: a player cannot ride the bear.
DELETE FROM `npc_spellclick_spells` WHERE `npc_entry`=47204;
INSERT INTO `npc_spellclick_spells` (`npc_entry`, `spell_id`, `cast_flags`, `user_type`, `add_npc_flag`) VALUES
(47204, 87978, 1, 1, 1);
