-- Trapped chests whose linked trap stays switched off when the core lets a spawned chest cast its trap's spell
-- (event brief E2 of internal notes A4-*.md; MoP, 2026_12_17_40). Ships with that core
-- change, never before it (until then Data7 does nothing for these chests) and never without it being wanted.
--   129127 Gallywix's Lockbox  1 spawn (Northern Barrens)  trap 130126  9991 Touch of Zanzil: -15 Agility for 7 days
--   123214 Duskwood Chest      0 spawns in world_legion    trap 124072  9991 Touch of Zanzil
--   176213 Blood of Heroes     0 spawns in world_legion    trap 176214  17200 Call of the Hero (elite Fallen Heroes)
--   178246 Practice Lockbox    0 spawns in world_legion    trap 123334  10017 Frost Hold (20 yd damage and root)
-- To switch one back on: set Data7 to the trap entry given here.
UPDATE `gameobject_template` SET `Data7` = 0 WHERE `entry` IN (129127, 123214, 176213, 178246) AND `type` = 3;
