-- Lost Isles, Meet Me Up Top (14326) -> Warchief's Revenge (14243): the Alliance Sailors 36176 around the deck Thrall 36161 no
-- longer swarm a player on foot (the user's report, 2026-12-06: "too many aggro the players so it is difficult to turn in").
--
-- 36176 was a plain hostile mob here (faction 14, unit_flags 32768, no addon): 7 of its 176 spawns stand within 20 yd of Thrall,
-- the nearest 6 yd away. On retail it is scenery for the cyclone ride:
--  * sniffed template unit_flags are 33555200 in TDB 4.4.2 (NOT_SELECTABLE 0x02000000 | IMMUNE_TO_PC 0x100 | IMMUNE_TO_NPC
--    0x200) and 570426112 in TDB 12.1 (the same plus 0x20000000): the sailors neither attack nor can be attacked on foot;
--  * the sailors around Thrall are bodies: 11 spawns have aura 31261 Permanent Feign Death (Root) in both TDBs, as has the
--    Alliance Wizard beside them, which world_legion already carries (creature_addon 146995306).
--
-- 1. Template: IMMUNE_TO_NPC added (32768 -> 33280). It is the flag that stops the aggro in this core
--    (Creature::canStartAttack, Creature.cpp:2634; no call for help either, Creature.cpp:3303). The sniff's other two flags
--    are left out on purpose (ours), because the cyclone 36178 must still kill the sailors with Lightning Strike 68445 (area
--    damage at a destination, TARGET_UNIT_DEST_AREA_ENEMY) and Unit::_IsValidAttackTarget would refuse them:
--    NOT_SELECTABLE at Unit.cpp:15161 (68445 lacks SPELL_ATTR6_CAN_TARGET_UNTARGETABLE; its Attributes_6 4096 is
--    CASTABLE_WHILE_ON_VEHICLE) and IMMUNE_TO_PC at Unit.cpp:15178 (the cyclone is UNIT_FLAG_PVP_ATTACKABLE by its template
--    unit_flags 8, and 68445 lacks SPELL_ATTR8_ATTACK_IGNORE_IMMUNE_TO_PC_FLAG). IMMUNE_TO_NPC alone passes: Unit.cpp:15174
--    refuses such a target only to an attacker without PVP_ATTACKABLE. So a player on foot can still pick a fight with a
--    sailor, who then fights back; none starts one. All 176 spawns are on map 648 around the ships (zone 4720, phaseMask
--    1024) with spawn unit_flags 0, so all take the template flag.
UPDATE `creature_template` SET `unit_flags` = `unit_flags` | 0x00000200 WHERE `entry` = 36176;

-- 2. The 11 bodies (TDB guids 391055, 391062, 391064, 391069, 391073, 391077, 391080, 391084, 391088, 391091, 391094; matched
--    to world_legion by position, each to 0.0 yd). Row shape as the wizard's.
DELETE FROM `creature_addon` WHERE `guid` IN (240579, 240580, 240581, 240582, 240583, 240584, 240585, 240586, 240587, 240588, 240589);
INSERT INTO `creature_addon` (`guid`, `path_id`, `mount`, `bytes1`, `bytes2`, `emote`, `auras`) VALUES
(240579, 0, 0, 0, 1, 0, '31261'),
(240580, 0, 0, 0, 1, 0, '31261'),
(240581, 0, 0, 0, 1, 0, '31261'),
(240582, 0, 0, 0, 1, 0, '31261'),
(240583, 0, 0, 0, 1, 0, '31261'),
(240584, 0, 0, 0, 1, 0, '31261'),
(240585, 0, 0, 0, 1, 0, '31261'),
(240586, 0, 0, 0, 1, 0, '31261'),
(240587, 0, 0, 0, 1, 0, '31261'),
(240588, 0, 0, 0, 1, 0, '31261'),
(240589, 0, 0, 0, 1, 0, '31261');
