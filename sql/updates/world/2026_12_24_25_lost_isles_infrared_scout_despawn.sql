-- The Lost Isles, 14238 Infrared = Infradead: the Orc Scout 36100 goes with the Infrared aura 68338. When the aura ends (abandon,
-- hand-in, or Kilag's "I... lost my scout" option before he gives a new one) the player's scout despawns, so the old one no
-- longer stands beside the new one (spell_lost_isles_infrared_orc_scout, lost_isles.cpp).
DELETE FROM `spell_script_names` WHERE `spell_id`=68338 AND `ScriptName`='spell_lost_isles_infrared_orc_scout';
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(68338,'spell_lost_isles_infrared_orc_scout');
