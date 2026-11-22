-- Swamp of Sorrows: every Shifting Mireglob, Purespring Elemental, Misty Grell and Duskfang a holder of the quest kills drops its
-- quest item (Secrets of the Mire 27876/27908, The Purespring 27902/27909, Breath of Mist 27904, Last Regrets 27910).
-- Sourced: both TDBs (4.4.2, 12.1.0) 100 %; Wowhead 27876 2011-02-23 "they all appear to have 100 % drop rates".
-- Legion had 85.0 / 86.3 / 86.3 / 66.5 % (Duskfang is a single spawn: one kill in three gave nothing). QuestRequired stays 1.
UPDATE `creature_loot_template` SET `Chance` = 100
WHERE (`Entry` = 46997 AND `Item` = 62593) OR (`Entry` = 46953 AND `Item` = 62609)
   OR (`Entry` = 46950 AND `Item` = 62749) OR (`Entry` = 47053 AND `Item` = 62714);
