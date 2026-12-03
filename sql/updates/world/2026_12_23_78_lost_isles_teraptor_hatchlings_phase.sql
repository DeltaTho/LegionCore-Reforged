-- The Lost Isles: Teraptor Hatchlings 36740 (14473 It's Our Problem Now) only at the crash site in its own phase (170).
-- 25 at mask 14 (170+171+172). TDB 12.1: 24 in 170 and 2 in 171, none in 172. Now 23 at mask 2 (state 1, where 14473 is
-- given: its giver 35786 has mask 14, 14014 accepted opens state 1) and the two nearest the TDB 171 spots (7-17 yd) at 6.
-- Needs L1's 2026_12_23_00 (14248 Help Wanted waits for 14473, every later quest for 14248), so nobody reaches the vale
-- state (mask 4, 14237 accepted) with 14473 still open.
UPDATE `creature` SET `phaseMask` = 2 WHERE `map` = 648 AND `id` = 36740 AND `phaseMask` = 14 AND `guid` BETWEEN 189999 AND 190025
  AND `guid` NOT IN (190005, 190020);
UPDATE `creature` SET `phaseMask` = 6 WHERE `id` = 36740 AND `phaseMask` = 14 AND `guid` IN (190005, 190020);
