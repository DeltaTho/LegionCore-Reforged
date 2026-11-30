-- Hillsbrad Foothills: Warden Stillwater (48080) said "Now I know where your allegiances lie, $n!" with the $n left in. His
-- actionlist 4808000 (started by Lydon's SET_DATA, so the invoker is no player) spoke it with target SELF, and the SmartAI
-- talk action fills $n only from a player invoker or a player target. Aim it at the closest player within 30 yd; it is still a
-- say to everyone around.
UPDATE `smart_scripts` SET `target_type` = 21, `target_param1` = 30
WHERE `entryorguid` = 4808000 AND `source_type` = 9 AND `id` = 3 AND `action_type` = 1 AND `action_param1` = 1;
