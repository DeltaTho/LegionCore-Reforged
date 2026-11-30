-- Eastern Plaguelands: Duggan Wildhammer 10817 (the rare near Crown Guard Tower) and Patchwerk 31099 (in Acherus during the
-- Scourge attack on the Ebon Hold, phase mask 256) move about their spots instead of standing frozen.
-- Cause: world_legion stores both spawns static (MovementType 0, spawndist 0).
-- Sources: TDB 12.1 has Duggan 318916 exactly on Legion's spot (2038, -3740.19) with MovementType 1, wander 10, and Patchwerk
-- 130542 3.4 yd from Legion's (2457.1, -5592.1 / 2460.4, -5592.7) with MovementType 1, wander 5. MoP moves both as well.
-- Not used elsewhere: Duggan is no quest's giver, ender or objective; Patchwerk is only the kill objective of 13166 (The Battle
-- For The Ebon Hold), which a wander leaves as it is. Neither guid has an addon path, formation, pool, game event, linked respawn,
-- condition, C++ or guid SmartAI, and neither entry has movement SmartAI. No stunned, feign-death or cocooned NPC stands near
-- either.
UPDATE `creature` SET `MovementType`=1,`spawndist`=10 WHERE `guid`=126404 AND `id`=10817;
UPDATE `creature` SET `MovementType`=1,`spawndist`=5 WHERE `guid`=1000012 AND `id`=31099;
