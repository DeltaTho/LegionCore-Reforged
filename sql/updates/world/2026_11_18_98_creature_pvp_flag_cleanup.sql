-- Creatures: no PvP flag (bytes2 byte 1, bit 0x01) on mobs players can attack without a retail flag, and on entries the
-- retail sniffs have unflagged. Bit-only and idempotent: the sheath state and the other bits of bytes2 stay as they are.
-- Hostile (FactionTemplate EnemyGroup 1), no PvP flag in TDB 12.1.0 or 4.4.2: 8996 Voidwalker Minion, 23935 Val'kyr Watcher,
--   24068/31655 Annhylde the Caller, 104872 Dark Spirit, 107487 Starbuck (no addon row in either TDB);
--   30810 Svala Sorrowgrave (1) and 37685 Valnov the Mad (TDB PvPFlags 0).
-- Neutral and attackable (no friend/enemy group, faction without reputation, no unit flag against players), no addon row
--   in either TDB: 28605 Havenshire Stallion, 28607 Havenshire Colt (FT 2096), 79223 / 83922 Highmaul Arcanist,
--   84641 Compensated Bruiser, 84831 Ring Guard (FT 2736), 37185 Grimtotem Pack Kodo (FT 190), 81986 Defender Spirit (FT 1806),
--   86544 Exiled Warrior (FT 2706, Shadowmoon Exiles: a reputation faction, but players can declare war on it).
-- Sniffed unflagged: 5806 Treant Ally, 12922 Imp Minion, 19275 Armored Wyvern Destroyer (TDB 12.1.0 and 4.4.2 PvPFlags 16 =
--   0x10 only); 24118 Val'kyr Observer, 28214 Goregek, 28215 Dajik, 28216 Zepik, 28534 Val'kyr Battle-maiden,
--   30501 Val'kyr Arbiter (PvPFlags 0 in both); 66640 Rappelling Rope (0 in 12.1.0, no row in 4.4.2).
UPDATE `creature_template_addon` SET `bytes2` = `bytes2` & ~0x100 WHERE `entry` IN
  (8996,23935,24068,31655,30810,37685,104872,107487,5806,12922,19275,24118,28214,28215,28216,28534,30501,66640,
   28605,28607,79223,83922,84641,84831,37185,81986,86544);
-- The spawns of those entries with their own addon row carrying the bit: 79223 guid 318367, 84641 guids 321551, 321552.
UPDATE `creature_addon` SET `bytes2` = `bytes2` & ~0x100 WHERE `guid` IN (318367,321551,321552);
