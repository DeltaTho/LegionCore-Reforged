-- Burning Steppes breadcrumbs: the Warchief's Command Boards of Undercity (207324) and Silvermoon (207325) offer Warchief's
-- Command: Burning Steppes! 28667, and Ironforge's Hero's Call Board (207320) offers Hero's Call: Burning Steppes! 28666.
-- Legion before [V]: 28667 had no starter at all (ender Ariok 48559); 28666 was offered by the two Stormwind boards 206111 /
-- 206294 only. All three boards are spawned in Legion (207320 guid 30985, 207324 guid 39764, 207325 guid 103266).
-- Sourced: TDB 12.1.0 gameobject_queststarter (206111/206294/207320, 28666) and (207324/207325, 28667); TDB 4.4.2 the same for
-- 207320 / 207324 / 207325. Same pattern as 2026_11_24_33 (Searing Gorge) and 2026_11_22_53 (EPL).
-- The accept conditions of 2026_11_27_00 apply to the new starters as to the old.
-- Legion rows: none removed or overwritten.
DELETE FROM `gameobject_queststarter` WHERE (`id`,`quest`) IN ((207320,28666),(207324,28667),(207325,28667));
INSERT INTO `gameobject_queststarter` (`id`,`quest`) VALUES
(207320,28666),
(207324,28667),
(207325,28667);
