-- Badlands: the Ironforge Hero's Call board offers Hero's Call: Badlands!, the Undercity and Silvermoon Warchief's Command boards
-- offer Warchief's Command: Badlands!.
--
-- What was wrong in Legion: Hero's Call: Badlands! 28579 was offered only by the Stormwind boards 206111 / 206294, and
-- Warchief's Command: Badlands! 28580 by no object at all, so the Horde breadcrumb to Gek Nozzlerocket could never be taken.
-- What the player sees now: the boards of TDB 12.1 offer them (Legion spawns 30985 Ironforge 207320, 39764 Undercity 207324,
-- 103266 Silvermoon 207325), from level 44 as the quests' MinLevel says. The Burning Steppes port added the same boards' starter
-- rows for 28666 / 28667 (2026_11_27_01).
-- Sourced: TDB 12.1 gameobject_queststarter (207320, 28579), (207324, 28580), (207325, 28580); mop_world the same.
-- Legion rows removed or overwritten: none (three starter rows added).
-- Idempotent: DELETE + INSERT.

DELETE FROM `gameobject_queststarter` WHERE (`id` = 207320 AND `quest` = 28579) OR (`id` IN (207324, 207325) AND `quest` = 28580);
INSERT INTO `gameobject_queststarter` (`id`, `quest`) VALUES
(207320, 28579),
(207324, 28580),
(207325, 28580);
