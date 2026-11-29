-- Durotar: Margoz (3208, giver of Skull Rock 25262 and Neeru Fireblade 25263, ender of Margoz 25261) stands at his spot instead of
-- wandering 5 yd around it. Both TDBs (4.4.2 and 12.1.0, guid 310616) have him idle at this exact position (MovementType 0, wander 0),
-- as mop_world. Legion's only Margoz spawn, guid 79315, matched by entry and position (1102.09, -4945.36).
UPDATE `creature` SET `MovementType` = 0, `spawndist` = 0 WHERE `guid` = 79315 AND `id` = 3208;
