-- Northern Barrens, Into the Raptor's Den (905): the Blue Raptor Nest marker sits on the blue nest, and the red nest's
-- objective gets its map area.
--
-- After S6's 2026_12_26_50 (Blue credit 34963 on guid 250656 and Red 34964 on 250657 swapped onto their own nests), Legion's
-- nests are: blue = spell focus 195311 guid 32515 / bunny 87710 / credit 250657->34963 at (-1056.5,-2588.5); red = 32501 /
-- 87639 / 250656->34964 at (-1068.4,-2652.1); yellow up the hill (marker moved onto it in 2026_12_26_11).
-- 1. Blue marker (Idx1 2, objective 254501): Legion's point (-1084,-2617) = retail's, 40 yd from the blue nest and 38 yd from
--    the red one, between the two. Moved onto the blue nest, the same call the user made for the yellow marker on MoP
--    (2b8ccf95). Ours.
-- 2. Red objective (254499, index 0) has no marker. Legion's 8-point area (Idx1 0) carries the old-format ObjectiveIndex 26
--    and no objective; retail ties that area to the red objective (MoP research poi.md: retail blob 3 = index 0 / 254499).
--    Sourced: it now names objective 254499 / index 0 / credit 34964, coordinates unchanged.
UPDATE `quest_poi` SET `ObjectiveIndex` = 0, `QuestObjectiveID` = 254499, `QuestObjectID` = 34964 WHERE `QuestID` = 905 AND `BlobIndex` = 3 AND `Idx1` = 0;
UPDATE `quest_poi_points` SET `X` = -1056, `Y` = -2588 WHERE `QuestID` = 905 AND `Idx1` = 2 AND `Idx2` = 0;
