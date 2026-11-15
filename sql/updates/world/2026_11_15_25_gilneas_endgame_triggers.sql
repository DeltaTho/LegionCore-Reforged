-- Gilneas, 26706 "Endgame": the 14 Generic Trigger LAB 43718 around the static gunship (Legion's own moving-ship sniff,
-- 149815-149828) stayed in 0x400000 (74093, never ends) when the ship and its crew moved to the Endgame phase 0x2000000
-- (2026_11_14_95). They follow the ship now. Invisible, no AI or spells: no visible change.
UPDATE `creature` SET `phaseMask` = 33554432 WHERE `guid` BETWEEN 149815 AND 149828 AND `id` = 43718 AND `map` = 654;
