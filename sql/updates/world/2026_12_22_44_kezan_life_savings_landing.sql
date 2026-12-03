-- Kezan: Life Savings (14126) - after the cinematic the player wakes on the Lost Isles beach with his hearthstone bound there.
--
-- Legion: quest_end_scripts 14126 play movie 22 (command 34) and 2 s later teleport (command 6) to (533.77,3274.62,0.198): no
-- bind, so the hearthstone still points at Kezan, which has no way out (Kezan's homebind sends the player back for good).
-- The movie is already played by the reward spell 91847 (7.3.5 DB2 effect 1 PLAY_MOVIE 22, quest flag PLAYER_CAST_ON_COMPLETE);
-- the script's second TriggerMovie is dropped.
-- Sourced: 74100 "Life Savings: Teleport & Bind to the Lost Isles" (7.3.5: effect 0 BIND, effect 1 252 teleport, both DEST_DB);
-- spell_target_position 74100: position from TDB 4.4.2/12.1 (534.835, 3272.92, 0.171872); orientation 5.14795 from mop_world (both
-- TDBs NULL); Legion has no row for it. Kezan and the
-- Lost Isles are both map 648: 74100's teleport is a near teleport, which Player::TeleportTo does at once even under the movie
-- (only the far branch, Player.cpp ~2230, waits for isWatchingMovie; SendMovieStart's CanDelayTeleport is cleared by the next
-- Player::Update, ~1465): the player is moved 2 s into movie 22, as with Legion's command 6 today, and bound at 4721.
-- Replaces Legion's quest_end_scripts 14126 rows (delay 0 command 34 movie 22; delay 2 command 6 teleport).
DELETE FROM `spell_target_position` WHERE `id`=74100;
INSERT INTO `spell_target_position` (`id`,`target_map`,`target_position_x`,`target_position_y`,`target_position_z`,`target_orientation`) VALUES
(74100,648,534.835,3272.92,0.171872,5.14795);
DELETE FROM `quest_end_scripts` WHERE `id`=14126;
-- command 15 CAST_SPELL, datalong2 2 = target casts on target (the player on himself), dataint 1 = triggered
INSERT INTO `quest_end_scripts` (`id`,`delay`,`command`,`datalong`,`datalong2`,`dataint`,`x`,`y`,`z`,`o`) VALUES
(14126,2,15,74100,2,1,0,0,0,0);
