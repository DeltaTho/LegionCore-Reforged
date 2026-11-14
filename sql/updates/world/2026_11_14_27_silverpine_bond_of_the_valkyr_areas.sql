-- FOR A2: lands with A2's port of spell_silverpine_bond_of_the_valkyr (useless or wrong without that AuraScript).
-- Silverpine Forest: Bond of the Val'kyr (83979) keeps Agatha with the player from Rise, Forsaken taken until No Escape is
-- turned in: zone-wide and on Fenris Isle, Fenris Keep, the Shining Strand, Lordamere Lake and Forsaken High Command, as both
-- TDBs give it (the user's b179e298 986_65; MoP's zone-wide row was there before). Legion has none of these rows.
DELETE FROM `spell_area` WHERE `spell` = 83979 AND `area` IN (130, 172, 235, 927, 1338, 5369);
INSERT INTO `spell_area` (`spell`, `area`, `quest_start`, `quest_end`, `aura_spell`, `racemask`, `classmask`, `active_event`, `gender`, `autocast`, `quest_start_status`, `quest_end_status`) VALUES
(83979, 130, 27097, 27099, 0, 0, 0, 0, 2, 1, 74, 11),
(83979, 172, 27097, 27099, 0, 0, 0, 0, 2, 1, 74, 11),
(83979, 235, 27097, 27099, 0, 0, 0, 0, 2, 1, 74, 11),
(83979, 927, 27097, 27099, 0, 0, 0, 0, 2, 1, 74, 11),
(83979, 1338, 27097, 27099, 0, 0, 0, 0, 2, 1, 74, 11),
(83979, 5369, 27097, 27099, 0, 0, 0, 0, 2, 1, 74, 11);
