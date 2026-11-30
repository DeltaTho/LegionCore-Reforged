-- Durotar / Echo Isles: the Northwatch camp soldiers, the Foaming Sea Elementals, the Bloodtalon Raptors, Toads, Fish, nine Razor
-- Hill Grunts and Sarkoth walk about where the retail sniff has them walk, instead of standing frozen.
-- Cause: these spawns were MovementType 0 / spawndist 0; movement comes from the spawn row only (Creature::LoadFromDB). Legion's
-- positions equal TDB 12.1's to the yard, and the TDB spawn within 2 yd of each (checked spot by spot, not by entry) is
-- MovementType 1 with the wander distance used below (cap 10). MoP moves the same creatures too.
-- Only static spawns (MovementType 0) with no PhaseId, pool, game event, formation, path or guid SmartAI; the phase-7425
-- Legion-intro spawns are left alone. Spawns whose TDB twin is static are left static (Razor Hill Grunt 26 of 39, Northwatch
-- Sharpshooter 5 of 15, Bloodtalon Raptor 7 of 29). The entries' SmartAI has no movement action beyond combat-movement toggles.
-- The School of Fish (creature_template_movement Ground 0 Swim 1) stays in the water.

-- 39267 Northwatch Marine: 14 spawns, TDB wander 5
UPDATE `creature` SET `MovementType`=1,`spawndist`=5 WHERE `id`=39267 AND `MovementType`=0 AND `guid` IN
(80164,80256,80258,80262,80264,80269,80270,80272,80273,80275,80278,80279,80284,80286);

-- 39268 Northwatch Sharpshooter: 9 spawns, TDB wander 5
UPDATE `creature` SET `MovementType`=1,`spawndist`=5 WHERE `id`=39268 AND `MovementType`=0 AND `guid` IN
(80240,80244,80245,80246,80250,80251,80254,80266,80274);

-- 39272 Foaming Sea Elemental: 36 spawns, TDB wander 10
UPDATE `creature` SET `MovementType`=1,`spawndist`=10 WHERE `id`=39272 AND `MovementType`=0 AND `guid` IN
(80070,80071,80077,80078,80080,80082,80083,80084,80088,80089,80090,80091,80092,80099,80103,80105,80106,80111,
80113,80114,80115,80119,80123,80125,80126,80127,80131,80139,80143,80165,80174,80183,80184,80185,80186,80187);

-- 37956 Bloodtalon Raptor: 8 spawns, TDB wander 6
UPDATE `creature` SET `MovementType`=1,`spawndist`=6 WHERE `id`=37956 AND `MovementType`=0 AND `guid` IN
(80666,80667,80672,80676,80678,80682,80689,80692);

-- 37956 Bloodtalon Raptor: 14 spawns, TDB wander 8
UPDATE `creature` SET `MovementType`=1,`spawndist`=8 WHERE `id`=37956 AND `MovementType`=0 AND `guid` IN
(80604,80605,80606,80611,80625,80626,80627,80631,80633,80642,80648,80651,80652,80654);

-- 1420 Toad: 48 spawns, TDB wander 8
UPDATE `creature` SET `MovementType`=1,`spawndist`=8 WHERE `id`=1420 AND `MovementType`=0 AND `guid` IN
(79719,79728,79730,79734,79736,79760,79764,79768,79772,79775,79794,79796,79803,79808,79812,79814,79825,79826,
79836,79837,79840,79843,79854,79856,79858,81687,81693,81700,81702,81712,81714,81727,81776,81777,81791,81796,
81802,81809,81811,81814,81816,81824,85291,85299,85300,85301,85305,85442);

-- 6145 School of Fish: 22 spawns, TDB wander 10
UPDATE `creature` SET `MovementType`=1,`spawndist`=10 WHERE `id`=6145 AND `MovementType`=0 AND `guid` IN
(79294,79303,79529,79530,79533,80094,80095,80109,80138,80163,80456,80512,80601,80923,80927,80935,80949,80960,
80970,80977,81092,81208);

-- 5953 Razor Hill Grunt: 9 spawns, TDB wander 7
UPDATE `creature` SET `MovementType`=1,`spawndist`=7 WHERE `id`=5953 AND `MovementType`=0 AND `guid` IN
(79598,79640,79647,80037,80045,80046,80054,80057,80058);

-- 3281 Sarkoth: 1 spawns, TDB wander 8
UPDATE `creature` SET `MovementType`=1,`spawndist`=8 WHERE `id`=3281 AND `MovementType`=0 AND `guid` IN
(81346);
