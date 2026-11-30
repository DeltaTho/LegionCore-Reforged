-- Mulgore + Camp Narache: quest-only drops that Legion has below 100% are raised to MoP's 100% (user rule 2026-11-26: quest drop
-- rates match MoP's where MoP's is higher). Output of an internal script 215,6452 over the whole zone: twelve rows,
-- Legion's 90% / 80% (harpies, prowlers and the wolf, boar and quilboar items of old sniff statistics) become 100%. Only raised,
-- each guarded by QuestRequired = 1 AND Chance < 100; nothing else in the loot tables is touched.
UPDATE `creature_loot_template` SET `Chance` = 100 WHERE `Entry` = 2956 AND `Item` = 4759 AND `QuestRequired` = 1 AND `Chance` < 100;
UPDATE `creature_loot_template` SET `Chance` = 100 WHERE `Entry` = 2957 AND `Item` = 4759 AND `QuestRequired` = 1 AND `Chance` < 100;
UPDATE `creature_loot_template` SET `Chance` = 100 WHERE `Entry` = 2958 AND `Item` = 4758 AND `QuestRequired` = 1 AND `Chance` < 100;
UPDATE `creature_loot_template` SET `Chance` = 100 WHERE `Entry` = 2959 AND `Item` = 4758 AND `QuestRequired` = 1 AND `Chance` < 100;
UPDATE `creature_loot_template` SET `Chance` = 100 WHERE `Entry` = 2960 AND `Item` = 4758 AND `QuestRequired` = 1 AND `Chance` < 100;
UPDATE `creature_loot_template` SET `Chance` = 100 WHERE `Entry` = 2960 AND `Item` = 4803 AND `QuestRequired` = 1 AND `Chance` < 100;
UPDATE `creature_loot_template` SET `Chance` = 100 WHERE `Entry` = 2962 AND `Item` = 4751 AND `QuestRequired` = 1 AND `Chance` < 100;
UPDATE `creature_loot_template` SET `Chance` = 100 WHERE `Entry` = 2963 AND `Item` = 4751 AND `QuestRequired` = 1 AND `Chance` < 100;
UPDATE `creature_loot_template` SET `Chance` = 100 WHERE `Entry` = 2964 AND `Item` = 4752 AND `QuestRequired` = 1 AND `Chance` < 100;
UPDATE `creature_loot_template` SET `Chance` = 100 WHERE `Entry` = 2965 AND `Item` = 4753 AND `QuestRequired` = 1 AND `Chance` < 100;
UPDATE `creature_loot_template` SET `Chance` = 100 WHERE `Entry` = 3068 AND `Item` = 4759 AND `QuestRequired` = 1 AND `Chance` < 100;
UPDATE `creature_loot_template` SET `Chance` = 100 WHERE `Entry` = 3566 AND `Item` = 5203 AND `QuestRequired` = 1 AND `Chance` < 100;
