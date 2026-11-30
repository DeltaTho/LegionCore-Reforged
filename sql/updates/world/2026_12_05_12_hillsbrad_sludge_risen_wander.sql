-- Hillsbrad Foothills, the Sludge Fields: the Sludge Guards (47786) never fought the Risen Hillsbrad Peasants (47861), Risen
-- Hillsbrad Farmers (47859) and Infected Sludge Guards (48017) standing a few yards from them. Factions are hostile (71's
-- EnemyGroup 10 holds the monster group 8 of 14/16) and none is immune to NPCs, but every one of them stood still: a creature
-- only checks the units around it for combat (MoveInLineOfSight) when one of them moves (AIRelocationNotifier). MoP, where the
-- fight works, lets the risen wander 3 yd (MovementType 1); do the same here.
UPDATE `creature` SET `MovementType` = 1, `spawndist` = 3 WHERE `id` IN (47861, 47859, 48017) AND `MovementType` = 0;
