-- Hillsbrad Foothills, the Sludge Fields: four risen laborers stood about 1.7 yd under the ground, out of sight but able to
-- fight. Their spawn points are the x, y and z of buried Human Seedlings (every seedling stands 1.69 yd below the terrain on
-- purpose; the sniffed ghouls were caught devouring them). MoP fixed the same spots on its own guids (2026_11_03_20; terrain from
-- the .map tiles, no WMO here): the z below are MoP's measured ground for three of the spots and seedling z + 1.69 for
-- -562.6,-53.9 (inferred, the same offset as the measured three). Legion's four are static (MovementType 0), matched by entry
-- and position, not by MoP guid. Absolute values, safe to re-run.
UPDATE `creature` SET `position_z`=46.978 WHERE `guid`=130736 AND `id`=47861;  -- -599.92,-79.63 (seedling 130735)
UPDATE `creature` SET `position_z`=46.599 WHERE `guid`=130866 AND `id`=47859;  -- -575.455,-74.86 (seedling 130870)
UPDATE `creature` SET `position_z`=46.620 WHERE `guid`=130892 AND `id`=47861;  -- -562.601,-53.92 (seedling 130891)
UPDATE `creature` SET `position_z`=46.818 WHERE `guid`=131007 AND `id`=47859;  -- -554.601,-58.56 (seedling 130874)
