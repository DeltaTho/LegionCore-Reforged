-- Hillsbrad Foothills: the Domesticated Creepers 2349 of the Forsaken spider farm south of Southpoint Gate (Glorious Harvest:
-- "our spider domestication operations") are Undercity's, friendly to the Horde and hostile to the Alliance: faction 2213
-- (Undercity) in the retail sniff (TDB 1210.26091), present in the 7.3.5 FactionTemplate DB2. Legion and MoP had 22 (Beast -
-- Spider, hostile to all), the Giant Moss Creeper's faction from before 4.0.3 renamed them. The Domesticated Mine Creepers
-- 47205 already have Undercity 68 as in the sniff.
UPDATE `creature_template` SET `faction`=2213 WHERE `entry`=2349;
