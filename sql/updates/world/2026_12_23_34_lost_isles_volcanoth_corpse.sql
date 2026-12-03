-- The Lost Isles, Lost Caldera (24958 Volcanoth!): Volcanoth stays dead for the player who killed him.
--
--    Legion's one spawn 242274 has mask 24576 (8192 + 16384 = phases 182 and 183) and respawns in 120 s. The kill
--    credits the player (73060, 150 yd), 24958 completes, spell_area moves him to 16384 (73065, phase 183) where Sassy's
--    bomber waits: two minutes later Volcanoth stands there alive and hostile again for everyone waiting to hand in.
--    Sourced: TDB 12.1 / 4.4.2: 393433 alive in phase 182 only, and 394118 on the same spot in phase 183 with auras 65734
--    (smoke) + 29266 (Permanent Feign Death) = the corpse. Ours: IMMUNE_TO_PC | IMMUNE_TO_NPC (0x300) on the corpse spawn
--    and a guid SmartAI row that only sets it passive: the entry's rows (OOC_LOS 70 yd Volcanic Breath, death credit) are
--    replaced for this spawn (SmartScript::GetScript takes guid rows first), so the corpse never breathes or credits.
--    As MoP (guid of our range instead of MoP's 3152600).
UPDATE `creature` SET `phaseMask` = 8192 WHERE `guid` = 242274 AND `id` = 38855 AND `phaseMask` = 24576;
DELETE FROM `creature_addon` WHERE `guid` = 146994100;
DELETE FROM `smart_scripts` WHERE `entryorguid` = -146994100 AND `source_type` = 0;
DELETE FROM `creature` WHERE `guid` = 146994100;
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseMask`, `PhaseId`, `modelid`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `spawndist`, `currentwaypoint`, `curhealth`, `curmana`, `MovementType`, `npcflag`, `npcflag2`, `unit_flags`, `dynamicflags`) VALUES
(146994100, 38855, 648, 4720, 4911, 1, 16384, '', 0, 0, 1216.54, 1148.7, 117.963, 0.349066, 120, 0, 0, 1, 0, 0, 0, 0, 33540, 0); -- TDB 1210 394118
INSERT INTO `creature_addon` (`guid`, `path_id`, `mount`, `bytes1`, `bytes2`, `emote`, `auras`) VALUES
(146994100, 0, 0, 0, 1, 0, '65734 29266');
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(-146994100, 0, 0, 0, '', 25, 0, 100, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Volcanoth (corpse, phase 183) - On Reset - Set Passive');
