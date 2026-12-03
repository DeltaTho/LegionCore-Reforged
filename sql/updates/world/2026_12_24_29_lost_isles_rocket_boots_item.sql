-- The Lost Isles, Lost Peak (24942 Zombies vs. Super Booster Rocket Boots): the Super Booster Rocket Boots item 52013 puts
-- the player into a pair of boots. Its spell 72891 is a bare script effect; spell_lost_isles_super_booster_rocket_boots
-- (lost_isles.cpp) casts 72889, which summons the boots 38802 and seats the player.
DELETE FROM `spell_script_names` WHERE `spell_id` = 72891 AND `ScriptName` = 'spell_lost_isles_super_booster_rocket_boots';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES (72891, 'spell_lost_isles_super_booster_rocket_boots');
