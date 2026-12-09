-- Azshara B6 draft 92 (Legion only): Mysterious Azsharite (14370) - three of the four Azsharite Formation kinds gave nothing.
-- TDB 12.1 loot ids: 152620 9819, 152621 9820, 152622 9676, 152631 9676. Legion: 152621/152622 Data1 0, loot 9676 without rows.
-- Notes 10839/10840 keep TDB's shape (not quest-bound, 5.5 / 5.9 %); Legion's 9819 rows are untouched.
UPDATE `gameobject_template` SET `Data1` = 9820, `questItem1` = 49207 WHERE `entry` = 152621;
UPDATE `gameobject_template` SET `Data1` = 9676, `questItem1` = 49207 WHERE `entry` = 152622;
DELETE FROM `gameobject_loot_template` WHERE `Entry` IN (9676, 9820);
INSERT INTO `gameobject_loot_template` (`Entry`,`Item`,`Currency`,`Reference`,`Chance`,`QuestRequired`,`LootMode`,`GroupId`,`MinCount`,`MaxCount`,`Comment`) VALUES
(9676,49207,0,0,100,1,1,0,1,1,'Azsharite Formation - Azsharite Sample (14370)'),
(9676,10714,0,0,100,1,1,0,1,1,'Azsharite Formation - Crystallized Azsharite (3602)'),
(9676,10839,0,0,5.5,0,1,0,1,1,'Azsharite Formation - Crystallized Note'),
(9676,10840,0,0,5.9,0,1,0,1,1,'Azsharite Formation - Crystallized Note'),
(9820,49207,0,0,100,1,1,0,1,1,'Azsharite Formation - Azsharite Sample (14370)'),
(9820,10714,0,0,100,1,1,0,1,1,'Azsharite Formation - Crystallized Azsharite (3602)'),
(9820,10839,0,0,5.5,0,1,0,1,1,'Azsharite Formation - Crystallized Note'),
(9820,10840,0,0,5.9,0,1,0,1,1,'Azsharite Formation - Crystallized Note');
