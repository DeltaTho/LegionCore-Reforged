-- Eastern Plaguelands: every A Crazy Grab Bag 15902 (Augustus the Touched's shop) holds exactly one item.
-- Legion: item_loot_template 15902 is 52 rows, all GroupId 0, chances summing to 66.67 %: LootTemplate::Process rolls each
-- ungrouped row by itself (the bag is not epic, so the one-of-N ProcessItemLoot path is not used, Player.cpp), so about half of the
-- bags open empty and some hold two items (MoP user report 21, the same fault).
-- Now: the same 52 items in one group (GroupId 1): LootGroup::Process takes exactly one. The chances are Legion's own, scaled to
-- sum 100 (relative weights kept; the largest row takes the rounding remainder plus 0.001, so a roll never falls through:
-- LootGroup::Process drops every explicitly chanced row it passes, so a group that sums below 100 can still come up empty).
-- Legion's item list is kept (52 uncommon items of item level 48-49, chances in steps of 1/474: UWOW's drop-rate data). Both
-- TDBs (4.4.2, 12.1.0) and MoP's final state (73175d33, 2026_11_15_03 / _07) use another pool instead: three references
-- (24016 / 24031 / 24033, 304 items of item level 56-61) at 33 / 34 / 33 % in one group; MoP took the 302 uncommon ones in one
-- equal-chance reference. Legion has none of the TDB references and its own list is not shown worse, so only the roll is fixed
-- here (the pool choice is a lead for the user).
-- Legion rows replaced: item_loot_template 15902, all 52 rows (same items, GroupId 0 -> 1, chance scaled by 100 / 66.6671).
DELETE FROM `item_loot_template` WHERE `Entry`=15902 AND `Item` IN (10086,7523,7531,7540,7332,10205,7525,7528,7532,10127,10079,7477,7519,7530,9911,9912,10091,7520,9913,9936,9945,9962,10092,7522,7529,7541,7545,9951,9960,10087,10094,10201,7468,7521,7526,7543,9922,9928,9938,9947,9948,9952,9961,10067,10069,10088,9915,9937,10076,10206,7534,9924) AND `Currency`=0;
INSERT INTO `item_loot_template` (`Entry`,`Item`,`Currency`,`Reference`,`Chance`,`QuestRequired`,`LootMode`,`GroupId`,`MinCount`,`MaxCount`) VALUES
(15902,10086,0,0,7.2805,0,1,1,1,1),
(15902,7523,0,0,4.1139,0,1,1,1,1),
(15902,7531,0,0,3.7974,0,1,1,1,1),
(15902,7540,0,0,3.481,0,1,1,1,1),
(15902,7332,0,0,3.1645,0,1,1,1,1),
(15902,10205,0,0,3.1645,0,1,1,1,1),
(15902,7525,0,0,2.848,0,1,1,1,1),
(15902,7528,0,0,2.848,0,1,1,1,1),
(15902,7532,0,0,2.848,0,1,1,1,1),
(15902,10127,0,0,2.848,0,1,1,1,1),
(15902,10079,0,0,2.5317,0,1,1,1,1),
(15902,7477,0,0,2.2152,0,1,1,1,1),
(15902,7519,0,0,2.2152,0,1,1,1,1),
(15902,7530,0,0,2.2152,0,1,1,1,1),
(15902,9911,0,0,2.2152,0,1,1,1,1),
(15902,9912,0,0,2.2152,0,1,1,1,1),
(15902,10091,0,0,2.2152,0,1,1,1,1),
(15902,7520,0,0,1.8987,0,1,1,1,1),
(15902,9913,0,0,1.8987,0,1,1,1,1),
(15902,9936,0,0,1.8987,0,1,1,1,1),
(15902,9945,0,0,1.8987,0,1,1,1,1),
(15902,9962,0,0,1.8987,0,1,1,1,1),
(15902,10092,0,0,1.8987,0,1,1,1,1),
(15902,7522,0,0,1.5823,0,1,1,1,1),
(15902,7529,0,0,1.5823,0,1,1,1,1),
(15902,7541,0,0,1.5823,0,1,1,1,1),
(15902,7545,0,0,1.5823,0,1,1,1,1),
(15902,9951,0,0,1.5823,0,1,1,1,1),
(15902,9960,0,0,1.5823,0,1,1,1,1),
(15902,10087,0,0,1.5823,0,1,1,1,1),
(15902,10094,0,0,1.5823,0,1,1,1,1),
(15902,10201,0,0,1.5823,0,1,1,1,1),
(15902,7468,0,0,1.2658,0,1,1,1,1),
(15902,7521,0,0,1.2658,0,1,1,1,1),
(15902,7526,0,0,1.2658,0,1,1,1,1),
(15902,7543,0,0,1.2658,0,1,1,1,1),
(15902,9922,0,0,1.2658,0,1,1,1,1),
(15902,9928,0,0,1.2658,0,1,1,1,1),
(15902,9938,0,0,1.2658,0,1,1,1,1),
(15902,9947,0,0,1.2658,0,1,1,1,1),
(15902,9948,0,0,1.2658,0,1,1,1,1),
(15902,9952,0,0,1.2658,0,1,1,1,1),
(15902,9961,0,0,1.2658,0,1,1,1,1),
(15902,10067,0,0,1.2658,0,1,1,1,1),
(15902,10069,0,0,1.2658,0,1,1,1,1),
(15902,10088,0,0,1.2658,0,1,1,1,1),
(15902,9915,0,0,0.9493,0,1,1,1,1),
(15902,9937,0,0,0.9493,0,1,1,1,1),
(15902,10076,0,0,0.9493,0,1,1,1,1),
(15902,10206,0,0,0.9493,0,1,1,1,1),
(15902,7534,0,0,0.3165,0,1,1,1,1),
(15902,9924,0,0,0.3165,0,1,1,1,1);
