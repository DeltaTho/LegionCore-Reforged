-- Searing Gorge: the Ash Chickens (47278, the click targets of quest 27961 Out of Place) peck about instead of standing frozen.
-- 22 of the zone's Ash Chickens had MovementType 0 / spawndist 0. TDB 4.4.2 = 12.1: every Ash Chicken MovementType 1, wander 5
-- (22 of 22); MoP the same, 31 of 31 at exactly these spots. No creature_addon path, formation or pool touches them. The
-- click (SmartAI OnSpellClick -> AddItem, then despawn) does not depend on the chicken standing still. Only the static spawns,
-- by guid; the three static ones that were doubled are gone in 2026_12_14_10, the six movers keep their own distance.
UPDATE `creature` SET `MovementType`=1,`spawndist`=5 WHERE `id`=47278 AND `MovementType`=0 AND `guid` IN
(178124,178128,178135,178137,178141,178145,178146,178148,178158,178159,178287,178566,178860,178929,178932,178937,178957,178970,
178973,178974,178975,178988);
