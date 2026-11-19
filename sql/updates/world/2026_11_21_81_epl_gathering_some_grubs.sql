-- Eastern Plaguelands, Gathering Some Grub(s) 27456 (Rimblat Earthshatter, Light's Hope Chapel): every Carrion Grub 8603 drops one
-- Slab of Carrion Worm Meat 13853 and every Carrion Devourer 8605 two, for a player on the quest.
--  * Sourced: "Carrion Grubs drop 1 Slab - Carrion Devourers drop 2 Slabs" (comment 2010-12-08 [+9]) and the quest text ("larger
--    worms mean more meat"). Legion had 53.7 % / 56.0 % chances and 1-2 slabs on the devourer.
--  * Ours: the 100 % chance. The comment reads as one / two per kill; no source gives a rate, and the user's rule for quest drops
--    is the less grindy value when unsure (MoP's rows, tested by the user, were 100 %).
-- Legion rows overwritten: creature_loot_template 8603/13853 Chance 53.6616 -> 100; 8605/13853 Chance 56.0421 -> 100, MinCount 1 ->
-- 2. Rimblat's faction (2167, the TDBs') is already Legion's: nothing to do.
-- Ported-from: MoP 5.4.8 f85e026e.
UPDATE `creature_loot_template` SET `Chance`=100 WHERE `Entry`=8603 AND `Item`=13853 AND `Reference`=0;
UPDATE `creature_loot_template` SET `Chance`=100, `MinCount`=2, `MaxCount`=2 WHERE `Entry`=8605 AND `Item`=13853 AND `Reference`=0;
