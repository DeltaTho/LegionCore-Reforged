-- The Lost Isles: 25123 Throw It On the Ground! - Blastshadow's Soulstone comes from his corpse, not from a chest beside him.
-- Two static chests 202574 (mask 16384) at the mine let any player loot the stone while Blastshadow 39194 still lived.
-- Retail: "grab the soulstone that pops up over his corpse" (Wowhead 25123, 2010-12-10); DB2 73703 summons this chest and
-- TDB's 3 phase-183 rows lie on his corpse spots (the sniffed summon). Legion casts no 73703; the stone is corpse loot
-- (39194; Delicia 39195 drops it 100 % too). Deleted: no pool or event row names either chest.
DELETE FROM `gameobject` WHERE `id` = 202574 AND `map` = 648 AND `guid` IN (101762, 101771);
