-- What Tomorrow Brings (27401): the 7th Legion Telescope (205417, Summon Gilneas Camera 84936 -> 84882, SummonProperties 161,
-- a vehicle summon) should take the player's view out over the harbour where the 7th Legion lands. Legion credits the quest the
-- moment the telescope is used (its SmartGameObjectAI row, gossip hello -> kill credit 45430), which stays as the credit; but the
-- camera Gilneas Camera 01 (45427) had no VehicleId in Legion's template, so Spell::EffectSummonType (SUMMON_CATEGORY_VEHICLE)
-- dropped it (IsVehicle() false) and the player saw nothing. Vehicle 1105 as in MoP and both world databases (Vehicle.db2 has it).
-- npc_silverpine_gilneas_camera (ported from MoP 986_49) flies the view out, holds it and brings the player back; its own credit
-- call does nothing once Legion's row has given it. The quest's auto-complete flags (589824) are Legion's already.
UPDATE `creature_template` SET `VehicleId`=1105, `AIName`='', `ScriptName`='npc_silverpine_gilneas_camera' WHERE `entry`=45427;
DELETE FROM `creature_template_movement` WHERE `CreatureId`=45427;
INSERT INTO `creature_template_movement` (`CreatureId`, `Ground`, `Swim`, `Flight`, `Rooted`, `Random`, `InteractionPauseTimer`) VALUES
(45427, 1, 1, 2, 0, 0, NULL);
