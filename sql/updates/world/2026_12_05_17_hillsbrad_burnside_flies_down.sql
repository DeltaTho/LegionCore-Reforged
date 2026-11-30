-- Hillsbrad Foothills: when Lydon reaches Magistrate Burnside (47790), his actionlist 4779000 drops the bubble and jumped him
-- from his float (z 58.6) to the ground at -400.1,73.2,54.8. In game he shot up into the sky and turned up later elsewhere. He
-- has a Flight row (CAN_FLY + DISABLE_GRAVITY), and MoveSplineFlag::EnableParabolic keeps the Flying flag, so the client got a
-- flying spline with a parabola on top. Fly him straight down to the same spot instead (MovePoint, point 1; nothing listens for
-- it). The jump is Legion's own row, not sourced.
UPDATE `smart_scripts` SET `action_type` = 69, `action_param1` = 1, `action_param2` = 0, `comment` = 'Magistrate Burnside - fly down to the ground'
WHERE `entryorguid` = 4779000 AND `source_type` = 9 AND `id` = 4 AND `action_type` = 97;
