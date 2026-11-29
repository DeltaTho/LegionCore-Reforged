-- Durotar, Lost in the Floods (25187): data for Thonk's telescope views. Ships ONLY with the C++ of event brief EB-1 (dossier
-- D-southfury-watershed-mop-d.md): spell_durotar_thonks_spyglass and npc_durotar_watershed_telescope.
-- Legion today: a hotfixes_legion spell_effect row (ID 73821, UWOW's) turns Thonk's Spyglass 73817 into a summon of "VO Bunny"
-- 734360, whose SmartAI credits all four objectives (39357-39360) to players within 10 yd at once and despawns: one use completes
-- the quest, no view is shown. Sourced: each use plays a short camera view of one survivor, credit only when watched to the end
-- (Wowhead 2010-11-06 [+91], 2011-11-11 [+19], 2011-11-12 [+8], wiki). The summon spells 73741/73763/73764/73765 (SummonProperties
-- 2914, vehicle category) and vehicle 686 / seat 7622 (hidden passenger, no control, can leave) are the same in 7.3.5.
-- The spell script on 73817 replaces the hotfixed summon effect (EFFECT_1) by the telescope summon of the next survivor not yet
-- found; 734360's rows stay (never summoned then). VehicleId 686 is needed: Legion drops a vehicle summon whose template has
-- VehicleId 0 (both TDBs have 0: the camera was never sniffed; 686 as MoP). The Flight row keeps the script's gravity-off flight
-- (Creature::UpdateMovementFlags), as Silverpine's camera 45427.
-- Overwrites Legion's creature_template 39320/39345/39346/39347 VehicleId 0 and ScriptName ''.
UPDATE `creature_template` SET `VehicleId` = 686, `AIName` = '', `ScriptName` = 'npc_durotar_watershed_telescope' WHERE `entry` IN (39320, 39345, 39346, 39347);
DELETE FROM `creature_template_movement` WHERE `CreatureId` IN (39320, 39345, 39346, 39347);
INSERT INTO `creature_template_movement` (`CreatureId`, `Ground`, `Swim`, `Flight`, `Rooted`, `Random`, `InteractionPauseTimer`) VALUES
(39320, 1, 1, 2, 0, 0, 0),
(39345, 1, 1, 2, 0, 0, 0),
(39346, 1, 1, 2, 0, 0, 0),
(39347, 1, 1, 2, 0, 0, 0);
DELETE FROM `spell_script_names` WHERE `spell_id` = 73817 AND `ScriptName` = 'spell_durotar_thonks_spyglass';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES (73817, 'spell_durotar_thonks_spyglass');

-- The summon spot: both TDBs (4.4.2, 12.1) have spell_target_position rows for the four summon spells at the tower top beside Thonk
-- (385.281, -4565.53, 76.5849, facing 2.32401; mop_world the same). Legion had none, so the cameras started wherever the player
-- stood within the focus range. MoP's flight curves and their ground clearance were measured from this spot.
DELETE FROM `spell_target_position` WHERE `id` IN (73741, 73763, 73764, 73765);
INSERT INTO `spell_target_position` (`id`, `target_map`, `target_position_x`, `target_position_y`, `target_position_z`, `target_orientation`) VALUES
(73741, 1, 385.281, -4565.53, 76.5849, 2.32401),
(73763, 1, 385.281, -4565.53, 76.5849, 2.32401),
(73764, 1, 385.281, -4565.53, 76.5849, 2.32401),
(73765, 1, 385.281, -4565.53, 76.5849, 2.32401);
