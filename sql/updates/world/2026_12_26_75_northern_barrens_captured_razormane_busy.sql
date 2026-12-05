-- Northern Barrens, By Hook Or By Crook (13963): while the Captured Razormane is answering one player, another player's
-- punch, kick, food or tickle does nothing, so the first player's answer and credit always arrive.
-- Before (2026_12_26_71, walk W5 W3): Legion lets a player whose gossip window was opened earlier select an option while
-- the prisoner's npcflag is off (HandleGossipSelectOption checks no npcflag); ids 2/6/10/15 then stored the new player as
-- target 1 and SetScript9 replaced the running list, so the first player lost the credit he was about to get (keeping
-- Saintly or Nasty), and a taunt list left the prisoner without his gossip flag until Togrik woke him.
-- Now (ours): event phase 1 = idle (set on every reset: spawn, respawn), phase 2 = busy. The four options that start a list
-- run only in phase 1; their chains set phase 2 and each list sets phase 1 again at its end. Togrik's wake (id 19) runs only
-- in phase 1 too, so it cannot give the gossip flag back while another player's list has it off (it still sets phase 1
-- through id 25); a list is cut off only by a reset, which sets phase 1 itself. "Who sent you!?" (id 0) starts no list.
-- Changes in 2026_12_26_71's rows: event_phase_mask 1 on 34523 ids 2/6/10/15/19; link on ids 5/9/14/18/19 (were 0); adds 34523
-- ids 20-25 and the closing row of each list (3452301 id 1, 3452302-3452304 id 5). Nothing else of Legion's is touched.

DELETE FROM `smart_scripts` WHERE `entryorguid` = 34523 AND `source_type` = 0 AND `id` IN (2, 5, 6, 9, 10, 14, 15, 18, 19, 20, 21, 22, 23, 24, 25);
DELETE FROM `smart_scripts` WHERE `entryorguid` = 3452301 AND `source_type` = 9 AND `id` = 1;
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (3452302, 3452303, 3452304) AND `source_type` = 9 AND `id` = 5;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(34523, 0, 2, 3, '', 62, 1, 100, 0, 10521, 1, 0, 0, 0, 64, 1, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Captured Razormane - On Gossip Option 1 (Punch) (idle) - Store Invoker'),
(34523, 0, 5, 21, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 87, 3452301, 3452302, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Captured Razormane - Linked - Taunt or Talk (random)'),
(34523, 0, 6, 7, '', 62, 1, 100, 0, 10521, 2, 0, 0, 0, 64, 1, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Captured Razormane - On Gossip Option 2 (Kick) (idle) - Store Invoker'),
(34523, 0, 9, 22, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 87, 3452301, 3452302, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Captured Razormane - Linked - Taunt or Talk (random)'),
(34523, 0, 10, 11, '', 62, 1, 100, 0, 10521, 3, 0, 0, 0, 64, 1, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Captured Razormane - On Gossip Option 3 (Food) (idle) - Store Invoker'),
(34523, 0, 14, 23, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 80, 3452303, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Captured Razormane - Linked - Run Food Script'),
(34523, 0, 15, 16, '', 62, 1, 100, 0, 10521, 4, 0, 0, 0, 64, 1, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Captured Razormane - On Gossip Option 4 (Tickle) (idle) - Store Invoker'),
(34523, 0, 18, 24, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 80, 3452304, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Captured Razormane - Linked - Run Tickle Script'),
(34523, 0, 19, 25, '', 38, 1, 100, 0, 0, 2, 0, 0, 0, 82, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Captured Razormane - On Data 0 2 (Togrik wakes him) (idle) - Add Npc Flag Gossip'),
(34523, 0, 20, 0, '', 25, 0, 100, 0, 0, 0, 0, 0, 0, 22, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Captured Razormane - On Reset - Set Event Phase 1 (idle)'),
(34523, 0, 21, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 22, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Captured Razormane - Linked - Set Event Phase 2 (busy)'),
(34523, 0, 22, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 22, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Captured Razormane - Linked - Set Event Phase 2 (busy)'),
(34523, 0, 23, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 22, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Captured Razormane - Linked - Set Event Phase 2 (busy)'),
(34523, 0, 24, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 22, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Captured Razormane - Linked - Set Event Phase 2 (busy)'),
(34523, 0, 25, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 22, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Captured Razormane - Linked - Set Event Phase 1 (idle)'),
(3452301, 9, 1, 0, '', 0, 0, 100, 0, 0, 0, 0, 0, 0, 22, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Captured Razormane - Script - Set Event Phase 1 (idle)'),
(3452302, 9, 5, 0, '', 0, 0, 100, 0, 0, 0, 0, 0, 0, 22, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Captured Razormane - Script - Set Event Phase 1 (idle)'),
(3452303, 9, 5, 0, '', 0, 0, 100, 0, 0, 0, 0, 0, 0, 22, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Captured Razormane - Script - Set Event Phase 1 (idle)'),
(3452304, 9, 5, 0, '', 0, 0, 100, 0, 0, 0, 0, 0, 0, 22, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Captured Razormane - Script - Set Event Phase 1 (idle)');
