-- The Lost Isles (Gallywix Docks and the platforms): stray copies of Grimy Greasefingers removed.
-- Grimy Greasefingers 38510: two mask-2 copies (phase 170, the crash-site state) at the KTC oil platform (190662,
-- 2503.7,2130.2, area 4952) and in the Slave Pits (190663, 2054.3,2580.1, 18 yd from his 184 spot 243008). TDB 12.1 has
-- him in 184 and 185 only (394838 = 243008's spot, 395081 = 243154's spot); he gives and takes no quest.
DELETE FROM `creature` WHERE `guid` IN (190662, 190663) AND `id` = 38510;
