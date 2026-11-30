-- Tirisfal Glades (zone 85, with Deathknell 6454): the hostile mobs of the leveling route wander instead of standing frozen.
-- Cause: every spawn of these entries had MovementType 0 and spawndist 0. Movement comes from the spawn row only
-- (Creature::LoadFromDB -> m_defaultMovementType; ObjectMgr turns MovementType 1 with spawndist 0 into idle). None of the spawns
-- has a creature_addon path, formation (except the Mindless Zombie leader below), pool, game event or movement SmartAI, and none
-- of the entries has a C++ script (ScriptName is empty); the SmartAI rows of Darkhound, Graverobber, Hungering Dead, Shambling
-- Horror, Scout and Magician cast spells or add an aura, none of them moves the creature.
-- Sources: TDB 4.4.2 and TDB 12.1 both move every one of these (MovementType 1, wander_distance 10), each Legion spot matching a
-- sniffed spawn (0.0 yd for the 1549, 1941, 1527, 1528, 4281, 4282, 4283 spawns; the Mindless Zombie's Deathknell 7.x layer
-- 344xxx stands 0.5-8.6 yd from one). MoP moves them too (19/19, 29/29, 23/23, 7/7, 7/7, 2/2, 10/10 ... spawns).
-- Change: MovementType 1, spawndist 10 (TDB's distance). Left out on purpose: Mindless Zombie 134010 (leader of a stale
-- formation row whose members 132335 and 132368 are map 4812 creatures; it stays put as it is today), and the four zombies the
-- doubled-spawns file of this series deletes (344111, 344124, 344126, 344137). Lost Soul 1531 is not part of this file.
-- The Scarlet Crusade sentries and magicians stand in the Brill/Monastery approach; the sweep's 30 yd check found no stunned or
-- feign-death quest NPC within reach of any of these spawns.

-- 1549 Ravenous Darkhound (36 spawns)
UPDATE `creature` SET `MovementType`=1,`spawndist`=10 WHERE `id`=1549 AND `guid` IN
(136064,136102,136103,136104,136105,136108,136121,136122,136152,136153,136155,136157,136158,136159,136163,136196,136198,136200,
136205,136229,136230,136231,136249,136250,136266,136270,136271,136272,136273,136276,136277,136278,136279,136280,136281,136289);

-- 1941 Rot Hide Graverobber (22 spawns)
UPDATE `creature` SET `MovementType`=1,`spawndist`=10 WHERE `id`=1941 AND `guid` IN
(134811,134812,134816,134817,134847,134849,134850,134851,134852,134853,134854,134856,134857,134858,134873,134874,134875,134879,
134880,134881,134955,134956);

-- 1501 Mindless Zombie (32 spawns)
UPDATE `creature` SET `MovementType`=1,`spawndist`=10 WHERE `id`=1501 AND `guid` IN
(134004,134008,134018,134023,134024,134026,134028,134030,134032,134033,134034,134035,134036,134037,134075,134078,134079,134083,
134084,134254,134255,344113,344118,344119,344122,344129,344131,344132,344133,344134,344135,344136);

-- 1527 Hungering Dead (5 spawns)
UPDATE `creature` SET `MovementType`=1,`spawndist`=10 WHERE `id`=1527 AND `guid` IN
(135801,135802,135803,135860,135864);

-- 1528 Shambling Horror (9 spawns)
UPDATE `creature` SET `MovementType`=1,`spawndist`=10 WHERE `id`=1528 AND `guid` IN
(135800,135805,135836,135838,135862,135863,135865,135868,135869);

-- 4281 Scarlet Scout (10 spawns)
UPDATE `creature` SET `MovementType`=1,`spawndist`=10 WHERE `id`=4281 AND `guid` IN
(136086,136087,136100,136123,136147,136148,136149,136150,136203,136252);

-- 4282 Scarlet Magician (13 spawns)
UPDATE `creature` SET `MovementType`=1,`spawndist`=10 WHERE `id`=4282 AND `guid` IN
(136095,136098,136099,136101,136124,136126,136127,136128,136129,136131,136143,136144,136145);

-- 4283 Scarlet Sentry (5 spawns)
UPDATE `creature` SET `MovementType`=1,`spawndist`=10 WHERE `id`=4283 AND `guid` IN
(136133,136135,136139,136140,136142);
