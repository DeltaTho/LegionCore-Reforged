-- Durotar: every Dreadmaw Toothgnasher (39452) drops its 25-40 Crocolisk Teeth (60615) for Lost But Not Forgotten (25193, 250 teeth).
-- Legion had 68.07 %. Sourced: both TDBs 100 % 25-40; Wowhead 2012-08-11 [+2], 2011-02-14 [+2] (7-8 crocolisks for the quest).
-- Overwrites Legion's creature_loot_template 39452/60615 Chance 68.0712. The river crocolisks (3110, 17.76 % x25-40) are left.
UPDATE `creature_loot_template` SET `Chance` = 100 WHERE `Entry` = 39452 AND `Item` = 60615 AND `Reference` = 0;
