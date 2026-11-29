-- Echo Isles, Spitescale Cove: the six dead Spitescale Wavethrashers lie where the attack left them, beside Tortunga and
-- Morakki (the 24812-24814 giver), instead of six live naga wandering and attacking players at the quest givers.
-- Sourced: TDB 12.1.0 creature_addon 29266 Permanent Feign Death on the six spots (308758, 308777, 308778, 308781, 308782,
-- 308783); MoP 251623/251624/251626/251632/251634/251737. Legion has a live Wavethrasher on each spot (random movement 5 yd,
-- unit_flags 0, no addon row); matched by entry and position (within 0.1 yd of the TDB spots), never by MoP guid.
-- 29266 is bound to spell_creature_permanent_feign_death in Legion (dead look, feign-death flags, REACT_PASSIVE).
-- unit_flags: the TDB spawns have 537166080 (IMMUNE_TO_PC | 0x8000 | STUNNED | 0x20000000); used here 33536 = template 32768
-- | IMMUNE_TO_PC (TDB) | IMMUNE_TO_NPC (ours: keeps the Darkspear Tribesmen off them). STUNNED is left out (Legion does not turn
-- the flag into a state; the aura makes them passive). Per-spawn unit_flags replace the template's when non-zero.
-- Overwrites MovementType 1 / spawndist 5 / unit_flags 0 of these six spawns.
UPDATE `creature` SET `MovementType` = 0, `spawndist` = 0, `unit_flags` = 33536 WHERE `id` = 38300 AND `guid` IN (81122, 81123, 81124, 81127, 81128, 81145);
DELETE FROM `creature_addon` WHERE `guid` IN (81122, 81123, 81124, 81127, 81128, 81145);
INSERT INTO `creature_addon` (`guid`, `path_id`, `mount`, `bytes1`, `bytes2`, `emote`, `auras`) VALUES
(81122, 0, 0, 0, 1, 0, '29266'),
(81123, 0, 0, 0, 1, 0, '29266'),
(81124, 0, 0, 0, 1, 0, '29266'),
(81127, 0, 0, 0, 1, 0, '29266'),
(81128, 0, 0, 0, 1, 0, '29266'),
(81145, 0, 0, 0, 1, 0, '29266');
