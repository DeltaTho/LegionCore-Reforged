-- Northern Barrens, Love it or Limpet (14038): the Limpet Mine's blast hurts only the player who planted it.
-- Explosion 66168's damage effect is TARGET_UNIT_DEST_AREA_ENTRY with no conditions, which takes every unit within 25 yd
-- (other players, a second planter, the mine itself); spell_northern_barrens_limpet_mine_explosion keeps only the mine's
-- summoner (zone_northern_barrens_s9.cpp). The mine's countdown list now runs with timer type 2 (always): with 0 (out of
-- combat only) the despawn row after the blast waited for the mine to leave the fight the blast started.
-- Removes or overwrites no Legion row (66168 had no script; 34767's rows are this port's, 2026_12_26_81).
DELETE FROM `spell_script_names` WHERE `spell_id` = 66168 AND `ScriptName` = 'spell_northern_barrens_limpet_mine_explosion';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES (66168, 'spell_northern_barrens_limpet_mine_explosion');
UPDATE `smart_scripts` SET `action_param2` = 2, `action_param3` = 0 WHERE `entryorguid` = 34767 AND `source_type` = 0 AND `id` = 2 AND `action_type` = 80;
