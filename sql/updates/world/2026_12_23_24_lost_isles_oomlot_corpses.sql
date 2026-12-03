-- The Lost Isles, after the Town-In-A-Box attack (phase 8192 = retail 182): the 31 Oomlot Warriors there lie dead.
-- What the player sees: in the town after the attack, the pygmies lie dead in the streets with smoke over them, cannot be
-- targeted and do not get up.
-- Legion today: the 31 spawns of 38531 in mask 8192 have no creature_addon: they stand alive, hostile (faction 2228) and,
-- through npc_omlot_warrior::Reset (lost_isles.cpp ~1880), walk the 78-point attack path into the town dealing no damage.
-- Sourced: TDB 12.1.0, the 30 spawns of 38531 in phase 182 carry auras 71333 29266 (Blacksmith Smoke, Permanent Feign Death).
-- MoP 2026_11_14_91 set the lying-dead flags on its already-dead copies; here the auras come first.
-- Flags: UNIT_FLAG_IMMUNE_TO_PC 0x100 + IMMUNE_TO_NPC 0x200 + NOT_SELECTABLE 0x02000000 + the template's 0x8000 = 33587968
-- per spawn (replaces the template value when non-zero).
-- NEEDS the C++ guard of event brief L3 E5 (section C-L3b): npc_omlot_warrior must not Start its path or clear the
-- immune flags on these spawns. Without it the bodies lie stunned (29266) but become attackable.
-- Idempotent: addon rows by guid; flags by guid AND id AND phase.
DELETE FROM `creature_addon` WHERE `guid` IN (241712,241713,241714,241715,241716,241717,241725,241726,241727,241728,241729,241730,241731,241732,241733,241734,241735,241736,241737,241738,241739,241740,241741,241742,241743,241744,241745,241746,241747,241748,241749);
INSERT INTO `creature_addon` (`guid`,`path_id`,`mount`,`bytes1`,`bytes2`,`emote`,`auras`)
SELECT `guid`, 0, 0, 0, 1, 0, '71333 29266' FROM `creature` WHERE `id` = 38531 AND `map` = 648 AND `phaseMask` = 8192
  AND `guid` IN (241712,241713,241714,241715,241716,241717,241725,241726,241727,241728,241729,241730,241731,241732,241733,241734,241735,241736,241737,241738,241739,241740,241741,241742,241743,241744,241745,241746,241747,241748,241749);
UPDATE `creature` SET `unit_flags` = 33587968, `MovementType` = 0, `spawndist` = 0 WHERE `id` = 38531 AND `map` = 648 AND `phaseMask` = 8192
  AND `guid` IN (241712,241713,241714,241715,241716,241717,241725,241726,241727,241728,241729,241730,241731,241732,241733,241734,241735,241736,241737,241738,241739,241740,241741,241742,241743,241744,241745,241746,241747,241748,241749);
