-- Eastern Plaguelands, Journey's End (27527): Gidwin's Hearthstone (61379, spell 85609) takes the player into Light's Hope Chapel.
--
-- Legion before: the stone landed on the chapel's flight master, outside (2272.1 -5343.54 87.05: the spawn point of Georgia 12636).
-- Sourced: TDB 12.1 spell_target_position 85609 (map 0, 2294.56 -5334.66 90.7523), sniffed in 7.3.5 build 25937; "teleports you
--   into Light's Hope Chapel, facing the dwarf" (Wowhead item comments 2010-12-18, 2011-05-09 reply).
-- Ours: the facing (the TDBs have none): 1.45, towards the chapel door and the caravan outside (as MoP 0e82f7fb), until the chapel
--   Gidwin's spot is staged.
-- Replaces Legion's spell_target_position 85609 (position and facing 2.39).

DELETE FROM `spell_target_position` WHERE `id`=85609;
INSERT INTO `spell_target_position` (`id`,`target_map`,`target_position_x`,`target_position_y`,`target_position_z`,`target_orientation`) VALUES
(85609,0,2294.56,-5334.66,90.7523,1.45);
