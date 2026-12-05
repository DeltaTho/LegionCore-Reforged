-- Northern Barrens: three quests' map markers point at the right objective and place.
--
-- 1. A Captain's Vengeance (891): Legion's three objectives' areas all carry ObjectiveIndex 0, so the client ties Cannoneer
--    Pyre's area and the three medal areas to the Buckland objective and hides them once Buckland 34753 is dead. The rows'
--    own QuestObjectiveID already names the right objective (254683 Pyre 34752 = index 1, 254684 the medals 5078 = index 2;
--    TDB 12.1 by position, MoP b4f47f82): only ObjectiveIndex changes. Buckland's area (Idx1 1, index 0), the quest-giver and
--    reward markers (Idx1 0 / 6), coordinates and maps (the two medal areas in map area 607) stay.
-- 2. Crossroads Caravan Delivery (13975): its one objective marker is tied to objective 269006, the Cleaned-up Gun 46714
--    Rocco hands over as the quest's StartItem, so the client counts it done on accept and the marker never shows. It now
--    names the escort objective 264970 (index 1, credit 65892) and stands on Rocco Whipshank 34578 (Legion spawn 85773 at
--    221.5,-2936.2) instead of the ride start 50 yd south-west (MoP 59466497, play test 2026-11-24; ours as on MoP).
-- 3. Into the Raptor's Den (905): the Yellow Raptor Nest marker (Idx1 3, objective 254500) is 26 yd south-west of the nest,
--    at the foot of its hill; it now sits on the nest (spell focus 195311 guid 32517 at -1106.8,-2557.5, credit bunny
--    34962 guid 250658). Retail has Legion's point; the move is the user's call on MoP (2b8ccf95, play test 2026-11-25).
UPDATE `quest_poi` SET `ObjectiveIndex` = 1 WHERE `QuestID` = 891 AND `BlobIndex` = 0 AND `Idx1` = 2 AND `QuestObjectiveID` = 254683;
UPDATE `quest_poi` SET `ObjectiveIndex` = 2 WHERE `QuestID` = 891 AND `Idx1` IN (3, 4, 5) AND `QuestObjectiveID` = 254684;
UPDATE `quest_poi` SET `ObjectiveIndex` = 1, `QuestObjectiveID` = 264970, `QuestObjectID` = 65892 WHERE `QuestID` = 13975 AND `BlobIndex` = 0 AND `Idx1` = 1;
UPDATE `quest_poi_points` SET `X` = 222, `Y` = -2936 WHERE `QuestID` = 13975 AND `Idx1` = 1 AND `Idx2` = 0;
UPDATE `quest_poi_points` SET `X` = -1107, `Y` = -2557 WHERE `QuestID` = 905 AND `Idx1` = 3 AND `Idx2` = 0;
