-- Quests with a reward package (QuestPackageID) whose package item was also a fixed reward (RewardItem): turned in,
-- they gave the item twice (Durotar, That's the End of That Raptor 25195: two Zen'taji's Cloaks).
--
-- 7.3.5 moved these old-world rewards into QuestPackageItem.db2 (a class-filtered list, DisplayType 1). Retail's quest
-- data then has no fixed reward for that item: in the TDB 12.1 sniff all 100 of these quests send RewardItem1-4
-- without the package item (66 same package and no item at all; 7 keep other fixed items; 17 under a later package id;
-- 10 no longer have a package). world_legion kept the pre-package RewardItem, and the core, like TrinityCore's
-- Player::RewardQuest, gives both the fixed items and the package item, so the item came twice. For a package with
-- class variants (e.g. 923: 5605 or 157016) the other class got 5605 on top of its own item.
--
-- The package item is removed from RewardItem; the package keeps giving it to the classes it is filtered for.
-- 8149/8150 keep 20009/20010 (as retail). 26356 gets retail's fixed items 2842, 3342, 3343 (it had 2842, -, 3344,
-- 3343: the gap left 3343 ungiven, as the core counts only the filled slots) and 3344 stays the package item.
-- Not done here: retail also gives 27553 for 9823/9848 and 24579/24581 for 13408/13409, which Legion never had.
UPDATE `quest_template` SET `RewardItem1` = 0, `RewardAmount1` = 0
WHERE `RewardItem1` IN (2186, 2691, 2900, 4114, 4124, 4130, 5341, 5605, 5812, 7509, 11469, 12185, 17692, 18951, 19024, 19039, 20724, 21326, 23399, 24113, 24334, 25505, 25616, 25617, 26016, 26017, 31715, 32694, 32695, 32863, 32864, 40476, 40477, 52614, 52650, 52914, 53357, 53376, 53384, 53398, 54941, 54942, 54966, 54967, 54968, 57204, 57254, 57255, 57257, 57258, 57387, 57388, 59788, 59798, 60644, 60937, 61106, 61398, 62991, 63194, 63245, 63632, 63633, 64501, 64502, 64503, 64504, 64505, 64506, 64597, 64627, 65286, 65667, 65676, 68014, 69219, 74586, 82984, 87265, 88371, 88376, 88577, 88583, 88585, 88590, 133828, 139790)
AND `RewardItem2` = 0 AND `RewardItem3` = 0 AND `RewardItem4` = 0 AND `ID` IN (
866,923,4621,6641,7838,8306,8481,8890,9472,9488,9528,9628,9670,9683,9823,9848,10838,11053,11071,11084,11092,13408,13409,13512,13587,13712,14438,24913,24958,25141,25147,25179,25195,25369,25377,25431,25450,25453,25465,25466,25467,25724,25873,25874,26345,26466,26599,26602,26614,26765,26797,27482,27859,27911,27937,28053,28058,28177,28178,28179,28189,28220,28331,28419,28420,28421,28598,28762,28766,28770,28772,28774,28793,28795,28797,28809,28811,28813,29078,29079,29081,29082,29112,29723,29786,29877,29947,30651,30656,30773,30894,30978,31140,31144,31157,37536,42837);

UPDATE `quest_template` SET `RewardItem2` = 0, `RewardAmount2` = 0, `RewardItem3` = 0, `RewardAmount3` = 0,
`RewardItem4` = 0, `RewardAmount4` = 0 WHERE `ID` IN (8149, 8150);

UPDATE `quest_template` SET `RewardItem2` = 3342, `RewardAmount2` = 1, `RewardItem3` = 3343, `RewardAmount3` = 1,
`RewardItem4` = 0, `RewardAmount4` = 0 WHERE `ID` = 26356;
