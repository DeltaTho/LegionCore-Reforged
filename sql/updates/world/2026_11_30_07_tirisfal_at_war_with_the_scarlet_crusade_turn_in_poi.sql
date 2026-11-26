-- Tirisfal Glades: At War With The Scarlet Crusade shows its turn-in at High Executor Derrington at the Bulwark
-- The quest giver and ender are right: High Executor Derrington (10837) starts and ends At War With The Scarlet Crusade (25009) in
-- world_legion, retail TDB 12.1.0, Cataclysm Classic TDB 4.4.2 and mop_world alike, and his one spawn (guid 136180, 1759.28 -729.02,
-- phaseMask 1, no PhaseId, no condition, game event or SmartAI) stands at the Bulwark.
-- What was wrong is the quest POI. QuestDataStoreMgr::LoadQuestPOI joins quest_poi to quest_poi_points by (QuestID, Idx1). Legion's
-- points for 25009 are the retail layout (TDB 12.1.0 the same): Idx1 0 = one point at Derrington (1759 -729), Idx1 1 = the polygon of
-- the first kill objective (2122 -623 ..), Idx1 2 = the polygon of the second (2147 -641 ..), Idx1 3 = one point at Derrington (spawn
-- tracking 97932, Western Plaguelands map). Legion's quest_poi rows for Idx1 0..2 are an older layout (build 21154; TDB 4.4.2 numbers
-- them the same way, with its own points): Idx1 0 = objective 266922, Idx1 1 = objective 266923, Idx1 2 = the turn-in (ObjectiveIndex
-- -1). So the turn-in "?" was drawn on the second objective's polygon east of the Bulwark around 2150 -580, where nobody stands, and
-- the first objective was marked on Derrington.
-- Now the blobs use the retail Idx1 numbering (TDB 12.1.0: 0 = turn-in, 1 = objective 266922/1537, 2 = objective 266923/1538, 3 =
-- spawn tracking), so the turn-in points at Derrington and each objective at its own area. Points and the Idx1 3 row are untouched.
-- Overwrites Legion's quest_poi Idx1 of 25009: BlobIndex 1 0 -> 1, BlobIndex 2 1 -> 2, BlobIndex 4 2 -> 0.
UPDATE `quest_poi` SET `Idx1` = CASE `BlobIndex` WHEN 1 THEN 1 WHEN 2 THEN 2 WHEN 4 THEN 0 END
WHERE `QuestID` = 25009 AND ((`BlobIndex` = 1 AND `Idx1` = 0 AND `ObjectiveIndex` = 0) OR (`BlobIndex` = 2 AND `Idx1` = 1 AND `ObjectiveIndex` = 1) OR (`BlobIndex` = 4 AND `Idx1` = 2 AND `ObjectiveIndex` = -1));
