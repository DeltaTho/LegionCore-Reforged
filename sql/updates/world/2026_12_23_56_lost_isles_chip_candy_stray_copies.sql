-- The Lost Isles: one Chip Endale in the Slave Pits building and one Candy Cane on her hill (stray copies removed).
-- 1. Chip Endale 343713 (phase 32768, 2478.9,2111, 22 yd from the on-spot 343714 at 2463.2,2132.1): two Chips stand in the building,
--    and both aggro on a player who is there for one of them. MoP has one Chip (372087, on the TDB spot). TDB 12.1 has two rows,
--    both on that one spot (a sniff of the same NPC or a spare), never two Chips 22 yd apart. The remaining Chip respawns in 120 s
--    (row 227). No creature_addon, formation, pool, event or guid SmartAI row names 343713.
-- 2. Candy Cane 190611 (mask 1, 2131.2,2625.3, the pre-2011 dock spot): a copy of the on-spot 242941 (phase 32768, TDB spot
--    2063.5,2591.8; MoP has one Candy there, 372056). On map 648 a player gets mask 1 only when he has no phase aura and no
--    definition (PhaseMgr.cpp:291-295), so she shows up to anyone in that state. No linked rows.
DELETE FROM `creature` WHERE `guid` = 343713 AND `id` = 39363;
DELETE FROM `creature` WHERE `guid` = 190611 AND `id` = 39426;
