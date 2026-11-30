-- Hillsbrad Foothills, Deception and Trickery (28604): the Water Barrel 49036 (Offer Water 91400, a timed summon with the player
-- as owner) wandered after the player. Its Water! 91399 hits the hostile Stormpike Trainees, which puts the barrel in combat; when
-- that ends it evades, and SmartAI::EnterEvadeMode sends a creature with an owner after it (MoveFollow). A barrel never moves:
-- rooted by its movement template (Creature applies UNIT_STATE_ROOT at create; the follow generator stops on NOT_MOVE).
DELETE FROM `creature_template_movement` WHERE `CreatureId` = 49036;
INSERT INTO `creature_template_movement` (`CreatureId`, `Ground`, `Swim`, `Flight`, `Rooted`, `Random`, `InteractionPauseTimer`) VALUES
(49036, 1, 1, 0, 1, 0, NULL);
