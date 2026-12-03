-- The Lost Isles, 14243 Warchief's Revenge: the Rope Ladders at the Vengeance Wake's hull take you back aboard.
-- GO 196396 / 196397 Rope Ladder (type 22, phase mask 1032) make the clicking player cast 68838 / 68840 "Rope Ladder A/B -
-- Cover", a script effect nothing handled: the click did nothing and a player in the sea by the ships could not climb back
-- to Thrall. spell_lost_isles_rope_ladder_cover makes him cast the jump 68488 / 68489 (JUMP_DEST to DB), which had no
-- spell_target_position in Legion: the lower deck beside each ladder, 7 yd above it, among the deck's sailor spawns (z 3.2-3.3).
-- Sourced: the GO -> spell -> jump pairing (names, id block). The destinations are MoP's rows (MoPCore lineage, in neither TDB).
DELETE FROM `spell_target_position` WHERE `id` IN (68488,68489);
INSERT INTO `spell_target_position` (`id`,`target_map`,`target_position_x`,`target_position_y`,`target_position_z`,`target_orientation`) VALUES
(68488,648,966.962,3821.43,3.187,0),
(68489,648,988.102,3811.07,3.08783,0);

DELETE FROM `spell_script_names` WHERE `spell_id` IN (68838,68840) AND `ScriptName` = 'spell_lost_isles_rope_ladder_cover';
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(68838,'spell_lost_isles_rope_ladder_cover'),
(68840,'spell_lost_isles_rope_ladder_cover');
