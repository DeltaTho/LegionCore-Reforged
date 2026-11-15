-- Gilneas: Save the Children! (14368) - the rescue as TCPP plays it: the player tells the child where to go (his line,
-- spell_gilneas_save_the_children in gilneas_duskhaven.cpp), the child answers him 2.5 s later and runs to the basement,
-- and Cynthia cries until she is rescued (walk w1 #6). Source: TCPP gilneas_chapter_2.cpp npc_gilneas_save_the_children
-- (EVENT_TALK_RESCUED 2.5 s after the click, EVENT_CRY every 1-1.5 s for Cynthia) and spell_gilneas_quest_save_the_children.
-- Replaces the children's rows 0-5 of 2026_11_14_85 (same credit, flag, despawn, run point and reset; the answer moves from
-- the click to a 2.5 s timed event to the stored rescuer, the respawn row becomes a reset row that also sets phase 1).
-- The spellclick conditions of 85 stay.
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (36287, 36288, 36289) AND `source_type` = 0 AND `id` BETWEEN 0 AND 10;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(36287, 0, 0, 1, '', 8, 0, 100, 1, 68597, 0, 0, 0, 0, 33, 36287, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Cynthia - On Spellhit Save Cynthia - Quest Credit to Invoker'),
(36287, 0, 1, 2, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 18, 33554432, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Cynthia - Link - Set Not Selectable'),
(36287, 0, 2, 3, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 64, 1, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Cynthia - Link - Store Invoker'),
(36287, 0, 3, 4, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 22, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Cynthia - Link - Set Phase 2 (stop crying)'),
(36287, 0, 4, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 67, 1, 2500, 2500, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Cynthia - Link - Answer in 2.5 s'),
(36287, 0, 5, 6, '', 59, 0, 100, 0, 1, 0, 0, 0, 0, 1, 0, 2000, 0, 0, 0, 0, 12, 1, 0, 0, 0, 0, 0, 0, 0, 'Cynthia - On Timed Event 1 - Say 0 to the Rescuer'),
(36287, 0, 6, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 41, 9000, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Cynthia - Link - Despawn in 9 s'),
(36287, 0, 7, 0, '', 52, 0, 100, 0, 0, 36287, 0, 0, 0, 69, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0, -1926.536, 2519.312, 2.246772, 0, 'Cynthia - On Text 0 Over - Run to the basement'),
(36287, 0, 8, 9, '', 25, 0, 100, 0, 0, 0, 0, 0, 0, 19, 33554432, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Cynthia - On Reset - Remove Not Selectable'),
(36287, 0, 9, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 22, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Cynthia - Link - Set Phase 1'),
(36288, 0, 0, 1, '', 8, 0, 100, 1, 68598, 0, 0, 0, 0, 33, 36288, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Ashley - On Spellhit Save Ashley - Quest Credit to Invoker'),
(36288, 0, 1, 2, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 18, 33554432, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Ashley - Link - Set Not Selectable'),
(36288, 0, 2, 3, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 64, 1, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Ashley - Link - Store Invoker'),
(36288, 0, 3, 4, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 22, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Ashley - Link - Set Phase 2 (stop crying)'),
(36288, 0, 4, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 67, 1, 2500, 2500, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Ashley - Link - Answer in 2.5 s'),
(36288, 0, 5, 6, '', 59, 0, 100, 0, 1, 0, 0, 0, 0, 1, 0, 2000, 0, 0, 0, 0, 12, 1, 0, 0, 0, 0, 0, 0, 0, 'Ashley - On Timed Event 1 - Say 0 to the Rescuer'),
(36288, 0, 6, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 41, 6000, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Ashley - Link - Despawn in 6 s'),
(36288, 0, 7, 0, '', 52, 0, 100, 0, 0, 36288, 0, 0, 0, 69, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0, -1920.023, 2558.055, 7.076692, 0, 'Ashley - On Text 0 Over - Run to the basement'),
(36288, 0, 8, 9, '', 25, 0, 100, 0, 0, 0, 0, 0, 0, 19, 33554432, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Ashley - On Reset - Remove Not Selectable'),
(36288, 0, 9, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 22, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Ashley - Link - Set Phase 1'),
(36289, 0, 0, 1, '', 8, 0, 100, 1, 68596, 0, 0, 0, 0, 33, 36289, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'James - On Spellhit Save James - Quest Credit to Invoker'),
(36289, 0, 1, 2, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 18, 33554432, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'James - Link - Set Not Selectable'),
(36289, 0, 2, 3, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 64, 1, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'James - Link - Store Invoker'),
(36289, 0, 3, 4, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 22, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'James - Link - Set Phase 2 (stop crying)'),
(36289, 0, 4, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 67, 1, 2500, 2500, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'James - Link - Answer in 2.5 s'),
(36289, 0, 5, 6, '', 59, 0, 100, 0, 1, 0, 0, 0, 0, 1, 0, 2000, 0, 0, 0, 0, 12, 1, 0, 0, 0, 0, 0, 0, 0, 'James - On Timed Event 1 - Say 0 to the Rescuer'),
(36289, 0, 6, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 41, 7000, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'James - Link - Despawn in 7 s'),
(36289, 0, 7, 0, '', 52, 0, 100, 0, 0, 36289, 0, 0, 0, 69, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0, -1913.021, 2558.333, 1.511007, 0, 'James - On Text 0 Over - Run to the basement'),
(36289, 0, 8, 9, '', 25, 0, 100, 0, 0, 0, 0, 0, 0, 19, 33554432, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'James - On Reset - Remove Not Selectable'),
(36289, 0, 9, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 22, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'James - Link - Set Phase 1'),
(36287, 0, 10, 0, '', 1, 1, 100, 0, 1000, 1000, 1000, 1500, 0, 5, 18, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Cynthia - OOC every 1-1.5 s (phase 1) - Emote Cry');
DELETE FROM `spell_script_names` WHERE `spell_id` IN (68596, 68597, 68598) AND `ScriptName` = 'spell_gilneas_save_the_children';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(68596, 'spell_gilneas_save_the_children'),
(68597, 'spell_gilneas_save_the_children'),
(68598, 'spell_gilneas_save_the_children');
