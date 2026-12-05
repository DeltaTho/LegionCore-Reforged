-- Northern Barrens, King of Centaur Mountain (13995): when Gorgal Angerscar dies, his running action list (the walk 3463400
-- or the wave list 3463401) stops with him. Before, the list froze while he was dead and resumed when he respawned at his
-- spot: the remaining Kolkar Wranglers and Kurak appeared on the hill and ran down at the fresh quest giver, and a Kurak
-- killed beside him made him say "Victory!" and vanish again. His death now calls a one-row list that replaces the running
-- one (SmartScript::SetScript9 clears the list; JustDied is not inside list processing). The row only sets event phase 0,
-- which OnReset sets at respawn anyway. Ours (Legion-only fault, walk W4 W3).

DELETE FROM `smart_scripts` WHERE `entryorguid` = 3463403 AND `source_type` = 9;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(3463403, 9, 0, 0, '', 0, 0, 100, 0, 0, 0, 0, 0, 0, 22, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Gorgal Angerscar - Event stopped at his death - Set Event Phase 0 (no-op; replaces the walk or wave list)');

UPDATE `smart_scripts` SET `link` = 11 WHERE `entryorguid` = 34634 AND `source_type` = 0 AND `id` = 9 AND `event_type` = 6 AND `action_type` = 74;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 34634 AND `source_type` = 0 AND `id` = 11;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(34634, 0, 11, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 80, 3463403, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Gorgal Angerscar - Linked (death) - Run Script 3463403 (stops the walk or wave list)');

-- Second behaviour in this file: A Little Diversion (13992). Ta'jari (34613) greets the player with his own line, "Hey mon,
-- how'd you find me? I gotta find a better hiding spot." (gossip menu 10536 -> npc_text 14574 -> BroadcastText 34852, all
-- present in Legion; mop_world 34613 uses menu 10536). Legion had gossip_menu_id 0, so the default greeting showed.
UPDATE `creature_template` SET `gossip_menu_id` = 10536 WHERE `entry` = 34613 AND `gossip_menu_id` = 0;
