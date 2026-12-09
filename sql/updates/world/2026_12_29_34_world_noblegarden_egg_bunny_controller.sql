-- Noblegarden: opening a Brightly Colored Egg sometimes turns the opener into a bunny.
-- The eggs (113768, 113769, 113772; 841 spawns, game event 9) link trap 194047, whose spell 61712 summons a Noblegarden
-- Bunny Controller (32784) at the egg. Since the core lets a chest cast its linked trap's spell (Core/GameObjects
-- commit of the Azshara port), every egg opened summons one. Legion's controller had no AI (AIName '' and no rows): it
-- did nothing and, summoned without a duration, stayed until its grid unloaded.
-- Sourced (TDB 4.4.2 and TDB 12.1 agree): on summon, 20 % chance that the opener casts 61734 Noblegarden Bunny on
-- himself. Ours: the controller despawns one second after it is summoned.
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 32784;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 32784 AND `source_type` = 0 AND `id` IN (0, 1);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(32784, 0, 0, 0, 54, 0, 20, 0, 0, 0, 0, 0, 85, 61734, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Noblegarden Bunny Controller - On Just Summoned - Invoker Cast Noblegarden Bunny (20 %)'),
(32784, 0, 1, 0, 54, 0, 100, 0, 0, 0, 0, 0, 41, 1000, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Noblegarden Bunny Controller - On Just Summoned - Despawn in 1 s');
