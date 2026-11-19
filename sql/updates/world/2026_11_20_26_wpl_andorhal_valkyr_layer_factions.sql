-- Western Plaguelands, the second battle for Andorhal: the Lesser Val'kyr, Aradne and the Forsaken Troopers fight for the
-- Undercity.
-- Until now the Lesser Val'kyr (45239) had FactionTemplate 21 (monster group, hostile to every player): Horde players were
-- attacked by Sylvanas' own val'kyr over Andorhal; Aradne and the troopers had 1801 (faction 67 "Horde", also hostile to every
-- monster-group creature).
-- Sourced: both TDBs (4.4.2, 12.1.0) give 45239, Aradne 45235, the Depravity scene's Aradne 45246 and the Forsaken Troopers
-- 45240-45243 FactionTemplate 68 (Undercity): hostile to the Alliance, friendly to the Horde and to the Deathguards.
-- Ours: 45241/45243 (credit as 45240) follow 45240.
UPDATE `creature_template` SET `faction`=68 WHERE `entry` IN (45235,45239,45240,45241,45242,45243,45246);
