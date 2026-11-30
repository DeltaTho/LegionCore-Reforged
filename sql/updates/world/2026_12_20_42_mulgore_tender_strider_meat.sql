-- Mulgore, Kyle's Gone Missing! (11129): Tender Strider Meat (33009) also drops from Elder Plainstriders (2957) and
-- Mazzranache (3068), as in both TDBs (12.1.0 and 4.4.2: 2956 / 2957 / 3068 at 50 % quest-only). Legion has only the Adult
-- Plainstrider row (2956, 100 %, kept: higher than the sources). LootMode 0 = every difficulty, as Legion's row.
-- Removes no Legion row.
DELETE FROM `creature_loot_template` WHERE `Item`=33009 AND `Entry` IN (2957,3068);
INSERT INTO `creature_loot_template` (`Entry`,`Item`,`Currency`,`Reference`,`Chance`,`QuestRequired`,`LootMode`,`GroupId`,`MinCount`,`MaxCount`,`Shared`,`Comment`) VALUES
(2957,33009,0,0,50,1,0,0,1,1,0,'Elder Plainstrider - Tender Strider Meat (11129)'),
(3068,33009,0,0,50,1,0,0,1,1,0,'Mazzranache - Tender Strider Meat (11129)');
