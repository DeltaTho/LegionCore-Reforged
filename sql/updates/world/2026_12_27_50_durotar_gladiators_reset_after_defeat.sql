-- Durotar, Spiketooth's gladiators: Ghislania 39351 (25257), Gaur Icehorn 39352 (25259), Griswold Hanniston 39353 (25258).
-- Fault (play-test): at rest a right-click attacked them instead of opening the gossip, and shortly after the credit they were red
-- again. Their template faction 190 (Ambient, as TDB 12.1) is neutral and attackable, so the client attacks on right-click, the
-- player's auto-attack carries on through the defeat and resumes once the reset clears the "not attackable" flag.
-- Ours: at rest they are Friendly (35): right-click opens the gossip, nobody can attack them. "I'm here to challenge you in combat."
-- sets the TDB faction 190 before the attack; at 1 hp (the defeat) and on every reset the template faction (35) returns, so a beaten
-- gladiator is green at once, walks home and the option returns as before. TDB keeps 190 at rest; the friendly rest state is ours.
-- Overwrites creature_template.faction 190 -> 35; smart_scripts links on the three entries: id 14 0 -> 28, id 15 16 -> 27 (27 links on
-- to 16), id 25 0 -> 29.

UPDATE `creature_template` SET `faction` = 35 WHERE `entry` IN (39351, 39352, 39353);

UPDATE `smart_scripts` SET `link` = 28 WHERE `source_type` = 0 AND `entryorguid` IN (39351, 39352, 39353) AND `id` = 14;
UPDATE `smart_scripts` SET `link` = 27 WHERE `source_type` = 0 AND `entryorguid` IN (39351, 39352, 39353) AND `id` = 15;
UPDATE `smart_scripts` SET `link` = 29 WHERE `source_type` = 0 AND `entryorguid` IN (39351, 39352, 39353) AND `id` = 25;

DELETE FROM `smart_scripts` WHERE `source_type` = 0 AND `entryorguid` IN (39351, 39352, 39353) AND `id` IN (27, 28, 29);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`,
 `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`,
 `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`,
 `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(39351, 0, 27, 16, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 2, 190, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Ghislania - Linked (challenge chosen) - Faction 190 (attackable, as TDB) before the attack'),
(39351, 0, 28, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Ghislania - Linked (reset) - Template faction (friendly) again'),
(39351, 0, 29, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Ghislania - Linked (beaten) - Template faction (friendly) at once: no longer attackable or red'),
(39352, 0, 27, 16, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 2, 190, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Gaur Icehorn - Linked (challenge chosen) - Faction 190 (attackable, as TDB) before the attack'),
(39352, 0, 28, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Gaur Icehorn - Linked (reset) - Template faction (friendly) again'),
(39352, 0, 29, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Gaur Icehorn - Linked (beaten) - Template faction (friendly) at once: no longer attackable or red'),
(39353, 0, 27, 16, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 2, 190, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Griswold Hanniston - Linked (challenge chosen) - Faction 190 (attackable, as TDB) before the attack'),
(39353, 0, 28, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Griswold Hanniston - Linked (reset) - Template faction (friendly) again'),
(39353, 0, 29, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Griswold Hanniston - Linked (beaten) - Template faction (friendly) at once: no longer attackable or red');
