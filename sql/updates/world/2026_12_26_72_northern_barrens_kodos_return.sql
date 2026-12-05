-- Northern Barrens, The Kodo's Return (13971): on accepting it the Grol'dom Kodo gets up and trudges off north, slightly west, toward
-- the farm (quest text: "the great beast rises slowly to its feet ... trudges back toward its home at Grol'dom Farm"), and is
-- gone 15 s later (the despawn row starts SmartAI's despawn: SmartAI::UpdateDespawn makes it invisible at 15 s and removes it 5 s later); it is back lying where it was 30 s after that (template addon: stand state 7, aura 54852 Cosmetic - Stun).
-- One shared kodo (MoP questions.md Q15 default): for about 50 s after an accept the next player finds no kodo, so its own
-- quests (starts 13970 / 13971, ends 13969 / 13970) wait that long (SmartAI::JustRespawned makes it visible again).
-- Legion before: the kodo has no AI; it stayed collapsed after the accept.
-- Ours: the walk point (about 25 yd north, slightly west), the 15 s and the 30 s respawn (Legion's spawn had 120 s).
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 34547 AND `ScriptName` = '';
DELETE FROM `smart_scripts` WHERE `entryorguid` = 34547 AND `source_type` = 0 AND `id` BETWEEN 0 AND 4;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(34547, 0, 0, 1, '', 19, 0, 100, 0, 13971, 0, 0, 0, 0, 83, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Grol''dom Kodo - On Quest 13971 Accepted - Remove Questgiver Flag'),
(34547, 0, 1, 2, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 28, 54852, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Grol''dom Kodo - Linked - Remove Cosmetic - Stun (Permanent)'),
(34547, 0, 2, 3, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 91, 7, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Grol''dom Kodo - Linked - Stand Up'),
(34547, 0, 3, 4, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 69, 1, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0, -52.6, -3125.2, 91.8, 0, 'Grol''dom Kodo - Linked - Walk Toward Grol''dom Farm'),
(34547, 0, 4, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 41, 15000, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Grol''dom Kodo - Linked - Despawn In 15 s');
UPDATE `creature` SET `spawntimesecs` = 30 WHERE `guid` = 85672 AND `id` = 34547;
