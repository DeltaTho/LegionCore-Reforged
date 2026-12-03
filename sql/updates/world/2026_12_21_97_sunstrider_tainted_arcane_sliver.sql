-- The Tainted Arcane Sliver starts quest 8338. AzerothCore drops it as ordinary loot.
-- Preserve Legion's 100% chance, difficulty mask and Horde loot condition.
UPDATE `creature_loot_template`
SET `QuestRequired` = 0
WHERE `Entry` = 15298 AND `Item` = 20483 AND `Currency` = 0 AND `QuestRequired` = 1;
