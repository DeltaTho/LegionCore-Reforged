-- Eastern Plaguelands breadcrumbs: the Warchief's Command Boards of Undercity (207324) and Silvermoon (207325) offer Warchief's
-- Command: Eastern Plaguelands! 28577, and Ironforge's Hero's Call Board 207320 offers Hero's Call: Eastern Plaguelands! 28578.
-- Legion: 28577 has no starter at all (ender Fiona 45417); 28578 is offered by the two Stormwind boards 206111 / 206294 only.
-- 207324 / 207325 offer no quest in Legion; 207320 offers 28567 and 34398.
-- Sourced: TDB 12.1.0 and 4.4.2 gameobject_queststarter (207324, 28577), (207325, 28577), (207320, 28578); MoP the same. The
-- WPL port's 2026_11_20_52 already offers both only before Fiona's chain has begun.
-- Not added: Jearl Donald 44462 as a starter of Into the Woods 27683: only TDB 4.4.2 has it; TDB 12.1.0 lists 10840 and 44456,
-- exactly Legion's two starters (Legion kept as it is).
-- Legion rows: none removed or overwritten.
DELETE FROM `gameobject_queststarter` WHERE (`id`,`quest`) IN ((207324,28577),(207325,28577),(207320,28578));
INSERT INTO `gameobject_queststarter` (`id`,`quest`) VALUES
(207324,28577),
(207325,28577),
(207320,28578);
