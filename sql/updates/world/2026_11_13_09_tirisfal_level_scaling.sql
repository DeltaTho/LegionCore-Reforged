-- Tirisfal Glades: the zone's mobs that kept a fixed level now scale with the player, like their neighbours.
-- Deathknell (zone 6454 in 7.3.5) scales from level 1 to 10, as Sunstrider Isle does (2026_10_28_08); the rest of Tirisfal
-- from 4 to 20, like the 60 Tirisfal creature templates that already have one.
-- Ours, not sniffed: UWOW's data has no row for these entries, and no sniff or TDB gives their 7.3.5 range (TDB 12.1.0 is
-- after the level squish). The ranges follow the zone's own rows and the project's precedent.
-- The Cursed Darkhound also has 6 spawns in the Death Knight campaign scenario (map 1617); they scale to 20 there instead of
-- staying 7-8, both far below a death knight. Insert-only: none of these entries has a row today.
DELETE FROM `creature_template_scaling` WHERE `Entry` IN
(1501, 1502, 1504, 1505, 1508, 1509, 1512, 1688, 1890, 1916, 1917, 1918, 1919, 49422, 49423, 49424,
 1531, 1548, 1658, 1664, 1665, 1910, 1936, 10357);
INSERT INTO `creature_template_scaling` (`Entry`, `LevelScalingMin`, `LevelScalingMax`, `LevelScalingDeltaMin`, `LevelScalingDeltaMax`, `LevelScalingDuration`) VALUES
(1501, 1, 10, 0, 0, 0), -- Mindless Zombie
(1502, 1, 10, 0, 0, 0), -- Wretched Ghoul
(1504, 1, 10, 0, 0, 0), -- Young Night Web Spider
(1505, 1, 10, 0, 0, 0), -- Night Web Spider
(1508, 1, 10, 0, 0, 0), -- Young Scavenger
(1509, 1, 10, 0, 0, 0), -- Ragged Scavenger
(1512, 1, 10, 0, 0, 0), -- Duskbat
(1688, 1, 10, 0, 0, 0), -- Night Web Matriarch
(1890, 1, 10, 0, 0, 0), -- Rattlecage Skeleton
(1916, 1, 10, 0, 0, 0), -- Stephen Bhartec (with the next three: named undead at Deathknell, hostile faction 7 like the zombies)
(1917, 1, 10, 0, 0, 0), -- Daniel Ulfman
(1918, 1, 10, 0, 0, 0), -- Karrel Grayves
(1919, 1, 10, 0, 0, 0), -- Samuel Fipps
(49422, 1, 10, 0, 0, 0), -- Rotbrain Berserker
(49423, 1, 10, 0, 0, 0), -- Rotbrain Magus
(49424, 1, 10, 0, 0, 0), -- Marshal Redpath
(1531, 4, 20, 0, 0, 0), -- Lost Soul
(1548, 4, 20, 0, 0, 0), -- Cursed Darkhound (Decrepit and Ravenous Darkhound already scale 4-20)
(1658, 4, 20, 0, 0, 0), -- Captain Dargol (Agamand Family Crypt; Nissa, Thurman and Devlin Agamand already scale 4-20)
(1664, 4, 20, 0, 0, 0), -- Captain Vachon
(1665, 4, 20, 0, 0, 0), -- Captain Melrache
(1910, 4, 20, 0, 0, 0), -- Muad
(1936, 4, 20, 0, 0, 0), -- Farmer Solliden
(10357, 4, 20, 0, 0, 0); -- Ressan the Needler
