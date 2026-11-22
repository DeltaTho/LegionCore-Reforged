-- Burning Steppes: the four Goblin Flamethrowers 48153 that keep Magma Lord Kolob hot stand at their posts around him; one wandered
-- 7 yd about the General's room. Legion's four spawns sit exactly on TDB 12.1's four spots (289530-289532, 289537), all idle there
-- (wander_distance 0); Legion spawn 94916 (-7696.75, -1451.79, TDB 289531) alone had MovementType 1, spawndist 7.
-- Legion-only (MoP's own Flamethrower clean-up was keyed on MoP guids and is not ported). Matched by entry and position.
UPDATE `creature` SET `MovementType` = 0, `spawndist` = 0
  WHERE `id` = 48153 AND `map` = 0 AND ABS(`position_x` - -7696.75) < 0.5 AND ABS(`position_y` - -1451.79) < 0.5;
