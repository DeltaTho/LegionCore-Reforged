-- Mulgore: the rabbits hop about instead of standing frozen on their spots.
-- Legion today: 36 of the zone's 38 Rabbits 721 are MovementType 0 / spawndist 0 (legion_lint L16 confirmed).
-- Sourced: TDB 12.1 and TDB 4.4.2 move all 38 matched spots (49 of 49 TDB 12.1 rabbits MovementType 1, wander 15).
-- Ours: a position box round Mulgore (guards against misstamped zoneIds), wander 15 as the TDB.
UPDATE `creature` SET `MovementType`=1, `spawndist`=15
  WHERE `id`=721 AND `map`=1 AND `zoneId`=215 AND `MovementType`=0
    AND `position_x` BETWEEN -3300 AND -300 AND `position_y` BETWEEN -1400 AND 800;
