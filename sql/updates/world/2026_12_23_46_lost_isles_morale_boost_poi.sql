-- The Lost Isles (25122 Morale Boost): the quest map shows Ace, Izzy, Gobber, the other goblins and the turn-in where
-- they are, as TDB 12.1 (build 66384). Legion's quest_poi rows and their points did not match: Ace's blob (Idx1 2) sat
-- at 1815,1839, Izzy's (Idx1 3) at 1938,1831, Gobber's (Idx1 4) carried the survivors' route, the turn-in (Idx1 5) the
-- objective-26 blob. Rebuilt on TDB's Idx1 layout: 0 turn-in 1876,1878; 1 Ace 1763,1809; 2 Izzy 1827,1809; 3 Gobber
-- 1913,1808 (all three on their Legion spawns); 4 survivors (10 points); 5 objective index 26 (9 points); 6 objective
-- index 32 1781,1887. Kept from Legion: WorldMapAreaId 544 (TDB's UiMapID 174 is post-8.0) and the Flags of its
-- 7.x-sniffed siblings 25058/25123/25125 (turn-in 7, objectives and 26 -> 1, 32 -> 2). SpawnTrackingID (WoDUnk1) 0.
DELETE FROM `quest_poi` WHERE `QuestID` = 25122;
DELETE FROM `quest_poi_points` WHERE `QuestID` = 25122;
INSERT INTO `quest_poi` (`QuestID`,`BlobIndex`,`Idx1`,`ObjectiveIndex`,`QuestObjectiveID`,`QuestObjectID`,`MapID`,`WorldMapAreaId`,`Floor`,`Priority`,`Flags`,`WorldEffectID`,`PlayerConditionID`,`WoDUnk1`,`AlwaysAllowMergingBlobs`,`VerifiedBuild`) VALUES
(25122,0,0,-1,0,0,648,544,0,0,7,0,0,0,0,0),
(25122,0,1,0,264649,38441,648,544,0,0,1,0,0,0,0,0),
(25122,0,2,1,264650,38647,648,544,0,0,1,0,0,0,0,0),
(25122,0,3,2,264651,38746,648,544,0,0,1,0,0,0,0,0),
(25122,0,4,3,264652,38409,648,544,0,0,1,0,0,0,0,0),
(25122,0,5,26,0,0,648,544,0,0,1,0,0,0,0,0),
(25122,0,6,32,0,0,648,544,0,0,2,0,0,0,0,0);
INSERT INTO `quest_poi_points` (`QuestID`,`Idx1`,`Idx2`,`X`,`Y`,`VerifiedBuild`) VALUES
(25122,0,0,1876,1878,0),
(25122,1,0,1763,1809,0),
(25122,2,0,1827,1809,0),
(25122,3,0,1913,1808,0),
(25122,4,0,1759,1794,0),(25122,4,1,1785,1794,0),(25122,4,2,1934,1802,0),(25122,4,3,2067,1814,0),(25122,4,4,2048,1842,0),
(25122,4,5,1772,1989,0),(25122,4,6,1763,1981,0),(25122,4,7,1756,1963,0),(25122,4,8,1754,1948,0),(25122,4,9,1755,1803,0),
(25122,5,0,1759,1791,0),(25122,5,1,1759,1791,0),(25122,5,2,2049,1803,0),(25122,5,3,2065,1807,0),(25122,5,4,2056,1843,0),
(25122,5,5,1768,1977,0),(25122,5,6,1755,1964,0),(25122,5,7,1752,1948,0),(25122,5,8,1759,1793,0),
(25122,6,0,1781,1887,0);
