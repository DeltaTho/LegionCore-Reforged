-- Silverpine Forest, The Waters Run Red...: let players board the Horde Cannons (45263) at the Decrepit Fields. Legion's cannon
-- had no vehicle (VehicleId 0), so its spellclick (Legion's own, 84549 Ride Orc Demolisher) could not seat anyone. Vehicle 1094
-- is the cannon's in 7.3.5 (one seat, missile targeting 431; Rocket Blast 84575 is on its bar through creature_template_spell).
-- The spellclick stays Legion's (its phase 273 is used by nothing and harmless; its 8-second Send Event 26277 has no script),
-- and can now only be used while the quest is in progress. MoP also ejected the rider once the quest was done (condition
-- source 16): in Legion's VehicleAI a vehicle with such conditions despawns after each ride, so that part is left out.
-- (b179e298 986_24, the user's, adapted.)
UPDATE `creature_template` SET `VehicleId` = 1094 WHERE `entry` = 45263;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 18 AND `SourceGroup` = 45263 AND `SourceEntry` = 84549;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(18, 45263, 84549, 0, 0, 9, 0, 27232, 0, 0, 0, 0, '', 'Horde Cannon - Board it only while The Waters Run Red... is in progress');
