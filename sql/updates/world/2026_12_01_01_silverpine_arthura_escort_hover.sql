-- Ruins of Gilneas, A Man Named Godfrey (27406): the escort Arthura (45473, Summon Arthura 84941, AnyPetAI guardian) hovers
-- Playtest: she stood on the ground when idle and moved at ground level. Her row was Ground 1 / Flight 2 (CanFly) with
-- HoverHeight 1: no hover, and Creature::CanFly() (any Flight value) makes WorldObject::UpdateAllowedPositionZ skip the hover
-- offset, so the follow path ran on the ground. Ground 2 (hover) with Flight 0 keeps MOVEMENTFLAG_HOVER on
-- (Creature::UpdateMovementFlags, AnimTier Hover) and the follow movement (TargetedMovementGenerator ->
-- UpdateAllowedPositionZ) keeps her HoverHeight above the ground.
-- Sources: neither TDB (12.1.0, 4.4.2) nor mop_world has movement data for 45473 (never sniffed; MoP never summons her).
-- HoverHeight 2.4 is the sniffed value of her model (display 33997) on the other Arthuras that have one (44610, 45314,
-- 49129 in mop_world). The guardian val'kyr that follows the player on Fenris Isle (Agatha 44951) hovers in TDB 12.1.0
-- (HoverInitiallyEnabled 1). No Flight: 45473's TDB StaticFlags1 lack FLOATING (0x20000000), which 44951 and the hovering
-- Arthuras have. The flight's Arthura 45555 and the scripted Arthuras are left as they are.
UPDATE `creature_template` SET `HoverHeight` = 2.4 WHERE `entry` = 45473;
DELETE FROM `creature_template_movement` WHERE `CreatureId` = 45473;
INSERT INTO `creature_template_movement` (`CreatureId`, `Ground`, `Swim`, `Flight`, `Rooted`, `Random`, `InteractionPauseTimer`) VALUES
(45473, 2, 1, 0, 0, 0, NULL);
