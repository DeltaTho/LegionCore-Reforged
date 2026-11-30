-- Hillsbrad Foothills, the Sludge Fields: Human Seedling 158815 (47872) stood on the ground at -593.8,-53.2 while the others are
-- buried. It is a 29th seedling from the base dump: retail (TDB 1210) and MoP have 28 and none there. Nothing references it.
DELETE FROM `creature` WHERE `guid` = 158815 AND `id` = 47872;
