-- The Lost Isles: 25207 Good-bye, Sweet Oil - the explosions can go off anywhere on the KTC oil platform. 9 of the 14 gigantic
-- bunnies 39375 there had mask 65536 (185); TDB 12.1 has all 14 in 184 on these exact spots. The quest's explosions pick a
-- bunny near the player in 184, so they reached only the other 5. Invisible bunnies, no AI; nothing else names them.
UPDATE `creature` SET `phaseMask` = 32768 WHERE `id` = 39375 AND `phaseMask` = 65536
  AND `guid` IN (242820, 242821, 242822, 242823, 242826, 242828, 242831, 242833, 242834);
