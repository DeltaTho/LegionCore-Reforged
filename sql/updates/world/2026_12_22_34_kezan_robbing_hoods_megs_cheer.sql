-- Kezan, Robbing Hoods (14121): Megs Dreadshredder cheers when the quest is handed in to her.
--
-- Legion: Megs (34874) has no row for 14121's hand-in. Her accept hint ("Use your Hot Rod to run over Hired Looters...",
-- BroadcastText 48844, text group 3) is ported by KA2's 2026_12_22_13 (TDB id 5 as id 3), so it is not repeated here.
-- Ours: the "finished -> emote 4" row is Legion's own pattern for the Kezan quest givers (Sassy 34668 ids 4/6/11/12/14,
-- Chip 35054 id 2); id 22 stays clear of the TDB ids 0-6 the Rolling with my Homies rows use.
DELETE FROM `smart_scripts` WHERE `entryorguid` = 34874 AND `source_type` = 0 AND `id` = 22;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(34874, 0, 22, 0, '', 20, 0, 100, 0, 14121, 0, 0, 0, 0, 5, 4, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Megs Dreadshredder - On Quest 14121 Finished - Play Emote 4');
