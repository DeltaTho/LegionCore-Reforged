-- Durotar, Dranosh'ar Blockade and Bladefist Bay: the Broken Shore staging (a Horde Recruit, training Targets, Gregg and his
-- rocks and cart, circling wind riders and bat riders, spear walls and spears) shows only to players on the Legion intro.
--
-- Legion shows this staging through phase_definitions 14/2 (phase ids 7554 7553: The Legion Returns 43926 taken and The
-- Battle for Broken Shore 40518 not yet done; every quest of that chain has MinLevel 98). A second copy of 20 creatures
-- and 31 gameobjects of the same Legion-only entries had no PhaseId, and unphased objects are visible to every player:
-- a level-1 orc at the blockade saw the training Targets, Gregg's rocks and cart, spear walls and wind riders circling.
-- 44 of the 51 stand within 0.5 yd of a phased twin; the other 7 belong to the same staging.
-- Fix: give them their twins' phase ids. Nothing is deleted: a player on the intro already sees both copies today (a
-- player with phase ids also sees unphased objects), so nothing changes for a player in the 7554 7553 stage. Players in the
-- later intro stages (definitions 14/1, 14/3, 14/4: 7422, 7531, 7425) stop seeing them too (no twin in those phases): pre-battle
-- staging, most likely right. Gregg's Cart 107641 has no phased twin; it now exists for the 7554 7553 stage only.
-- References checked: creature_addon paths 264599/264604/264605/264606 (bat-rider circuits) stay; no guid SmartAI,
-- formation, pool, game event or linked respawn uses any of these guids.

UPDATE `creature` SET `PhaseId` = '7554 7553' WHERE `PhaseId` = '' AND `id` IN (113376, 114066, 114067, 114114, 114131) AND `guid` IN
(264588, 264589, 264591, 264592, 264593, 264594, 264597, 264598, 264599, 264600, 264601, 264602, 264603, 264604, 264605, 264606,
 264607, 264608, 264609, 264610);
UPDATE `gameobject` SET `PhaseId` = '7554 7553 2366 2361 2360 2359 2284' WHERE `PhaseId` = '' AND `id` IN (259120, 259121, 259122, 259136)
  AND `guid` BETWEEN 107635 AND 107665;
