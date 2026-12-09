-- Azshara, First Degree Mortar (14471): the Spitelash Myrmidons of the Forlorn Ridge / Ruins of Eldarath drop nothing.
-- Port of MoP (2026_12_16_20), adapted: Legion's Spitelash Screamer 6193 already has lootid 0; the Myrmidon 6196
-- (level 10-60 scaled, 66 spawns on a 10 s spawn time, killed a dozen at a time by the mortars) still carries four
-- classic rows: 1645 Moonberry Juice, 3928 Superior Healing Potion, 4603 Raw Spotted Yellowtail, 7973 Big-mouth Clam.
-- Sourced: neither TDB (4.4.2, 12.1.0) has a creature_loot_template row for 6196; Wowhead 6196 2011-11-18 [+5] and
-- reply (mortar targets cannot be looted; the north-east group "dropped nothing"), 2012-04-24 [+4].
-- Legion rows removed: creature_loot_template Entry 6196 (4 rows, listed above). No other template uses lootid 6196.
UPDATE `creature_template` SET `lootid` = 0 WHERE `entry` = 6196;
DELETE FROM `creature_loot_template` WHERE `Entry` = 6196;
