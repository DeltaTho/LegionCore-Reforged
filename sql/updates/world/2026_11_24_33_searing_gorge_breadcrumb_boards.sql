-- Searing Gorge breadcrumbs: the Warchief's Command Board of Undercity (207324) offers Warchief's Command: Searing Gorge! 28581, and
-- Ironforge's Hero's Call Board 207320 offers Hero's Call: Searing Gorge! 28582.
-- Legion before [V]: 28581 had no starter at all (ender Lanie Reed 47266); 28582 was offered by the two Stormwind boards 206111 /
-- 206294 only. 207324 offers only 28577 in Legion, 207320 28567 / 28578 / 34398.
-- Sourced: TDB 12.1.0 and 4.4.2 gameobject_queststarter (207324, 28581) and (207320, 28582), as the EPL port's
-- 2026_11_22_53_epl_breadcrumb_boards.sql settled the same pattern.
-- Not added: Silvermoon's board 207325 for 28581: only MoP has it, neither TDB.
-- The breadcrumbs' accept conditions (2026_11_24_20) apply to the new starters as to the old.
-- Legion rows: none removed or overwritten.
DELETE FROM `gameobject_queststarter` WHERE (`id`,`quest`) IN ((207324,28581),(207320,28582));
INSERT INTO `gameobject_queststarter` (`id`,`quest`) VALUES
(207324,28581),
(207320,28582);
