-- Durotar: Ignoring the Warnings (25206): the Furious Earthguards 39595 and Teeming Waterguards 39596 "war against one another"
-- (quest text). Legion (UWOW) let all 56 wander 5 yd with no emote, so the facing pairs of the sniff drifted apart and nothing
-- looked like a fight.
-- Sourced: TDB 4.4.2 and 12.1.0 (MovementType 0 on every spawn of both entries, creature_template_addon emote 35); Legion's 56
-- spawns are the TDB's, at the TDB positions and orientations (the three pairs MoP had to add, 18378002, are in Legion at the
-- exact TDB spots), so idle they face their partner again and play the attack animation.
-- Their real fight (perpetual sparring held at 85 %) is ours and is a separate file, 2026_12_03_55.
-- Ported-From: MoP 5.4.8 c6c09f68.
UPDATE `creature` SET `MovementType` = 0, `spawndist` = 0 WHERE `id` IN (39595, 39596) AND `map` = 1;
UPDATE `creature_template_addon` SET `emote` = 35 WHERE `entry` IN (39595, 39596);
