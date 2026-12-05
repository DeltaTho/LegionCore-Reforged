-- Kezan: Rolling with my Homies (14071) map markers stand on the right homie, and the turn-in "?" is on Megs.
-- Player report: "the objective indicators appear incorrect and do not always update - I cannot find Izzy."
-- Cause: QuestDataStoreMgr::LoadQuestPOI joins quest_poi (blobs) to quest_poi_points by (QuestID, Idx1) (QuestData.cpp ~1377-1439).
-- Legion's 14071 blobs are the retail layout (build 26124, = TDB 12.1.0: Idx1 0 turn-in, 1 keys 265515, 2 Izzy 265516, 3 Ace 265517,
-- 4 Gobber 265518), but there is no Idx1 0 turn-in blob and the points are the old layout (= TDB 4.4.2: Idx1 0 keys, 1 Izzy, 2 Ace,
-- 3 Gobber, 4 turn-in). Every objective marker was one spot off:
--   "Keys to the Hot Rod used" drew on Izzy's roof (-8504 1345) and cleared the moment the car was started (so Izzy's spot never
--   showed a marker again), "Izzy picked up" drew on Ace (-8074 1483), "Ace picked up" on Gobber (-8175 1313), "Gobber picked up" on
--   Megs (-8406 1337), and each cleared when a different homie was picked up. No turn-in marker (the loader skips blobs without points).
-- Same fault class as internal notes (2026_11_30_10), which only scanned turn-in blobs; 14071 has no turn-in blob, so it was missed.
-- Now: points Idx1 0-4 = TDB 12.1.0 quest_poi_points 14071 (turn-in -8419 1341 = Megs 34874 spawn 189554 at -8419.4 1342.0; keys
-- -8407 1337; Izzy -8504 1345 = spawn 240080 -8507.7 1342.9; Ace -8074 1483 = 240082 -8068.1 1482.0; Gobber -8175 1313 = 240081
-- -8179.5 1321.4), and the turn-in blob Idx1 0 (ObjectiveIndex -1, flags 7, as TDB 12.1.0; map/WorldMapArea/floor as Legion's
-- other 14071 blobs). Legion's blobs Idx1 1-4 are kept as they are; Idx1 5-7 (spawn tracking, no points, skipped by the loader) untouched.
-- Legion rows replaced: quest_poi_points 14071 Idx1 0 (-8407 1337) and 4 (-8406 1337), the old-layout keys and turn-in points
-- (both reappear under their retail Idx1 above), and Idx1 1-3 (same coordinates, moved one Idx1 up). Points re-inserted with
-- VerifiedBuild 0, as in 2026_11_30_10.
DELETE FROM `quest_poi` WHERE `QuestID` = 14071 AND `BlobIndex` = 0 AND `Idx1` = 0;
INSERT INTO `quest_poi` (`QuestID`, `BlobIndex`, `Idx1`, `ObjectiveIndex`, `QuestObjectiveID`, `QuestObjectID`, `MapID`, `WorldMapAreaId`, `Floor`, `Priority`, `Flags`, `WorldEffectID`, `PlayerConditionID`, `WoDUnk1`, `AlwaysAllowMergingBlobs`, `VerifiedBuild`) VALUES
(14071, 0, 0, -1, 0, 0, 648, 605, 0, 0, 7, 0, 0, 0, 0, 0);
DELETE FROM `quest_poi_points` WHERE `QuestID` = 14071 AND `Idx1` IN (0, 1, 2, 3, 4);
INSERT INTO `quest_poi_points` (`QuestID`, `Idx1`, `Idx2`, `X`, `Y`, `VerifiedBuild`) VALUES
(14071, 0, 0, -8419, 1341, 0),
(14071, 1, 0, -8407, 1337, 0),
(14071, 2, 0, -8504, 1345, 0),
(14071, 3, 0, -8074, 1483, 0),
(14071, 4, 0, -8175, 1313, 0);
