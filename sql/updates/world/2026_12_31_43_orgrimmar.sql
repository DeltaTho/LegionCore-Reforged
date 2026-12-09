-- GM teleports (game_tele) that dropped the player through the ground: points left at pre-Cataclysm heights where
-- Cataclysm rebuilt the terrain (TDB 12.1 and 4.4.2 carry the same stale rows). Each is put 0.5 above the terrain
-- height at the same x, y (read from the extracted 7.3.5 maps, GridMap height), keeping its facing. Chosen only where
-- spawns within 15 yd stand at that terrain height and none stand below it. Deliberately underground points
-- (Undercity, instance entrances in caves) are not touched.
UPDATE `game_tele` SET `position_z` = 34.04 WHERE `id` = 1272 AND `name` = 'ValleyOfHonor'; -- was 26.35, terrain 33.54
UPDATE `game_tele` SET `position_z` = 54.35 WHERE `id` = 1275 AND `name` = 'ValleyOfSpirits'; -- was 41.35, terrain 53.85
UPDATE `game_tele` SET `position_z` = 18.46 WHERE `id` = 1276 AND `name` = 'ValleyOfStrength'; -- was 9.51, terrain 17.96
UPDATE `game_tele` SET `position_z` = 20.06 WHERE `id` = 1227 AND `name` = 'TorKrenFarm'; -- was 17.37, terrain 19.56
UPDATE `game_tele` SET `position_z` = -31.28 WHERE `id` = 182 AND `name` = 'CampAparaje'; -- was -46.13, terrain -31.78
UPDATE `game_tele` SET `position_z` = -35.96 WHERE `id` = 925 AND `name` = 'SplithoofHold'; -- was -54.28, terrain -36.46
UPDATE `game_tele` SET `position_z` = 100.63 WHERE `id` = 382 AND `name` = 'FieldOfGiants'; -- was 91.94, terrain 100.13
UPDATE `game_tele` SET `position_z` = 100.55 WHERE `id` = 877 AND `name` = 'SishirCanyon'; -- was 97.41, terrain 100.05
UPDATE `game_tele` SET `position_z` = 86.76 WHERE `id` = 1318 AND `name` = 'WebwinderPath'; -- was 66.65, terrain 86.26
UPDATE `game_tele` SET `position_z` = 60.98 WHERE `id` = 591 AND `name` = 'MaldensOrchard'; -- was 52.46, terrain 60.48
UPDATE `game_tele` SET `position_z` = 16.73 WHERE `id` = 659 AND `name` = 'NesingwarysExpedition'; -- was 10.94, terrain 16.23
