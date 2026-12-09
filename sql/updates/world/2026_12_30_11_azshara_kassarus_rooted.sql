-- Azshara, Temple of Zin-Malor (Head of the Snake 14484): Lord Kassarus 36822 "stays in the exact same spot and never
-- moves" (Wowhead 2010-12-08): rooted at spawn and respawn (Creature.cpp: IsRootedByMovementTemplate). He had no
-- movement row and chased his victim. His SmartAI still reaches: Impaling Spine 69463 has 80 yd range.
-- MoP ledger 166.
DELETE FROM `creature_template_movement` WHERE `CreatureId` = 36822;
INSERT INTO `creature_template_movement` (`CreatureId`,`Ground`,`Swim`,`Flight`,`Rooted`,`Random`,`InteractionPauseTimer`) VALUES
(36822, 1, 1, 0, 1, 0, NULL);
