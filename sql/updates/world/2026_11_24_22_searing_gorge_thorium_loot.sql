-- Searing Gorge: Dark Ministry's spherules, the Twilight Collars, the Fire-Gizzards and Recon Essentials' two parts drop every time.
-- Legion before [V]: spherules 82.7 / 84.6 / 84.8 % (Letherio 62823, Finister 62824, Kiyuubi 62825); Twilight Collar 62822
-- 79.8-85.5 % from the cultists, 38.8-70.9 % from the ministers; Fire-Gizzard 62914 85 %; Smithing Tuyere 18959 13.0 % (Steamsmith
-- 5840); Lookout's Spyglass 18960 0.19 % from the Lookout 8566 (12.7 % from the Steamsmith). All QuestRequired 1.
-- Sourced: both TDBs 100 % for the three spherules, the ministers' collars, Tuyere from 5840 and Spyglass from 8566; Wowhead 62822
-- 2011-09-30 [+4] "100 % drop rate"; the user's less-grindy rule for the cultists' collars and the Fire-Gizzard (MoP 90b29178).
-- Kept: the Steamsmith's Spyglass row (12.7 %; Cata Classic comments say Steamsmiths drop it).
UPDATE `creature_loot_template` SET `Chance`=100 WHERE (`Entry`,`Item`) IN ((47309,62825),(47310,62823),(47311,62824));
UPDATE `creature_loot_template` SET `Chance`=100 WHERE `Item`=62822 AND `Entry` IN (5860,5861,5862,8419,47309,47310,47311);
UPDATE `creature_loot_template` SET `Chance`=100 WHERE `Entry`=9318 AND `Item`=62914;
UPDATE `creature_loot_template` SET `Chance`=100 WHERE (`Entry`,`Item`) IN ((5840,18959),(8566,18960));
