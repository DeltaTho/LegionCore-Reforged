-- Gilneas: You Can't Take 'Em Alone (14348) - a Horrid Abomination hit by a keg stops, mutters (BT 36311 "Barrel smell like
-- gunpowder..."), and 4 s later blows up in a spray of bones and poison: the player gets the credit then.
-- Source: MoP mop_world smart_scripts 36231 ids 0-19 (translated with enum_map.py: every event/action/target has the
-- same number and meaning in Legion). Differences: MoP's say picks one of six lines of its group 0; Legion's group 0 of
-- 36231 is the one line BT 36311 (its other lines sit in groups 1-4, among them a combat line), so the abomination always
-- says that one.
-- Ours: the explosion and bursts are cast triggered (68560 has a 500 ms cast: untriggered, the bursts failed with
-- SPELL_IN_PROGRESS and the despawn cut it off), the despawn waits 4 s for them, and a kill during the 4 s fuse still
-- credits the keg thrower (id 20; with no keg, no stored target and no credit).
-- Replaces Legion's 36231 ids 0-1 (on hit by the keg item spell 69094: credit and despawn at once).
DELETE FROM `smart_scripts` WHERE `entryorguid` = 36231 AND `source_type` = 0 AND `id` BETWEEN 0 AND 20;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(36231, 0, 0, 0, '', 11, 0, 100, 0, 0, 0, 0, 0, 0, 19, 33554432, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Horrid Abomination - On Respawn - Remove UnitFlag 33554432'),
(36231, 0, 1, 2, '', 8, 0, 100, 0, 68555, 0, 0, 0, 0, 64, 1, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Horrid Abomination - On SpellHit Keg Placed - Store Target List'),
(36231, 0, 2, 3, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 20, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Horrid Abomination - Linked To Id 1 - Auto Attack 0'),
(36231, 0, 3, 4, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 21, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Horrid Abomination - Linked To Id 2 - Allow Combat Movement 0'),
(36231, 0, 4, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 1, 0, 4000, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Horrid Abomination - Linked To Id 3 - Say Line'),
(36231, 0, 5, 6, '', 52, 0, 100, 0, 0, 36231, 0, 0, 0, 33, 36233, 0, 0, 0, 0, 0, 12, 1, 0, 0, 0, 0, 0, 0, 0, 'Horrid Abomination - On text Over 0 - Quest Credit'),
(36231, 0, 6, 7, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 11, 68560, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Horrid Abomination - Linked To Id 5 - Cast Gilneas - Horrid Abomination Explosion'),
(36231, 0, 7, 8, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 18, 33554432, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Horrid Abomination - Linked To Id 6 - Set UnitFlag 33554432'),
(36231, 0, 8, 9, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 11, 42266, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Horrid Abomination - Linked To Id 7 - Cast Random Circumference Point Poison'),
(36231, 0, 9, 10, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 11, 42274, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Horrid Abomination - Linked To Id 8 - Cast Random Circumference Point Bone 2'),
(36231, 0, 10, 11, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 11, 42266, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Horrid Abomination - Linked To Id 9 - Cast Random Circumference Point Poison'),
(36231, 0, 11, 12, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 11, 42267, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Horrid Abomination - Linked To Id 10 - Cast Random Circumference Point Bone'),
(36231, 0, 12, 13, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 11, 42266, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Horrid Abomination - Linked To Id 11 - Cast Random Circumference Point Poison'),
(36231, 0, 13, 14, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 11, 42274, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Horrid Abomination - Linked To Id 12 - Cast Random Circumference Point Bone 2'),
(36231, 0, 14, 15, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 11, 42266, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Horrid Abomination - Linked To Id 13 - Cast Random Circumference Point Poison'),
(36231, 0, 15, 16, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 11, 42274, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Horrid Abomination - Linked To Id 14 - Cast Random Circumference Point Bone 2'),
(36231, 0, 16, 17, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 11, 42266, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Horrid Abomination - Linked To Id 15 - Cast Random Circumference Point Poison'),
(36231, 0, 17, 18, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 11, 42267, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Horrid Abomination - Linked To Id 16 - Cast Random Circumference Point Bone'),
(36231, 0, 18, 19, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 11, 42266, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Horrid Abomination - Linked To Id 17 - Cast Random Circumference Point Poison'),
(36231, 0, 19, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 41, 4000, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Horrid Abomination - Linked To Id 18 - Despawn in 4 s'),
(36231, 0, 20, 0, '', 6, 0, 100, 0, 0, 0, 0, 0, 0, 33, 36233, 0, 0, 0, 0, 0, 12, 1, 0, 0, 0, 0, 0, 0, 0, 'Horrid Abomination - On Death - Quest Credit to the keg thrower (killed during the fuse)');
