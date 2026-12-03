-- The Lost Isles, 14238 Infrared = Infradead: the SI:7 Assassins of the Wild Overlook come back in 120 s, as in both TDBs
-- (Legion had 300 s on all 52; the vale plants are 120 s already). Only rows still at Legion's 300 s are touched.
UPDATE `creature` SET `spawntimesecs` = 120 WHERE `map` = 648 AND `id` = 36092 AND `spawntimesecs` = 300;
