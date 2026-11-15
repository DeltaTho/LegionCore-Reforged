-- Hillsbrad Foothills, the Sludge Fields: The Battle for Hillsbrad (28196) starts only from Clerk Horrace Whitesteed's journal
-- (63250). It dropped 82.5% of the time; both TDBs (4.4.2, retail 12.1.0) drop it every time (MoP 2026_11_03_10). Legion already
-- has no creature starter for 28196. A plain drop: the core hides it once 28196 is taken or done (LootItem StartQuest check).
UPDATE `creature_loot_template` SET `Chance`=100 WHERE `Entry`=47789 AND `Item`=63250;
