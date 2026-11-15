-- Gilneas: Save the Children! (14368) - clicking Cynthia, Ashley and James rescues them: the player gets the credit,
-- the child answers and runs for the basement. Before this nothing gave the credit: the spellclick spells
-- 68597/68598/68596 have no Legion script, and the children's own SmartAI rows never ran (AIName was empty) and
-- credited target 0 on gossip hello.
-- Sourced: TCPP gilneas_chapter_2.cpp npc_gilneas_save_the_children / spell_gilneas_quest_save_the_children
-- (credit = the child's entry, child talks group 0 to the player, becomes unselectable, runs to the basement, despawns).
-- Ours: one run point per child (TCPP's last point), timings rounded.
-- Replaces Legion's smart_scripts 36287/36288/36289 ids 0-4 (gossip-hello rows that never loaded: AIName '').
UPDATE `creature_template` SET `AIName` = 'SmartAI', `npcflag` = 16777216 WHERE `entry` IN (36287, 36288, 36289);
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (36287, 36288, 36289) AND `source_type` = 0 AND `id` BETWEEN 0 AND 5;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(36287, 0, 0, 1, '', 8, 0, 100, 1, 68597, 0, 0, 0, 0, 33, 36287, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Cynthia - On Spellhit Save Cynthia - Quest Credit to Invoker'),
(36287, 0, 1, 2, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 18, 33554432, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Cynthia - Link - Set Not Selectable'),
(36287, 0, 2, 3, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 1, 0, 2500, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Cynthia - Link - Say 0 to Invoker'),
(36287, 0, 3, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 41, 9000, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Cynthia - Link - Despawn in 9 s'),
(36287, 0, 4, 0, '', 52, 0, 100, 0, 0, 36287, 0, 0, 0, 69, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0, -1926.536, 2519.312, 2.246772, 0, 'Cynthia - On Text 0 Over - Run to the basement'),
(36288, 0, 0, 1, '', 8, 0, 100, 1, 68598, 0, 0, 0, 0, 33, 36288, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Ashley - On Spellhit Save Ashley - Quest Credit to Invoker'),
(36288, 0, 1, 2, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 18, 33554432, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Ashley - Link - Set Not Selectable'),
(36288, 0, 2, 3, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 1, 0, 2500, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Ashley - Link - Say 0 to Invoker'),
(36288, 0, 3, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 41, 6000, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Ashley - Link - Despawn in 6 s'),
(36288, 0, 4, 0, '', 52, 0, 100, 0, 0, 36288, 0, 0, 0, 69, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0, -1920.023, 2558.055, 7.076692, 0, 'Ashley - On Text 0 Over - Run to the basement'),
(36289, 0, 0, 1, '', 8, 0, 100, 1, 68596, 0, 0, 0, 0, 33, 36289, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'James - On Spellhit Save James - Quest Credit to Invoker'),
(36289, 0, 1, 2, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 18, 33554432, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'James - Link - Set Not Selectable'),
(36289, 0, 2, 3, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 1, 0, 2500, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'James - Link - Say 0 to Invoker'),
(36289, 0, 3, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 41, 7000, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'James - Link - Despawn in 7 s'),
(36289, 0, 4, 0, '', 52, 0, 100, 0, 0, 36289, 0, 0, 0, 69, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0, -1913.021, 2558.333, 1.511007, 0, 'James - On Text 0 Over - Run to the basement'),
-- Legion's respawn does not reset unit_flags (they are set only at load, Creature.cpp:816): each child clears the flag
-- when it spawns or respawns, so a rescued child is clickable again for the next player.
(36287, 0, 5, 0, '', 11, 0, 100, 0, 0, 0, 0, 0, 0, 19, 33554432, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Cynthia - On Respawn - Remove Not Selectable'),
(36288, 0, 5, 0, '', 11, 0, 100, 0, 0, 0, 0, 0, 0, 19, 33554432, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Ashley - On Respawn - Remove Not Selectable'),
(36289, 0, 5, 0, '', 11, 0, 100, 0, 0, 0, 0, 0, 0, 19, 33554432, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'James - On Respawn - Remove Not Selectable');
-- The click works only for a player on the quest (QUESTTAKEN = incomplete): no child is used up by a click before the
-- quest is taken or after it is done (condition target 0 = the clicker).
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 18 AND `SourceGroup` IN (36287, 36288, 36289);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(18, 36287, 68597, 0, 0, 9, 0, 14368, 0, 0, 0, 0, '', 'Save Cynthia - clicker has Save the Children! (14368) incomplete'),
(18, 36288, 68598, 0, 0, 9, 0, 14368, 0, 0, 0, 0, '', 'Save Ashley - clicker has Save the Children! (14368) incomplete'),
(18, 36289, 68596, 0, 0, 9, 0, 14368, 0, 0, 0, 0, '', 'Save James - clicker has Save the Children! (14368) incomplete');
