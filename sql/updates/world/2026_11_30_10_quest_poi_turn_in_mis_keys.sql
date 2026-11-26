-- Quest POI: turn-in "?" drawn on an objective instead of on the quest ender (same fault as 25009, fixed in 2026_11_30_07)
-- QuestDataStoreMgr::LoadQuestPOI joins quest_poi (blobs) to quest_poi_points by (QuestID, Idx1). For these quests the two tables disagree:
-- the blobs are in an old Idx1 layout (build 21154 / TDB 4.4.2: objectives first, turn-in last) while the points are the retail layout
-- (TDB 12.1.0: turn-in at Idx1 0, then the objectives), or a stale old turn-in blob was left beside the retail rows, or the points are
-- shifted. So the turn-in marker landed on an objective's point or polygon, where nobody stands.
-- Found by internal notes (scan.py plus a check of every Legion turn-in blob whose points equal a TDB 12.1.0 objective's points).
-- Retail reference: TDB 12.1.0 quest_poi / quest_poi_points (Z dropped, VerifiedBuild 0 on inserted points). Each re-key matches Legion's
-- blob to the TDB blob with the same ObjectiveIndex and QuestObjectiveID (spawn-tracking id for ObjectiveIndex 32) and keeps every other
-- Legion column. Points are replaced only for the Idx1 values a shown blob joins and that differ from TDB 12.1.0; where Idx1 0 mixed the
-- retail turn-in point with leftover vertices of the old polygon, those vertices go. Updates are guarded on the old values; point
-- replacements are DELETE then INSERT; the file can be run twice.
-- Not changed: Legion-only blobs without points (the loader skips them) and quests whose blobs and points are an old layout that agrees with
-- itself (29201, 11076, 11077, 13480, 13502, 29717, 30327 and the rest; see internal notes README.md).

-- Re-keyed blobs and/or retail points (the turn-in distance is from TDB 12.1.0's turn-in point to the nearest Legion spawn of an ender;
-- where it is over 10 yd, TDB 12.1.0's own spawn of that ender is about as far, or the ender is a phase copy or summoned, so the retail point stands)
-- 10483 Ill Omens (Hellfire Peninsula): blobs in the old Idx1 layout while the points are retail; the turn-in blob (Idx1 1) joined objective 257858's polygon; points Idx1 0 differ from TDB 12.1.0 (Idx1 0 kept the retail first point plus old polygon vertices). Retail turn-in point -701 1875 (0 yd from the nearest ender spawn). Fix: re-key blobs Blob0 0->1, Blob1 1->0; points Idx1 0 replaced by the TDB 12.1.0 set.
UPDATE `quest_poi` SET `Idx1` = CASE WHEN `BlobIndex` = 0 AND `Idx1` = 0 THEN 1 WHEN `BlobIndex` = 1 AND `Idx1` = 1 THEN 0 END
WHERE `QuestID` = 10483 AND ((`BlobIndex` = 0 AND `Idx1` = 0 AND `ObjectiveIndex` = 0 AND `QuestObjectiveID` = 257858) OR (`BlobIndex` = 1 AND `Idx1` = 1 AND `ObjectiveIndex` = -1 AND `QuestObjectiveID` = 0));
DELETE FROM `quest_poi_points` WHERE `QuestID` = 10483 AND `Idx1` IN (0);
INSERT INTO `quest_poi_points` (`QuestID`, `Idx1`, `Idx2`, `X`, `Y`, `VerifiedBuild`) VALUES
(10483,0,0,-701,1875,0);
-- 24671 Cluster Cluck (The Lost Isles): blobs in the old Idx1 layout while the points are retail; the turn-in blob (Idx1 1) joined objective 266420's polygon; points Idx1 0 differ from TDB 12.1.0 (Idx1 0 kept the retail first point plus old polygon vertices). Retail turn-in point 922 2321 (16 yd from the nearest ender spawn). Fix: re-key blobs Blob0 0->1, Blob1 1->0; points Idx1 0 replaced by the TDB 12.1.0 set.
UPDATE `quest_poi` SET `Idx1` = CASE WHEN `BlobIndex` = 0 AND `Idx1` = 0 THEN 1 WHEN `BlobIndex` = 1 AND `Idx1` = 1 THEN 0 END
WHERE `QuestID` = 24671 AND ((`BlobIndex` = 0 AND `Idx1` = 0 AND `ObjectiveIndex` = 0 AND `QuestObjectiveID` = 266420) OR (`BlobIndex` = 1 AND `Idx1` = 1 AND `ObjectiveIndex` = -1 AND `QuestObjectiveID` = 0));
DELETE FROM `quest_poi_points` WHERE `QuestID` = 24671 AND `Idx1` IN (0);
INSERT INTO `quest_poi_points` (`QuestID`, `Idx1`, `Idx2`, `X`, `Y`, `VerifiedBuild`) VALUES
(24671,0,0,922,2321,0);
-- 24816 Who's Top of the Food Chain Now? (The Lost Isles): blobs in the old Idx1 layout while the points are retail; the turn-in blob (Idx1 1) joined objective 265458's polygon; points Idx1 0 differ from TDB 12.1.0 (Idx1 0 kept the retail first point plus old polygon vertices). Retail turn-in point 918 2336 (11 yd from the nearest ender spawn). Fix: re-key blobs Blob0 0->1, Blob1 1->0; points Idx1 0 replaced by the TDB 12.1.0 set.
UPDATE `quest_poi` SET `Idx1` = CASE WHEN `BlobIndex` = 0 AND `Idx1` = 0 THEN 1 WHEN `BlobIndex` = 1 AND `Idx1` = 1 THEN 0 END
WHERE `QuestID` = 24816 AND ((`BlobIndex` = 0 AND `Idx1` = 0 AND `ObjectiveIndex` = 0 AND `QuestObjectiveID` = 265458) OR (`BlobIndex` = 1 AND `Idx1` = 1 AND `ObjectiveIndex` = -1 AND `QuestObjectiveID` = 0));
DELETE FROM `quest_poi_points` WHERE `QuestID` = 24816 AND `Idx1` IN (0);
INSERT INTO `quest_poi_points` (`QuestID`, `Idx1`, `Idx2`, `X`, `Y`, `VerifiedBuild`) VALUES
(24816,0,0,918,2336,0);
-- 24901 Town-In-A-Box: Under Attack (The Lost Isles): blobs in the old Idx1 layout while the points are retail; the turn-in blob (Idx1 1) joined objective 255681's polygon; points Idx1 0 differ from TDB 12.1.0 (Idx1 0 kept the retail first point plus old polygon vertices). Retail turn-in point 925 2336 (8 yd from the nearest ender spawn). Fix: re-key blobs Blob0 0->1, Blob1 1->0; points Idx1 0 replaced by the TDB 12.1.0 set.
UPDATE `quest_poi` SET `Idx1` = CASE WHEN `BlobIndex` = 0 AND `Idx1` = 0 THEN 1 WHEN `BlobIndex` = 1 AND `Idx1` = 1 THEN 0 END
WHERE `QuestID` = 24901 AND ((`BlobIndex` = 0 AND `Idx1` = 0 AND `ObjectiveIndex` = 0 AND `QuestObjectiveID` = 255681) OR (`BlobIndex` = 1 AND `Idx1` = 1 AND `ObjectiveIndex` = -1 AND `QuestObjectiveID` = 0));
DELETE FROM `quest_poi_points` WHERE `QuestID` = 24901 AND `Idx1` IN (0);
INSERT INTO `quest_poi_points` (`QuestID`, `Idx1`, `Idx2`, `X`, `Y`, `VerifiedBuild`) VALUES
(24901,0,0,925,2336,0);
-- 24946 Rockin' Powder (The Lost Isles): blobs in the old Idx1 layout while the points are retail; the turn-in blob (Idx1 2) joined objective 265577's polygon; points Idx1 0,1 differ from TDB 12.1.0 (Idx1 0,1 kept the retail first point plus old polygon vertices). Retail turn-in point 1449 2065 (18 yd from the nearest ender spawn). Fix: re-key blobs Blob0 0->1, Blob1 1->2, Blob2 2->0; points Idx1 0,1 replaced by the TDB 12.1.0 set.
UPDATE `quest_poi` SET `Idx1` = CASE WHEN `BlobIndex` = 0 AND `Idx1` = 0 THEN 1 WHEN `BlobIndex` = 1 AND `Idx1` = 1 THEN 2 WHEN `BlobIndex` = 2 AND `Idx1` = 2 THEN 0 END
WHERE `QuestID` = 24946 AND ((`BlobIndex` = 0 AND `Idx1` = 0 AND `ObjectiveIndex` = 0 AND `QuestObjectiveID` = 265577) OR (`BlobIndex` = 1 AND `Idx1` = 1 AND `ObjectiveIndex` = 0 AND `QuestObjectiveID` = 265577) OR (`BlobIndex` = 2 AND `Idx1` = 2 AND `ObjectiveIndex` = -1 AND `QuestObjectiveID` = 0));
DELETE FROM `quest_poi_points` WHERE `QuestID` = 24946 AND `Idx1` IN (0, 1);
INSERT INTO `quest_poi_points` (`QuestID`, `Idx1`, `Idx2`, `X`, `Y`, `VerifiedBuild`) VALUES
(24946,0,0,1449,2065,0),
(24946,1,0,1287,1476,0),
(24946,1,1,1299,1484,0),
(24946,1,2,1312,1498,0),
(24946,1,3,1322,1524,0),
(24946,1,4,1295,1544,0),
(24946,1,5,1259,1518,0),
(24946,1,6,1257,1512,0),
(24946,1,7,1280,1480,0);
-- 25200 Shredder Shutdown (The Lost Isles): blobs in the old Idx1 layout while the points are retail; the turn-in blob (Idx1 1) joined objective 265879's polygon; points Idx1 0 differ from TDB 12.1.0 (Idx1 0 kept the retail first point plus old polygon vertices). Retail turn-in point 2365 1948 (21 yd from the nearest ender spawn). Fix: re-key blobs Blob0 0->1, Blob1 1->0; points Idx1 0 replaced by the TDB 12.1.0 set.
UPDATE `quest_poi` SET `Idx1` = CASE WHEN `BlobIndex` = 0 AND `Idx1` = 0 THEN 1 WHEN `BlobIndex` = 1 AND `Idx1` = 1 THEN 0 END
WHERE `QuestID` = 25200 AND ((`BlobIndex` = 0 AND `Idx1` = 0 AND `ObjectiveIndex` = 0 AND `QuestObjectiveID` = 265879) OR (`BlobIndex` = 1 AND `Idx1` = 1 AND `ObjectiveIndex` = -1 AND `QuestObjectiveID` = 0));
DELETE FROM `quest_poi_points` WHERE `QuestID` = 25200 AND `Idx1` IN (0);
INSERT INTO `quest_poi_points` (`QuestID`, `Idx1`, `Idx2`, `X`, `Y`, `VerifiedBuild`) VALUES
(25200,0,0,2365,1948,0);
-- 25214 Escape Velocity (The Lost Isles): blobs in the old Idx1 layout while the points are retail; the turn-in blob (Idx1 1) joined objective 267139's polygon; points Idx1 0 differ from TDB 12.1.0 (Idx1 0 kept the retail first point plus old polygon vertices). Retail turn-in point 2121 2388 (16 yd from the nearest ender spawn). Fix: re-key blobs Blob0 0->1, Blob1 1->0; points Idx1 0 replaced by the TDB 12.1.0 set.
UPDATE `quest_poi` SET `Idx1` = CASE WHEN `BlobIndex` = 0 AND `Idx1` = 0 THEN 1 WHEN `BlobIndex` = 1 AND `Idx1` = 1 THEN 0 END
WHERE `QuestID` = 25214 AND ((`BlobIndex` = 0 AND `Idx1` = 0 AND `ObjectiveIndex` = 0 AND `QuestObjectiveID` = 267139) OR (`BlobIndex` = 1 AND `Idx1` = 1 AND `ObjectiveIndex` = -1 AND `QuestObjectiveID` = 0));
DELETE FROM `quest_poi_points` WHERE `QuestID` = 25214 AND `Idx1` IN (0);
INSERT INTO `quest_poi_points` (`QuestID`, `Idx1`, `Idx2`, `X`, `Y`, `VerifiedBuild`) VALUES
(25214,0,0,2121,2388,0);
-- 25203 What Kind of Name is Chip, Anyway? (The Lost Isles): blobs in the old Idx1 layout while the points are retail; the turn-in blob (Idx1 1) joined objective 267466's point. Retail turn-in point 2380 1939 (16 yd from the nearest ender spawn). Fix: re-key blobs Blob0 0->1, Blob1 1->0.
UPDATE `quest_poi` SET `Idx1` = CASE WHEN `BlobIndex` = 0 AND `Idx1` = 0 THEN 1 WHEN `BlobIndex` = 1 AND `Idx1` = 1 THEN 0 END
WHERE `QuestID` = 25203 AND ((`BlobIndex` = 0 AND `Idx1` = 0 AND `ObjectiveIndex` = 0 AND `QuestObjectiveID` = 267466) OR (`BlobIndex` = 1 AND `Idx1` = 1 AND `ObjectiveIndex` = -1 AND `QuestObjectiveID` = 0));
-- 25243 She Loves Me, She Loves Me NOT! (The Lost Isles): blobs in the old Idx1 layout while the points are retail; the turn-in blob (Idx1 1) joined objective 267582's point. Retail turn-in point 2119 2414 (0 yd from the nearest ender spawn). Fix: re-key blobs Blob0 0->1, Blob2 1->0.
UPDATE `quest_poi` SET `Idx1` = CASE WHEN `BlobIndex` = 0 AND `Idx1` = 0 THEN 1 WHEN `BlobIndex` = 2 AND `Idx1` = 1 THEN 0 END
WHERE `QuestID` = 25243 AND ((`BlobIndex` = 0 AND `Idx1` = 0 AND `ObjectiveIndex` = 0 AND `QuestObjectiveID` = 267582) OR (`BlobIndex` = 2 AND `Idx1` = 1 AND `ObjectiveIndex` = -1 AND `QuestObjectiveID` = 0));
-- 14122 The Great Bank Heist (Kezan): the turn-in blob (Idx1 0) joined objective 266679's point; points Idx1 0,2 differ from TDB 12.1.0. Legion's points 0 and 2 were swapped against retail (Idx1 0 held objective 266679's point, Idx1 2 the turn-in point), while the blobs are retail. Retail turn-in point -8417 1325 (6 yd from the nearest ender spawn). Fix: points Idx1 0,2 replaced by the TDB 12.1.0 set.
DELETE FROM `quest_poi_points` WHERE `QuestID` = 14122 AND `Idx1` IN (0, 2);
INSERT INTO `quest_poi_points` (`QuestID`, `Idx1`, `Idx2`, `X`, `Y`, `VerifiedBuild`) VALUES
(14122,0,0,-8417,1325,0),
(14122,2,0,-8348,1724,0);
-- 27000 Learning the Ropes (Western Plaguelands): the turn-in blob (Idx1 0) joined objective 266699's polygon; points Idx1 0,1 differ from TDB 12.1.0. The blobs are retail; Idx1 0 held the old objective polygon and Idx1 1 the retail turn-in point plus old polygon vertices. Retail turn-in point 2439 -1653 (0 yd from the nearest ender spawn). Fix: points Idx1 0,1 replaced by the TDB 12.1.0 set.
DELETE FROM `quest_poi_points` WHERE `QuestID` = 27000 AND `Idx1` IN (0, 1);
INSERT INTO `quest_poi_points` (`QuestID`, `Idx1`, `Idx2`, `X`, `Y`, `VerifiedBuild`) VALUES
(27000,0,0,2439,-1653,0),
(27000,1,0,2342,-1728,0),
(27000,1,1,2366,-1726,0),
(27000,1,2,2380,-1556,0),
(27000,1,3,2379,-1551,0),
(27000,1,4,2337,-1494,0),
(27000,1,5,2285,-1517,0),
(27000,1,6,2282,-1583,0),
(27000,1,7,2285,-1682,0),
(27000,1,8,2286,-1686,0),
(27000,1,9,2296,-1699,0),
(27000,1,10,2312,-1718,0);
-- 27001 This Means WAR (Wild Arachnid Roundup) (Western Plaguelands): the turn-in blob (Idx1 0) joined objective 266544's polygon; points Idx1 0,1 differ from TDB 12.1.0. The blobs are retail; Idx1 0 held the old objective polygon and Idx1 1 the retail turn-in point plus old polygon vertices. Retail turn-in point 2439 -1653 (0 yd from the nearest ender spawn). Fix: points Idx1 0,1 replaced by the TDB 12.1.0 set.
DELETE FROM `quest_poi_points` WHERE `QuestID` = 27001 AND `Idx1` IN (0, 1);
INSERT INTO `quest_poi_points` (`QuestID`, `Idx1`, `Idx2`, `X`, `Y`, `VerifiedBuild`) VALUES
(27001,0,0,2439,-1653,0),
(27001,1,0,2342,-1728,0),
(27001,1,1,2366,-1726,0),
(27001,1,2,2380,-1556,0),
(27001,1,3,2379,-1551,0),
(27001,1,4,2337,-1494,0),
(27001,1,5,2285,-1517,0),
(27001,1,6,2282,-1583,0),
(27001,1,7,2285,-1682,0),
(27001,1,8,2286,-1686,0),
(27001,1,9,2296,-1699,0),
(27001,1,10,2312,-1718,0);
-- 27054 Desperate Acts (Western Plaguelands): blobs in the old Idx1 layout while the points are retail; the turn-in blob (Idx1 1) joined objective 265700's point; points Idx1 0,2 differ from TDB 12.1.0. Retail turn-in point 1786 -1699 (7 yd from the nearest ender spawn). Fix: re-key blobs Blob1 0->1, Blob2 1->0; points Idx1 0,2 replaced by the TDB 12.1.0 set.
UPDATE `quest_poi` SET `Idx1` = CASE WHEN `BlobIndex` = 1 AND `Idx1` = 0 THEN 1 WHEN `BlobIndex` = 2 AND `Idx1` = 1 THEN 0 END
WHERE `QuestID` = 27054 AND ((`BlobIndex` = 1 AND `Idx1` = 0 AND `ObjectiveIndex` = 0 AND `QuestObjectiveID` = 265700) OR (`BlobIndex` = 2 AND `Idx1` = 1 AND `ObjectiveIndex` = -1 AND `QuestObjectiveID` = 0));
DELETE FROM `quest_poi_points` WHERE `QuestID` = 27054 AND `Idx1` IN (0, 2);
INSERT INTO `quest_poi_points` (`QuestID`, `Idx1`, `Idx2`, `X`, `Y`, `VerifiedBuild`) VALUES
(27054,0,0,1786,-1699,0),
(27054,2,0,1792,-1702,0);
-- 38715 The Rook's Guard (Azsuna): the turn-in blob (Idx1 0) joined objective 278316's point; points Idx1 0,1,2,3 differ from TDB 12.1.0. The blobs are retail, but points 0..3 were shifted by one (Idx1 0 held objective 278316's point, and so on). Retail turn-in point 3118 7191 (1 yd from the nearest ender spawn). Fix: points Idx1 0,1,2,3 replaced by the TDB 12.1.0 set.
DELETE FROM `quest_poi_points` WHERE `QuestID` = 38715 AND `Idx1` IN (0, 1, 2, 3);
INSERT INTO `quest_poi_points` (`QuestID`, `Idx1`, `Idx2`, `X`, `Y`, `VerifiedBuild`) VALUES
(38715,0,0,3118,7191,0),
(38715,1,0,3053,7406,0),
(38715,2,0,2900,7347,0),
(38715,3,0,3102,7244,0);
-- 10642 A Ghost in the Machine (Shadowmoon Valley (Outland)): blobs in the old Idx1 layout while the points are retail; the turn-in blob (Idx1 1) joined objective 257606's polygon. Retail turn-in point -4023 2216 (58 yd from the nearest ender spawn). Fix: re-key blobs Blob1 0->1, Blob2 1->0.
UPDATE `quest_poi` SET `Idx1` = CASE WHEN `BlobIndex` = 1 AND `Idx1` = 0 THEN 1 WHEN `BlobIndex` = 2 AND `Idx1` = 1 THEN 0 END
WHERE `QuestID` = 10642 AND ((`BlobIndex` = 1 AND `Idx1` = 0 AND `ObjectiveIndex` = 0 AND `QuestObjectiveID` = 257606) OR (`BlobIndex` = 2 AND `Idx1` = 1 AND `ObjectiveIndex` = -1 AND `QuestObjectiveID` = 0));
-- 24858 Bilgewater Cartel Represent (The Lost Isles): blobs in the old Idx1 layout while the points are retail; the turn-in blob (Idx1 1) joined objective 267141's polygon; points Idx1 0 differ from TDB 12.1.0 (Idx1 0 kept the retail first point plus old polygon vertices). Retail turn-in point 711 2043 (36 yd from the nearest ender spawn). Fix: re-key blobs Blob0 0->1, Blob1 1->0; points Idx1 0 replaced by the TDB 12.1.0 set.
UPDATE `quest_poi` SET `Idx1` = CASE WHEN `BlobIndex` = 0 AND `Idx1` = 0 THEN 1 WHEN `BlobIndex` = 1 AND `Idx1` = 1 THEN 0 END
WHERE `QuestID` = 24858 AND ((`BlobIndex` = 0 AND `Idx1` = 0 AND `ObjectiveIndex` = 0 AND `QuestObjectiveID` = 267141) OR (`BlobIndex` = 1 AND `Idx1` = 1 AND `ObjectiveIndex` = -1 AND `QuestObjectiveID` = 0));
DELETE FROM `quest_poi_points` WHERE `QuestID` = 24858 AND `Idx1` IN (0);
INSERT INTO `quest_poi_points` (`QuestID`, `Idx1`, `Idx2`, `X`, `Y`, `VerifiedBuild`) VALUES
(24858,0,0,711,2043,0);
-- 24859 Naga Hide (The Lost Isles): blobs in the old Idx1 layout while the points are retail; the turn-in blob (Idx1 1) joined objective 264989's polygon; points Idx1 0 differ from TDB 12.1.0 (Idx1 0 kept the retail first point plus old polygon vertices). Retail turn-in point 703 2053 (37 yd from the nearest ender spawn). Fix: re-key blobs Blob0 0->1, Blob1 1->0; points Idx1 0 replaced by the TDB 12.1.0 set.
UPDATE `quest_poi` SET `Idx1` = CASE WHEN `BlobIndex` = 0 AND `Idx1` = 0 THEN 1 WHEN `BlobIndex` = 1 AND `Idx1` = 1 THEN 0 END
WHERE `QuestID` = 24859 AND ((`BlobIndex` = 0 AND `Idx1` = 0 AND `ObjectiveIndex` = 0 AND `QuestObjectiveID` = 264989) OR (`BlobIndex` = 1 AND `Idx1` = 1 AND `ObjectiveIndex` = -1 AND `QuestObjectiveID` = 0));
DELETE FROM `quest_poi_points` WHERE `QuestID` = 24859 AND `Idx1` IN (0);
INSERT INTO `quest_poi_points` (`QuestID`, `Idx1`, `Idx2`, `X`, `Y`, `VerifiedBuild`) VALUES
(24859,0,0,703,2053,0);
-- 24864 Irresistible Pool Pony (The Lost Isles): blobs in the old Idx1 layout while the points are retail; the turn-in blob (Idx1 1) joined objective 265690's polygon; points Idx1 0 differ from TDB 12.1.0 (Idx1 0 kept the retail first point plus old polygon vertices). Retail turn-in point 714 2053 (44 yd from the nearest ender spawn). Fix: re-key blobs Blob0 0->1, Blob1 1->0; points Idx1 0 replaced by the TDB 12.1.0 set.
UPDATE `quest_poi` SET `Idx1` = CASE WHEN `BlobIndex` = 0 AND `Idx1` = 0 THEN 1 WHEN `BlobIndex` = 1 AND `Idx1` = 1 THEN 0 END
WHERE `QuestID` = 24864 AND ((`BlobIndex` = 0 AND `Idx1` = 0 AND `ObjectiveIndex` = 0 AND `QuestObjectiveID` = 265690) OR (`BlobIndex` = 1 AND `Idx1` = 1 AND `ObjectiveIndex` = -1 AND `QuestObjectiveID` = 0));
DELETE FROM `quest_poi_points` WHERE `QuestID` = 24864 AND `Idx1` IN (0);
INSERT INTO `quest_poi_points` (`QuestID`, `Idx1`, `Idx2`, `X`, `Y`, `VerifiedBuild`) VALUES
(24864,0,0,714,2053,0);
-- 24868 Surrender or Else! (The Lost Isles): blobs in the old Idx1 layout while the points are retail; the turn-in blob (Idx1 1) joined objective 265404's point. Retail turn-in point 711 2057 (44 yd from the nearest ender spawn). Fix: re-key blobs Blob0 0->1, Blob1 1->0.
UPDATE `quest_poi` SET `Idx1` = CASE WHEN `BlobIndex` = 0 AND `Idx1` = 0 THEN 1 WHEN `BlobIndex` = 1 AND `Idx1` = 1 THEN 0 END
WHERE `QuestID` = 24868 AND ((`BlobIndex` = 0 AND `Idx1` = 0 AND `ObjectiveIndex` = 0 AND `QuestObjectiveID` = 265404) OR (`BlobIndex` = 1 AND `Idx1` = 1 AND `ObjectiveIndex` = -1 AND `QuestObjectiveID` = 0));
-- 24925 Free the Captives (The Lost Isles): blobs in the old Idx1 layout while the points are retail; the turn-in blob (Idx1 1) joined objective 256390's polygon; points Idx1 0 differ from TDB 12.1.0 (Idx1 0 kept the retail first point plus old polygon vertices). Retail turn-in point 737 1861 (38 yd from the nearest ender spawn). Fix: re-key blobs Blob0 0->1, Blob1 1->0; points Idx1 0 replaced by the TDB 12.1.0 set.
UPDATE `quest_poi` SET `Idx1` = CASE WHEN `BlobIndex` = 0 AND `Idx1` = 0 THEN 1 WHEN `BlobIndex` = 1 AND `Idx1` = 1 THEN 0 END
WHERE `QuestID` = 24925 AND ((`BlobIndex` = 0 AND `Idx1` = 0 AND `ObjectiveIndex` = 0 AND `QuestObjectiveID` = 256390) OR (`BlobIndex` = 1 AND `Idx1` = 1 AND `ObjectiveIndex` = -1 AND `QuestObjectiveID` = 0));
DELETE FROM `quest_poi_points` WHERE `QuestID` = 24925 AND `Idx1` IN (0);
INSERT INTO `quest_poi_points` (`QuestID`, `Idx1`, `Idx2`, `X`, `Y`, `VerifiedBuild`) VALUES
(24925,0,0,737,1861,0);
-- 24929 Send a Message (The Lost Isles): blobs in the old Idx1 layout while the points are retail; the turn-in blob (Idx1 1) joined objective 263429's point. Retail turn-in point 744 1852 (36 yd from the nearest ender spawn). Fix: re-key blobs Blob0 0->1, Blob1 1->0.
UPDATE `quest_poi` SET `Idx1` = CASE WHEN `BlobIndex` = 0 AND `Idx1` = 0 THEN 1 WHEN `BlobIndex` = 1 AND `Idx1` = 1 THEN 0 END
WHERE `QuestID` = 24929 AND ((`BlobIndex` = 0 AND `Idx1` = 0 AND `ObjectiveIndex` = 0 AND `QuestObjectiveID` = 263429) OR (`BlobIndex` = 1 AND `Idx1` = 1 AND `ObjectiveIndex` = -1 AND `QuestObjectiveID` = 0));
-- 24945 Three Little Pygmies (The Lost Isles): blobs in the old Idx1 layout while the points are retail; the turn-in blob (Idx1 3) joined objective 267416's point. Retail turn-in point 1442 2072 (35 yd from the nearest ender spawn). Fix: re-key blobs Blob0 0->1, Blob1 1->2, Blob2 2->3, Blob3 3->0.
UPDATE `quest_poi` SET `Idx1` = CASE WHEN `BlobIndex` = 0 AND `Idx1` = 0 THEN 1 WHEN `BlobIndex` = 1 AND `Idx1` = 1 THEN 2 WHEN `BlobIndex` = 2 AND `Idx1` = 2 THEN 3 WHEN `BlobIndex` = 3 AND `Idx1` = 3 THEN 0 END
WHERE `QuestID` = 24945 AND ((`BlobIndex` = 0 AND `Idx1` = 0 AND `ObjectiveIndex` = 0 AND `QuestObjectiveID` = 267414) OR (`BlobIndex` = 1 AND `Idx1` = 1 AND `ObjectiveIndex` = 1 AND `QuestObjectiveID` = 267415) OR (`BlobIndex` = 2 AND `Idx1` = 2 AND `ObjectiveIndex` = 2 AND `QuestObjectiveID` = 267416) OR (`BlobIndex` = 3 AND `Idx1` = 3 AND `ObjectiveIndex` = -1 AND `QuestObjectiveID` = 0));
-- 24954 Children of a Turtle God (The Lost Isles): blobs in the old Idx1 layout while the points are retail; the turn-in blob (Idx1 1) joined objective 262925's polygon; points Idx1 0 differ from TDB 12.1.0 (Idx1 0 kept the retail first point plus old polygon vertices). Retail turn-in point 1456 1260 (29 yd from the nearest ender spawn). Fix: re-key blobs Blob0 0->1, Blob1 1->0; points Idx1 0 replaced by the TDB 12.1.0 set.
UPDATE `quest_poi` SET `Idx1` = CASE WHEN `BlobIndex` = 0 AND `Idx1` = 0 THEN 1 WHEN `BlobIndex` = 1 AND `Idx1` = 1 THEN 0 END
WHERE `QuestID` = 24954 AND ((`BlobIndex` = 0 AND `Idx1` = 0 AND `ObjectiveIndex` = 0 AND `QuestObjectiveID` = 262925) OR (`BlobIndex` = 1 AND `Idx1` = 1 AND `ObjectiveIndex` = -1 AND `QuestObjectiveID` = 0));
DELETE FROM `quest_poi_points` WHERE `QuestID` = 24954 AND `Idx1` IN (0);
INSERT INTO `quest_poi_points` (`QuestID`, `Idx1`, `Idx2`, `X`, `Y`, `VerifiedBuild`) VALUES
(24954,0,0,1456,1260,0);
-- 24958 Volcanoth! (The Lost Isles): blobs in the old Idx1 layout while the points are retail; the turn-in blob (Idx1 1) joined objective 256128's point. The ender (38928) has no spawn in TDB 12.1.0 and Legion's one spawn stands elsewhere, so the retail point is kept as is. Retail turn-in point 1164 1094 (1698 yd from the nearest ender spawn). Fix: re-key blobs Blob0 0->1, Blob1 1->0.
UPDATE `quest_poi` SET `Idx1` = CASE WHEN `BlobIndex` = 0 AND `Idx1` = 0 THEN 1 WHEN `BlobIndex` = 1 AND `Idx1` = 1 THEN 0 END
WHERE `QuestID` = 24958 AND ((`BlobIndex` = 0 AND `Idx1` = 0 AND `ObjectiveIndex` = 0 AND `QuestObjectiveID` = 256128) OR (`BlobIndex` = 1 AND `Idx1` = 1 AND `ObjectiveIndex` = -1 AND `QuestObjectiveID` = 0));
-- 25058 Mine Disposal, the Goblin Way (The Lost Isles): blobs in the old Idx1 layout while the points are retail; the turn-in blob (Idx1 1) joined objective 267049's polygon; points Idx1 0 differ from TDB 12.1.0 (Idx1 0 kept the retail first point plus old polygon vertices). Retail turn-in point 1646 2714 (31 yd from the nearest ender spawn). Fix: re-key blobs Blob0 0->1, Blob1 1->0; points Idx1 0 replaced by the TDB 12.1.0 set.
UPDATE `quest_poi` SET `Idx1` = CASE WHEN `BlobIndex` = 0 AND `Idx1` = 0 THEN 1 WHEN `BlobIndex` = 1 AND `Idx1` = 1 THEN 0 END
WHERE `QuestID` = 25058 AND ((`BlobIndex` = 0 AND `Idx1` = 0 AND `ObjectiveIndex` = 0 AND `QuestObjectiveID` = 267049) OR (`BlobIndex` = 1 AND `Idx1` = 1 AND `ObjectiveIndex` = -1 AND `QuestObjectiveID` = 0));
DELETE FROM `quest_poi_points` WHERE `QuestID` = 25058 AND `Idx1` IN (0);
INSERT INTO `quest_poi_points` (`QuestID`, `Idx1`, `Idx2`, `X`, `Y`, `VerifiedBuild`) VALUES
(25058,0,0,1646,2714,0);
-- 25066 The Pride of Kezan (The Lost Isles): blobs in the old Idx1 layout while the points are retail; the turn-in blob (Idx1 1) joined objective 267590's polygon; points Idx1 0 differ from TDB 12.1.0 (Idx1 0 kept the retail first point plus old polygon vertices). Retail turn-in point 1627 2729 (33 yd from the nearest ender spawn). Fix: re-key blobs Blob0 0->1, Blob1 1->0; points Idx1 0 replaced by the TDB 12.1.0 set.
UPDATE `quest_poi` SET `Idx1` = CASE WHEN `BlobIndex` = 0 AND `Idx1` = 0 THEN 1 WHEN `BlobIndex` = 1 AND `Idx1` = 1 THEN 0 END
WHERE `QuestID` = 25066 AND ((`BlobIndex` = 0 AND `Idx1` = 0 AND `ObjectiveIndex` = 0 AND `QuestObjectiveID` = 267590) OR (`BlobIndex` = 1 AND `Idx1` = 1 AND `ObjectiveIndex` = -1 AND `QuestObjectiveID` = 0));
DELETE FROM `quest_poi_points` WHERE `QuestID` = 25066 AND `Idx1` IN (0);
INSERT INTO `quest_poi_points` (`QuestID`, `Idx1`, `Idx2`, `X`, `Y`, `VerifiedBuild`) VALUES
(25066,0,0,1627,2729,0);
-- 25093 The Heads of the SI:7 (The Lost Isles): blobs in the old Idx1 layout while the points are retail; the turn-in blob (Idx1 3) joined objective 263594's point. Retail turn-in point 1638 2740 (63 yd from the nearest ender spawn). Fix: re-key blobs Blob0 0->1, Blob1 1->2, Blob2 2->3, Blob3 3->0.
UPDATE `quest_poi` SET `Idx1` = CASE WHEN `BlobIndex` = 0 AND `Idx1` = 0 THEN 1 WHEN `BlobIndex` = 1 AND `Idx1` = 1 THEN 2 WHEN `BlobIndex` = 2 AND `Idx1` = 2 THEN 3 WHEN `BlobIndex` = 3 AND `Idx1` = 3 THEN 0 END
WHERE `QuestID` = 25093 AND ((`BlobIndex` = 0 AND `Idx1` = 0 AND `ObjectiveIndex` = 0 AND `QuestObjectiveID` = 263592) OR (`BlobIndex` = 1 AND `Idx1` = 1 AND `ObjectiveIndex` = 1 AND `QuestObjectiveID` = 263593) OR (`BlobIndex` = 2 AND `Idx1` = 2 AND `ObjectiveIndex` = 2 AND `QuestObjectiveID` = 263594) OR (`BlobIndex` = 3 AND `Idx1` = 3 AND `ObjectiveIndex` = -1 AND `QuestObjectiveID` = 0));
-- 25204 Release the Valves (The Lost Isles): blobs in the old Idx1 layout while the points are retail; the turn-in blob (Idx1 4) joined objective 256941's point. Retail turn-in point 2488 2062 (1 yd from the nearest ender spawn). Fix: re-key blobs Blob0 0->1, Blob1 1->2, Blob2 2->3, Blob3 3->4, Blob4 4->0.
UPDATE `quest_poi` SET `Idx1` = CASE WHEN `BlobIndex` = 0 AND `Idx1` = 0 THEN 1 WHEN `BlobIndex` = 1 AND `Idx1` = 1 THEN 2 WHEN `BlobIndex` = 2 AND `Idx1` = 2 THEN 3 WHEN `BlobIndex` = 3 AND `Idx1` = 3 THEN 4 WHEN `BlobIndex` = 4 AND `Idx1` = 4 THEN 0 END
WHERE `QuestID` = 25204 AND ((`BlobIndex` = 0 AND `Idx1` = 0 AND `ObjectiveIndex` = 0 AND `QuestObjectiveID` = 256938) OR (`BlobIndex` = 1 AND `Idx1` = 1 AND `ObjectiveIndex` = 1 AND `QuestObjectiveID` = 256939) OR (`BlobIndex` = 2 AND `Idx1` = 2 AND `ObjectiveIndex` = 2 AND `QuestObjectiveID` = 256940) OR (`BlobIndex` = 3 AND `Idx1` = 3 AND `ObjectiveIndex` = 3 AND `QuestObjectiveID` = 256941) OR (`BlobIndex` = 4 AND `Idx1` = 4 AND `ObjectiveIndex` = -1 AND `QuestObjectiveID` = 0));
-- 25251 Final Confrontation (The Lost Isles): blobs in the old Idx1 layout while the points are retail; the turn-in blob (Idx1 2) joined objective 265314's point. Retail turn-in point 2129 2449 (37 yd from the nearest ender spawn). Fix: re-key blobs Blob0 0->1, Blob1 1->2, Blob2 2->0.
UPDATE `quest_poi` SET `Idx1` = CASE WHEN `BlobIndex` = 0 AND `Idx1` = 0 THEN 1 WHEN `BlobIndex` = 1 AND `Idx1` = 1 THEN 2 WHEN `BlobIndex` = 2 AND `Idx1` = 2 THEN 0 END
WHERE `QuestID` = 25251 AND ((`BlobIndex` = 0 AND `Idx1` = 0 AND `ObjectiveIndex` = 0 AND `QuestObjectiveID` = 265313) OR (`BlobIndex` = 1 AND `Idx1` = 1 AND `ObjectiveIndex` = 1 AND `QuestObjectiveID` = 265314) OR (`BlobIndex` = 2 AND `Idx1` = 2 AND `ObjectiveIndex` = -1 AND `QuestObjectiveID` = 0));
-- 26925 Araj the Summoner (Western Plaguelands): blobs in the old Idx1 layout while the points are retail; the turn-in blob (Idx1 1) joined objective 255923's point; points Idx1 0,2 differ from TDB 12.1.0. Retail turn-in point 1557 -1640 (59 yd from the nearest ender spawn). Fix: re-key blobs Blob1 0->1, Blob2 1->0; points Idx1 0,2 replaced by the TDB 12.1.0 set.
UPDATE `quest_poi` SET `Idx1` = CASE WHEN `BlobIndex` = 1 AND `Idx1` = 0 THEN 1 WHEN `BlobIndex` = 2 AND `Idx1` = 1 THEN 0 END
WHERE `QuestID` = 26925 AND ((`BlobIndex` = 1 AND `Idx1` = 0 AND `ObjectiveIndex` = 0 AND `QuestObjectiveID` = 255923) OR (`BlobIndex` = 2 AND `Idx1` = 1 AND `ObjectiveIndex` = -1 AND `QuestObjectiveID` = 0));
DELETE FROM `quest_poi_points` WHERE `QuestID` = 26925 AND `Idx1` IN (0, 2);
INSERT INTO `quest_poi_points` (`QuestID`, `Idx1`, `Idx2`, `X`, `Y`, `VerifiedBuild`) VALUES
(26925,0,0,1557,-1640,0),
(26925,2,0,1547,-1598,0);
-- 26999 A New Era for the Plaguelands (Western Plaguelands): blobs in the old Idx1 layout while the points are retail; the turn-in blob (Idx1 6) joined objective 264902's polygon; points Idx1 0,2,3,4,5 differ from TDB 12.1.0. Retail turn-in point 1786 -1699 (7 yd from the nearest ender spawn). Fix: re-key blobs Blob1 0->1, Blob3 1->2, Blob4 2->3, Blob6 3->4, Blob8 4->5, Blob9 5->6, Blob10 6->0; points Idx1 0,2,3,4,5 replaced by the TDB 12.1.0 set.
UPDATE `quest_poi` SET `Idx1` = CASE WHEN `BlobIndex` = 1 AND `Idx1` = 0 THEN 1 WHEN `BlobIndex` = 3 AND `Idx1` = 1 THEN 2 WHEN `BlobIndex` = 4 AND `Idx1` = 2 THEN 3 WHEN `BlobIndex` = 6 AND `Idx1` = 3 THEN 4 WHEN `BlobIndex` = 8 AND `Idx1` = 4 THEN 5 WHEN `BlobIndex` = 9 AND `Idx1` = 5 THEN 6 WHEN `BlobIndex` = 10 AND `Idx1` = 6 THEN 0 END
WHERE `QuestID` = 26999 AND ((`BlobIndex` = 1 AND `Idx1` = 0 AND `ObjectiveIndex` = 0 AND `QuestObjectiveID` = 264900) OR (`BlobIndex` = 3 AND `Idx1` = 1 AND `ObjectiveIndex` = 1 AND `QuestObjectiveID` = 264901) OR (`BlobIndex` = 4 AND `Idx1` = 2 AND `ObjectiveIndex` = 2 AND `QuestObjectiveID` = 264902) OR (`BlobIndex` = 6 AND `Idx1` = 3 AND `ObjectiveIndex` = 2 AND `QuestObjectiveID` = 264902) OR (`BlobIndex` = 8 AND `Idx1` = 4 AND `ObjectiveIndex` = 3 AND `QuestObjectiveID` = 264903) OR (`BlobIndex` = 9 AND `Idx1` = 5 AND `ObjectiveIndex` = 3 AND `QuestObjectiveID` = 264903) OR (`BlobIndex` = 10 AND `Idx1` = 6 AND `ObjectiveIndex` = -1 AND `QuestObjectiveID` = 0));
DELETE FROM `quest_poi_points` WHERE `QuestID` = 26999 AND `Idx1` IN (0, 2, 3, 4, 5);
INSERT INTO `quest_poi_points` (`QuestID`, `Idx1`, `Idx2`, `X`, `Y`, `VerifiedBuild`) VALUES
(26999,0,0,1786,-1699,0),
(26999,2,0,1617,-2117,0),
(26999,2,1,1683,-2117,0),
(26999,2,2,1714,-2081,0),
(26999,2,3,1716,-2017,0),
(26999,2,4,1711,-1783,0),
(26999,2,5,1684,-1683,0),
(26999,2,6,1616,-1683,0),
(26999,2,7,1549,-1750,0),
(26999,2,8,1518,-1781,0),
(26999,2,9,1518,-1953,0),
(26999,2,10,1582,-2085,0),
(26999,3,0,2082,-2450,0),
(26999,3,1,2087,-2384,0),
(26999,3,2,2051,-1949,0),
(26999,3,3,2019,-1749,0),
(26999,3,4,1915,-1782,0),
(26999,3,5,1822,-1983,0),
(26999,3,6,1782,-2084,0),
(26999,3,7,1815,-2182,0),
(26999,4,0,2016,-1649,0),
(26999,4,1,2082,-1584,0),
(26999,4,2,2086,-1512,0),
(26999,4,3,1976,-1285,0),
(26999,4,4,1949,-1516,0),
(26999,4,5,1983,-1617,0),
(26999,5,0,1916,-2350,0),
(26999,5,1,1985,-2343,0),
(26999,5,2,2085,-2318,0),
(26999,5,3,2019,-1749,0),
(26999,5,4,1915,-1782,0),
(26999,5,5,1820,-1848,0),
(26999,5,6,1815,-2048,0),
(26999,5,7,1815,-2182,0);

-- Stale turn-in blobs, shifted points and blobs without a point at the ender (hand-made)
-- 8468 Wanted: Thaelis the Hungerer (Eversong Woods): besides the right turn-in blob (Idx1 0, at Sergeant Kan'ren, 9512 -6840) a stale
-- build-21154 turn-in blob sits at Idx1 1, which joins the point of the kill objective (Thaelis, 9805 -6705), so a second "?" was drawn on
-- Thaelis. TDB 12.1.0 has one turn-in only. Fix: delete the stale blob (the objective keeps its own blob at Idx1 3, same point).
DELETE FROM `quest_poi` WHERE `QuestID` = 8468 AND `BlobIndex` = 1 AND `Idx1` = 1 AND `ObjectiveIndex` = -1;
-- 9667 Saving Princess Stillpine (Azuremyst Isle): the build-21154 rows are the old layout shifted by one against the points: the second
-- turn-in blob (Idx1 3) joined the point of the ObjectiveIndex 27 marker in Bristlelimb Village (-2427 -12167), and the ObjectiveIndex 27
-- blob (Idx1 2) joined a point next to Stillpine Hold (-1967 -11824). TDB 12.1.0 has one turn-in (Idx1 0, at Stillpine Ambassador Frasaboo, -1975
-- -11874, which Legion already has) and the ObjectiveIndex 27 marker on -2427 -12167 (its Idx1 3). Fix: delete the stale turn-in blob and
-- move the ObjectiveIndex 27 blob to Idx1 3.
DELETE FROM `quest_poi` WHERE `QuestID` = 9667 AND `BlobIndex` = 3 AND `Idx1` = 3 AND `ObjectiveIndex` = -1;
UPDATE `quest_poi` SET `Idx1` = 3 WHERE `QuestID` = 9667 AND `BlobIndex` = 2 AND `Idx1` = 2 AND `ObjectiveIndex` = 27;
-- 10624 A Haunted History (Shadowmoon Valley, Outland): a stale build-21154 turn-in blob (BlobIndex 2, Idx1 1) joins the first of the five
-- objective polygons (-3568 2204 ..), so a "?" was drawn over that objective area, and the polygon had no objective blob. In TDB 12.1.0
-- Idx1 1 is that objective blob (BlobIndex 0, objective 251675 / item 30716). Fix: turn the stale row into that objective blob. The real
-- turn-in (Idx1 0, at Chief Apothecary Hildagard -2963 2579) is untouched.
UPDATE `quest_poi` SET `BlobIndex` = 0, `ObjectiveIndex` = 0, `QuestObjectiveID` = 251675, `QuestObjectID` = 30716, `Flags` = 0
WHERE `QuestID` = 10624 AND `BlobIndex` = 2 AND `Idx1` = 1 AND `ObjectiveIndex` = -1;
-- 29650 Fel Ember (The Shattered Halls): the two turn-in blobs at Idx1 0 and 1 are right (TDB 12.1.0 the same); a third, stale build-21154
-- turn-in blob at Idx1 2 joins the objective's point (181 283), drawing a "?" on the objective site. Fix: delete it (the objective
-- keeps its own blob at Idx1 5, same point).
DELETE FROM `quest_poi` WHERE `QuestID` = 29650 AND `BlobIndex` = 2 AND `Idx1` = 2 AND `ObjectiveIndex` = -1;
-- 38376 The Search for the Highlord (Eastern Plaguelands / Broken Shore, paladin): a Legion-only turn-in blob for Lord Maxwell Tyrosus on
-- map 1500 (BlobIndex 1, Idx1 3, WorldMapAreaId 1031, build 21414) joins the retail Idx1 3 point, which is objective 278247's point at
-- Light's Hope (2278 -5277), so it was drawn at Eastern Plaguelands coordinates on the Broken Shore map. Tyrosus (91144, guid 366347) is a
-- quest ender spawned on map 1500 at -2781.56 -277.88. Fix: keep the blob but move it to the free Idx1 8 with one point on that spawn.
-- Objective 278247 keeps its own blob at Idx1 7 (same point); the Light's Hope turn-ins (Idx1 0..2) are untouched.
UPDATE `quest_poi` SET `Idx1` = 8 WHERE `QuestID` = 38376 AND `BlobIndex` = 1 AND `Idx1` = 3 AND `ObjectiveIndex` = -1 AND `MapID` = 1500;
DELETE FROM `quest_poi_points` WHERE `QuestID` = 38376 AND `Idx1` = 8;
INSERT INTO `quest_poi_points` (`QuestID`, `Idx1`, `Idx2`, `X`, `Y`, `VerifiedBuild`) VALUES (38376,8,0,-2782,-278,0);
-- 38714 Maiev's Trail (Azsuna): the blobs are a build-23877 sniff (0 = turn-in, 1 = objective 278345, 2 = ObjectiveIndex 26, 3 = spawn
-- tracking 1012702), but points Idx1 0 and 1 are shifted: Idx1 0 held objective 278345's point (3072 7377) and Idx1 1 a point near objective
-- 278346 (2915 7353), so the "?" was drawn on the first objective where nobody stands. Points 2 (3074 7290) and 3 (3016 7362) already fit
-- their blobs. Fix: points Idx1 0 and 1 take the TDB 12.1.0 turn-in point (3118 7191, Commander Jarod Shadowsong guid 296457 at 3117.56 7191.45) and objective
-- 278345's point (3072 7377).
DELETE FROM `quest_poi_points` WHERE `QuestID` = 38714 AND `Idx1` IN (0, 1);
INSERT INTO `quest_poi_points` (`QuestID`, `Idx1`, `Idx2`, `X`, `Y`, `VerifiedBuild`) VALUES (38714,0,0,3118,7191,0),(38714,1,0,3072,7377,0);
-- 40424 A Desperate Journey (Azsuna): two stale build-21154 turn-in blobs (Idx1 1 and 2) join the points of objectives 280821 (1257 4722)
-- and 281273 (1189 4655), drawing two extra "?" on objective sites. The real turn-in (Idx1 0, 1160 4562, at the ender 1167 4563) and the
-- objectives' own blobs (Idx1 3, 7, 8) are untouched. TDB 12.1.0 has one turn-in only. Fix: delete the two stale blobs.
DELETE FROM `quest_poi` WHERE `QuestID` = 40424 AND `BlobIndex` IN (1, 2) AND `Idx1` IN (1, 2) AND `BlobIndex` = `Idx1` AND `ObjectiveIndex` = -1;
-- 41771 Recharging the Blade (class hall map 1602): no blob pointed at the ender, Consular Celestos. The only turn-in blob (BlobIndex 1, Idx1 1, build 21154)
-- joins objective 285088's point (-773 -62), so the "?" sat on that objective. TDB 12.1.0's turn-in is one point on the ender (113340, guid
-- 11377465 at -1213.85 55.81) with spawn tracking 1139608, which Legion's own build-23877 spawn-tracking row at Idx1 3 also uses. Fix: move
-- the turn-in blob to the free Idx1 8 with that point and spawn tracking. Objective 285088 keeps its own blob at Idx1 7.
UPDATE `quest_poi` SET `Idx1` = 8, `WoDUnk1` = 1139608 WHERE `QuestID` = 41771 AND `BlobIndex` = 1 AND `Idx1` = 1 AND `ObjectiveIndex` = -1;
DELETE FROM `quest_poi_points` WHERE `QuestID` = 41771 AND `Idx1` = 8;
INSERT INTO `quest_poi_points` (`QuestID`, `Idx1`, `Idx2`, `X`, `Y`, `VerifiedBuild`) VALUES (41771,8,0,-1214,56,0);
-- 42479 The Mage Hunter (Azsuna / Violet Hold, map 1513): the two turn-in blobs at Idx1 0 and 1 are right (TDB 12.1.0 the same); a third,
-- stale build-21154 turn-in blob at Idx1 2 joins objective 284406's point (-864 4298). Fix: delete it (objective 284406 keeps its own blob at
-- Idx1 5, same point).
DELETE FROM `quest_poi` WHERE `QuestID` = 42479 AND `BlobIndex` = 1 AND `Idx1` = 2 AND `ObjectiveIndex` = -1;
