-- Hillsbrad Foothills, Glorious Harvest (28114): the Creeper Eggs 47203 move with their Infested Bear (npc_hillsbrad_infested_bear
-- sends them along). Rooted (2026_11_29_98) put UNIT_STATE_ROOT and the root movement flag on them, which takes the moving flags
-- off every move the bear sends; gravity stays off, so they keep their height on the bear's back. They have no movement of their
-- own (MovementType 0), so nothing else moves them.
UPDATE `creature_template_movement` SET `Rooted`=0 WHERE `CreatureId`=47203;
