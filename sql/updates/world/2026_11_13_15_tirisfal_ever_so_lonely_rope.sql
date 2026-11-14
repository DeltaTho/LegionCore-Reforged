-- Tirisfal Glades: Ever So Lonely - a rope runs from the player to the captured Vile Fin they lead to Sedrick
-- Sourced (TDB 4.4.2 and 12.1.0 action lists 3892300 / 3907800, id 3): one second after the captured Puddlejumper (38923)
-- or Minor Oracle (39078) is summoned, its summoner casts Ever So Lonely: Rope Channel 82922 on it (TC action 134
-- INVOKER_CAST, target self). In Legion that is action 85 INVOKER_CAST; the summoner is the invoker of JUST_SUMMONED.
-- 82922 is unchanged in 7.3.5. Legion had no rope: the murloc followed with nothing between.
-- Also: Legion's 38923 id 3 followed the nearest player within 20 yd (target 18), so with someone else nearby the leashed
-- murloc could follow them; it now follows its summoner (target 23), as the Oracle 39078 does. Ours: target only, the
-- follow distance and Legion's end entry 38925 (Sedrick) are kept.
UPDATE `smart_scripts` SET `target_type` = 23, `target_param1` = 0 WHERE `entryorguid` = 38923 AND `source_type` = 0 AND `id` = 3;
DELETE FROM `smart_scripts` WHERE (`entryorguid` = 38923 AND `source_type` = 0 AND `id` = 4) OR (`entryorguid` = 39078 AND `source_type` = 0 AND `id` = 3)
  OR (`entryorguid` IN (3892300, 3907800) AND `source_type` = 9);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(38923, 0, 4, 0, '', 54, 0, 100, 0, 0, 0, 0, 0, 0, 80, 3892300, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Captured Vile Fin Puddlejumper - On Just Summoned - Run Script (rope)'),
(39078, 0, 3, 0, '', 54, 0, 100, 0, 0, 0, 0, 0, 0, 80, 3907800, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Captured Vile Fin Minor Oracle - On Just Summoned - Run Script (rope)'),
(3892300, 9, 0, 0, '', 0, 0, 100, 0, 1000, 1000, 0, 0, 0, 85, 82922, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Captured Vile Fin Puddlejumper - Script - Summoner Casts Ever So Lonely: Rope Channel On Self'),
(3907800, 9, 0, 0, '', 0, 0, 100, 0, 1000, 1000, 0, 0, 0, 85, 82922, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Captured Vile Fin Minor Oracle - Script - Summoner Casts Ever So Lonely: Rope Channel On Self');
