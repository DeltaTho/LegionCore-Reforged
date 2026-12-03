-- The Lost Isles, 24817 A Goblin in Shark's Clothing: The Hammer's map area belongs to the kill objective.
-- Legion today: quest_poi 24817 Idx1 4 (the strait) has QuestObjectiveID 265687 (kill The Hammer, StorageIndex 1) but
-- ObjectiveIndex 0 (the controller objective's index).
-- Sourced: TDB 12.1.0 quest_poi 24817 (ObjectiveIndex 1 / 265687). Port of MoP 2026_12_12_43 (L3 F07); the objective id is
-- already right here, only the index changes. Guarded on the old value.
UPDATE `quest_poi` SET `ObjectiveIndex` = 1 WHERE `QuestID` = 24817 AND `Idx1` = 4 AND `QuestObjectiveID` = 265687 AND `ObjectiveIndex` = 0;
