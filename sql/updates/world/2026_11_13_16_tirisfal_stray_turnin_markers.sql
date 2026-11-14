-- Tirisfal Glades: A Scarlet Letter and Graverobbers show their turn-in on the map at their ender only
-- Each had a second turn-in point (ObjectiveIndex -1) from build 21154 next to its build-23877 one: A Scarlet Letter
-- (24979) on Lilian Voss (2443, 1601) as well as on its ender Deathguard Simmer (2221, 1011); Graverobbers (24997) at
-- (2552, 411) as well as on its ender Apprentice Crispin (2802, 250). The client showed the stale one. Removes only those
-- two quest_poi rows and their points; the objective points (Lilian's own, index 4) stay.
DELETE FROM `quest_poi` WHERE (`QuestID` = 24979 AND `BlobIndex` = 1 AND `Idx1` = 1 AND `ObjectiveIndex` = -1)
  OR (`QuestID` = 24997 AND `BlobIndex` = 3 AND `Idx1` = 1 AND `ObjectiveIndex` = -1);
DELETE FROM `quest_poi_points` WHERE (`QuestID` = 24979 AND `Idx1` = 1) OR (`QuestID` = 24997 AND `Idx1` = 1);
