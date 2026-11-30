-- Thunder Bluff: the Warchief's Command Board on the lift top (gameobject 207323, spawn 32533 at -1252,76,128) offers the
-- Warchief's Command quests again, as the Orgrimmar boards do: a tauren leaving Mulgore at level 9 finds Northern Barrens! and
-- Azshara! there. Before: Legion's 207323 started only 34398, while Legion's Orgrimmar boards 206109/206116 start 29 quests.
-- Sourced: TDB 12.1.0 gameobject_queststarter 207323 (these 25 quests; every one is also on Legion's own Orgrimmar boards).
-- Nothing of Legion's is removed (34398 stays). Idempotent.
DELETE FROM `gameobject_queststarter` WHERE `id` = 207323 AND `quest` IN (27718, 27721, 27722, 28493, 28494, 28496, 28504, 28509, 28510, 28526, 28527, 28532, 28542, 28545, 28548, 28549, 28554, 28557, 28705, 28711, 28717, 29157, 29388, 29390, 36499);
INSERT INTO `gameobject_queststarter` (`id`, `quest`) VALUES
(207323, 27718), (207323, 27721), (207323, 27722), (207323, 28493), (207323, 28494), (207323, 28496), (207323, 28504),
(207323, 28509), (207323, 28510), (207323, 28526), (207323, 28527), (207323, 28532), (207323, 28542), (207323, 28545),
(207323, 28548), (207323, 28549), (207323, 28554), (207323, 28557), (207323, 28705), (207323, 28711), (207323, 28717),
(207323, 29157), (207323, 29388), (207323, 29390), (207323, 36499);
