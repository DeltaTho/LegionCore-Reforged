-- Azshara, quest 14413 The Pinnacle of Learning: accepting at Image of Archmage Xylem 35187 teleports the player to
-- the foot of the Arcane Pinnacle (4 yd in front of Image 36334 guid 254633 at 4838.26, -6444.98, 19.78, o 4.957).
-- Adapted from MoP (2026_12_15_07_world.sql) for Legion 7.3.5 (user question Q5 default):
--   - Uses SmartAI id = 1 on 35187 to preserve Legion's existing id = 0 (quest 14226 Trouble Under Foot summon Arcane Assistant).
--   - 35187 already has AIName = 'SmartAI' and keeps template aura 68543 (14340 hat check).

UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 35187;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 35187 AND `source_type` = 0 AND `id` = 1;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`,
 `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`,
 `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`,
 `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(35187, 0, 1, 0, '', 19, 0, 100, 0, 14413, 0, 0, 0, 0, 62, 1, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 4839.23, -6448.86, 19.3, 1.816, 'Image of Archmage Xylem - On Quest The Pinnacle of Learning Accepted - Teleport Invoker to Arcane Pinnacle');
