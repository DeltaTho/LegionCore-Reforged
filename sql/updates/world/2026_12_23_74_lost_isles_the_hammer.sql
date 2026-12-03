-- The Lost Isles: The Hammer 36682 (24817 A Goblin in Shark's Clothing) swims the strait in phase 180 only, and patrols.
-- Mask 6144 (180+181) kept him in the strait after the quest; TDB 12.1 has him in 170, 171, 179 and 180, never 181 (Wowhead
-- 24817, 2013-12-20: gone once the quest is done). 170/171/179 are not added: the player is on the first island and the
-- cliffs then. He was static; all four TDB 12.1 rows wander 10 yd (Legion's random movement handles swimmers).
UPDATE `creature` SET `phaseMask` = 2048 WHERE `guid` = 264028 AND `id` = 36682 AND `phaseMask` = 6144;
UPDATE `creature` SET `MovementType` = 1, `spawndist` = 10 WHERE `guid` = 264028 AND `id` = 36682;
