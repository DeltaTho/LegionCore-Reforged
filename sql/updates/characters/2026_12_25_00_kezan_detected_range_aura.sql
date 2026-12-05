-- Kezan/Lost Isles: remove the saved Increased Mod Detected Range 76651 from characters
-- Cause: the Fourth and Goal kicking shredder (npc_bilgewater_buccaneer_2, kezan.cpp) cast 76651 on the player
-- (UWOW's, kept by 441b8089). 7.3.5 DB2: one effect, SPELL_AURA_MOD_DETECTED_RANGE (152) +1000, infinite duration,
-- death-persistent, so it was saved in character_aura and Creature::GetAttackDistance added 1000 yd for every creature up
-- to max level - 5: from Fourth and Goal on, hostile mobs in Kezan (villa pigs, Hired Looters) and the Lost Isles
-- (Teraptor Hatchlings in Shipwreck Shore) aggroed as soon as they saw the player. Retail (TDB 4.4.2/12.1 creature_addon)
-- puts 76651 only on creatures, never on a player. No player legitimately carries it.
DELETE e FROM `character_aura_effect` e
 JOIN `character_aura` a ON a.`guid` = e.`guid` AND a.`slot` = e.`slot`
 WHERE a.`spell` = 76651;
DELETE FROM `character_aura` WHERE `spell` = 76651;
