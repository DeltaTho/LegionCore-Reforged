-- Kezan: no rat, socialite, crab or worm drawn twice on one spot (scope KP; MoP rule, Legion's own doubles).
-- Spawns drawn twice on one spot (0.00 yd, same entry, sharing bit 1): a mask-1 copy on a mask-15 spawn - Black Rats 2110 x9 (the mask-1 copies are the wandering ones, 5 yd; their twins and all 70 TDB 12.1 Kezan rats are static),
-- Kezan Socialites 48961 x4, Strand Crabs 6827 x6 (legion-lint L16b; the remaining pairs are 0.7-1.5 yd crowd spacing, kept).
-- The mask-1 copies go: 190683 (6827), 190689 (48961), 190690 (48961), 190695 (6827), 190696 (6827), 190706 (48961), 190707 (48961), 190712 (2110), 190713 (2110), 190714 (2110), 190715 (2110), 190716 (2110), 190717 (2110), 190718 (2110), 190719 (2110), 190720 (2110), 190735 (6827), 190776 (6827), 190778 (6827). And the Tunneling Worm pair 190426/189415 (2.3 yd; TDB 12.1 has one 378 worm there, L16b):
-- the static 189415 goes, the wandering 190426 stays. None has an addon, path, formation, pool or guid SmartAI (checked).
DELETE FROM `creature` WHERE `map`=648 AND `zoneId`=4737 AND `phaseMask`=1 AND `guid` IN (190683,190689,190690,190695,190696,190706,190707,190712,190713,190714,190715,190716,190717,190718,190719,190720,190735,190776,190778) AND `id` IN (2110,48961,6827);
DELETE FROM `creature` WHERE `map`=648 AND `guid`=189415 AND `id`=34865;
