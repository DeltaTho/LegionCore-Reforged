-- Arathi Highlands: a Drywhisker Digger in the Drywhisker Gorge cave stands on the cave floor instead of inside it.
-- Legion: Drywhisker Digger 2574 guid 97189 at -827.85 -3900.91 z 141.71, the same spot and height as both TDBs (their 285983) and
-- MoP's before dbf6920e. MoP measured the cave floor there (Md_Mushroomcave08.wmo) at 144.4-145.0 within 3 yd in the 5.4.8 vmaps,
-- 2.9 yd above the sniffed z. Legion's vmaps (tile 0000_39_33) give the same floor: 144.64 at the spot, 144.37-145.02 within 3 yd.
-- Ours: z 144.7, as MoP.
-- Overwrites Legion rows: creature 97189 position_z 141.71 -> 144.7.
UPDATE `creature` SET `position_z`=144.7 WHERE `guid`=97189 AND `id`=2574;
