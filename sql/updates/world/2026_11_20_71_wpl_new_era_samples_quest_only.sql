-- Western Plaguelands, A New Era for the Plaguelands (26999): the four samples drop only for players on the quest.
--  * Sourced: TDB 4.4.2 and 12.1.0 creature_loot_template QuestRequired 1 on the 44482 / 60762 sample (the other three are not in
--    the TDBs' loot of those creatures); mop_world has all four quest-only. Ours: the other three follow 44482's.
--    Legion had QuestRequired 0 on 1817/60763, 1822/60761, 1824/60760, 44482/60762, so every player looted them. Chances unchanged.
UPDATE `creature_loot_template` SET `QuestRequired` = 1 WHERE (`Entry`, `Item`) IN ((1817, 60763), (1822, 60761), (1824, 60760), (44482, 60762));
