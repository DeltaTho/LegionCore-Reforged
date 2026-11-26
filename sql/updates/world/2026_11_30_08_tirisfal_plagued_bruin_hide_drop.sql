-- Grisly Grizzlies (25056): Plagued Bruin Hide (52270) from Plagued Bruin (39049) drops 75% of the time, and only while the
-- quest needs it (the item is a quest item). The 37.351% from the old sniff data (Wowhead: 37.59% retail) made 5 hides a
-- grind of 13+ kills; the user asked for a noticeably higher rate. The row is only ever raised, never lowered.
UPDATE `creature_loot_template` SET `Chance` = 75, `QuestRequired` = 1 WHERE `Entry` = 39049 AND `Item` = 52270 AND `Reference` = 0 AND `Chance` < 75;
UPDATE `creature_loot_template` SET `QuestRequired` = 1 WHERE `Entry` = 39049 AND `Item` = 52270 AND `Reference` = 0;
