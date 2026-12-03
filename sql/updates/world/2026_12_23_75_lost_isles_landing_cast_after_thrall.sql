-- The Lost Isles: the goblins' landing on the second island (area 4781) appears once Thrall is freed (phase 179), not before.
-- Sassy 36425, Gallywix 36513, Aggra 36418, Kilag 36417, Bastia 36578, Ace, Gobber, Sally, Candy, Chip, Grimy, Bamm, Evol,
-- Fizz, Maxx, Goldskimmer, Slinky, Warrior-Matic, orc scouts and the survivors (32 spawns) had mask 12 (171+172), and Scout
-- Brax 36424 / Izzy 36429 mask 4: they stood 70 yd from the 14238 giver while the player was still in the vale. TDB 12.1:
-- these entries on these spots are phase 179. Now 1024 (Legion's 179 bit, 68421 from 14326 accepted until the plunger,
-- 14245 complete). Sassy (14445 ender, 14244 starter) is seen in both the 1024 and the 1032 state.
UPDATE `creature` SET `phaseMask` = 1024 WHERE `map` = 648 AND `zoneId` = 4720 AND `areaId` = 4781 AND `phaseMask` = 12
  AND `position_x` BETWEEN 840 AND 900 AND `position_y` BETWEEN 2730 AND 2775
  AND `id` IN (36179, 36417, 36418, 36422, 36425, 36426, 36428, 36463, 36467, 36468, 36469, 36501, 36513, 36518, 36519, 36520,
               36521, 36523, 36524, 36525, 36578);
UPDATE `creature` SET `phaseMask` = 1024 WHERE `guid` IN (190066, 190082) AND `id` IN (36424, 36429) AND `phaseMask` = 4;
