-- Silverpine Forest, On Her Majesty's Secret Service (27594): Lorna's scene reaches the player's Godfrey, and the player can fight
-- Commander Lorna Crowley once she refuses to surrender.
-- Legion's own scene (Lorna 45997 sees the player on the quest within 10 yd, talks with Godfrey, list 4599700, then attacks him; on
-- death Godfrey's "Quickly! We must head back to the Forsaken Front" and the credit) is kept, with two changes:
-- - Godfrey's six targets (45997 id 2; 4599700 ids 0, 3, 4, 5, 7) were CREATURE_DISTANCE 45878 within 10 yd: the companion Godfrey
--   follows 2-3.5 yd beside the player and the scene starts as the player comes within 10 yd of her, so he could stand just out of
--   reach and miss his lines and her attack; and every Godfrey in reach (other players' companions too) said the lines. They now
--   take the closest living Godfrey within 25 yd (CLOSEST_CREATURE).
-- - Her template has UNIT_FLAG_IMMUNE_TO_PC (unit_flags 256) and nothing cleared it, so only Godfrey could fight her while the
--   player stood by. A last step of her list (id 8) removes it right after she attacks, as the MoP scene clears her immunity at the
--   same moment (LoA rows 45997 id 4 / 4587800 id 17).
-- LEGION-ONLY.
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 45997;
UPDATE `smart_scripts` SET `target_type` = 19, `target_param1` = 45878, `target_param2` = 25, `target_param3` = 0
 WHERE (`entryorguid` = 45997 AND `source_type` = 0 AND `id` = 2) OR (`entryorguid` = 4599700 AND `source_type` = 9 AND `id` IN (0, 3, 4, 5, 7));
DELETE FROM `smart_scripts` WHERE `entryorguid` = 4599700 AND `source_type` = 9 AND `id` = 8;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(4599700, 9, 8, 0, '', 0, 0, 100, 0, 0, 0, 0, 0, 0, 19, 256, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Commander Lorna Crowley - Script - Remove Immune To PC');
