-- Durotar, Valley of Trials, Echo Isles (zones 14, 6451, 6453): quest drops raised to MoP's rate where MoP's is higher (user rule
-- 2026-11-26; an internal script 14,6451,6453). Each UPDATE only raises (Chance < new value). Re-run at stage 7.
UPDATE `creature_loot_template` SET `Chance` = 20.7948 WHERE `Entry` = 3110 AND `Item` = 60615 AND `QuestRequired` = 1 AND `Chance` < 20.7948;
UPDATE `creature_loot_template` SET `Chance` = 100 WHERE `Entry` = 3183 AND `Item` = 4859 AND `QuestRequired` = 1 AND `Chance` < 100;
UPDATE `creature_loot_template` SET `Chance` = 89.1484 WHERE `Entry` = 3196 AND `Item` = 52564 AND `QuestRequired` = 1 AND `Chance` < 89.1484;
UPDATE `creature_loot_template` SET `Chance` = 80.4413 WHERE `Entry` = 3199 AND `Item` = 52564 AND `QuestRequired` = 1 AND `Chance` < 80.4413;
UPDATE `creature_loot_template` SET `Chance` = 80 WHERE `Entry` = 3281 AND `Item` = 4862 AND `QuestRequired` = 1 AND `Chance` < 80;
UPDATE `creature_loot_template` SET `Chance` = 100 WHERE `Entry` = 39452 AND `Item` = 60615 AND `QuestRequired` = 1 AND `Chance` < 100;
UPDATE `gameobject_loot_template` SET `Chance` = 100 WHERE `Entry` = 14980 AND `Item` = 16332 AND `QuestRequired` = 1 AND `Chance` < 100;
UPDATE `gameobject_loot_template` SET `Chance` = 100 WHERE `Entry` = 30894 AND `Item` = 58934 AND `QuestRequired` = 1 AND `Chance` < 100;
