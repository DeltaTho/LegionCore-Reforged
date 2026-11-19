-- Western Plaguelands: "Darrowshire Town Square spell focus (DND)" 177528 (focus 944, used only by Create Relic Bundle
-- 18987 of item 15209) is spawned twice: at Darrowshire (guid 300014, EPL, kept) and in Andorhal (guid 300015,
-- 1384.4 -1515.3, area 193). Neither TDB 12.1 nor TDB 4.4.2 spawns 177528 anywhere; the Andorhal copy lets the bundle be
-- made in the wrong zone. Removes Legion's gameobject guid 300015.
DELETE FROM `gameobject` WHERE `guid` = 300015 AND `id` = 177528;
